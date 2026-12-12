#!/usr/bin/env python3
"""Get the text of cited opinions from the CourtListener files on gputy.

    python3 -I tools/fetch_precedents.py --want DAY WANT.json    (here, from the project root)
    python3 -I fetch_precedents.py WANT.json OUT_DIR            (on gputy)

`--want` lists the Texas reporter citations among the case dependencies in
data/derived/scotx/DAY/*.json. Copy that file and this one to gputy, run the
second form there, and copy OUT_DIR back to data/raw/scotx/precedents/.

WANT.json is a list of {"key": ..., "volume": ..., "reporter": ..., "page": ...}.
Run where the dump is (see docs/CASELAW.md): it finds each citation's cluster
in citations-<date>.csv.bz2, then reads the Texas slice once and writes
OUT_DIR/<key>.txt (every opinion of the cluster, lead opinion first) and
OUT_DIR/found.json (key -> cluster id, case name, date; missing keys listed).
Only Texas opinions are in the slice.
"""
import bz2
import csv
import gzip
import json
import pathlib
import re
import sys

DUMP = pathlib.Path("/mnt/seagate/data/courtlistener")
DATE = "2026-09-30"
BULK = {"escapechar": "\\"}


STOP = set("the of in re ex parte inc llc lp ltd co company corp corporation tex texas state v and a an for dep't "
           "department st city county cnty p c l u s".split())


def words(name):
    return [w for w in re.findall(r"[a-z0-9']+", name.lower().replace(".", "")) if w not in STOP]


def same_case(cite, case_name):
    """Does the first distinctive word of each party of `cite` begin a word of `case_name`?
    (Prefixes, so "Fam." matches "Family".)"""
    name = re.split(r",\s*(?=\d+\s+S\.W|_)", cite)[0]
    case_name = case_name.replace("International", "Int'l")
    have = words(case_name)
    parties = [words(p) for p in re.split(r"\sv\.\s", name)]
    return all(p and any(h.startswith(p[0]) for h in have) for p in parties)


def cite_year(cite):
    m = re.search(r"\([^()]*?\b((?:19|20)\d\d)(?=[),])", cite)
    return int(m.group(1)) if m else 0


def court_of(dockets):
    out = {}
    with open(DUMP / "texas-law/texas/texas-dockets.csv", encoding="utf-8", newline="") as f:
        for r in csv.DictReader(f):
            if r["id"] in dockets:
                out[r["id"]] = r["court_id"]
    return out


def main(want_path, out):
    csv.field_size_limit(sys.maxsize)
    out = pathlib.Path(out)
    out.mkdir(parents=True, exist_ok=True)
    want = json.load(open(want_path))
    by_cite = {(w["volume"], w["reporter"], w["page"]): w["key"] for w in want}

    clusters = {}  # cluster id -> key
    with bz2.open(DUMP / DATE / f"citations-{DATE}.csv.bz2", "rt", encoding="utf-8", newline="") as f:
        for r in csv.DictReader(f, **BULK):
            key = by_cite.get((r["volume"], r["reporter"], r["page"]))
            if key:
                clusters[r["cluster_id"]] = key

    # The citations file lags on recent volumes: find those by name and year.
    unfound = {w["key"]: w for w in want if w["key"] not in set(clusters.values()) and w.get("cite")}
    named = {}  # key -> cluster rows that match by name
    meta = {}
    with open(DUMP / "texas-law/texas/texas-clusters.csv", encoding="utf-8", newline="") as f:
        for r in csv.DictReader(f):
            if r["id"] in clusters:
                meta[r["id"]] = r
            for key, w in unfound.items():
                year = cite_year(w["cite"])
                if r["date_filed"][:4] not in (str(year), str(year - 1)):
                    continue
                if same_case(w["cite"], r["case_name"]):
                    named.setdefault(key, []).append(r)
    courts = court_of({r["docket_id"] for rs in named.values() for r in rs})
    for key, rs in named.items():
        appeals = "Tex. App." in unfound[key]["cite"]
        rs = [r for r in rs if (courts.get(r["docket_id"]) == "tex") != appeals]
        year = cite_year(unfound[key]["cite"])
        # several entries can share a name (orders, rehearings): keep the few most
        # likely, and let the reader take the longest
        rs.sort(key=lambda r: (r["date_filed"][:4] != str(year), -int(r["citation_count"] or 0)))
        for r in rs[:6]:
            clusters[r["id"]] = key
            meta[r["id"]] = dict(r, by_name=True)

    parts = {}
    with gzip.open(DUMP / "texas-law/texas/texas-opinions.jsonl.gz", "rt", encoding="utf-8") as f:
        for line in f:
            # cheap test before parsing: the line starts {"id": "..", "cluster_id": ".."
            head = line[:120]
            i = head.find('"cluster_id": "')
            if i < 0 or head[i + 15:head.find('"', i + 15)] not in clusters:
                continue
            o = json.loads(line)
            parts.setdefault(o["cluster_id"], []).append(o)

    found = {}
    for cid, ops in parts.items():
        key = clusters[cid]
        ops.sort(key=lambda o: o.get("type") or "")
        text = "\n\n".join(
            f"=== opinion {o['id']} ({o.get('type')}, {o.get('author')}) ===\n{o['text']}" for o in ops)
        # one citation can name several clusters (a table page); keep them apart
        name = key if key not in found else f"{key}__{cid}"
        (out / f"{name}.txt").write_text(text)
        m = meta.get(cid, {})
        found.setdefault(key, []).append(
            {"cluster": cid, "file": f"{name}.txt", "case_name": m.get("case_name"),
             "date_filed": m.get("date_filed"), "chars": len(text), "by_name": bool(m.get("by_name"))})
    missing = sorted(set(by_cite.values()) - set(found))
    (out / "found.json").write_text(json.dumps({"found": found, "missing": missing}, indent=1))
    print(f"{len(found)} found, {len(missing)} missing of {len(by_cite)}")


def wanted(day, out):
    cite = re.compile(r"(\d+)\s+(S\.W\.3d|S\.W\.2d|S\.W\.|Tex\.)\s+(\d+)")
    want = {}
    for f in sorted(pathlib.Path("data/derived/scotx", day).glob("*.json")):
        for d in json.loads(f.read_text())["dependencies"]:
            m = cite.search(d["cite"]) if d["kind"] == "case" else None
            if m:
                v, r, p = m.groups()
                want[v, r, p] = {"key": f"{v}_{r.replace('.', '')}_{p}", "volume": v, "reporter": r,
                                 "page": p, "cite": d["cite"]}
    pathlib.Path(out).write_text(json.dumps(list(want.values()), indent=1))
    print(f"{len(want)} citations -> {out}")


if __name__ == "__main__":
    if len(sys.argv) == 4 and sys.argv[1] == "--want":
        sys.exit(wanted(sys.argv[2], sys.argv[3]))
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
