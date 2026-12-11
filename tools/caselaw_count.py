#!/usr/bin/env python3
"""Count statute citations in the Texas opinions, matched loosely. See docs/CASELAW.md.

    python3 -I tools/caselaw_count.py <project root> TEXAS_OPINIONS_JSONL_GZ [--jobs N]

Replaces the counts stage 5 of fetch_caselaw.py writes, which matched only the
mixed-case Bluebook form ("Tex. Penal Code Ann. § 31.03"). This uses the matcher
of caselaw_candidates.py, in any case ("TEX. PENAL CODE ANN.", "Penal Code section
31.03", "section 31.03 of the Penal Code", "art. 38.22 of the Code of Criminal
Procedure", "Tex. Const. art. I, § 10"), and counts a number only when "§",
"section", "sec." or "art." comes just before it.

Writes results/caselaw-statute-citations.csv and results/caselaw.json.
"""
import collections
import gzip
import io
import json
import multiprocessing as mp
import pathlib
import re
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import caselaw_candidates as cc  # noqa: E402

MARK = re.compile(r"(§|section|sec\.|art\.|article|arts\.|articles)[\s§()\da-z,.-]{0,20}$")


def scan(line):
    op = json.loads(line)
    t = cc.norm(op["text"])
    out = []
    for m in cc.NUM.finditer(t):
        if not MARK.search(t[max(0, m.start() - 30):m.start()]):
            continue
        num = m.group(1).upper()
        back = t[max(0, m.start() - 120):m.start()]
        code, best = None, -1
        for nm in cc.NAME_RE.finditer(back):
            if nm.end() >= best:
                code, best = cc.NAME_CODE[nm.group(0)], nm.end()
        if code is None:
            nm = cc.NAME_RE.search(t[m.end():m.end() + 50])
            if nm:
                code = cc.NAME_CODE[nm.group(0)]
        if code:
            out.append((code, num))
    for m in cc.CONST.finditer(t):
        out.append(("CN", f"{cc.roman(m.group(1))}.{m.group(2)}".upper()))
    return out


def main(root, opinions, jobs):
    sections = set()
    for f in (root / "data" / "derived" / "text").glob("*.jsonl"):
        for line in open(f):
            sections.add((f.stem, json.loads(line)["label"].upper()))
    cited, missing = collections.Counter(), collections.Counter()
    n = 0
    proc = subprocess.Popen(["gzip", "-dc", str(opinions)], stdout=subprocess.PIPE)
    lines = io.TextIOWrapper(proc.stdout, encoding="utf-8")
    with mp.Pool(jobs) as pool:
        for found in pool.imap_unordered(scan, lines, chunksize=64):
            n += 1
            if n % 100_000 == 0:
                print(f"  {n:,} opinions", flush=True)
            for key in found:
                (cited if key in sections else missing)[key] += 1
    proc.wait()
    res = root / "results"
    with open(res / "caselaw-statute-citations.csv", "w") as f:
        f.write("code,section,citations_in_opinions,in_current_corpus\n")
        for (c, s), k in cited.most_common():
            f.write(f"{c},{s},{k},1\n")
        for (c, s), k in missing.most_common():
            f.write(f"{c},{s},{k},0\n")
    summary = {"opinions": n, "citations_to_current_sections": sum(cited.values()),
               "distinct_sections_cited": len(cited),
               "citations_to_sections_not_in_current_corpus": sum(missing.values()),
               "matcher": "tools/caselaw_count.py (any case, code name before or after the number)"}
    (res / "caselaw.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    a = sys.argv[1:]
    jobs = 10
    if "--jobs" in a:
        i = a.index("--jobs")
        jobs = int(a[i + 1])
        del a[i:i + 2]
    if len(a) != 2:
        raise SystemExit(__doc__)
    main(pathlib.Path(a[0]).resolve(), pathlib.Path(a[1]), jobs)
