#!/usr/bin/env python3
"""Index every opinion of Texas's two courts of last resort, mechanically.

    ssh gputy 'python3 -I - /mnt/seagate/data/courtlistener/texas-law' \\
        < tools/index_cases.py > data/derived/caselaw/case-index.csv

Reads the CourtListener Texas slice (see docs/CASELAW.md) and writes one row per
case (CourtListener cluster) of the Supreme Court of Texas (`tex`) and the Court
of Criminal Appeals (`texcrimapp`):

  outcome    what happened to the judgment below, from the closing words of the
             main opinion: `overturned` (reversed, vacated, habeas or mandamus
             relief granted), `mixed`, `upheld` (affirmed, relief denied), or
             `unknown`
  overrules  1 if the opinion says it overrules or disapproves an earlier case
  sections   the current sections it cites, "PE:31.03=4" meaning four times

These are pattern matches, not readings: an outcome is a starting point for
whoever formalizes the case, never a result to claim without reading it.
No model is used; nothing is written on the machine that runs it.
"""
import collections
import csv
import gzip
import io
import json
import multiprocessing as mp
import pathlib
import re
import subprocess
import sys

BASE = pathlib.Path(sys.argv[1])
sys.path.insert(0, str(BASE / "tools"))
import caselaw_candidates as cc  # noqa: E402

COURTS = {"tex", "texcrimapp"}
MARK = re.compile(r"(§|section|sec\.|art\.|article|arts\.|articles)[\s§()\da-z,.-]{0,20}$")
# the ids come first on each line, so a line can be filtered without parsing it
CLUSTER = re.compile(r'"cluster_id": "(\d+)"')
SIDE = ("030concurrence", "035concurrenceinpart", "040dissent", "050addendum", "060remittitur",
        "070rehearing", "080onthemerits", "090onmotiontostrike")

OVERTURN = re.compile(
    r"\b(we|this court)\b[^.]{0,80}\b(reverse|vacate|set aside)\b"
    r"|\b(judgments?|convictions?|order|decision|sentence)\b[^.]{0,160}\b(is|are|be|must be|should be)\b[^.]{0,20}\b(reversed|vacated|set aside)\b"
    r"|\breversed and (the cause )?(is )?(remanded|rendered|dismissed)\b"
    r"|\brelief is granted\b|\bwe (conditionally )?grant\b[^.]{0,60}\b(relief|mandamus)\b"
    r"|\bconditionally grant\b|\bremand(ed)? for a new trial\b", re.I)
UPHELD = re.compile(
    r"\b(we|this court)\b[^.]{0,80}\baffirm\b"
    r"|\b(judgments?|convictions?|order|decision|sentence)\b[^.]{0,160}\b(is|are|be|must be|should be)\b[^.]{0,20}\baffirmed\b"
    r"|\brelief is (therefore )?denied\b|\bwe deny\b[^.]{0,60}\b(relief|mandamus|petition)\b", re.I)
SAYS = re.compile(r"\b(we|accordingly, we|therefore, we)( therefore| accordingly| thus)? (reverse|vacate|affirm)\b", re.I)
OVERRULES = re.compile(
    r"\bwe (now |therefore |hereby |expressly |explicitly |accordingly )*(overrule|disapprove)\b"
    r"(?![^.]{0,80}\b(point|ground|issue|motion|objection|contention|assignment|exception|complaint|proposition)s?\b)"
    r"[^.]{0,200}(\bv\.|\bex parte\b|\bcase\b|\bopinion\b|\bholding\b|\bprogeny\b)", re.I)


_A = r"art(?:icle|\.)\s*([ivxl]+|\d+)"
_S = r"(?:section|sec\.|§)\s*(\d+(?:-?[a-z])?)\b"
OLD_CONST = re.compile(rf"(?:{_A}[\s,]+{_S}|{_S},?\s+(?:of\s+)?{_A})(?=[^.]{{0,60}}constitution)", re.I)


def citations(text):
    t = cc.norm(text)
    out = []
    for m in cc.NUM.finditer(t):
        if not MARK.search(t[max(0, m.start() - 30):m.start()]):
            continue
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
            out.append((code, m.group(1).upper()))
    for m in cc.CONST.finditer(t):
        out.append(("CN", f"{cc.roman(m.group(1))}.{m.group(2)}".upper()))
    for m in OLD_CONST.finditer(text):
        art, sec = (m.group(1), m.group(2)) if m.group(1) else (m.group(4), m.group(3))
        art = art if art.isdigit() else str(cc.roman(art.lower()))
        out.append(("CN", f"{art}.{sec}".upper()))
    return out


def scan(line):
    op = json.loads(line)
    text = op["text"]
    main = op.get("type") not in SIDE
    outcome = None
    if main:
        tail = text[-2500:]
        up = bool(OVERTURN.search(tail))
        down = bool(UPHELD.search(tail))
        if not (up or down):
            # footnotes often fill the end: fall back to the last time the court says what it does
            said = list(SAYS.finditer(text))
            if said:
                word = said[-1].group(3).lower()
                up, down = word != "affirm", word == "affirm"
        outcome = "mixed" if up and down else "overturned" if up else "upheld" if down else "unknown"
    return (op["cluster_id"], main, outcome, bool(main and OVERRULES.search(text)),
            op.get("type") == "040dissent", len(text), collections.Counter(citations(text)))


def read(name):
    f = open(BASE / "texas" / name, newline="", errors="replace")
    return csv.DictReader(f, escapechar="\\", doublequote=False)


def main():
    csv.field_size_limit(sys.maxsize)
    court = {r["id"]: r["court_id"] for r in read("texas-dockets.csv") if r["court_id"] in COURTS}
    meta = {}
    for r in read("texas-clusters.csv"):
        c = court.get(r["docket_id"])
        if c and re.fullmatch(r"\d{4}-\d\d-\d\d", r["date_filed"] or ""):
            meta[r["id"]] = (c, r["date_filed"], r["case_name"], r["citation_count"])
    print(f"{len(meta):,} cases", file=sys.stderr, flush=True)
    current = set()
    for f in (BASE / "data" / "derived" / "text").glob("*.jsonl"):
        for line in open(f):
            current.add((f.stem, json.loads(line)["label"].upper()))

    proc = subprocess.Popen(["gzip", "-dc", str(BASE / "texas" / "texas-opinions.jsonl.gz")],
                            stdout=subprocess.PIPE)
    lines = io.TextIOWrapper(proc.stdout, encoding="utf-8")

    def wanted():
        for line in lines:
            m = CLUSTER.search(line, 0, 200)
            if m and m.group(1) in meta:
                yield line

    cases = {}
    with mp.get_context("fork").Pool(8) as pool:
        for cid, is_main, outcome, overrules, dissent, size, cites in pool.imap(scan, wanted(), chunksize=32):
            c = cases.setdefault(cid, {"outcome": "unknown", "overrules": False, "dissent": False,
                                       "opinions": 0, "chars": 0, "cites": collections.Counter()})
            c["opinions"] += 1
            c["chars"] += size
            c["cites"].update(cites)
            c["overrules"] |= overrules
            c["dissent"] |= dissent
            if is_main and outcome != "unknown":
                c["outcome"] = outcome
    proc.wait()

    w = csv.writer(sys.stdout)
    w.writerow(["cluster", "court", "date", "name", "cited_by", "outcome", "overrules", "dissent",
                "opinions", "chars", "sections"])
    for cid, c in sorted(cases.items(), key=lambda kv: (meta[kv[0]][0], meta[kv[0]][1], int(kv[0]))):
        court_id, date, name, cited_by = meta[cid]
        secs = ";".join(f"{a}:{b}={n}" for (a, b), n in c["cites"].most_common(40) if (a, b) in current)
        w.writerow([cid, court_id, date, name[:200], cited_by, c["outcome"], int(c["overrules"]),
                    int(c["dissent"]), c["opinions"], c["chars"], secs])
    print(f"{len(cases):,} cases with opinion text written", file=sys.stderr)


if __name__ == "__main__":
    main()
