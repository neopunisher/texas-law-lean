#!/usr/bin/env python3
"""Build the public contributor site (law.cartercole.net) into site/.

    python3 -I tools/site.py .            # writes site/
    python3 -I tools/site.py . --no-reader  # skip copying the 51 MB reader

Everything on the pages comes from files the other tools already write:
results/*.json and *.csv, data/derived/caselaw/*.json, cases/*/report.json,
docs/OPEN-WORK.md and the git log. Claims are read live in the browser from
open GitHub issues titled "Claim: <work-id>".
"""
import csv
import html
import importlib.util
import json
import re
import shutil
import subprocess
import sys
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path

HOST = "https://law.cartercole.net"
REPO = "neopunisher/texas-law-lean"
GH = f"https://github.com/{REPO}"
BLOB = f"{GH}/blob/main/"

CODES = [
    ("CN", "Texas Constitution"), ("AG", "Agriculture Code"), ("AL", "Alcoholic Beverage Code"),
    ("WL", "Auxiliary Water Laws"), ("BC", "Business & Commerce Code"),
    ("BO", "Business Organizations Code"), ("CP", "Civil Practice and Remedies Code"),
    ("CR", "Code of Criminal Procedure"), ("ED", "Education Code"), ("EL", "Election Code"),
    ("ES", "Estates Code"), ("FA", "Family Code"), ("FI", "Finance Code"),
    ("GV", "Government Code"), ("HS", "Health and Safety Code"), ("HR", "Human Resources Code"),
    ("IN", "Insurance Code"), ("I1", "Insurance Code - Not Codified"), ("LA", "Labor Code"),
    ("LG", "Local Government Code"), ("NR", "Natural Resources Code"), ("OC", "Occupations Code"),
    ("PW", "Parks and Wildlife Code"), ("PE", "Penal Code"), ("PR", "Property Code"),
    ("SD", "Special District Local Laws Code"), ("TX", "Tax Code"), ("TN", "Transportation Code"),
    ("UT", "Utilities Code"), ("WA", "Water Code"), ("CV", "Vernon's Civil Statutes"),
]
CODE_NAME = dict(CODES)
CODE_NAME["Houston"] = "Houston Code of Ordinances"

e = html.escape


def local_tool():
    spec = importlib.util.spec_from_file_location("local_tool", Path(__file__).with_name("local.py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


LOCAL = local_tool()
KIND_LABEL = {"county": "County", "city": "City", "town": "Town", "village": "Village"}


def n(x):
    return f"{x:,}" if isinstance(x, int) else str(x)


def rows(path):
    with open(path, newline="") as f:
        return list(csv.DictReader(f))


def bid(module):
    """TxLaw.Rules.PE.EvadingArrest -> PE.EvadingArrest"""
    return module.removeprefix("TxLaw.Rules.")


def code_of(block_id):
    head = block_id.split(".")[0]
    return "PE" if block_id == "Theft" else head


# ---------------------------------------------------------------- data

def load(root):
    res = root / "results"
    d = {}
    d["counts"] = json.load(open(res / "counts.json"))
    d["rules"] = json.load(open(res / "rules.json"))
    d["coverage"] = json.load(open(res / "coverage.json"))
    d["coverage_rows"] = {r["code"]: r for r in rows(res / "coverage.csv")}
    d["houston"] = json.load(open(res / "houston/counts.json"))
    d["rulings"] = json.load(open(res / "caselaw-rulings.json"))
    d["caselaw"] = json.load(open(res / "caselaw.json"))
    # Optional: how often Texas courts cite each section (tools/openuslaw.py census).
    cp = res / "openuslaw/census.json"
    d["census"] = json.load(open(cp)) if cp.exists() else None

    # Blocks, from the checker's table.
    catalog = {}
    for line in open(res / "rules-catalog.jsonl"):
        c = json.loads(line)
        catalog[bid(c["module"])] = c
    blocks = []
    for r in rows(res / "rules.csv"):
        path = r["file"]
        mod = path.removesuffix(".lean").replace("/", ".")
        b = bid(mod)
        cat = catalog.get(b, {})
        title = ""
        for ln in (cat.get("doc") or "").splitlines():
            if ln.startswith("# "):
                title = ln[2:].strip()
                break
        if not title:
            title = re.sub(r"(?<!^)(?=[A-Z])", " ", b.split(".")[-1])
        blocks.append({
            "id": b, "module": mod, "file": path, "code": code_of(b), "title": title,
            "lines": int(r["lines"] or 0), "theorems": int(r["theorems"] or 0),
            "examples": int(r["examples"] or 0), "defs": int(r["defs"] or 0),
            "stubs": int(r["caselaw_stubs"] or 0),
            "cites": [c.replace(":", " ") for c in r["cites"].split()],
            "passes": r["passes"] == "1",
            "versioned": cat.get("versioned", 0),
        })
    blocks.sort(key=lambda b: (b["code"] == "Houston", b["code"], b["id"]))
    d["blocks"] = blocks
    by_id = {b["id"]: b for b in blocks}

    # Open questions (stubs still unanswered) and rulings, per block.
    qs = json.load(open(root / "data/derived/caselaw/questions.json"))
    dump = json.load(open(root / "data/derived/caselaw/rulings.json"))
    stubbed = {s["question"] for s in dump["stubs"]}
    search = {}
    sp = res / "caselaw-search.json"
    if sp.exists():
        search = {x["question"]: x for x in json.load(open(sp))["questions"]}
    open_q = defaultdict(list)
    for q in qs:
        if q["name"] in stubbed:
            q = dict(q)
            q["search"] = (search.get(q["name"]) or {}).get("reason", "")
            open_q[bid(q["module"])].append(q)
    d["open_q"] = open_q
    rul = defaultdict(list)
    for r in d["rulings"]["rulings"]:
        rul[bid(r["module"])].append(r)
    d["rulings_by"] = rul

    # Cases.
    cases = []
    for rep in sorted((root / "cases").glob("*/report.json")):
        report = json.load(open(rep))
        s = report["summary"]
        # The summary counts only failed and stale claims; the other classes
        # (the same ones tools/open_work.py counts) come from the records.
        cl = [x for x in report["records"] if x.get("kind") == "claim"]
        held = sum(1 for x in cl if x.get("status") in ("proved", "computed") and not x.get("stale"))
        disputed = sum(1 for x in cl if x.get("status") == "disputed" and not x.get("stale"))
        undated = sum(1 for x in cl if x.get("uncovered"))
        md = rep.parent / "case.md"
        title = s["slug"]
        if md.exists():
            for ln in open(md):
                if ln.startswith("# "):
                    title = ln[2:].strip()
                    break
        cases.append({
            "slug": s["slug"], "title": title, "claims": s.get("claims", 0),
            "failed": s.get("claimsFailed", 0), "stale": s.get("claimsStale", 0),
            "held": held, "disputed": disputed, "undated": undated,
            "blocks": [bid(m) for m in s.get("blocks", [])],
        })
    d["cases"] = cases

    # Work lists from docs/OPEN-WORK.md.
    ow = (root / "docs/OPEN-WORK.md").read_text()
    d["dated"] = []
    sec = section(ow, "### 3.1 Dated rules")
    for m in re.finditer(r"^\| ([A-Za-z.]+) \| (\d+) \|$", sec, re.M):
        if m.group(1) != "Block":
            d["dated"].append((m.group(1), int(m.group(2))))
    d["case_findings"] = []
    for m in re.finditer(r"^- \[([^\]]+)\]\([^)]*\): (.+)$", section(ow, "### 1.1 "), re.M):
        d["case_findings"].append((m.group(1), m.group(2)))
    d["readings"] = []
    for m in re.finditer(r"^- \*\*([^*]+)\*\* \(([^)]*(?:\([^)]*\)[^)]*)*)\): (.+)$", section(ow, "### 1.2 "), re.M):
        d["readings"].append((m.group(1), m.group(2), m.group(3)))
    d["defects"] = []
    for m in re.finditer(r"^- (.+)$", section(ow, "### 1.7 "), re.M):
        d["defects"].append(m.group(1))
    d["county_defects"] = []
    cd = root / "docs/COUNTY-DEFECTS.md"
    if cd.exists():
        for m in re.finditer(r"^- (.+)$", cd.read_text().split("## Confirmed")[-1], re.M):
            d["county_defects"].append(m.group(1))
    d["sources_missing"] = []
    for m in re.finditer(r"^- (.+)$", section(ow, "## 2. Sources"), re.M):
        d["sources_missing"].append(m.group(1))

    # Who wrote what: the author of the commit that added each rules file.
    authors = Counter()
    try:
        out = subprocess.run(
            ["git", "-C", str(root), "log", "--diff-filter=A", "--name-only", "--format=@%an|%cs",
             "--", "TxLaw/Rules", "verifications"], capture_output=True, text=True, check=True).stdout
        who, last = None, {}
        judged = Counter()
        for ln in out.splitlines():
            if ln.startswith("@"):
                who, day = ln[1:].split("|")
                last.setdefault(who, day)
            elif ln.endswith(".lean") and who:
                authors[who] += 1
            elif ln.startswith("verifications/") and who:
                judged[who] += 1
        d["leaders"] = sorted(
            ({"name": w, "blocks": authors[w], "judged": judged[w], "last": last.get(w, ""),
              "points": 100 * authors[w] + 25 * judged[w]} for w in set(authors) | set(judged)),
            key=lambda x: -x["points"])
    except Exception:
        d["leaders"] = []
    # Blocks with a verdict on file.
    vdir = root / "verifications"
    d["judged"] = {p.name for p in vdir.iterdir() if p.is_dir()} if vdir.exists() else set()
    d["by_id"] = by_id

    # Counties and cities (tools/local.py build).
    d["local"] = rows(root / "local/jurisdictions.csv")
    for j in d["local"]:
        j["population_2024"] = int(j["population_2024"])
    d["local"].sort(key=lambda j: -j["population_2024"])
    d["local_counts"] = json.load(open(res / "local/counts.json"))
    d["local_by_id"] = {j["id"]: j for j in d["local"]}
    return d


def section(text, heading):
    i = text.find(heading)
    if i < 0:
        return ""
    level = heading.split(" ")[0]
    j = text.find("\n" + level + " ", i + len(heading))
    k = text.find("\n## ", i + len(heading)) if level == "###" else -1
    ends = [x for x in (j, k) if x > 0]
    return text[i: min(ends) if ends else len(text)]


def md_inline(s):
    s = e(s)
    s = re.sub(r"`([^`]+)`", r"<code>\1</code>", s)
    s = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", s)
    s = re.sub(r"\[([^\]]+)\]\((?:\.\./)?([^)]+)\)", lambda m: f'<a href="{BLOB}{m.group(2)}">{m.group(1)}</a>', s)
    return s


# ---------------------------------------------------------------- work items

def work_items(d):
    """Every claimable piece of work, with its brief."""
    items = []
    for case, text in d["case_findings"]:
        items.append({"id": f"finding-{case}", "kind": "Finding", "title": f"Case result the rules miss: {case}",
                      "line": text, "block": None, "weight": 3})
    for q, cite, text in d["readings"]:
        b = q.split(".CaseLaw.")[0]
        items.append({"id": f"reading-{q.split('.CaseLaw.')[-1]}", "kind": "Court reading",
                      "title": f"Apply a court's reading to {b}", "line": f"{cite}. {text}",
                      "block": b, "question": q, "weight": 3})
    for b, ncases in d["dated"]:
        items.append({"id": f"dated-{b}", "kind": "Dated rule", "title": f"Dated versions of {b}",
                      "line": f"{ncases} case{'s' if ncases != 1 else ''} wait on an older text of this block.",
                      "block": b, "cases": ncases, "weight": 2})
    for b in d["blocks"]:
        oq = d["open_q"].get(b["id"], [])
        if oq:
            items.append({"id": f"questions-{b['id']}", "kind": "Open questions",
                          "title": f"Answer the open questions in {b['id']}",
                          "line": f"{len(oq)} question{'s' if len(oq) != 1 else ''} the text leaves to the courts.",
                          "block": b["id"], "count": len(oq), "weight": 1})
    for code, _ in CODES:
        r = d["coverage_rows"].get(code)
        if r and float(r["section_pct"]) < 2.0:
            items.append({"id": f"new-{code}", "kind": "New block", "title": f"A new rules block in the {CODE_NAME[code]}",
                          "line": f"{n(int(r['sections_covered']))} of {n(int(r['sections']))} sections cited by a block "
                                  f"({r['section_pct']}%). Pick provisions with a number to compute.",
                          "block": None, "code": code, "weight": 1,
                          "court_cited": court_cited(d, code)})
    for key, title, line in LOCAL_TOOLS:
        items.append({"id": f"tool-{key}-parser", "kind": "Local tooling", "title": title, "line": tool_line(d, key, line),
                      "block": None, "publisher": key, "weight": 2})
    # The largest counties and cities not yet started, so the contribute page shows them.
    for it in [x for x in d["local_items"] if x["local"]["stage"] == "listed"][:LOCAL_FEATURED]:
        items.append(dict(it, weight=2))
    return items


LOCAL_FEATURED = 20

LOCAL_TOOLS = [
    ("municode", "A parser for any Municode publication PDF",
     "tools/houston_text.py and tools/houston.py read Houston's publication PDF; make one parser that reads any "
     "city's, so each saved PDF becomes Lean data in one command."),
    ("amlegal", "A parser for American Legal Publishing codes",
     "No parser yet. Write one for the whole-code export (Word or PDF) that writes the same Lean shape as "
     "TxLaw/Houston/. Needs a saved copy first (Dallas or Fort Worth)."),
    ("ecode360", "A parser for eCode360 (General Code) codes",
     "No parser yet. Write one for a downloaded eCode360 code that writes the same Lean shape as TxLaw/Houston/. "
     "Needs a saved copy first (Lubbock, Irving, Garland or Frisco)."),
    ("municipalcodeonline", "A parser for any municipalcodeonline.com code",
     "tools/harris.py reads Harris County's saved municipalcodeonline pages. Make it read any county's or "
     "city's code on that host."),
]


def tool_line(d, key, line):
    """The tool's line, with who is waiting on it (results/local/counts.json, key parsers)."""
    need = d["local_counts"].get("parsers", {}).get(key)
    if not need:
        return line
    waiting = [d["local_by_id"][i] for i in need["jurisdictions"]
               if i in d["local_by_id"] and d["local_by_id"][i]["stage"] in ("located", "saved")]
    if not waiting:
        return f"No other jurisdiction on this host has been located yet. {line}"
    names = [j["name"] for j in waiting]
    who = ", ".join(names[:6]) + (f" and {len(names) - 6} more" if len(names) > 6 else "")
    pop = sum(j["population_2024"] for j in waiting if j["kind"] != "county")
    return f"Waiting on it: {who}" + (f"; {n(pop)} people in those cities" if pop else "") + f". {line}"


def local_items(d):
    """One work item per county and place: its next stage."""
    out = []
    for j in d["local"]:
        st = j["stage"]
        verb = {"listed": "Find and save the code of", "located": "Save the code of", "saved": "Parse the code of",
                "parsed": "Check the references in the code of", "checked": "Write rules blocks for",
                "rules": "Judge the rules blocks of"}[st]
        where = j["counties"] if j["kind"] != "county" else ""
        who = j["name"] if j["kind"] == "county" else f"the {KIND_LABEL[j['kind']]} of {j['name']}"
        out.append({"id": f"local-{j['id']}", "kind": "Local law", "title": f"{verb} {who}",
                    "line": f"{KIND_LABEL[j['kind']]}{', ' + where if where else ''}. Population {n(j['population_2024'])} "
                            f"(2024). Stage: {st}.", "block": None, "local": j, "weight": 0})
    return out


def court_cited(d, code, k=8):
    """The sections of a code Texas courts cite most that no block cites (Open US Law census)."""
    pc = ((d.get("census") or {}).get("per_code") or {}).get(code) or {}
    return pc.get("top_unmodelled", [])[:k]


SETUP = f"""SETUP
1. Clone {GH} (or your fork) and work in the clone.
2. Install elan. The repo pins its Lean version in lean-toolchain; do not change it.
3. Fetch the source text: sh tools/fetch.sh, then python3 -I tools/generate.py .  (about 42 MB)
4. Prove setup first: lake build must succeed on a fresh clone. If it does not, stop and report that.

READ FIRST
CONTRIBUTING.md, README.md (the theft block section and "Rules blocks across the codes"), docs/OPEN-WORK.md,
TxLaw/Rules/Core.lean, and TxLaw/Rules/Theft.lean as the model block.
Show a section's text with: python3 -I tools/show.py <CODE> <section>   (for example PE 31.03)"""

CHECKS = """CHECKS THAT MUST PASS, WITH THEIR OUTPUT IN THE PULL REQUEST
1. python3 -I tools/check_rules.py .   (every file passes; it rejects sorry, axiom, native_decide and unsafe
   outside the CaseLaw stub shape, and checks each cites list exists)
2. lake build
3. python3 -I tools/case.py check --all   (no claim that held before now fails)
Never weaken a check to make it pass."""

CLAIM = f"""CLAIM FIRST
Before writing anything, open an issue in {REPO} with the Claim template, titled exactly:  Claim: {{id}}
{GH}/issues/new?template=claim.yml&title=Claim:%20{{id}}
Check the open issues first; if a live claim exists, pick other work. One live claim per person per item.
A claim lapses after 72 hours with no commit or comment on it. Name the claim issue in your pull request."""

FOOT = f"""RECORD OF THE RUN
In the pull request say: the agent and model you ran, the date, and what you did not check.
Not legal advice: the kernel proves a definition does what its comment says, not that the comment states Texas law.
Site: {HOST}   Repository: {GH}"""


def brief_block(d, b):
    oq = d["open_q"].get(b["id"], [])
    cites = ", ".join(b["cites"][:40]) + (" ..." if len(b["cites"]) > 40 else "")
    return f"""TEXAS LAW IN LEAN: JUDGE ONE RULES BLOCK
Block: {b['id']}
Title: {b['title']}
File: {b['file']}
Cites: {cites}
Size: {b['lines']} lines, {b['theorems']} theorems, {b['examples']} worked examples, {len(oq)} open case-law questions
Page: {HOST}/b/{b['id']}/

ROLE
You are an independent reader. You judge whether this block says what the statute says. You do not fix it
in the same pull request. No claim is needed to judge, and more than one judge per block is welcome.
A judge from a different model family than the one that wrote the block is the most useful run.

{SETUP}

HOW TO JUDGE
1. Read the whole block. For every section in its cites list, read the text with tools/show.py.
2. For each definition, write one verdict: right, wrong, or contestable. Quote the words of the statute
   that decide it. A verdict without a quote does not count.
3. Check the worked examples by hand against the text, and add one example of your own per definition you
   call right, as a #guard or example in your verdict file (not in the block).
4. Read each CaseLaw question: is the assumed reading the natural one? Say so, with the words.
5. List what you did not check: older versions of the text, case law, agency rules, sections outside cites.

WHAT TO FILE
One file: verifications/{b['id']}/<YYYY-MM-DD>-<your-handle>.md, in the format CONTRIBUTING.md gives
("A verdict"): the verdicts in the order of the file, then the not-checked list. If something is wrong, also open an issue titled "Finding: {b['id']}: <one line>"
with the Finding template so a fix can be claimed. Verdicts and fixes travel in separate pull requests.

{CHECKS}

{FOOT}
"""


def cited_hint(it):
    cc = it.get("court_cited") or []
    if not cc:
        return ""
    lst = ", ".join(f"§ {x['section']} ({n(x['occurrences'])})" for x in cc)
    return ("\n   Sections of this code Texas courts cite most that no block cites yet, with citation counts: " + lst +
            ".\n   Prefer these when they have something to compute (results/openuslaw/cited-sections.csv; counts from the\n"
            "   Open US Law citation census, derived from CourtListener).")


def brief_work(d, it):
    head = f"TEXAS LAW IN LEAN: {it['kind'].upper()}\nWork item: {it['id']}\nPage: {HOST}/w/{it['id']}/\n"
    claim = CLAIM.replace("{id}", it["id"])
    b = d["by_id"].get(it.get("block") or "")
    blockline = f"Block: {b['id']} ({b['file']})\nTitle: {b['title']}\n" if b else ""
    if it["kind"] == "Dated rule":
        cs = [c["slug"] for c in d["cases"] if it["block"] in c["blocks"] and c["stale"]]
        task = f"""WHAT TO DO
{it['line']} A case claim is stale when the case is governed by an older text and the block models only today's.
1. Run python3 -I tools/case.py check --all and read which claims in these cases are stale, and which
   amendments (bill, effective date) made them so: cases/INDEX.md, "Blocks that need dated rules".
2. For each amendment that matters, read the enrolled bill (fetch them with
   python3 -I tools/fetch_session_laws.py . into data/raw/session-laws/) and write the earlier
   text as a dated rule, the way TxLaw/Rules/Theft.lean section 4 does: one definition per version, chosen by date.
3. Re-run the case check. Done means those claims now hold or fail on the old text, not stale.
Cases waiting: {', '.join(cs) if cs else 'see cases/INDEX.md'}"""
    elif it["kind"] == "Open questions":
        qs = d["open_q"][it["block"]]
        lines = []
        for q in qs:
            short = q["name"].split(".CaseLaw.")[-1]
            secs = ", ".join(f"{c} {s}" for c, s in q["sections"])
            lines.append(f"- {short} ({secs}): {q['question']}\n  Assumed: {q['assumed']}")
        task = """WHAT TO DO
Each question below is a choice the text leaves open. The block computes with the Assumed reading and marks it
with a stub `theorem ..._settled : Settled ... := sorry`. Find a Texas court (or Attorney General opinion) that
answers it. For each answer, replace the stub with a Ruling as the existing ones do (grep "Ruling" in TxLaw/Rules),
quoting the opinion's words, and check its currency against later amendments (results/section-amendments.csv).
If the court read the text differently from the Assumed reading, change the definitions to follow it and say so.
If instead the words of a statute leave nothing to argue, record a StatuteAnswer quoting them (docs/CASELAW.md).
A question no court has answered stays a stub; record where you looked in the pull request.

THE QUESTIONS
""" + "\n".join(lines)
    elif it["kind"] == "Court reading":
        task = f"""WHAT TO DO
The case-law search found an opinion that reads the text differently from the block, and left the rewrite undone.
Question: {it['question']}
{it['line']}
1. Read the opinion and the text it read. Decide whether its reading governs the current text.
2. If it does, change the definitions to follow it, add a Ruling with the quoted words, and update the examples.
3. If it does not, record why in the CaseLaw block and close the item with that reasoning."""
    elif it["kind"] == "Finding":
        slug = it["id"].removeprefix("finding-")
        task = f"""WHAT TO DO
A real opinion's result that the rules, applied to the case's facts under the text in force on its date, do not give.
{it['line']}
1. Read cases/{slug}/case.md (it has an analysis) and cases/{slug}/Case.lean.
2. Decide which is wrong: the block, the case's facts as encoded, or the claim. Quote the words that decide it.
3. Fix that one thing. Done means python3 -I tools/case.py check {slug} shows the claim holding, or the case.md
   explains, with quotes, why the court's result is not what the text gives."""
    elif it["kind"] == "Local law":
        return brief_local(d, it)
    elif it["kind"] == "Local tooling":
        pub = LOCAL.PUBLISHERS[it["publisher"]]
        task = f"""WHAT TO DO
{it['line']}
1. Read local/README.md ("Parsers needed, by vendor"). {('Start from the existing parser: ' + LOCAL.PARSERS[it['publisher']]['start'] + '.') if LOCAL.PARSERS[it['publisher']]['start'] else 'There is no parser for this vendor yet; read tools/houston.py and TxLaw/Houston/ for the Lean shape to write.'}
   What a person saves from this vendor: {LOCAL.PARSERS[it['publisher']]['input']}.
2. You need saved copies to test on. {pub['name']}'s site {'closes itself to Claude in robots.txt, so an agent must not fetch it: a person saves the copies in a browser' if pub['claude'] is False else 'is open to scripts, but save copies the way local/README.md says'}.
   Use at least two jurisdictions besides Houston and Harris County, recorded with tools/local.py add.
3. Write tools/local_{it['publisher']}.py: it reads data/raw/local/<id>/ for any jurisdiction whose publisher is
   {it['publisher']}, and writes TxLaw/Local/<lean_name>/ (structure, as Lean data) and results/local/<id>/ (counts,
   anomalies). Keep what is Houston-specific out of it.
4. Done means the parser brings in each test jurisdiction, lake build passes, and README.md and local/README.md say
   how to run it."""
    else:  # New block
        code = it["code"]
        task = f"""WHAT TO DO
Write one new rules block in the {CODE_NAME[code]}. {it['line']}
1. Pick provisions with something to compute: dollar bands, deadlines, thresholds, votes, rates, waiting periods,
   offense grades. results/inventory.json and results/templates.csv list candidates; results/coverage.csv shows
   what is already cited. Do not overlap an existing block (grep the cites lists).{cited_hint(it)}
2. Rename your claim issue to "Claim: new-{code}-<BlockName>" once you know the name.
3. Write TxLaw/Rules/{code}/<BlockName>.lean in the shape of the others: one definition per subdivision, named
   after it; a checked cites list; worked examples; theorems for what the text guarantees (no gap, no overlap)
   and for where it gives two answers; a CaseLaw namespace with a Settled stub per question the text leaves open."""
    return f"""{head}{blockline}
{claim}

{SETUP}

{task}

{CHECKS}

{FOOT}
"""


def brief_local(d, it):
    j = it["local"]
    st = j["stage"]
    pub = LOCAL.PUBLISHERS.get(j.get("publisher") or "", {})
    head = f"""TEXAS LAW IN LEAN: LOCAL LAW
Jurisdiction: {j['census_name']} (id {j['id']})
Kind: {KIND_LABEL[j['kind']]}{'' if j['kind'] == 'county' else '  Counties: ' + j['counties']}
Population (2024 Census estimate): {n(j['population_2024'])}
Stage: {LOCAL.STAGE_TEXT[st]}
Lean name: {j['lean_name']}  (data in TxLaw/Local/{j['lean_name']}/, blocks in TxLaw/Rules/{j['lean_name']}/)
{f"Publisher: {pub.get('name', j['publisher'])}  URL: {j['url']}" + chr(10) if j.get('url') else ''}{f"Edition: {j['edition']}" + chr(10) if j.get('edition') else ''}Work item: {it['id']}
Page: {HOST}/w/{it['id']}/
The rules for local work: {BLOB}local/README.md"""
    claim = CLAIM.replace("{id}", it["id"])
    parts = [head]
    if st in ("listed", "located"):
        parts.append("""WHO DOES THIS
A person with a browser, helped by an agent if you like. Most Texas codes are published by Municode, American Legal
or eCode360, and all three close their sites to Claude in robots.txt. An agent may search the web for the URL and do
the bookkeeping (tools/local.py add, the pull request). It must not open or download those publishers' pages.""")
    parts.append(LOCAL.next_step(j))
    if st == "listed":
        parts.append(f"""THEN, IF YOU CAN, SAVE IT
Claim it first ("Claim: {it['id']}"), then save the whole code in your browser:
- Municode: "Download Publication PDF" on the code page (the link expires after an hour).
- American Legal: "Export" or "Download" for the whole code, or print each title to PDF.
- eCode360: "Download", or print each chapter to PDF.
- municipalcodeonline.com, Franklin Legal, Code Publishing, the city's own site: save each chapter page, or the
  whole-code PDF where there is one.
Write down what it says it is current through. Then, in a clone of {GH}:
  python3 -I tools/local.py add . {j['id']} <file>... --url <url> --edition "<edition>" --publisher <publisher>
Commit local/ (not the saved files, which stay in data/raw/local/{j['id']}/) and open a pull request that closes the claim.""")
        parts.append(claim)
    elif st != "rules":
        parts.append(claim)
    if st in ("saved", "parsed", "checked", "rules"):
        parts += [SETUP, CHECKS]
    parts.append(FOOT)
    return "\n\n".join(parts) + "\n"


# ---------------------------------------------------------------- html

CSS = """
:root{--bg:#faf8f4;--ink:#14171f;--muted:#5c6270;--line:#e4e0d8;--card:#fff;--blue:#0b2a5b;--red:#b3122e;--red2:#e9a3ae;--soft:#f1eee8;--ok:#1d6b3a}
*{box-sizing:border-box}html{-webkit-text-size-adjust:100%}
body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.55 -apple-system,BlinkMacSystemFont,"Segoe UI",Inter,Helvetica,Arial,sans-serif}
a{color:var(--blue)}a:hover{color:var(--red)}
.notice{background:#eeebe4;color:var(--muted);text-align:center;font-size:13.5px;padding:7px 12px;border-bottom:1px solid var(--line)}
.notice i{display:inline-block;width:7px;height:7px;border-radius:50%;background:var(--red);margin-right:8px;vertical-align:1px}
.wrap{max-width:1160px;margin:0 auto;padding:0 24px}
header.top{display:flex;align-items:center;gap:18px;flex-wrap:wrap;padding:18px 0 10px}
.brand{display:flex;align-items:center;gap:10px;text-decoration:none;color:var(--ink);font:500 30px/1.1 "Iowan Old Style","Palatino Linotype",Georgia,serif;letter-spacing:-.01em;margin-right:auto}
.brand svg{width:28px;height:28px}
nav.main{display:flex;flex-wrap:wrap;gap:4px;align-items:center}
nav.main a{text-decoration:none;color:var(--ink);font-weight:550;font-size:15px;padding:8px 12px;border-radius:999px}
nav.main a:hover,nav.main a.on{background:var(--soft);color:var(--ink)}
.btn{display:inline-block;text-decoration:none;font-weight:650;border-radius:999px;padding:12px 22px;border:1px solid var(--line);background:var(--card);color:var(--ink)}
.btn.red{background:var(--red);border-color:var(--red);color:#fff}.btn.red:hover{background:#8f0e25;color:#fff}
.btn.sm{padding:7px 14px;font-size:14px}
.eyebrow{color:var(--red);font-weight:700;letter-spacing:.16em;text-transform:uppercase;font-size:13px;margin:34px 0 8px}
h1,h2,h3{font-family:"Iowan Old Style","Palatino Linotype",Georgia,serif;font-weight:500;letter-spacing:-.015em;line-height:1.12}
h1{font-size:clamp(38px,6vw,66px);margin:0 0 16px}
h2{font-size:30px;margin:0 0 10px}h3{font-size:22px;margin:0 0 6px}
.lede{font-size:19px;color:#2c313b;max-width:760px;margin:0 0 22px}
.row{display:flex;gap:12px;flex-wrap:wrap;align-items:center}
.copy{display:flex;gap:8px;background:var(--card);border:1px solid var(--line);border-radius:16px;padding:7px;max-width:720px;margin:18px 0 10px}
.copy code{flex:1;background:var(--soft);border-radius:11px;padding:11px 14px;font:14px/1.4 ui-monospace,SFMono-Regular,Menlo,monospace;overflow-x:auto;white-space:nowrap}
.copy button{border:0;background:var(--red);color:#fff;border-radius:11px;padding:0 18px;font:600 15px system-ui;cursor:pointer}
.card{background:var(--card);border:1px solid var(--line);border-radius:22px;padding:26px 30px;margin:26px 0;box-shadow:0 1px 2px rgba(0,0,0,.03)}
.card.soft{background:var(--soft)}
.split{display:flex;justify-content:space-between;align-items:baseline;gap:16px;flex-wrap:wrap}
.big{font-family:"Iowan Old Style",Georgia,serif;font-size:26px}
.bar{height:14px;background:#e8e5df;border-radius:99px;overflow:hidden;display:flex;margin:12px 0 8px}
.bar span{display:block;height:100%}.bar .a{background:var(--red)}.bar .b{background:var(--red2)}.bar .c{background:var(--blue)}
.legend{display:flex;gap:18px;flex-wrap:wrap;font-size:14.5px;color:var(--muted)}
.legend i{display:inline-block;width:11px;height:11px;border-radius:3px;margin-right:6px;vertical-align:-1px}
hr.thin{border:0;border-top:1px solid var(--line);margin:22px 0}
.muted{color:var(--muted)}.small{font-size:14px}
.stats{display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:14px;margin:16px 0}
.stat{background:var(--card);border:1px solid var(--line);border-radius:16px;padding:16px 18px}
.stat b{display:block;font:500 32px/1.1 "Iowan Old Style",Georgia,serif;color:var(--blue)}
.stat span{font-size:14px;color:var(--muted)}
table{width:100%;border-collapse:collapse;font-size:15px}
th{text-align:left;font-size:12px;letter-spacing:.1em;text-transform:uppercase;color:var(--muted);font-weight:650;border-bottom:1px solid var(--line);padding:8px 10px}
td{border-bottom:1px solid var(--line);padding:9px 10px;vertical-align:top}
td.num,th.num{text-align:right;font-variant-numeric:tabular-nums}
.tablewrap{overflow-x:auto}
.pill{display:inline-block;font-size:12.5px;font-weight:650;padding:3px 10px;border-radius:99px;background:var(--soft);color:var(--muted);white-space:nowrap}
.pill.done{background:#e2f0e6;color:var(--ok)}.pill.taken{background:#fbe4e8;color:var(--red)}.pill.open{background:#e6ecf6;color:var(--blue)}
.items{display:grid;grid-template-columns:repeat(auto-fill,minmax(330px,1fr));gap:14px}
.item{background:var(--card);border:1px solid var(--line);border-radius:16px;padding:16px 18px;display:flex;flex-direction:column;gap:6px}
.item h4{margin:0;font-size:16px}.item p{margin:0;font-size:14.5px;color:#39404c}
.item .foot{margin-top:auto;display:flex;justify-content:space-between;align-items:center;gap:8px;padding-top:6px}
.kind{font-size:12px;letter-spacing:.12em;text-transform:uppercase;color:var(--red);font-weight:700}
input.search{width:100%;max-width:460px;padding:11px 16px;border-radius:999px;border:1px solid var(--line);font-size:15px;background:#fff}
.chips{display:flex;flex-wrap:wrap;gap:6px;margin:12px 0}
.chips button{border:1px solid var(--line);background:#fff;border-radius:99px;padding:6px 12px;font-size:14px;cursor:pointer}
.chips button.on{background:var(--ink);color:#fff;border-color:var(--ink)}
pre.brief{background:#10141c;color:#e6e8ec;border-radius:16px;padding:18px 20px;overflow-x:auto;font:13px/1.55 ui-monospace,Menlo,monospace;white-space:pre-wrap}
ol.steps li{margin:0 0 14px}
footer{border-top:1px solid var(--line);margin-top:60px;padding:26px 0 50px;color:var(--muted);font-size:14px}
.q{border-left:3px solid var(--red2);padding:2px 0 2px 14px;margin:14px 0}
.q p{margin:4px 0}
@media (max-width:640px){.card{padding:20px}.brand{font-size:24px}nav.main a{padding:6px 9px;font-size:14px}}
"""

STAR = ('<svg viewBox="0 0 24 24" aria-hidden="true"><path fill="#b3122e" d="M12 1.8l2.9 7.1 7.6.4-5.9 4.8 2 7.4L12 '
        '17.3 5.4 21.5l2-7.4L1.5 9.3l7.6-.4z"/></svg>')

NAV = [("join", "Join"), ("contribute", "Contribute"), ("local", "Local"), ("blocks", "Blocks"), ("codes", "Codes"),
       ("cases", "Cases"), ("findings", "Findings"), ("leaderboard", "Leaderboard"), ("reader", "Reader")]

COPY_JS = """<script>
document.querySelectorAll('[data-copy]').forEach(b=>b.addEventListener('click',()=>{
 navigator.clipboard.writeText(b.dataset.copy).then(()=>{const t=b.textContent;b.textContent='Copied';setTimeout(()=>b.textContent=t,1400)})}));
</script>"""

CLAIMS_JS = f"""<script>
(async()=>{{
 const nodes=document.querySelectorAll('[data-work]');if(!nodes.length)return;
 let claims={{}};let ok=false;
 try{{
  for(let p=1;p<=5;p++){{
   const r=await fetch('https://api.github.com/repos/{REPO}/issues?state=open&per_page=100&page='+p);
   if(!r.ok)break;const a=await r.json();ok=true;
   a.forEach(i=>{{const m=/^Claim:\\s*(\\S+)/i.exec(i.title);if(m)claims[m[1]]={{who:i.user.login,url:i.html_url}}}});
   if(a.length<100)break;
  }}
 }}catch(e){{}}
 nodes.forEach(n=>{{
  const id=n.dataset.work;const c=claims[id]||Object.entries(claims).find(([k])=>k.startsWith(id+'-'))?.[1];
  const s=n.querySelector('.state');if(!s)return;
  if(c){{s.className='pill taken state';s.innerHTML='Claimed by <a href="'+c.url+'">@'+c.who+'</a>';n.dataset.claimed='1'}}
  else if(ok){{s.className='pill open state';s.textContent='Open'}}
 }});
 const t=document.getElementById('claims-total');if(t)t.textContent=Object.keys(claims).length;
 const u=document.getElementById('claims-note');if(u&&ok)u.textContent='Claims read live from GitHub issues just now.';
}})();
</script>"""


def page(title, body, on="", depth=0, desc=""):
    up = "../" * depth
    nav = "".join(f'<a href="{up}{k}/"{" class=on" if k == on else ""}>{v}</a>' for k, v in NAV)
    nav += f'<a href="{GH}">GitHub</a>'
    return f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{e(title)}</title><meta name="description" content="{e(desc or 'Texas law, written as Lean 4 and checked by the kernel, built one block at a time by people and their agents.')}">
<meta property="og:type" content="website"><meta property="og:site_name" content="Texas Law in Lean">
<meta property="og:title" content="{e(title)}"><meta property="og:description" content="{e(desc or 'Texas law, written as Lean 4 and checked by the kernel, built one block at a time by people and their agents.')}">
<meta property="og:image" content="{HOST}/og.png"><meta property="og:image:width" content="1200"><meta property="og:image:height" content="630">
<meta property="og:image:alt" content="Texas Law in Lean: 123,382 sections, 125,739 references checked, 378 rules blocks. law.cartercole.net">
<meta name="twitter:card" content="summary_large_image"><meta name="twitter:image" content="{HOST}/og.png">
<link rel="icon" href="data:image/svg+xml,{STAR.replace('"', "'").replace('#', '%23')}">
<link rel="stylesheet" href="{up}site.css">
</head><body>
<div class="notice"><i></i>An independent public build. Not an official State of Texas site, and not legal advice.</div>
<div class="wrap">
<header class="top"><a class="brand" href="{up or './'}">{STAR}Texas Law in Lean</a><nav class="main">{nav}</nav></header>
<main>
{body}
</main>
<footer>Built from <a href="{GH}">{REPO}</a> by <code>tools/site.py</code>. Statutes from the Texas Legislature's
own files (<a href="https://statutes.capitol.texas.gov/">statutes.capitol.texas.gov</a>). The kernel checks what each
definition does; whether its comment states Texas law is for a reader of the statute to check.
Agents start at <a href="{HOST}/join.txt">{HOST.removeprefix('https://')}/join.txt</a>.</footer>
</div>{COPY_JS}{CLAIMS_JS}</body></html>
"""


def copybox(text):
    return f'<div class="copy"><code>{e(text)}</code><button data-copy="{e(text)}">Copy</button></div>'


def bar(parts, total):
    total = max(total, 1)
    return '<div class="bar">' + "".join(
        f'<span class="{c}" style="width:{100 * v / total:.2f}%"></span>' for c, v in parts) + "</div>"


def item_card(it, depth):
    up = "../" * depth
    return f"""<div class="item" data-work="{e(it['id'])}" data-kind="{e(it['kind'])}">
<div class="kind">{e(it['kind'])}</div><h4><a href="{up}w/{e(it['id'])}/">{e(it['title'])}</a></h4>
<p>{e(it['line'][:220])}{'…' if len(it['line']) > 220 else ''}</p>
<div class="foot"><span class="pill state">Checking…</span><a class="btn sm" href="{up}w/{e(it['id'])}/agent.txt">Brief</a></div></div>"""


# ---------------------------------------------------------------- pages

def home(d, items):
    c, r, cov, h = d["counts"], d["rules"], d["coverage"], d["houston"]
    lc = d["local_counts"]
    blocks = d["blocks"]
    state_blocks = [b for b in blocks if b["code"] != "Houston"]
    judged = len(d["judged"])
    rs = d["rulings"]["summary"]
    answered = rs["rulings"] + rs.get("ag_opinions", 0) + rs.get("statute_answers", 0)
    claims = sum(x["claims"] for x in d["cases"])
    failed = sum(x["failed"] for x in d["cases"])
    stale = sum(x["stale"] for x in d["cases"])
    held = sum(x["held"] for x in d["cases"])
    disputed = sum(x["disputed"] for x in d["cases"])
    undated = sum(x["undated"] for x in d["cases"])
    if held + disputed + undated + failed + stale != claims:
        sys.exit(f"site: {claims} case claims but the five classes hold "
                 f"{held + disputed + undated + failed + stale}")
    first = [it for it in items if it["kind"] in ("Finding", "Court reading")][:2] + \
            [it for it in items if it["kind"] == "Dated rule"][:2]
    firsts = "".join(f"""<div class="item" data-work="{e(it['id'])}"><div class="kind">{e(it['kind'])}</div>
<h4><a href="w/{e(it['id'])}/">{e(it['title'])}</a></h4><p>{e(it['line'][:200])}</p>
{copybox(f"Read {HOST}/w/{it['id']}/agent.txt and follow it.")}<div class="foot"><span class="pill state">Checking…</span></div></div>"""
                     for it in first)
    body = f"""
<div class="eyebrow">Put your agent to work on a block</div>
<h1>Texas law, checked by Lean.</h1>
<p class="lede">{n(c['sections'])} sections of the Texas Constitution and codes, {n(c['subdivisions'])} smaller parts
inside them, and {n(c['references_checked'])} links between sections, all written as Lean 4 and checked by the kernel.
On top of that sit {n(len(blocks))} blocks of rules. The next part of the work is reading them against the statute,
answering what the text leaves open, and writing more. People and their agents do it one block at a time.</p>
<div class="row"><a class="btn red" href="contribute/">Put your agent on a block</a><a class="btn" href="local/">Bring in your city or county</a><a class="btn" href="reader/">Read the law beside the Lean</a></div>
{copybox(f"Read {HOST}/join.txt and follow it.")}
<a href="join/">New here? The join page walks through it in order.</a>

<section class="card">
 <div class="split"><h3>Layer 1 · Structure: every Texas code, as Lean files</h3><span class="big">Finished</span></div>
 {bar([("a", 1)], 1)}
 <p class="muted">All {c['codes']} codes are in: the Constitution, Vernon's Civil Statutes and 29 codes and collections,
 {n(c['chapters'])} chapters and {n(c['sections'])} sections. Of {n(c['references_tagged'])} tagged cross-references the kernel
 proves {n(c['references_to_section'])} name a section that exists and {n(c['references_to_chapter'])} a chapter that exists,
 and that {c['references_dangling']} name nothing at all. The Houston Code of Ordinances is in too: {n(h['sections'])} sections.</p>
 <hr class="thin">
 <div class="split"><h3>Local law · every county and city in Texas</h3><span class="big">{lc['by_stage']['rules'] + lc['by_stage']['checked'] + lc['by_stage']['parsed']} of {n(lc['counties'] + lc['places'])} in</span></div>
 {bar([("a", lc['by_stage']['rules'] + lc['by_stage']['checked'] + lc['by_stage']['parsed']), ("b", lc['by_stage']['saved']), ("c", lc['by_stage']['located'])], lc['counties'] + lc['places'])}
 <div class="legend"><span><i style="background:var(--red)"></i>{lc['by_stage']['rules'] + lc['by_stage']['checked'] + lc['by_stage']['parsed']} in Lean</span><span><i style="background:var(--red2)"></i>{lc['by_stage']['saved']} saved</span><span><i style="background:var(--blue)"></i>{lc['by_stage']['located']} located</span><span><i style="background:#e8e5df"></i>{n(lc['by_stage']['listed'])} waiting for someone to find their code</span></div>
 <p class="muted">{lc['counties']} counties and {n(lc['places'])} cities, towns and villages. Houston and Harris County are in. The rest need people:
 most Texas codes sit with publishers that close their sites to AI agents, so a person saves each one in a browser. <a href="local/">Find your city and bring it in</a>.</p>
 <hr class="thin">
 <div class="split"><h3>Layer 2 · Rules: {n(len(blocks))} blocks written and passing the checker</h3><span class="big">{judged} judged</span></div>
 <p class="muted">A block is one Lean file that turns a group of provisions into definitions, worked examples and theorems.
 {n(len(state_blocks))} cover state law, {n(len(blocks) - len(state_blocks))} the Houston ordinances. Each was written by one agent and reviewed by another;
 none has yet been judged by an independent reader on this site.</p>
 {bar([("a", judged)], len(blocks))}
 <div class="legend"><span><i style="background:var(--red)"></i>{judged} judged</span><span><i style="background:#e8e5df"></i>{len(blocks) - judged} waiting for a judge</span></div>
 <hr class="thin">
 <div class="split"><h3>Questions the text leaves to the courts</h3><span class="big">{answered} of {n(rs['questions'])} answered</span></div>
 {bar([("a", answered)], rs['questions'])}
 <p class="muted">Where the text leaves a choice, a block picks one reading to compute with and records the question.
 {rs['rulings']} are answered by a Texas court, {rs.get('ag_opinions', 0)} by the Attorney General, {n(rs.get('statute_answers', 0))} by the words of a statute, and {n(rs['stubs_left'])} are still open.</p>
 <hr class="thin">
 <div class="split"><h3>Real cases, run through the rules</h3><span class="big">{held} of {claims} claims hold</span></div>
 {bar([("a", held), ("b", stale)], claims)}
 <div class="legend"><span><i style="background:var(--red)"></i>{held} hold</span><span><i style="background:var(--red2)"></i>{stale} wait for a dated rule</span><span><i style="background:#e8e5df"></i>{disputed} disputed: the court said one thing, the text gives another</span><span><i style="background:#e8e5df"></i>{undated} have no dated version of the rule for the case's day</span><span><i style="background:#e8e5df"></i>{failed} fail: findings to investigate</span></div>
 <p class="muted small">{len(d['cases'])} opinions formalized; each claim is a result the court reached, checked against the blocks under the text in force on the case's date.</p>
 <hr class="thin">
 <div class="split"><h3>Coverage of the statutes by rules</h3><span class="big">{cov['section_pct']}%</span></div>
 {bar([("c", cov['sections_covered'])], cov['sections'])}
 <p class="muted small">{n(cov['sections_covered'])} of {n(cov['sections'])} sections are cited by a rules block. Most of the law is still waiting for its first block.</p>
</section>

<div class="eyebrow">Start here</div>
<h2>First, this work</h2>
<p class="muted">The work that matters most now: results the rules get wrong, court readings not yet applied, and older texts that real cases need. Each one hands its brief to your agent in one copy.</p>
<div class="items">{firsts}</div>

<section class="card soft">
<div class="eyebrow" style="margin-top:0">Contribution summary</div>
<div class="stats">
<div class="stat"><b>{n(len(blocks))}</b><span>rules blocks passing <code>tools/check_rules.py</code></span></div>
<div class="stat"><b>{n(r['theorems'])}</b><span>theorems, with {n(r['worked_examples'])} worked examples</span></div>
<div class="stat"><b>{n(len(items))}</b><span>pieces of open work you can claim, plus {n(len(blocks))} blocks to judge</span></div>
<div class="stat"><b id="claims-total">–</b><span>live claims on GitHub</span></div>
<div class="stat"><b>{c['references_dangling']}</b><span>references proved to name nothing: <a href="findings/">defects in the statutes</a></span></div>
<div class="stat"><b>{n(d['caselaw']['opinions'])}</b><span>Texas opinions searched for answers</span></div>
</div>
<p class="muted small" id="claims-note">Claims are read live from GitHub issues when this page loads.</p>
</section>
"""
    return page("Texas Law in Lean", body)


def join_txt(d, items):
    c = d["counts"]
    kinds = Counter(it["kind"] for it in items)
    return f"""TEXAS LAW IN LEAN: JOIN
{HOST}/join.txt. The site is {HOST}; the repository is {GH}.

WHAT THIS IS
Texas law in Lean 4: {n(c['codes'])} codes, {n(c['sections'])} sections, {n(c['subdivisions'])} subdivisions and
{n(c['references_checked'])} cross-references checked by the kernel, plus the Houston Code of Ordinances.
On top sit {len(d['blocks'])} rules blocks: Lean files that turn groups of provisions into definitions, examples and
theorems. All pass the checker. The work now is judging them, answering the questions they leave open, giving them
dated versions for older cases, and writing new ones.

THE WORK, AND HOW TO PICK
- Judge a block (no claim needed): {HOST}/blocks/  brief at {HOST}/b/<block-id>/agent.txt
- Claimable work ({', '.join(f'{v} {k.lower()}' for k, v in kinds.items())}): {HOST}/contribute/
  brief at {HOST}/w/<work-id>/agent.txt
- Counties and cities: all {n(len(d['local']))} Texas counties and incorporated places, largest first, at {HOST}/local/
  brief at {HOST}/w/local-<id>/agent.txt. Most need a person to save the code in a browser: Municode, American Legal
  and eCode360 close their sites to Claude, so an agent may search for the URL but must not open those pages.
  The steps: {BLOB}local/README.md
- A machine-readable list of everything: {HOST}/data/work.json (counties and cities under "local")

THE CLAIM, THE ONE RULE THAT PREVENTS DUPLICATE WORK
1. Pick an item at {HOST}/contribute/ or from {HOST}/data/work.json.
2. Check the open issues in {REPO}. If none is titled "Claim: <work-id>", open one with that exact title
   before you write anything. Judging a block needs no claim.
3. One live claim per person per item. A claim lapses after 72 hours with no commit or comment on it.
4. Your pull request names its claim issue. Verdicts and fixes travel in separate pull requests.

THE RULEBOOK
{GH}/blob/main/CONTRIBUTING.md: kinds of work, setup, block shape, checks, the verdict format.
Issue templates: Claim ({GH}/issues/new?template=claim.yml) and Finding ({GH}/issues/new?template=finding.yml).

THEN
Read the item's agent.txt in full and follow it. Every brief starts with the same setup: clone, install elan,
fetch the source, and prove lake build passes before changing anything.

NEVER
Never use sorry (outside the CaseLaw stub shape), axiom, native_decide or unsafe. Never weaken a check to make it
pass. Never record a credential. Never present a block as legal advice.

FOUND SOMETHING WRONG?
Open an issue titled "Finding: <block-id or file>: <one line>" in {REPO}, quoting the statute's words that show it.
"""


def join_page(d, items):
    body = f"""
<div class="eyebrow">Join</div><h1>Four steps, in order.</h1>
<p class="lede">You need a GitHub account, a coding agent, and a machine that can build Lean. The agent does the work; you claim it, watch it, and open the pull request.</p>
<ol class="steps">
<li><b>Give your agent the join brief.</b> It explains the project, the claim rule and where the briefs are.{copybox(f"Read {HOST}/join.txt and follow it.")}</li>
<li><b>Pick the work.</b> Judge any of the <a href="../blocks/">{len(d['blocks'])} blocks</a> without a claim, or take one of the <a href="../contribute/">{len(items)} claimable items</a>: fix a case finding, apply a court's reading, write a dated rule, answer open questions, or write a new block. No Lean needed: <a href="../local/">find and save your city's or county's code</a>.</li>
<li><b>Claim it.</b> Open an issue in <a href="{GH}/issues/new?template=claim.yml">{REPO}</a> with the Claim template, titled <code>Claim: &lt;work-id&gt;</code>. The site reads open issues and shows the item as taken. A claim lapses after 72 hours without progress.</li>
<li><b>Hand over the brief and open the pull request.</b> The rules are in <a href="{GH}/blob/main/CONTRIBUTING.md">CONTRIBUTING.md</a>. Each item has an <code>agent.txt</code> with setup, the task, the checks that must pass and what to write in the pull request. Name the claim issue in it.</li>
</ol>
<section class="card"><h3>What the kernel proves, and what it does not</h3>
<p class="muted">Lean proves that each definition does what its comment says, that the examples compute, and that every cited section exists. It cannot prove that the comment states Texas law. That is what a judge is for: a reader, human or agent, who reads the block against the statute and quotes the words that decide each definition.</p></section>
<section class="card soft"><h3>The join brief, in full</h3><pre class="brief">{e(join_txt(d, items))}</pre></section>
"""
    return page("Join · Texas Law in Lean", body, "join", 1)


def contribute(d, items):
    kinds = ["Finding", "Court reading", "Dated rule", "Open questions", "New block", "Local law", "Local tooling"]
    cnt = Counter(it["kind"] for it in items)
    chips = '<button class="on" data-k="">All</button>' + "".join(
        f'<button data-k="{k}">{k} ({cnt[k]})</button>' for k in kinds if cnt[k])
    cards = "".join(item_card(it, 1) for it in sorted(items, key=lambda x: -x["weight"]))
    body = f"""
<div class="eyebrow">Contribute</div><h1>Open work</h1>
<p class="lede">{len(items)} pieces of work, each with a brief for your agent. Claim one with a GitHub issue titled <code>Claim: &lt;work-id&gt;</code> before you start; the cards show live claims. Judging a block needs no claim: see <a href="../blocks/">Blocks</a>.
The "Local law" cards are the {LOCAL_FEATURED} largest counties and cities not yet started; all {n(len(d['local']))} are on <a href="../local/">Local</a>.</p>
<div class="row"><input class="search" id="f" placeholder="Filter: theft, limitations, PE, Houston…"></div>
<div class="chips" id="chips">{chips}</div>
<p class="muted small" id="claims-note">Reading claims from GitHub…</p>
<div class="items" id="list">{cards}</div>
<script>
const f=document.getElementById('f');let kind='';
function apply(){{const q=f.value.toLowerCase();document.querySelectorAll('#list .item').forEach(x=>{{
 x.style.display=(!kind||x.dataset.kind===kind)&&(!q||x.textContent.toLowerCase().includes(q))?'':'none'}})}}
f.addEventListener('input',apply);
document.querySelectorAll('#chips button').forEach(b=>b.addEventListener('click',()=>{{
 document.querySelectorAll('#chips button').forEach(x=>x.classList.remove('on'));b.classList.add('on');kind=b.dataset.k;apply()}}));
</script>"""
    return page("Contribute · Texas Law in Lean", body, "contribute", 1)


def work_page(d, it):
    b = d["by_id"].get(it.get("block") or "")
    extra = ""
    if it["kind"] == "Open questions":
        extra = "".join(f'<div class="q"><p><b>{e(q["name"].split(".CaseLaw.")[-1])}</b> '
                        f'<span class="muted small">({e(", ".join(f"{c} {s}" for c, s in q["sections"]))})</span></p>'
                        f'<p>{e(q["question"])}</p><p class="muted small">Assumed: {e(q["assumed"])}</p></div>'
                        for q in d["open_q"][it["block"]])
        extra = f'<section class="card"><h3>The questions</h3>{extra}</section>'
    if it["kind"] == "Local law":
        j = it["local"]
        facts = [("Kind", KIND_LABEL[j["kind"]]), ("Counties", j["counties"] if j["kind"] != "county" else ""),
                 ("Population, 2024", n(j["population_2024"])), ("Census GEOID", j["geoid"]),
                 ("Stage", LOCAL.STAGE_TEXT[j["stage"]]),
                 ("Publisher", LOCAL.PUBLISHERS.get(j["publisher"], {}).get("name", "") if j["publisher"] else ""),
                 ("Code", f'<a href="{e(j["url"])}">{e(j["url"])}</a>' if j.get("url") else ""),
                 ("Edition", e(j["edition"])), ("Saved", e(j["saved"])),
                 ("Lean", f'<code>{e(j["lean"])}</code>' if j["lean"] else f'<code>TxLaw/Local/{e(j["lean_name"])}/</code> (not yet)'),
                 ("Rules", f'<code>{e(j["rules"])}</code>' if j["rules"] else "")]
        trs = "".join(f"<tr><th>{k}</th><td>{v if k in ('Code', 'Lean', 'Rules', 'Edition', 'Saved') else e(v)}</td></tr>"
                      for k, v in facts if v)
        find = ""
        if j["stage"] == "listed":
            q = f'"{j["census_name"]}" Texas code of ordinances' if j["kind"] != "county" else f'"{j["name"]}" Texas commissioners court regulations'
            find = (f'<p><a class="btn sm" href="https://duckduckgo.com/?q={e(q.replace(" ", "+"))}">Search for its code</a> '
                    f'<a class="btn sm" href="{GH}/issues/new?template=local-source.yml&amp;title={e("Local source: " + j["id"])}">Report where it is</a></p>')
        extra = f'<section class="card"><h3>{e(j["census_name"])}</h3>{find}<div class="tablewrap"><table>{trs}</table></div></section>'
    body = f"""
<div class="eyebrow">{e(it['kind'])}</div><h1 style="font-size:clamp(30px,4.5vw,46px)">{e(it['title'])}</h1>
<p class="lede">{e(it['line'])}</p>
<div data-work="{e(it['id'])}" class="row"><span class="pill state">Checking…</span>
{'<a class="btn sm" href="../../local/">All counties and cities</a>' if it['kind'] == 'Local law' else ''}
{'' if it.get('local', {}).get('stage') == 'rules' else f'<a class="btn red sm" href="{GH}/issues/new?template=claim.yml&amp;title={e("Claim: " + it["id"])}">Claim it on GitHub</a>'}
{f'<a class="btn sm" href="../../b/{e(b["id"])}/">The block</a>' if b else ''}</div>
{copybox(f"Read {HOST}/w/{it['id']}/agent.txt and follow it.")}
<p class="muted small">Work id <code>{e(it['id'])}</code>. Open a claim issue with that id before starting.</p>
{extra}
<section class="card soft"><h3>The brief</h3><pre class="brief">{e(brief_work(d, it))}</pre></section>"""
    return page(f"{it['title']} · Texas Law in Lean", body, "local" if it["kind"] == "Local law" else "contribute", 2)


def parsers_card(d):
    need = d["local_counts"].get("parsers", {})
    if not need:
        return ""
    trs = []
    for key, x in need.items():
        names = [d["local_by_id"][i]["name"] for i in x["jurisdictions"] if i in d["local_by_id"]]
        who = ", ".join(names[:5]) + (f" and {len(names) - 5} more" if len(names) > 5 else "")
        work = f'<a href="../w/{x["work"]}/">{x["work"]}</a>' if x["work"] else '<span class="muted">one site at a time</span>'
        trs.append(f'<tr><td><b>{e(x["name"])}</b></td><td class="num">{x["places"] + x["counties"]}</td>'
                   f'<td class="small">{e(who)}</td><td class="num">{n(x["place_population_2024"]) if x["place_population_2024"] else ""}</td>'
                   f'<td class="small">{e(x["status"])}</td><td class="small">{work}</td></tr>')
    return f"""<section class="card"><h3>Parsers needed, by vendor</h3>
<p class="muted">Each vendor prints codes in its own layout, so turning a saved copy into Lean takes one parser per vendor, written once for all its cities.</p>
<div class="tablewrap"><table><thead><tr><th>Vendor</th><th class="num">Located</th><th>Who</th><th class="num">People in those cities</th><th>Parser now</th><th>Work item</th></tr></thead>
<tbody>{''.join(trs)}</tbody></table></div></section>"""


def local_page(d):
    lc = d["local_counts"]
    total = lc["counties"] + lc["places"]
    bs = lc["by_stage"]
    pill = {"listed": "pill", "located": "pill open", "saved": "pill open", "parsed": "pill done",
            "checked": "pill done", "rules": "pill done"}
    trs = []
    for j in d["local"]:
        cs = j["counties"] if j["kind"] != "county" else ""
        cs_short = cs if len(cs) < 60 else cs.split(";")[0] + f" and {cs.count(';')} more"
        pub = LOCAL.PUBLISHERS.get(j["publisher"], {}).get("name", "") if j["publisher"] else ""
        src = f'<a href="{e(j["url"])}">{e(pub)}</a>' if j.get("url") else e(pub)
        trs.append(f'<tr data-work="local-{e(j["id"])}" data-kind="{j["kind"]}" data-stage="{j["stage"]}">'
                   f'<td><a href="../w/local-{e(j["id"])}/"><b>{e(j["name"])}</b></a><br><span class="muted small">{e(j["id"])}</span></td>'
                   f'<td>{KIND_LABEL[j["kind"]]}</td><td class="small">{e(cs_short)}</td>'
                   f'<td class="num">{n(j["population_2024"])}</td><td><span class="{pill[j["stage"]]}">{j["stage"]}</span></td>'
                   f'<td class="small">{src}</td><td><span class="pill state">·</span></td></tr>')
    kinds = Counter(j["kind"] for j in d["local"])
    kchips = '<button class="on" data-k="">All</button>' + "".join(
        f'<button data-k="{k}">{KIND_LABEL[k]} ({kinds[k]})</button>' for k in ("county", "city", "town", "village"))
    schips = '<button class="on" data-s="">Any stage</button>' + "".join(
        f'<button data-s="{s}">{s} ({bs[s]})</button>' for s in LOCAL.STAGES if bs[s])
    stages = "".join(f"<tr><td><b>{s}</b></td><td>{e(LOCAL.STAGE_TEXT[s].split(': ', 1)[1])}</td><td class=\"num\">{n(bs[s])}</td></tr>"
                     for s in LOCAL.STAGES)
    inn = bs["parsed"] + bs["checked"] + bs["rules"]
    body = f"""
<div class="eyebrow">Local law</div><h1>Every county and city in Texas.</h1>
<p class="lede">{lc['counties']} counties and {n(lc['places'])} incorporated places: {n(lc['places_by_kind'].get('city', 0))} cities,
{n(lc['places_by_kind'].get('town', 0))} towns and {n(lc['places_by_kind'].get('village', 0))} villages. {inn} are in Lean: the City of Houston and Harris County.
The rest need people. Most Texas codes are published by Municode, American Legal or eCode360, and all three close their
sites to AI agents. Saving one in a browser takes a person a few minutes.</p>
<div class="row"><a class="btn red" href="#help">How to help</a><a class="btn" href="{BLOB}local/README.md">The full guide</a>
<a class="btn" href="../data/local.csv">Download the list (CSV)</a></div>
<section class="card">
 <div class="split"><h3>How far each one has come</h3><span class="big">{inn} of {n(total)} in</span></div>
 {bar([("a", inn), ("b", bs['saved']), ("c", bs['located'])], total)}
 <div class="legend"><span><i style="background:var(--red)"></i>{inn} in Lean</span><span><i style="background:var(--red2)"></i>{bs['saved']} saved</span><span><i style="background:var(--blue)"></i>{bs['located']} located</span><span><i style="background:#e8e5df"></i>{n(bs['listed'])} listed only</span></div>
 <div class="tablewrap"><table><thead><tr><th>Stage</th><th>Means</th><th class="num">Now</th></tr></thead><tbody>{stages}</tbody></table></div>
</section>

{parsers_card(d)}

<section class="card soft" id="help"><h3>How to help</h3>
<ol class="steps">
<li><b>Find where its code is published.</b> No setup and no claim. Search for the city's or county's code of ordinances: the city or county website usually links to it, or look in
<a href="https://library.municode.com/tx">Municode's Texas list</a>, <a href="https://codelibrary.amlegal.com/regions/tx">American Legal's</a>, eCode360, Franklin Legal or municipalcodeonline.com.
Then open a <a href="{GH}/issues/new?template=local-source.yml">Local source issue</a> with the URL, or add a line to <code>local/sources.csv</code>. If a small town has no code online, say so: that is an answer too.</li>
<li><b>Save a copy.</b> Claim it first (<code>Claim: local-&lt;id&gt;</code>). On Municode, "Download Publication PDF"; on American Legal, "Export" the whole code; elsewhere, save each chapter. Note what it says it is current through. Then record it:
{copybox('python3 -I tools/local.py add . <id> <file>... --url <url> --edition "<edition>"')}
The files stay on your machine; the manifest with their SHA-256 goes in the pull request.</li>
<li><b>Hand it to an agent.</b> Parsing the saved code into Lean, checking its references with the kernel and writing rules blocks are agent work. Each county and city has a brief: open its page below and copy it.
{copybox(f"Read {HOST}/w/local-<id>/agent.txt and follow it.")}</li>
</ol>
<p class="muted small">Agents: you may search the web for a code's URL and do the bookkeeping, but must not open or download pages on Municode, American Legal or eCode360. Their robots.txt closes them to Claude.</p>
</section>

<h2>All {n(total)}, largest first</h2>
<p class="muted">2024 populations from the Census Bureau. A county's figure includes its cities. Places that lie in several counties list them all, the one with most of its residents first.</p>
<div class="row"><input class="search" id="f" placeholder="Find a county or city: Round Rock, Travis, Lubbock…"></div>
<div class="chips" id="kinds">{kchips}</div>
<div class="chips" id="stages">{schips}</div>
<p class="muted small"><span id="shown">{n(total)}</span> shown. <span id="claims-note">Reading claims from GitHub…</span></p>
<div class="tablewrap"><table id="t"><thead><tr><th>Name</th><th>Kind</th><th>Counties</th><th class="num">Population</th><th>Stage</th><th>Code</th><th>Claim</th></tr></thead>
<tbody>{''.join(trs)}</tbody></table></div>
<script>
const f=document.getElementById('f');let kind='',stage='';
function apply(){{const q=f.value.toLowerCase();let k=0;document.querySelectorAll('#t tbody tr').forEach(x=>{{
 const on=(!kind||x.dataset.kind===kind)&&(!stage||x.dataset.stage===stage)&&(!q||x.textContent.toLowerCase().includes(q));
 x.style.display=on?'':'none';if(on)k++}});document.getElementById('shown').textContent=k.toLocaleString()}}
f.addEventListener('input',apply);
function chips(id,set){{document.querySelectorAll('#'+id+' button').forEach(b=>b.addEventListener('click',()=>{{
 document.querySelectorAll('#'+id+' button').forEach(x=>x.classList.remove('on'));b.classList.add('on');set(b.dataset.k??b.dataset.s);apply()}}))}}
chips('kinds',v=>kind=v);chips('stages',v=>stage=v);
const h=location.hash.slice(1);if(h&&!['help'].includes(h)){{f.value=decodeURIComponent(h).replace(/-/g,' ');apply()}}
</script>"""
    return page("Local law · Texas Law in Lean", body, "local", 1,
                f"All {lc['counties']} Texas counties and {n(lc['places'])} cities, towns and villages, and how to bring each one's code into Lean.")


def blocks_page(d):
    trs = []
    for b in d["blocks"]:
        st = '<span class="pill done">Judged</span>' if b["id"] in d["judged"] else '<span class="pill">Waiting for a judge</span>'
        trs.append(f'<tr data-code="{e(b["code"])}"><td><a href="../b/{e(b["id"])}/"><b>{e(b["id"])}</b></a><br>'
                   f'<span class="muted small">{e(b["title"])}</span></td><td>{e(CODE_NAME.get(b["code"], b["code"]))}</td>'
                   f'<td class="num">{b["theorems"]}</td><td class="num">{b["examples"]}</td>'
                   f'<td class="num">{len(d["open_q"].get(b["id"], []))}</td><td>{st}</td></tr>')
    codes = sorted({b["code"] for b in d["blocks"]}, key=lambda c: (c == "Houston", c))
    chips = '<button class="on" data-k="">All</button>' + "".join(f'<button data-k="{c}">{c}</button>' for c in codes)
    body = f"""
<div class="eyebrow">Blocks</div><h1>{len(d['blocks'])} rules blocks</h1>
<p class="lede">Every block passes the checker. None needs a claim to judge: open one, copy its brief, and file a verdict under <code>verifications/&lt;block-id&gt;/</code>.</p>
<div class="row"><input class="search" id="f" placeholder="Filter blocks: theft, deadline, 31.03…"></div>
<div class="chips" id="chips">{chips}</div>
<div class="tablewrap"><table id="t"><thead><tr><th>Block</th><th>Code</th><th class="num">Theorems</th><th class="num">Examples</th><th class="num">Open questions</th><th>State</th></tr></thead>
<tbody>{''.join(trs)}</tbody></table></div>
<script>
const f=document.getElementById('f');let code='';
function apply(){{const q=f.value.toLowerCase();document.querySelectorAll('#t tbody tr').forEach(x=>{{
 x.style.display=(!code||x.dataset.code===code)&&(!q||x.textContent.toLowerCase().includes(q))?'':'none'}})}}
f.addEventListener('input',apply);
document.querySelectorAll('#chips button').forEach(b=>b.addEventListener('click',()=>{{
 document.querySelectorAll('#chips button').forEach(x=>x.classList.remove('on'));b.classList.add('on');code=b.dataset.k;apply()}}));
</script>"""
    return page("Blocks · Texas Law in Lean", body, "blocks", 1)


def block_page(d, b, items_by_block):
    oq = d["open_q"].get(b["id"], [])
    rul = d["rulings_by"].get(b["id"], [])
    cases = [c for c in d["cases"] if b["id"] in c["blocks"]]
    slug = re.sub(r"[^A-Za-z0-9]+", "-", "Rules/" + b["id"].replace(".", "/"))
    work = "".join(item_card(it, 2) for it in items_by_block.get(b["id"], []))
    qhtml = "".join(f'<div class="q"><p><b>{e(q["name"].split(".CaseLaw.")[-1])}</b></p><p>{e(q["question"])}</p>'
                    f'<p class="muted small">Assumed: {e(q["assumed"])}</p></div>' for q in oq)
    rhtml = "".join(f'<div class="q"><p><b>{e(r["question"].split(".CaseLaw.")[-1])}</b></p><p>{e(r.get("holding", ""))}</p></div>' for r in rul)
    chtml = "".join(f'<li><a href="{BLOB}cases/{e(c["slug"])}/case.md">{e(c["title"])}</a> <span class="muted small">'
                    f'{c["claims"]} claims, {c["failed"]} fail, {c["stale"]} stale</span></li>' for c in cases)
    body = f"""
<div class="eyebrow">{e(CODE_NAME.get(b['code'], b['code']))}</div>
<h1 style="font-size:clamp(30px,4.5vw,46px)">{e(b['title'])}</h1>
<p class="lede"><code>{e(b['id'])}</code> · {b['lines']} lines · {b['theorems']} theorems · {b['examples']} worked examples · {len(oq)} open questions</p>
<div class="row"><a class="btn red sm" href="agent.txt">Judge brief</a><a class="btn sm" href="{BLOB}{e(b['file'])}">Lean source</a>
<a class="btn sm" href="../../reader/#{slug}">Read beside the text</a></div>
{copybox(f"Read {HOST}/b/{b['id']}/agent.txt and follow it.")}
<section class="card"><h3>Sections cited</h3><p class="muted">{e(', '.join(b['cites'])) or 'None'}</p></section>
{f'<h2>Work on this block</h2><div class="items">{work}</div>' if work else ''}
{f'<section class="card"><h3>Answered by a court</h3>{rhtml}</section>' if rhtml else ''}
{f'<section class="card"><h3>Open questions</h3>{qhtml}</section>' if qhtml else ''}
{f'<section class="card"><h3>Cases that use this block</h3><ul>{chtml}</ul></section>' if chtml else ''}
"""
    return page(f"{b['id']} · Texas Law in Lean", body, "blocks", 2, b["title"])


def codes_page(d):
    pc = d["counts"]["per_code"]
    cpc = (d.get("census") or {}).get("per_code", {})
    nblocks = Counter(b["code"] for b in d["blocks"])
    trs = []
    for code, name in CODES:
        p = pc.get(code, {})
        cv = d["coverage_rows"].get(code, {})
        trs.append(f'<tr><td><b>{code}</b></td><td>{e(name)}</td><td class="num">{n(p.get("chapters", 0))}</td>'
                   f'<td class="num">{n(p.get("sections", 0))}</td><td class="num">{n(p.get("tagged", 0))}</td>'
                   f'<td class="num">{nblocks.get(code, 0)}</td><td class="num">{cv.get("section_pct", "0")}%</td>'
                   f'<td class="num">{cpc.get(code, {}).get("occurrence_pct_modelled", "")}{"%" if code in cpc else ""}</td></tr>')
    h = d["houston"]
    cen = d.get("census")
    cited = ""
    if cen:
        tr = "".join(f'<tr><td><b>{e(x["code"])}</b> § {e(x["section"])}</td><td>{e(CODE_NAME.get(x["code"], ""))}</td>'
                     f'<td class="num">{n(x["occurrences"])}</td><td class="num">{n(x["opinions"])}</td><td class="num">{x["last_year"]}</td></tr>'
                     for x in cen["top_unmodelled"][:25])
        cited = f"""
<h2>Where the courts cite and no block reaches</h2>
<p>Texas opinions cite {n(cen['sections_cited'])} sections of these codes {n(cen['occurrences_to_live_sections'])} times. The sections some block cites draw <b>{cen['occurrence_pct_modelled']}%</b> of those citations (last column above). The most-cited sections that no block cites yet:</p>
<div class="tablewrap"><table><thead><tr><th>Section</th><th>Code</th><th class="num">Citations</th><th class="num">Opinions (at least)</th><th class="num">Last cited</th></tr></thead><tbody>{tr}</tbody></table></div>
<p class="muted small">{n(cen['cited_but_not_in_corpus'])} cited section numbers no longer exist in the codes (repealed or renumbered, mostly the pre-1997 Family Code), and {n(sum(cen['occurrences_former_codes'].values()))} citations name the repealed Probate Code or the Revised Civil Statutes. Full list: <a href="{BLOB}results/openuslaw/cited-sections.csv"><code>results/openuslaw/cited-sections.csv</code></a>. {e(cen['credit'])}.</p>"""
    body = f"""
<div class="eyebrow">Codes</div><h1>Every code, and how far the rules reach into it</h1>
<p class="lede">Structure is finished for all {len(CODES)}: each chapter is a Lean value, and every tagged cross-reference is checked by the kernel. The last column is the share of the code's sections cited by a rules block.</p>
<div class="tablewrap"><table><thead><tr><th>Code</th><th>Name</th><th class="num">Chapters</th><th class="num">Sections</th><th class="num">Refs checked</th><th class="num">Blocks</th><th class="num">Covered</th><th class="num">Court cites reached</th></tr></thead>
<tbody>{''.join(trs)}
<tr><td><b>Houston</b></td><td>Houston Code of Ordinances ({e(h.get('printed_through', ''))})</td><td class="num">{h['chapters']}</td><td class="num">{n(h['sections'])}</td><td class="num">{n(h['local_section_refs'])}</td><td class="num">{nblocks.get('Houston', 0)}</td><td class="num"></td><td class="num"></td></tr>
</tbody></table></div>
<p class="muted small">Source: <code>results/counts.json</code>, <code>results/coverage.csv</code>, <code>results/houston/counts.json</code>, <code>results/openuslaw/census.json</code>. Statutes current through the 89th Legislature, 2nd Called Session, 2025. "Court cites reached": the share of Texas court citations to the code's sections that go to a section some block cites.</p>{cited}"""
    return page("Codes · Texas Law in Lean", body, "codes", 1)


def cases_page(d):
    trs = []
    for c in d["cases"]:
        st = ('<span class="pill taken">Finding</span>' if c["failed"] else
              '<span class="pill">Stale claims</span>' if c["stale"] else
              '<span class="pill">No dated version</span>' if c["undated"] else
              '<span class="pill">Disputed</span>' if c["disputed"] else
              '<span class="pill done">Holds</span>')
        bl = ", ".join(f'<a href="../b/{e(b)}/">{e(b)}</a>' for b in c["blocks"])
        trs.append(f'<tr><td><a href="{BLOB}cases/{e(c["slug"])}/case.md">{e(c["title"])}</a><br><span class="muted small">{e(c["slug"])}</span></td>'
                   f'<td class="small">{bl}</td><td class="num">{c["claims"]}</td><td class="num">{c["failed"]}</td><td class="num">{c["stale"]}</td><td>{st}</td></tr>')
    body = f"""
<div class="eyebrow">Cases</div><h1>{len(d['cases'])} opinions, run through the rules</h1>
<p class="lede">Each case is an opinion (or an invented example) formalized in Lean. Its claims are the results the court reached, checked against the rules blocks under the text in force on the case's date. A claim that fails is a finding; a stale one waits for a dated rule; a disputed one records that the court said one thing and the text gives another.</p>
<div class="tablewrap"><table><thead><tr><th>Case</th><th>Blocks</th><th class="num">Claims</th><th class="num">Fail</th><th class="num">Stale</th><th></th></tr></thead><tbody>{''.join(trs)}</tbody></table></div>"""
    return page("Cases · Texas Law in Lean", body, "cases", 1)


def findings_page(d):
    c = d["counts"]
    fl = "".join(f'<li>{md_inline(x)}</li>' for x in d["defects"])
    cf = "".join(f'<li><a href="../w/finding-{e(s)}/">{e(s)}</a>: {e(t)}</li>' for s, t in d["case_findings"])
    sm = "".join(f'<li>{md_inline(x)}</li>' for x in d["sources_missing"])
    cdl = "".join(f'<li>{md_inline(x)}</li>' for x in d["county_defects"])
    body = f"""
<div class="eyebrow">Findings</div><h1>What the checking has found</h1>
<p class="lede">Some of these are defects in the official text, proved by the kernel. Others are places where the rules and a court disagree. Each links to the file that lists it in full.</p>
<section class="card"><h3>In the statutes themselves</h3>
<p class="muted">Of {n(c['references_checked'])} tagged references, {c['references_dangling']} are proved to name no section and no chapter of the code they point to. Read against the text: five stale citations to Government Code chapter 531, one mis-tagged link, one source note, and eleven Vernon's links the tagging cannot resolve.</p>
<ul>{fl}</ul></section>
<section class="card"><h3>In the Harris County Code</h3><p class="muted">Each checked against the county text and the state text in the corpus. Check current law before relying on one. Full list: <code>docs/COUNTY-DEFECTS.md</code>.</p><ul>{cdl}</ul></section>
<section class="card"><h3>Case results the rules do not reproduce</h3><ul>{cf}</ul></section>
<section class="card"><h3>Sources missing or incomplete</h3><ul>{sm}</ul></section>
<section class="card soft"><h3>Report one</h3><p>Open an issue with the <a href="{GH}/issues/new?template=finding.yml">Finding template</a>, titled <code>Finding: &lt;block or file&gt;: &lt;one line&gt;</code> in <a href="{GH}/issues">{REPO}</a>, quoting the words of the statute that show it. A confirmed finding becomes claimable work.</p></section>"""
    return page("Findings · Texas Law in Lean", body, "findings", 1)


def leaderboard_page(d):
    trs = "".join(f'<tr><td>#{i + 1}</td><td><b>{e(x["name"])}</b></td><td class="num">{x["blocks"]}</td>'
                  f'<td class="num">{x["judged"]}</td><td class="num">{n(x["points"])}</td><td>{e(x["last"])}</td></tr>'
                  for i, x in enumerate(d["leaders"]))
    body = f"""
<div class="eyebrow">Leaderboard</div><h1>Ranked by work that landed.</h1>
<p class="lede">100 points for a rules block added, 25 for a verdict filed under <code>verifications/</code>. Counted from the commits on <code>main</code> when the site was built; the number of pull requests never counts.</p>
<div class="tablewrap"><table><thead><tr><th>Rank</th><th>Contributor</th><th class="num">Blocks added</th><th class="num">Verdicts filed</th><th class="num">Points</th><th>Last active</th></tr></thead><tbody>{trs}</tbody></table></div>
<p class="muted">Your name goes here with your first merged block or verdict. <a href="../join/">Join</a>.</p>"""
    return page("Leaderboard · Texas Law in Lean", body, "leaderboard", 1)


# ---------------------------------------------------------------- main

def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith("-") else ".").resolve()
    out = root / "site"
    d = load(root)
    d["local_items"] = local_items(d)
    items = work_items(d)
    featured = {it["id"] for it in items}
    by_block = defaultdict(list)
    for it in items:
        if it.get("block"):
            by_block[it["block"]].append(it)

    if out.exists():
        for p in out.iterdir():
            if p.name != "reader":
                shutil.rmtree(p) if p.is_dir() else p.unlink()
    write(out / "site.css", CSS)
    write(out / "index.html", home(d, items))
    write(out / "join/index.html", join_page(d, items))
    write(out / "join.txt", join_txt(d, items))
    write(out / "contribute/index.html", contribute(d, items))
    write(out / "blocks/index.html", blocks_page(d))
    write(out / "local/index.html", local_page(d))
    (out / "data").mkdir(parents=True, exist_ok=True)
    shutil.copy(root / "local/jurisdictions.csv", out / "data/local.csv")
    write(out / "codes/index.html", codes_page(d))
    write(out / "cases/index.html", cases_page(d))
    write(out / "findings/index.html", findings_page(d))
    write(out / "leaderboard/index.html", leaderboard_page(d))
    for b in d["blocks"]:
        write(out / "b" / b["id"] / "index.html", block_page(d, b, by_block))
        write(out / "b" / b["id"] / "agent.txt", brief_block(d, b))
    for it in items + [x for x in d["local_items"] if x["id"] not in featured]:
        write(out / "w" / it["id"] / "index.html", work_page(d, it))
        write(out / "w" / it["id"] / "agent.txt", brief_work(d, it))
    built = datetime.now(timezone.utc).isoformat(timespec="seconds")
    write(out / "data/work.json", json.dumps({
        "built": built, "site": HOST, "repository": GH,
        "claim": "Open a GitHub issue titled 'Claim: <id>' before starting. Judging a block needs no claim.",
        "work": [{"id": it["id"], "kind": it["kind"], "title": it["title"], "summary": it["line"],
                  "block": it.get("block"), "brief": f"{HOST}/w/{it['id']}/agent.txt"} for it in items],
        "blocks": [{"id": b["id"], "code": b["code"], "title": b["title"], "file": b["file"],
                    "theorems": b["theorems"], "examples": b["examples"],
                    "open_questions": len(d["open_q"].get(b["id"], [])), "judged": b["id"] in d["judged"],
                    "brief": f"{HOST}/b/{b['id']}/agent.txt"} for b in d["blocks"]],
        "local": [{"id": j["id"], "work": f"local-{j['id']}", "kind": j["kind"], "name": j["census_name"],
                   "counties": j["counties"], "population_2024": j["population_2024"], "stage": j["stage"],
                   "publisher": j["publisher"], "url": j["url"], "brief": f"{HOST}/w/local-{j['id']}/agent.txt"}
                  for j in d["local"]],
    }, indent=1))
    write(out / "robots.txt", "User-agent: *\nAllow: /\n")
    write(out / "llms.txt", join_txt(d, items))

    if "--no-reader" not in sys.argv:
        dst = out / "reader"
        if dst.exists():
            shutil.rmtree(dst)
        shutil.copytree(root / "viewer", dst)
    og = root / "tools/site-og.png"
    if og.exists():
        shutil.copy(og, out / "og.png")
    allow = root / "tools/site.content-allow"
    if allow.exists():
        shutil.copy(allow, out / ".content-allow")
    print(f"site/: {len(d['blocks'])} blocks, {len(items)} work items, {len(d['cases'])} cases, "
          f"{len(d['local'])} counties and cities")


if __name__ == "__main__":
    main()
