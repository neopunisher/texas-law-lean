#!/usr/bin/env python3
"""Parse the enrolled bills into dated section texts, and use them.

    python3 -I tools/session_laws.py <project root>                  parse, check, write results
    python3 -I tools/session_laws.py <root> parse                    only parse
    python3 -I tools/session_laws.py <root> check                    only compare (after a parse)
    python3 -I tools/session_laws.py <root> text CODE SECTION DATE   the text in force on DATE
    python3 -I tools/session_laws.py <root> bill 89R/SB01646F        show one bill as parsed

Reads   data/raw/session-laws/<session>/<BILL>.htm     enrolled bills (tools/fetch_session_laws.py)
        data/derived/text/<CODE>.jsonl                 current statute text, with source notes
        results/section-amendments.csv                 acts named by the source notes
Writes  data/raw/session-laws-parsed/bills/<session>.jsonl   one bill per line, every SECTION (large)
        data/raw/session-laws-parsed/by-code/<CODE>.jsonl    one (section, act) record per line
        data/raw/session-laws-parsed/check.jsonl             every comparison that is not exact
        data/raw/session-laws-parsed/{failures,warnings,note-misses}.jsonl
        results/session-laws/index.csv.gz                    code, section, date, bill, action, hashes
        results/session-laws/summary.json                    counts, match rates, parse failures

An enrolled bill underlines what it adds (<u>) and brackets what it strikes
([<s>..</s>]), so each amended provision is read twice: as it was before the act
(plain + struck) and as it is after (plain + underlined). A bill that rewrites or
enacts a whole chapter without that markup gives only the text after.

The HTML is untrusted input: this script only reads it as text. Stdlib only.
"""
import collections
import concurrent.futures
import csv
import difflib
import gzip
import hashlib
import html
import io
import json
import os
import pathlib
import re
import sys

# The statutes' own zips are "current through" this day (docs/SOURCES.md).
CURRENT_AS_OF = "2026-12-10"

CODE_NAMES = {
    "Agriculture Code": "AG", "Alcoholic Beverage Code": "AL", "Business & Commerce Code": "BC",
    "Business and Commerce Code": "BC", "Business Organizations Code": "BO",
    "Civil Practice and Remedies Code": "CP", "Code of Criminal Procedure": "CR", "Education Code": "ED",
    "Election Code": "EL", "Estates Code": "ES", "Family Code": "FA", "Finance Code": "FI",
    "Government Code": "GV", "Health and Safety Code": "HS", "Human Resources Code": "HR",
    "Insurance Code": "IN", "Labor Code": "LA", "Local Government Code": "LG",
    "Natural Resources Code": "NR", "Occupations Code": "OC", "Parks and Wildlife Code": "PW",
    "Penal Code": "PE", "Property Code": "PR", "Special District Local Laws Code": "SD", "Tax Code": "TX",
    "Transportation Code": "TN", "Utilities Code": "UT", "Water Code": "WA",
    "Texas Constitution": "CN", "Constitution of Texas": "CN", "Revised Statutes": "CV",
    "Vernon's Texas Civil Statutes": "CV", "Texas Civil Statutes": "CV",
    "Probate Code": "PB", "Texas Probate Code": "PB", "Human Resource Code": "HR",
}
CODE_RE = re.compile("|".join(re.escape(n) for n in sorted(CODE_NAMES, key=len, reverse=True)))
ARTICLE_CODES = {"CR", "CV", "I1", "WL", "PB"}
# data/derived/text also holds court rules and the Administrative Code
STATUTE_FILES = set(CODE_NAMES.values()) | {"I1", "WL"}


# ====================================================================== HTML -> lines

def read_html(path):
    b = path.read_bytes()
    try:
        return b.decode("utf-8")
    except UnicodeDecodeError:
        return b.decode("cp1252", "replace")


PRE_TAG = re.compile(r"</?(?:u|s|strike|center|pre|b|i|em|p|br|font)\b[^<>]*>", re.I)
ANY_TAG = re.compile(r"<!--.*?-->|</?[A-Za-z][^<>]*>", re.S)
LINE_NO = re.compile(r"^[ ]{0,6}\d{1,3}-[ ]{0,2}\d{1,3}(?!\d)")


class Lines:
    """Lines of a bill: each is (segments [(state, text)], centred). State p, u or s."""

    def __init__(self):
        self.lines, self.cur, self.u, self.s, self.center, self.cline = [], [], 0, 0, 0, False

    def text(self, t):
        if not t:
            return
        state = "s" if self.s else "u" if self.u else "p"
        if self.cur and self.cur[-1][0] == state:
            self.cur[-1][1] += t
        else:
            self.cur.append([state, t])
        if self.center and t.strip():
            self.cline = True

    def tag(self, name, closing):
        if name == "u":
            self.u = max(0, self.u + (-1 if closing else 1))
        elif name in ("s", "strike"):
            self.s = max(0, self.s + (-1 if closing else 1))
        elif name == "center":
            self.center = max(0, self.center + (-1 if closing else 1))

    def end(self):
        if any(t.strip() for _, t in self.cur):
            self.lines.append((self.cur, self.cline or bool(self.center)))
        self.cur, self.cline = [], False


def pre_lines(doc):
    """The <PRE> format (73rd to 79th Legislatures): one printed line per line."""
    m = re.search(r"<pre[^>]*>", doc, re.I)
    body = doc[m.end():]
    end = re.search(r"</pre>", body, re.I)
    body = body[: end.start()] if end else body
    raw = body.replace("\r", "").split("\n")
    numbered = sum(1 for l in raw[:200] if LINE_NO.match(l)) > 20
    base = 0
    if numbered:
        cols = collections.Counter()
        for l in raw:
            n = LINE_NO.match(l)
            if n:
                rest = l[n.end():]
                if rest.strip():
                    cols[n.end() + len(rest) - len(rest.lstrip(" "))] += 1
        base = cols.most_common(1)[0][0] if cols else 0
    out = Lines()
    for l in raw:
        if numbered:
            n = LINE_NO.match(l)
            if n:
                rest = l[n.end():]
                col = n.end() + len(rest) - len(rest.lstrip(" "))
                # indentation relative to the text margin, plus one column of slack
                ind = col - base
                l = (" " * ind if ind >= 3 else "") + rest.lstrip(" ")
        pos = 0
        for t in PRE_TAG.finditer(l):
            out.text(html.unescape(l[pos:t.start()]).replace("\t", "        "))
            tg = t.group(0)
            out.tag(re.match(r"</?([A-Za-z]+)", tg).group(1).lower(), tg[1] == "/")
            pos = t.end()
        out.text(html.unescape(l[pos:]).replace("\t", "        "))
        out.end()
    return out.lines


def table_lines(doc):
    """The table format (80th Legislature on): one <tr> per printed line. A table
    inside a cell (a schedule of directors, of fees) gives one line per row, its
    cells joined with " | " as tools/generate.py prints the statutes' tables."""
    i = doc.lower().find("<body")
    doc = doc[i:] if i >= 0 else doc
    out = Lines()
    depth, pos = 0, 0

    cells = []  # the open <td>s: True for the gutter column, whose content is not text

    def chunk(t):
        # only what stands in a text cell; the source's own line breaks and indentation are not text
        if not t or not depth or not cells or cells[-1] or ("\n" in t and not t.strip()):
            return
        t = html.unescape(t).replace("\r", "").replace("\n", "").replace("\t", "")
        out.text(t.replace("\xa0", " "))

    for m in ANY_TAG.finditer(doc):
        chunk(doc[pos:m.start()])
        pos = m.end()
        tg = m.group(0)
        if tg.startswith("<!--"):
            continue
        closing = tg[1] == "/"
        name = re.match(r"</?([A-Za-z]+)", tg).group(1).lower()
        if name == "table":
            depth += -1 if closing else 1
            if depth == 1 and closing:
                pass  # back from a nested table: its rows are already lines
        elif name == "tr":
            if depth >= 2:
                if closing:
                    out.end()
            else:
                out.end()
                out.center = 0
        elif name == "td":
            if closing:
                if cells:
                    cells.pop()
                if depth == 1:
                    out.center = 0
                continue
            cells.append(bool(re.search(r'width="?6[05]"?(?![0-9])', tg)))
            if depth >= 2:
                if any(t.strip() for _, t in out.cur):
                    out.text(" | ")
            elif re.search(r'\balign="?center', tg, re.I):
                out.center = 1
        elif name in ("u", "s", "strike", "center"):
            if not (name == "center" and depth == 1 and not closing and out.center):
                out.tag(name, closing)
        elif name == "br":
            out.text(" ")
    out.end()
    return out.lines


# ====================================================================== lines -> paragraphs

class Para:
    __slots__ = ("segs", "center", "a", "b", "plain", "first")

    def __init__(self, segs, center):
        self.segs, self.center = segs, center

    def views(self):
        """(text after the act, text before it, is any of it marked)."""
        segs = [list(x) for x in self.segs]
        n = len(segs)
        for i, (st, _) in enumerate(segs):
            if st != "s":
                continue
            # drop the brackets that surround struck matter: "[" or, in the oldest files, "<"
            j = i - 1
            while j >= 0 and not segs[j][1].strip():
                j -= 1
            if j >= 0 and segs[j][0] != "s":
                t = segs[j][1].rstrip()
                if t.endswith(("[", "<")):
                    segs[j][1] = t[:-1] + segs[j][1][len(t):]
            k = i + 1
            while k < n and not segs[k][1].strip():
                k += 1
            if k < n and segs[k][0] != "s":
                t = segs[k][1].lstrip()
                if t.startswith(("]", ">")):
                    segs[k][1] = segs[k][1][: len(segs[k][1]) - len(t)] + t[1:]
        self.a = tidy("".join(t for st, t in segs if st != "s"))
        self.b = tidy("".join(t for st, t in segs if st != "u"))
        self.plain = not any(st != "p" and t.strip() for st, t in segs)
        self.first = next((st for st, t in segs if t.strip(" []<>\xa0")), "p")
        return self


def tidy(s):
    s = " ".join(s.split())
    s = re.sub(r" +([,;:.])(?=\s|$)", r"\1", s)
    return s


def paragraphs(lines):
    paras, cur, center = [], None, False
    for segs, c in lines:
        flat = "".join(t for _, t in segs)
        ind = len(flat) - len(flat.lstrip(" "))
        if cur is None or ind >= 3 or c or center or flat.lstrip().startswith("______") \
                or re.match(r" *SECTION[ \xa0]+\d+[A-Z]?(?:\.\d+[A-Z]?)*\.(?!\d)", flat):
            if cur is not None:
                paras.append(Para(cur, center))
            cur, center = [list(x) for x in segs], c
        else:
            prev = "".join(t for _, t in cur).rstrip()
            joiner = "" if re.search(r"[A-Za-z]-$", prev) else " "
            if joiner:
                cur.append(["p", " "])
            else:
                cur[-1][1] = cur[-1][1].rstrip()
            cur.extend([list(x) for x in segs])
    if cur is not None:
        paras.append(Para(cur, center))
    out = []
    for p in paras:
        # join neighbouring runs of one state split only by the space between lines
        segs = []
        for st, t in p.segs:
            if segs and segs[-1][0] == st:
                segs[-1][1] += t
            elif len(segs) >= 2 and segs[-1][0] == "p" and not segs[-1][1].strip() and segs[-2][0] == st:
                segs[-2][1] += segs[-1][1] + t
                segs.pop()
            else:
                segs.append([st, t])
        p.segs = segs
        out.append(p.views())
    return out


def bill_paragraphs(path):
    doc = read_html(path)
    lines = pre_lines(doc) if re.search(r"<pre[\s>]", doc[:5000], re.I) else table_lines(doc)
    return paragraphs(lines)


# ====================================================================== act structure

SECTION = re.compile(r"^SECTION ?(\d+[A-Z]?(?:\.\d+[A-Za-z]?)*(?:-\d+)?)\.(?!\d) ?")
END = re.compile(r"^_{6,}|^President of the Senate|^Speaker of the House")
ACT_HEAD = re.compile(r"^(?:ARTICLE|PART) [0-9IVXLA-Z]+\b\.?")


def numkey(n, decimal=True):
    """A SECTION number to sort by. Acts number both ways: 3.104, 3.1045, 3.105 (the
    part after the point is a decimal) and 1.9, 1.10 (it counts)."""
    out = []
    for i, part in enumerate(re.split(r"[.\-]", n)):
        m = re.match(r"(\d*)(.*)", part)
        digits, letters_ = m.group(1), m.group(2)
        out.append((digits if decimal and i else int(digits or 0), letters_))
    return out


def follows(new, old):
    return numkey(new) > numkey(old) or numkey(new, False) > numkey(old, False)


def act_sections(paras):
    """[(number, article heading, [paragraphs])] of the act, and the tail after it."""
    out, cur, article, tail, started = [], None, "", [], False
    for i, p in enumerate(paras):
        if tail:
            tail.append(p)
            continue
        if END.match(p.a) and started and any("President of the Senate" in q.a for q in paras[i: i + 6]):
            tail.append(p)
            continue
        m = SECTION.match(p.a)
        if m and not p.a.startswith("SECTION ") is None:
            first = p.segs[0]
            quoted = first[0] == "u" and first[1].lstrip().startswith("SECTION")
            # a section of another act quoted in this one does not continue the numbering
            if not quoted and (cur is None or follows(m.group(1), cur[0])):
                cur = [m.group(1), article, [strip_prefix(p, m.group(0))]]
                out.append(cur)
                started = True
                continue
        # an article of the act is followed by its first SECTION; "PART 1" inside a new code is not
        if ACT_HEAD.match(p.a) and p.plain and p.a.isupper() and any(SECTION.match(q.a) for q in paras[i + 1: i + 4]):
            article = p.a
            if cur is not None:
                cur = [cur[0], article, []]  # text after an act heading belongs to no section
            continue
        if started and cur is not None:
            cur[2].append(p)
    return out, tail


def strip_prefix(p, prefix):
    """A copy of p without the leading "SECTION n. " (which may span runs)."""
    want = len(re.sub(r"\s", "", prefix))
    segs, seen = [], 0
    for st, t in p.segs:
        if seen < want:
            i = 0
            while i < len(t) and seen < want:
                if not t[i].isspace() and t[i] != "\xa0":
                    seen += 1
                i += 1
            t = t[i:]
        if t:
            segs.append([st, t])
    return Para(segs or [["p", ""]], p.center).views()


# ====================================================================== directives

VERB = re.compile(r"\b(?:is|are)(?: hereby)? (amended|repealed|redesignated|renumbered|relettered|transferred|reenacted|adopted)\b")
DIRECTIVE_START = re.compile(
    r"^(?:\([0-9a-zA-Z\-]+\) )*(?:(?:Effective|If|Notwithstanding|Except)\b[^:]*?, )?"
    r"(?:(?:The )?(?:(?:[Cc]hapter|[Ss]ubchapter|[Ss]ection|[Tt]itle|[Aa]rticle) )?[Hh]eadings? (?:to|of) |The following\b|Those parts\b|The changes\b)?"
    r"(?:(?:the )?(?:Sections?|Subsections?|Subdivisions?|Paragraphs?|Articles?|Arts?\.|Chapters?|Subchapters?|Titles?|Subtitles?|Parts?)\b"
    r"|The [A-Z][A-Za-z&' ]+Code\b|[Tt]he following\b|Those parts\b)"
)
QUALIFIER = re.compile(
    r",? (?:as (?:amended|added|redesignated|renumbered|transferred|reenacted|reorganized)(?:,? and (?:amended|redesignated|renumbered|added))* by|"
    r"effective [A-Z][a-z]+ \d{1,2}, \d{4}, as (?:amended|added) by)\b.*?(?:Session, \d{4}|Legislature, \d{4}),?"
)
# "as added by Section 1 of this Act", "as redesignated from Section 5.01 ... by this Act"
OWN_QUALIFIER = re.compile(
    r",? as (?:amended|added|redesignated|renumbered|transferred|reenacted)\b(?:(?!\b(?:is|are)\b).)*?\b(?:of|by) this Act,?")
UNIT_WORD = re.compile(
    r"\b(Sections?|Subsections?|Subdivisions?|Paragraphs?|Subparagraphs?|Articles?|Arts?\.|Chapters?|Subchapters?|Titles?|Subtitles?|Parts?)(?= |\(|$)")
ID = re.compile(r"(\d+[A-Za-z]?(?:[.\-:]\d*[0-9A-Za-z]+)*)((?:\([0-9A-Za-z\-]+\))*)|((?:\([0-9A-Za-z\-]+\))+)|\b([IVXL]+|[A-Z](?:-[0-9A-Z]+)?)\b")
ROMAN = {"I": 1, "V": 5, "X": 10, "L": 50}


def roman(s):
    total, prev = 0, 0
    for c in reversed(s):
        v = ROMAN.get(c)
        if v is None:
            return None
        total += -v if v < prev else v
        prev = max(prev, v)
    return total


def unit_kind(word):
    w = word.lower().rstrip("s.")
    return "article" if w in ("art", "article") else w


def units(segment):
    """'Sections 43.25(a)(2) and (7)' -> [('section', [('43.25', ['(a)(2)', '(a)(7)'])])]."""
    out = []
    words = list(UNIT_WORD.finditer(segment))
    for i, w in enumerate(words):
        body = segment[w.end(): words[i + 1].start() if i + 1 < len(words) else len(segment)]
        kind = unit_kind(w.group(1))
        ids = []
        # stop at words that end a list
        body = re.split(r"\b(?:to|as|of|in|by|for|with|that|which)\b", body)[0]
        through = None
        for m in re.finditer(ID.pattern + r"|\bthrough\b", body):
            if m.group(0) == "through":
                through = ids[-1][0] if ids else None
                continue
            num, refs, only, letter = m.group(1), m.group(2), m.group(3), m.group(4)
            if num:
                span = re.fullmatch(r"(\d+[A-Z]?\.\d+[A-Z]?)-(\d+[A-Z]?\.\d+[A-Z]?)", num)
                if span:
                    num = span.group(2)
                    for k in [span.group(1)] + between(span.group(1), num):
                        ids.append([k, []])
                ids.append([num, [refs] if refs else []])
                if through:
                    for k in between(through, num):
                        ids.insert(-1, [k, []])
                    through = None
            elif only:
                if kind.startswith("sub") or kind == "paragraph":
                    ids.append([only, []])
                elif ids:
                    base = ids[-1][1][-1] if ids[-1][1] else ""
                    parts = re.findall(r"\([^)]*\)", base)
                    ids[-1][1].append("".join(parts[: max(0, len(parts) - len(re.findall(r"\(", only)))]) + only)
            elif letter:
                ids.append([letter, []])
        out.append((kind, [(n, r) for n, r in ids]))
    return out


def between(lo, hi):
    """Section numbers strictly between lo and hi, for 'Sections 5.01 through 5.04'."""
    a, b = re.fullmatch(r"(.*?[.\-])?(\d+)", lo), re.fullmatch(r"(.*?[.\-])?(\d+)", hi)
    if not a or not b or a.group(1) != b.group(1):
        return []
    x, y, width = int(a.group(2)), int(b.group(2)), len(a.group(2))
    if not 0 < y - x <= 100:
        return []
    return [(a.group(1) or "") + str(k).zfill(width) for k in range(x + 1, y)]


class Directive:
    def __init__(self, text):
        self.text = text
        self.verb = ""
        self.targets = []      # dicts: code, section, action, parts, inner, new_section
        self.containers = []   # (code, kind, id, action)
        self.code = None       # default code for headers found in the new text
        self.article = None    # enclosing article (CN, or an article with its own sections)
        self.article_scope = None  # "Article 18.20 ... by adding Section 18": the sections are inside the article
        self.adds_container = False
        self.follows = bool(re.search(r"(?:as follows|following)[:.]?$|:$", text))


def parse_directive(text, default_code=None):
    d = Directive(text)
    s = QUALIFIER.sub(",", OWN_QUALIFIER.sub(",", " ".join(text.split())))
    s = re.sub(r" ,", ",", s)
    s = re.sub(r"^(?:\([0-9a-zA-Z\-]+\) )+", "", s)
    s = re.sub(r"^(?:Effective|If|Notwithstanding|Except)\b.*?, (?=(?:The )?[Hh]eading|(?:Sections?|Subsections?|Articles?|Chapters?|Subchapters?|Titles?|The [A-Z])\b)", "", s)
    m = VERB.search(s)
    if not m:
        return None
    d.verb = {"renumbered": "redesignated", "relettered": "redesignated", "transferred": "redesignated"}.get(m.group(1), m.group(1))
    head, tail = s[: m.start()], s[m.end():]
    if d.verb == "adopted":  # "The Estates Code is adopted to read as follows": a new code
        d.verb, d.adds_container = "amended", True
    heading = bool(re.match(r"(?:The )?(?:(?:chapter|subchapter|section|title|article) )?headings? (?:to|of) ", head, re.I))
    # "(Article 5190.6, Vernon's Texas Civil Statutes)" names the article of a session law
    civ = re.search(r"\(Article ([0-9A-Za-z.\-]+), (?:Vernon's )?(?:Texas )?Civil Statutes\)", head)
    pieces, last = [], 0
    for c in CODE_RE.finditer(head):
        pieces.append((head[last: c.start()], CODE_NAMES[c.group(0)]))
        last = c.end()
    if civ:
        pieces = [("Article " + civ.group(1), "CV")]
        rest = head[: civ.start()]
        sm = re.match(r"(Sections? [^,]+),", rest)
        if sm:
            pieces = [(sm.group(1) + ", Article " + civ.group(1), "CV")]
    if not pieces:
        if default_code:
            pieces = [(head, default_code)]
        elif re.search(r"Acts of the \d+|Chapter \d+, (?:General|Special|Local)|\bAct\b", head):
            pieces = [(head, "SL")]  # a session law that is in no code
        else:
            return d
    elif head[last:].strip(" ,") and UNIT_WORD.search(head[last:]):
        pieces.append((head[last:], pieces[-1][1]))
    d.code = pieces[-1][1]

    ops = []  # (operation, unit kind, ids)
    tail_main = re.split(r"\bto read\b", tail)[0]
    tail_codes = [CODE_NAMES[c.group(0)] for c in CODE_RE.finditer(tail_main)]
    op_words = list(re.finditer(r"\b(adding|amending|repealing|redesignating|as|renumbering)\b", tail_main))
    for i, o in enumerate(op_words):
        seg = tail_main[o.end(): op_words[i + 1].start() if i + 1 < len(op_words) else len(tail_main)]
        for kind, ids in units(seg):
            ops.append((o.group(1), kind, ids))

    for seg, code in pieces:
        us = units(seg)
        kinds = [k for k, _ in us]
        sec = next((ids for k, ids in us if k == "section"), None)
        art = next((ids for k, ids in us if k == "article"), None)
        subrefs = [n for k, ids in us if k in ("subsection", "subdivision", "paragraph", "subparagraph") for n, _ in ids]
        targets = []
        if art and sec is None and code in ARTICLE_CODES | {"IN"} and code != "PB":
            inner_of = art[0][0]
        else:
            inner_of = None
        if art and (sec is not None or code == "CN"):
            article = art[0][0]
            if code == "CN":
                article = str(roman(article) or article)
                d.article = article
                targets = [(f"{article}.{n}", r, "") for n, r in (sec or [])]
            else:
                d.article = article
                targets = [(article, [], ", ".join(n + "".join(r) for n, r in sec))]
        elif sec is not None:
            targets = [(n, r, "") for n, r in sec]
            if subrefs and len(targets) == 1:
                targets = [(targets[0][0], subrefs + targets[0][1], "")]
        elif art:
            targets = [(n, r, "") for n, r in art]
            if subrefs and len(targets) == 1:
                targets = [(targets[0][0], subrefs + targets[0][1], "")]
        if inner_of:
            d.article_scope = inner_of
        if code == "CN" and not art:
            m2 = re.search(r"\bArticle ([IVXL]+|\d+)\b", seg)
            if m2:
                d.article = str(roman(m2.group(1)) or m2.group(1))
        for label, refs, inner in targets:
            action = d.verb
            if d.verb in ("amended", "reenacted"):
                action = "amended"
            d.targets.append({"code": code, "section": label, "action": action, "parts": refs, "inner": inner})
        for k, ids in us:
            if k in ("chapter", "subchapter", "title", "subtitle", "part") and not targets:
                chap = next((n for kk, i2 in us if kk == "chapter" for n, _ in i2), None)
                if k == "chapter":
                    for n, _ in ids:
                        d.containers.append((code, "chapter", n, d.verb))
                elif ids:
                    d.containers.append((code, k, (chap + "/" if chap else "") + ids[0][0], d.verb))
                    break
        if heading:
            for t in d.targets:
                t["action"] = "heading"
            d.containers = [(c, k, i, "heading") for c, k, i, _ in d.containers]

    # "is amended by adding X": what is added or amended is named after the verb
    if ops and d.verb in ("amended", "reenacted") and (
            re.match(r",? (?:and amended )?by\b", tail)
            or re.match(r",? (?:to (?:conform|correct|reflect|codify)|and codified to)\b.*?\bby (?:adding|amending|repealing)\b", tail_main)):
        parts = []
        added_secs = []
        article_scope = (d.article is not None or d.article_scope is not None) and d.code != "CN"
        for op, kind, ids in ops:
            if kind in ("section", "article"):
                if article_scope and kind == "section":
                    parts += [("" if op == "adding" else "") + "Sec. " + n + "".join(r) for n, r in ids]
                    continue
                for n, r in ids:
                    label = f"{d.article}.{n}" if d.code == "CN" and d.article and kind == "section" else n
                    added_secs.append({"code": d.code, "section": label,
                                       "action": "added" if op == "adding" else "repealed" if op == "repealing" else "amended",
                                       "parts": r, "inner": ""})
            elif kind in ("subsection", "subdivision", "paragraph", "subparagraph"):
                parts += [n + "".join(r) for n, r in ids]
            elif kind in ("chapter", "subchapter", "title", "subtitle", "part") and op == "adding":
                d.adds_container = True
        if parts and d.targets:
            for t in d.targets:
                t["parts"] = t["parts"] + parts
        if added_secs:
            if not d.targets or d.code == "CN":
                d.targets = added_secs
            else:
                d.targets += added_secs
            d.containers = []
        if d.adds_container:
            d.targets = [t for t in d.targets if t["action"] == "added"]
            d.containers = []
    # "is redesignated as Section 5.0021"
    if d.verb == "redesignated" or re.match(r",? (?:redesignated|renumbered)", tail):
        new = [i for op, k, ids in ops if op in ("as",) and k in ("section", "article") for i in ids]
        moved = re.search(r"\bas (?:Sections?|Articles?)\b.*", tail)
        to_code = CODE_RE.search(moved.group(0)) if moved else None
        for t, (n, r) in zip(d.targets, new):
            t["new_section"] = n + "".join(r)
            if to_code and CODE_NAMES[to_code.group(0)] != t["code"]:
                t["new_code"] = CODE_NAMES[to_code.group(0)]
    if tail_codes and not d.code:
        d.code = tail_codes[0]
    return d


# ====================================================================== new text -> records

HEADER = re.compile(r"^(?:Sec|Art|Section|Article)\.? ?(\d+[A-Za-z]?(?:[.\-:](?:\d[0-9A-Za-z]*|[A-Za-z](?![A-Za-z])))*)\.(?: |$|(?=[A-Z\[(]))")
HEADWORD = re.compile(r"^(Sec|Art)")
CONTAINER_HEAD = re.compile(r"^(?:CHAPTER|SUBCHAPTER|TITLE|SUBTITLE|ARTICLE|PART|Chapter|Subchapter) [0-9A-Z]+(?:[.\-][0-9A-Z]+)?\b")


def is_heading(p, form=False):
    """A chapter or subchapter heading. `form` is set after a paragraph that announces a
    form, notice or table, whose own centred titles belong to the section."""
    t = p.a or p.b
    if not t:
        return False
    if p.center and not HEADER.match(t):
        return not form
    return bool(CONTAINER_HEAD.match(t)) and (t.isupper() or sum(c.isupper() for c in t) > 0.6 * sum(c.isalpha() for c in t))


def dotted(label):
    return bool(re.fullmatch(r"\d+[A-Z]?\.\d+[A-Za-z0-9.\-]*", label))


def header_of(p, code):
    """(label after, label before) if this paragraph starts a section of `code`."""
    got = []
    for text in (p.a, p.b):
        m = HEADER.match(text)
        lab = None
        if m:
            lab = m.group(1)
            word = HEADWORD.match(text).group(1)
            if code in ARTICLE_CODES:
                # "Sec. 1." inside an article is part of the article
                if word != "Art":
                    lab = None
            elif code != "CN" and not dotted(lab):
                lab = None
        got.append(lab)
    return tuple(got)


def announces(paras):
    """Has the section said that a form, notice, statement or schedule follows?"""
    return bool(paras) and (paras[-1].a or paras[-1].b).rstrip().endswith(":") or any(re.search(r"(?:following (?:form|notice|statement|language|schedule|table)s?|in substantially the following)[^.]{0,60}:", p.a or p.b)
               for p in paras)


def segment_text(body, d):
    """Split the text a directive introduces into sections: [(label, old label, [paras])]."""
    code = d.code
    segs, cur = [], None
    # (the "Sec. 1." headings inside an article are not headers of their own: header_of)
    has_headers = code != "CN" and any(header_of(p, code) != (None, None) for p in body)
    cn_headers = code == "CN" and any(HEADER.match(p.a or p.b) for p in body)
    contents = False
    for p in body:
        t = p.a or p.b
        capitals = ((d.adds_container or has_headers) and not LABEL.match(t)
                    and not any(c.islower() for c in re.sub(r"\b(?:Sec|Art)\b", "", t)))
        if is_contents(t) or capitals and TOC_ENTRY.search(t) and not HEADER.match(t):
            cur, contents = None, True
            continue
        if contents and capitals and not HEADER.match(t):
            continue
        contents = False
        # a line of capitals with no full stop, between sections of a new chapter, is a heading
        if (capitals and d.adds_container and cur is not None and not HEADER.match(t) and not announces(cur[2])
                and not re.search(r"[.;:?!_\"\u201d)\]]\s*$", t)):
            continue
        a, b = header_of(p, code) if (has_headers or cn_headers) else (None, None)
        if a or b:
            if code == "CN" and d.article:
                a = a and f"{d.article}.{a}"
                b = b and f"{d.article}.{b}"
            cur = [a or b, b or a, [p]]
            segs.append(cur)
        elif (has_headers or cn_headers or d.adds_container) and is_heading(p, cur is not None and announces(cur[2])):
            cur = None
        elif cur is not None:
            cur[2].append(p)
        elif not (has_headers or cn_headers):
            if is_heading(p) and not segs:
                continue
            cur = [None, None, [p]]
            segs.append(cur)
        elif not segs and not is_heading(p):
            # "(a) ..." before the first header: belongs to the first named section
            cur = [None, None, [p]]
            segs.append(cur)
    return segs


LABEL = re.compile(r"^((?:\([0-9A-Za-z\-]+\) ?)+)")
BARE_LABEL = re.compile(r"^(?:\([0-9A-Za-z\-]+\) ?)+$")


TOC_ENTRY = re.compile(r"(?:Sec|Art)\. ?\d+[A-Z]?\.\d+[A-Z]?\.")


def is_contents(text):
    """A list of section headings: several "Sec. n." and next to no lower case."""
    return len(TOC_ENTRY.findall(text)) >= 2 and sum(c.islower() for c in text) < 0.1 * sum(c.isalpha() for c in text)


def heading_only(paras):
    t = " ".join(p.a or p.b for p in paras)
    m = HEADER.match(t)
    return bool(m) and not any(c.islower() for c in t[m.end():])


# A recodification prints, after each provision, where it came from: "(V.A.C.S. Art. 6544
# (part).)", "(Gov. Code, Sec. 531.02118.)", "(New.)". The statutes leave these out.
REVISOR = re.compile(
    r" ?\((?:New\.\)|(?:New; )?(?:V\.A\.C\.S\.|V\.T\.I\.C\.|V\.T\.C\.S\.|V\.T\.C\.A\.|Acts \d|(?:(?:[A-Z][A-Za-z]*\.?|&) ){0,6}(?:Code|Proc\.|Stat\.|Const\.)[^()]*?\b(?:Secs?|Arts?)\.)"
    r"(?:[^()]|\((?:[^()]|\([^()]*\))*\))*\))$")
# headings and reserved-number lines that run on after a provision in a recodification
TRAILING = re.compile(r" ?(?:\[[^\]]*[Rr]eserved[^\]]*\]|\((?:Sections?|Subchapters?|Chapters?)\b[^()]*reserved[^()]*\)|(?<=\) )(?:CHAPTER|SUBCHAPTER|SUBTITLE|TITLE) [0-9A-Z\-]+\. [A-Z]).*$")


def cut_tail(text):
    """Drop capitals after the end of a sentence that are a contents list ("Sec. 2.001.")
    or a heading, which ends without punctuation."""
    for m in re.finditer(r'(?<=[.;:)"\u201d]) (?=[A-Z\[])', text):
        tail = text[m.end():]
        if any(c.islower() for c in re.sub(r"\b(?:Sec|Art|Subsec)\b", "", tail)):
            continue
        heading = not re.search(r'[.;:?!"\u201d_]\s*$', tail) and sum(c.isupper() for c in tail) >= 8
        if heading or TOC_ENTRY.search(tail):
            return text[: m.start()]
    return text


def without_notes(text):
    return REVISOR.sub("", cut_tail(TRAILING.sub("", text))).strip()


def own_paragraphs(paras, action):
    """Drop the act's own subsections that follow the text it enacts: "(b) The change
    in law made by this Act ...". They carry no underlining or strikes."""
    marked = False
    for i, p in enumerate(paras):
        if not p.plain:
            marked = True
        elif marked and re.match(r"^\([b-z]\) ", p.a) and (re.search(r"\bthis Act\b|[Cc]hanges? in law made by this", p.a) or action == "added"
                                                           and all(not q.b for q in paras[:i] if q.a)):
            return paras[:i]
    return paras


def make_record(target, paras, action=None):
    paras = own_paragraphs(paras, action or target.get("action"))
    pairs, firsts = [[p.a, p.b] for p in paras if p.a or p.b], [p.first for p in paras if p.a or p.b]
    # A paragraph that opens with struck words is a line break of the old text only: what is
    # left of it runs on in the new text. One that opens with new words, likewise in the old.
    for side, other in ((0, "s"), (1, "u")):
        held = None
        for pair, first in zip(pairs, firsts):
            text = pair[side]
            if not text:
                continue
            if held is not None and first == other and not LABEL.match(text) and not HEADER.match(text):
                held[side] = tidy(held[side] + " " + text)
                pair[side] = ""
            else:
                held = pair
    # "(1) [struck] / [(2)] the defendant ..." prints as one paragraph: join a bare label to what follows
    for side in (0, 1):
        held = None
        for pair in pairs:
            if not pair[side]:
                continue
            if held is not None and not LABEL.match(pair[side]) and not HEADER.match(pair[side]):
                held[side] += " " + pair[side]
                pair[side] = ""
            held = pair if pair[side] and BARE_LABEL.match(pair[side]) else None
    rec = dict(target)
    if action:
        rec["action"] = action
    rec["pairs"] = pairs
    rec["marked"] = any(not p.plain for p in paras)
    if not rec["marked"] or rec.get("action") == "added":
        stripped = [[without_notes(a), without_notes(b)] for a, b in pairs]
        rec["pairs"] = [x for x in stripped if x[0] or x[1]]
    return rec


def records_for(d, body, warnings):
    """The (section, text) records of one directive and the text that follows it."""
    recs = []
    targets, seen = [], {}
    for t in d.targets:
        k = (t["code"], t["section"], t["action"])
        if k in seen:
            seen[k]["parts"] = seen[k]["parts"] + t["parts"]
        else:
            seen[k] = t = dict(t)
            targets.append(t)
    if d.verb == "redesignated" and not body:
        out = []
        for t in targets:
            out.append(make_record(t, [], "redesignated"))
            new = re.sub(r"\(.*", "", t.get("new_section", ""))
            code = t.get("new_code", t["code"])
            if new and (new, code) != (t["section"], t["code"]):
                r = make_record(dict(t, section=new, code=code, parts=[]), [], "redesignated")
                r["old_section"], r["old_code"] = t["section"], t["code"]
                out.append(r)
        return out
    if d.verb == "repealed":
        recs = [make_record(t, [], "repealed") for t in targets]
        recs += [{"code": c, "section": "", "container": f"{k} {i}", "action": "repealed", "parts": [],
                  "inner": "", "pairs": [], "marked": False} for c, k, i, what in d.containers if what != "heading"]
        return recs
    if not body:
        if d.follows:
            warnings.append("directive says 'as follows' but no text was found: " + d.text[:200])
        return [make_record(t, []) for t in targets]
    if all(c == "heading" for *_, c in d.containers) and d.containers and not targets:
        return []
    segs = segment_text(body, d)
    # "Subchapters A and B, Chapter 265, Family Code, are transferred to Chapter 137, Human
    # Resources Code, ... and amended": the new text belongs to the code it moved to
    home = d.code
    if d.verb == "redesignated":
        tail = re.search(r"\b(?:redesignated (?:as|to)|transferred to|renumbered as)\b(.*)", " ".join(d.text.split()))
        codes = [CODE_NAMES[c.group(0)] for c in CODE_RE.finditer(tail.group(1))] if tail else []
        if codes and codes[0] != d.code:
            home = codes[0]
    # a one-line table of contents entry is followed later by the section itself
    with_text = {s[0] for s in segs if s[0] and not heading_only(s[2])}
    segs = [s for s in segs if not (s[0] in with_text and heading_only(s[2]))]
    by_label = {t["section"]: t for t in targets}
    used = set()
    unheaded = [s for s in segs if s[0] is None]
    headed = [s for s in segs if s[0] is not None]
    for label, old, paras in headed:
        t = by_label.get(label) or by_label.get(old)
        if t is None:
            t = next((t for t in targets if t.get("new_section") == label), None)
        after = any(p.a for p in paras)
        if t is not None:
            used.add(t["section"])
            rec = make_record(dict(t, section=label), paras)
        else:
            act = "added" if d.adds_container or "adding" in d.text else "amended"
            rec = make_record({"code": home, "section": label, "action": act, "parts": [], "inner": ""}, paras)
            if home != d.code and old != label:
                rec["old_code"] = d.code
        if old != label:
            rec["old_section"] = old
        if rec["action"] == "amended" and d.containers and t is None and not any(p.b for p in paras if not p.plain) and not any(p.b for p in paras):
            rec["action"] = "added"
        if not after:
            rec["action"] = "repealed"
            rec["code"] = d.code  # struck whole: it was never in the new place
        recs.append(rec)
    if unheaded:
        paras = [p for s in unheaded for p in s[2]]
        rest = [t for t in targets if t["section"] not in used]
        if len(rest) == 1:
            recs.append(make_record(rest[0], paras))
            used.add(rest[0]["section"])
        elif rest:
            warnings.append(f"text without section headers for {len(rest)} targets: " + d.text[:200])
            for t in rest:
                r = make_record(t, paras)
                r["ambiguous"] = True
                recs.append(r)
                used.add(t["section"])
        elif not targets and not d.containers and not headed:
            warnings.append("text with no target: " + d.text[:200])
    if d.verb == "redesignated":
        # "... redesignated as Section 51.337, and amended to read as follows": the text is
        # the section under its new number
        for r in list(recs):
            if r["pairs"] and r["action"] == "redesignated":
                old = next((t for t in targets if re.sub(r"\(.*", "", t.get("new_section", "")) == r["section"]
                            or t["section"] == r["section"]), None)
                if old is None:
                    continue
                r["action"] = "amended"
                new = re.sub(r"\(.*", "", old.get("new_section", "")) or r["section"]
                code = old.get("new_code", old["code"])
                lead = re.match(r"\([0-9A-Za-z\-]+\)", r["pairs"][0][0])
                if (new, code) != (old["section"], old["code"]):
                    r.update(section=new, code=code, old_section=old["section"], parts=[])
                    gone = make_record(old, [], "redesignated")
                    recs.append(gone)
                if lead and not r["parts"]:
                    r["parts"] = [lead.group(0)]
    missing = [t for t in targets if t["section"] not in used and t.get("new_section") not in {r["section"] for r in recs}]
    for t in missing:
        if t["action"] in ("amended", "added"):
            warnings.append(f"no text found for {t['code']} {t['section']}: " + d.text[:160])
    return recs


# ====================================================================== effective dates

MONTHS = {m: i for i, m in enumerate("january february march april may june july august september october november december".split(), 1)}
DATE = r"(January|February|March|April|May|June|July|August|September|October|November|December) (\d{1,2}), (\d{4})"


def iso(m, g=1):
    return f"{int(m.group(g + 2)):04d}-{MONTHS[m.group(g).lower()]:02d}-{int(m.group(g + 1)):02d}"


def effective_clause(sections):
    """What the act says about when it takes effect."""
    out = {"default": None, "immediate": False, "days91": False, "overrides": {}, "conditional": False, "text": []}
    for num, _, paras in sections:
        text = " ".join(p.a for p in paras)
        if not re.search(r"\btakes? effect\b", text):
            continue
        for sent in re.split(r"(?<=\.) +(?=[A-Z(])", text):
            if not re.search(r"\btakes? effect\b", sent) or len(sent) > 600:
                continue
            about_act = re.search(r"\bthis Act(?: \w+)? takes effect\b|\bthis Act takes effect\b|^(?:\(\w\) )?This Act takes effect\b|, this Act takes effect\b", sent, re.I)
            part = re.search(r"\b(Sections?|Articles?|Parts?) ([0-9A-Z., and]+?) of this Act (?:and [^.]*? )?takes? effect\b", sent)
            when = re.search(r"takes? effect (?:on )?" + DATE, sent)
            if part:
                if when:
                    for n in re.findall(r"\d+[A-Z]?(?:\.\d+[A-Z]?)*", part.group(2)):
                        key = ("A" if part.group(1).startswith("Art") else "") + n
                        out["overrides"][key] = iso(when)
                    out["text"].append(sent)
                continue
            if not about_act:
                continue
            out["text"].append(sent)
            if re.search(r"takes effect only if|takes effect on the date on which the constitutional", sent):
                out["conditional"] = True
            if re.search(r"takes effect immediately", sent):
                out["immediate"] = True
            if re.search(r"91st day after", sent):
                out["days91"] = True
            if when:
                out["default"] = iso(when)
    out["text"] = out["text"][:6]
    return out


# ====================================================================== one bill

def parse_bill(path_str):
    path = pathlib.Path(path_str)
    bill = f"{path.parent.name}/{path.stem}"
    out = {"bill": bill, "session": path.parent.name, "sections": [], "records": [], "warnings": [], "failures": []}
    try:
        paras = bill_paragraphs(path)
        sections, tail = act_sections(paras)
    except Exception as e:  # a bill that breaks the parser is reported, not skipped silently
        out["failures"].append({"section": "", "why": f"exception {type(e).__name__}: {e}"})
        return out
    if not sections:
        out["failures"].append({"section": "", "why": "no SECTION found"})
        return out
    out["effective"] = effective_clause(sections)
    election = None
    if re.match(r"[HS]J", path.stem):
        whole = " ".join(p.a for s in sections for p in s[2])
        m = re.search(r"election to be held (?:on )?" + DATE, whole)
        election = iso(m) if m else None
        out["effective"]["election"] = election
    for num, article, paras in sections:
        entry = {"n": num, "article": article, "kind": "uncodified", "text": "\n".join(p.a for p in paras)}
        out["sections"].append(entry)
        if not paras:
            continue
        # cut the section into directives, each with the text that follows it
        groups, cur, default_code, list_mode = [], None, None, None
        for i, p in enumerate(paras):
            text = p.a
            start = text if i == 0 else text
            if i == 0:
                # "ADOPTION OF TITLES 5, 6, AND 10, GOVERNMENT CODE.  The Government Code is ..."
                start = re.sub(r"^[A-Z0-9 ,;:&'().\-§]{6,}?\. (?=(?:\([a-z]\) )?[A-Z][a-z])", "", text)
            if list_mode is not None and p.plain:
                if re.match(r"^\([0-9a-zA-Z\-]+\) ", text) and not re.match(r"^\([0-9a-zA-Z\-]+\)(?:, \([^)]*\))*(?:,? and|,)? (?:\(|Government|[A-Z][a-z]+ Code)", text):
                    groups.append([None, [], text, list_mode])
                    continue
                last = groups[-1] if groups else None
                if last is not None and last[0] is None and not re.search(r"(?:[.;]|; (?:and|or))$", last[2]) \
                        and not DIRECTIVE_START.match(start):
                    last[2] += " " + text
                    continue
            if p.plain and DIRECTIVE_START.match(start) and VERB.search(start):
                if re.search(r"(?:following|Those parts)\b.*?(?:repealed|redesignated|renumbered|relettered)[^:]*:$", start):
                    m = CODE_RE.search(start)
                    list_mode = (VERB.search(start).group(1), CODE_NAMES[m.group(0)] if m else None)
                    cur = None
                    continue
                list_mode = None
                cur = [start, [], None, None]
                groups.append(cur)
            elif cur is not None and cur[0] is not None:
                cur[1].append(p)
        got, carried = [], None
        # "Chapter 351 ... is renumbered as Chapter 352, and Sections 351.001 ... are renumbered as ..."
        split_groups = []
        for text, body, item, mode in groups:
            whole = item if item is not None else text
            if not body and VERB.search(whole) and re.search(r"\b(?:renumbered|relettered|redesignated)\b", whole):
                clauses = [re.sub(r"^(?:the )?[Ss]ections in the \w+ \w+, ", "", c)
                           for c in re.split(r",? and (?=(?:the )?[Ss]ections? (?:\d|in the ))", whole)]
                if len(clauses) > 1 and all(VERB.search(c) for c in clauses):
                    code = CODE_RE.search(clauses[0])
                    for j, c in enumerate(clauses):
                        c = c[0].upper() + c[1:]
                        split_groups.append((c, [], None, CODE_NAMES[code.group(0)] if j and code else None))
                    continue
                if item is not None:
                    split_groups.append((item, [], None, mode[1]))
                    continue
            split_groups.append((text, body, item, mode))
        for text, body, item, mode in split_groups:
            if item is not None:
                if not re.match(r"^(?:\([0-9a-zA-Z\-]+\) )+(?:(?:the )?(?:Sections?|Subsections?|Subdivisions?|Paragraphs?|Articles?|Chapters?|Subchapters?|Titles?|Subtitles?|Parts?)\b|[Tt]he |\d)", item):
                    continue  # a list of something that is not a provision
                verb, code = mode
                t = re.sub(r"^(?:\([0-9a-zA-Z\-]+\) )+", "", item)
                t = re.sub(r"(?:[;.,]|[;,] (?:and|or))$", "", t)
                text = f"{t} is {verb}."
                d = parse_directive(text, code)
                body = []
            else:
                text = re.sub(r"^(?:\([0-9a-zA-Z\-]+\) )+(?=(?:Sections?|Subsections?|Chapters?|Subchapters?|Articles?)\b)", "", text)
                d = parse_directive(text, None if mode is None or isinstance(mode, tuple) else mode)
            if d is None or (not d.targets and not d.containers and not d.adds_container):
                if d is None or not re.search(r"Acts of the \d+|^The following", text):
                    out["failures"].append({"section": num, "why": "directive not understood", "directive": text[:300]})
                continue
            if body and not d.follows and d.verb in ("repealed", "redesignated"):
                body = []
            warnings = []
            recs = records_for(d, body, warnings)
            out["warnings"] += [{"section": num, "why": w} for w in warnings]
            conditional = bool(re.match(r"^(?:\([0-9a-z\-]+\) )*If\b", d.text))
            for r in recs:
                if conditional:
                    r["conditional"] = True
                r["n"] = num
                r["directive"] = d.text[:400]
            got += recs
        if groups:
            entry["kind"] = "directive"
            out["records"] += got
        else:
            t = entry["text"]
            entry["kind"] = ("effective" if re.search(r"\btakes? effect\b", t) else
                             "transition" if re.search(r"appl(?:y|ies) only|law in effect|continued in effect|validated", t) else
                             "uncodified")
            if i_unparsed(paras):
                out["failures"].append({"section": num, "why": "amending language not recognised", "directive": paras[0].a[:300]})
    return out


def i_unparsed(paras):
    """A section that amends something but whose directive was not recognised."""
    first = paras[0].a if paras else ""
    return bool(paras and paras[0].plain and re.search(
        r"(?:Code|Statutes|Constitution)\b[^.]*\b(?:is|are) (?:amended|repealed)\b", first[:400])
        and re.search(r"^(?:[A-Z][A-Z ,]+\. )?(?:\(\w\) )?(?:Sections?|Articles?|Chapters?|Subchapters?|Titles?|The)\b", first)
        and not re.search(r"\bif\b|\bchange", first[:200]))


# ====================================================================== the statutes

def load_current(root, codes=None):
    cur = collections.defaultdict(list)
    for f in sorted((root / "data" / "derived" / "text").glob("*.jsonl")):
        code = f.stem
        if code not in STATUTE_FILES or (codes is not None and code not in codes):
            continue
        for line in open(f, encoding="utf-8"):
            r = json.loads(line)
            if "label" in r:
                cur[(code, r["label"])].append(r)
    return cur


NOTE = re.compile(r"Acts (\d{4}), (\d+)(?:st|nd|rd|th) Leg\.(?:(?!Acts \d{4},)[^\n;])*")
NOTE_EFF = re.compile(r"eff\.\s+([A-Z][a-z]+)\.?\s+(\d{1,2}),\s+(\d{4})")
NOTE_BILL = re.compile(r"\(([HS])\.([BJ])\.(?:R\.)? (\d+)\)")
NOTE_CHAP = re.compile(r"[Cc]h\. (\d+)")
NOTE_SECS = re.compile(r"Secs?\. ((?:\d+[A-Za-z]?(?:\.\d+[A-Za-z]?)*(?:\([^)]*\))*(?:, )?)+)")


def note_acts(record):
    """The acts a section's source note lists, in order."""
    blob = (record.get("source") or "")
    out = []
    for m in NOTE.finditer(blob):
        a = m.group(0)
        year, leg = int(m.group(1)), int(m.group(2))
        called = re.search(r"Leg\., (\d)(?:st|nd|rd|th) C\.S\.", a)
        session = f"{leg}{called.group(1) if called else 'R'}"
        e = NOTE_EFF.search(a)
        eff = None
        if e:
            mon = {k[:3]: v for k, v in MONTHS.items()}.get(e.group(1)[:3].lower())
            if mon:
                eff = f"{e.group(3)}-{mon:02d}-{int(e.group(2)):02d}"
        b = NOTE_BILL.search(a)
        bill = None
        if b:
            kind = b.group(1) + ("B" if b.group(2) == "B" else "J")
            bill = f"{session}/{kind}{int(b.group(3)):05d}F"
        c = NOTE_CHAP.search(a)
        s = NOTE_SECS.search(a)
        secs = [re.sub(r"\(.*", "", x) for x in s.group(1).split(", ") if x] if s else []
        out.append({"session": session, "year": year, "bill": bill, "chapter": int(c.group(1)) if c else 0,
                    "effective": eff, "secs": secs, "note": a.strip().rstrip(".")})
    return out


# ====================================================================== parse

def write_jsonl(path, rows):
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        for r in rows:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")


def session_key(s):
    m = re.fullmatch(r"(\d\d)([R\d])", s)
    return (int(m.group(1)), 0 if m.group(2) == "R" else int(m.group(2))) if m else (0, 0)


def do_parse(root):
    files = sorted(str(p) for p in (root / "data" / "raw" / "session-laws").glob("*/*.htm"))
    print(f"{len(files)} enrolled bills", flush=True)
    with concurrent.futures.ProcessPoolExecutor(os.cpu_count() or 4) as pool:
        bills = list(pool.map(parse_bill, files, chunksize=20))
    current = load_current(root)
    labels = collections.defaultdict(set)
    for code, lab in current:
        labels[code].add(lab)

    notes = collections.defaultdict(list)          # (bill, code, label) -> note entries
    bill_dates = collections.defaultdict(collections.Counter)
    bill_chapter = {}
    for (code, label), rows in current.items():
        for row in rows:
            for a in note_acts(row):
                if a["bill"]:
                    notes[(a["bill"], code, label)].append(a)
                    if a["effective"]:
                        bill_dates[a["bill"]][a["effective"]] += 1
                    bill_chapter[a["bill"]] = a["chapter"]

    by_code = collections.defaultdict(list)
    disagree = collections.Counter()
    for b in bills:
        eff = b.get("effective") or {}
        for r in b["records"]:
            # Revised Statutes articles live in three of our files
            if r["code"] == "CV" and r["section"] in labels["WL"]:
                r["code"] = "WL"
            if r["code"] == "IN" and r["section"] and r["section"] not in labels["IN"] and r["section"] in labels["I1"]:
                r["code"] = "I1"
            clause = eff.get("overrides", {}).get(r["n"])
            art = re.match(r"ARTICLE ([0-9A-Z]+)", next((s["article"] for s in b["sections"] if s["n"] == r["n"]), "") or "")
            if not clause and art:
                clause = eff.get("overrides", {}).get("A" + art.group(1))
            if not clause:
                if eff.get("election"):
                    clause = eff["election"]
                elif not eff.get("immediate") and not eff.get("days91"):
                    clause = eff.get("default")
            own = notes.get((b["bill"], r["code"], r["section"]), [])
            exact = [a["effective"] for a in own if a["effective"] and r["n"] in a["secs"]]
            loose = [a["effective"] for a in own if a["effective"]]
            if exact:
                date, basis = exact[0], "source note, this act section"
            elif clause:
                date, basis = clause, "act's effective clause"
            elif loose:
                date, basis = loose[0], "source note of this section"
            elif bill_dates.get(b["bill"]):
                date, basis = bill_dates[b["bill"]].most_common(1)[0][0], "source notes of the same act"
            elif eff.get("default"):
                date, basis = eff["default"], "act's fallback date (vote not checked)"
            else:
                date, basis = None, "not stated: immediate or 91st day"
            if clause and exact:
                disagree["agree" if clause == exact[0] else "differ"] += 1
            r["effective"], r["effective_basis"], r["clause_date"] = date, basis, clause
            r["bill"], r["session"] = b["bill"], b["session"]
            r["chapter_no"] = bill_chapter.get(b["bill"], 0)
            by_code[r["code"]].append(r)

    out = root / "data" / "raw" / "session-laws-parsed"
    for sub in ("bills", "by-code"):
        for old in (out / sub).glob("*.jsonl"):
            old.unlink()
    per_session = collections.defaultdict(list)
    for b in bills:
        per_session[b["session"]].append(b)
    for s, rows in per_session.items():
        write_jsonl(out / "bills" / f"{s}.jsonl", rows)
    for code, rows in by_code.items():
        rows.sort(key=lambda r: (natural(r["section"]), r["effective"] or "9", session_key(r["session"]), r["bill"]))
        write_jsonl(out / "by-code" / f"{code}.jsonl", rows)

    # the compact index
    res = root / "results" / "session-laws"
    res.mkdir(parents=True, exist_ok=True)
    buf = io.StringIO()
    w = csv.writer(buf, lineterminator="\n")
    w.writerow(["code", "section", "effective", "bill", "act_section", "action", "after_sha", "after_len", "before_sha", "before_len"])
    for code in sorted(by_code):
        for r in by_code[code]:
            a, bb = version(r, 0), version(r, 1) if r["marked"] or r["action"] != "amended" else ""
            w.writerow([code, r["section"] or r.get("container", ""), r["effective"] or "", r["bill"], r["n"],
                        action_name(r), sha(a), len(a), sha(bb), len(bb)])
    with open(res / "index.csv.gz", "wb") as f, gzip.GzipFile(filename="", mode="wb", fileobj=f, mtime=0) as z:
        z.write(buf.getvalue().encode("utf-8"))

    fails = [dict(f, bill=b["bill"]) for b in bills for f in b["failures"]]
    warns = [dict(f, bill=b["bill"]) for b in bills for f in b["warnings"]]
    summary = {
        "bills": len(bills),
        "bills_with_sections": sum(1 for b in bills if b["sections"]),
        "bills_with_records": sum(1 for b in bills if b["records"]),
        "bills_without_records": sorted(b["bill"] for b in bills if not b["records"])[:60],
        "bills_without_records_count": sum(1 for b in bills if not b["records"]),
        "act_sections": collections.Counter(s["kind"] for b in bills for s in b["sections"]),
        "records": sum(len(v) for v in by_code.values()),
        "records_by_action": collections.Counter(action_name(r) for v in by_code.values() for r in v),
        "records_by_code": {c: len(v) for c, v in sorted(by_code.items())},
        "sections_with_records": len({(c, r["section"]) for c, v in by_code.items() for r in v if r["section"]}),
        "effective_basis": collections.Counter(r["effective_basis"] for v in by_code.values() for r in v),
        "effective_clause_vs_source_note": dict(disagree),
        "parse_failures": {"count": len(fails), "by_reason": collections.Counter(f["why"].split(":")[0] for f in fails),
                           "examples": fails[:40]},
        "parse_warnings": {"count": len(warns), "by_reason": collections.Counter(w["why"].split(":")[0] for w in warns),
                           "examples": warns[:20]},
    }
    write_jsonl(out / "failures.jsonl", fails)
    write_jsonl(out / "warnings.jsonl", warns)
    update_summary(root, {"parse": summary})
    print(f"{summary['records']} records for {summary['sections_with_records']} sections; "
          f"{len(fails)} failures, {len(warns)} warnings", flush=True)


def update_summary(root, part):
    p = root / "results" / "session-laws" / "summary.json"
    data = json.loads(p.read_text()) if p.exists() else {}
    data.update(part)
    p.write_text(json.dumps(data, indent=1, ensure_ascii=False) + "\n")


def natural(s):
    return [(0, int(p), "") if p.isdigit() else (1, 0, p) for p in re.split(r"(\d+)", s) if p]


def action_name(r):
    a = r["action"]
    if a == "amended" and r.get("parts"):
        return "amended-part"
    if a == "repealed" and r.get("parts"):
        return "repealed-part"
    return a


def version(r, side):
    """The text after (0) or before (1) the act, as far as the act prints it."""
    return "\n".join(p[side] for p in r["pairs"] if p[side])


def sha(s):
    return hashlib.sha256(s.encode("utf-8")).hexdigest()[:12] if s else ""


# ====================================================================== comparing text

def norm(s):
    s = s.replace("\u2019", "'").replace("\u2018", "'").replace("\u201c", '"').replace("\u201d", '"')
    s = s.replace("\u2013", "-").replace("\u2014", "-").replace("\u00a0", " ").replace("\u00a7", "Section")
    s = re.sub(r"\s*-\s*-\s*", "--", s)
    s = " ".join(s.split())
    s = re.sub(r" +([,;:.)])", r"\1", s)
    s = re.sub(r"\( +", "(", s)
    s = re.sub(r' +"(?=[\s,.;:)\]]|$)', '"', s)  # '"collision " includes', a line break before the quote
    return s


def letters(s):
    return re.sub(r"[^a-z0-9]", "", s.lower())


HEADING = re.compile(
    r"^((?:Sec|Art|Section|Article)\.? ?\d+[A-Za-z]?(?:[.\-:](?:\d[0-9A-Za-z]*|[A-Za-z](?![A-Za-z])))*\.) ?"
    r"(?:([^a-z]*?\.|(?:(?:[A-Z][A-Za-z'\-]*|and|of|the|to|for|in|or|a|an|on|with|by|from)[,;:]? )*"
    r"(?:[A-Z][A-Za-z'\-]*)\.)(?= |$|\(|[A-Z][a-z]))?")


def split_head(paras):
    """Paragraphs with the "Sec. X. HEADING." set apart from "(a) ..."."""
    if not paras:
        return "", []
    m = HEADING.match(paras[0])
    if not m:
        return "", list(paras)
    rest = paras[0][m.end():].strip()
    return paras[0][: m.end()].strip(), ([rest] if rest else []) + list(paras[1:])


def current_paras(record):
    """The paragraphs of a section as the statutes print it now."""
    ps = [norm(p) for p in record["text"].split("\n") if p.strip()]
    if record.get("file", "").startswith("CN"):
        while ps and re.match(r"^(?:\(|†)", ps[-1]) and re.search(r"\b(?:\d{4}|measure)\b", ps[-1]):
            ps.pop()
        ps = [p for i, p in enumerate(ps) if not (i == 0 and len(ps) > 1 and ps[1].startswith("Sec."))]
    return ps


def compare(rec, currents):
    """How the text an act left compares with the section as it now stands."""
    after = [norm(p[0]) for p in rec["pairs"] if p[0]]
    if not after:
        return "no text"
    _, body = split_head(after)
    partial = bool(rec.get("parts") or rec.get("inner"))
    best = None
    for row in currents:
        cur = current_paras(row)
        _, cbody = split_head(cur)
        joined, cj = " ".join(body), " ".join(cbody)
        whole = " ".join(cur)
        if not partial and joined == cj:
            return "exact" if " ".join(after) == whole else "exact but heading"
        if partial and body and all(p in whole for p in body):
            return "exact"
        if not body and " ".join(after) in whole:
            return "exact"
        ratio_text = None
        if letters(joined) == letters(cj) or (partial and all(letters(p) in letters(whole) for p in body)):
            r = "punctuation or case only"
        elif all(re.sub(r"^(?:\([0-9A-Za-z\-]+\) )+", "", p) in whole for p in body) and body:
            r = "relettered or renumbered paragraphs" if partial else (
                "parsed text is only part of the current text" if len(joined) < 0.98 * len(cj) else "relettered or renumbered paragraphs")
        else:
            # similarity of the paragraphs that differ to the nearest current paragraph
            miss = [p for p in body if p not in whole]
            sims = []
            sets = [set(c.split()) for c in cbody]
            for p in miss:
                words = p.split()
                if not cbody:
                    sims.append(0.0)
                    continue
                # the current paragraph sharing the most words, compared word by word
                ws = set(words)
                i = max(range(len(cbody)), key=lambda k: len(ws & sets[k]) / (len(ws | sets[k]) or 1))
                sims.append(difflib.SequenceMatcher(None, words, cbody[i].split(), autojunk=False).ratio())
            worst = min(sims) if sims else 1.0
            found = 1 - len(miss) / max(1, len(body))
            r = ("small wording difference" if worst >= 0.9 else
                 "some paragraphs differ" if found >= 0.5 else "text differs")
            ratio_text = worst
        rank = ["punctuation or case only", "relettered or renumbered paragraphs", "small wording difference",
                "parsed text is only part of the current text", "some paragraphs differ", "text differs"].index(r)
        if best is None or rank < best[0]:
            best = (rank, r)
    return best[1]


EXACT = ("exact", "exact but heading")


def load_records(root, code):
    p = root / "data" / "raw" / "session-laws-parsed" / "by-code" / f"{code}.jsonl"
    if not p.exists():
        return {}
    out = collections.defaultdict(list)
    for line in open(p, encoding="utf-8"):
        r = json.loads(line)
        out[r["section"] or r.get("container", "")].append(r)
    return out


def order_key(r):
    return (r["effective"] or f"{2025 - 2 * (89 - session_key(r['session'])[0])}-09-01", session_key(r["session"]),
            r.get("chapter_no", 0), r["bill"], numkey(r["n"]))


# "Redesignated from Government Code, Section 418.054 by ...": the section had another number
EARLIER = re.compile(r"(?:Renumbered|Redesignated|Transferred)[^.]*? from [^.]*?\b(?:Code, )?Sec(?:tion|\.) (\d+[A-Z]?\.\d+[0-9A-Za-z]*)")


def records_of(recs, code, section, rows, acts):
    """The parsed records of a section, with those made under its earlier numbers by
    bills its source note names."""
    out = list(recs.get(section, []))
    named = {a["bill"] for a in acts if a["bill"]}
    have = {r["bill"] for r in out}
    for row in rows:
        for old in EARLIER.findall(row.get("source") or ""):
            if old != section:
                out += [r for r in recs.get(old, []) if r["bill"] in named - have]
    return out


def do_check(root):
    current = load_current(root)
    codes = sorted({c for c, _ in current} & {p.stem for p in (root / "data/raw/session-laws-parsed/by-code").glob("*.jsonl")})
    on_disk = {f"{p.parent.name}/{p.stem}" for p in (root / "data/raw/session-laws").glob("*/*.htm")}
    results, counts = [], collections.Counter()
    by_code_counts = collections.defaultdict(collections.Counter)
    note_links, note_found, note_missing = 0, 0, []
    chain = collections.Counter()
    chain_examples = []
    for code in codes:
        recs = load_records(root, code)
        for label, rows in sorted(current.items()):
            if label[0] != code:
                continue
            sec = label[1]
            acts = [a for row in rows for a in note_acts(row)]
            # text that applies only "if this Act does not receive a two-thirds vote" etc. is not compared
            mine = sorted((r for r in records_of(recs, code, sec, rows, acts) if not r.get("conditional")), key=order_key)
            # recall: every act the note names, with a bill on disk, should have a record here
            have = {r["bill"] for r in mine}
            if "." in sec and code != "CN":
                have |= {r["bill"] for r in recs.get(f"chapter {sec.split('.')[0]}", [])}
            seen = set()
            for a in acts:
                if not a["bill"] or a["bill"] not in on_disk or a["bill"] in seen:
                    continue
                seen.add(a["bill"])
                note_links += 1
                if a["bill"] in have:
                    note_found += 1
                else:
                    note_missing.append({"code": code, "section": sec, "bill": a["bill"], "note": a["note"]})
            # consecutive whole-section versions: what one act left is what the next says it found
            whole = [r for r in mine if r["pairs"] and not r.get("parts") and not r.get("inner") and r["action"] in ("amended", "added")]
            for x, y in zip(whole, whole[1:]):
                if not y["marked"] or y["action"] != "amended" or x["session"] == y["session"]:
                    continue
                lo, hi = order_key(x)[0], order_key(y)[0]
                if any(a["effective"] and lo < a["effective"] < hi for a in acts) or any(lo < order_key(z)[0] < hi for z in mine):
                    continue
                a_ = split_head([norm(p[0]) for p in x["pairs"] if p[0]])[1]
                b_ = split_head([norm(p[1]) for p in y["pairs"] if p[1]])[1]
                k = ("identical" if " ".join(a_) == " ".join(b_) else
                     "punctuation or case only" if letters(" ".join(a_)) == letters(" ".join(b_)) else "different")
                chain[k] += 1
                if k == "different" and len(chain_examples) < 25:
                    chain_examples.append({"code": code, "section": sec, "after": x["bill"], "before": y["bill"]})

            textual = [r for r in mine if r["action"] in ("amended", "added") and r["pairs"]]
            if not textual:
                continue
            newest = textual[-1]
            last = mine[-1]
            status = compare(newest, rows)
            if status not in EXACT:
                future = newest["effective"] and newest["effective"] > CURRENT_AS_OF
                same_session = [r for r in textual if r["session"] == newest["session"] and r["bill"] != newest["bill"]]
                later_note = [a for a in acts if a["bill"] != newest["bill"] and (a["effective"] or f"{a['year']}-09-01") > (newest["effective"] or "")]
                same_note = [a for a in acts if a["session"] == newest["session"] and a["bill"] != newest["bill"]]
                alternative = any(r.get("conditional") and r["bill"] == newest["bill"] and r["pairs"] and compare(r, rows) in EXACT
                                  for r in recs.get(sec, []))
                if alternative:
                    cause = "the act's conditional alternative (no two-thirds vote) is what the statute prints"
                elif future:
                    cause = "not yet in effect"
                elif last is not newest and last["action"] == "repealed":
                    cause = "repealed or partly repealed by a later act"
                elif later_note and any(a["bill"] in on_disk for a in later_note):
                    cause = "later act named in the source note has no parsed text for this section (parser miss)"
                elif later_note:
                    cause = "later amendment by an act not on disk"
                elif any(compare(r, rows) in EXACT for r in same_session):
                    cause = "another act of the same session prevails"
                elif same_session or same_note:
                    cause = "two or more acts of one session"
                elif newest["action"] == "amended" and not any(a["bill"] == newest["bill"] for a in acts):
                    cause = "source note does not name this act (mistargeted, or a later rewrite without a note)"
                else:
                    cause = "unexplained"
                results.append({"code": code, "section": sec, "bill": newest["bill"], "act_section": newest["n"],
                                "effective": newest["effective"], "status": status, "cause": cause})
                status = status + " / " + cause
            counts[status] += 1
            by_code_counts[code]["compared"] += 1
            by_code_counts[code]["exact"] += status in EXACT

    compared = sum(counts.values())
    exact = sum(counts[s] for s in EXACT)
    near = exact + sum(v for k, v in counts.items() if k.split(" / ")[0] == "punctuation or case only")
    statuses, causes = collections.Counter(), collections.Counter()
    for r in results:
        statuses[r["status"]] += 1
        causes[r["cause"]] += 1
    summary = {
        "current_as_of": CURRENT_AS_OF,
        "sections_compared": compared,
        "exact": exact,
        "exact_share": round(exact / compared, 4) if compared else 0,
        "exact_or_punctuation": near,
        "exact_or_punctuation_share": round(near / compared, 4) if compared else 0,
        "mismatch_by_difference": statuses,
        "mismatch_by_cause": causes,
        "by_code": {c: dict(v) for c, v in sorted(by_code_counts.items())},
        "source_note_recall": {"act_section_pairs_named_by_notes_with_bill_on_disk": note_links, "with_a_parsed_record": note_found,
                               "share": round(note_found / note_links, 4) if note_links else 0,
                               "missing_examples": note_missing[:40]},
        "consecutive_versions": {"what_one_act_left_vs_what_the_next_struck_from": chain, "different_examples": chain_examples},
    }
    write_jsonl(root / "data/raw/session-laws-parsed/check.jsonl", results)
    write_jsonl(root / "data/raw/session-laws-parsed/note-misses.jsonl", note_missing)
    update_summary(root, {"compared_with_current_text": summary, "compared_with_section_amendments_csv": gaps(root, codes)})
    print(f"compared {compared} sections: {exact} exact ({summary['exact_share']:.1%}), "
          f"{near} exact or punctuation only; source-note recall {summary['source_note_recall']['share']:.1%}")


def gaps(root, codes):
    """results/section-amendments.csv against the parsed records."""
    have = set()
    for code in codes:
        for sec, rows in load_records(root, code).items():
            for r in rows:
                have.add((code, sec, r["session"].rstrip("R"), r["bill"].split("/")[1]))
    parsed_bills = {(p.parent.name, p.stem) for p in (root / "data/raw/session-laws").glob("*/*.htm")}
    by_year = collections.defaultdict(set)
    for s, b in parsed_bills:
        by_year[b].add(s)
    c = collections.Counter()
    examples = []
    named = set()
    path = root / "results" / "section-amendments.csv"
    for row in csv.DictReader(open(path)):
        c["rows"] += 1
        if not row["bill"]:
            c["no bill number in the source note"] += 1
            continue
        m = re.match(r"([HS])\.([BJ])\.(?:R\.)? (\d+)", row["bill"])
        if not m:
            c["bill number not understood"] += 1
            continue
        name = f"{m.group(1)}{m.group(2)}{int(m.group(3)):05d}F"
        leg = (int(row["effective"][:4]) - 1847) // 2
        # an act passed in an odd year can take effect in a later one
        sessions = [s for s in by_year.get(name, ()) if 0 <= leg - session_key(s)[0] <= 2]
        if not sessions:
            c["bill not on disk"] += 1
            continue
        hit = [s for s in sessions if (row["code"], row["section"], s.rstrip("R"), name) in have]
        if hit:
            c["matched by a parsed record"] += 1
        else:
            c["bill on disk, no record for this section"] += 1
            if len(examples) < 30:
                examples.append({k: row[k] for k in ("code", "section", "effective", "bill")})
        named.add((row["code"], row["section"], name))
    extra = [(a, b, d) for a, b, _, d in have if (a, b, d) not in named]
    c["parsed (section, bill) pairs that no row of the csv names"] = len(set(extra))
    return {"counts": c, "missing_examples": examples,
            "note": "the csv lists only sections now in force, and source notes name a bill only for recent sessions"}


# ====================================================================== text in force on a date

INNER_SEC = re.compile(r"^Sec\. ?\d+[A-Z]?\. (?=\()")


def undo(working, rec):
    """The paragraphs as they were before `rec`, or None if `working` does not hold what it left."""
    pairs = [[norm(a), norm(b)] for a, b in rec["pairs"]]
    # set the headings apart on both sides
    split = []
    # "Sec. 9." of an article is a paragraph of it, not its heading
    inner = rec.get("inner") or any(x.startswith("Sec.") for x in rec.get("parts") or [])
    for a, b in pairs:
        if inner:
            split.append([a, b, False])
            continue
        ha, ra = split_head([a]) if a else ("", [])
        hb, rb = split_head([b]) if b else ("", [])
        if ha or hb:
            split.append([ha, hb, True])
            if ra or rb:
                split.append([ra[0] if ra else "", rb[0] if rb else "", False])
        else:
            split.append([a, b, False])
    head, body = split_head(working)
    body = list(body)
    pos, last, deletions, edits = 0, None, [], []
    for a, b, is_head in split:
        if is_head:
            if a and b and a != b:
                if letters(a) not in letters(head):
                    return None
                head = b
            continue
        if not a:
            if b:
                deletions.append((last, b))
            continue
        # an act amending "(a)" of a section inside an article does not reprint its "Sec. 4."
        plain = [INNER_SEC.sub("", x) for x in body] if inner and a.startswith("(") and not INNER_SEC.match(a) else body
        idx = next((i for i in range(pos, len(body)) if plain[i] == a), None)
        if idx is None:
            idx = next((i for i in range(len(body)) if letters(plain[i]) == letters(a)), None)
        if idx is not None and plain[idx] != body[idx] and b:
            b = body[idx][: len(body[idx]) - len(plain[idx])] + b
        if idx is None:
            # a paragraph the act only quotes may since have been merged with another bill's
            # words; one it changed has to be there
            if a == b:
                continue
            return None
        edits.append((idx, b))
        pos, last = idx + 1, idx
    replace = dict(edits)
    after_map = collections.defaultdict(list)
    for at, b in deletions:
        after_map[at if at is not None else (min(replace) - 1 if replace else len(body) - 1)].append(b)
    out = list(after_map.get(-1, []))
    for i, p in enumerate(body):
        v = replace.get(i, p)
        if v:
            out.append(v)
        out += after_map.get(i, [])
    if head and out and not HEADING.match(out[0]):
        out[0] = head + " " + out[0]
    elif head and not out:
        out = [head]
    return out


def full(rec):
    """The act prints the whole section."""
    return bool(rec["pairs"]) and not rec.get("parts") and not rec.get("inner") and not rec.get("ambiguous")


def text_on(root, code, section, day, cache=None):
    """The text of `section` of `code` in force on `day` (ISO), or why it cannot be given.

    Returns {"status": "text" | "not in force" | "unavailable", "text", "basis", "notes"}.
    "In force" is by effective date; an act's transition section may keep older
    text for conduct before it, and the first of the next later act's is quoted
    in "notes" (cut at 400 characters)."""
    cache = {} if cache is None else cache
    if code not in cache:
        cache[code] = (load_records(root, code), load_current(root, {code}))
    recs, current = cache[code]
    rows = current.get((code, section), [])
    every = records_of(recs, code, section, rows, [a for row in rows for a in note_acts(row)])
    mine = sorted((r for r in every if not r.get("conditional")), key=order_key)
    chapter = section.split(".")[0]
    repeals = [r for r in recs.get(f"chapter {chapter}", []) if r["action"] == "repealed"] if "." in section and code != "CN" else []

    # every act known to have touched the section: the source note's, and those parsed
    events = {}
    for row in rows:
        for a in note_acts(row):
            key = a["bill"] or f"{a['session']} ch. {a['chapter']}"
            eff = a["effective"] or f"{a['year']}-09-01"
            events.setdefault((key, eff), {"bill": a["bill"], "name": key, "effective": eff, "note": a["note"],
                                           "session": a["session"], "chapter": a["chapter"], "recs": []})
    relevant = mine + (repeals if not rows else [])
    for r in relevant:
        eff = order_key(r)[0]
        key = next((k for k in events if k[0] == r["bill"] and k[1] == eff), None)
        if key is None:
            # older notes give a chapter, not a bill: a note lists every act, so when it lists one act
            # of that session and date and one parsed act has them, the two are the same act
            listed = [k for k, e in events.items() if not e["bill"] and k[1] == eff and e["session"] == r["session"]]
            parsed = {x["bill"] for x in relevant if x["session"] == r["session"] and order_key(x)[0] == eff}
            named = {e["bill"] for e in events.values() if e["bill"]}
            if len(listed) == 1 and len(parsed - named) == 1:
                e = events.pop(listed[0])
                e.update(bill=r["bill"], name=r["bill"])
                key = (r["bill"], eff)
                events[key] = e
        if key is None:
            key = (r["bill"], eff)
            events[key] = {"bill": r["bill"], "name": r["bill"], "effective": eff, "note": "",
                           "session": r["session"], "chapter": r.get("chapter_no", 0), "recs": []}
        events[key]["recs"].append(r)
    if not events and not rows:
        return {"status": "unavailable", "basis": "no section of that number, and no parsed act names it", "text": "", "notes": []}
    ordered = sorted(events.values(), key=lambda e: (e["effective"], session_key(e["session"]), e["chapter"], e["name"]))
    before = [e for e in ordered if e["effective"] <= day]
    after = [e for e in ordered if e["effective"] > day]
    notes = []
    for e in after[:3]:
        notes.append(f"changed later: {e['name']}, effective {e['effective']}")
    if after and after[0]["recs"]:
        # the next transition provision after the amending SECTION, in the same article of the act
        by = after[0]["recs"][0]
        article = lambda n: n.rsplit(".", 1)[0] if "." in n else ""
        said = [(n, t) for n, t in transition_of(root, by["bill"], cache.setdefault("transitions", {}))
                if article(n) == article(by["n"]) and natural(n) > natural(by["n"])]
        if said:
            n, words = said[0]
            words = " ".join(words.split())
            notes.append(f"transition, SECTION {n} of {by['bill']}: {words[:400]}" + (" …" if len(words) > 400 else ""))

    def cite(e):
        return f"{e['name']} (eff. {e['effective']}" + (f", SECTION {e['recs'][0]['n']}" if e["recs"] else "") + ")"

    def give(text, basis):
        return {"status": "text", "text": "\n".join(text), "basis": basis, "notes": notes}

    def absent(basis):
        return {"status": "not in force", "text": "", "basis": basis, "notes": notes}

    # was it there yet, or already gone?
    first_add = next((e for e in ordered if any(r["action"] == "added" and not r.get("parts") for r in e["recs"])), None)
    if first_add is not None and day < first_add["effective"] and first_add is ordered[0]:
        moved = any(EARLIER.search(row.get("source") or "") for row in rows)
        unmarked = any(r["action"] == "added" and not r["marked"] for r in first_add["recs"])
        if moved or unmarked:
            # a recodification or a renumbering: the rule may be far older than the number
            return {"status": "unavailable", "text": "", "notes": notes, "basis":
                    f"{cite(first_add)} enacted it under this number; before that day the rule, if there was one, "
                    "stood under another number or law (see the section's source note)"}
        return absent(f"added by {cite(first_add)}")
    if before:
        gone = before[-1]
        if gone["recs"] and all(r["action"] == "repealed" and not r.get("parts") for r in gone["recs"]) and not rows:
            return absent(f"repealed by {cite(gone)}")

    if day > CURRENT_AS_OF:
        notes.append(f"the statutes on disk are current through {CURRENT_AS_OF}")

    # 1. walk back from the current text, checking every step against what the act prints
    stop = ""
    if len(rows) == 1:
        working = current_paras(rows[0])
        pending = [e for e in after if e["effective"] <= CURRENT_AS_OF]
        if not pending:
            last = cite(before[-1]) if before else "enactment"
            return give(working, f"current text; no act since {last}")
        undone, changed, gaps_ = [], set(), []
        while pending:
            same = [e for e in pending if e["effective"] == pending[-1]["effective"]]
            progressed = False
            for e in reversed(same):
                r_ = [r for r in e["recs"]]
                if not r_:
                    continue
                trial, ok = working, True
                for r in reversed(r_):
                    if r["action"] == "added" and not r.get("parts"):
                        trial = []
                    elif r["action"] == "heading":
                        trial = undo(trial, r)
                    elif r["action"] == "amended" and (r["marked"] or r.get("parts")) and r["pairs"]:
                        if full(r):
                            a_ = " ".join(split_head([norm(p[0]) for p in r["pairs"] if p[0]])[1])
                            if letters(a_) != letters(" ".join(split_head(trial)[1])):
                                trial = undo(trial, r)  # merged with another bill: undo what it changed
                            else:
                                trial = [norm(p[1]) for p in r["pairs"] if p[1]]
                        else:
                            trial = undo(trial, r)
                    elif r["action"] == "redesignated" and not r["pairs"]:
                        pass
                    elif r["action"] == "repealed" and r.get("parts"):
                        # a repealing act does not print what it repeals: leave the place marked
                        for part in r["parts"]:
                            at = [i for i, x in enumerate(trial) if x.startswith(part + " Repealed by")]
                            if not at:
                                ok = False
                                break
                            trial = trial[:at[0]] + [f"{part} [former text not printed: repealed by {e['name']}]"] + trial[at[0] + 1:]
                            gaps_.append(part)
                        if not ok:
                            break
                    else:
                        ok = False
                        break
                    parts = {(r["session"], r.get("inner") or "", x) for x in r.get("parts") or []}
                    if trial is None and parts and parts <= changed:
                        trial = working  # superseded by another act of the session, already undone
                    if trial is None:
                        ok = False
                        break
                if ok:
                    changed |= {(r["session"], r.get("inner") or "", x) for r in r_ for x in r.get("parts") or []}
                    working = trial
                    pending.remove(e)
                    undone.append(e)
                    progressed = True
                    break
            if not progressed:
                e = same[-1]
                why = ("not on disk or not parsed for this section" if not e["recs"] else
                       "its text does not match the version after it (a repeal, an unmarked rewrite, or another act in between)")
                stop = f"{cite(e)}: {why}"
                break
        if not pending:
            if not working:
                return absent(f"added by {cite(undone[-1])}")
            # the result must still hold what the last act before the day put in
            last = before[-1] if before else None
            held = letters(" ".join(working))
            lost = [r for r in (last["recs"] if last else []) if r["marked"] and r["action"] in ("amended", "added")
                    and any(a and a != b and letters(split_head([norm(a)])[1][0] if split_head([norm(a)])[1] else "") not in held
                            for a, b in r["pairs"])]
            warn = ""
            if lost:
                if any(e["session"] == last["session"] for e in undone) and full(lost[0]):
                    return give([p[0] for p in lost[0]["pairs"] if p[0]],
                                f"the text as {cite(last)} left it; a later act of the same session was written on the older "
                                "text, so it cannot be walked back over")
                warn = f"; WARNING: it lacks words that {cite(last)} put in, so check it against the bills"
            left = f"; INCOMPLETE: the former text of {', '.join(gaps_)}, since repealed, is left out" if gaps_ else ""
            return give(working, "current text with " + ", ".join(cite(e) for e in undone) + " undone; each step matched the text" + left + warn)
    elif len(rows) > 1:
        stop = "the statutes print more than one version of this section"
    elif not rows:
        stop = "the section is not in the current statutes"

    # 2. what the first later act found
    if after:
        e = after[0]
        same = [x for x in after if x["effective"] == e["effective"]]
        r = next((r for r in e["recs"] if r["action"] == "amended" and r["marked"] and full(r)), None)
        if r is not None and len(same) == 1:
            old = [p[1] for p in r["pairs"] if p[1]]
            if old:
                return give(old, f"the text struck and kept by {cite(e)}, the first change after {day}; "
                                 "not checked against later versions" + (f" ({stop})" if stop else ""))
    # 3. what the last earlier act left
    if before:
        e = before[-1]
        same = [x for x in before if x["effective"] == e["effective"]]
        r = next((r for r in e["recs"] if r["action"] in ("amended", "added") and full(r)), None)
        if r is not None and len(same) == 1:
            return give([p[0] for p in r["pairs"] if p[0]],
                        f"the text as {cite(e)} left it, the last change before {day}; not checked against later versions"
                        + (f" ({stop})" if stop else ""))
    return {"status": "unavailable", "text": "", "basis": stop or "no act on disk prints the whole section as it then stood",
            "notes": notes}


def transition_of(root, bill, cache):
    """The SECTIONs of `bill` that say which conduct or proceedings it reaches."""
    session = bill.split("/")[0]
    if session not in cache:
        cache[session] = {}
        p = root / "data/raw/session-laws-parsed/bills" / f"{session}.jsonl"
        if p.exists():
            with open(p, encoding="utf-8") as f:
                for line in f:
                    b = json.loads(line)
                    cache[session][b["bill"]] = [(x["n"], x["text"]) for x in b["sections"] if x["kind"] == "transition"]
    return cache[session].get(bill, [])


# ====================================================================== commands

def main(argv):
    if not argv:
        sys.exit(__doc__)
    root = pathlib.Path(argv[0]).resolve()
    cmd = argv[1] if len(argv) > 1 else "all"
    if cmd in ("all", "parse"):
        do_parse(root)
    if cmd in ("all", "check"):
        do_check(root)
    if cmd == "text":
        if len(argv) != 5 or not re.fullmatch(r"\d{4}-\d\d-\d\d", argv[4]):
            sys.exit("text: CODE SECTION YYYY-MM-DD")
        r = text_on(root, argv[2].upper(), argv[3], argv[4])
        print(f"{argv[2].upper()} {argv[3]} on {argv[4]}: {r['status']} — {r['basis']}")
        for n in r["notes"]:
            print(f"  ({n})")
        if r["text"]:
            print()
            print(r["text"])
    if cmd == "bill":
        b = parse_bill(str(root / "data/raw/session-laws" / (argv[2] + ".htm")))
        print(json.dumps({k: b.get(k) for k in ("bill", "effective", "failures", "warnings")}, indent=1))
        for r in b["records"]:
            print(f"\n== SECTION {r['n']}: {r['code']} {r['section'] or r.get('container')} {action_name(r)} "
                  f"{r['parts']} {r['inner']}")
            for a, bb in r["pairs"]:
                if a == bb:
                    print("   = " + a)
                else:
                    if bb:
                        print("   - " + bb)
                    if a:
                        print("   + " + a)
    if cmd not in ("all", "parse", "check", "text", "bill"):
        sys.exit(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
