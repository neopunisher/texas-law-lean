#!/usr/bin/env python3
"""Generate the Lean data for the City of Houston Charter and Code of Ordinances.

Reads   data/derived/houston/code.txt   (tools/houston_text.py: the Municode PDF in reading order)
        TxLaw/Gen/<CODE>.lean            (the state corpus, to place citations of state law)
Writes  TxLaw/Houston/Gen.lean           the Charter and Chapters 1-47 as Lean values
        TxLaw/Houston/Check.lean         citations, outline ranges, and the theorems about them
        results/houston/*.csv, results/houston/counts.json

    python3 -I tools/houston.py <project root>

The source is the printed looseleaf edition, so everything here is read off
print: headings by their shape at the start of a line, citations by pattern.
The CSVs are candidates to read against the text, not verdicts. What the
kernel proves is stated in TxLaw/Houston/Model.lean.
"""
import collections
import csv
import json
import pathlib
import re
import sys

ROMAN = {"I": 1, "V": 5, "X": 10, "L": 50, "C": 100}

STATE_CODES = {
    "Agriculture Code": "AG", "Agricultural Code": "AG", "Alcoholic Beverage Code": "AL",
    "Business & Commerce Code": "BC", "Business and Commerce Code": "BC",
    "Business Organizations Code": "BO", "Civil Practice and Remedies Code": "CP",
    "Civil Practice & Remedies Code": "CP", "Code of Criminal Procedure": "CR",
    "Education Code": "ED", "Election Code": "EL", "Estates Code": "ES", "Family Code": "FA",
    "Finance Code": "FI", "Government Code": "GV", "Health and Safety Code": "HS",
    "Health & Safety Code": "HS", "Human Resources Code": "HR", "Insurance Code": "IN",
    "Labor Code": "LA", "Local Government Code": "LG", "Natural Resources Code": "NR",
    "Occupations Code": "OC", "Parks and Wildlife Code": "PW", "Parks & Wildlife Code": "PW",
    "Penal Code": "PE", "Property Code": "PR", "Special District Local Laws Code": "SD",
    "Tax Code": "TX", "Transportation Code": "TN", "Utilities Code": "UT", "Water Code": "WA",
}
NAME_RE = "|".join(re.escape(n) for n in sorted(STATE_CODES, key=len, reverse=True))

# ---------------------------------------------------------------- reading the print

PAGE = re.compile(r"^@@page (\d+)$")
CHAPTER = re.compile(r"^Chapter (\d+)$")
ARTICLE = re.compile(r"^ARTICLE ([IVXL]+(?:-?[A-Za-z])?)\.\s*(.*)$")
DIVISION = re.compile(r"^DIVISION (\d+[A-Z]?)\.\s*(.*)$")
SUBDIV = re.compile(r"^(?:SUBDIVISION|Subdivision) ([IVX]+|[A-Z]|\d+)\.\s*(.*)$")
LABEL = r"(\d{1,2})-(\d{1,4})(?:\.(\d{1,3}))?"
SEC = re.compile(r"^Secs?\. " + LABEL + r"(?:\.(?=\s|$)|(?=\s))\s*(.*)$")
SECS = re.compile(r"^Secs?\. " + LABEL + r"\s*(?:—|–|, | through |-)\s*" + LABEL + r"(?:\.(?=\s|$)|(?=\s))\s*(.*)$")
BARE = re.compile(r"^Secs?\. " + LABEL + r"(?:\s*(?:—|–|,)\s*" + LABEL + r")?\.?$")
LISTED_PART = re.compile(r"^(Article|Art\.|Division|Div\.|Subdivision|Subdiv\.) ([IVXL]+(?:-?[A-Za-z])?|\d+[A-Z]?)\.?(?:\s|$)")
PARA = re.compile(r"^\((\d{1,3}|[a-z]{1,2}|[A-Z]{1,2})\)\s")
NOTE = re.compile(r"^(?:\*|†|‡|Editor[’']s note|Cross reference|Charter reference|State law reference|Note—)")
CH_SEC = re.compile(r"^(?:Section\.?|SECTION|Sec\.|SEC\.) (\d{1,2}(?:-?[A-Za-z])?)(?: \d)?\s?\.\s+(?=[A-Z\[])(.*)$")


def read_lines(path):
    """[(page, text)] with page markers removed and words split at line ends rejoined."""
    out, page = [], 0
    for raw in path.read_text(encoding="utf-8").splitlines():
        m = PAGE.match(raw)
        if m:
            page = int(m.group(1))
            continue
        out.append((page, raw.strip()))
    return out


def flatten(lines):
    """Join printed lines into running text, undoing end-of-line hyphenation."""
    text = ""
    for line in lines:
        if not text:
            text = line
        elif re.search(r"\d-$", text) and line[:1].isdigit():
            text += line  # "§§ 28-" / "211": a label split at its own hyphen
        elif re.search(r"[a-z]-$", text) and line[:1].islower():
            text = text[:-1] + line
        else:
            text += " " + line
    return text


def rank(n, sub):
    return int(n) * 1000 + (int(sub) if sub else 0)


def label(c, n, sub):
    return f"{int(c)}-{int(n)}" + (f".{int(sub)}" if sub else "")


def heading_of(first, rest):
    """A heading may wrap; take following lines until it ends with a period."""
    h, used = first, 0
    while not h.rstrip().endswith((".", ".]", ")")) and used < 3 and used < len(rest):
        nxt = rest[used][1]
        if any(r.match(nxt) for r in (SEC, ARTICLE, DIVISION, SUBDIV, PARA, CH_SEC, LISTED_PART)):
            break
        h = flatten([h, nxt])
        used += 1
    return h.strip(), used


def roman(s):
    total = 0
    for a, b in zip(s, s[1:] + " "):
        v = ROMAN[a]
        total += -v if ROMAN.get(b, 0) > v else v
    return total


def norm_art(s):
    """Charter article ids as printed (IVa, V-a, VII-b) to one form."""
    s = s.replace("-", "")
    m = re.match(r"([IVXL]+)([a-zA-Z]?)$", s)
    return m.group(1) + m.group(2).lower() if m else s


def norm_csec(s):
    """Charter section ids (2-a, 5-A, 7a) to one form."""
    return s.replace("-", "").lower()


def key_of(s):
    k = 0
    for b in s.upper().encode():
        k = k * 256 + b
    return k


# ---------------------------------------------------------------- the code body

def part_key(kind, path, pid):
    """Division numbers restart in each article: key a part by its whole path."""
    art, div = path.get("article"), path.get("division")
    if kind == "article":
        return ("article", pid)
    if kind == "division":
        return ("division", art, pid)
    return ("subdivision", art, div, pid)


def step_path(path, kind, pid):
    path[kind] = pid
    if kind == "article":
        path.pop("division", None)
        path.pop("subdivision", None)
    elif kind == "division":
        path.pop("subdivision", None)


KINDS = {"A": "article", "D": "division", "S": "subdivision"}


def parse_outline(lines):
    """The analysis at the head of a chapter: {part key: (lo rank, hi rank)}.

    Two forms are printed. The older gives each part a range ("Art. II. Adult
    Arcades, §§ 28-81—28-120"); the newer lists every section under its part,
    and the range is taken from the first and last section listed."""
    text = flatten([t for _, t in lines])
    out, path = {}, {}
    pat = re.compile(
        r"(Art(?:icle|\.)|Div(?:ision|\.)|Subdiv\.)\s+([IVXL]+(?:-?[A-Za-z])?|\d+[A-Z]?)\.\s+"
        r"((?:(?!Sec\.|Secs\.|Art(?:icle|\.)\s|Div(?:ision|\.)\s|Subdiv)[^§]){0,160}?),?\s+§§?\s*" + LABEL + r"(?:\s*(?:—|–|,)\s*" + LABEL + r")?"
    )
    for m in pat.finditer(text):
        kind = KINDS[m.group(1)[0]]
        lo = rank(m.group(5), m.group(6))
        hi = rank(m.group(8), m.group(9)) if m.group(8) else lo
        after = text[m.end(): m.end() + 8]
        if re.match(r"^-\d|^\s*(?:—|–)\s*\d+(?!\d*-)", after):
            # "§§ 9-351—9-9-400", "§§ 2-501—520": the printed range is malformed
            out[part_key(kind, path, m.group(2))] = ("misprint", m.group(0) + after.split(",")[0].split(" ")[0])
        else:
            out[part_key(kind, path, m.group(2))] = (lo, hi)
        step_path(path, kind, m.group(2))
    listed = collections.defaultdict(list)
    path = {}
    for _, t in lines:
        m = LISTED_PART.match(t)
        if m:
            step_path(path, KINDS[m.group(1)[0]], m.group(2))
            continue
        add_listed(listed, path, t)
    for k, ranks in listed.items():
        out.setdefault(k, (min(ranks), max(ranks)))
    return out


def add_listed(listed, path, t):
    m = SECS.match(t) or SEC.match(t)
    if not m:
        return False
    g = m.groups()
    lo = rank(g[1], g[2])
    hi = rank(g[4], g[5]) if len(g) > 6 else lo
    p = {}
    for kind in ("article", "division", "subdivision"):
        if kind in path:
            listed[part_key(kind, p, path[kind])] += [lo, hi]
            p[kind] = path[kind]
    return True


def parse_code(lines, anomalies):
    """Chapters 1-47 from the printed body."""
    chapters, i, expected = [], 0, 1
    starts = []
    for idx, (_, t) in enumerate(lines):
        m = CHAPTER.match(t)
        if m and int(m.group(1)) == expected and idx + 1 < len(lines) and lines[idx + 1][1][:1].isupper():
            starts.append((expected, idx))
            expected += 1
    starts.append((None, len(lines)))
    for (num, a), (_, b) in zip(starts, starts[1:]):
        chunk = lines[a:b]
        title_lines = []
        j = 1
        while j < len(chunk) and chunk[j][1].isupper() and not SEC.match(chunk[j][1]) and not chunk[j][1].startswith(("ARTICLE", "Art.")):
            title_lines.append(chunk[j][1])
            j += 1
        title = flatten(title_lines).rstrip("*†").strip()
        # The outline runs until the first article heading, or the first section
        # heading that is not one of the outline's own entries. Outline entries
        # put the label alone on its line, or are followed by another entry.
        k = j
        while k < len(chunk):
            t = chunk[k][1]
            if ARTICLE.match(t):
                break
            if SEC.match(t) and not BARE.match(t):
                nxt = chunk[k + 1][1] if k + 1 < len(chunk) else ""
                if not (BARE.match(nxt) or LISTED_PART.match(nxt)):
                    break
            k += 1
        outline = parse_outline(chunk[j:k])
        chapters.append(parse_chapter_body(num, title, chunk[0][0], outline, chunk[k:], anomalies))
    return chapters


def normalize_headings(num, lines, anomalies):
    """Repair misprinted section headings so they parse, and record each repair."""
    out, i = [], 0
    while i < len(lines):
        page_i, t = lines[i]
        fixed = t
        m = re.match(r"^(Secs?\.)(\d)", fixed)
        if m:  # "Sec.10-176."
            fixed = m.group(1) + " " + fixed[len(m.group(1)):]
        m = re.match(r"^(Secs?\. )(\d+)-(\d+), (\d+)\.(.*)$", fixed)
        if m:  # "Secs. 14-218, 219."
            fixed = f"{m.group(1)}{m.group(2)}-{m.group(3)}, {m.group(2)}-{m.group(4)}.{m.group(5)}"
        m = re.match(r"^(Secs?\. )(\d+)-(\d+)—(\d+)$", fixed)
        if m and i + 1 < len(lines) and re.match(r"^-\d", lines[i + 1][1]):  # "Secs. 34-63—34" / "-80. Reserved."
            fixed = fixed + lines[i + 1][1]
            i += 1
        elif m:  # "Secs. 34-63—34" at the foot of a page, the rest never printed
            anomalies.append(("heading_truncated", f"Ch. {num}", t, page_i))
            fixed = f"{m.group(1)}{m.group(2)}-{m.group(3)}. [Heading cut off in print]"
        m = re.match(r"^(Secs?\. )(\d+)-(\d+)—(\d+)-(\d+)(.*)$", fixed)
        if m and int(m.group(2)) != num and int(m.group(4)) == num:  # "Secs. 28-159—25-160." in Ch. 25
            fixed = f"{m.group(1)}{num}-{m.group(3)}—{m.group(4)}-{m.group(5)}{m.group(6)}"
        if fixed != t:
            anomalies.append(("heading_misprinted", f"Ch. {num}", t, page_i))
        out.append((page_i, fixed))
        i += 1
    return out


def parse_chapter_body(num, title, page, outline, lines, anomalies):
    lines = normalize_headings(num, lines, anomalies)
    sections, parts = [], []
    art = div = sub = None
    cur = None
    path, listed = {}, collections.defaultdict(list)
    # where each label is printed as a heading, to tell a listing entry from the section itself
    printed_at = collections.defaultdict(list)
    for idx, (_, t) in enumerate(lines):
        m = SECS.match(t) or SEC.match(t)
        if m:
            printed_at[label(m.group(1), m.group(2), m.group(3))].append(idx)
    listing = False
    i = 0
    while i < len(lines):
        page_i, t = lines[i]
        # An article or division may open with its own listing of sections:
        # a label alone on its line, its heading on the next. Inside a listing,
        # an entry with its heading on the same line ("Secs. 26-103—26-120.
        # Reserved.") is one whose label is printed again further on.
        nxt = lines[i + 1][1] if i + 1 < len(lines) else ""
        m_any = SECS.match(t) or SEC.match(t)
        again = bool(m_any) and any(x > i for x in printed_at[label(m_any.group(1), m_any.group(2), m_any.group(3))])
        if BARE.match(t) or (m_any and BARE.match(nxt)) or (listing and again) or (m_any and again and LISTED_PART.match(nxt)):
            listing = True
            add_listed(listed, path, t)
            i += 1
            while i < len(lines) and not any(r.match(lines[i][1]) for r in (SEC, ARTICLE, DIVISION, SUBDIV)) and i < len(lines):
                if PARA.match(lines[i][1]):
                    break
                i += 1
                if lines[i - 1][1].rstrip().endswith("."):
                    break
            cur = None
            continue
        if LISTED_PART.match(t) and listing:
            m = LISTED_PART.match(t)
            step_path(path, KINDS[m.group(1)[0]], m.group(2))
            i += 2 if i + 1 < len(lines) and not (SEC.match(nxt) or BARE.match(nxt)) else 1
            continue
        listing = False
        m_secs, m_sec = SECS.match(t), SEC.match(t)
        m_art, m_div, m_sub = ARTICLE.match(t), DIVISION.match(t), SUBDIV.match(t)
        if m_art or m_div or m_sub:
            m = m_art or m_div or m_sub
            kind = "article" if m_art else "division" if m_div else "subdivision"
            h, used = heading_of(m.group(2), lines[i + 1:])
            entry = {"kind": kind, "id": m.group(1), "title": h, "first": len(sections),
                     "key": part_key(kind, path, m.group(1))}
            step_path(path, kind, m.group(1))
            if kind == "article":
                art, div, sub = entry, None, None
            elif kind == "division":
                div, sub = entry, None
            else:
                sub = entry
            parts.append(entry)
            cur = None
            i += 1 + used
            continue
        m = m_secs or m_sec
        if m:
            c = int(m.group(1))
            if c != num:
                anomalies.append(("heading_in_other_chapter", f"Ch. {num}", t, page_i))
                if cur:
                    cur["body"].append(t)
                i += 1
                continue
            if m_secs:
                lo, hi = (m.group(1), m.group(2), m.group(3)), (m.group(4), m.group(5), m.group(6))
                rest = m.group(7)
            else:
                lo = hi = (m.group(1), m.group(2), m.group(3))
                rest = m.group(4)
                if t.startswith("Secs."):
                    anomalies.append(("secs_with_one_label", f"Ch. {num}", t, page_i))
            h, used = heading_of(rest, lines[i + 1:])
            cur = {
                "label": label(*lo), "last": label(*hi), "rank": rank(lo[1], lo[2]),
                "rank_hi": rank(hi[1], hi[2]), "heading": h.rstrip("."), "page": page_i,
                "body": [], "art": art, "div": div, "sub": sub,
            }
            sections.append(cur)
            i += 1 + used
            continue
        if cur is not None:
            cur["body"].append(t)
        i += 1
    for p in parts:
        p["count"] = 0
    for s in sections:
        for p in (s["art"], s["div"], s["sub"]):
            if p:
                p["count"] += 1
    for k, ranks in listed.items():
        outline.setdefault(k, (min(ranks), max(ranks)))
    return {"num": num, "title": title, "page": page, "outline": outline, "sections": sections, "parts": parts}


# ---------------------------------------------------------------- the Charter

def parse_charter(lines):
    articles, cur_art, cur = [], None, None
    i = 0
    while i < len(lines):
        page_i, t = lines[i]
        m = ARTICLE.match(t)
        if m:
            h, used = heading_of(m.group(2), lines[i + 1:])
            cur_art = {"id": norm_art(m.group(1)), "printed": m.group(1), "title": h.rstrip("*†. "), "sections": [], "page": page_i}
            articles.append(cur_art)
            cur = None
            i += 1 + used
            continue
        m = re.match(r"^(?:Sections|Secs\.) (\d{1,2}(?:-?[A-Za-z])?)(?:,| and) (\d{1,2}(?:-?[A-Za-z])?)\.\s+(.*)$", t)
        if m and cur_art is not None:
            # "Sections 4-a and 4b. Repealed.": two sections under one heading
            for printed in (m.group(1), m.group(2)):
                cur = {"label": norm_csec(printed), "printed": printed, "heading": m.group(3).rstrip("."), "page": page_i, "body": []}
                cur_art["sections"].append(cur)
            i += 1
            continue
        m = CH_SEC.match(t)
        if m and cur_art is not None:
            h, used = heading_of(m.group(2), lines[i + 1:])
            cur = {"label": norm_csec(m.group(1)), "printed": m.group(1), "heading": h.rstrip("."), "page": page_i, "body": []}
            cur_art["sections"].append(cur)
            i += 1 + used
            continue
        if cur is not None:
            cur["body"].append(t)
        i += 1
    return articles


def parse_charter_toc(lines):
    """The Charter's table of contents: {article: [section ids]}."""
    toc, art = collections.defaultdict(list), None
    for _, t in lines:
        m = re.match(r"^([IVXL]+(?:-?[a-z])?)\.(?:\s+[A-Z]|$)", t)
        if m:
            art = norm_art(m.group(1))
            continue
        m = re.match(r"^Secs?\.\s+(\d{1,2}(?:-?[A-Za-z])?)(?:(?:,\s*|\s+and\s+)(\d{1,2}(?:-?[A-Za-z])?))?[.,]?\s", t)
        if m and art:
            toc[art].append(norm_csec(m.group(1)))
            if m.group(2):
                toc[art].append(norm_csec(m.group(2)))
    return toc


# ---------------------------------------------------------------- citations

STATE_NUM = r"(\d{1,4}[A-Z]?(?:\.\d{1,4}[A-Z]?)?)(?![\d-])"
SECWORD = r"(?:§§?|[Ss]ec(?:tion)?s?\.?|[Cc]hapters?|[Cc]hs?\.)"
LIST_TAIL = r"((?:(?:\([^)]{1,6}\))*(?:\s*,\s*|\s+(?:and|or|through|to)\s+|\s*[—–-]\s*)" + STATE_NUM + r")*)"
STATE_FIRST = re.compile(
    r"(?:V\.T\.C\.A\.,?\s*)?(?:the\s+)?(?:Texas\s+)?(" + NAME_RE + r")(?:,|\s+as amended,)?\s+(?:at\s+)?("
    + SECWORD + r")\s*" + STATE_NUM + LIST_TAIL
)
STATE_AFTER = re.compile(
    r"(" + SECWORD + r")\s*" + STATE_NUM + LIST_TAIL
    + r"(?:\([^)]{1,6}\))*,?\s+(?:of\s+)?(?:the\s+)?(?:V\.T\.C\.A\.,?\s*)?(?:Texas\s+)?(" + NAME_RE + r")"
)
LOCAL_SEC = re.compile(
    r"(Code 1968,?\s*)?(?:§§?|[Ss]ec(?:tion)?s?\.?)\s*" + LABEL
    + r"((?:(?:\([^)]{1,6}\))*(?:\s*,\s*|\s+(?:and|or|through|to)\s+|\s*[—–]\s*)" + LABEL + r")*)"
)
LOCAL_CH = re.compile(r"(?:[Cc]hapters?|Chs?\.)\s+(\d{1,2})\b((?:(?:\s*,\s*|\s+(?:and|or|through)\s+)\d{1,2}\b)*)")
CHARTER_REF = re.compile(
    r"(?:Art(?:icle|\.)\s+([IVXL]+(?:-?[a-bA-B])?)),?\s+(?:§|[Ss]ec(?:tion|\.)?)\s*(\d{1,2}(?:-?[a-zA-Z](?![a-zA-Z]))?)"
)
OTHER_LAW = re.compile(r"^(?:-\d+)?\s*(?:\([^)]{1,6}\))*,?\s+(?:of|in)\s+(?:the\s+)?(?!this\b|the City\b|the Code of Ordinances\b|Houston\b|the Houston\b)([A-Z][\w.&'’ -]{2,60}?(?:Code|Act|Ordinance|Regulations|Rules|Standards|Manual|Charter))\b")
THIS_CODE = re.compile(r"^\s*(?:\([^)]{1,6}\))*,?\s+of\s+(?:this|the City|the Code of Ordinances|the Houston)\b")


def blank(text, spans):
    chars = list(text)
    for a, b in spans:
        for k in range(a, b):
            chars[k] = " "
    return "".join(chars)


def find_citations(text):
    """Citations in one section's running text.

    Returns (state, local_sec, local_ch, charter, other): state ones carry the
    state code; other is the count of dash-numbered citations into some other
    document ("section 3-2 of the Construction Code")."""
    state, spans = [], []
    for pat, name_g, word_g, num_g, tail_g in ((STATE_FIRST, 1, 2, 3, 4), (STATE_AFTER, 5, 1, 2, 3)):
        for m in pat.finditer(text):
            if any(a <= m.start() < b for a, b in spans):
                continue
            code = STATE_CODES[m.group(name_g)]
            is_ch = m.group(word_g).lower().startswith("ch")
            nums = [m.group(num_g)] + re.findall(STATE_NUM, m.group(tail_g) or "")
            for n in nums:
                kind = "section" if "." in n else "chapter"
                state.append((code, kind, n, m.group(0)))
            spans.append((m.start(), m.end()))
    rest = blank(text, spans)
    local_sec, local_ch, charter, other = [], [], [], 0
    for m in CHARTER_REF.finditer(rest):
        window = rest[max(0, m.start() - 160): m.end() + 40]
        if "Charter" in window or "charter" in window:
            charter.append((norm_art(m.group(1)), norm_csec(m.group(2)), m.group(0)))
            spans.append((m.start(), m.end()))
    rest = blank(text, spans)
    for m in LOCAL_SEC.finditer(rest):
        if m.group(1):
            continue  # "(Code 1968, § 28-3": the section's number in the 1968 Code
        tail = rest[m.end(): m.end() + 80]
        if OTHER_LAW.match(tail) and not THIS_CODE.match(tail):
            other += 1
            continue
        labels = [(m.group(2), m.group(3), m.group(4))]
        labels += re.findall(LABEL, m.group(5) or "")
        for c, n, sub in labels:
            local_sec.append((int(c), label(c, n, sub), rank(n, sub), m.group(0)))
    for m in LOCAL_CH.finditer(rest):
        tail = rest[m.end(): m.end() + 80]
        head = rest[max(0, m.start() - 30): m.start()]
        if re.match(r"^\s*(?:\([^)]*\))?,?\s+of\s+(?:this|the City|the Code of Ordinances)\b", tail) or (
            m.group(0).startswith("Ch.") and not OTHER_LAW.match(tail) and not re.search(r"Code|Act|T\.A\.C|Title|U\.S\.C|C\.F\.R", head)
            and not re.match(r"^\s*[,.]?\s*(?:of\s+)?(?:the\s+)?(?:Texas|V\.T\.C\.A|Title|U\.S\.C|C\.F\.R|Acts)", tail)
            and not re.match(r"^\s*\.\s*\d", tail)
        ):
            nums = [m.group(1)] + re.findall(r"\d{1,2}", m.group(2) or "")
            for n in nums:
                local_ch.append((int(n), m.group(0)))
    return state, local_sec, local_ch, charter, other


# ---------------------------------------------------------------- the state corpus

def load_state(root):
    """{code: (chapter id -> index, label -> (chapter index, section index))} from TxLaw/Gen."""
    out = {}
    for code in set(STATE_CODES.values()):
        chaps, secs, ci, si = {}, {}, -1, 0
        for line in (root / f"TxLaw/Gen/{code}.lean").read_text(encoding="utf-8").splitlines():
            m = re.match(r'^def c(\d+) : Chapter := ⟨0x[0-9A-F]+, "([^"]*)"', line)
            if m:
                ci = int(m.group(1))
                chaps.setdefault(m.group(2), ci)
                si = 0
                continue
            m = re.match(r'^\s*⟨0x[0-9A-F]+, "([^"]*)", ', line)
            if m and ci >= 0:
                secs.setdefault(m.group(1), (ci, si))
                si += 1
        out[code] = (chaps, secs)
    return out


# ---------------------------------------------------------------- Lean output

def lstr(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def write_gen(path, chapters, charter, counts):
    L = ["-- Generated by tools/houston.py from the Municode publication PDF. Do not edit.",
         "import TxLaw.Houston.Model", "",
         f"/-! City of Houston: the Charter ({counts['charter_articles']} articles, {counts['charter_sections']} sections)",
         f"and the Code of Ordinances ({counts['chapters']} chapters, {counts['sections']} sections). -/", "",
         "set_option maxRecDepth 100000", "", "namespace TxLaw.Houston.Gen", ""]
    for i, a in enumerate(charter):
        L.append(f"/-- Charter, Article {a['printed']}: {a['title'][:80]} -/")
        L.append(f"def a{i} : HChapter := ⟨0x{key_of(a['id']):X}, {lstr(a['id'])}, {lstr(a['title'])}, [")
        rows = [f"  ⟨0x{key_of(a['id'] + '§' + s['label']):X}, {lstr(s['label'])}, {lstr(s['heading'])}, {s['paras']}, 0, {s['page']}⟩" for s in a["sections"]]
        L.append(",\n".join(rows) + "]⟩")
        L.append("")
    L.append("def charter : List HChapter := [" + ", ".join(f"a{i}" for i in range(len(charter))) + "]")
    L.append("")
    for i, ch in enumerate(chapters):
        L.append(f"/-- Chapter {ch['num']}. {ch['title'][:90]} -/")
        L.append(f"def c{i} : HChapter := ⟨0x{key_of(str(ch['num'])):X}, \"{ch['num']}\", {lstr(ch['title'])}, [")
        rows = [f"  ⟨0x{key_of(s['label']):X}, {lstr(s['label'])}, {lstr(s['heading'])}, {s['paras']}, {s['rank']}, {s['page']}⟩" for s in ch["sections"]]
        L.append(",\n".join(rows) + "]⟩")
        L.append("")
    L.append("def code : List HChapter := [" + ", ".join(f"c{i}" for i in range(len(chapters))) + "]")
    L += ["", "end TxLaw.Houston.Gen", ""]
    path.write_text("\n".join(L), encoding="utf-8")


def chunked(name, typ, items, fmt, doc):
    L = [f"/-- {doc} -/", f"def {name} : List {typ} := ["]
    L.append(",\n".join("  " + fmt(x) for x in items) + "]")
    return L


def write_check(path, d, counts):
    L = ["-- Generated by tools/houston.py. Do not edit.", "import TxLaw.Houston.Gen", "import TxLaw.Corpus", "",
         "/-! What the Houston citations and chapter outlines say, checked by the kernel.",
         "Each list is data the generator found; each theorem is proved by `decide +kernel`. -/", "",
         "set_option maxRecDepth 100000", "", "namespace TxLaw.Houston.Check", "open TxLaw.Houston.Gen", ""]

    def lst(name, typ, items, fmt, doc):
        if items:
            L.extend(chunked(name, typ, items, fmt, doc))
        else:
            L.extend([f"/-- {doc} -/", f"def {name} : List {typ} := []"])
        L.append("")

    lst("localRefs", "LocalRef", d["local_ok"], lambda r: f"⟨{r[0]}, {r[1]}, 0x{r[2]:X}, {r[3]}, {r[4]}⟩",
        f"Citations of a section of the Code that resolve ({len(d['local_ok'])}).")
    lst("localDangling", "LocalDangling", d["local_bad"], lambda r: f"⟨{r[0]}, {r[1]}, 0x{r[2]:X}⟩",
        f"Citations of a Code section that names no section of the Code ({len(d['local_bad'])}).")
    lst("localChapRefs", "LocalChapRef", d["lch_ok"], lambda r: f"⟨{r[0]}, {r[1]}, 0x{r[2]:X}, {r[3]}⟩",
        f"Citations of a chapter of the Code that resolve ({len(d['lch_ok'])}).")
    lst("localChapDangling", "LocalDangling", d["lch_bad"], lambda r: f"⟨{r[0]}, {r[1]}, 0x{r[2]:X}⟩",
        f"Citations of a Code chapter that names no chapter ({len(d['lch_bad'])}).")
    lst("charterRefs", "LocalRef", d["cr_ok"], lambda r: f"⟨{r[0]}, {r[1]}, 0x{r[2]:X}, {r[3]}, {r[4]}⟩",
        f"Citations of a Charter section (article, section) that resolve ({len(d['cr_ok'])}). Key: article and section ids joined by `§`.")
    lst("charterDangling", "LocalDangling", d["cr_bad"], lambda r: f"⟨{r[0]}, {r[1]}, 0x{r[2]:X}⟩",
        f"Charter citations that name no section of the Charter ({len(d['cr_bad'])}).")
    lst("stateRefs", "StateRef", d["st_ok"], lambda r: f"⟨{r[0]}, ⟨{r[1]}, .{r[2]}, 0x{r[3]:X}, {r[4]}, {r[5]}⟩⟩",
        f"Citations of a section of a Texas code that resolve against the state corpus ({len(d['st_ok'])}).")
    lst("stateChapRefs", "StateChapRef", d["sc_ok"], lambda r: f"⟨{r[0]}, ⟨{r[1]}, .{r[2]}, 0x{r[3]:X}, {r[4]}⟩⟩",
        f"Citations of a chapter of a Texas code that resolve ({len(d['sc_ok'])}).")
    lst("stateDangling", "StateDangling", d["st_bad"], lambda r: f"⟨{r[0]}, ⟨{r[0]}, {r[1]}, .{r[2]}, 0x{r[3]:X}⟩⟩",
        f"Citations of a Texas code naming no section and no chapter of it ({len(d['st_bad'])}).")
    lst("parts", "Part", d["parts_ok"], lambda p: f"⟨{p[0]}, {p[1]}, {p[2]}, {p[3]}, {p[4]}⟩",
        f"Articles and divisions whose sections all fall in the range the chapter outline gives ({len(d['parts_ok'])}).")
    lst("outOfRange", "OutOfRange", d["oor"], lambda p: f"⟨{p[0]}, {p[1]}, {p[2]}, {p[3]}⟩",
        f"Sections printed under an article or division whose outline range does not hold them ({len(d['oor'])}).")
    lst("duplicates", "HDuplicate", d["dups"], lambda p: f"⟨0x{p[0]:X}, {p[1]}, {p[2]}, {p[3]}, {p[4]}⟩",
        f"Section labels printed at two places in the Code ({len(d['dups'])}).")

    thms = [
        ("local_refs_resolve", f"All {len(d['local_ok'])} resolved Code section citations name a section of the Code, at the recorded place.",
         "localRefs.all (LocalRef.ok code) = true"),
        ("local_dangling_name_nothing", f"The {len(d['local_bad'])} other Code section citations name no section of the Code.",
         "localDangling.all (LocalDangling.absent code) = true"),
        ("local_chapter_refs_resolve", f"All {len(d['lch_ok'])} resolved chapter citations name a chapter of the Code.",
         "localChapRefs.all (LocalChapRef.ok code) = true"),
        ("local_chapter_dangling_name_nothing", f"The {len(d['lch_bad'])} other chapter citations name no chapter of the Code.",
         "localChapDangling.all (LocalDangling.noChapter code) = true"),
        ("charter_refs_resolve", f"All {len(d['cr_ok'])} resolved Charter citations name a section of the Charter.",
         "charterRefs.all (LocalRef.ok charter) = true"),
        ("charter_dangling_name_nothing", f"The {len(d['cr_bad'])} other Charter citations name no section of the Charter.",
         "charterDangling.all (LocalDangling.absent charter) = true"),
        ("state_refs_resolve", f"All {len(d['st_ok'])} resolved citations of a Texas code section name a section of that code.",
         "stateRefs.all (fun r => r.ref.ok TxLaw.corpus) = true"),
        ("state_chapter_refs_resolve", f"All {len(d['sc_ok'])} resolved citations of a Texas code chapter name a chapter of that code.",
         "stateChapRefs.all (fun r => r.ref.ok TxLaw.corpus) = true"),
        ("state_dangling_name_nothing", f"The {len(d['st_bad'])} other Texas code citations name no section and no chapter of the code they name.",
         "stateDangling.all (fun r => r.ref.absent TxLaw.corpus) = true"),
        ("parts_in_range", f"In {len(d['parts_ok'])} articles and divisions, every section lies in the range the outline gives.",
         "parts.all (Part.ok code) = true"),
        ("out_of_range_real", f"The {len(d['oor'])} listed sections really lie outside their part's outline range.",
         "outOfRange.all (OutOfRange.ok code) = true"),
        ("duplicates_real", f"The {len(d['dups'])} duplicate labels really are at two different places.",
         "duplicates.all (HDuplicate.ok code) = true"),
    ]
    for name, doc, stmt in thms:
        L += [f"/-- {doc} -/", f"theorem {name} : {stmt} := by decide +kernel", ""]
    L += ["end TxLaw.Houston.Check", ""]
    path.write_text("\n".join(L), encoding="utf-8")


# ---------------------------------------------------------------- main

def main(root):
    root = pathlib.Path(root)
    lines = read_lines(root / "data/derived/houston/code.txt")
    texts = [t for _, t in lines]

    def find(s, start=0):
        return next(i for i in range(start, len(texts)) if texts[i] == s)

    toc_start = find("CHARTER")
    charter_start = next(i for i in range(toc_start, len(texts)) if texts[i].startswith("ARTICLE I. "))
    charter_end = find("CHARTER COMPARATIVE TABLE", charter_start)
    code_start = find("Chapter 1", charter_end)
    code_end = find("CODE COMPARATIVE TABLE", code_start)

    anomalies = []
    charter = parse_charter(lines[charter_start:charter_end])
    toc = parse_charter_toc(lines[toc_start:charter_start])
    chapters = parse_code(lines[code_start:code_end], anomalies)
    assert [c["num"] for c in chapters] == list(range(1, 48)), [c["num"] for c in chapters]

    for a in charter:
        for s in a["sections"]:
            s["paras"] = sum(1 for t in s["body"] if PARA.match(t))
    for ch in chapters:
        for s in ch["sections"]:
            s["paras"] = sum(1 for t in s["body"] if PARA.match(t))
            s["text"] = flatten(s["body"])

    # indexes
    sec_at = {}
    for ci, ch in enumerate(chapters):
        for si, s in enumerate(ch["sections"]):
            sec_at.setdefault(s["label"], (ci, si))
            if s["last"] != s["label"]:
                # a reserved range "Secs. 2-8—2-20" covers every number in it
                pass
    reserved = [(ci, si, s) for ci, ch in enumerate(chapters) for si, s in enumerate(ch["sections"]) if s["last"] != s["label"]]
    chap_at = {str(ch["num"]): ci for ci, ch in enumerate(chapters)}
    charter_at = {}
    for ai, a in enumerate(charter):
        for si, s in enumerate(a["sections"]):
            charter_at.setdefault(a["id"] + "§" + s["label"], (ai, si))
    state = load_state(root)

    d = collections.defaultdict(list)
    rows_ref, other_law = [], 0
    for ci, ch in enumerate(chapters):
        for si, s in enumerate(ch["sections"]):
            st, ls, lc, cr, other = find_citations(s["text"])
            other_law += other
            for c, lab, rk, words in ls:
                if lab in sec_at:
                    tc, ts = sec_at[lab]
                    d["local_ok"].append((ci, si, key_of(lab), tc, ts))
                    res = "resolves"
                else:
                    in_reserved = any(chapters[rc]["num"] == c and r["rank"] <= rk <= r["rank_hi"] for rc, _, r in reserved)
                    d["local_bad"].append((ci, si, key_of(lab)))
                    res = "reserved" if in_reserved else "dangling"
                rows_ref.append(("code", ch["num"], s["label"], "section", "Houston", lab, res, words))
            for n, words in lc:
                if str(n) in chap_at:
                    d["lch_ok"].append((ci, si, key_of(str(n)), chap_at[str(n)]))
                    res = "resolves"
                else:
                    d["lch_bad"].append((ci, si, key_of(str(n))))
                    res = "dangling"
                rows_ref.append(("code", ch["num"], s["label"], "chapter", "Houston", str(n), res, words))
            for art, sec, words in cr:
                k = art + "§" + sec
                if k in charter_at:
                    d["cr_ok"].append((ci, si, key_of(k), *charter_at[k]))
                    res = "resolves"
                else:
                    d["cr_bad"].append((ci, si, key_of(k)))
                    res = "dangling"
                rows_ref.append(("code", ch["num"], s["label"], "charter", "Charter", f"Art. {art}, § {sec}", res, words))
            for code, kind, n, words in st:
                chaps, secs = state[code]
                if kind == "section" and n in secs:
                    tc, ts = secs[n]
                    d["st_ok"].append((ci, si, code, key_of(n), tc, ts))
                    res = "resolves"
                elif kind == "chapter" and n in chaps:
                    d["sc_ok"].append((ci, si, code, key_of(n), chaps[n]))
                    res = "resolves"
                elif kind == "section" and n.split(".")[0] in chaps and False:
                    res = "dangling"
                else:
                    d["st_bad"].append((ci, si, code, key_of(n)))
                    res = "dangling"
                rows_ref.append(("code", ch["num"], s["label"], kind, code, n, res, words))

    # outline ranges
    oor_rows = []
    for ci, ch in enumerate(chapters):
        for p in ch["parts"]:
            if p["key"] not in ch["outline"] or p["count"] == 0:
                continue
            lo, hi = ch["outline"][p["key"]]
            if lo == "misprint":
                anomalies.append(("outline_range_misprinted", f"Ch. {ch['num']}", hi, ch["page"]))
                continue
            bad = [si for si in range(p["first"], p["first"] + p["count"])
                   if not (lo <= ch["sections"][si]["rank"] <= hi)]
            if bad:
                for si in bad:
                    s = ch["sections"][si]
                    d["oor"].append((ci, si, lo, hi))
                    oor_rows.append((ch["num"], p["kind"], p["id"], p["title"], f"{lo // 1000}" + (f".{lo % 1000}" if lo % 1000 else ""),
                                     f"{hi // 1000}" + (f".{hi % 1000}" if hi % 1000 else ""), s["label"], s["heading"], s["page"]))
            else:
                d["parts_ok"].append((ci, p["first"], p["count"], lo, hi))

    # duplicates
    seen = {}
    dup_rows = []
    for ci, ch in enumerate(chapters):
        for si, s in enumerate(ch["sections"]):
            if s["label"] in seen:
                c0, s0 = seen[s["label"]]
                d["dups"].append((key_of(s["label"]), c0, s0, ci, si))
                dup_rows.append((s["label"], chapters[c0]["sections"][s0]["heading"], chapters[c0]["sections"][s0]["page"], s["heading"], s["page"]))
            else:
                seen[s["label"]] = (ci, si)

    # order: labels that go backwards within a chapter
    for ch in chapters:
        for a, b in zip(ch["sections"], ch["sections"][1:]):
            if b["rank"] <= a["rank_hi"] and b["label"] != a["label"]:
                anomalies.append(("label_out_of_order", f"Ch. {ch['num']}", f"{a['label']} then {b['label']}", b["page"]))

    # charter table of contents against the body
    toc_rows = []
    body = {a["id"]: [s["label"] for s in a["sections"]] for a in charter}
    for art in sorted(set(toc) | set(body), key=lambda a: (roman(re.match(r"[IVXL]+", a).group(0)), a)):
        for s in toc.get(art, []):
            if s not in body.get(art, []):
                toc_rows.append((art, s, "listed in the table of contents, not found in the body"))
        for s in body.get(art, []):
            if s not in toc.get(art, []):
                toc_rows.append((art, s, "in the body, not listed in the table of contents"))

    counts = {
        "source": "library.municode.com publication PDF, Houston TX Code of Ordinances (Final.pdf, created 2026-12-08)",
        "printed_through": "Supplement No. 92, Ordinance No. 2026-0650 (July 22, 2026)",
        "pdf_pages": max(p for p, _ in lines),
        "charter_articles": len(charter),
        "charter_sections": sum(len(a["sections"]) for a in charter),
        "chapters": len(chapters),
        "sections": sum(len(c["sections"]) for c in chapters),
        "reserved_ranges": len(reserved),
        "articles": sum(1 for c in chapters for p in c["parts"] if p["kind"] == "article"),
        "divisions": sum(1 for c in chapters for p in c["parts"] if p["kind"] == "division"),
        "paragraphs": sum(s["paras"] for c in chapters for s in c["sections"]),
        "local_section_refs": len(d["local_ok"]), "local_section_dangling": len(d["local_bad"]),
        "local_section_dangling_in_reserved_range": sum(1 for r in rows_ref if r[6] == "reserved"),
        "local_chapter_refs": len(d["lch_ok"]), "local_chapter_dangling": len(d["lch_bad"]),
        "charter_refs": len(d["cr_ok"]), "charter_dangling": len(d["cr_bad"]),
        "state_section_refs": len(d["st_ok"]), "state_chapter_refs": len(d["sc_ok"]),
        "state_dangling": len(d["st_bad"]),
        "citations_of_other_documents_skipped": other_law,
        "parts_checked_in_range": len(d["parts_ok"]), "sections_out_of_range": len(d["oor"]),
        "duplicate_labels": len(d["dups"]),
        "charter_toc_mismatches": len(toc_rows),
        "anomalies": len(anomalies),
    }

    out = root / "results/houston"
    out.mkdir(parents=True, exist_ok=True)

    def dump(name, header, rows):
        with open(out / name, "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow(header)
            w.writerows(rows)

    dump("sections.csv", ["chapter", "article", "division", "label", "last_label", "heading", "paragraphs", "pdf_page"],
         [(c["num"], s["art"]["id"] if s["art"] else "", s["div"]["id"] if s["div"] else "", s["label"], s["last"], s["heading"], s["paras"], s["page"])
          for c in chapters for s in c["sections"]])
    dump("charter-sections.csv", ["article", "section", "heading", "paragraphs", "pdf_page"],
         [(a["printed"], s["printed"], s["heading"], s["paras"], s["page"]) for a in charter for s in a["sections"]])
    dump("citations.csv", ["in", "chapter", "section", "kind", "target_code", "target", "result", "words"], rows_ref)
    dump("dangling.csv", ["chapter", "section", "kind", "target_code", "target", "result", "words"],
         [r[1:] for r in rows_ref if r[6] != "resolves"])
    dump("out-of-range.csv", ["chapter", "part", "id", "title", "outline_from", "outline_to", "section", "heading", "pdf_page"], oor_rows)
    dump("duplicate-sections.csv", ["label", "first_heading", "first_pdf_page", "second_heading", "second_pdf_page"], dup_rows)
    dump("charter-toc.csv", ["article", "section", "finding"], toc_rows)
    dump("anomalies.csv", ["kind", "where", "text", "pdf_page"], anomalies)
    (out / "counts.json").write_text(json.dumps(counts, indent=2) + "\n", encoding="utf-8")

    (root / "TxLaw/Houston").mkdir(exist_ok=True)
    write_gen(root / "TxLaw/Houston/Gen.lean", chapters, charter, counts)
    write_check(root / "TxLaw/Houston/Check.lean", d, counts)
    print(json.dumps(counts, indent=2))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else ".")
