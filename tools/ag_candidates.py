#!/usr/bin/env python3
"""Candidate Attorney General opinions for each open question. See docs/CASELAW.md.

    python3 -I tools/ag_candidates.py <project root> [--jobs N] [--top K]

Reads   data/derived/caselaw/questions.json and rulings.json (from tools/caselaw_dump.lean)
        data/raw/ag-opinions/texag-opinions.jsonl.gz (from tools/fetch_ag_opinions.py)
Writes  data/raw/ag-opinions/candidates/candidates.json: for each question that
        still has a `Settled` stub, the best K opinions that cite one of its
        sections, with passages around each citation;
        data/raw/ag-opinions/candidates/opinions/<id>.txt: their full text.

The citation matcher is the one tools/caselaw_candidates.py uses (loaded from its
file, so this runs under `python3 -I`). Candidates are ranked by how many of the
question's words occur near the citation, how often the opinion cites the
question's sections, and how recent it is (a later opinion is likelier to read
the current text).
"""
import gzip
import heapq
import importlib.util
import json
import math
import multiprocessing as mp
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("cc", HERE / "caselaw_candidates.py")
cc = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cc)


def scan(line):
    op = json.loads(line)
    r = cc.scan(json.dumps({"id": op["id"], "cluster_id": op["cluster_id"], "type": op.get("type"),
                            "text": op["text"]}))
    if r is None:
        return None
    return op["id"], op.get("docket_number", ""), op.get("date_filed", ""), r[3]


def main(root, jobs=8, top=6):
    qs = json.load(open(root / "data/derived/caselaw/questions.json"))
    d = json.load(open(root / "data/derived/caselaw/rulings.json"))
    stubbed = {s["question"] for s in d["stubs"]}
    qs = [q for q in qs if q["name"] in stubbed]
    wanted, by_section, qwords = set(), {}, []
    for i, q in enumerate(qs):
        for c, s in q["sections"]:
            key = (c.rsplit(".", 1)[-1], s.upper())
            wanted.add(key)
            by_section.setdefault(key, []).append(i)
        qwords.append(cc.words(q["question"]) | cc.words(q["assumed"]))
    print(f"{len(qs)} open questions, {len(wanted)} sections", flush=True)
    src = root / "data/raw/ag-opinions/texag-opinions.jsonl.gz"
    heaps = [[] for _ in qs]
    n = 0
    with gzip.open(src, "rt") as lines, mp.get_context("fork").Pool(jobs, cc.init, (wanted, by_section, qwords)) as pool:
        for r in pool.imap_unordered(scan, lines, chunksize=32):
            n += 1
            if r is None:
                continue
            oid, number, date, res = r
            year = int(date[:4]) if date[:4].isdigit() else 1950
            recency = 1 + max(0, year - 1940) / 60
            for qi, near, ncite, passages in res:
                score = (1 + near) * (1 + math.log1p(ncite) / 4) * recency
                rec = {"opinion": oid, "number": number, "date_filed": date,
                       "citations_of_sections": ncite, "question_words_near": near,
                       "score": round(score, 2), "passages": passages}
                h = heaps[qi]
                if len(h) < top:
                    heapq.heappush(h, (score, oid, rec))
                elif score > h[0][0]:
                    heapq.heapreplace(h, (score, oid, rec))
    print(f"{n:,} opinions scanned", flush=True)
    out = root / "data/raw/ag-opinions/candidates"
    (out / "opinions").mkdir(parents=True, exist_ok=True)
    result = [{**q, "candidates": [rec for _, _, rec in sorted(h, key=lambda t: -t[0])]}
              for q, h in zip(qs, heaps)]
    (out / "candidates.json").write_text(json.dumps(result, indent=1) + "\n")
    want = {rec["opinion"] for h in heaps for _, _, rec in h}
    with gzip.open(src, "rt") as lines:
        for line in lines:
            op = json.loads(line)
            if op["id"] in want:
                (out / "opinions" / f'{op["id"]}.txt').write_text(
                    f'Tex. Att\'y Gen. Op. No. {op.get("docket_number", "")} ({op.get("date_filed", "")[:4]})\n'
                    f'date filed {op.get("date_filed", "")}\n\n' + op["text"])
    found = sum(bool(r["candidates"]) for r in result)
    print(f"{found} of {len(result)} open questions have a candidate; {len(want)} opinions written")


if __name__ == "__main__":
    a = sys.argv[1:]
    jobs = int(a[a.index("--jobs") + 1]) if "--jobs" in a else 8
    top = int(a[a.index("--top") + 1]) if "--top" in a else 6
    if not a or a[0].startswith("--"):
        raise SystemExit(__doc__)
    main(pathlib.Path(a[0]).resolve(), jobs, top)
