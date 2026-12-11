#!/usr/bin/env python3
"""Texas Attorney General opinions, cut from the CourtListener Texas slice.

    python3 -I tools/fetch_ag_opinions.py <texas slice dir> <out dir>

CourtListener carries the AG's formal opinions as court id `texag` ("Texas
Attorney General Reports"). docs/CASELAW.md describes the Texas slice, kept on
gputy in /mnt/seagate/data/courtlistener/texas-law/texas/. This script reads
that slice (no network) and writes the AG opinions as their own corpus:

    <out>/texag-opinions.jsonl.gz   one line per opinion: id, cluster_id, docket_id,
                                    case_name, docket_number, date_filed, type, author, text
    <out>/manifest.csv              one row per opinion, without the text

Run it on gputy and copy the result back:

    ssh gputy 'cd /mnt/seagate/data/courtlistener/texas-law && \
      python3 -I fetch_ag_opinions.py texas ag-opinions'
    rsync -a gputy:/mnt/seagate/data/courtlistener/texas-law/ag-opinions/ data/raw/ag-opinions/

Resumable in the sense that matters: it is one pass over local files and
rewrites its outputs.
"""
import csv
import gzip
import json
import pathlib
import sys

csv.field_size_limit(sys.maxsize)
BULK = {"escapechar": "\\"}  # CourtListener CSVs escape quotes with a backslash
COURT = "texag"


def main(src, out):
    out.mkdir(parents=True, exist_ok=True)
    dockets = {}
    with open(src / "texas-dockets.csv", newline="") as f:
        for r in csv.DictReader(f, **BULK):
            if r["court_id"] == COURT:
                dockets[r["id"]] = r
    clusters = {}
    with open(src / "texas-clusters.csv", newline="") as f:
        for r in csv.DictReader(f, **BULK):
            if r.get("docket_id") in dockets:
                clusters[r["id"]] = r
    print(f"{len(dockets)} dockets, {len(clusters)} clusters", flush=True)
    n = 0
    tmp = out / "texag-opinions.jsonl.gz.part"
    with gzip.open(src / "texas-opinions.jsonl.gz", "rt") as fin, \
            gzip.open(tmp, "wt") as fout, \
            open(out / "manifest.csv", "w", newline="") as fm:
        w = csv.writer(fm)
        w.writerow(["id", "cluster_id", "docket_id", "case_name", "docket_number", "date_filed", "type", "author", "chars"])
        for line in fin:
            o = json.loads(line)
            c = clusters.get(o.get("cluster_id"))
            if c is None:
                continue
            d = dockets[c["docket_id"]]
            rec = {
                "id": o["id"], "cluster_id": o["cluster_id"], "docket_id": c["docket_id"],
                "case_name": c.get("case_name") or d.get("case_name", ""),
                "docket_number": d.get("docket_number", ""),
                "date_filed": c.get("date_filed") or d.get("date_filed", ""),
                "type": o.get("type", ""), "author": o.get("author", ""), "text": o.get("text", ""),
            }
            fout.write(json.dumps(rec) + "\n")
            w.writerow([rec[k] for k in ("id", "cluster_id", "docket_id", "case_name", "docket_number",
                                         "date_filed", "type", "author")] + [len(rec["text"])])
            n += 1
    tmp.replace(out / "texag-opinions.jsonl.gz")
    print(f"{n} opinions written to {out}", flush=True)


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]).resolve(), pathlib.Path(sys.argv[2]).resolve())
