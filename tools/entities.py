#!/usr/bin/env python3
"""Stubs for outside entities (TxLaw/Entities.lean): check their witnesses and
track where the law refers to them.

    lake env lean tools/viewer/EntitiesDump.lean > data/derived/entities.json
    python3 -I tools/entities.py . check   # ask Wikipedia about every witness
    python3 -I tools/entities.py . refs    # every reference in the corpus

`check` writes results/entities/witnesses.csv: for each stub, whether its
Wikipedia article exists, is a single article (not a disambiguation page), the
title it resolves to, and its one-line description. A stub whose witness fails
is a pointer to nothing and should be fixed in TxLaw/Entities.lean.

`refs` writes results/entities/refs.csv (one row per mention: where, which
stub, the words printed) and results/entities/counts.json. "any neighboring
state" and its variants are resolved through the neighbor map to the four
states bordering Texas. Each row is a place where the law leans on something
this project only stubs: a definition still owed.
"""

import csv
import json
import re
import sys
import time
import urllib.parse
import urllib.request
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
CMD = sys.argv[2] if len(sys.argv) > 2 else "refs"
OUT = ROOT / "results" / "entities"
UA = "texas-law-lean-stub-check/0.1 (research; one request at a time)"


def load():
    return json.loads((ROOT / "data" / "derived" / "entities.json").read_text())


def get_json(url, tries=6):
    """GET with back-off: Wikipedia answers 429 to a client that asks too fast."""
    for k in range(tries):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=30) as r:
                return json.loads(r.read())
        except urllib.error.HTTPError as e:
            if e.code != 429 or k == tries - 1:
                raise
            wait = int(e.headers.get("Retry-After") or 0) or 15 * (k + 1)
            print(f"  rate limited; waiting {wait}s", file=sys.stderr)
            time.sleep(wait)


def check():
    """Ask the MediaWiki API about every witness, 50 titles a request."""
    data = load()
    stubs = data["stubs"]
    title_of = {s["id"]: urllib.parse.unquote(s["url"].rsplit("/wiki/", 1)[1]).replace("_", " ") for s in stubs}
    pages, redirects, normalized = {}, {}, {}
    titles = sorted(set(title_of.values()))
    for k in range(0, len(titles), 50):
        q = urllib.parse.urlencode({
            "action": "query", "format": "json", "formatversion": "2", "redirects": "1",
            "prop": "pageprops|description", "ppprop": "disambiguation",
            "titles": "|".join(titles[k:k + 50])})
        j = get_json("https://en.wikipedia.org/w/api.php?" + q)["query"]
        for n in j.get("normalized", []):
            normalized[n["from"]] = n["to"]
        for n in j.get("redirects", []):
            redirects[n["from"]] = n["to"]
        for pg in j.get("pages", []):
            pages[pg["title"]] = pg
        time.sleep(1)
    rows = []
    for s in stubs:
        t = title_of[s["id"]]
        t = normalized.get(t, t)
        t2 = redirects.get(t, t)
        pg = pages.get(t2, {})
        if not pg or pg.get("missing"):
            status = "missing"
        elif "disambiguation" in pg.get("pageprops", {}):
            status = "disambiguation page"
        else:
            status = "ok"
        rows.append({"id": s["id"], "url": s["url"], "status": status,
                     "resolved": pg.get("title", ""), "redirected": "yes" if t2 != t else "",
                     "description": pg.get("description", "")})
    OUT.mkdir(parents=True, exist_ok=True)
    with (OUT / "witnesses.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    bad = [r for r in rows if r["status"] != "ok"]
    print(f"{len(rows)} witnesses, {len(rows) - len(bad)} ok")
    for r in rows:
        if r["status"] != "ok" or r["redirected"]:
            print(f"  {r['id']}: {r['status']}{' (redirects to ' + r['resolved'] + ')' if r['redirected'] else ''}")
    return 1 if bad else 0


NEIGHBOR = re.compile(
    r"\b(?:any|a|an|each|the|another)\s+(?:other\s+)?(neighboring|adjoining|bordering|contiguous|adjacent)\s+states?\b",
    re.I)


def patterns(stubs):
    """(stub id, compiled regex). Lower-case aliases ("the senate") match any
    case; names match as printed."""
    out = []
    for s in stubs:
        for a in s["aliases"]:
            flags = re.I if a == a.lower() else 0
            # Not the river, county, parish or street named for it, and not
            # "New Mexico" or "Gulf of Mexico" for Mexico.
            pre = r"(?<![\w-])(?<!New )(?<!Gulf of )" if a == "Mexico" else r"(?<![\w-])"
            post = r"(?![\w-])(?! (?:River|Rivers|County|Counties|Parish|Street|Avenue|Boulevard|Road|Bay|Lake|Valley|Basin|Compact|City)\b)"
            out.append((s["id"], a, re.compile(pre + re.escape(a) + post, flags)))
    return out


def sources():
    """(source, place, text) for every section and provision with text."""
    for f in sorted((ROOT / "data" / "derived" / "text").glob("*.jsonl")):
        for line in f.open():
            d = json.loads(line)
            yield f.stem, d["label"], d["text"]
    p = ROOT / "data" / "derived" / "harris" / "text.jsonl"
    if p.exists():
        for line in p.open():
            d = json.loads(line)
            yield "HARRIS", f"{d['chapter']}:{d['name']}", d["text"]
    p = ROOT / "data" / "derived" / "houston" / "code.txt"
    if p.exists():
        cur, buf = None, []
        for line in p.read_text().split("\n"):
            m = re.match(r"^Secs?\. (\d+-\d+(?:\.\d+)?)", line)
            if m:
                if cur:
                    yield "HOUSTON", cur, " ".join(buf)
                cur, buf = m.group(1), []
            buf.append(line)
        if cur:
            yield "HOUSTON", cur, " ".join(buf)


def refs():
    data = load()
    pats = patterns(data["stubs"])
    tx_neighbors = data["neighbors"]["TX"]
    rows = []
    for src, place, text in sources():
        for sid, alias, rx in pats:
            for m in rx.finditer(text):
                rows.append((src, place, sid, m.group(0), text[max(0, m.start() - 60):m.end() + 60].replace("\n", " ")))
        for m in NEIGHBOR.finditer(text):
            rows.append((src, place, "neighbor-of-TX:" + "|".join(tx_neighbors), m.group(0),
                         text[max(0, m.start() - 60):m.end() + 60].replace("\n", " ")))
    OUT.mkdir(parents=True, exist_ok=True)
    with (OUT / "refs.csv").open("w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["source", "place", "stub", "printed", "context"])
        w.writerows(rows)
    by_stub = Counter(r[2] for r in rows)
    places = defaultdict(set)
    for r in rows:
        places[r[2]].add((r[0], r[1]))
    counts = {k: {"mentions": v, "places": len(places[k])} for k, v in by_stub.most_common()}
    (OUT / "counts.json").write_text(json.dumps(counts, indent=1))
    print(f"{len(rows)} mentions of {len(by_stub)} stubs in {len({(r[0], r[1]) for r in rows})} places")
    for k, v in list(counts.items())[:15]:
        print(f"  {v['mentions']:7} mentions in {v['places']:6} places  {k}")
    return 0


if __name__ == "__main__":
    sys.exit({"check": check, "refs": refs}[CMD]())
