#!/usr/bin/env python3
"""Texas case law from CourtListener's bulk data, filtered as it streams. See docs/CASELAW.md.

    python3 -I tools/fetch_caselaw.py <project root> [--sample-mb N] [--date 2026-09-30]

Stages, each resumable (a stage whose output exists is skipped):
  1. courts      courts-<date>.csv.bz2             -> data/raw/caselaw/texas-courts.csv
  2. dockets     dockets-<date>.csv.bz2   (5 GB)   -> data/raw/caselaw/texas-dockets.csv
  3. clusters    opinion-clusters-<date>  (2.5 GB) -> data/raw/caselaw/texas-clusters.csv
  4. opinions    opinions-<date>.csv.bz2  (55 GB)  -> data/raw/caselaw/texas-opinions.jsonl
  5. citations   statute citations in the opinions, checked against the corpus
                 -> results/caselaw-statute-citations.csv, results/caselaw.json

Nothing but the Texas rows is written to disk: each bulk file is decompressed
as it downloads and the rest is dropped.

--bulk-dir DIR reads the bulk files from DIR instead of downloading them (on gputy
they are kept in /mnt/seagate/data/courtlistener/<date>/; see docs/CASELAW.md).

--sample-mb N reads only the first N MB of each bulk file (an HTTP Range
request), to test the pipeline end to end in a few minutes. Its outputs go to
data/raw/caselaw/sample/ so they never mix with a real run.
"""
import bz2
import collections
import csv
import gzip
import html
import io
import json
import pathlib
import re
import subprocess
import sys
import urllib.request

BASE = "https://com-courtlistener-storage.s3-us-west-2.amazonaws.com/bulk-data"
UA = "texas-law-lean/0.1 (+https://cartercole.net/bot)"
csv.field_size_limit(sys.maxsize)
# CourtListener writes its CSVs with PostgreSQL COPY: quotes inside a field are
# escaped with a backslash (\"), not doubled. Read with the default dialect, almost
# every opinion row is split in the wrong places (19,998 of the first 20,000 had a
# non-numeric id or cluster_id); with escapechar, none are.
BULK = {"escapechar": "\\"}


BULK_DIR = None


def stream_rows(name, sample_mb):
    """Rows of a bulk CSV, decompressed while downloading (or read from BULK_DIR). A
    sample ends mid-file; the partial last row is dropped."""
    if BULK_DIR:
        # bzip2 in its own process: decompression and parsing then use two cores
        proc = subprocess.Popen(["bzip2", "-dc", str(BULK_DIR / name)], stdout=subprocess.PIPE)
        text = io.TextIOWrapper(proc.stdout, encoding="utf-8", errors="replace", newline="")
        yield from csv.DictReader(text, **BULK)
        if proc.wait() != 0:
            raise SystemExit(f"bzip2 failed on {name}")
        return
    req = urllib.request.Request(f"{BASE}/{name}", headers={"User-Agent": UA})
    if sample_mb:
        req.add_header("Range", f"bytes=0-{sample_mb * 1024 * 1024 - 1}")
    resp = urllib.request.urlopen(req, timeout=120)
    raw = bz2.BZ2File(resp) if not sample_mb else io.BytesIO(_partial_bz2(resp.read()))
    text = io.TextIOWrapper(raw, encoding="utf-8", errors="replace", newline="")
    reader = csv.DictReader(text, **BULK)
    try:
        for row in reader:
            yield row
    except (EOFError, csv.Error, OSError):
        return  # end of a sample


def _partial_bz2(data):
    d = bz2.BZ2Decompressor()
    out = []
    try:
        out.append(d.decompress(data))
    except (EOFError, OSError):
        pass
    return b"".join(out)


def stage_courts(out, date, sample_mb):
    path = out / "texas-courts.csv"
    if path.exists():
        return {r["id"] for r in csv.DictReader(open(path))}
    rows = [r for r in stream_rows(f"courts-{date}.csv.bz2", 0)
            if r["jurisdiction"].startswith("S") and "Tex" in r["full_name"] and "United States" not in r["full_name"]]
    with open(path, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["id", "full_name", "jurisdiction", "in_use", "start_date", "end_date"])
        w.writeheader()
        for r in rows:
            w.writerow({k: r[k] for k in w.fieldnames})
    return {r["id"] for r in rows}


def stage_filter(out, name, outname, keep, key, fields, sample_mb, progress_every=500_000):
    """Keep the rows whose `key` value is in `keep`; return the ids of kept rows."""
    path = out / outname
    if path.exists():
        return {r["id"] for r in csv.DictReader(open(path))}
    kept, n = set(), 0
    tmp = path.with_suffix(".part")
    with open(tmp, "w", newline="") as f:
        w = None
        for row in stream_rows(name, sample_mb):
            n += 1
            if n % progress_every == 0:
                print(f"  {name}: {n:,} rows read, {len(kept):,} kept", flush=True)
            if row.get(key) in keep:
                if w is None:
                    w = csv.DictWriter(f, fieldnames=[c for c in fields if c in row])
                    w.writeheader()
                w.writerow({c: row[c] for c in w.fieldnames})
                kept.add(row["id"])
    tmp.replace(path)
    print(f"  {name}: {n:,} rows read, {len(kept):,} Texas rows kept", flush=True)
    return kept


TAG = re.compile(r"<[^>]+>")


def opinion_text(row):
    if row.get("plain_text", "").strip():
        return row["plain_text"]
    for col in ("html_with_citations", "html", "html_lawbox", "html_columbia", "xml_harvard", "html_anon_2020"):
        if row.get(col, "").strip():
            return " ".join(html.unescape(TAG.sub(" ", row[col])).split())
    return ""


def stage_opinions(out, date, clusters, sample_mb):
    path = out / "texas-opinions.jsonl.gz"
    if path.exists():
        return
    tmp = path.with_suffix(".part")
    n = kept = 0
    with gzip.open(tmp, "wt") as f:
        for row in stream_rows(f"opinions-{date}.csv.bz2", sample_mb):
            n += 1
            if n % 200_000 == 0:
                print(f"  opinions: {n:,} read, {kept:,} kept", flush=True)
            if row.get("cluster_id") in clusters:
                kept += 1
                f.write(json.dumps({"id": row["id"], "cluster_id": row["cluster_id"], "type": row.get("type"),
                                    "author": row.get("author_str"), "text": opinion_text(row)}) + "\n")
    tmp.replace(path)
    print(f"  opinions: {n:,} read, {kept:,} Texas opinions kept", flush=True)


# Bluebook abbreviations of the codes, as Texas courts cite them.
ABBREV = {
    "Agric.": "AG", "Alco. Bev.": "AL", "Bus. & Com.": "BC", "Bus. Orgs.": "BO",
    "Civ. Prac. & Rem.": "CP", "Educ.": "ED", "Elec.": "EL", "Est.": "ES", "Fam.": "FA", "Fin.": "FI",
    "Gov't": "GV", "Health & Safety": "HS", "Hum. Res.": "HR", "Ins.": "IN", "Lab.": "LA",
    "Loc. Gov't": "LG", "Nat. Res.": "NR", "Occ.": "OC", "Parks & Wild.": "PW", "Penal": "PE",
    "Prop.": "PR", "Spec. Dist.": "SD", "Tax": "TX", "Transp.": "TN", "Util.": "UT", "Water": "WA",
}
CODE_CITE = re.compile(
    r"Tex\.\s*(" + "|".join(re.escape(a) for a in sorted(ABBREV, key=len, reverse=True)) + r")\s*Code"
    r"(?:\s*Ann\.)?\s*§§?\s*(\d+[A-Z]?\.\d+[A-Z]?)"
)
CCP_CITE = re.compile(r"Tex\.\s*Code\s*Crim\.\s*Proc\.(?:\s*Ann\.)?\s*arts?\.\s*(\d+[A-Z]?\.\d+[A-Z]?)")
CONST_CITE = re.compile(r"Tex\.\s*Const\.\s*art\.\s*([IVXL]+),\s*§\s*(\d+[a-z]?(?:-[a-z]+)?)")
ROMAN = {"I": 1, "V": 5, "X": 10, "L": 50}


def roman(s):
    total = 0
    for a, b in zip(s, s[1:] + " "):
        v = ROMAN[a]
        total += -v if b in ROMAN and ROMAN[b] > v else v
    return total


def stage_citations(root, out):
    sections = set()
    for f in (root / "data" / "derived" / "text").glob("*.jsonl"):
        for line in open(f):
            sections.add((f.stem, json.loads(line)["label"].upper()))
    cited = collections.Counter()
    missing = collections.Counter()
    n_op = 0
    for line in gzip.open(out / "texas-opinions.jsonl.gz", "rt"):
        op = json.loads(line)
        n_op += 1
        t = op["text"]
        found = [(ABBREV[a], s) for a, s in CODE_CITE.findall(t)]
        found += [("CR", s) for s in CCP_CITE.findall(t)]
        found += [("CN", f"{roman(a)}.{s}") for a, s in CONST_CITE.findall(t)]
        for code, sec in found:
            key = (code, sec.upper())
            if key in sections:
                cited[key] += 1
            else:
                missing[key] += 1
    res = root / "results"
    with open(res / "caselaw-statute-citations.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["code", "section", "citations_in_opinions", "in_current_corpus"])
        for (c, s), n in cited.most_common():
            w.writerow([c, s, n, 1])
        for (c, s), n in missing.most_common():
            w.writerow([c, s, n, 0])
    summary = {"opinions": n_op, "citations_to_current_sections": sum(cited.values()),
               "distinct_sections_cited": len(cited),
               "citations_to_sections_not_in_current_corpus": sum(missing.values())}
    (res / "caselaw.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps(summary, indent=2))


def main(root, sample_mb, date, out_dir=None):
    out = out_dir or root / "data" / "raw" / "caselaw" / ("sample" if sample_mb else "")
    out.mkdir(parents=True, exist_ok=True)
    print("1/5 courts", flush=True)
    courts = stage_courts(out, date, sample_mb)
    print(f"  {len(courts)} Texas courts", flush=True)
    print("2/5 dockets", flush=True)
    dockets = stage_filter(out, f"dockets-{date}.csv.bz2", "texas-dockets.csv", courts, "court_id",
                           ["id", "court_id", "case_name", "docket_number", "date_filed"], sample_mb)
    print("3/5 clusters", flush=True)
    clusters = stage_filter(out, f"opinion-clusters-{date}.csv.bz2", "texas-clusters.csv", dockets, "docket_id",
                            ["id", "docket_id", "case_name", "date_filed", "precedential_status", "citation_count"],
                            sample_mb)
    print("4/5 opinions", flush=True)
    stage_opinions(out, date, clusters, sample_mb)
    print("5/5 citations", flush=True)
    stage_citations(root, out)


if __name__ == "__main__":
    a = sys.argv[1:]
    if "--bulk-dir" in a:
        BULK_DIR = pathlib.Path(a[a.index("--bulk-dir") + 1]).resolve()
    main(pathlib.Path(a[0]).resolve(),
         int(a[a.index("--sample-mb") + 1]) if "--sample-mb" in a else 0,
         a[a.index("--date") + 1] if "--date" in a else "2026-09-30",
         pathlib.Path(a[a.index("--out") + 1]).resolve() if "--out" in a else None)
