#!/usr/bin/env python3
"""Find duplicate and near-duplicate text in the Harris County Code.

    python3 -I tools/harris_dedup.py <project root> [--report]

Reads data/derived/harris/text.jsonl and results/harris/coverage.csv and writes
data/harris/norms/dups.json. With --report, also prints a summary.

Normalization (before any comparison):
  * the site's session-timeout footer (the "Session Timeout..." block and the
    "All content maintained by Harris County" line) is dropped;
  * history tags are dropped: "(Order of ...)", "(Ord. ...)", "Amended by
    Ord. on ...", "Adopted <date>", "Effective <date>", "(Act of ...)";
  * case is folded, punctuation other than § . % $ / - is turned into spaces,
    whitespace is collapsed.

Two levels:
  provision  whole provisions with at least MIN_PROV_WORDS words after
             normalization;
  paragraph  single lines (text split on "\\n") with at least MIN_PARA_WORDS
             words, excluding lines of provisions already in a provision
             cluster with the same provision as canonical.

Similarity: J = Jaccard index of the sets of SHINGLE-word shingles, and
R = difflib's word-sequence ratio (2*matched words / total words). Two members
are "identical" when their normalized texts are equal and "near" when
J >= NEAR (0.80), or when J >= RATIO_FLOOR (0.40) and R >= RATIO (0.85).
The thresholds were chosen by reading the pairs in each band: J >= 0.80 pairs
are always the same clause with edits; short texts lose 5 shingles per changed
word, so pairs with J in 0.6-0.8 (e.g. the SOB "permit required" sections for
motels, cabarets and bookstores, or the two hearing-examiner sections of
chapters 19 and 36) are still the same clause with one or two substitutions,
which R catches (R >= 0.85 means at most ~15% of words differ); pairs below
these lines are the same template filled in differently or merely related
text (two boards' bylaws), which is not a duplicate for dedup purposes. A cluster is the connected component of the
"near or identical" graph; its canonical member is the first in document
order; it is "identical" when every member normalizes to the canonical's
text, otherwise "differing" with a word-level diff summary of each member
against the canonical.

Each cluster also gets a `boilerplate` tag when its text is a recognised
kind of boilerplate (severability, definitions, penalty, history ...).
"""
import collections
import csv
import difflib
import json
import pathlib
import re
import sys

SHINGLE = 5
NEAR = 0.80
RATIO = 0.85      # difflib word-sequence ratio, used when Jaccard is in [RATIO_FLOOR, NEAR)
RATIO_FLOOR = 0.40
MIN_PROV_WORDS = 20
MIN_PARA_WORDS = 15
DF_CAP = 60  # shingles occurring in more units than this are not used to find candidates

FOOTER = {
    "×", "session timeout...", "ok",
    "please save all of your changes, then refresh your page to refresh your session",
}
FOOTER_RE = re.compile(r"^(your session will timeout in .*|all content maintained by harris county.*)$", re.I)
HISTORY_RE = [
    re.compile(r"\((?:[^()]*\b(?:order|ord\.|orders|act of|amended|adopted)\b[^()]*)\)", re.I),
    re.compile(r"amended by ord\.? on \d{1,2}/\d{1,2}/\d{2,4}", re.I),
    re.compile(r"^(adopted|effective|approved|revised|amended)\s+[a-z]+\.?\s+\d{1,2},\s*\d{4}\.?$", re.I),
]


def clean_lines(text):
    """The provision's lines (1-based numbering is the index + 1), footer blanked."""
    if not text:
        return []
    out = []
    for ln in text.split("\n"):
        s = ln.strip()
        if s.lower() in FOOTER or FOOTER_RE.match(s):
            out.append("")
        else:
            out.append(ln)
    return out


def norm(s):
    for rx in HISTORY_RE:
        s = rx.sub(" ", s)
    s = s.lower()
    s = re.sub(r"[“”\"'’‘`]", "", s)
    s = re.sub(r"[^\w§.%$/\-]+", " ", s)
    s = re.sub(r"(?<!\d)\.|\.(?!\d)", " ", s)
    return " ".join(s.split())


def shingles(words):
    if len(words) < SHINGLE:
        return {" ".join(words)} if words else set()
    return {" ".join(words[i:i + SHINGLE]) for i in range(len(words) - SHINGLE + 1)}


def jaccard(a, b):
    if not a or not b:
        return 0.0
    return len(a & b) / len(a | b)


def ratio(a, b):
    return difflib.SequenceMatcher(None, a.split(), b.split(), autojunk=False).ratio()


def diff_summary(a, b, limit=6):
    """Word-level differences of b against a, as short strings."""
    aw, bw = a.split(), b.split()
    sm = difflib.SequenceMatcher(None, aw, bw, autojunk=False)
    parts = []
    for op, i1, i2, j1, j2 in sm.get_opcodes():
        if op == "equal":
            continue
        old = " ".join(aw[i1:i2])
        new = " ".join(bw[j1:j2])
        if len(old) > 80:
            old = old[:77] + "..."
        if len(new) > 80:
            new = new[:77] + "..."
        if op == "replace":
            parts.append(f"'{old}' -> '{new}'")
        elif op == "delete":
            parts.append(f"drops '{old}'")
        else:
            parts.append(f"adds '{new}'")
    more = len(parts) - limit
    parts = parts[:limit]
    if more > 0:
        parts.append(f"... {more} more")
    return "; ".join(parts)


BOILER = [
    ("severability", re.compile(r"severab|invalid or unconstitutional|held invalid", re.I)),
    ("definitions", re.compile(r"\bdefinitions?\b|\bmeans\b", re.I)),
    ("penalty", re.compile(r"misdemeanor|punishable|fine of not|civil penalty|injunct", re.I)),
    ("effective-date", re.compile(r"effective (date|on|upon)|shall take effect", re.I)),
    ("conflict/cumulative", re.compile(r"cumulative|in conflict|conflicts? with", re.I)),
    ("authority", re.compile(r"pursuant to|authority|authorized by", re.I)),
]


def boiler_tag(heading, text):
    s = heading + " " + text[:600]
    for tag, rx in BOILER:
        if rx.search(s):
            return tag
    return ""


class DSU:
    def __init__(self, n):
        self.p = list(range(n))

    def find(self, x):
        while self.p[x] != x:
            self.p[x] = self.p[self.p[x]]
            x = self.p[x]
        return x

    def union(self, a, b):
        a, b = self.find(a), self.find(b)
        if a != b:
            if a < b:
                self.p[b] = a
            else:
                self.p[a] = b


def cluster(units, near=NEAR):
    """units: list of dicts with 'norm' (string). Returns (components, best pair scores)."""
    sh = [shingles(u["norm"].split()) for u in units]
    df = collections.defaultdict(list)
    for i, s in enumerate(sh):
        for g in s:
            df[g].append(i)
    cand = collections.Counter()
    for g, ids in df.items():
        if 1 < len(ids) <= DF_CAP:
            for x in range(len(ids)):
                for y in range(x + 1, len(ids)):
                    cand[(ids[x], ids[y])] += 1
    dsu = DSU(len(units))
    hist = collections.Counter()
    for (i, j), c in cand.items():
        # Jaccard >= t needs at least t * min(|A|,|B|) shared shingles
        if c < RATIO_FLOOR * min(len(sh[i]), len(sh[j])):
            continue
        if units[i]["norm"] == units[j]["norm"]:
            dsu.union(i, j)
            hist["1.00"] += 1
            continue
        jac = jaccard(sh[i], sh[j])
        hist[f"{int(jac * 20) / 20:.2f}"] += 1
        if jac >= near:
            dsu.union(i, j)
        elif jac >= RATIO_FLOOR and ratio(units[i]["norm"], units[j]["norm"]) >= RATIO:
            dsu.union(i, j)
    # exact duplicates whose shingles are all too frequent (DF_CAP) are caught here
    by_text = collections.defaultdict(list)
    for i, u in enumerate(units):
        by_text[u["norm"]].append(i)
    for ids in by_text.values():
        for k in ids[1:]:
            dsu.union(ids[0], k)
    comps = collections.defaultdict(list)
    for i in range(len(units)):
        comps[dsu.find(i)].append(i)
    return [sorted(c) for c in comps.values() if len(c) > 1], sh, hist


CONTAIN = 0.90


def containments(units, sh):
    """Provisions whose text is (almost) wholly printed inside another provision:
    |A & B| / |A| >= CONTAIN with |A| < |B| (e.g. a parent heading that prints its
    children's text again). Not clusters: the container's other lines are its own."""
    df = collections.defaultdict(list)
    for i, s in enumerate(sh):
        for g in s:
            df[g].append(i)
    cand = collections.Counter()
    for g, ids in df.items():
        if 1 < len(ids) <= DF_CAP:
            for x in range(len(ids)):
                for y in range(x + 1, len(ids)):
                    cand[(ids[x], ids[y])] += 1
    out = []
    for (i, j), c in cand.items():
        a, b = (i, j) if len(sh[i]) <= len(sh[j]) else (j, i)
        if len(sh[a]) * 1.25 > len(sh[b]):
            continue  # similar size: a duplicate, not a containment
        if c / len(sh[a]) >= CONTAIN:
            out.append({"part": {"chapter": units[a]["chapter"], "name": units[a]["name"]},
                        "inside": {"chapter": units[b]["chapter"], "name": units[b]["name"]},
                        "containment": round(c / len(sh[a]), 3)})
    out.sort(key=lambda r: (r["inside"]["chapter"], r["inside"]["name"], r["part"]["name"]))
    return out


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    root = pathlib.Path(argv[1])
    report = "--report" in argv
    rows = [json.loads(l) for l in open(root / "data/derived/harris/text.jsonl", encoding="utf-8")]
    status = {}
    with open(root / "results/harris/coverage.csv", encoding="utf-8") as fh:
        for r in csv.DictReader(fh):
            status[(int(r["chapter"]), r["name"])] = r["status"]

    # provision level
    punits = []
    for pos, r in enumerate(rows):
        lines = clean_lines(r["text"])
        n = norm(" \n ".join(lines))
        if len(n.split()) >= MIN_PROV_WORDS:
            punits.append({"pos": pos, "chapter": r["chapter"], "name": r["name"], "heading": r["heading"],
                           "norm": n, "chars": len(r["text"]),
                           "status": status.get((r["chapter"], r["name"]), "?")})
    pcomps, psh, phist = cluster(punits)
    contained = containments(punits, psh)
    out = []
    in_prov_cluster = set()
    for comp in sorted(pcomps, key=lambda c: punits[c[0]]["pos"]):
        canon = punits[comp[0]]
        identical = all(punits[i]["norm"] == canon["norm"] for i in comp)
        members = []
        for i in comp:
            u = punits[i]
            m = {"chapter": u["chapter"], "name": u["name"], "status": u["status"], "chars": u["chars"]}
            if i != comp[0]:
                m["jaccard"] = round(jaccard(psh[comp[0]], psh[i]), 3)
                m["ratio"] = round(ratio(canon["norm"], u["norm"]), 3)
                m["identical"] = u["norm"] == canon["norm"]
                if u["norm"] != canon["norm"]:
                    m["diff"] = diff_summary(canon["norm"], u["norm"])
            members.append(m)
            in_prov_cluster.add(u["pos"])
        out.append({"level": "provision", "kind": "identical" if identical else "differing",
                    "boilerplate": boiler_tag(canon["heading"], canon["norm"]),
                    "canonical": {"chapter": canon["chapter"], "name": canon["name"]},
                    "members": members})

    # paragraph level
    lunits = []
    for pos, r in enumerate(rows):
        if pos in in_prov_cluster:
            continue
        for ln, line in enumerate(clean_lines(r["text"]), start=1):
            n = norm(line)
            if len(n.split()) >= MIN_PARA_WORDS:
                lunits.append({"pos": pos, "line": ln, "chapter": r["chapter"], "name": r["name"],
                               "heading": r["heading"], "norm": n,
                               "status": status.get((r["chapter"], r["name"]), "?")})
    lcomps, lsh, lhist = cluster(lunits)
    # A container (a provision that reprints the text of other provisions, see
    # containments) is never the canonical member of a paragraph cluster that has
    # a member in another provision: the smaller provision is the printing that is
    # formalized, the container's reprinted lines are SameAs it.
    contains = {(r["inside"]["chapter"], r["inside"]["name"]): set() for r in contained}
    for r in contained:
        contains[(r["inside"]["chapter"], r["inside"]["name"])].add((r["part"]["chapter"], r["part"]["name"]))
    def pick(comp):
        comp = sorted(comp, key=lambda i: (lunits[i]["pos"], lunits[i]["line"]))
        keys = {(lunits[i]["chapter"], lunits[i]["name"]) for i in comp}
        for i in comp:
            k = (lunits[i]["chapter"], lunits[i]["name"])
            if k not in contains or keys == {k}:
                return [i] + [j for j in comp if j != i]
        return comp
    lcomps = [pick(c) for c in lcomps]
    for comp in sorted(lcomps, key=lambda c: (lunits[c[0]]["pos"], lunits[c[0]]["line"])):
        canon = lunits[comp[0]]
        identical = all(lunits[i]["norm"] == canon["norm"] for i in comp)
        members = []
        for i in comp:
            u = lunits[i]
            m = {"chapter": u["chapter"], "name": u["name"], "line": u["line"], "status": u["status"]}
            if i != comp[0]:
                m["jaccard"] = round(jaccard(lsh[comp[0]], lsh[i]), 3)
                m["ratio"] = round(ratio(canon["norm"], u["norm"]), 3)
                m["identical"] = u["norm"] == canon["norm"]
                if u["norm"] != canon["norm"]:
                    m["diff"] = diff_summary(canon["norm"], u["norm"])
            members.append(m)
        out.append({"level": "paragraph", "kind": "identical" if identical else "differing",
                    "boilerplate": boiler_tag(canon["heading"], canon["norm"]),
                    "canonical": {"chapter": canon["chapter"], "name": canon["name"], "line": canon["line"]},
                    "text": canon["norm"][:160],
                    "members": members})

    for k, c in enumerate(out, start=1):
        c["id"] = f"D{k:03d}"
    result = {
        "params": {"shingle_words": SHINGLE, "near_jaccard": NEAR, "near_ratio": RATIO,
                   "ratio_jaccard_floor": RATIO_FLOOR, "min_provision_words": MIN_PROV_WORDS,
                   "min_paragraph_words": MIN_PARA_WORDS, "candidate_df_cap": DF_CAP},
        "line_numbering": "1-based index into text.split('\\n') of data/derived/harris/text.jsonl",
        "near_rule": "near if jaccard >= near_jaccard, or jaccard >= ratio_jaccard_floor and ratio >= near_ratio",
        "rule": ("canonical member (first in document order) is formalized in full; an identical member gets a "
                 "SameAs entry pointing at the canonical; a differing member is formalized in full and its "
                 "differences are stated (Issue.differs)."),
        "jaccard_histogram": {"provision": dict(sorted(phist.items())), "paragraph": dict(sorted(lhist.items()))},
        "containment_rule": ("part's shingles >= 0.90 inside a provision at least 1.25x its size: the container "
                             "reprints the part's text; its reprinted lines also appear in paragraph clusters, "
                             "whose canonical is the first printing in document order"),
        "containments": contained,
        "clusters": [{k: c[k] for k in ["id", "level", "kind", "boilerplate", "canonical"] + [x for x in ("text",) if x in c] + ["members"]} for c in out],
    }
    path = root / "data/harris/norms/dups.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(result, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    if report:
        cnt = collections.Counter((c["level"], c["kind"]) for c in out)
        print("clusters:", dict(cnt))
        print("containments:", len(contained))
        for r in contained:
            print("   ", r["part"]["chapter"], r["part"]["name"][:50], "in", r["inside"]["name"][:50], r["containment"])
        print("provision jaccard histogram:", dict(sorted(phist.items())))
        print("paragraph jaccard histogram:", dict(sorted(lhist.items())))
        for c in out:
            if c["level"] == "provision":
                print(c["id"], c["kind"], c["boilerplate"], [(m["chapter"], m["name"][:50], m.get("jaccard"), m.get("ratio")) for m in c["members"]])
                for m in c["members"]:
                    if "diff" in m:
                        print("    ", m["name"][:40], m["diff"][:300])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
