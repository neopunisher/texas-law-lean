#!/usr/bin/env python3
"""Formalize a case and check it against the rules blocks.

    python3 -I tools/case.py catalog              rebuild results/rules-catalog.jsonl and
                                                  results/section-amendments.csv
    python3 -I tools/case.py blocks OUT.json      each block's primary sections, for tools/select_cases.py
    python3 -I tools/case.py find WORDS...        rank rules blocks for a case (also: --cite PE 31.03)
    python3 -I tools/case.py show MODULE          a block's fact types, fields and rules, for filling in
    python3 -I tools/case.py new SLUG             start cases/SLUG/ (case.md for the facts, Case.lean)
    python3 -I tools/case.py check SLUG|--all     run cases/SLUG/Case.lean, write report.md and report.json
    python3 -I tools/case.py index                cases/INDEX.md from every report.json: findings, stale
                                                  claims, and the blocks that most need dated rules

A case lives in cases/<slug>/:
  case.md     the facts as told, in words, and what was decided (if anything)
  Case.lean   the same facts as values of the blocks' types, `#rules` for each
              block, and `#claim` for each result to check (see TxLaw/Cases/Harness.lean)
  report.md   written by `check`: every rule run on the facts, the claims, the
              grades that conflict, the open questions the answers rest on, and
              the amendments made after the case's governing date (`#date`)

Time: the rules blocks read the statutes as they stand now. A case decided
under an older text is checked against now unless its claims use a block's
dated rules (`Theft.gradeOn (date 2014 6 1) facts`). For every block and claim
the report lists the amendments to the cited sections that took effect after
the case's `#date`; a claim that uses only the current text and touches such a
section is marked stale ("holds/fails under today's text"), not counted as a
finding.

For a stale claim the report also gives the text of each unaccounted section as
in force on the governing date, rebuilt from the enrolled bills by
tools/session_laws.py, when its parsed output is on disk.

`check` exits 1 if the case does not compile or a claim fails.
Run from the project root; needs `lake build TxLaw.Rules TxLaw.Rules.Theft TxLaw.Cases.Harness`.
"""
import collections
import concurrent.futures
import importlib.util
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
CATALOG = ROOT / "results" / "rules-catalog.jsonl"
AMENDMENTS = ROOT / "results" / "section-amendments.csv"
CASES = ROOT / "cases"


def load_catalog():
    if not CATALOG.exists():
        sys.exit(f"{CATALOG.relative_to(ROOT)} is missing: run `python3 -I tools/case.py catalog`")
    return [json.loads(l) for l in CATALOG.read_text().splitlines() if l.startswith("{")]


def short(name):
    return name.replace("TxLaw.Rules.", "")


# ---------------------------------------------------------------- amendments

MONTHS = {m: i for i, m in enumerate("jan feb mar apr may jun jul aug sep oct nov dec".split(), 1)}
# one match per act: notes run acts together with periods as well as semicolons, so a
# match has to stop where the next act starts
ACT = re.compile(r"Acts (\d{4}),(?:(?!Acts \d{4},)[^\n;])*")
EFF = re.compile(r"eff\.\s+([A-Z][a-z]+)\.?\s+(\d{1,2}),\s+(\d{4})")
BILL = re.compile(r"\(([HS]\.[BJ]\.(?:R\.)? \d+)\)")


def build_amendments():
    """Every act in each section's source note, with its effective date.

    The note lists the act that added the section and each act that amended it.
    An act whose note gives no effective date is kept with its year and
    `approx` set: treat it as taking effect some time that year."""
    import csv
    import glob
    rows = set()
    for f in sorted(glob.glob(str(ROOT / "data/derived/text/*.jsonl"))):
        code = pathlib.Path(f).stem
        for line in open(f):
            r = json.loads(line)
            blob = (r.get("source") or "") + "\n" + r["text"]
            for m in ACT.finditer(blob):
                act = m.group(0).strip().rstrip(".")
                e = EFF.search(act)
                if e:
                    mon = MONTHS.get(e.group(1)[:3].lower())
                    if not mon:
                        continue
                    eff, approx = f"{e.group(3)}-{mon:02d}-{int(e.group(2)):02d}", 0
                else:
                    eff, approx = f"{m.group(1)}-01-01", 1
                b = BILL.search(act)
                rows.add((code, r["label"], eff, approx, b.group(1) if b else ""))
    with open(AMENDMENTS, "w", newline="") as out:
        w = csv.writer(out)
        w.writerow(["code", "section", "effective", "approx", "bill"])
        for row in sorted(rows):
            w.writerow(row)
    return len(rows)


_AMEND = None


def amendments_after(cites, iso):
    """Acts amending any of `cites` ("PE 31.03") that took effect after `iso`."""
    global _AMEND
    import csv
    if _AMEND is None:
        _AMEND = collections.defaultdict(list)
        if AMENDMENTS.exists():
            for r in csv.DictReader(open(AMENDMENTS)):
                _AMEND[f"{r['code']} {r['section']}"].append(r)
    out = []
    for c in cites:
        for r in _AMEND.get(c, []):
            later = r["effective"] > iso if r["approx"] == "0" else r["effective"][:4] > iso[:4]
            same_year = r["approx"] == "1" and r["effective"][:4] == iso[:4]
            if later or same_year:
                out.append({"section": c, "effective": r["effective"][:4] if r["approx"] == "1" else r["effective"],
                            "bill": r["bill"], "approx": r["approx"] == "1" and not later})
    out.sort(key=lambda r: (r["effective"], r["section"]))
    return out


# ---------------------------------------------------------------- dated text

_LAWS = None
_LAW_CACHE = {}
SHOWN = 4000  # characters of a section quoted in a report


def session_laws():
    """tools/session_laws.py, or None when the bills have not been parsed here."""
    global _LAWS
    if _LAWS is None:
        _LAWS = False
        if (ROOT / "data" / "raw" / "session-laws-parsed" / "by-code").is_dir():
            # by path: `python3 -I` leaves the script's folder off sys.path
            spec = importlib.util.spec_from_file_location("session_laws", ROOT / "tools" / "session_laws.py")
            _LAWS = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(_LAWS)
    return _LAWS or None


def dated_text(stale):
    """Report lines: each stale claim's unaccounted sections as they stood on its date."""
    laws = session_laws()
    want = sorted({(c["governing"]["iso"], u["section"]) for c in stale for u in c.get("unaccounted", [])})
    if not laws or not want:
        return []
    L = ["## Text in force on the governing date", "",
         "Rebuilt from the enrolled bills by `tools/session_laws.py` for the sections that "
         "make a claim stale, by effective date. An act's transition section may keep older "
         "text for earlier conduct. Check a quotation against the bill before relying on it.", ""]
    for iso, cite in want:
        code, sec = cite.split(" ", 1)
        r = laws.text_on(ROOT, code, sec, iso, _LAW_CACHE)
        L += [f"### {cite} on {iso}", "", f"{r['status'].capitalize()}: {r['basis']}."]
        L += [f"\n> {n[0].upper()}{n[1:]}" for n in r["notes"] if n.startswith("transition")]
        if r["text"]:
            text = r["text"]
            L += ["", "```text", text[:SHOWN].rstrip(), "```"]
            if len(text) > SHOWN:
                L += ["", f"Cut at {SHOWN} of {len(text)} characters; all of it: "
                      f"`python3 -I tools/session_laws.py . text {code} {sec} {iso}`"]
        L.append("")
    return L


# ---------------------------------------------------------------- catalog

def cmd_catalog(_args):
    print(f"{build_amendments()} acts -> {AMENDMENTS.relative_to(ROOT)}")
    out = subprocess.run(["lake", "env", "lean", "tools/cases/Catalog.lean"], cwd=ROOT,
                         capture_output=True, text=True)
    lines = [l for l in out.stdout.splitlines() if l.startswith("{")]
    if out.returncode != 0 or not lines:
        sys.exit(out.stdout[-3000:] + out.stderr[-3000:])
    CATALOG.write_text("\n".join(lines) + "\n")
    print(f"{len(lines)} rules blocks -> {CATALOG.relative_to(ROOT)}")


# ---------------------------------------------------------------- blocks

def sec_key(s):
    """'31.03' -> (31, 3); '42A.102' -> (42, 'A', 102) as a sortable tuple."""
    return tuple((0, int(p), "") if p.isdigit() else (1, 0, p) for p in re.findall(r"\d+|[A-Z]+", s))


def primary_sections(b):
    """The cited sections the block's heading names, ranges expanded over its cites."""
    head = first_heading(b)
    nums = re.findall(r"(\d+[A-Z]?\.\d+[A-Z]?)(?:\s*[–-]\s*(\d+[A-Z]?\.\d+[A-Z]?))?", head)
    out = []
    for c in b["cites"]:
        sec = c.split(" ", 1)[1]
        for lo, hi in nums:
            if sec == lo or (hi and sec_key(lo) <= sec_key(sec) <= sec_key(hi)):
                out.append(c)
                break
    return out or b["cites"][:3]


def cmd_blocks(args):
    if not args:
        sys.exit("blocks: give an output path")
    out = {b["module"]: {"heading": first_heading(b), "primary": primary_sections(b)} for b in load_catalog()}
    pathlib.Path(args[0]).write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
    print(f"{len(out)} blocks -> {args[0]}")


# ---------------------------------------------------------------- find

WORD = re.compile(r"[a-z0-9]+(?:\.[0-9]+)?")
STOP = set("a an and are as at be by for from has have he her his in is it of on or she the their "
           "they this to was were with who which that not no".split())


def block_text(b):
    parts = [b["module"], b["doc"]]
    for t in b["types"]:
        parts += [t["name"], t.get("doc", "")]
        for f in t.get("fields", []) + t.get("constructors", []):
            parts += [f["name"], f.get("doc", "")]
    for f in b["functions"]:
        parts += [f["doc"]]
    for q in b["openQuestions"]:
        parts += [q["question"]]
    parts += b["cites"]
    return " ".join(parts)


def tokens(s):
    # split camelCase too, so "catalyticConverter" matches "catalytic"
    s = re.sub(r"([a-z])([A-Z])", r"\1 \2", s)
    return [w for w in WORD.findall(s.lower()) if w not in STOP]


def cmd_find(args):
    blocks = load_catalog()
    if args[:1] == ["--cite"]:
        want = " ".join(args[1:3])
        hits = [b for b in blocks if want in b["cites"]]
        for b in hits:
            print(f"{b['module']}\n    {first_heading(b)}")
        if not hits:
            print(f"no block cites {want}")
        return
    q = tokens(" ".join(args))
    if not q:
        sys.exit("find: give some words from the case")
    import math
    docs = [(b, tokens(block_text(b))) for b in blocks]
    n = len(docs)
    df = {w: sum(1 for _, t in docs if w in set(t)) for w in set(q)}
    scored = []
    for b, t in docs:
        tf = {}
        for w in t:
            tf[w] = tf.get(w, 0) + 1
        s = sum((1 + math.log(tf[w])) * math.log((n + 1) / (df[w] + 0.5)) for w in set(q) if w in tf)
        if s > 0:
            scored.append((s, b))
    scored.sort(key=lambda x: -x[0])
    for s, b in scored[:12]:
        types = ", ".join(short(t["name"]).split(".")[-1] for t in b["types"] if t["kind"] == "structure")
        print(f"{s:6.1f}  {b['module']}\n        {first_heading(b)}\n        fact types: {types or '-'}")


def first_heading(b):
    for line in b["doc"].splitlines():
        if line.startswith("#"):
            return line.lstrip("# ").strip()
    return b["doc"].strip().splitlines()[0] if b["doc"].strip() else ""


# ---------------------------------------------------------------- show

def cmd_show(args):
    if not args:
        sys.exit("show: give a module, e.g. TxLaw.Rules.Theft")
    blocks = load_catalog()
    want = args[0]
    b = next((b for b in blocks if b["module"] == want), None) or \
        next((b for b in blocks if b["module"].endswith("." + want)), None)
    if not b:
        sys.exit(f"no block {want}")
    print(f"# {b['module']}\n")
    print(b["doc"].strip(), "\n")
    print("## Fact types\n")
    for t in b["types"]:
        print(f"### {short(t['name'])} ({t['kind']})")
        if t.get("doc"):
            print(t["doc"])
        for f in t.get("fields", []):
            doc = (" -- " + " ".join(f["doc"].split())) if f["doc"] else ""
            print(f"  {f['name']} : {f['type']}{doc}")
        for c in t.get("constructors", []):
            doc = (" -- " + " ".join(c["doc"].split())) if c["doc"] else ""
            print(f"  | {c['name']}{doc}")
        print()
    print("## Rules a case runs through (`#rules` runs all of them)\n")
    for f in b["functions"]:
        print(f"  {short(f['signature'])}")
        if f["doc"]:
            print(f"      {f['doc']}")
    if b["openQuestions"]:
        print("\n## Open questions (answers depend on them)\n")
        for q in b["openQuestions"]:
            print(f"  - {q['question']}\n    assumed: {q['assumed']}")
    print(f"\nCites: {', '.join(b['cites'])}")


# ---------------------------------------------------------------- new

CASE_MD = """# {title}

## Facts as told

(Write the facts in plain words: who, what, when, amounts, places, prior history.)

## What was decided or claimed

(Charges, rulings, deadlines, amounts: each becomes a `#claim` in Case.lean.)

## Formalization notes

(Facts that had to be assumed or rounded, facts no rules block models, and
which blocks were chosen and why. Keep this honest: the check is only as good
as the mapping from these words to the fields in Case.lean.)
"""

CASE_LEAN = """import TxLaw.Cases.Harness
-- import the rules blocks this case touches, e.g.
-- import TxLaw.Rules.Theft
open TxLaw.Rules

/-! The facts of `cases/{slug}/case.md`, formalized. -/

namespace Cases.{ns}

-- def facts : Theft.Facts := {{ value := 50_00, device := some {{}} }}
-- #rules facts
-- #claim "Charged as a state jail felony" : Theft.grade facts = .stateJail

end Cases.{ns}
"""


def cmd_new(args):
    if not args:
        sys.exit("new: give a slug, e.g. firearm-theft")
    slug = args[0]
    if not re.fullmatch(r"[a-z0-9][a-z0-9-]*", slug):
        sys.exit("slug: lowercase letters, digits and hyphens")
    d = CASES / slug
    if d.exists():
        sys.exit(f"{d.relative_to(ROOT)} exists")
    d.mkdir(parents=True)
    ns = "".join(p.capitalize() for p in slug.split("-"))
    if ns[0].isdigit():
        ns = "C" + ns
    (d / "case.md").write_text(CASE_MD.format(title=slug.replace("-", " ").capitalize()))
    (d / "Case.lean").write_text(CASE_LEAN.format(slug=slug, ns=ns))
    print(f"wrote {d.relative_to(ROOT)}/case.md and Case.lean")


# ---------------------------------------------------------------- check

def run_case(path):
    with tempfile.NamedTemporaryFile("r", suffix=".jsonl", delete=False) as tmp:
        out_path = tmp.name
    env = dict(os.environ, TXLAW_CASE_OUT=out_path)
    p = subprocess.run(["lake", "env", "lean", "--json", str(path)], cwd=ROOT, env=env,
                       capture_output=True, text=True)
    records = [json.loads(l) for l in pathlib.Path(out_path).read_text().splitlines() if l.strip()]
    os.unlink(out_path)
    msgs = []
    for line in p.stdout.splitlines():
        try:
            msgs.append(json.loads(line))
        except json.JSONDecodeError:
            msgs.append({"severity": "error", "data": line, "pos": {"line": 0}})
    errors = [m for m in msgs if m.get("severity") == "error"]
    if p.stderr.strip():
        errors.append({"data": p.stderr.strip(), "pos": {"line": 0}})
    return records, errors


def value_short(v):
    return re.sub(r"\bTxLaw\.Rules\.(?:[A-Za-z]+\.)*?(Grade|[A-Z][A-Za-z]*)\.", r"\1.", v)


def conflicts(rows):
    """Definitions run once per value of an enumeration that are true for more than one."""
    by = {}
    for r in rows:
        if r["arg"] and r["type"] == "Bool":
            by.setdefault(r["name"], []).append(r)
    out = []
    for name, rs in by.items():
        true = [r["arg"] for r in rs if r["value"] == "true"]
        if len(true) > 1:
            out.append((name, true))
    return out


def iso_of(date_repr):
    """`date 2014 6 1` -> `2014-06-01`."""
    m = re.fullmatch(r"date (\d+) (\d+) (\d+)", date_repr.strip())
    return f"{int(m.group(1)):04d}-{int(m.group(2)):02d}-{int(m.group(3)):02d}" if m else None


def attach_dates(records, catalog):
    """Give each rules and claim record the governing date before it, and the
    amendments to its blocks' sections made after that date.

    A claim is stale when one of its blocks' *primary* sections (those the
    block's heading names) was amended after the governing date and the claim
    does not use a dated rule that accounts for it (`versioned`). Amendments to
    the other cited sections, mostly definitions and punishment ranges read in
    passing, are listed as `peripheral` but do not make a claim stale: a heuristic,
    stated in the report."""
    cites = {b["module"]: b["cites"] for b in catalog}
    primary = {b["module"]: set(primary_sections(b)) for b in catalog}
    versioned = {b["module"]: set(b.get("versioned", [])) for b in catalog}
    current = None
    for r in records:
        if r["kind"] == "date":
            current = r
            r["iso"] = iso_of(r["date"])
            continue
        r["governing"] = current
        mods = [r["module"]] if r["kind"] == "rules" else r.get("modules", [])
        if current and current.get("iso"):
            sec = sorted({c for m in mods for c in cites.get(m, [])})
            r["changedSince"] = amendments_after(sec, current["iso"])
        else:
            r["changedSince"] = []
        prim = set().union(*(primary.get(m, set()) for m in mods)) if mods else set()
        for c in r["changedSince"]:
            c["primary"] = c["section"] in prim
        if r["kind"] == "claim":
            acct = set().union(*(versioned.get(m, set()) for m in mods)) if (mods and r.get("dated")) else set()
            r["unaccounted"] = [c for c in r["changedSince"] if c["primary"] and c["section"] not in acct]
            r["peripheral"] = [c for c in r["changedSince"] if not c["primary"] and c["section"] not in acct]
            r["stale"] = bool(r["unaccounted"])
            # a dated rule that answers `none` has no version for that day: a gap, not a disagreement
            r["uncovered"] = bool(r.get("dated") and r["status"] == "fails" and r.get("lhs", "").strip() == "none")
            if r["uncovered"]:
                r["stale"] = False
    return records


def changes_text(changes, limit=12):
    by = collections.OrderedDict()
    for c in changes:
        by.setdefault((c["effective"], c["bill"]), []).append(c["section"])
    parts = [f"{eff} {bill or '(act)'}: {', '.join(sorted(set(secs)))}" for (eff, bill), secs in by.items()]
    more = f"; and {len(parts) - limit} more" if len(parts) > limit else ""
    return "; ".join(parts[:limit]) + more


def report(slug, records, errors):
    claims = [r for r in records if r["kind"] == "claim"]
    blocks = [r for r in records if r["kind"] == "rules"]
    dates = [r for r in records if r["kind"] == "date"]
    failed = [c for c in claims if c["status"] == "fails" and not c.get("stale") and not c.get("uncovered")]
    stale = [c for c in claims if c.get("stale")]
    L = [f"# Case check: {slug}", ""]
    L.append("Generated by `python3 -I tools/case.py check`. The rules' outputs below are "
             "computed; a claim marked proved was proved by the Lean kernel from the "
             "formalized facts. Neither is better than the formalization in `Case.lean`, "
             "and none of it is legal advice.")
    L.append("")
    if errors:
        L += ["## The case did not compile", ""]
        for e in errors:
            L.append(f"- line {e.get('pos', {}).get('line', '?')}: {e['data'].strip()}")
        L.append("")
    if dates:
        L += ["## Dates", ""]
        for d in dates:
            L.append(f"- {d['label']}: {d.get('iso') or d['date']}")
        L += ["", "The rules blocks read the statutes as they stand today. A claim that does "
              "not use a dated rule (one given a `Day`) and whose block's primary sections (those "
              "its heading names) were amended after the governing date is marked *stale*: it says "
              "what today's text gives, which may not be the text that governed the case. "
              "Amendments to other cited sections are listed but do not make a claim stale.", ""]
    L += ["## Claims", ""]
    if not claims:
        L.append("None. Add a `#claim` for each charge, ruling, amount or deadline in the case.")
    for c in claims:
        mark = {"proved": "✓ proved", "computed": "✓ holds (computed)", "fails": "✗ **fails**",
                "disputed": "≠ disputed: the text does not give what the court said"}[c["status"]]
        if c.get("rejected"):
            mark = {"proved": "✓ rejected by the court; the rules agree", "computed": "✓ rejected; the rules agree (computed)",
                    "fails": "✗ **rejected by the court, but the rules give it**"}[c["status"]]
        if c.get("uncovered"):
            mark = "◌ not covered: the dated rule has no version for this day"
        elif c.get("stale"):
            mark = {"fails": "◌ stale, fails under today's text", "proved": "◌ stale, holds under today's text",
                    "disputed": "◌ stale, disputed under today's text",
                    "computed": "◌ stale, holds under today's text"}[c["status"]]
        L.append(f"- {mark}: {c['label']}  \n  `{c['statement']}`")
        if c.get("disputed"):
            L.append(f"  — why: {c['disputed']}")
        if c["status"] in ("fails", "disputed") and "lhs" in c and not c.get("rejected"):
            L.append(f"  — the rules give `{value_short(c['lhs'])}`, the claim says `{value_short(c['rhs'])}`")
        elif "lhs" in c and c.get("rejected"):
            L.append(f"  — the rules give `{value_short(c['lhs'])}`; the rejected result was `{value_short(c['rhs'])}`")
        if c.get("dated") and c.get("changedSince") and not c.get("unaccounted"):
            L.append(f"  — dated rule: checked against the text in force on {c['governing']['iso']}; "
                     f"the {len(c['changedSince'])} later amendments to its sections are accounted for")
        elif c.get("unaccounted"):
            L.append(f"  — amended since {c['governing']['iso']} and not accounted for: "
                     f"{changes_text(c['unaccounted'], 6)}")
        if c.get("peripheral"):
            L.append(f"  — other cited sections amended since: {changes_text(c['peripheral'], 4)}")
    L.append("")
    L += dated_text(stale)
    for b in blocks:
        L += [f"## {b['module']}", ""]
        L += ["Facts as formalized:", ""]
        for f in b["facts"]:
            L += ["```lean", f"-- {f['term']} : {f['type']}", f["value"], "```"]
        cf = conflicts(b["rows"])
        if cf:
            L += ["", "**The text gives more than one answer:**", ""]
            for name, vals in cf:
                L.append(f"- `{short(name)}` holds for {', '.join('`.' + v + '`' for v in vals)}")
        if b.get("invalidations"):
            L += ["", "**Words a court has held invalid** (the rows below read the text; "
                  "these holdings say whether it can be enforced):", ""]
            L += [f"- {i['describe']}" for i in b["invalidations"]]
        L += ["", "| rule | result | what it is |", "|---|---|---|"]
        for r in b["rows"]:
            name = short(r["name"]).split(".", 1)[-1] if "." in short(r["name"]) else short(r["name"])
            if r["arg"]:
                name += f" .{r['arg']}"
            val = value_short(r["value"]).replace("\n", " ")
            val = re.sub(r"\s+", " ", val)
            if "maxConfinement" in r:
                val += f" (max {value_short(r['maxConfinement'])}, fine ≤ ${r['maxFine']})"
            doc = r["doc"].replace("|", "\\|")
            L.append(f"| `{name}` | `{val}` | {doc} |")
        if b.get("changedSince"):
            L += ["", f"**Amended since {b['governing']['iso']}** ({b['governing']['label']}); "
                  f"rows that take no date read today's text: {changes_text(b['changedSince'])}"]
        if b["openQuestions"]:
            L += ["", "Open questions these results assume an answer to:", ""]
            for q in b["openQuestions"]:
                L.append(f"- {q['question']}  \n  *Assumed:* {q['assumed']}")
        L.append("")
    summary = {"slug": slug, "compiled": not errors, "claims": len(claims),
               "claimsFailed": len(failed), "claimsStale": len(stale), "blocks": [b["module"] for b in blocks],
               "conflicts": sum(len(conflicts(b["rows"])) for b in blocks)}
    return "\n".join(L), summary


def cmd_check(args):
    if not args:
        sys.exit("check: give a case slug, a path to Case.lean, or --all")
    if args[0] == "--all":
        paths = sorted(CASES.glob("*/Case.lean"))
    else:
        p = pathlib.Path(args[0])
        paths = [p if p.suffix == ".lean" else CASES / args[0] / "Case.lean"]
    bad = 0
    catalog = load_catalog()
    paths = [p.resolve() for p in paths]
    for path in paths:
        if not path.exists():
            sys.exit(f"no {path}")
    with concurrent.futures.ThreadPoolExecutor(min(8, os.cpu_count() or 1)) as pool:
        ran = list(pool.map(run_case, paths))
    for path, (records, errors) in zip(paths, ran):
        slug = path.parent.name
        records = attach_dates(records, catalog)
        text, summary = report(slug, records, errors)
        (path.parent / "report.md").write_text(text + "\n")
        (path.parent / "report.json").write_text(json.dumps(
            {"summary": summary, "records": records,
             "errors": [e["data"] for e in errors]}, indent=1, ensure_ascii=False) + "\n")
        ok = summary["compiled"] and not summary["claimsFailed"]
        bad += not ok
        status = "ok" if ok else ("DOES NOT COMPILE" if not summary["compiled"] else "CLAIMS FAIL")
        print(f"{slug}: {status} — {summary['claims']} claims, {summary['claimsFailed']} failing, "
              f"{summary['claimsStale']} stale, "
              f"{len(summary['blocks'])} blocks, {summary['conflicts']} conflicts "
              f"-> {(path.parent / 'report.md').relative_to(ROOT)}")
        for e in errors:
            print(f"  line {e.get('pos', {}).get('line', '?')}: {e['data'].strip()[:400]}")
        for r in records:
            if r["kind"] == "claim" and r["status"] == "fails" and not r.get("stale"):
                print(f"  ✗ {r['label']}: rules give {value_short(r.get('lhs', '?'))}")
    sys.exit(1 if bad else 0)


# ---------------------------------------------------------------- index

def cmd_index(_args):
    cases = []
    for rj in sorted(CASES.glob("*/report.json")):
        r = json.loads(rj.read_text())
        md = rj.parent / "case.md"
        title = md.read_text().splitlines()[0].lstrip("# ").strip() if md.exists() else rj.parent.name
        cases.append((rj.parent.name, title, r))
    claims_total = sum(r["summary"]["claims"] for _, _, r in cases)
    L = ["# Cases", "",
         "Generated by `python3 -I tools/case.py index` from each case's `report.json`; "
         "run `python3 -I tools/case.py check --all` first. Each case is an opinion (or an "
         "invented example) formalized in `Case.lean`; its claims are the results the court "
         "reached, checked against the rules blocks. See `.claude/skills/case/SKILL.md`.", "",
         f"{len(cases)} cases, {claims_total} claims.", "",
         "- **proved**: the block gives the court's result (kernel-checked); for a result the "
         "court rejected (`#rejected`, e.g. a reversed court of appeals), the block agrees it is wrong",
         "- **fails**: the block gives something else, under the text in force on the case's "
         "governing date: a finding to investigate (the case's `case.md` has an analysis)",
         "- **stale**: the claim reads today's text, and a cited section was amended after the "
         "governing date; not counted until the block has a dated rule for that amendment", ""]
    findings, uncovered, disputes = [], [], []
    stale_by_block, rows = collections.defaultdict(lambda: collections.defaultdict(set)), []
    for slug, title, r in cases:
        cl = [x for x in r["records"] if x["kind"] == "claim"]
        n_ok = sum(1 for x in cl if x["status"] in ("proved", "computed") and not x.get("stale"))
        n_disp = sum(1 for x in cl if x["status"] == "disputed" and not x.get("stale"))
        n_fail = sum(1 for x in cl if x["status"] == "fails" and not x.get("stale") and not x.get("uncovered"))
        n_stale = sum(1 for x in cl if x.get("stale") or x.get("uncovered"))
        blocks = sorted({short(m) for x in r["records"] if x["kind"] == "rules" for m in [x["module"]]})
        date = next((x.get("iso") for x in r["records"] if x["kind"] == "date"), "")
        comp = "" if r["summary"]["compiled"] else " **(does not compile)**"
        rows.append(f"| [{slug}]({slug}/report.md) | {title}{comp} | {date or ''} | {', '.join(blocks)} | "
                    f"{n_ok} | {n_fail} | {n_disp} | {n_stale} |")
        for x in cl:
            if x["status"] == "disputed" and not x.get("stale"):
                disputes.append(f"- [{slug}]({slug}/case.md): {x['label']}: {x['disputed']}")
            if x.get("uncovered"):
                uncovered.append(f"- [{slug}]({slug}/case.md): {x['label']} ({date})")
            elif x["status"] == "fails" and not x.get("stale"):
                got = f" (rules give `{value_short(x['lhs'])}`)" if "lhs" in x else ""
                if x.get("rejected"):
                    got = " — the court rejected this, but the rules give it" + got
                findings.append(f"- [{slug}]({slug}/case.md): {x['label']}{got}")
            for a in x.get("unaccounted", []):
                for m in x.get("modules", []):
                    stale_by_block[short(m)][(a["effective"], a["bill"] or "(act)")].add(slug)
    L += ["## Findings: claims that fail", ""] + (findings or ["None."]) + [""]
    L += ["## Disputed: the court said one thing, the text gives another", "",
          "Recorded with `#disputed`, with the reason. Each one fails the check if a "
          "block starts giving the court's answer.", ""] + (disputes or ["None."]) + [""]
    L += ["## Not covered: a dated rule with no version for the day", ""] + (uncovered or ["None."]) + [""]
    L += ["## Blocks that need dated rules", "",
          "Amendments that made a claim stale, by block, with the cases they affect. "
          "Writing a dated rule for the block (see `TxLaw/Rules/Theft.lean` § 4) turns these "
          "claims into real tests.", ""]
    if not stale_by_block:
        L.append("None.")
    for blk, acts in sorted(stale_by_block.items(), key=lambda kv: -len(set().union(*kv[1].values()))):
        affected = set().union(*acts.values())
        L.append(f"- **{blk}** ({len(affected)} cases): " + "; ".join(
            f"{eff} {bill} ({len(sl)})" for (eff, bill), sl in sorted(acts.items())))
    L += ["", "## All cases", "", "| case | title | governing date | blocks | ✓ | ✗ | ≠ | stale |",
          "|---|---|---|---|---|---|---|---|"] + rows
    tri = sorted((CASES / "triage").glob("*.md"))
    if tri:
        n = sum(max(0, len([l for l in t.read_text().splitlines() if l.startswith("|")]) - 2) for t in tri)
        L += ["", "## Triage", "", f"{n} candidate opinions were read and judged not testable "
              f"(or testable later); see " + ", ".join(f"[{t.stem}](triage/{t.name})" for t in tri) + "."]
    (CASES / "INDEX.md").write_text("\n".join(L) + "\n")
    print(f"{len(cases)} cases, {len(findings)} failing claims, {len(uncovered)} not covered, "
          f"{sum(len(v) for v in stale_by_block.values())} stale (block, act) pairs -> cases/INDEX.md")


COMMANDS = {"index": cmd_index, "catalog": cmd_catalog, "blocks": cmd_blocks, "find": cmd_find, "show": cmd_show, "new": cmd_new, "check": cmd_check}

if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] not in COMMANDS:
        sys.exit(__doc__)
    COMMANDS[sys.argv[1]](sys.argv[2:])
