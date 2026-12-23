#!/usr/bin/env python3
"""Open US Law (Vaquill AI) as a second source for the Texas corpus.

    python3 -I tools/openuslaw.py fetch-census .   # Texas rows of the citation census, from GitHub (~10 MB)
    python3 -I tools/openuslaw.py fetch .          # the Texas Parquet files of the pinned snapshot (needs pyarrow to read)
    python3 -I tools/openuslaw.py census .         # results/openuslaw/cited-sections.csv, census.json
    python3 -I tools/openuslaw.py statutes .       # results/openuslaw/statutes.json, statutes-diff.csv, statutes-only.csv
    python3 -I tools/openuslaw.py regulations .    # results/openuslaw/tac.json, tac-chapters.csv
    python3 -I tools/openuslaw.py all .            # census, then statutes and regulations if the Parquet is on disk

What it is. Open US Law is a compilation of US statutes, regulations, AG
opinions, court rules and constitutions, normalised into one schema
(https://www.vaquill.ai/open-us-law, https://github.com/Vaquill-AI/open-us-law).
Its Texas statutes are scraped from the same Texas Legislative Council HTML that
tools/fetch.sh downloads, so for the codes it is an independent second parse of
the same source, not a different text. Its value here is:

  1. The citation census: how often Texas courts cite each section (10.7 million
     opinions from CourtListener). Joined to the corpus and to the blocks' cites,
     it ranks the sections courts lean on that no block models yet, and lists
     cited sections that no longer exist (repealed or renumbered).
  2. A cross-check of the statute text: every section is compared with
     data/derived/text/<CODE>.jsonl; a mismatch is a parse fault on one side or a
     currency difference, to be read.
  3. Texas Administrative Code chapters that no SOS request or LII fetch has
     delivered yet (tools/tac.py remains the official route).

Licence. The legal text is public domain. The compilation (schema, hierarchy,
citations) is CC BY-NC 4.0 from v2026.09 on ("Open US Law (v2026.09.1) by Vaquill
AI, CC BY-NC 4.0, https://huggingface.co/datasets/vaquill/open-us-law"). The
census carries no data licence of its own and asks for "Derived from
CourtListener, a project of Free Law Project". So the downloads stay under
data/raw/openuslaw/ (gitignored) and only counts and comparisons go to results/.

Snapshot. SNAPSHOT pins the version; Vaquill publishes one a quarter.
"""
import collections
import csv
import hashlib
import json
import pathlib
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import urllib.robotparser

SNAPSHOT = "v2026.09.1"
DATA_HOST = "https://oss-data-us.vaquill.ai"
CENSUS_BASE = "https://raw.githubusercontent.com/Vaquill-AI/open-us-law/main/citation-census"
CENSUS_FILES = ["statutes", "regulations", "constitutions", "court-rules"]
UA = "texas-law-research (+https://cartercole.net/bot)"
CREDIT = "Open US Law (v2026.09.1) by Vaquill AI, CC BY-NC 4.0, https://huggingface.co/datasets/vaquill/open-us-law"
CENSUS_CREDIT = "Citation counts: Open US Law citation census (Vaquill AI), derived from CourtListener, a project of Free Law Project"

# Code names as courts write them, after normalise() (lower case, no "tex."/"ann."/punctuation).
CODE_WORDS = [
    ("PE", ["penal", "pen"]),
    ("CP", ["civ prac & rem", "civ prac and rem", "civil practice and remedies", "civil practice & remedies",
            "civ prac & rems", "cprc"]),
    ("FA", ["fam", "family"]),
    ("HS", ["health & safety", "health and safety", "health & safe", "health & saf"]),
    ("GV", ["gov't", "govt", "government", "gov"]),
    ("TN", ["transp", "transportation", "trans"]),
    ("TX", ["tax"]),
    ("PR", ["prop", "property"]),
    ("BC", ["bus & com", "bus & comm", "bus and com", "business & commerce", "business and commerce",
            "bus & commerce"]),
    ("LA", ["lab", "labor"]),
    ("OC", ["occ", "occupations", "occupation"]),
    ("ED", ["educ", "education", "edu"]),
    ("LG", ["loc gov't", "loc govt", "local government", "local gov't", "loc gov"]),
    ("UT", ["util", "utilities", "util'"]),
    ("WA", ["water", "wat"]),
    ("IN", ["ins", "insurance"]),
    ("EL", ["elec", "election"]),
    ("FI", ["fin", "finance"]),
    ("BO", ["bus orgs", "bus org", "business organizations", "bus orgs'"]),
    ("ES", ["est", "estates"]),
    ("HR", ["hum res", "human resources", "hum resources"]),
    ("AG", ["agric", "agriculture", "agri", "ag"]),
    ("AL", ["alco bev", "alcoholic beverage", "alco bev'", "alc bev"]),
    ("NR", ["nat res", "natural resources", "nat resources"]),
    ("PW", ["parks & wild", "parks and wildlife", "parks & wildlife", "parks & wildl"]),
    ("SD", ["spec dist", "special district local laws", "spec dist loc laws"]),
    ("CR", ["code crim proc", "crim proc", "code of criminal procedure", "crim proc code", "code crim pro",
            "criminal procedure"]),
]
WORDS = {w: c for c, ws in CODE_WORDS for w in ws}
# Former codes and acts that courts still cite; counted, never matched to the corpus.
FORMER = {"prob": "Probate Code (repealed 2014)", "probate": "Probate Code (repealed 2014)",
          "ins code art": "Insurance Code articles (recodified)", "rev civ stat": "Revised Civil Statutes",
          "rev civ stat art": "Revised Civil Statutes", "civ stat": "Revised Civil Statutes",
          "rev civ stat art 4590i": "Revised Civil Statutes", "rev civ stat ann art": "Revised Civil Statutes"}
ROMAN = {v: i + 1 for i, v in enumerate(
    "i ii iii iv v vi vii viii ix x xi xii xiii xiv xv xvi xvii xviii xix xx".split())}

STAT = re.compile(r"^(?:\d+\s+)?(?:(?:tex(?:as)?|v\.?t\.?c\.?a\.?|vernon'?s(?: texas)?)\b)?(.*?)(?:§|\bsec\.?|\bart\.?)\s*([0-9][0-9a-z.\-]*)$")
CONST = re.compile(r"^(?:tex(?:as)?\.?\s*const(?:itution)?\.?)\s*art(?:icle|\.)?\s*([ivxl]+|\d+)\s*,?\s*(?:§|sec\.?)\s*([0-9]+[a-z\-0-9]*)")
TAC = re.compile(r"^(\d+)\s+tex(?:as)?\.?\s*admin(?:istrative)?\.?\s*code\s*(?:ann\.?\s*)?(?:§|sec\.?)\s*(\d+)\.(\d+[a-z]?)")


def normalise(name):
    s = name.lower().replace("’", "'")
    s = re.sub(r"\b(ann|annotated|code|vernon's|vernon|supp|west|tex|texas)\b\.?", " ", s)
    s = s.replace(".", " ").replace(",", " ")
    return re.sub(r"\s+", " ", s).strip()


def parse_statute(key):
    """'tex. penal code ann. § 31.03' -> ('PE', '31.03'); constitution -> ('CN', '1.10'); else None."""
    k = key.strip().lower()
    m = CONST.match(k)
    if m:
        art = m.group(1)
        art = ROMAN.get(art, art) if not art.isdigit() else int(art)
        return ("CN", f"{art}.{m.group(2)}")
    m = STAT.match(k)
    if not m:
        return None
    words, label = normalise(m.group(1)), m.group(2).rstrip(".-").upper()
    if words in FORMER:
        return ("FORMER:" + FORMER[words], label)
    code = WORDS.get(words)
    return (code, label) if code else None


def rows(path):
    with open(path, newline="") as f:
        return list(csv.DictReader(f))


def corpus(root):
    """{(code, LABEL): chapter} for every section of the 31 codes."""
    out = {}
    for p in sorted((root / "data/derived/text").glob("*.jsonl")):
        code = p.stem
        if not re.fullmatch(r"[A-Z0-9]{2}", code):
            continue
        for line in open(p):
            s = json.loads(line)
            out[(code, s["label"].upper())] = s["chapter"]
    return out


def block_cites(root):
    """{(code, LABEL): [block, ...]} from results/rules.csv (passing blocks only)."""
    out = collections.defaultdict(list)
    for r in rows(root / "results/rules.csv"):
        if r["passes"] != "1":
            continue
        b = r["file"].removeprefix("TxLaw/Rules/").removesuffix(".lean").replace("/", ".")
        for c in r["cites"].split():
            code, _, lab = c.partition(":")
            out[(code, lab.upper())].append(b)
    return out


# ---------------------------------------------------------------- fetching

def allowed(url):
    """robots.txt for the URL's host; a ClaudeBot-specific Disallow counts (docs/SOURCES.md)."""
    u = urllib.parse.urlsplit(url)
    robots = f"{u.scheme}://{u.netloc}/robots.txt"
    rp = urllib.robotparser.RobotFileParser(robots)
    # Read robots.txt with our own User-Agent: RobotFileParser.read() sends Python's default one,
    # which some CDNs answer with 403, and it takes any 403 as "disallow all".
    req = urllib.request.Request(robots, headers={"User-Agent": UA})
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            rp.parse(r.read().decode("utf-8", "replace").splitlines())
    except urllib.error.HTTPError as e:
        if e.code in (401, 403):
            return False  # robots.txt itself refused to us: treat as disallowed
        return True  # 404 and other 4xx/5xx: no robots.txt, nothing forbids it
    except Exception:
        return True  # no robots.txt reachable: nothing forbids it
    return rp.can_fetch("ClaudeBot", url) and rp.can_fetch(UA, url)


def get(url, dest=None):
    if not allowed(url):
        raise SystemExit(f"robots.txt disallows {url}")
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=120) as r:
        if dest is None:
            return r.read()
        dest.parent.mkdir(parents=True, exist_ok=True)
        tmp = dest.with_suffix(dest.suffix + ".part")
        h = hashlib.sha256()
        with open(tmp, "wb") as f:
            while chunk := r.read(1 << 20):
                f.write(chunk)
                h.update(chunk)
        tmp.replace(dest)
        return h.hexdigest()


def fetch_census(root):
    out = root / "data/raw/openuslaw/census"
    for cat in CENSUS_FILES:
        dest = out / f"{cat}-tx.csv"
        get(f"{CENSUS_BASE}/citations/{cat}/tx.csv", dest)
        print(f"{dest.relative_to(root)}: {sum(1 for _ in open(dest)) - 1:,} rows")
        time.sleep(1)
    get(f"{CENSUS_BASE}/README.md", out / "README.md")


def manifest_entries(obj):
    """Walk index.json for file entries: dicts with a path/name/url ending .parquet."""
    if isinstance(obj, dict):
        name = next((obj[k] for k in ("path", "name", "file", "key", "url") if isinstance(obj.get(k), str)), None)
        if name and name.endswith(".parquet"):
            yield {"name": name, "sha256": obj.get("sha256") or obj.get("sha256sum") or obj.get("checksum"),
                   "bytes": obj.get("bytes") or obj.get("size")}
        for v in obj.values():
            yield from manifest_entries(v)
    elif isinstance(obj, list):
        for v in obj:
            yield from manifest_entries(v)


def fetch(root):
    out = root / "data/raw/openuslaw" / SNAPSHOT
    out.mkdir(parents=True, exist_ok=True)
    idx = json.loads(get(f"{DATA_HOST}/index.json"))
    (out / "index.json").write_text(json.dumps(idx, indent=1))
    want = [e for e in manifest_entries(idx)
            if SNAPSHOT in e["name"] or not e["name"].startswith(("v20", "/v20", "http"))]
    want = [e for e in want if re.search(r"(^|/)us_tx_", e["name"])]
    if not want:
        raise SystemExit(f"no us_tx_*.parquet in {DATA_HOST}/index.json for {SNAPSHOT}; see {out / 'index.json'}")
    log = []
    for e in want:
        name = e["name"]
        url = name if name.startswith("http") else f"{DATA_HOST}/{name.lstrip('/')}"
        if SNAPSHOT not in url:
            url = f"{DATA_HOST}/{SNAPSHOT}/{pathlib.PurePosixPath(name).name}"
        dest = out / pathlib.PurePosixPath(name).name
        if dest.exists() and e["sha256"] and hashlib.sha256(dest.read_bytes()).hexdigest() == e["sha256"]:
            print(f"have {dest.name}")
            continue
        digest = get(url, dest)
        ok = (not e["sha256"]) or digest == e["sha256"]
        print(f"{dest.name}: {dest.stat().st_size:,} bytes, sha256 {'ok' if ok else 'MISMATCH'}")
        if not ok:
            dest.rename(dest.with_suffix(".bad"))
        log.append({"file": dest.name, "url": url, "sha256": digest, "expected": e["sha256"], "ok": ok,
                    "fetched": time.strftime("%Y-%m-%d")})
        time.sleep(1)
    with open(out / "manifest.csv", "a", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["file", "url", "sha256", "expected", "ok", "fetched"])
        if f.tell() == 0:
            w.writeheader()
        w.writerows(log)


# ---------------------------------------------------------------- census

def census(root):
    src = root / "data/raw/openuslaw/census/statutes-tx.csv"
    if not src.exists():
        raise SystemExit(f"{src.relative_to(root)} missing: run `python3 -I tools/openuslaw.py fetch-census .`")
    have = corpus(root)
    cites = block_cites(root)
    agg = {}
    unparsed = collections.Counter()
    former = collections.Counter()
    for r in rows(src):
        occ = int(r["occurrences"] or 0)
        p = parse_statute(r["citation_key"])
        if p is None:
            unparsed[r["citation_key"]] += occ
            continue
        code, label = p
        if code.startswith("FORMER:"):
            former[code[7:]] += occ
            continue
        a = agg.setdefault((code, label), {"occurrences": 0, "opinions": 0, "courts": 0,
                                           "first_year": 9999, "last_year": 0, "variants": 0})
        a["occurrences"] += occ
        # opinions/courts cannot be summed across variants (README): keep the largest as a lower bound.
        a["opinions"] = max(a["opinions"], int(r["opinions"] or 0))
        a["courts"] = max(a["courts"], int(r["courts"] or 0))
        if r["first_year"]:
            a["first_year"] = min(a["first_year"], int(r["first_year"]))
        if r["last_year"]:
            a["last_year"] = max(a["last_year"], int(r["last_year"]))
        a["variants"] += 1

    out_rows = []
    for (code, label), a in agg.items():
        exists = (code, label) in have
        blocks = sorted(set(cites.get((code, label), [])))
        out_rows.append({"code": code, "section": label, "chapter": have.get((code, label), ""),
                         "exists": int(exists), "occurrences": a["occurrences"], "opinions": a["opinions"],
                         "courts": a["courts"], "first_year": a["first_year"] if a["first_year"] != 9999 else "",
                         "last_year": a["last_year"] or "", "variants": a["variants"],
                         "blocks": " ".join(blocks), "kind": ""})
    out_rows.sort(key=lambda r: -r["occurrences"])

    res = root / "results/openuslaw"
    res.mkdir(parents=True, exist_ok=True)
    with open(res / "cited-sections.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(out_rows[0]))
        w.writeheader()
        w.writerows(out_rows)

    for r in out_rows:
        r["kind"] = ("section" if r["exists"] else
                     "range" if re.search(r"\d-", r["section"]) else
                     "chapter" if re.fullmatch(r"\d+[A-Z]?", r["section"]) else "absent")
    live = [r for r in out_rows if r["exists"]]
    gone = [r for r in out_rows if r["kind"] == "absent"]
    kinds = collections.Counter(r["kind"] for r in out_rows)
    modelled = [r for r in live if r["blocks"]]
    occ_live = sum(r["occurrences"] for r in live)
    occ_mod = sum(r["occurrences"] for r in modelled)
    per_code = {}
    for r in live:
        pc = per_code.setdefault(r["code"], {"sections_cited": 0, "occurrences": 0, "sections_modelled": 0,
                                             "occurrences_modelled": 0, "top_unmodelled": []})
        pc["sections_cited"] += 1
        pc["occurrences"] += r["occurrences"]
        if r["blocks"]:
            pc["sections_modelled"] += 1
            pc["occurrences_modelled"] += r["occurrences"]
        elif len(pc["top_unmodelled"]) < 10:
            pc["top_unmodelled"].append({"section": r["section"], "occurrences": r["occurrences"],
                                         "opinions": r["opinions"], "last_year": r["last_year"]})
    for pc in per_code.values():
        pc["occurrence_pct_modelled"] = round(100 * pc["occurrences_modelled"] / pc["occurrences"], 2) if pc["occurrences"] else 0.0
    occ_parsed = sum(a["occurrences"] for a in agg.values())
    summary = {
        "credit": CENSUS_CREDIT,
        "source": f"{CENSUS_BASE}/citations/statutes/tx.csv",
        "census_rows": sum(1 for _ in open(src)) - 1,
        "occurrences_parsed": occ_parsed,
        "occurrences_unparsed": sum(unparsed.values()),
        "occurrences_former_codes": dict(former.most_common()),
        "sections_cited": len(live),
        "sections_cited_modelled": len(modelled),
        "occurrences_to_live_sections": occ_live,
        "occurrences_to_modelled_sections": occ_mod,
        "occurrence_pct_modelled": round(100 * occ_mod / occ_live, 2) if occ_live else 0.0,
        "cited_labels_by_kind": dict(kinds),
        "cited_but_not_in_corpus": len(gone),
        "occurrences_not_in_corpus": sum(r["occurrences"] for r in gone),
        "top_unmodelled": [{k: r[k] for k in ("code", "section", "occurrences", "opinions", "last_year")}
                           for r in live if not r["blocks"]][:50],
        "top_not_in_corpus": [{k: r[k] for k in ("code", "section", "occurrences", "last_year")} for r in gone[:50]],
        "top_unparsed": [{"citation": k, "occurrences": v} for k, v in unparsed.most_common(25)],
        "per_code": dict(sorted(per_code.items())),
    }
    (res / "census.json").write_text(json.dumps(summary, indent=1) + "\n")
    print(f"census: {occ_parsed:,} of {occ_parsed + sum(unparsed.values()) + sum(former.values()):,} occurrences parsed; "
          f"{len(live):,} live sections cited, {len(modelled):,} of them cited by a block "
          f"({summary['occurrence_pct_modelled']}% of occurrences); {len(gone):,} cited labels not in the corpus")
    for r in summary["top_unmodelled"][:10]:
        print(f"  {r['code']} {r['section']:<10} {r['occurrences']:>6,} occurrences, last {r['last_year']}")


# ---------------------------------------------------------------- Parquet

def parquet_rows(root, kind):
    try:
        import pyarrow.parquet as pq
    except ImportError:
        raise SystemExit("pyarrow is needed: pip install pyarrow")
    d = root / "data/raw/openuslaw" / SNAPSHOT
    files = sorted(p for p in d.glob("us_tx_*.parquet") if kind in p.name)
    if not files:
        return None, []
    out = []
    for p in files:
        out.extend(pq.read_table(p).to_pylist())
    return files, out


def joined(rs):
    """Rows may be chunks of one section (chunk_index/total_chunks): join them by act_id/raw_node_id."""
    by = collections.OrderedDict()
    for r in rs:
        key = r.get("raw_node_id") or r.get("act_id") or r.get("citation") or id(r)
        by.setdefault(key, []).append(r)
    out = []
    for parts in by.values():
        parts.sort(key=lambda r: r.get("chunk_index") or 0)
        head = dict(parts[0])
        if len(parts) > 1:
            head["text"] = "\n".join(p.get("text") or "" for p in parts)
        out.append(head)
    return out


def words(s):
    s = re.sub(r"^\s*(?:Sec|Art)\.\s*[0-9A-Za-z.\-]+\.\s*", "", s or "")
    return re.sub(r"[^a-z0-9]+", " ", s.lower()).split()


def code_of_row(r):
    for k in ("title_code", "top_level_title", "title_name", "title", "citation", "display_path", "breadcrumb"):
        v = r.get(k)
        if isinstance(v, list):
            v = " ".join(map(str, v))
        if not v:
            continue
        v = str(v)
        if re.fullmatch(r"[A-Z0-9]{2}", v):
            return v
        if "constitution" in v.lower():
            return "CN"
        n = normalise(re.sub(r"(?:§|\bsec\.?|\bart\.?).*$", "", v, flags=re.I))
        if n in WORDS:
            return WORDS[n]
        for name, c in sorted(WORDS.items(), key=lambda x: -len(x[0])):
            if len(name) > 4 and name in n:
                return c
    return None


def statutes(root):
    files, raw = parquet_rows(root, "statute")
    if not files:
        print(f"statutes: no us_tx_*statute*.parquet under data/raw/openuslaw/{SNAPSHOT}; run `fetch` first")
        return
    rs = joined(raw)
    ours = {}
    for p in sorted((root / "data/derived/text").glob("*.jsonl")):
        if re.fullmatch(r"[A-Z0-9]{2}", p.stem):
            for line in open(p):
                s = json.loads(line)
                ours[(p.stem, s["label"].upper())] = s["text"]
    theirs = {}
    nocode = 0
    for r in rs:
        code = code_of_row(r)
        label = str(r.get("section_number") or "").strip().upper().rstrip(".")
        if not code or not label:
            nocode += 1
            continue
        theirs.setdefault((code, label), r)
    same, differ, diff_rows = 0, 0, []
    import difflib
    for k in sorted(set(ours) & set(theirs)):
        a, b = words(ours[k]), words(theirs[k].get("text"))
        if a == b:
            same += 1
            continue
        ratio = difflib.SequenceMatcher(None, a, b, autojunk=False).ratio() if len(a) + len(b) < 40000 else 0.0
        if ratio > 0.995:
            same += 1
            continue
        differ += 1
        diff_rows.append({"code": k[0], "section": k[1], "similarity": round(ratio, 4), "our_words": len(a),
                          "their_words": len(b), "source_url": theirs[k].get("source_url", ""),
                          "act_status": theirs[k].get("act_status", "")})
    only_ours = sorted(set(ours) - set(theirs))
    only_theirs = sorted(set(theirs) - set(ours))
    res = root / "results/openuslaw"
    res.mkdir(parents=True, exist_ok=True)
    diff_rows.sort(key=lambda r: r["similarity"])
    with open(res / "statutes-diff.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["code", "section", "similarity", "our_words", "their_words", "source_url", "act_status"])
        w.writeheader()
        w.writerows(diff_rows)
    with open(res / "statutes-only.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["side", "code", "section"])
        w.writerows([("ours", c, l) for c, l in only_ours] + [("openuslaw", c, l) for c, l in only_theirs])
    per = collections.Counter(c for c, _ in only_ours)
    summary = {
        "credit": CREDIT, "snapshot": SNAPSHOT, "files": [f.name for f in files],
        "columns": sorted(raw[0].keys()) if raw else [],
        "rows": len(raw), "sections": len(rs), "rows_without_code_or_label": nocode,
        "ours": len(ours), "theirs_matched_to_a_code": len(theirs),
        "both": same + differ, "same_text": same, "different_text": differ,
        "only_ours": len(only_ours), "only_ours_by_code": dict(per.most_common()),
        "only_theirs": len(only_theirs),
    }
    (res / "statutes.json").write_text(json.dumps(summary, indent=1) + "\n")
    print(f"statutes: {summary['both']:,} sections in both, {same:,} same words, {differ:,} differ; "
          f"{len(only_ours):,} only here, {len(only_theirs):,} only in Open US Law")


def regulations(root):
    files, raw = parquet_rows(root, "regulation")
    if not files:
        print(f"regulations: no us_tx_*regulation*.parquet under data/raw/openuslaw/{SNAPSHOT}; run `fetch` first")
        return
    rs = joined(raw)
    held = set()
    idx = root / "data/raw/tac/index/chapters.csv"
    on_disk = set()
    if idx.exists():
        for r in rows(idx):
            t, c = r.get("title"), r.get("chapter")
            if t and c:
                key = (str(t), str(c))
                held.add(key)
                if (r.get("on_disk") or r.get("have") or "").lower() in ("1", "true", "yes"):
                    on_disk.add(key)
    chapters = collections.Counter()
    unparsed = 0
    for r in rs:
        num = str(r.get("section_number") or "")
        cit = str(r.get("citation") or r.get("citation_short") or "")
        m = TAC.match(cit.lower()) if cit else None
        t = str(r.get("title_number") or (m.group(1) if m else "")).strip()
        c = str(r.get("chapter") or (m.group(2) if m else "")).strip()
        if not c and re.fullmatch(r"\d+\.\d+[a-z]?", num, re.I):
            c = num.split(".")[0]
        c = re.sub(r"^chapter\s+", "", c, flags=re.I)
        if not (t and c):
            unparsed += 1
            continue
        chapters[(t, c)] += 1
    res = root / "results/openuslaw"
    res.mkdir(parents=True, exist_ok=True)
    with open(res / "tac-chapters.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["title", "chapter", "rules_in_openuslaw", "in_sos_index", "on_disk_from_sos_or_lii"])
        for (t, c), k in sorted(chapters.items(), key=lambda x: (int(x[0][0]) if x[0][0].isdigit() else 0, x[0][1])):
            w.writerow([t, c, k, int((t, c) in held), int((t, c) in on_disk)])
    gap = [k for k in chapters if k not in on_disk]
    summary = {"credit": CREDIT, "snapshot": SNAPSHOT, "files": [f.name for f in files],
               "columns": sorted(raw[0].keys()) if raw else [], "rows": len(raw), "rules": len(rs),
               "rules_without_title_or_chapter": unparsed, "chapters": len(chapters),
               "chapters_not_on_disk_here": len(gap),
               "rules_in_chapters_not_on_disk": sum(chapters[k] for k in gap)}
    (res / "tac.json").write_text(json.dumps(summary, indent=1) + "\n")
    print(f"regulations: {len(rs):,} TAC rules in {len(chapters):,} chapters; "
          f"{len(gap):,} chapters ({summary['rules_in_chapters_not_on_disk']:,} rules) not on disk from SOS or LII")


def main(argv):
    if not argv or argv[0] not in ("fetch-census", "fetch", "census", "statutes", "regulations", "all"):
        print(__doc__)
        return 2
    root = pathlib.Path(argv[1] if len(argv) > 1 else ".").resolve()
    cmd = argv[0]
    if cmd == "fetch-census":
        fetch_census(root)
    elif cmd == "fetch":
        fetch(root)
    elif cmd == "census":
        census(root)
    elif cmd == "statutes":
        statutes(root)
    elif cmd == "regulations":
        regulations(root)
    else:
        census(root)
        statutes(root)
        regulations(root)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
