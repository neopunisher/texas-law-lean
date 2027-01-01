#!/usr/bin/env python3
"""Candidate opinions for each open question in the rules blocks. See docs/CASELAW.md.

    python3 -I tools/caselaw_candidates.py QUESTIONS TEXAS_DIR CITATIONS_BZ2 OUT [--jobs N] [--top K]

QUESTIONS      data/derived/caselaw/questions.json (every OpenQuestion: name, module,
               sections, question, assumed), written by a Lean metaprogram
TEXAS_DIR      the Texas slice written by fetch_caselaw.py: texas-opinions.jsonl.gz,
               texas-clusters.csv, texas-dockets.csv, texas-courts.csv
CITATIONS_BZ2  CourtListener's citations-<date>.csv.bz2 (reporter citations of clusters)
OUT            writes candidates.json (per question, the best K opinions with passages
               around each citation of its sections) and opinions/<id>.txt (the full
               text of every candidate)

An opinion is a candidate for a question when it cites one of the question's
sections. Citations are found loosely, in any case: a section number preceded
(within 120 characters) or followed (within 50) by a name of its code, full or
Bluebook ("Penal Code", "TEX. FAM. CODE ANN.", "Gov't Code", "Code of Criminal
Procedure"), and constitution citations as "Tex. Const. art. I, § 10". Candidates
are ranked by court (Supreme Court and Court of Criminal Appeals first), by how
many of the question's words occur near the citation, by published status, and
by how often later opinions cite them.

A second, wider search (`wide`) looks again at the questions still open:

    python3 -I tools/caselaw_candidates.py wide QUESTIONS RULINGS TEXAS_DIR CITATIONS_BZ2 \
        TEXT_DIR READ OUT [--jobs N] [--top K] [--amendments CSV]

RULINGS   data/derived/caselaw/rulings.json (which questions still have a stub)
TEXT_DIR  data/derived/text (section texts and source notes)
READ      data/raw/caselaw/candidates/candidates.json: opinions already read for a
          question are not offered again
OUT       (data/raw/caselaw/packets-wide) writes caselaw-wide.json (per question:
          opinions considered, new candidates, what was tried; the copy kept is
          results/caselaw-wide.json), candidates.json, <module>.md and
          opinions/<id>.txt

It reads every opinion that reaches a question by any of: a citation of the
section; a range ("§§ 542.051-.061") or chapter that takes it in; "section N"
without the code's name in an opinion that names the code elsewhere; a citation
of a former article or section that opinions themselves give as the earlier
form ("art. 21.55, § 3 (current version at § 542.058)"); a Houston ordinance
number; or distinctive words of the statute or of the question, with no citation
at all. Candidates are ranked by the passage, not the opinion: the question's
words around the citation (rarer words count for more), word pairs, words of
decision, court and publication. Unpublished and Attorney General opinions are
counted and left out.
"""
import collections
import csv
import datetime
import gzip
import heapq
import io
import json
import math
import multiprocessing as mp
import pathlib
import re
import subprocess
import sys

csv.field_size_limit(sys.maxsize)
BULK = {"escapechar": "\\"}

NAMES = {
    "AG": ["agriculture code", "agric. code"],
    "AL": ["alcoholic beverage code", "alco. bev. code", "alcoholic bev. code"],
    "BC": ["business & commerce code", "business and commerce code", "bus. & com. code", "bus. & comm. code"],
    "BO": ["business organizations code", "bus. orgs. code", "bus. org. code"],
    "CP": ["civil practice and remedies code", "civil practice & remedies code", "civ. prac. & rem. code"],
    "CR": ["code of criminal procedure", "crim. proc. code", "code crim. proc.", "crim. proc.", "c.c.p."],
    "ED": ["education code", "educ. code"],
    "EL": ["election code", "elec. code"],
    "ES": ["estates code", "est. code"],
    "FA": ["family code", "fam. code"],
    "FI": ["finance code", "fin. code"],
    "GV": ["government code", "gov't code", "govt. code", "gov. code"],
    "HS": ["health and safety code", "health & safety code", "health & safety code"],
    "HR": ["human resources code", "hum. res. code"],
    "IN": ["insurance code", "ins. code"],
    "LA": ["labor code", "lab. code"],
    "LG": ["local government code", "loc. gov't code", "loc. govt. code"],
    "NR": ["natural resources code", "nat. res. code"],
    "OC": ["occupations code", "occ. code"],
    "PW": ["parks and wildlife code", "parks & wildlife code", "parks & wild. code"],
    "PE": ["penal code"],
    "PR": ["property code", "prop. code"],
    "SD": ["special district local laws code", "spec. dist. code", "special districts code"],
    "TX": ["tax code"],
    "TN": ["transportation code", "transp. code"],
    "UT": ["utilities code", "util. code"],
    "WA": ["water code"],
}
VARIANTS = sorted(((n, c) for c, ns in NAMES.items() for n in ns), key=lambda t: -len(t[0]))
NAME_RE = re.compile("|".join(re.escape(n) for n, _ in VARIANTS))
NAME_CODE = dict(VARIANTS)
NUM = re.compile(r"(?<![\w.])(\d+[a-z]?\.\d+[a-z]?)(?![\w])")
CONST = re.compile(r"tex\.\s*const\.\s*art\.\s*([ivxl]+),?\s*§\s*(\d+[a-z]?(?:-[a-z]+)?)")
ROMAN = {"i": 1, "v": 5, "x": 10, "l": 50}
STOP = set("""a an and are as at be been by can could does do each either for from has have if in into
is it its may must not of on or other over same section sections such than that the their them then
there these this those to under upon was what when where whether which while who whom will with
would subsection subdivision text code read reading only one two any all""".split())
WINDOW = 1200


def roman(s):
    total = 0
    for a, b in zip(s, s[1:] + " "):
        v = ROMAN[a]
        total += -v if b in ROMAN and ROMAN[b] > v else v
    return total


def norm(t):
    return t.lower().replace("’", "'").replace(" ", " ")


def words(s):
    return {w for w in re.findall(r"[a-z][a-z'-]{3,}", norm(s)) if w not in STOP}


G = {}  # set in each worker: wanted sections, per-section questions, question words


def init(wanted, by_section, qwords):
    G["wanted_nums"] = {s for _, s in wanted}
    G["wanted"] = wanted
    G["by_section"] = by_section
    G["qwords"] = qwords


def cites(t):
    """(code, section, position) for every citation in normalized text t of a wanted section."""
    out = []
    nums = G["wanted_nums"]
    for m in NUM.finditer(t):
        num = m.group(1).upper()
        if num not in nums:
            continue
        back = t[max(0, m.start() - 120):m.start()]
        code, best = None, -1
        for nm in NAME_RE.finditer(back):
            if nm.end() >= best:
                code, best = NAME_CODE[nm.group(0)], nm.end()
        if code is None or (code, num) not in G["wanted"]:
            ahead = t[m.end():m.end() + 50]
            nm = NAME_RE.search(ahead)
            if nm:
                code = NAME_CODE[nm.group(0)]
        if code and (code, num) in G["wanted"]:
            out.append((code, num, m.start()))
    for m in CONST.finditer(t):
        key = ("CN", f"{roman(m.group(1))}.{m.group(2)}".upper())
        if key in G["wanted"]:
            out.append((*key, m.start()))
    return out


def scan(line):
    op = json.loads(line)
    t = norm(op["text"])
    found = cites(t)
    if not found:
        return None
    per_q = {}
    for code, sec, pos in found:
        for qi in G["by_section"].get((code, sec), ()):
            per_q.setdefault(qi, []).append(pos)
    res = []
    for qi, poss in per_q.items():
        qw = G["qwords"][qi]
        wins = []
        for p in poss[:40]:
            a, b = max(0, p - WINDOW), p + WINDOW
            hit = words(t[a:b]) & qw
            wins.append((len(hit), a, b))
        wins.sort(reverse=True)
        chosen, spans = [], []
        for n, a, b in wins:
            if any(a < y and x < b for x, y in spans):
                continue
            spans.append((a, b))
            chosen.append((n, op["text"][a:b]))
            if len(chosen) == 3:
                break
        res.append((qi, chosen[0][0], len(poss), [c[1] for c in chosen]))
    return op["id"], op["cluster_id"], op.get("type"), res


COURT_WEIGHT = {"tex": 3.0, "texcrimapp": 3.0, "texbizct": 1.0, "texag": 0.6, "texcommnapp": 2.0}


def main(qpath, tdir, cit_bz2, out, jobs=10, top=15):
    qs = json.load(open(qpath))
    wanted, by_section, qwords = set(), {}, []
    for i, q in enumerate(qs):
        for c, s in q["sections"]:
            key = (c.rsplit(".", 1)[-1], s.upper())
            wanted.add(key)
            by_section.setdefault(key, []).append(i)
        qwords.append(words(q["question"]) | words(q["assumed"]))
    print(f"{len(qs)} questions, {len(wanted)} sections", flush=True)

    courts = {r["id"]: r["full_name"] for r in csv.DictReader(open(tdir / "texas-courts.csv"))}
    dockets = {r["id"]: r["court_id"] for r in csv.DictReader(open(tdir / "texas-dockets.csv"))}
    clusters = {}
    for r in csv.DictReader(open(tdir / "texas-clusters.csv")):
        clusters[r["id"]] = {"case_name": r["case_name"], "date_filed": r["date_filed"],
                             "status": r["precedential_status"], "cited_by": int(r["citation_count"] or 0),
                             "court": dockets.get(r["docket_id"], "")}

    heaps = [[] for _ in qs]  # (score, opinion id, record)
    n = 0
    proc = subprocess.Popen(["gzip", "-dc", str(tdir / "texas-opinions.jsonl.gz")], stdout=subprocess.PIPE)
    lines = io.TextIOWrapper(proc.stdout, encoding="utf-8")
    with mp.Pool(jobs, init, (wanted, by_section, qwords)) as pool:
        for r in pool.imap_unordered(scan, lines, chunksize=64):
            n += 1
            if n % 50_000 == 0:
                print(f"  {n:,} opinions scanned", flush=True)
            if r is None:
                continue
            oid, cid, typ, res = r
            cl = clusters.get(cid, {})
            court = cl.get("court", "")
            w = COURT_WEIGHT.get(court, 1.0)
            pub = 1.0 if cl.get("status") == "Published" else 0.6
            for qi, near, ncite, passages in res:
                score = w * pub * (1 + near) * (1 + math.log1p(cl.get("cited_by", 0)) / 3) * (1 + math.log1p(ncite) / 4)
                rec = {"opinion": oid, "cluster": cid, "type": typ, "court": court,
                       "court_name": courts.get(court, ""), **{k: cl.get(k) for k in ("case_name", "date_filed", "status", "cited_by")},
                       "citations_of_sections": ncite, "question_words_near": near, "score": round(score, 2),
                       "passages": passages}
                h = heaps[qi]
                item = (score, oid, rec)
                if len(h) < top:
                    heapq.heappush(h, item)
                elif score > h[0][0]:
                    heapq.heapreplace(h, item)
    proc.wait()
    print(f"{n:,} opinions scanned", flush=True)

    keep_clusters = {rec["cluster"] for h in heaps for _, _, rec in h}
    reporters = {}
    p2 = subprocess.Popen(["bzip2", "-dc", str(cit_bz2)], stdout=subprocess.PIPE)
    for r in csv.DictReader(io.TextIOWrapper(p2.stdout, encoding="utf-8", newline=""), **BULK):
        if r["cluster_id"] in keep_clusters:
            reporters.setdefault(r["cluster_id"], []).append(f'{r["volume"]} {r["reporter"]} {r["page"]}')
    p2.wait()

    result = []
    for q, h in zip(qs, heaps):
        cands = [rec for _, _, rec in sorted(h, key=lambda t: -t[0])]
        for rec in cands:
            rec["reporter_citations"] = reporters.get(rec["cluster"], [])
        result.append({**q, "candidates": cands})
    out.mkdir(parents=True, exist_ok=True)
    (out / "candidates.json").write_text(json.dumps(result, indent=1) + "\n")

    want = {rec["opinion"] for h in heaps for _, _, rec in h}
    od = out / "opinions"
    od.mkdir(exist_ok=True)
    for line in gzip.open(tdir / "texas-opinions.jsonl.gz", "rt"):
        i = line.find('"id": "')
        oid = line[i + 7:line.find('"', i + 7)]
        if oid in want:
            op = json.loads(line)
            (od / f"{oid}.txt").write_text(op["text"])
    with_cands = sum(1 for r in result if r["candidates"])
    print(json.dumps({"questions": len(qs), "with_candidates": with_cands, "opinions": len(want)}), flush=True)


# ---------------------------------------------------------------- wider search

CANON = {("GV", p) for p in ("311", "312")}
ANY_NUM = r"\d+[a-z]?\.\d+[a-z]?"
RANGE = re.compile(r"(?:§§|sections|secs\.|arts\.|articles)\s*(" + ANY_NUM + r")(?:\([^)\s]{1,4}\))*\s*"
                   r"(?:-|–|—|\bto\b|\bthrough\b)\s*(\d*[a-z]?\.\d+[a-z]?)(?!\w)")
CHAPTER = re.compile(r"\bchapter\s+(\d+[a-z]?)\b(?!\.\d)")
ART = r"\d+[a-z]?(?:\.\d+[a-z]?)?(?:-\d+[a-z]?)?"
SEC = r"\d+[a-z]?(?:\.\d+[a-z]?)?"
# "art. 21.55, § 3 (Vernon ...) (current version at tex. ins. code § 542.058"
NOW_WORDS = (r"(?:current(?:ly)? (?:version|codified|found)(?: at| in)?|now codified|recodified|now found|see now|"
             r"\(now\b)")
FORMER_THEN_NOW = re.compile(
    r"\bart(?:icle|\.)\s*(" + ART + r")(?![\w-])(?:,?\s*(?:§|section|sec\.)\s*(" + SEC + r"))?"
    r"[^;]{0,200}?" + NOW_WORDS + r"([^;)]{0,90})")
# "section 542.058 ... (formerly article 21.55, section 3"
NOW_THEN_FORMER = re.compile(
    r"(?<![\w.])(" + ANY_NUM + r")(?:\([^)\s]{1,4}\))*[^;]{0,60}?\(\s*(?:formerly|former(?:ly)? codified (?:at|as))"
    r"[^;)]{0,110}?\bart(?:icle|\.)\s*(" + ART + r")(?![\w-])(?:,?\s*(?:§|section|sec\.)\s*(" + SEC + r"))?")
# "family code § 3.63 (current version at § 7.001", and "probate code § 37 (now ...)"
SEC_THEN_NOW = re.compile(
    r"(?:§|\bsection)\s*(" + ANY_NUM + r")(?:\([^)\s]{1,4}\))*[^;]{0,120}?" + NOW_WORDS + r"([^;)]{0,90})")
PROBATE_THEN_NOW = re.compile(
    r"\bprob(?:ate|\.)\s*code(?: ann\.)?\s*(?:§|section)\s*(\d+[a-z]?)(?![\w.])(?:\([^)\s]{1,4}\))*"
    r"[^;]{0,200}?" + NOW_WORDS + r"([^;)]{0,90})")
# Former statutes the opinions seldom pair with the current number in one breath.
# (current section): [(former article, former section)]; article "prob" is the Probate Code.
FORMER_KNOWN = {
    ("HS", "481.112"): [("4476-15", "4.03")], ("HS", "481.115"): [("4476-15", "4.04")],
    ("HS", "481.121"): [("4476-15", "4.05")],
    ("PE", "49.04"): [("6701l-1", "")], ("PE", "49.09"): [("6701l-1", "")],
    ("CP", "16.001"): [("5535", "")], ("CP", "16.003"): [("5526", "")], ("CP", "16.004"): [("5527", "")],
    ("CP", "16.063"): [("5537", "")], ("CP", "16.064"): [("5539a", "")], ("CP", "16.068"): [("5539b", "")],
    ("CP", "16.069"): [("5539c", "")],
    ("CP", "74.251"): [("4590i", "10.01")], ("CP", "74.301"): [("4590i", "11.02")],
    ("CP", "74.303"): [("4590i", "11.02")], ("CP", "74.051"): [("4590i", "4.01")],
    ("CP", "74.351"): [("4590i", "13.01")],
    ("IN", "542.051"): [("21.55", "1")], ("IN", "542.055"): [("21.55", "2")], ("IN", "542.056"): [("21.55", "3")],
    ("IN", "542.057"): [("21.55", "4")], ("IN", "542.058"): [("21.55", "3")], ("IN", "542.060"): [("21.55", "6")],
    ("LA", "451.001"): [("8307c", "")], ("TN", "724.015"): [("6701l-5", "")],
}
HOUSTON_SEC = re.compile(r"(?:§§?|\bsections?|\bsec\.)\s*(\d+[a-z]?-\d+(?:\.\d+)?)(?![\w])")
CUE = re.compile(r"\b(we (?:hold|conclude|construe|agree|disagree)|we therefore|accordingly, we|plain (?:language|meaning)|"
                 r"means|meaning of|does not (?:require|apply|include)|is required|must be|as a matter of law)\b")
TOK = re.compile(r"[a-z0-9]+")
CITE_WEIGHT = {"cite": 1.0, "predecessor": 0.9, "houston": 1.0, "phrase": 0.85, "bare": 0.8, "range": 0.55, "chapter": 0.45}


def stem(w):
    for suf in ("'s", "ing", "ed", "es", "s"):
        if w.endswith(suf) and len(w) - len(suf) >= 4:
            return w[:-len(suf)]
    return w


def terms(s):
    return {stem(w) for w in words(s)}


def pairs(s):
    w = [stem(x) for x in re.findall(r"[a-z][a-z'-]{3,}", norm(s)) if x not in STOP]
    return {(a, b) for a, b in zip(w, w[1:])}


def mine(line):
    """(former article, former section, code, current section) for each place an opinion says one was the other."""
    t = norm(json.loads(line)["text"])
    out = set()

    def current(tail):
        nm, num = NAME_RE.search(tail), NUM.search(tail)
        if nm and num and (NAME_CODE[nm.group(0)], num.group(1).upper()) in G["wanted"]:
            return NAME_CODE[nm.group(0)], num.group(1).upper()

    if "prob" in t:
        for m in PROBATE_THEN_NOW.finditer(t):
            k = current(m.group(2))
            if k:
                out.add(("prob", m.group(1), *k))
    for m in SEC_THEN_NOW.finditer(t):
        k = current(m.group(2))
        old = m.group(1).upper()
        # an earlier number in the same code
        if k and old != k[1] and old.split(".")[0] != k[1].split(".")[0]:
            back = t[max(0, m.start() - 80):m.start()]
            named = [NAME_CODE[x] for x in NAME_RE.findall(back)]
            if named and named[-1] == k[0]:
                out.add(("sec", m.group(1), *k))
    if "art" not in t:
        return out
    for m in FORMER_THEN_NOW.finditer(t):
        k = current(m.group(3))
        if k:
            out.add((m.group(1), m.group(2) or "", *k))
    for m in NOW_THEN_FORMER.finditer(t):
        sec = m.group(1).upper()
        back = t[max(0, m.start() - 120):m.start()]
        code, best = None, -1
        for nm in NAME_RE.finditer(back):
            if nm.end() >= best:
                code, best = NAME_CODE[nm.group(0)], nm.end()
        if code is None:
            nm = NAME_RE.search(t[m.end(1):m.end(1) + 50])
            code = NAME_CODE[nm.group(0)] if nm else None
        if (code, sec) in G["wanted"]:
            out.add((m.group(2), m.group(3) or "", code, sec))
    return out


def init_mine(wanted):
    G["wanted"] = wanted


def init_wide(d):
    G.update(d)
    G["wanted_nums"] = {s for _, s in G["wanted"]}


def found_in(t):
    """[(question index, position, how)] for one opinion's normalized text."""
    hits = []
    by_section = G["by_section"]
    exact = cites(t)
    for code, sec, pos in exact:
        for qi in by_section.get((code, sec), ()):
            hits.append((qi, pos, "cite"))
    seen = {(c, s) for c, s, _ in exact}
    names = None

    def code_near(a, b):
        back = t[max(0, a - 120):a]
        code, best = None, -1
        for nm in NAME_RE.finditer(back):
            if nm.end() >= best:
                code, best = NAME_CODE[nm.group(0)], nm.end()
        if code is None:
            nm = NAME_RE.search(t[b:b + 50])
            code = NAME_CODE[nm.group(0)] if nm else None
        return code

    # ranges that take a wanted section in
    for m in RANGE.finditer(t):
        a, b = m.group(1).upper(), m.group(2).upper()
        ch, lo = a.split(".", 1)
        if b.startswith("."):
            hi = b[1:]
        else:
            ch2, hi = b.split(".", 1)
            if ch2 != ch:
                continue
        inside = G["chapters"].get(ch)
        if not inside:
            continue
        try:
            lo_n, hi_n = int(re.match(r"\d+", lo).group()), int(re.match(r"\d+", hi).group())
        except AttributeError:
            continue
        code = code_near(m.start(1), m.end())
        for c, s, last in inside:
            if c == code and lo_n <= last <= hi_n and len(lo) == len(s.split(".", 1)[1].rstrip("ABCDEFGHIJ")):
                for qi in by_section.get((c, s), ()):
                    hits.append((qi, m.start(), "range"))
    # whole chapters
    for m in CHAPTER.finditer(t):
        inside = G["chapters"].get(m.group(1).upper())
        if not inside:
            continue
        code = code_near(m.start(), m.end())
        for c, s, _ in inside:
            if c == code:
                for qi in by_section.get((c, s), ()):
                    hits.append((qi, m.start(), "chapter"))
    # "section 542.058" with no code beside it, in an opinion that names the code
    for m in NUM.finditer(t):
        sec = m.group(1).upper()
        if sec not in G["wanted_nums"]:
            continue
        if not re.search(r"(§|\bsection|\bsec\.|\barticle|\bart\.|\bsubsection)\s*$", t[max(0, m.start() - 14):m.start()]):
            continue
        for code in G["codes_of"][sec]:
            if (code, sec) in seen:
                for qi in by_section.get((code, sec), ()):
                    hits.append((qi, m.start(), "cite"))
                continue
            if names is None:
                names = {NAME_CODE[n] for n in NAME_RE.findall(t)}
            if code in names:
                for qi in by_section.get((code, sec), ()):
                    hits.append((qi, m.start(), "bare"))
    # former articles and sections
    if G["former_re"] is not None:
        for m in G["former_re"].finditer(t):
            art = m.group(1)
            near = t[max(0, m.start() - 70):m.end() + 70]
            for sub, qis in G["former"][art].items():
                if sub and not re.search(r"(§|\bsection|\bsec\.)\s*" + re.escape(sub) + r"(?![\w]|\.\d)", near):
                    continue
                for qi in qis:
                    hits.append((qi, m.start(), "predecessor"))
    # the Probate Code, and earlier numbers within a code
    if "probate code" in t or "prob. code" in t:
        for m in re.finditer(r"prob(?:ate|\.)\s*code(?: ann\.)?\s*(?:§§?|section)\s*(\d+[a-z]?)(?![\w.])", t):
            for qi in G["former_secs"].get(("prob", m.group(1).upper()), ()):
                hits.append((qi, m.start(), "predecessor"))
    if G["former_nums"]:
        for m in NUM.finditer(t):
            num = m.group(1).upper()
            if num in G["former_nums"]:
                code = code_near(m.start(), m.end())
                for qi in G["former_secs"].get((code, num), ()):
                    hits.append((qi, m.start(), "predecessor"))
    # Houston ordinance numbers
    if "houston" in t and "ordinance" in t:
        for m in HOUSTON_SEC.finditer(t):
            qis = G["houston"].get(m.group(1))
            if qis:
                around = t[max(0, m.start() - 600):m.end() + 200]
                if "houston" in around or "houston code" in t or "code of ordinances" in around:
                    for qi in qis:
                        hits.append((qi, m.start(), "houston"))
    # distinctive words, with or without a citation
    if G["phrase_heads"]:
        tok = TOK.findall(t)
        heads = G["phrase_heads"].intersection(zip(tok, tok[1:]))
        if heads:
            found = {}
            for j, pair in enumerate(zip(tok, tok[1:])):
                if pair in heads:
                    for offset, phrase, qis in G["phrases"][pair]:
                        at = j - offset
                        if phrase not in found and at >= 0 and tuple(tok[at:at + len(phrase)]) == phrase:
                            found[phrase] = (at, qis)
            if found:
                starts = [m.start() for m in TOK.finditer(t)]
                for at, qis in found.values():
                    for qi in qis:
                        hits.append((qi, starts[at], "phrase"))
    return hits


def passage(t, pos, qi, cache):
    a, b = max(0, pos - 900), min(len(t), pos + 1100)
    got = cache.get(a)
    if got is None:
        win = t[a:b]
        got = cache[a] = (terms(win), pairs(win), 1 if CUE.search(win) else 0)
    have = got[0] & G["qterms"][qi]
    cov = sum(G["idf"].get(w, G["idf_max"]) for w in have) / G["qmass"][qi]
    return cov, len(got[1] & G["qpairs"][qi]), got[2], len(have), a, b


def scan_wide(line):
    op = json.loads(line)
    t = norm(op["text"])
    hits = found_in(t)
    if not hits:
        return None
    per_q = collections.defaultdict(list)
    for qi, pos, how in hits:
        per_q[qi].append((pos, how))
    res, cache = [], {}
    do_not_publish = "do not publish" in t[-1500:] or "do not publish" in t[:2500]
    for qi, poss in per_q.items():
        hows = collections.Counter(h for _, h in poss)
        # places close together are one; at most 25, the direct citations first
        poss.sort(key=lambda p: (-CITE_WEIGHT[p[1]], p[0]))
        wins, taken = [], set()
        for pos, how in poss:
            # snapped to a 300-character grid, so questions share windows
            slot = pos // 300
            if slot in taken:
                continue
            taken.add(slot)
            cov, big, cue, nterm, a, b = passage(t, slot * 300 + 150, qi, cache)
            rel = (cov + 0.07 * min(big, 4) + 0.04 * cue) * CITE_WEIGHT[how]
            wins.append((rel, cov, big, nterm, a, b, how))
            if len(wins) == 25:
                break
        wins.sort(key=lambda w: -w[0])
        best = wins[0]
        chosen = [best]
        for w in wins[1:]:
            if len(chosen) == 2:
                break
            if all(w[5] <= x[4] or x[5] <= w[4] for x in chosen) and w[0] >= best[0] * 0.6:
                chosen.append(w)
        res.append((qi, best[0], best[1], best[3], best[6], dict(hows), [(w[4], w[5]) for w in chosen]))
    # norm() keeps lengths except where lower() grows a character; cut the original text
    src = op["text"] if len(op["text"]) == len(t) else t
    return op["id"], op["cluster_id"], op.get("type"), do_not_publish, src, res


def load_text(tdir_text):
    texts = {}
    for f in sorted(tdir_text.glob("*.jsonl")):
        code = f.stem
        if code.startswith("TAC"):
            continue
        for line in open(f):
            r = json.loads(line)
            texts[(code, r["label"].upper())] = r.get("text") or ""
    return texts


def phrase_lists(qs, keys, texts, idf):
    """For each question, word runs to search for: quoted words from the question, and
    six-word runs of its sections that at most two sections in the corpus have."""
    quoted_re = re.compile(r"(?:^|[\s(\[])['\"‘“]([^\"“”‘]{12,220}?)['\"’”](?=$|[\s,.;:?)\]])")
    stat = {}
    for i, q in enumerate(qs):
        for k in keys[i]:
            tok = TOK.findall(norm(texts.get(k, "")))
            stat.setdefault(i, []).extend(tuple(tok[j:j + 6]) for j in range(len(tok) - 5))
    cand = {g for gs in stat.values() for g in gs}
    df = collections.Counter()
    for text in texts.values():
        tok = TOK.findall(norm(text))
        for g in {tuple(tok[j:j + 6]) for j in range(len(tok) - 5)}:
            if g in cand:
                df[g] += 1
    boiler = {"a", "an", "the", "of", "to", "or", "and", "is", "in", "by", "that", "this", "under", "section",
              "subsection", "offense", "felony", "misdemeanor", "degree", "class", "not", "if", "for", "on"}
    out = []
    for i, q in enumerate(qs):
        want = terms(q["question"])
        got = []
        for text in quoted_re.findall(q["question"] + " " + q["assumed"]):
            tok = TOK.findall(norm(text))
            if len(tok) >= 4 and sum(w not in boiler for w in tok) >= 2:
                n = min(len(tok), 6)
                got.append(tuple(tok[:n]))
                if len(tok) >= 10:
                    got.append(tuple(tok[-6:]))
        scored = []
        for g in set(stat.get(i, ())):
            if df[g] > 2 or sum(w not in boiler and not w.isdigit() for w in g) < 3:
                continue
            common = {stem(w) for w in g} & want
            if len(common) >= 2:
                scored.append((sum(idf.get(w, 0) for w in common), g))
        scored.sort(reverse=True)
        picked = []
        for _, g in scored:
            if all(len(set(g) & set(p)) < 4 for p in picked):
                picked.append(g)
            if len(picked) == 6:
                break
        out.append(list(dict.fromkeys(got + picked)))
    return out


def stream(tdir, jobs, init_fn, init_args, fn):
    proc = subprocess.Popen(["gzip", "-dc", str(tdir / "texas-opinions.jsonl.gz")], stdout=subprocess.PIPE)
    lines = io.TextIOWrapper(proc.stdout, encoding="utf-8")
    with mp.Pool(jobs, init_fn, init_args) as pool:
        for n, r in enumerate(pool.imap_unordered(fn, lines, chunksize=48), 1):
            if n % 100_000 == 0:
                print(f"  {n:,} opinions", flush=True)
            yield r
    proc.wait()


def former_name(art, sub):
    if art == "prob":
        return f"Probate Code § {sub}"
    if art == "sec":
        return f"former § {sub} of the same code"
    return f"art. {art}" + (f" § {sub}" if sub else "")


def main_wide(qpath, rpath, tdir, cit_bz2, text_dir, read_path, out, jobs=8, top=8, amendments=None):
    all_qs = json.load(open(qpath))
    stubbed = {s["question"] for s in json.load(open(rpath))["stubs"]}
    qs = [q for q in all_qs if q["name"] in stubbed]
    read = {q["name"]: {c["opinion"] for c in q["candidates"]} for q in json.load(open(read_path))}
    read_module = collections.defaultdict(set)
    for q in json.load(open(read_path)):
        read_module[q["module"]] |= read[q["name"]]
    texts = load_text(text_dir)
    df = collections.Counter()
    for text in texts.values():
        df.update(terms(text))
    idf = {w: math.log(1 + len(texts) / (1 + n)) for w, n in df.items()}
    idf_max = math.log(1 + len(texts))

    wanted, by_section, keys = set(), {}, []
    qterms, qpairs, qmass = [], [], []
    houston = collections.defaultdict(list)
    for i, q in enumerate(qs):
        ks = [(c.rsplit(".", 1)[-1], s.upper()) for c, s in q["sections"]]
        # a question about other sections that cites a canon (Gov't Code ch. 311) is not searched by it
        other = [k for k in ks if (k[0], k[1].split(".")[0]) not in CANON]
        ks = other or ks
        keys.append(ks)
        for k in ks:
            wanted.add(k)
            by_section.setdefault(k, []).append(i)
        tq = terms(q["question"]) | terms(q["assumed"].split("(`")[0])
        qterms.append(tq)
        qpairs.append(pairs(q["question"]))
        qmass.append(sum(idf.get(w, idf_max) for w in tq) or 1.0)
        if ".Houston." in q["module"]:
            for m in re.finditer(r"§§?\s*((?:\d+[A-Za-z]?-\d+(?:\.\d+)?(?:\([^)]*\))*(?:\s*(?:,|and|–)\s*)?)+)", q["question"]):
                for num in re.findall(r"(?<![\w(])(\d+[A-Za-z]?-\d+(?:\.\d+)?)", m.group(1)):
                    if i not in houston[num.lower()]:
                        houston[num.lower()].append(i)
    print(f"{len(qs)} open questions, {len(wanted)} sections, {len(houston)} Houston sections", flush=True)

    mined = collections.Counter()
    for r in stream(tdir, jobs, init_mine, (wanted,), mine):
        mined.update(r)
    former = collections.defaultdict(lambda: collections.defaultdict(set))
    per_section = collections.defaultdict(list)
    for (art, sub, code, sec), n in mined.most_common():
        if n >= 2 and not re.fullmatch(r"\d", art) and len(per_section[(code, sec)]) < 4:
            per_section[(code, sec)].append((art, sub, n))
    for k, v in FORMER_KNOWN.items():
        for art, sub in v:
            if k in wanted and not any(a == art and s == sub for a, s, _ in per_section.get(k, ())):
                per_section[k].append((art, sub, 0))
    # an article with sections of its own ("4590i") is searched only with the section
    with_sub = {art for v in per_section.values() for art, sub, _ in v if sub}
    former_secs = collections.defaultdict(set)
    for k, v in per_section.items():
        for art, sub, n in v:
            if art in ("prob", "sec"):
                former_secs[(art if art == "prob" else k[0], sub.upper())].update(by_section[k])
            elif sub or art not in with_sub:
                former[art][sub].update(by_section[k])
    former = {a: {s: sorted(q) for s, q in subs.items()} for a, subs in former.items()}
    former_secs = {k: sorted(v) for k, v in former_secs.items()}
    former_re = re.compile(r"\bart(?:icle|\.)\s*(" + "|".join(sorted(map(re.escape, former), key=len, reverse=True))
                           + r")(?![\w-]|\.\d)") if former else None
    print(f"{len(per_section)} sections with a former form in the opinions", flush=True)

    plists = phrase_lists(qs, keys, texts, idf)
    pair_df = collections.Counter()
    for text in texts.values():
        tok = TOK.findall(norm(text))
        pair_df.update(set(zip(tok, tok[1:])))
    by_phrase = {}
    for i, lst in enumerate(plists):
        for p in lst:
            by_phrase.setdefault(p, []).append(i)
    # each phrase is looked up by its rarest pair of adjacent words
    phrases = collections.defaultdict(list)
    for p, v in by_phrase.items():
        j = min(range(len(p) - 1), key=lambda j: pair_df[(p[j], p[j + 1])])
        phrases[(p[j], p[j + 1])].append((j, p, v))
    phrases = dict(phrases)
    chapters = collections.defaultdict(list)
    codes_of = collections.defaultdict(set)
    for c, s in wanted:
        if "." in s and c != "CN":
            ch, rest = s.split(".", 1)
            m = re.match(r"\d+", rest)
            if m:
                chapters[ch].append((c, s, int(m.group())))
        codes_of[s].add(c)
    data = {"former_secs": former_secs, "former_nums": {n for c, n in former_secs if c != "prob"},
            "wanted": wanted, "by_section": by_section, "chapters": dict(chapters), "codes_of": dict(codes_of),
            "former": former, "former_re": former_re, "houston": dict(houston), "phrases": phrases,
            "phrase_heads": set(phrases), "qterms": qterms, "qpairs": qpairs, "qmass": qmass,
            "idf": idf, "idf_max": idf_max}

    courts = {r["id"]: r["full_name"] for r in csv.DictReader(open(tdir / "texas-courts.csv"))}
    dockets = {r["id"]: r["court_id"] for r in csv.DictReader(open(tdir / "texas-dockets.csv"))}
    clusters = {}
    for r in csv.DictReader(open(tdir / "texas-clusters.csv")):
        clusters[r["id"]] = (r["case_name"], r["date_filed"], r["precedential_status"],
                             int(r["citation_count"] or 0), dockets.get(r["docket_id"], ""))

    stats = [collections.Counter() for _ in qs]
    heaps = [[] for _ in qs]
    keep = top * 4
    for r in stream(tdir, jobs, init_wide, (data,), scan_wide):
        if r is None:
            continue
        oid, cid, typ, dnp, src, res = r
        name, filed, status, cited_by, court = clusters.get(cid, ("", "", "", 0, ""))
        high = court in ("tex", "texcrimapp", "texcommnapp")
        for qi, rel, cov, nterm, how, hows, spans in res:
            st = stats[qi]
            st["considered"] += 1
            for h in hows:
                st["by_" + h] += 1
            if oid in read.get(qs[qi]["name"], ()):
                st["already_read"] += 1
                continue
            if court == "texag":
                st["attorney_general"] += 1
                continue
            if not high and (status != "Published" or dnp):
                st["unpublished"] += 1
                continue
            # the passage must share words with the question
            if nterm < min(3, len(qterms[qi])) or cov < (0.3 if how in ("chapter", "range", "phrase") else 0.16):
                st["passage_off_topic"] += 1
                continue
            st["relevant"] += 1
            w = 1.35 if high else 1.0
            score = rel * w * (1 + math.log1p(cited_by) / 14)
            rec = {"opinion": oid, "cluster": cid, "type": typ, "court": court, "court_name": courts.get(court, ""),
                   "case_name": name, "date_filed": filed, "status": status, "cited_by": cited_by, "how": how,
                   "places": hows, "coverage": round(cov, 2), "score": round(score, 3),
                   "read_for_module": oid in read_module.get(qs[qi]["module"], ())}
            if len(heaps[qi]) >= keep and score <= heaps[qi][0][0]:
                continue
            rec["passages"] = [src[a:b] for a, b in spans]
            item = (score, oid, rec)
            if len(heaps[qi]) < keep:
                heapq.heappush(heaps[qi], item)
            else:
                heapq.heapreplace(heaps[qi], item)

    cands = []
    for q, h in zip(qs, heaps):
        chosen, seen_cluster, seen_head = [], set(), set()
        for _, _, rec in sorted(h, key=lambda t: (-t[0], t[1])):
            head = re.sub(r"\W+", "", rec["passages"][0])[200:400]
            if rec["cluster"] in seen_cluster or head in seen_head:
                continue
            seen_cluster.add(rec["cluster"])
            seen_head.add(head)
            chosen.append(rec)
            if len(chosen) == top:
                break
        cands.append(chosen)

    keep_clusters = {rec["cluster"] for c in cands for rec in c}
    reporters = {}
    p2 = subprocess.Popen(["bzip2", "-dc", str(cit_bz2)], stdout=subprocess.PIPE)
    for r in csv.DictReader(io.TextIOWrapper(p2.stdout, encoding="utf-8", newline=""), **BULK):
        if r["cluster_id"] in keep_clusters:
            reporters.setdefault(r["cluster_id"], []).append(f'{r["volume"]} {r["reporter"]} {r["page"]}')
    p2.wait()

    amended = {}
    if amendments:
        for r in csv.DictReader(open(amendments)):
            k = (r["code"], r["section"].upper())
            amended[k] = max(amended.get(k, ""), r["effective"])

    out.mkdir(parents=True, exist_ok=True)
    per_question, result = [], []
    for i, (q, c) in enumerate(zip(qs, cands)):
        for rec in c:
            rec["reporter_citations"] = reporters.get(rec["cluster"], [])
        st = stats[i]
        entry = {"question": q["name"], "module": q["module"], "considered": st["considered"],
                 "already_read": st["already_read"], "unpublished": st["unpublished"],
                 "attorney_general": st["attorney_general"], "passage_off_topic": st["passage_off_topic"],
                 "relevant": st["relevant"], "new_candidates": len(c),
                 "found_by": {k[3:]: v for k, v in st.items() if k.startswith("by_")},
                 "candidates": [rec["opinion"] for rec in c]}
        if not c:
            tried = {"section_citations": [f"{a} {b}" for a, b in keys[i]],
                     "ranges_chapters_and_bare_section_numbers": True,
                     "former_forms": [former_name(a, s) for k in keys[i] for a, s, _ in per_section.get(k, ())],
                     "phrases": [" ".join(p) for p in plists[i]]}
            nums = sorted(n for n, v in houston.items() if i in v)
            if nums:
                tried["houston_ordinance_sections"] = nums
            entry["tried"] = tried
        per_question.append(entry)
        result.append({**q, "amended": {f"{a} {b}": amended.get((a, b), "") for a, b in keys[i]}, "candidates": c})

    (out / "candidates.json").write_text(json.dumps(result, indent=1) + "\n")
    summary = {"run": datetime.date.today().isoformat(), "open_questions": len(qs),
               "with_new_candidates": sum(bool(c) for c in cands),
               "opinion_question_pairs_considered": sum(s["considered"] for s in stats),
               "opinions_offered": len({rec["opinion"] for c in cands for rec in c}),
               "sections_with_a_former_form": len(per_section),
               "never_searched_before": sum(q["name"] not in read for q in qs)}
    doc = {"summary": summary,
           "former_forms": {f"{c} {s}": [{"article": a, "section": sub, "opinions": n} for a, sub, n in v]
                            for (c, s), v in sorted(per_section.items())},
           "questions": per_question}
    (out / "caselaw-wide.json").write_text(json.dumps(doc, indent=1) + "\n")

    by_module = collections.defaultdict(list)
    for r in result:
        if r["candidates"]:
            by_module[r["module"]].append(r)
    for module, rs in by_module.items():
        L = [f"# Further candidate opinions for {module}\n",
             "Only opinions not offered by the first search. Full text: data/raw/caselaw/packets-wide/opinions/<id>.txt\n"]
        for r in rs:
            L.append(f"\n## {r['name'].rsplit('.', 1)[-1]}  (`{r['name']}`)")
            L.append("Sections: " + ", ".join(f"{k} (last amended {v or '?'})" for k, v in r["amended"].items()))
            L.append(f"Question: {r['question']}\n\nAssumed: {r['assumed']}\n")
            for n, rec in enumerate(r["candidates"], 1):
                L.append(f"### {n}. {rec['case_name']} ({rec['court_name']}, {rec['date_filed']}) "
                         f"[{'; '.join(rec['reporter_citations'])}]")
                L.append(f"opinion {rec['opinion']}, {rec['status']}, cited by {rec['cited_by']}; reached by {rec['how']}\n")
                for p in rec["passages"]:
                    L.append("> " + " ".join(p.split()) + "\n")
        (out / f"{module}.md").write_text("\n".join(L) + "\n")

    want = {rec["opinion"] for c in cands for rec in c}
    od = out / "opinions"
    od.mkdir(exist_ok=True)
    for line in gzip.open(tdir / "texas-opinions.jsonl.gz", "rt"):
        i = line.find('"id": "')
        oid = line[i + 7:line.find('"', i + 7)]
        if oid in want:
            (od / f"{oid}.txt").write_text(json.loads(line)["text"])
    print(json.dumps(summary), flush=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["wide"]:
        opts = {"--jobs": "8", "--top": "8", "--amendments": ""}
        for k in list(opts):
            if k in a:
                i = a.index(k)
                opts[k] = a[i + 1]
                del a[i:i + 2]
        if len(a) != 8:
            raise SystemExit(__doc__)
        main_wide(*map(pathlib.Path, a[1:8]), jobs=int(opts["--jobs"]), top=int(opts["--top"]),
                  amendments=pathlib.Path(opts["--amendments"]) if opts["--amendments"] else None)
        raise SystemExit
    opts = {"--jobs": 10, "--top": 15}
    for k in list(opts):
        if k in a:
            i = a.index(k)
            opts[k] = int(a[i + 1])
            del a[i:i + 2]
    if len(a) != 4:
        raise SystemExit(__doc__)
    main(pathlib.Path(a[0]), pathlib.Path(a[1]), pathlib.Path(a[2]), pathlib.Path(a[3]),
         opts["--jobs"], opts["--top"])
