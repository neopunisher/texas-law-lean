#!/usr/bin/env python3
"""docs/OPEN-WORK.md: everything ambiguous, missing or left to do, in one place.

    python3 -I tools/open_work.py <project root>

Reads what the other tools write and changes nothing else:
  data/derived/caselaw/questions.json, rulings.json   (tools/caselaw_dump.lean)
  results/caselaw-search.json                          (the case-law search of 2026-12-11)
  results/caselaw-rulings.json                         (tools/check_rulings.py)
  cases/*/report.json                                  (tools/case.py check --all)
  results/rules.csv, coverage.csv, court-rules.json, dangling-refs.csv, ...
and scans TxLaw/Rules for "**A choice" comments, written to results/choices.csv.
Run the producing tools first for current numbers.
"""
import collections
import csv
import datetime
import json
import pathlib
import re
import sys


def rows(path):
    with open(path, newline="") as f:
        return list(csv.DictReader(f))


def n(x):
    return f"{x:,}"


def short(name):
    return name.replace("TxLaw.Rules.", "")


def block_of(module):
    return short(module)


def path_of(module):
    return module.replace(".", "/") + ".lean"


def one_line(s, limit=400):
    s = " ".join(str(s).split())
    return s if len(s) <= limit else s[:limit].rsplit(" ", 1)[0] + " …"


def choices(root):
    """Every '**A choice' comment in the rules: file, line, and the comment's sentence."""
    out = []
    for f in sorted((root / "TxLaw" / "Rules").rglob("*.lean")):
        lines = f.read_text().splitlines()
        for i, line in enumerate(lines):
            if "A choice" not in line or "**A choice" not in line:
                continue
            text = " ".join(l.strip() for l in lines[i:i + 4])
            m = re.search(r"\*\*A choice[^*]*\*\*:?\s*(.*)", text)
            out.append({"file": str(f.relative_to(root)), "line": i + 1,
                        "text": one_line(m.group(1) if m else text, 300)})
    return out


def main(root):
    res = root / "results"
    qs = json.load(open(root / "data/derived/caselaw/questions.json"))
    dump = json.load(open(root / "data/derived/caselaw/rulings.json"))
    stubbed = {s["question"] for s in dump["stubs"]}
    rulings = json.load(open(res / "caselaw-rulings.json"))["rulings"]
    ag = {r["question"]: r for r in dump.get("agOpinions", [])}
    search = {x["question"]: x for x in json.load(open(res / "caselaw-search.json"))["questions"]}
    cand_path = root / "data/raw/caselaw/candidates/candidates.json"
    with_cands = set()
    if cand_path.exists():
        with_cands = {q["name"] for q in json.load(open(cand_path)) if q["candidates"]}

    houston = lambda m: ".Houston." in m
    open_qs = [q for q in qs if q["name"] in stubbed]
    state_open = [q for q in open_qs if not houston(q["module"])]
    houston_open = [q for q in open_qs if houston(q["module"])]

    reports = []
    for f in sorted((root / "cases").glob("*/report.json")):
        r = json.load(open(f))
        reports.append((f.parent.name, r))
    claims = [(slug, c) for slug, r in reports for c in r["records"] if c.get("kind") == "claim"]
    status = collections.Counter(c.get("status") for _, c in claims)

    ch = choices(root)
    with open(res / "choices.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["file", "line", "text"])
        w.writeheader()
        w.writerows(ch)
    state_ch = [c for c in ch if "/Houston/" not in c["file"]]

    rules = rows(res / "rules.csv")
    cov = {r["code"]: r for r in rows(res / "coverage.csv") if r["code"] != "ALL"}
    court = json.load(open(res / "court-rules.json"))
    manifest = rows(root / "data/raw/session-laws/manifest.csv") if (root / "data/raw/session-laws/manifest.csv").exists() else []
    missing_bills = [m for m in manifest if m["status"] not in ("fetched", "already here")]
    dup = rows(res / "duplicate-sections.csv")
    dup_kinds = collections.Counter(d["kind"] for d in dup)
    entity_counts = json.load(open(res / "entities/counts.json")) if (res / "entities/counts.json").exists() else {}

    not_applied = [x for x in search.values() if x["outcome"] == "decided, not applied"]
    changed = [r for r in rulings if r["changed"]]
    appeals = [r for r in rulings if r["court"] == "appeals"]
    # the same classes as tools/case.py index
    failing = [(s, c) for s, c in claims if c.get("status") == "fails" and not c.get("stale") and not c.get("uncovered")]
    not_covered = [(s, c) for s, c in claims if c.get("uncovered")]
    stale = [(s, c) for s, c in claims if c.get("stale")]
    holding = [(s, c) for s, c in claims if c.get("status") in ("proved", "computed") and not c.get("stale")]
    disputed = [(s, c) for s, c in claims if c.get("status") == "disputed" and not c.get("stale")]
    classed = len(holding) + len(disputed) + len(failing) + len(stale) + len(not_covered)
    if classed != len(claims):
        sys.exit(f"open_work: {len(claims)} case claims but the five classes hold {classed}; "
                 "a claim has a status this tool does not count")

    L = []
    add = L.append
    today = datetime.date.today().isoformat()
    add("# Open work\n\n")
    add(f"Generated {today} by `python3 -I tools/open_work.py .` from the tools' outputs; "
        "do not edit by hand. Everything ambiguous, missing or left to do in one place: "
        "first what a lawyer should look at, then sources that are missing, then the "
        "engineering work.\n\n")
    add("| | |\n|---|---|\n")
    add(f"| Case results the rules do not reproduce | {len(failing)} |\n")
    add(f"| Court readings that differ from a block, not yet applied | {len(not_applied)} |\n")
    add(f"| Court answers recorded (`Ruling`) | {len(rulings)}: {len(changed)} rewrote a block, {len(appeals)} rest on a court of appeals |\n")
    add(f"| Open questions (`Settled` stubs), state law | {n(len(state_open))} |\n")
    add(f"| Open questions, Houston ordinances | {n(len(houston_open))} |\n")
    add(f"| Interpretive choices marked \"A choice\", state law | {n(len(state_ch))} |\n")
    add(f"| Case claims ({len(claims)}): hold / disputed / fail / stale / no dated version | {len(holding)} / {len(disputed)} / {len(failing)} / {len(stale)} / {len(not_covered)} |\n")
    tot_sec = sum(int(r["sections"]) for r in cov.values())
    cov_sec = sum(int(r["sections_covered"]) for r in cov.values())
    add(f"| Sections a rules block cites | {n(cov_sec)} of {n(tot_sec)} ({100 * cov_sec / tot_sec:.1f}%) |\n\n")

    add("Every block was written by a model and checked by another model. The kernel "
        "proves each definition does what its comment says; it cannot prove the comment "
        "states Texas law. Read a block against the statute before relying on it.\n\n")

    # 1. For a lawyer
    add("## 1. For a lawyer to check\n\n")
    add("### 1.1 Case results the rules do not reproduce\n\n")
    add("A real opinion's result that a block, applied to the case's facts under the text "
        "in force on the case's date, does not give. Each case's `case.md` has an analysis.\n\n")
    for slug, c in failing:
        if c.get("rejected"):
            add(f"- [{slug}](../cases/{slug}/case.md): {one_line(c['label'])} — the court rejected "
                "this result, but the rules give it.\n")
        elif not str(c.get("lhs", "")).strip():
            add(f"- [{slug}](../cases/{slug}/case.md): {one_line(c['label'])} — the rules give "
                "something else (a compound claim; see the case's report).\n")
        else:
            add(f"- [{slug}](../cases/{slug}/case.md): {one_line(c['label'])} — the rules give "
                f"`{one_line(c.get('lhs', ''), 80)}`, the court `{one_line(c.get('rhs', ''), 80)}`.\n")
    if not failing:
        add("None.\n")
    add("\n")

    add("### 1.2 A court read the text differently, and the block does not follow yet\n\n")
    add("Found by the case-law search; the rewrite was left undone because it was too large "
        "to make safely in that pass.\n\n")
    for x in not_applied:
        add(f"- **{short(x['question'])}** ({x['citation']}): {one_line(x['reason'], 600)}\n")
    add("\n")

    add("### 1.3 Answers that rewrote a block\n\n")
    add("The block's first reading was wrong, and its definitions now follow the court. "
        "Check the court's answer still governs the current text (`currency`).\n\n")
    for r in changed:
        add(f"- **{short(r['question'])}**: {r['citation']}. {one_line(r['holding'], 500)}\n")
    add("\n")

    add("### 1.4 Answers that rest on a court of appeals\n\n")
    add("Binding in that district only; another district may disagree, and the Supreme "
        "Court of Texas or Court of Criminal Appeals has not decided.\n\n")
    for r in appeals:
        add(f"- **{short(r['question'])}**: {r['citation']}\n")
    add("\n")

    add("### 1.5 Open questions\n\n")
    add("Questions the text leaves open and no Texas court in the CourtListener slice has "
        "answered. Each block computes with the reading under **Assumed**; the stub "
        "`theorem …_settled : Settled … := sorry` marks it. **Search** says why the "
        "2026-12-11 case-law search left it open. Criminal grading and punishment (PE, "
        "HS, CR), limitation periods, damages caps and deadlines carry the most weight.\n\n")
    by = collections.defaultdict(list)
    for q in state_open:
        by[q["module"]].append(q)
    for m in sorted(by):
        ql = by[m]
        add(f"<details><summary><b>{block_of(m)}</b> ({len(ql)}) — <code>{path_of(m)}</code></summary>\n\n")
        for q in ql:
            secs = ", ".join(f"{c} {s}" for c, s in q["sections"])
            s = search.get(q["name"])
            if s:
                why = one_line(s["reason"], 300)
            elif q["name"] in with_cands:
                why = "not searched"
            else:
                why = "no Texas opinion in the slice cites these sections"
            add(f"- **{q['name'].split('.CaseLaw.')[-1]}** ({secs}): {one_line(q['question'], 600)}\n"
                f"  - Assumed: {one_line(q['assumed'], 400)}\n"
                f"  - Search: {why}\n")
            if q["name"] in ag:
                a = ag[q["name"]]
                add(f"  - Attorney General ({'agrees' if a['agrees'] else 'disagrees'}): "
                    f"{a['citation']}: {one_line(a['holding'], 300)}\n")
        add("\n</details>\n\n")
    hb = collections.Counter(q["module"] for q in houston_open)
    add(f"Houston ordinance blocks: {len(houston_open)} open questions in {len(hb)} blocks "
        "(`TxLaw/Rules/Houston/`); list them with "
        "`grep -rn \"theorem .*: Settled\" TxLaw/Rules/Houston`.\n\n")

    add("### 1.6 Smaller interpretive choices\n\n")
    add(f"{n(len(state_ch))} comments in the state-law blocks mark a reading as "
        "\"**A choice**\" without making it an open question: a boundary day counted or "
        "not, a rounding, which of two overlapping provisions applies. Full list: "
        "`results/choices.csv` (file, line, text). By block, most first:\n\n")
    cc = collections.Counter(c["file"] for c in state_ch)
    add("| Block | Choices |\n|---|---|\n")
    for f, k in cc.most_common(25):
        add(f"| `{f}` | {k} |\n")
    add(f"\n({len(cc)} blocks in all.)\n\n")

    add("### 1.7 Defects in the statutes themselves\n\n")
    add("Found in the official text by the reference checks; a lawyer confirms, the "
        "Legislature fixes.\n\n")
    simple = [("dangling-refs.csv", "tagged references that name no section or chapter (kernel-proved)"),
              ("link-word-mismatch.csv", "links whose words name one code and whose target is another"),
              ("plain-citation-faults.csv", "citations in plain words to a section that does not exist"),
              ("internal-ref-faults.csv", "references to a subsection the cited section does not have"),
              ("link-defects.csv", "links that name a code but no section"),
              ("chapters-sharing-a-number.csv", "chapter files sharing a number with another"),
              ("future-effective.csv", "amendments not yet in effect (most on 2027-04-01)")]
    for fn, what in simple:
        p = res / fn
        if p.exists():
            add(f"- {n(len(rows(p)))} {what}: `results/{fn}`\n")
    add(f"- {n(len(dup))} section labels that occur twice in one code: "
        + ", ".join(f"{k} {v}" for k, v in dup_kinds.most_common())
        + ". `results/duplicate-sections.csv`\n")
    add("- Conflicts the kernel proved inside single sections (two grades for one theft, "
        "increases that may or may not stack, gaps between \"less than\" and \"more "
        "than\"): search the blocks for theorems named `*_differ`, `*_gap`, "
        "`*_two_grades`, or see the tables in the README.\n\n")

    # 2. Missing sources
    add("## 2. Sources missing or incomplete\n\n")
    add("- **Texas Administrative Code**: not fetched. Agency rules carry much of the "
        "detail statutes leave to them.\n")
    add(f"- **Session laws**: {n(len(manifest) - len(missing_bills))} of {n(len(manifest))} "
        "enrolled bills linked from source notes are on disk (`data/raw/session-laws/`); "
        "not yet parsed or used. Missing: "
        + "; ".join(f"{m['session']} {m['document']} ({m['status']})" for m in missing_bills) + ".\n")
    weak = [f"{k} ({v.get('rules')} rules)" for k, v in court.items()
            if isinstance(v, dict) and (v.get("rules") or 0) < 5]
    faults = sum((v.get("not_found") or 0) for v in court.values() if isinstance(v, dict))
    add(f"- **Court rules**: split into rules by `tools/court_rules.py`; the splitter fails "
        f"on {', '.join(weak)}. {faults} statute citations in the rules name no section. "
        "Not formalized.\n")
    nocand = len([q for q in state_open if q["name"] not in with_cands])
    add(f"- **Case law**: the slice is CourtListener's (691,439 Texas opinions; Harvard's "
        f"Caselaw Access Project is excluded by its robots.txt). {nocand} open questions have "
        "no opinion citing their sections at all; the search read only the best 15 "
        "candidates per question, so a deciding opinion that cites a section without the "
        "question's words nearby could be missed.\n")
    if entity_counts:
        tot = sum(v["places"] for v in entity_counts.values())
        add(f"- **Outside entities**: {n(tot)} places name a stub entity (the federal "
            "government, the Governor, other states, ...) whose meaning is not defined "
            "here (`results/entities/refs.csv`).\n")
    lp = root / "results/local/counts.json"
    if lp.exists():
        lc = json.load(open(lp))
        inn = sum(lc["by_stage"][k] for k in ("parsed", "checked", "rules"))
        add(f"- **Counties and cities**: {inn} of {n(lc['counties'] + lc['places'])} Texas counties and "
            f"incorporated places are in Lean (Houston, Harris County); {n(lc['by_stage']['listed'])} have no "
            "recorded source yet. Most codes are on Municode, American Legal or eCode360, which close "
            "their sites to Claude, so people save them in a browser (`local/README.md`, "
            "`local/jurisdictions.csv`).\n")
    add("\n")

    # 3. Engineering work
    add("## 3. Work to do\n\n")
    add("### 3.1 Dated rules\n\n")
    add(f"{len(stale)} of {len(claims)} case claims are stale: the case is governed by an "
        "older text and the block models only today's. A dated version of the block "
        "(written from the enrolled bill that changed it, as `TxLaw/Rules/Theft.lean` § 4 "
        "does) turns them into tests. Blocks by the number of cases waiting:\n\n")
    waiting = collections.defaultdict(set)
    for slug, c in stale:
        for m in c.get("modules", []):
            waiting[m].add(slug)
    add("| Block | Cases |\n|---|---|\n")
    for m, s in sorted(waiting.items(), key=lambda t: -len(t[1])):
        add(f"| {block_of(m)} | {len(s)} |\n")
    add("\n")
    if not_covered:
        add("Claims a dated rule does not reach (no version for the day):\n\n")
        for slug, c in not_covered:
            add(f"- [{slug}](../cases/{slug}/case.md): {one_line(c['label'])} (governing date {c.get('governing', {}).get('iso', '?')})\n")
        add("\n")

    add("### 3.2 Coverage\n\n")
    add("Share of each code's lines of text cited by a passing rules block "
        "(`results/coverage.csv`; an upper bound on what is modelled). Least covered "
        "codes, largest first:\n\n")
    add("| Code | Sections | Covered | Lines covered |\n|---|---|---|---|\n")
    low = sorted(cov.values(), key=lambda r: (float(r["line_pct"]), -int(r["lines"])))[:12]
    for r in sorted(low, key=lambda r: -int(r["lines"])):
        add(f"| {r['code']} | {n(int(r['sections']))} | {n(int(r['sections_covered']))} | {r['line_pct']}% |\n")
    add("\n")

    add("### 3.3 Other\n\n")
    add("- Apply the court readings in § 1.2 to their blocks, with a `Ruling` each.\n")
    add("- Extend the case-law search past the top 15 candidates per question, and to "
        "the questions added since (Houston).\n")
    add("- Court rules: fix the splitter for the sets in § 2; formalize deadlines in "
        "TRCP and TRAP the way the statute blocks do.\n")
    add("- Session laws: parse the enrolled bills into dated section texts, so dated rules "
        "can be checked against the bill rather than written by hand.\n")
    passing = sum(1 for r in rules if r.get("passes") == "1")
    add(f"- Keep `tools/check_rules.py` green: {passing} of {len(rules)} rules files pass now.\n\n")

    (root / "docs").mkdir(exist_ok=True)
    (root / "docs/OPEN-WORK.md").write_text("".join(L))
    print(f"docs/OPEN-WORK.md: {len(failing)} failing claims, {len(not_applied)} not applied, "
          f"{len(state_open)} + {len(houston_open)} open questions, {len(state_ch)} choices, "
          f"{len(stale)} stale claims")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    main(pathlib.Path(sys.argv[1]).resolve())
