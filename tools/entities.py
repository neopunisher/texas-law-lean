#!/usr/bin/env python3
"""Stubs for outside entities (TxLaw/Entities.lean): check their witnesses,
track where the law refers to them, and say which references Texas law gives a
meaning to (TxLaw/Entities/Meanings.lean).

    lake env lean tools/viewer/EntitiesDump.lean > data/derived/entities.json
    python3 -I tools/entities.py . check   # ask Wikipedia about every witness
    python3 -I tools/entities.py . defs    # the quoted words are in the provisions
    python3 -I tools/entities.py . refs    # every reference in the corpus
    python3 -I tools/entities.py . cover   # reclassify refs.csv without rescanning

`check` writes results/entities/witnesses.csv: for each stub, whether its
Wikipedia article exists, is a single article (not a disambiguation page), the
title it resolves to, and its one-line description. A stub whose witness fails
is a pointer to nothing and should be fixed in TxLaw/Entities.lean.

`defs` checks every provision cited in TxLaw/Entities/Meanings.lean: the words
quoted from it occur in its text. (That the provision exists, the Lean kernel
proves.)

`refs` writes results/entities/refs.csv (one row per mention: where, which
stub, the words printed) and then does what `cover` does. "any neighboring
state" and its variants are resolved through the neighbor map to the four
states bordering Texas. The Texas Administrative Code (TAC-*) is not scanned:
it is only partly fetched, and partly from an unofficial copy.

`cover` adds to each row what the words refer to there and how far Texas law
defines it, and writes results/entities/counts.json (per stub) and
coverage.json (totals). The `refers` and `tier` columns are computed by the
patterns below, not proved:

    texas       the thing itself is one Texas law creates or, for Harris
                County, recognizes and defines
    defined     the thing is outside, but a provision that reaches this place
                defines the words printed
    classified  Texas law says only what kind of thing it is
    other       the words name something else here (the U.S. Supreme Court,
                another state's governor, Colorado County)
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


def quote_text(s):
    """Compare quotations without regard to line breaks, spacing or curly quotes."""
    s = s.replace("\u00ad", "").replace("\u201c", '"').replace("\u201d", '"').replace("\u2019", "'")
    return " ".join(s.split())


class Texts:
    """The text of a cited provision."""

    def __init__(self):
        self.state = {}
        self.harris = None
        self.houston = None

    def state_rows(self, code):
        if code not in self.state:
            rows = defaultdict(list)
            for line in (ROOT / "data" / "derived" / "text" / f"{code}.jsonl").open():
                d = json.loads(line)
                rows[d["label"].upper()].append(d)
            self.state[code] = rows
        return self.state[code]

    def harris_text(self, name):
        if self.harris is None:
            self.harris = {}
            for line in (ROOT / "data" / "derived" / "harris" / "text.jsonl").open():
                d = json.loads(line)
                self.harris[d["name"]] = d["text"]
        return self.harris.get(name, "")

    def houston_lines(self):
        if self.houston is None:
            text = (ROOT / "data" / "derived" / "houston" / "code.txt").read_text()
            # words split across printed lines
            self.houston = re.sub(r"(?<=[a-z])-\n(?=[a-z])", "", text).split("\n")
        return self.houston

    def segments(self, start, stop):
        """Each run of lines from one matching `start` to the next matching `stop`."""
        lines, out = self.houston_lines(), []
        for i, line in enumerate(lines):
            if start.match(line):
                j = i + 1
                while j < len(lines) and not stop.match(lines[j]):
                    j += 1
                out.append("\n".join(lines[i:j]))
        return out

    def of(self, cite):
        book, label = cite["book"], cite["label"]
        if book == "state":
            return "\n".join(d["text"] for d in self.state_rows(cite["code"]).get(label.upper(), []))
        if book == "harris":
            return self.harris_text(label)
        if book == "houston":
            stop = re.compile(r"^Secs?\. \d+-\d+")
            return "\n".join(self.segments(re.compile(rf"^Sec\. {re.escape(label)}\."), stop))
        # The Charter: find the article, then the section inside it.
        article, sec = label.split("\u00a7")
        arts = self.segments(re.compile(rf"^ARTICLE {article}\. "), re.compile(r"^ARTICLE [IVX]+[a-z-]*\. "))
        out = []
        for a in arts:
            lines = a.split("\n")
            for i, line in enumerate(lines):
                if re.match(rf"^(Section|SECTION|Sec\.) {sec}\.", line):
                    j = i + 1
                    while j < len(lines) and not re.match(r"^(Section|SECTION|Sec\.) \d", lines[j]):
                        j += 1
                    out.append("\n".join(lines[i:j]))
        return "\n".join(out)


def cite_name(c):
    if c["book"] == "state":
        return f"{c['code']} {c['label']}"
    return {"charter": "Houston Charter ", "houston": "Houston Code ", "harris": "Harris Code "}[c["book"]] + c["label"]


def defs():
    data, texts = load(), Texts()
    grounds = [(m["id"], g) for m in data["meanings"] for g in m["grounds"]]
    grounds += [(d["stub"], d["ground"]) for d in data["wordDefs"]]
    bad = [(sid, g) for sid, g in grounds if quote_text(g["words"]) not in quote_text(texts.of(g["cite"]))]
    for sid, g in bad:
        print(f"  NOT FOUND {sid}: {cite_name(g['cite'])}: {g['words']}")
    print(f"{len(grounds)} quotations from {len({cite_name(g['cite']) for _, g in grounds})} provisions, "
          f"{len(grounds) - len(bad)} found")
    return 1 if bad else 0


# -- What a mention refers to --------------------------------------------------

STATE_NAMES = ("Alabama|Alaska|Arizona|Arkansas|California|Colorado|Connecticut|Delaware|Florida|Georgia|"
               "Hawaii|Idaho|Illinois|Indiana|Iowa|Kansas|Kentucky|Louisiana|Maine|Maryland|Massachusetts|"
               "Michigan|Minnesota|Mississippi|Missouri|Montana|Nebraska|Nevada|New Hampshire|New Jersey|"
               "New Mexico|New York|North Carolina|North Dakota|Ohio|Oklahoma|Oregon|Pennsylvania|"
               "Rhode Island|South Carolina|South Dakota|Tennessee|Utah|Vermont|Virginia|Washington|"
               "West Virginia|Wisconsin|Wyoming")

BODIES = {"tx-governor": "governor", "tx-senate": "senate", "tx-house": "house",
          "tx-supreme": "supreme-court", "tx-cca": "court-of-criminal-appeals",
          "tx-legislature": "legislature"}

# "the governor of ..." someone else
ELSEWHERE = re.compile(
    r"^\s*of\s+(?:another\s+state|a\s+state\b(?!\s+of\s+(?:disaster|emergency))|"
    r"each\b[^.;,]{0,40}?\b[Ss]tate|"
    r"(?:the\s+)?(?:other|withdrawing|requesting|defaulting|sending|affected|host|party|receiving|demanding|"
    r"asylum|proper)\s+[Ss]tate|that\s+[Ss]tate|such\s+[Ss]tate|either\s+[Ss]tate|"
    r"any\s+(?:(?:other|signatory|member|party)\s+)*[Ss]tate|"
    r"the\s+[Ss]tate\s+(?:from\s+which|adopting|participating|in\s+which\s+the\s+pollution)|"
    r"(?:the\s+[Ss]tate\s+of\s+)?(?:" + STATE_NAMES + r")\b|the\s+District\s+of\s+Columbia)")

COMPACT_PARTY = re.compile(r"\b(?:party|member|compacting|signatory)\s+(?:state|jurisdiction)s?\b", re.I)

# A state's name that is part of the name of something else.
NAME_AFTER = re.compile(
    r"^,?\s*(?:native\b|Native\b|Achievement\b|Tests? of\b|Multiphasic|Institute of Technology|University\b|"
    r"State University|Graeme Baker|bulrush|Standard\b|rooms\b|Pacific\b|Barge\b|[Ss]treets\b|Navigation\b|"
    r"Park Pavilion|Bryant\b|French\b|B\. Ass|and Santa Fe\b|and Texas Intracoastal)")
NAME_BEFORE = re.compile(r"(?:Genealogical Society of|University of|Russell|\bWest)\s*$")


def referent(sid, printed, src, place, heading, text, start, end, data):
    """What the words at text[start:end] refer to: `sid` itself, or the kind of
    other thing."""
    before = " ".join(text[max(0, start - 90):start].split()) + " "
    before = before if text[:start].endswith((" ", "\n", "\t")) else before[:-1]
    after = " " + " ".join(text[end:end + 120].split()) if text[end:end + 1].isspace() else " ".join(text[end:end + 120].split())
    if sid in BODIES:
        body = BODIES[sid]
        if re.search(r"(?:United States|U\.\s?S\.|\b[Ff]ederal)\s*$", before) or \
           re.match(r"^\s*of\s+the\s+(?:United States|[Cc]ongress)", after):
            return "us-" + body
        if ELSEWHERE.match(after):
            return "other-state-office"
        if re.search(r"COMPACT|AGREEMENT", heading) and len(COMPACT_PARTY.findall(text)) >= 4 \
           and not re.match(r"^\s*of\s+(?:this\s+state|Texas|the\s+[Ss]tate\s+of\s+Texas)", after) \
           and not re.search(r"\bTexas\s*$", before):
            return "party-state-office"
        return sid
    if sid == "federal":
        words = printed.lower()
        if words == "federal agency" and (
                re.search(r"federal branch or (?:a )?$", before) or re.match(r"^\s*or (?:a )?federal branch", after)):
            return "foreign-bank-agency"
        for d in data["wordDefs"]:
            if d["stub"] == sid and d["phrase"] == words and not d["sameThing"] and in_scope(d["scope"], src, place):
                return "foreign-bank-agency"
        return sid
    if sid == "MX":
        return "New-Mexico" if re.search(r"\bNew\s*$", before) else sid
    if len(sid) == 2 and sid not in ("TX", "DC"):
        if NAME_AFTER.match(after) or NAME_BEFORE.search(before):
            return "proper-name"
        if sid == "CO" and not (printed.startswith("State of") or re.search(r"[Ss]tates? of $", before)
                                or (src == "WA" and place.split(".")[0] in ("41", "42", "43")
                                    and not re.match(r"^\s*(?:River|and (?:Lavaca|Tijuana) Rivers)", after))):
            return "county-river-or-street"
    return sid


def in_scope(scope, src, place):
    if scope["kind"] == "harris":
        return src == "HARRIS"
    if src != scope["code"]:
        return False
    if scope["kind"] == "chapters":
        return place.split(".")[0] in scope["values"]
    return place in scope["values"]


TIERS = ["texas", "defined", "classified", "other"]


def tier(sid, printed, src, place, who, data, standing):
    if sid.startswith("neighbor-of-TX:"):
        return "classified"
    if who != sid:
        return "other"
    if standing[sid] != "outside":
        return "texas"
    for d in data["wordDefs"]:
        if d["stub"] == sid and d["phrase"] == printed.lower() and d["sameThing"] \
           and in_scope(d["scope"], src, place):
            return "defined"
    return "classified"


def matches(pats, data, text):
    """(stub id, start, end, printed) for every mention in one text, in the order
    `refs` writes them."""
    for sid, _alias, rx in pats:
        for m in rx.finditer(text):
            yield sid, m.start(), m.end(), m.group(0)
    for m in NEIGHBOR.finditer(text):
        yield "neighbor-of-TX:" + "|".join(data["neighbors"]["TX"]), m.start(), m.end(), m.group(0)


def corpus_sources():
    return (s for s in sources() if not s[0].startswith("TAC-"))


def cover():
    """Classify the mentions already in refs.csv and write the counts."""
    data = load()
    pats = patterns(data["stubs"])
    standing = {m["id"]: m["standing"] for m in data["meanings"]}
    with (OUT / "refs.csv").open(newline="") as f:
        rows = list(csv.DictReader(f))
    by_place = defaultdict(list)
    for r in rows:
        by_place[(r["source"], r["place"])].append(r)

    headings = {}
    for src in {r["source"] for r in rows}:
        f = ROOT / "data" / "derived" / "text" / f"{src}.jsonl"
        if f.exists():
            for line in f.open():
                d = json.loads(line)
                headings[(src, d["label"])] = d.get("heading", "")

    texts = defaultdict(list)
    for src, place, text in corpus_sources():
        if (src, place) in by_place:
            texts[(src, place)].append(text)

    lost = 0
    for key, rs in by_place.items():
        src, place = key
        found = defaultdict(list)
        for text in texts[key]:
            for sid, a, b, printed in matches(pats, data, text):
                found[(sid, printed)].append((text, a, b))
        for r in rs:
            sid, printed = r["stub"], r["printed"]
            queue = found[(sid, printed)]
            if queue:
                # the occurrence whose surroundings are the ones recorded
                k = next((i for i, (t, a, b) in enumerate(queue)
                          if t[max(0, a - 60):b + 60].replace("\n", " ") == r["context"]), 0)
                text, a, b = queue.pop(k)
            else:
                # the text changed since `refs`: judge from the recorded context
                lost += 1
                text = r["context"]
                a = max(0, text.find(printed))
                b = a + len(printed)
            who = sid if sid.startswith("neighbor") else \
                referent(sid, printed, src, place, headings.get(key, ""), text, a, b, data)
            r["refers"] = who
            r["tier"] = tier(sid, printed, src, place, who, data, standing)

    with (OUT / "refs.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["source", "place", "stub", "printed", "context", "refers", "tier"])
        w.writeheader()
        w.writerows(rows)
    write_counts(rows, data, lost)
    return 0


def write_counts(rows, data, lost):
    """counts.json: per stub, its definition and what its places come to.
    A place counts once per stub, at the best tier of its mentions there."""
    meaning = {m["id"]: m for m in data["meanings"]}
    mentions = Counter(r["stub"] for r in rows)
    best = {}
    for r in rows:
        k = (r["stub"], r["source"], r["place"])
        if k not in best or TIERS.index(r["tier"]) < TIERS.index(best[k]):
            best[k] = r["tier"]
    tiers = defaultdict(Counter)
    for (sid, _, _), t in best.items():
        tiers[sid][t] += 1

    neighbor = "neighbor-of-TX:" + "|".join(data["neighbors"]["TX"])
    ids = [s["id"] for s in data["stubs"]] + [neighbor]
    counts = {}
    for sid in sorted(ids, key=lambda i: -mentions[i]):
        if sid == neighbor:
            ms = [meaning[i] for i in data["neighbors"]["TX"]]
            grounds = [g for m in ms for g in m["grounds"] if "boundary" in g["words"]
                       or (g["cite"]["label"] == "11.015")]
            standing = "outside"
        else:
            grounds, standing = meaning[sid]["grounds"], meaning[sid]["standing"]
        by = []
        for c in [g["cite"] for g in grounds] + [d["ground"]["cite"] for d in data["wordDefs"] if d["stub"] == sid]:
            if cite_name(c) not in by:
                by.append(cite_name(c))
        counts[sid] = {
            "mentions": mentions[sid],
            "places": sum(tiers[sid].values()),
            "standing": standing,
            # Does the project say what Texas law makes of it, and from where?
            # For "outside" this is a classification, not a definition of it.
            "defined_by": by,
            "covered": {t: tiers[sid][t] for t in TIERS},
        }
    (OUT / "counts.json").write_text(json.dumps(counts, indent=1) + "\n")

    total = {t: sum(c[t] for c in tiers.values()) for t in TIERS}
    others = Counter(r["refers"] for r in rows if r["tier"] == "other")
    summary = {
        "stubs": len(data["stubs"]),
        "stubs_by_standing": dict(Counter(m["standing"] for m in data["meanings"])),
        "stubs_with_no_provision": [m["id"] for m in data["meanings"] if not m["grounds"]],
        "mentions": len(rows),
        "mentions_by_tier": {t: sum(1 for r in rows if r["tier"] == t) for t in TIERS},
        "stub_places": len(best),
        "stub_places_by_tier": total,
        "distinct_places": len({(r["source"], r["place"]) for r in rows}),
        "mentions_of_something_else": dict(others.most_common()),
        "mentions_not_refound_in_text": lost,
    }
    (OUT / "coverage.json").write_text(json.dumps(summary, indent=1) + "\n")
    print(json.dumps(summary, indent=1))


def refs():
    data = load()
    pats = patterns(data["stubs"])
    rows = []
    for src, place, text in corpus_sources():
        for sid, a, b, printed in matches(pats, data, text):
            rows.append((src, place, sid, printed, text[max(0, a - 60):b + 60].replace("\n", " ")))
    OUT.mkdir(parents=True, exist_ok=True)
    with (OUT / "refs.csv").open("w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["source", "place", "stub", "printed", "context"])
        w.writerows(rows)
    print(f"{len(rows)} mentions in {len({(r[0], r[1]) for r in rows})} places")
    return cover()


if __name__ == "__main__":
    sys.exit({"check": check, "defs": defs, "refs": refs, "cover": cover}[CMD]())
