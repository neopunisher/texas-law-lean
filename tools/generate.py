#!/usr/bin/env python3
"""Generate the Lean corpus from the official Texas statute HTML.

Reads   data/raw/html/<CODE>/*.htm          (unzipped from tcss.legis.texas.gov/resources/Zips)
        data/raw/chapter-lists/<CODE>.json  (the site's own list of the chapters it serves)
Writes  TxLaw/Gen/<CODE>.lean        one Lean value per chapter: its sections
        TxLaw/Check/<CODE>.lean      that code's outgoing references, and the theorems about them
        TxLaw/Corpus.lean            the map from a code to its chapters
        TxLaw/Check.lean             imports every check module
        results/*.csv, results/counts.json

Every number in the README comes from results/counts.json. Run it as

    python3 -I tools/generate.py <project root>

The HTML is untrusted input: this script only reads it as text.
"""
import collections
import csv
import html
import json
import pathlib
import re
import sys

# Abbreviation -> name, in the order of the state's own download list.
CODES = [
    ("CN", "Texas Constitution"),
    ("AG", "Agriculture Code"),
    ("AL", "Alcoholic Beverage Code"),
    ("WL", "Auxiliary Water Laws"),
    ("BC", "Business & Commerce Code"),
    ("BO", "Business Organizations Code"),
    ("CP", "Civil Practice and Remedies Code"),
    ("CR", "Code of Criminal Procedure"),
    ("ED", "Education Code"),
    ("EL", "Election Code"),
    ("ES", "Estates Code"),
    ("FA", "Family Code"),
    ("FI", "Finance Code"),
    ("GV", "Government Code"),
    ("HS", "Health and Safety Code"),
    ("HR", "Human Resources Code"),
    ("IN", "Insurance Code"),
    ("I1", "Insurance Code - Not Codified"),
    ("LA", "Labor Code"),
    ("LG", "Local Government Code"),
    ("NR", "Natural Resources Code"),
    ("OC", "Occupations Code"),
    ("PW", "Parks and Wildlife Code"),
    ("PE", "Penal Code"),
    ("PR", "Property Code"),
    ("SD", "Special District Local Laws Code"),
    ("TX", "Tax Code"),
    ("TN", "Transportation Code"),
    ("UT", "Utilities Code"),
    ("WA", "Water Code"),
    ("CV", "Vernon's Civil Statutes"),
]
CODE_SET = {c for c, _ in CODES}

# File names that mark a left-over copy.
LEFTOVER = re.compile(r"old|copy", re.I)
# "bc.121.v3.htm" is another Chapter 121, enacted by a different bill.
ALTERNATE = re.compile(r"\.v\d+$", re.I)

ANCHOR_PAIR = re.compile(r'<a name="([^"]*)"></a><a name="(\d+\.\d+)"></a>')
HEAD_LINK = re.compile(
    r'<a [^>]*href="[^"]*/Docs/[^"#]*#([^"]*)"[^>]*font-weight:bold[^>]*>(.*?)</a>', re.S | re.I
)
STATUTE_LINK = re.compile(
    r'href="https?://(?:www\.)?statutes\.(?:capitol\.texas\.gov|legis\.state\.tx\.us)'
    r'/GetStatute\.aspx\?Code=([A-Za-z0-9]*)&(?:amp;)?Value=([^"]*)"',
    re.I,
)
PLAIN_HEAD = re.compile(r"\s*(?:</p>\s*)?(?:<p[^>]*>[^<]*</p>\s*(?:<br\s*/?>\s*)*)*<p[^>]*>\s*((?:Sec|Art)\.\s*([^\s<]+?)\.\s[^<]*)", re.S)
CENTER_NOTE = re.compile(r'<p class="center"[^>]*>(.*?)</p>', re.S)
SUBDIVISION = re.compile(r'<p style="text-indent:\d+ex;"[^>]*>\s*\([0-9A-Za-z\-]+\)')
# The same, for the item of a schedule row. Only short labels: a row of a printed
# form can begin "(Signed)" or "(SEAL)".
ROW_SUBDIVISION = re.compile(
    r'<div style="text-indent:\d+ex;[^"]*" class="left">\s*\((?:\d{1,3}|[A-Za-z]{1,2}|[ivx]{1,4})(?:-[0-9A-Za-z]{1,3})?\)'
)
TITLE = re.compile(r"<title>(.*?)</title>", re.S | re.I)


# A block of a section: a <p>; a row of a fee schedule or printed form, which the
# site lays out as two <div>s side by side (the item, then its amount); or a <table>.
BLOCK = re.compile(
    r"<p(?P<attrs>[^>]*)>(?P<inner>.*?)</p>"
    r'|<div class="full"><div(?P<row_attrs>[^>]*)class="left">(?P<left>.*?)</div>\s*'
    r'<div class="right">(?P<right>.*?)</div>\s*</div>'
    r"|<table\b[^>]*>(?P<table>.*?)</table>",
    re.S,
)
# Matches after a centred paragraph that heads a table: only more such lines between.
BEFORE_TABLE = re.compile(r'(?:\s|<br\s*/?>|<p class="center"[^>]*>(?:(?!<p[ >]).)*?</p>)*<table\b', re.S)
TABLE_ROW = re.compile(r"<tr\b[^>]*>(.*?)</tr>", re.S)
TABLE_CELL = re.compile(r"<t[dh]\b[^>]*>(.*?)</t[dh]>", re.S)
P_INDENT = re.compile(r"text-indent:\s*(\d+)ex")
# The class alone says how a paragraph is aligned: the style of a quoted notice
# can say "padding-right", of a paragraph set in from both margins.
P_CLASS = re.compile(r'class="([^"]*)"')
P_SOURCE = re.compile(
    r"\bActs \d{4}\b|\b\d+(?:st|nd|rd|th) Leg\."
    r"|^(?:Amended|Added|Renumbered|Redesignated|Transferred|Reenacted|Repealed|Without reference)\b"
)


P_CREDIT = re.compile(r"Acts \d{4}, \d+(?:st|nd|rd|th) Leg\.")
# A paragraph saying which version of what follows this is: editorial, not the statute's words.
VERSION_LINE = re.compile(r"\(?(?:Text of|Without reference|For (?:text|expiration))\b")
# A paragraph that opens with an outline mark: "(a)", "(12)", "(B-1)", "(iv)".
P_MARK = re.compile(r"\((?:\d{1,3}|[a-z]{1,2}|[A-Z]{1,2}|[ivx]{1,4})(?:-\d{1,2})?\)")


def paragraphs(span: str):
    """Split a section's HTML into body paragraphs [(indent in ex, inner html)]
    and source-note paragraphs [inner html].

    A schedule row is one body paragraph, the amount after its item. A row with
    no indent that only finishes a wrapped item ("day ... 80 percent") is joined
    to that item. Each row of a table is one body paragraph.

    Most body paragraphs carry a text-indent style. Some do not: a plain
    left-aligned paragraph is body text unless it reads like a source note
    ("Added by Acts 2011, 82nd Leg., ...").

    A centered or right-aligned paragraph after the section's first other one is
    part of its text: the title or signature line of a printed form, or the note
    that says which version of a subsection follows. Centered paragraphs above
    the section line say which version of the section this is; they are left
    out here (parse_chapter keeps them as the section's note) unless they stand
    directly above a table.

    A centered, right-aligned or set-in paragraph with no outline mark (a form's
    title, a formula, a quoted notice) belongs to the paragraph above it, so it
    is indented at least one level under the last ordinary one. A version line
    takes the indent of the paragraph it introduces.
    """
    body, notes = [], []
    apart = set()  # indexes in body of the centered, right-aligned and set-in ones
    started = False  # past the notes above the section line
    for block in BLOCK.finditer(span):
        if block["table"] is not None:
            body += [(7, row) for row in table_rows(block["table"])]
            continue
        if block["left"] is not None:
            inner = block["left"] + " " + block["right"]
            plain = text_of(inner)
            if not plain:
                continue  # a signature line drawn with underlined spaces
            m = P_INDENT.search(block["row_attrs"])
            if not m and body and plain[0].islower() and unfinished_item(body[-1][1]):
                body[-1] = (body[-1][0], body[-1][1] + " " + inner)
            else:
                body.append((int(m.group(1)) if m else 7, inner))
            continue
        attrs, inner = block["attrs"], block["inner"]
        plain = text_of(inner)
        if not plain:
            continue
        m = P_INDENT.search(attrs)
        cls = P_CLASS.search(attrs)
        cls = cls[1] if cls else ""
        if cls in ("center", "right"):
            caption = cls == "center" and BEFORE_TABLE.match(span, block.end())
            if cls == "right" or started or caption:
                if not caption:
                    apart.add(len(body))
                body.append((int(m.group(1)) if m else 7, inner))
            continue
        started = True
        at = len(body)
        if notes and P_CREDIT.match(plain):
            # After "Amended by:" / "Added by:" the site lists each later Act
            # as its own indented paragraph. Those are source note, not text.
            notes.append(inner)
        elif m:
            body.append((int(m.group(1)), inner))
        elif "padding" not in attrs and P_SOURCE.search(plain[:200]) and not plain.startswith("("):
            notes.append(inner)
        else:
            body.append((7, inner))
        if "padding-right" in attrs and len(body) > at:
            apart.add(at)
    base = 7  # the indent of the last paragraph that is not set apart
    for i, (indent, inner) in enumerate(body):
        if i not in apart:
            base = indent
            continue
        plain = text_of(inner)
        if VERSION_LINE.match(plain):
            after = [body[j][0] for j in range(i + 1, len(body)) if j not in apart]
            body[i] = (after[0] if after else base, inner)
        elif not P_MARK.match(plain.lstrip('"')):
            body[i] = (max(indent, base + 3), inner)
    return body, notes


def table_rows(table: str) -> list:
    """A table's rows as printed, the inner html of their cells separated by " | ".

    A column that is empty in every row is the site's spacing and is left out.
    Other empty cells are kept, so that a value stays in its column, except at
    the end of a row. A row with nothing in it is left out.
    """
    grid = [[c if text_of(c) else "" for c in TABLE_CELL.findall(row)] for row in TABLE_ROW.findall(table)]
    width = max(map(len, grid), default=0)
    used = [i for i in range(width) if any(row[i : i + 1] not in ([], [""]) for row in grid)]
    rows = []
    for row in grid:
        cells = [row[i] if i < len(row) else "" for i in used]
        while cells and not cells[-1]:
            cells.pop()
        if cells:
            rows.append(" | ".join(cells))
    return rows


def unfinished_item(inner: str) -> bool:
    """A lettered or numbered paragraph that stops without punctuation."""
    text = text_of(inner)
    return text.startswith("(") and not text.endswith((".", ";", ":"))


def key_of(label: str) -> int:
    """A label's key: its UTF-8 bytes, a-z upper-cased, read as one big-endian number.

    Matches TxLaw.keyOf in TxLaw/Model.lean, whose `String.toUpper` changes only
    a-z. The kernel compares these numbers, never the strings.
    """
    up = "".join(chr(ord(c) - 32) if "a" <= c <= "z" else c for c in label)
    return int.from_bytes(up.encode("utf-8"), "big")


def text_of(fragment: str) -> str:
    return " ".join(html.unescape(re.sub(r"<[^>]+>", "", fragment)).split())


def lean_str(s: str) -> str:
    out = []
    for ch in s:
        if ch == "\\":
            out.append("\\\\")
        elif ch == '"':
            out.append('\\"')
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\t":
            out.append("\\t")
        elif ord(ch) < 0x20 or ord(ch) == 0x7F:
            out.append("\\x%02x" % ord(ch))
        else:
            out.append(ch)
    return '"' + "".join(out) + '"'


def hexkey(label: str) -> str:
    k = key_of(label)
    return "0x%X" % k if k else "0"


def natural(s: str):
    return [int(p) if p.isdigit() else p for p in re.split(r"(\d+)", s.upper())]


def chapter_id(code: str, filename: str) -> str:
    stem = ALTERNATE.sub("", filename[: -len(".htm")])
    return stem.split(".", 1)[1].upper()


def split_heading(text: str, label: str) -> str:
    """'Sec. 31.03.  THEFT.  (a) A person ...' -> 'THEFT'."""
    rest = re.sub(r"^(Sec|Art|Section|Article)\.?\s*\S+\s*", "", text, flags=re.I)
    m = re.match(r"(.*?)\.(\s{2,}|\s*$)", rest, re.S)
    return " ".join((m.group(1) if m else rest).split())


class Section:
    __slots__ = ("label", "heading", "subs", "note", "refs", "ci", "si", "html")


class Chapter:
    __slots__ = ("code", "id", "file", "title", "sections", "divisions", "preamble_refs")


def parse_chapter(code: str, path: pathlib.Path, anomalies: list, listed_title: str = "") -> Chapter:
    t = path.read_text(encoding="utf-8", errors="replace")
    if "�" in t:
        anomalies.append((code, path.name, "", "file is not valid UTF-8"))
    ch = Chapter()
    ch.code, ch.file, ch.id = code, path.name, chapter_id(code, path.name)
    m = TITLE.search(t)
    ch.title = listed_title or (text_of(m.group(1)) if m else "")
    ch.sections, ch.divisions = [], 0
    pairs = list(ANCHOR_PAIR.finditer(t))
    ch.preamble_refs = links_in(t[: pairs[0].start()] if pairs else t)
    current = None
    for k, m in enumerate(pairs):
        end = pairs[k + 1].start() if k + 1 < len(pairs) else len(t)
        span = t[m.end() : end]
        name = m.group(1)
        head = HEAD_LINK.search(span)
        if head and html.unescape(head.group(1)).strip().upper() != name.strip().upper():
            head = None
        plain = None
        if not head:
            # Older files print the heading as plain text, with no link.
            plain = PLAIN_HEAD.match(span)
            if plain and html.unescape(plain.group(2)).strip().upper() != name.strip().upper():
                plain = None
        if not head and not plain:
            if re.search(r"\d", name) and "." in name:
                anomalies.append((code, path.name, name, "anchor looks like a section but no heading follows it"))
            # A subchapter, part or other heading anchor. Its text belongs to
            # the section before it, if any.
            ch.divisions += 1
            extra = links_in(span)
            if current is None:
                ch.preamble_refs.extend(extra)
            else:
                current.refs.extend(extra)
            continue
        s = Section()
        s.label = name.strip()
        if s.label != name:
            anomalies.append((code, path.name, name, "section anchor has surrounding white space"))
        if head:
            raw_head = html.unescape(re.sub(r"<[^>]+>", "", head.group(2)))
            before, after = span[: head.start()], span[head.end() :]
        else:
            raw_head = html.unescape(plain.group(1))
            before, after = span[: plain.start(1)], span[plain.end(1) :]
        s.heading = split_heading(raw_head, s.label)
        s.subs = len(SUBDIVISION.findall(span)) + len(ROW_SUBDIVISION.findall(span))
        # "Text of section as amended by Acts ..." sits between the anchor and the heading.
        s.note = " | ".join(text_of(n) for n in CENTER_NOTE.findall(before) if text_of(n))
        s.refs = links_in(after)
        s.html = span
        ch.sections.append(s)
        current = s
    return ch


def links_in(fragment: str):
    """Tagged statute links in a fragment: (code, value as written, extras)."""
    out = []
    for code, value in STATUTE_LINK.findall(fragment):
        value = html.unescape(value)
        base, _, extra = value.partition("&")
        out.append((code.upper(), base.strip(), extra))
    return out


def load_corpus(root: pathlib.Path, anomalies: list, noncanon: list) -> dict:
    """Parse every live chapter file. Returns code -> chapters, in chapter order."""
    raw = root / "data" / "raw" / "html"
    corpus = {}
    for code, _ in CODES:
        listing = json.loads((root / "data" / "raw" / "chapter-lists" / f"{code}.json").read_text())
        live = {x["url"].lower() + ".htm": " ".join(x["text"].split()) for x in listing}
        live_ids = {chapter_id(code, n) for n in live}
        chapters = []
        for path in sorted((raw / code).glob("*.htm")):
            name = path.name.lower()
            if name not in live:
                # Not served by the site. It is a left-over copy if its name says so,
                # or if the site serves another file for the same chapter number.
                # (The Constitution and the title-level files of Vernon's Civil
                # Statutes are not in the chapter lists at all; they are kept.)
                if LEFTOVER.search(name) or chapter_id(code, name) in live_ids:
                    noncanon.append((code, path.name, path.stat().st_size))
                    continue
            chapters.append(parse_chapter(code, path, anomalies, live.get(name, "")))
        chapters.sort(key=lambda c: (natural(c.id), c.file.lower()))
        for ci, ch in enumerate(chapters):
            for si, s in enumerate(ch.sections):
                s.ci, s.si = ci, si
        corpus[code] = chapters
    return corpus


def main(root: pathlib.Path):
    gen = root / "TxLaw" / "Gen"
    chk = root / "TxLaw" / "Check"
    res = root / "results"
    for d in (gen, chk, res):
        d.mkdir(parents=True, exist_ok=True)

    anomalies, noncanon = [], []
    corpus = load_corpus(root, anomalies, noncanon)

    # Index: where each section key and chapter key first occurs.
    sec_at, chap_at, dups = {}, {}, []
    for code, chapters in corpus.items():
        seen = {}
        for ci, ch in enumerate(chapters):
            chap_at.setdefault((code, key_of(ch.id)), ci)
            for si, s in enumerate(ch.sections):
                k = key_of(s.label)
                if k in seen:
                    dups.append((code, s.label, seen[k], (ci, si)))
                else:
                    seen[k] = (ci, si)
        for k, at in seen.items():
            sec_at[(code, k)] = at

    counts = collections.OrderedDict()
    counts["source"] = "https://tcss.legis.texas.gov/resources/Zips/<CODE>.htm.zip"
    counts["codes"] = len(CODES)
    counts["chapters"] = sum(len(c) for c in corpus.values())
    counts["sections"] = sum(len(ch.sections) for c in corpus.values() for ch in c)
    counts["subdivisions"] = sum(s.subs for c in corpus.values() for ch in c for s in ch.sections)
    counts["division_headings"] = sum(ch.divisions for c in corpus.values() for ch in c)
    counts["leftover_files_skipped"] = len(noncanon)
    chap_dups = []
    for code, chapters in corpus.items():
        by_id = collections.defaultdict(list)
        for ch in chapters:
            by_id[ch.id].append(ch)
        chap_dups += [(code, i, c.file, c.title) for i, cs in by_id.items() if len(cs) > 1 for c in cs]
    counts["chapters_sharing_a_number"] = len(chap_dups)
    per_code = collections.OrderedDict()

    dangling_rows, defect_rows, dated_rows = [], [], []
    tot = collections.Counter()

    for code, name in CODES:
        chapters = corpus[code]
        sec_refs, chap_refs, dangling = [], [], []  # per citing chapter
        c = collections.Counter()
        for ci, ch in enumerate(chapters):
            srefs, crefs = [], []
            sources = [(len(ch.sections), "(chapter heading)", ch.preamble_refs)]
            sources += [(s.si, s.label, s.refs) for s in ch.sections]
            for src, src_label, refs in sources:
                for tcode, value, extra in refs:
                    c["tagged"] += 1
                    if not value:
                        c["empty_target"] += 1
                        defect_rows.append((code, ch.id, src_label, tcode, value, extra, "link names no section"))
                        continue
                    if tcode not in CODE_SET:
                        c["unknown_code"] += 1
                        defect_rows.append((code, ch.id, src_label, tcode, value, extra, "code is not in the corpus"))
                        continue
                    if extra:
                        c["dated"] += 1
                        dated_rows.append((code, ch.id, src_label, tcode, value, extra))
                    k = key_of(value)
                    if (tcode, k) in sec_at:
                        tci, tsi = sec_at[(tcode, k)]
                        srefs.append((src, tcode, value, tci, tsi))
                        c["to_section"] += 1
                    elif (tcode, k) in chap_at:
                        crefs.append((src, tcode, value, chap_at[(tcode, k)]))
                        c["to_chapter"] += 1
                    else:
                        dangling.append((ci, src, tcode, value))
                        dangling_rows.append((code, ch.id, src_label, tcode, value, extra))
                        c["dangling"] += 1
            sec_refs.append(srefs)
            chap_refs.append(crefs)
        code_dups = [d for d in dups if d[0] == code]
        c["sections"] = sum(len(ch.sections) for ch in chapters)
        c["chapters"] = len(chapters)
        c["duplicate_labels"] = len(code_dups)
        per_code[code] = dict(c)
        tot.update(c)
        write_gen(gen / f"{code}.lean", code, name, chapters)
        write_check(chk / f"{code}.lean", code, name, chapters, sec_refs, chap_refs, dangling, code_dups)

    counts["references_tagged"] = tot["tagged"]
    counts["references_checked"] = tot["to_section"] + tot["to_chapter"] + tot["dangling"]
    counts["references_to_section"] = tot["to_section"]
    counts["references_to_chapter"] = tot["to_chapter"]
    counts["references_dangling"] = tot["dangling"]
    counts["links_with_empty_target"] = tot["empty_target"]
    counts["links_to_unknown_code"] = tot["unknown_code"]
    counts["links_with_date_suffix"] = tot["dated"]
    counts["duplicate_section_labels"] = len(dups)
    counts["per_code"] = per_code

    def dump(name, header, rows):
        with open(res / name, "w", newline="") as f:
            w = csv.writer(f)
            w.writerow(header)
            w.writerows(rows)

    dump("dangling-refs.csv", ["code", "chapter", "section", "target_code", "target", "link_suffix"], dangling_rows)
    dump("link-defects.csv", ["code", "chapter", "section", "target_code", "target", "link_suffix", "defect"], defect_rows)
    dump("dated-links.csv", ["code", "chapter", "section", "target_code", "target", "link_suffix"], dated_rows)
    dump("leftover-files.csv", ["code", "file", "bytes"], noncanon)
    dump("chapters-sharing-a-number.csv", ["code", "chapter", "file", "title"], chap_dups)
    dump("anomalies.csv", ["code", "file", "anchor", "anomaly"], anomalies)
    dup_rows = []
    kinds = collections.Counter()
    for code, label, (c1, s1), (c2, s2) in dups:
        a, b = corpus[code][c1].sections[s1], corpus[code][c2].sections[s2]
        if c1 != c2:
            kind = "in another chapter of the same number"
        elif a.note or b.note:
            kind = "the text says which version each is"
        else:
            kind = "no note in the text"
        kinds[kind] += 1
        dup_rows.append(
            (code, label, kind, corpus[code][c1].file, a.heading, a.note, corpus[code][c2].file, b.heading, b.note)
        )
    dump(
        "duplicate-sections.csv",
        ["code", "label", "kind", "file_1", "heading_1", "note_1", "file_2", "heading_2", "note_2"],
        dup_rows,
    )
    counts["duplicate_section_labels_by_kind"] = dict(kinds)
    (res / "counts.json").write_text(json.dumps(counts, indent=2) + "\n")

    lines = ["-- Generated by tools/generate.py. Do not edit."]
    lines += [f"import TxLaw.Gen.{c}" for c, _ in CODES]
    lines += ["", "namespace TxLaw", "", "/-- Every code's chapters, in chapter order. -/", "def corpus : Code → List Chapter"]
    lines += [f"  | .{c} => Gen.{c}.chapters" for c, _ in CODES]
    lines += ["", "end TxLaw", ""]
    (root / "TxLaw" / "Corpus.lean").write_text("\n".join(lines))
    write_summary(root / "TxLaw" / "Check.lean", counts)

    print(json.dumps({k: v for k, v in counts.items() if k != "per_code"}, indent=2))


def write_summary(path, counts):
    codes = [c for c, _ in CODES]

    def per_code(name):
        return "[" + ", ".join(f"Check.{c}.{name}" for c in codes) + "]"

    def simp_set(name):
        return ", ".join(f"Check.{c}.{name}" for c in codes)

    n_s, n_c = counts["references_to_section"], counts["references_to_chapter"]
    n_d, n_dup = counts["references_dangling"], counts["duplicate_section_labels"]
    out = ["-- Generated by tools/generate.py. Do not edit."]
    out += [f"import TxLaw.Check.{c}" for c in codes]
    out += [
        "",
        "/-!",
        "# The whole corpus at once",
        "",
        "Each code's check module proves four facts about that code's references.",
        "This file joins them, and ties the published counts to the Lean data.",
        "-/",
        "",
        "namespace TxLaw",
        "",
        "def allCodes : List Code := [" + ", ".join("." + c for c in codes) + "]",
        "",
        "/-- Every tagged reference to a section, by citing code and citing chapter. -/",
        f"def sectionRefs : List (List (List SecRef)) := {per_code('sectionRefs')}",
        "",
        "/-- Every tagged reference to a chapter, by citing code and citing chapter. -/",
        f"def chapterRefs : List (List (List ChapRef)) := {per_code('chapterRefs')}",
        "",
        "/-- Every tagged reference that names nothing, by citing code. -/",
        f"def dangling : List (List Dangling) := {per_code('dangling')}",
        "",
        f"/-- All {n_s:,} tagged section references in Texas statutes name a section that exists,",
        "at the place in its code that the reference records. Checked by the kernel. -/",
        "theorem section_references_resolve :",
        "    sectionRefs.all (·.all (·.all (SecRef.ok corpus))) = true := by",
        "  simp only [sectionRefs, List.all_cons, List.all_nil, Bool.and_self,",
        f"    {simp_set('sectionRefs_resolve')}]",
        "",
        f"/-- All {n_c:,} tagged chapter references name a chapter that exists. -/",
        "theorem chapter_references_resolve :",
        "    chapterRefs.all (·.all (·.all (ChapRef.ok corpus))) = true := by",
        "  simp only [chapterRefs, List.all_cons, List.all_nil, Bool.and_self,",
        f"    {simp_set('chapterRefs_resolve')}]",
        "",
        f"/-- The {n_d} dangling references name no section and no chapter of the code they point to. -/",
        "theorem dangling_references_name_nothing :",
        "    dangling.all (·.all (Dangling.absent corpus)) = true := by",
        "  simp only [dangling, List.all_cons, List.all_nil, Bool.and_self,",
        f"    {simp_set('dangling_absent')}]",
        "",
        "/-! ### The same results in `lean-law-core`'s terms -/",
        "",
        "/-- Every tagged section reference names a provision of the shared model. -/",
        "theorem section_references_resolve_core :",
        "    ∀ code ∈ sectionRefs, ∀ chunk ∈ code, ∀ r ∈ chunk, LawCore.Has (coreCorpus corpus) r.code r.key := by",
        "  intro code hcode chunk hchunk r hr",
        "  have h := List.all_eq_true.1 section_references_resolve code hcode",
        "  exact hasSection_iff_core.1 (SecRef.resolves (List.all_eq_true.1 (List.all_eq_true.1 h chunk hchunk) r hr))",
        "",
        "/-- Every tagged chapter reference names a part of the shared model. -/",
        "theorem chapter_references_resolve_core :",
        "    ∀ code ∈ chapterRefs, ∀ chunk ∈ code, ∀ r ∈ chunk, LawCore.HasPart (coreCorpus corpus) r.code r.key := by",
        "  intro code hcode chunk hchunk r hr",
        "  have h := List.all_eq_true.1 chapter_references_resolve code hcode",
        "  exact hasChapter_iff_core.1 (ChapRef.resolves (List.all_eq_true.1 (List.all_eq_true.1 h chunk hchunk) r hr))",
        "",
        f"/-- The {n_d} dangling references name nothing in the shared model either. -/",
        "theorem dangling_references_name_nothing_core :",
        "    ∀ code ∈ dangling, ∀ d ∈ code,",
        "      ¬ LawCore.Has (coreCorpus corpus) d.code d.key ∧ ¬ LawCore.HasPart (coreCorpus corpus) d.code d.key := by",
        "  intro code hcode d hd",
        "  have h := Dangling.nowhere (List.all_eq_true.1 (List.all_eq_true.1 dangling_references_name_nothing code hcode) d hd)",
        "  exact ⟨fun x => h.1 (hasSection_iff_core.2 x), fun x => h.2 (hasChapter_iff_core.2 x)⟩",
        "",
        "/-! ## Executable checks",
        "",
        "`#guard` runs a test when the file is compiled. These are computed, not proved:",
        "they tie the counts in `results/counts.json` to the data above, and confirm that",
        "every stored key is `keyOf` of its label. -/",
        "",
        "private def total (xs : List Nat) : Nat := xs.foldl (· + ·) 0",
        "",
        f"#guard total (allCodes.map fun c => (corpus c).length) == {counts['chapters']}",
        f"#guard total (allCodes.map fun c => total ((corpus c).map (·.sections.length))) == {counts['sections']}",
        "#guard total (allCodes.map fun c => total ((corpus c).map fun ch => total (ch.sections.map (·.subdivisions))))"
        f" == {counts['subdivisions']}",
        f"#guard total (sectionRefs.map fun c => total (c.map (·.length))) == {n_s}",
        f"#guard total (chapterRefs.map fun c => total (c.map (·.length))) == {n_c}",
        f"#guard total (dangling.map (·.length)) == {n_d}",
        "#guard total [" + ", ".join(f"Check.{c}.duplicates.length" for c in codes) + f"] == {n_dup}",
        "#guard allCodes.all fun c => (corpus c).all fun ch =>",
        "  keyOf ch.id == ch.key && ch.sections.all fun s => keyOf s.label == s.key",
        "",
        "end TxLaw",
        "",
    ]
    path.write_text("\n".join(out))


def chunked(items, n=400):
    for i in range(0, len(items), n):
        yield items[i : i + n]


def write_gen(path, code, name, chapters):
    out = [
        "-- Generated by tools/generate.py from the official HTML. Do not edit.",
        "import TxLaw.Model",
        "",
        f"/-! {name} ({code}): {len(chapters)} chapters, "
        f"{sum(len(c.sections) for c in chapters)} sections. -/",
        "",
        "set_option maxRecDepth 100000",
        "",
        f"namespace TxLaw.Gen.{code}",
        "",
    ]
    for ci, ch in enumerate(chapters):
        out.append(f"/-- {ch.file}: {ch.title.replace('-/', '- /')} -/")
        out.append(f"def c{ci} : Chapter := ⟨{hexkey(ch.id)}, {lean_str(ch.id)}, {lean_str(ch.title)}, [")
        rows = [
            f"  ⟨{hexkey(s.label)}, {lean_str(s.label)}, {lean_str(s.heading)}, {s.subs}⟩" for s in ch.sections
        ]
        out.append(",\n".join(rows) + "]⟩")
        out.append("")
    out.append(f"/-- The {name}, chapter by chapter. -/")
    out.append("def chapters : List Chapter := [")
    names = [f"c{ci}" for ci in range(len(chapters))]
    out.append(",\n".join("  " + ", ".join(g) for g in chunked(names, 12)) + "]")
    out += ["", f"end TxLaw.Gen.{code}", ""]
    path.write_text("\n".join(out))


def write_check(path, code, name, chapters, sec_refs, chap_refs, dangling, dups):
    n_s = sum(len(r) for r in sec_refs)
    n_c = sum(len(r) for r in chap_refs)
    out = [
        "-- Generated by tools/generate.py from the official HTML. Do not edit.",
        "import TxLaw.Corpus",
        "",
        f"/-! References tagged in the {name} ({code}): {n_s} to a section, {n_c} to a chapter, "
        f"{len(dangling)} that name nothing. -/",
        "",
        "set_option maxRecDepth 100000",
        "",
        f"namespace TxLaw.Check.{code}",
        "",
    ]
    s_names, c_names = [], []
    for ci, ch in enumerate(chapters):
        if sec_refs[ci]:
            s_names.append(f"s{ci}")
            out.append(f"/-- Chapter {ch.id}: references to a section. -/")
            out.append(f"def s{ci} : List SecRef := [")
            out.append(
                ",\n".join(
                    f"  ⟨{src}, .{t}, {hexkey(v)}, {tci}, {tsi}⟩" for src, t, v, tci, tsi in sec_refs[ci]
                )
                + "]"
            )
            out.append("")
        if chap_refs[ci]:
            c_names.append(f"h{ci}")
            out.append(f"/-- Chapter {ch.id}: references to a chapter. -/")
            out.append(f"def h{ci} : List ChapRef := [")
            out.append(",\n".join(f"  ⟨{src}, .{t}, {hexkey(v)}, {tci}⟩" for src, t, v, tci in chap_refs[ci]) + "]")
            out.append("")

    def name_list(defname, typ, names):
        out.append(f"def {defname} : List (List {typ}) := [")
        out.append(",\n".join("  " + ", ".join(g) for g in chunked(names, 12)) + "]")
        out.append("")

    name_list("sectionRefs", "SecRef", s_names)
    name_list("chapterRefs", "ChapRef", c_names)
    out.append("/-- References whose target is neither a section nor a chapter of the code they name. -/")
    out.append("def dangling : List Dangling := [")
    out.append(
        ",\n".join(
            f"  ⟨{ci}, {src}, .{t}, {hexkey(v)}⟩ /- {chapters[ci].id} -> {t} {v.replace('-/', '- /')} -/"
            for ci, src, t, v in dangling
        )
        + "]"
    )
    out.append("")
    out.append("/-- Section labels that occur twice in this code, with both positions. -/")
    out.append("def duplicates : List Duplicate := [")
    out.append(
        ",\n".join(
            f"  ⟨{hexkey(label)}, {c1}, {s1}, {c2}, {s2}⟩ /- {label.replace('-/', '- /')} -/"
            for _, label, (c1, s1), (c2, s2) in dups
        )
        + "]"
    )
    out.append("")
    out += [
        f"/-- Each of the {n_s} section references names a section that is where the reference says. -/",
        "theorem sectionRefs_resolve : sectionRefs.all (·.all (SecRef.ok corpus)) = true := by",
        "  decide +kernel",
        "",
        f"/-- Each of the {n_c} chapter references names a chapter that is where the reference says. -/",
        "theorem chapterRefs_resolve : chapterRefs.all (·.all (ChapRef.ok corpus)) = true := by",
        "  decide +kernel",
        "",
        f"/-- Each of the {len(dangling)} dangling references names no section and no chapter of its target code. -/",
        "theorem dangling_absent : dangling.all (Dangling.absent corpus) = true := by",
        "  decide +kernel",
        "",
        f"/-- Each of the {len(dups)} duplicate labels is at two different places in this code. -/",
        f"theorem duplicates_real : duplicates.all (Duplicate.ok (corpus .{code})) = true := by",
        "  decide +kernel",
        "",
        f"end TxLaw.Check.{code}",
        "",
    ]
    path.write_text("\n".join(out))


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]).resolve())
