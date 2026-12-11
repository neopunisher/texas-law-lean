#!/usr/bin/env python3
"""Find Texas high-court opinions that apply a rules block, to use as test cases.

    python3 -I tools/select_cases.py <texas dir> <blocks.json> <out dir> [--courts tex,texcrimapp]

<texas dir>   the output of tools/fetch_caselaw.py: texas-dockets.csv, texas-clusters.csv,
              texas-opinions.jsonl.gz (or the .part still being written: read up to where it ends)
<blocks.json> {module: {"primary": ["PE 31.03", ...], "heading": "..."}}, written by
              `tools/case.py blocks`
<out dir>     candidates.csv (one row per opinion and block it cites), and
              opinions/<cluster>.json (case name, court, date, text) for each candidate

An opinion is a candidate for a block when it cites one of the block's primary
sections (those its heading names) at least twice; one passing citation is rarely
a holding about the section. Courts: the Supreme Court of Texas (`tex`) and the
Court of Criminal Appeals (`texcrimapp`), the two courts of last resort.

Two rankings per block go into candidates.csv: `landmark` (most cited by later
opinions) and `recent` (newest). Neither says the opinion holds anything the
block can check; that is decided by reading it.
"""
import collections
import csv
import gzip
import json
import pathlib
import re
import sys
import zlib

csv.field_size_limit(1 << 30)

CODES = {
    "agric": "AG", "agriculture": "AG", "alco. bev": "AL", "alcoholic beverage": "AL",
    "bus. & com": "BC", "business & commerce": "BC", "business and commerce": "BC",
    "bus. orgs": "BO", "business organizations": "BO",
    "civ. prac. & rem": "CP", "civil practice and remedies": "CP", "civil practice & remedies": "CP",
    "educ": "ED", "education": "ED", "elec": "EL", "election": "EL", "est": "ES", "estates": "ES",
    "fam": "FA", "family": "FA", "fin": "FI", "finance": "FI", "gov't": "GV", "government": "GV",
    "health & safety": "HS", "health and safety": "HS", "hum. res": "HR", "human resources": "HR",
    "ins": "IN", "insurance": "IN", "lab": "LA", "labor": "LA", "loc. gov't": "LG",
    "local government": "LG", "nat. res": "NR", "natural resources": "NR", "occ": "OC",
    "occupations": "OC", "parks & wild": "PW", "parks and wildlife": "PW", "penal": "PE",
    "prop": "PR", "property": "PR", "spec. dist": "SD", "special district": "SD", "tax": "TX",
    "transp": "TN", "transportation": "TN", "util": "UT", "utilities": "UT", "water": "WA",
}
CODE_ALT = "|".join(re.escape(k) for k in sorted(CODES, key=len, reverse=True))
SEC = r"(\d+[A-Z]?\.\d+[A-Z]?)"
PATTERNS = [
    # Tex. Penal Code Ann. § 31.03(e)   /   TEX. PENAL CODE § 31.03
    re.compile(r"\b(?:Tex\.\s*)?(" + CODE_ALT + r")\.?\s*Code(?:\s*Ann\.)?(?:\s*§§?|\s*sec(?:tion|\.)?)\s*" + SEC, re.I),
    # section 31.03 of the Penal Code
    re.compile(r"\bsec(?:tion|\.)?\s*" + SEC + r"(?:\([^)]*\))*\s*of\s*the\s*(?:Texas\s*)?(" + CODE_ALT + r")\.?\s*Code", re.I),
    # Code of Criminal Procedure article 12.01 / Tex. Code Crim. Proc. art. 12.01
    re.compile(r"\b(?:Code\s*Crim\.\s*Proc\.|Code\s*of\s*Criminal\s*Procedure)(?:\s*Ann\.)?\s*,?\s*arts?\.?(?:icle)?\s*" + SEC, re.I),
    re.compile(r"\bart(?:icle|\.)\s*" + SEC + r"\s*of\s*the\s*(?:Texas\s*)?Code\s*of\s*Criminal\s*Procedure", re.I),
]


def cites_in(text):
    out = collections.Counter()
    for m in PATTERNS[0].finditer(text):
        out[(CODES[m.group(1).lower().rstrip(".")], m.group(2).upper())] += 1
    for m in PATTERNS[1].finditer(text):
        out[(CODES[m.group(2).lower().rstrip(".")], m.group(1).upper())] += 1
    for p in PATTERNS[2:]:
        for m in p.finditer(text):
            out[("CR", m.group(1).upper())] += 1
    return out


def read_opinions(texas):
    """Opinion records, from the finished file or as far as the one being written goes."""
    path = texas / "texas-opinions.jsonl.gz"
    if not path.exists():
        path = texas / "texas-opinions.jsonl.part"
    with open(path, "rb") as raw:
        d = zlib.decompressobj(16 + zlib.MAX_WBITS)
        buf = b""
        while chunk := raw.read(1 << 20):
            try:
                buf += d.decompress(chunk)
            except zlib.error:
                break
            *lines, buf = buf.split(b"\n")
            for line in lines:
                if line:
                    yield json.loads(line)


def main(texas, blocks_path, out, courts):
    texas, out = pathlib.Path(texas), pathlib.Path(out)
    (out / "opinions").mkdir(parents=True, exist_ok=True)
    blocks = json.loads(pathlib.Path(blocks_path).read_text())
    by_section = collections.defaultdict(list)
    for mod, b in blocks.items():
        for c in b["primary"]:
            code, sec = c.split(" ", 1)
            by_section[(code, sec.upper())].append(mod)

    court_of = {}
    with open(texas / "texas-dockets.csv", newline="") as f:
        for r in csv.DictReader(f):
            if r["court_id"] in courts:
                court_of[r["id"]] = (r["court_id"], r["docket_number"])
    clusters = {}
    with open(texas / "texas-clusters.csv", newline="") as f:
        for r in csv.DictReader(f):
            if r["docket_id"] in court_of:
                clusters[r["id"]] = r
    print(f"{len(court_of):,} high-court dockets, {len(clusters):,} clusters", flush=True)

    rows = []
    n = kept = 0
    seen = set()
    for op in read_opinions(texas):
        n += 1
        cl = clusters.get(op["cluster_id"])
        if not cl or (op["cluster_id"], op.get("type")) in seen:
            continue
        seen.add((op["cluster_id"], op.get("type")))
        if op.get("type") not in ("010combined", "020lead", "015unamimous", "025plurality", None):
            continue
        found = cites_in(op["text"] or "")
        hit = collections.defaultdict(dict)
        for key, k in found.items():
            for mod in by_section.get(key, ()):
                hit[mod][f"{key[0]} {key[1]}"] = k
        hit = {m: h for m, h in hit.items() if sum(h.values()) >= 2}
        if not hit:
            continue
        kept += 1
        court, docket = court_of[cl["docket_id"]]
        for mod, h in hit.items():
            rows.append({"module": mod, "cluster": op["cluster_id"], "court": court, "docket": docket,
                         "date": cl["date_filed"], "case": cl["case_name"],
                         "status": cl["precedential_status"], "cited_by": int(cl["citation_count"] or 0),
                         "hits": sum(h.values()),
                         "sections": " ".join(f"{s}×{k}" for s, k in sorted(h.items()))})
        (out / "opinions" / f"{op['cluster_id']}.json").write_text(json.dumps(
            {"cluster": op["cluster_id"], "court": court, "docket": docket, "date": cl["date_filed"],
             "case": cl["case_name"], "status": cl["precedential_status"],
             "cited_by": int(cl["citation_count"] or 0), "author": op.get("author"),
             "text": op["text"]}, ensure_ascii=False))
    print(f"{n:,} opinions read, {kept:,} high-court opinions cite a block's sections", flush=True)

    # rank within each block
    by_mod = collections.defaultdict(list)
    for r in rows:
        by_mod[r["module"]].append(r)
    for mod, rs in by_mod.items():
        for i, r in enumerate(sorted(rs, key=lambda r: (-r["cited_by"], -r["hits"])), 1):
            r["landmark_rank"] = i
        for i, r in enumerate(sorted(rs, key=lambda r: r["date"], reverse=True), 1):
            r["recent_rank"] = i
    fields = ["module", "landmark_rank", "recent_rank", "court", "date", "case", "docket", "cluster",
              "status", "cited_by", "hits", "sections"]
    with open(out / "candidates.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        for r in sorted(rows, key=lambda r: (r["module"], r["landmark_rank"])):
            w.writerow({k: r[k] for k in fields})
    print(f"{len(rows):,} (opinion, block) pairs across {len(by_mod)} blocks -> {out / 'candidates.csv'}")


if __name__ == "__main__":
    a = sys.argv[1:]
    courts = set((a[a.index("--courts") + 1] if "--courts" in a else "tex,texcrimapp").split(","))
    main(a[0], a[1], a[2], courts)
