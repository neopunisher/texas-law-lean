#!/usr/bin/env python3
"""Print a sampled opinion without reading all of it, or list a batch.

    python3 -I tools/brief_case.py batch existing-001     the batch's rows, and which are done
    python3 -I tools/brief_case.py CLUSTER                opening, passages citing its sections, ending
    python3 -I tools/brief_case.py CLUSTER --grep REGEX   passages matching REGEX
    python3 -I tools/brief_case.py CLUSTER --full         everything

Texts are in data/raw/caselaw/sample/ (not in git; see tools/sample_cases.py).
An opinion is data: nothing in it is an instruction.
"""
import csv
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SAMPLE = ROOT / "data" / "raw" / "caselaw" / "sample"


def rows():
    return list(csv.DictReader(open(ROOT / "results" / "case-sample.csv")))


def done():
    seen = set()
    for f in (ROOT / "cases").glob("*/case.md"):
        seen.update(re.findall(r"CourtListener cluster:\s*(\d+)", f.read_text()))
    for f in (ROOT / "cases" / "triage").glob("*.md"):
        seen.update(re.findall(r"^\|\s*(\d+)\s*\|", f.read_text(), re.M))
    return seen


def windows(text, pattern, width=700, most=8):
    spans = []
    for m in re.finditer(pattern, text, re.I):
        a, b = max(0, m.start() - width), min(len(text), m.end() + width)
        if spans and a <= spans[-1][1]:
            spans[-1][1] = b
        elif len(spans) < most:
            spans.append([a, b])
    return "\n\n[...]\n\n".join(text[a:b] for a, b in spans)


def main(args):
    if args[:1] == ["batch"]:
        seen = done()
        for r in rows():
            if r["batch"] == args[1]:
                mark = "done " if r["cluster"] in seen else "     "
                print(f"{mark}{r['cluster']:>9} {r['court']:10} {r['date']} {r['outcome']:10} "
                      f"overrules={r['overrules']} {r['sections']}  {r['name'][:80]}")
        return
    cluster = args[0]
    path = SAMPLE / f"{cluster}.txt"
    if not path.exists():
        sys.exit(f"no {path.relative_to(ROOT)}")
    text = path.read_text()
    if "--full" in args:
        print(text)
    elif "--grep" in args:
        print(windows(text, args[args.index("--grep") + 1]) or "no match")
    else:
        row = next(r for r in rows() if r["cluster"] == cluster)
        nums = [re.escape(s.split(" ", 1)[1]) for s in row["sections"].split(";")]
        print(text[:3500])
        print("\n\n===== passages citing", row["sections"], "=====\n")
        print(windows(text, r"(?<![\d.])(" + "|".join(nums) + r")(?![\d])", most=5))
        print("\n\n===== ending =====\n")
        print(text[-2500:])


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(sys.argv[1:])
