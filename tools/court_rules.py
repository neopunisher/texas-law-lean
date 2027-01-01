#!/usr/bin/env python3
"""Split the Texas court-rule PDFs into individual rules and write their structure as Lean.

    python3 -I tools/court_rules.py <project root>

Reads   data/raw/court-rules/<SET>.pdf     (from txcourts.gov/rules-forms/rules-standards/)
        TxLaw/Gen/<CODE>.lean               where each statute section and chapter is
Writes  data/derived/text/<SET>.jsonl       one line per rule: label, heading, text
        TxLaw/CourtRulesData/<SET>.lean     the rules of a set and the citations in them
        TxLaw/CourtRulesData/Check.lean     the kernel's checks of those citations
        results/court-rules.json            counts, and every citation that names nothing

After this, `tools/show.py TRCP 4` prints Rule 4 of the Texas Rules of Civil Procedure.

Needs pdftotext (poppler). Two-column pages are split at their gutter and read
left column first. The splitter is a pattern: check a rule against the PDF
before relying on its text.

How a rule heading is told from a wrapped line that begins "Rule 47 above":
the table of contents is cut (the text starts at the last heading of the first
rule), and of the lines shaped like a heading only the longest run in rising
rule order is kept, taking the earliest line where there is a choice.

Citations are found by pattern in the text. A citation that names no code
("Chapter 33", "§ 22.004" after "the Code") is not seen.
"""
import collections
import json
import pathlib
import re
import subprocess
import sys

# name; heading pattern (after leading blanks); the heading line must go on as a title
SETS = collections.OrderedDict([
    ("TRCP", ("Texas Rules of Civil Procedure",
              r"(?:RULE\s+(\d+[a-z]?(?:\.\d+)?)\.?|(\d+[a-z])\.(?=\s+[A-Z]{4}))")),
    ("TRAP", ("Texas Rules of Appellate Procedure", r"Rule\s+(\d+[a-z]?)\.")),
    ("TRE", ("Texas Rules of Evidence", r"Rule\s+(\d+)\.")),
    ("TRJA", ("Texas Rules of Judicial Administration", r"Rule\s+(\d+[a-z]?)\.")),
    ("TDRPC", ("Texas Disciplinary Rules of Professional Conduct", 
               # rule 1.04 is headed "1.04 Fees (Effective March 1, 2005)", without the word
               r"(?:Rule\s+(\d\.\d\d)\.?|(\d\.\d\d)(?=\s+[A-Z].*\(Effective))")),
    ("TRDP", ("Texas Rules of Disciplinary Procedure", r"(\d{1,2}\.\d{2})\.")),
    # "Canon 1: Upholding the Integrity ..." -- the canons put a colon after the number
    ("CJC", ("Texas Code of Judicial Conduct", r"(Canon\s+\d[A-Z]?)[.:]?")),
    # "Rule 1. General Provisions" heads a group; the rules are "1.1   Applicability of These
    # Rules. These rules govern ...", at the left margin, heading and text on one line
    ("BYPASS", ("Rules for judicial bypass of parental notification", r"(\d\.\d{1,2})(?=\s{2})")),
    ("JUDGE_DISCIPLINE", ("Disciplinary rules for judges and judicial candidates", r"Rule\s+(\d+[a-z]?)\.")),
    ("EFILE_CRIM", ("Statewide rules governing electronic filing in criminal cases", r"Rule\s+(\d+(?:\.\d+)?)\.?")),
])
# the number of the first rule of each set, where it is not "1"
FIRST_RULE = {"TRE": "101", "TDRPC": "1.01", "TRDP": "1.01", "CJC": "Canon 1", "BYPASS": "1.1", "EFILE_CRIM": "1.1"}
# sets whose rule lines carry heading and text together, and where the heading ends
INLINE_HEADINGS = {"BYPASS": r"(.+?\.)", "TRDP": r"(.+?[.:])"}
# sets whose dotted numbers inside a rule ("190.2", "4.1") are subsections of it
DOTTED_SUBS = {"TRCP", "TRAP", "TRJA"}
# headings that gather rules numbered under them ("RULE 500. GENERAL RULES" over 500.1, ...)
GROUP_HEAD = {"TRCP": r"RULE\s+(5\d\d)\.\s+[A-Z]", "BYPASS": r"(?:Rule|RULE)\s+(\d)\.\s+[A-Z]"}
# what follows the rules in a PDF and is not one of them
END_MARK = {"TRAP": "APPENDIX TO THE TEXAS RULES OF APPELLATE PROCEDURE"}
PAGE_LINE = re.compile(r"^\s*(?:Page\s+\d+|\d{1,3}|TEXAS RULES OF CIVIL PROCEDURE)\s*$")
REPEAL_NOTE = re.compile(r"(?is)\[RULES?\b[^\]]{0,100}?(?:Repealed|Suspended|Renumbered)[^\]]*\]"
                         r"|(?m:^)\s*RULES?\s+\d+[a-z]?\.\s+Repealed[^\]\n]*\]")


def split_columns(page):
    lines = page.split("\n")
    long_lines = [l for l in lines if len(l.rstrip()) > 60]
    if len(long_lines) < 8:
        return lines
    best, best_hits = None, 0
    for c in range(30, min(110, max(len(l) for l in long_lines))):
        hits = sum(1 for l in long_lines if len(l) > c + 2 and l[c - 1:c + 2].strip() == "")
        if hits > best_hits:
            best, best_hits = c, hits
    # a real gutter is blank in almost every long line, with text on both sides
    both = sum(1 for l in long_lines if best and l[:best].strip() and l[best:].strip())
    if not best or best_hits < 0.85 * len(long_lines) or both < 0.5 * len(long_lines):
        return lines
    left = [l[:best].rstrip() for l in lines]
    right = [l[best:].rstrip() for l in lines]
    return left + right


def text_lines(pdf):
    out = subprocess.run(["pdftotext", "-layout", str(pdf), "-"], capture_output=True, text=True, check=True).stdout
    lines = []
    for page in out.split("\f"):
        lines.extend(split_columns(page))
    return lines


def order_key(label):
    """(major, letter, minor): the order rule numbers are printed in."""
    m = re.match(r"(?:Canon\s+)?(\d+)([a-zA-Z]?)(?:\.(\d+))?", label)
    return (int(m.group(1)), m.group(2), int(m.group(3) or 0))


def like_a_title(heading):
    """Most of the longer words are capitalized, as in a title and not in a sentence."""
    words = [w for w in re.findall(r"[A-Za-z][A-Za-z’'-]*", heading) if len(w) > 3]
    return int(sum(w[0].isupper() for w in words) * 10 >= len(words) * 7)


def rising_run(marks):
    """The longest subsequence of marks in strictly rising rule order. Where there is a choice,
    the one with more lines that read as titles, then the earliest."""
    keys = [order_key(m[1]) for m in marks]
    n = len(marks)
    best = [(0, 0)] * n                  # (rules, titles) of the best run starting here
    for i in range(n - 1, -1, -1):
        tail = max((best[j] for j in range(i + 1, n) if keys[j] > keys[i]), default=(0, 0))
        best[i] = (1 + tail[0], like_a_title(marks[i][2]) + tail[1])
    want, last, out = max(best, default=(0, 0)), None, []
    for i in range(n):
        if want[0] and best[i] == want and (last is None or keys[i] > last):
            out.append(marks[i])
            last = keys[i]
            want = (want[0] - 1, want[1] - like_a_title(marks[i][2]))
    return out


def split_rules(lines, key, pattern):
    """The rules of one set, in printed order, and the headings that are not rules."""
    margin = "" if key == "BYPASS" else r"\s*"
    head = re.compile(r"^" + margin + pattern + r"(?:\s+(.*\S))?\s*$")
    if key in END_MARK:
        for i, l in enumerate(lines):
            if l.strip() == END_MARK[key] and i > len(lines) // 2:
                lines = lines[:i]
                break
    marks = []
    for i, l in enumerate(lines):
        m = head.match(l)
        if not m or "....." in l or len(l.strip()) >= 140:
            continue
        groups = [g for g in m.groups()]
        label, heading = next(g for g in groups[:-1] if g), (groups[-1] or "").strip()
        label = " ".join(label.split())
        # a title, not the rest of a sentence that happens to begin with a rule number
        if heading and not re.match(r"[A-Z\[\"“]|\(Repealed", heading):
            continue
        if not heading and key in ("TDRPC", "TRDP"):
            continue
        marks.append((i, label, heading))
    # the table of contents comes first; the rules begin at the last heading of the first rule
    start = max(i for i, m in enumerate(marks) if m[1] == FIRST_RULE.get(key, "1"))
    marks = rising_run(marks[start:])
    rules = []
    for k, (i, label, heading) in enumerate(marks):
        end = marks[k + 1][0] if k + 1 < len(marks) else len(lines)
        body = lines[i + 1:end]
        if key == "TRCP":
            # a title in capitals that runs onto a second line
            while body and (not body[0].strip() or (body[0].strip() == body[0].strip().upper()
                            and body[0].startswith("      ") and re.search(r"[A-Z]{3}", body[0])
                            and not re.match(r"\s*(\[|RULE|PART|SECTION|\d)", body[0]))):
                if body[0].strip():
                    heading += " " + body[0].strip()
                body = body[1:]
        if key == "TRAP":
            # a title that runs onto more lines, up to the first subsection
            first_sub = next((j for j, x in enumerate(body[:5])
                              if re.match(r"\s*(" + re.escape(label) + r"\.1\b|\(a\))", x)), None)
            if first_sub:
                heading = " ".join([heading] + [x.strip() for x in body[:first_sub]
                                                if x.strip() and not PAGE_LINE.match(x)])
                body = body[first_sub:]
        first_line = ""
        # "1.8   Duties of Attorneys Ad Litem. An attorney ad litem must ..." -- the heading
        # ends at its first period; what follows on the line is the start of the text
        cut = key in INLINE_HEADINGS and re.match(INLINE_HEADINGS[key] + r"\s+(\S.*)$", heading)
        if cut and len(cut.group(1)) < 90:
            heading, first_line = cut.group(1), cut.group(2)
        text = "\n".join(x.strip() for x in ([first_line] if first_line else []) + body
                         if x.strip() and not PAGE_LINE.match(x))
        rules.append({"label": label, "heading": heading, "text": text})
    labels = {r["label"] for r in rules}
    named = {m.group(1) for l in lines if key in GROUP_HEAD for m in [re.match(r"\s*" + GROUP_HEAD[key], l)] if m}
    groups = sorted((g for g in named if g + ".1" in labels), key=int)
    placeholders, out = [], []
    for r in rules:
        r["group"] = next((g for g in groups if r["label"].startswith(g + ".")), "")
        if groups:                             # a group's heading is not part of the rule before it
            r["text"] = "\n".join(x for x in r["text"].split("\n") if not (
                (m := re.match(GROUP_HEAD[key], x)) and m.group(1) in groups and x == x.strip()
                and (key == "BYPASS" and len(x) < 60 or x == x.upper())))
        if r["label"] in groups:
            continue
        elif re.match(r"\(?Repealed", r["heading"].lstrip("(")) or "(Repealed" in r["heading"]:
            placeholders.append(r["label"])    # a repeal note, not a rule
        else:
            out.append(r)
    return out, groups, placeholders


# ---------------------------------------------------------------- statute citations

CODE_WORDS = collections.OrderedDict([
    ("CP", [r"Civil Practices? (?:and|&) Remedies Code", r"Civ\.\s*Prac\.\s*&\s*Rem\.\s*Code"]),
    ("CR", [r"Code of Criminal Procedure", r"Code Crim\.\s*Proc\."]),
    ("FA", [r"Family Code", r"Fam\.\s*Code"]),
    ("GV", [r"Government Code", r"Gov[’']t\.?\s*Code"]),
    ("PE", [r"Penal Code"]),
    ("PR", [r"Property Code", r"Prop\.\s*Code"]),
    ("ES", [r"Estates Code", r"Est\.\s*Code"]),
    ("HS", [r"Health and Safety Code", r"Health\s*&\s*Safety Code"]),
    ("ED", [r"Education Code", r"Educ\.\s*Code"]),
    ("EL", [r"Election Code", r"Elec\.\s*Code"]),
    ("FI", [r"Finance Code", r"Fin\.\s*Code"]),
    ("BC", [r"Business (?:and|&) Commerce Code", r"Bus\.\s*&\s*Com\.\s*Code"]),
    ("BO", [r"Business Organizations Code", r"Bus\.\s*Orgs?\.\s*Code"]),
    ("IN", [r"Insurance Code", r"Ins\.\s*Code"]),
    ("LA", [r"Labor Code", r"Lab\.\s*Code"]),
    ("LG", [r"Local Government Code", r"Loc(?:al|\.)\s*Gov[’']t\.?\s*Code"]),
    ("TX", [r"Tax Code"]),
    ("TN", [r"Transportation Code", r"Transp\.\s*Code"]),
    ("HR", [r"Human Resources Code", r"Hum\.\s*Res\.\s*Code"]),
    ("OC", [r"Occupations Code", r"Occ\.\s*Code"]),
])
# longer names first, so "Local Government Code" is not read as "Government Code"
NAME_ALT = sorted((p for ps in CODE_WORDS.values() for p in ps), key=len, reverse=True)
NAME = r"(?i:(?:" + "|".join(p.replace(" ", r"\s+") for p in NAME_ALT) + r"))"
NUM = r"\d+[A-Z]?(?:[.-]\d+[A-Z]?(?![a-z]))*"
PAREN = r"(?:\([A-Za-z0-9-]{1,6}\)(?:-\([A-Za-z0-9-]{1,6}\))?)*"      # "51.014(d)-(f)"
ITEM = r"(?:" + NUM + r"|\.\d+)" + PAREN                         # "§§ 51.801-.807"
SEP = r"(?:\s*,\s*(?:and\s+|or\s+)?|\s+(?:and|or|to|through)\s+|\s*[–-]\s*(?=\.?\d+))"
NUMS = ITEM + r"(?:" + SEP + r"(?:§§?\s*)?" + ITEM + r")*"
KIND = r"(?P<kind>(?i:subsections?|sections?|chapters?|articles?|art\.|ch\.)|§§?)"
# "section 17.003, Civil Practice and Remedies Code", "Chapter 92, Subchapter B of the Texas Property Code"
BEFORE_NAME = re.compile(
    KIND + r"\s*(?P<nums>" + NUMS + r")(?:\s*,\s*Subchapter\s+[A-Z],?)?,?\s+(?:of\s+(?:the\s+)?)?(?:V\.T\.C\.A\.,\s+)?(?:Texas\s+|Tex\.\s+)?"
    r"(?P<name>" + NAME + r")")
# "Government Code § 22.004", "Family Code chapter 33", "Tex. Fam. Code §§ 33.003(l), 33.004(c)"
AFTER_NAME = re.compile(
    r"(?P<name>" + NAME + r")(?:\s+Ann\.)?,?\s+" + KIND + r"\s*(?P<nums>" + NUMS + r")")
CONSTITUTION = re.compile(
    r"Article\s+([IVX]+),\s+Section\s+(\d+(?:-[a-z])?),?\s+of\s+the\s+Texas\s+Constitution")
ROMAN = {"I": 1, "II": 2, "III": 3, "IV": 4, "V": 5, "VI": 6, "VII": 7, "VIII": 8, "IX": 9, "X": 10,
         "XI": 11, "XII": 12, "XV": 15, "XVI": 16}


def code_of_name(name):
    name = " ".join(name.split())
    for code, pats in sorted(CODE_WORDS.items(), key=lambda kv: -max(map(len, kv[1]))):
        if any(re.fullmatch(p.replace(" ", r"\s+"), name, re.I) for p in pats):
            return code
    raise KeyError(name)


# "the following sections of the Penal Code: (A) section 19.02 (murder); (B) section ..."
NAMED_LIST = re.compile(
    r"(?:sections|provisions)\s+(?:of|under)\s+(?:the\s+)?(?:Texas\s+|Tex\.\s+)?(?P<name>" + NAME + r")\s*:"
    r"(?P<body>.{0,900}?)(?=\.\s+(?:\([a-z]\)|[A-Z][a-z])|\.?\s*$)")
UNDER_LIST = re.compile(r"under\s+(?:Texas\s+|Tex\.\s+)(?P<name>" + NAME + r")\s*:"
                        r"(?P<body>.{0,900}?)(?=\.\s+(?:\([a-z]\)|[A-Z][a-z])|\.?\s*$)")
LISTED = re.compile(r"(?i)\b(section|chapter|article)s?\s+(" + NUM + r")")


def numbers(nums):
    """The numbers a citation prints: both ends of a range, and ".807" after "51.801" as 51.807."""
    out, chapter = [], ""
    plain = re.sub(r"\([A-Za-z0-9-]{1,6}\)", " ", nums)
    for tok in re.findall(r"\.\d+|" + NUM, plain):
        ends = re.fullmatch(r"(\d+[A-Z]?\.\d+[A-Z]?)-(\d+[A-Z]?\.\d+[A-Z]?)", tok)
        for one in ends.groups() if ends else [tok]:           # "15.011-15.017" names both ends
            if one.startswith("."):
                one = chapter + one
            elif "." in one:
                chapter = one.split(".")[0]
            out.append(one)
    return out


def statute_citations(flat):
    """(kind, code, number, offset) for every citation that names its code. `kind` is what the
    text calls it: "chapter" or "section" (an article of a code is a section here)."""
    out, taken = [], []
    for rx in (BEFORE_NAME, AFTER_NAME):
        for m in rx.finditer(flat):
            span = (m.start("nums"), m.end("nums"))
            if any(a < span[1] and span[0] < b for a, b in taken):
                continue
            taken.append(span)
            kind = "chapter" if m.group("kind").lower().startswith("ch") else "section"
            for num in numbers(m.group("nums")):
                out.append((kind, code_of_name(m.group("name")), num, m.start()))
    for rx in (NAMED_LIST, UNDER_LIST):
        for m in rx.finditer(flat):
            for x in LISTED.finditer(m.group("body")):
                span = (m.start("body") + x.start(2), m.start("body") + x.end(2))
                if any(a < span[1] and span[0] < b for a, b in taken):
                    continue
                taken.append(span)
                kind = "chapter" if x.group(1).lower() == "chapter" else "section"
                out.append((kind, code_of_name(m.group("name")), x.group(2), span[0]))
    for m in CONSTITUTION.finditer(flat):
        out.append(("section", "CN", f"{ROMAN[m.group(1)]}.{m.group(2)}", m.start()))
    return sorted(out, key=lambda c: c[3])


# ---------------------------------------------------------------- rule citations

SET_WORDS = [
    ("TRCP", r"T\.R\.C\.P\.|(?:Texas\s+)?Rules?\s+of\s+Civil\s+Procedure|Tex\.\s*R\.\s*Civ\.\s*P\.|TEX\.\s*R\.\s*CIV\.\s*P\."),
    ("TRAP", r"(?:Texas\s+)?Rules?\s+of\s+Appellate\s+Procedure|Tex\.\s*R\.\s*App\.\s*P\.|TEX\.\s*R\.\s*APP\.\s*P\."),
    ("TRE", r"(?:Texas\s+)?Rules?\s+of\s+(?:Civil\s+|Criminal\s+)?Evidence|Tex\.\s*R\.\s*Evid\.|TEX\.\s*R\.\s*EVID\."),
    ("TRJA", r"(?:Texas\s+)?Rules?\s+of\s+Judicial\s+Administration|Tex\.\s*R\.\s*Jud\.\s*Admin\.|TEX\.\s*R\.\s*JUD\.\s*ADMIN\."),
    ("TDRPC", r"(?:Texas\s+)?Disciplinary\s+Rules?\s+of\s+Professional\s+Conduct|Tex\.\s*Disciplinary\s*R\.\s*Prof[’']?l?\.?\s*Conduct|TEX\.\s*DISCIPLINARY\s*R\.\s*PROF[’']?L?\.?\s*CONDUCT"),
    ("TRDP", r"(?:Texas\s+)?Rules?\s+of\s+Disciplinary\s+Procedure|Tex\.\s*R\.\s*Disciplinary\s+P\."),
    ("CJC", r"(?:Texas\s+)?Code\s+of\s+Judicial\s+Conduct"),
    # rules of other bodies: not checked here
    (None, r"(?:Federal\s+)?Rules?\s+of\s+(?:Criminal)\s+Procedure|Federal\s+Rules?\s+of\s+[A-Z][a-z]+(?:\s+Procedure)?"
           r"|Fed\.\s*R\.\s*[A-Z][a-z]+\.(?:\s*P\.)?|FED\.\s*R\.\s*[A-Z]+\.(?:\s*P\.)?|State\s+Bar\s+Rules|MODEL\s+RULES[^.;]{0,30}"),
]
SET_ALT = "|".join(f"(?P<s{i}>{p})" for i, (_, p) in enumerate(SET_WORDS))
RNUM = r"\d+(?:\.\d+)*[A-Za-z]?(?![A-Za-z0-9])(?:-\d+(?:\.\d+)*[a-z]?(?![A-Za-z0-9]))?"
RPAREN = r"(?:\([A-Za-z0-9]{1,5}\))*"
RITEM = RNUM + RPAREN
# a number that is a period of time, an amount or a date is not the next rule of a list
NOT_UNIT = r"(?!\s*(?:days?|months?|years?|hours?|minutes?|percent|%|of\s+the\s+(?:Family|Government)))"
RSEP = r"(?:\s*,\s*(?:and\s+|or\s+|and/or\s+)?|\s+(?:and|or|to|through|and/or)\s+|\s*[–—]\s*)"
RLIST = RITEM + r"(?:" + RSEP + r"(?=\d)" + RITEM + NOT_UNIT + r")*"
RULE_CITE = re.compile(r"\b(?P<kw>(?:R|r)ules?|RULES?)\s+(?P<list>" + RLIST + r")")
# "Rule of Civil Procedure 296", "Tex. R. Civ. P. 91a", "Texas Rule of Evidence 503(d)"
NAMED_CITE = re.compile(r"(?:" + SET_ALT + r")\s+(?P<list>" + RLIST + r")")
SET_BEFORE = re.compile(r"(?:" + SET_ALT + r")\s*,?\s*$")
SET_AFTER = re.compile(r"^\s*,?\s*(?:(?:of|in)\s+(?:Part\s+[IVX]+\s+of\s+)?(?:the\s+)?|\()?(?:" + SET_ALT + r")")
HISTORICAL = re.compile(r"(?i)(?:\b(?:former|prior|previous|repealed|repeal of|old)\b"
                        r"(?:\s+(?:provisions|subdivisions?|paragraphs?|sections?)[()\w,.\s]{0,30}?\bof)?"
                        r"\s*(?:(?:Texas|Tex\.|Criminal|Civil|Appellate)\s+)?"
                        r"|\b(?:Other|Related)\s+)$")


def set_of_match(m):
    for i, (s, _) in enumerate(SET_WORDS):
        if m.group(f"s{i}") is not None:
            return s
    raise ValueError(m.group(0))


def rule_citations(flat, own):
    """(set, number, sub, offset) for each rule named. `set` is None for rules of another body;
    historical mentions ("former Rule 98a") are left out. `number` is as printed."""
    out, taken = [], []

    def items(lst):
        parts = []
        for tok in re.findall(RNUM, re.sub(r"\([A-Za-z0-9]{1,5}\)", " ", lst)):
            first, dash, last = tok.partition("-")
            # "Rule 215-2b" is subsection 2b of rule 215; "Rules 500-507" names both ends
            if dash and order_key(re.sub(r"[A-Za-z]+$", "", last)) < order_key(re.sub(r"[A-Za-z]+$", "", first)):
                last = ""
            parts.extend(x for x in (first, last) if x)
        return parts

    for m in NAMED_CITE.finditer(flat):
        span = (m.start("list"), m.end("list"))
        taken.append(span)
        if HISTORICAL.search(flat[max(0, m.start() - 30):m.start()]):
            continue
        for num in items(m.group("list")):
            out.append((set_of_match(m), num, m.start()))
    for m in RULE_CITE.finditer(flat):
        span = (m.start("list"), m.end("list"))
        if any(a < span[1] and span[0] < b for a, b in taken):
            continue
        before = flat[max(0, m.start() - 90):m.start()]
        if HISTORICAL.search(before):
            continue
        after = SET_AFTER.match(flat[m.end():m.end() + 100])
        prior = SET_BEFORE.search(before)
        target = set_of_match(after) if after else set_of_match(prior) if prior else own
        lst = m.group("list")
        if m.group("kw").lower() == "rule":        # one rule; "Rule 5, 30 days" is not a list
            lst = re.match(RITEM + r"(?:\s+(?:and|or)\s+" + RITEM + NOT_UNIT + r")?", lst).group(0)
        for num in items(lst):
            out.append((target, num, m.start()))
    return sorted(out, key=lambda c: c[2])


# where comments on a rule begin; what they name is often a rule as it once was
COMMENT = re.compile(r"(?m)^\s*(?:Notes and Comments|Notes? and Comment|COMMENTS?:?\s*$|Comments?:?\s*$|"
                     r"Comment to \d{4}|Explanatory statement accompanying)")


def resolve_rule(target, num, labels, subs):
    """(label, sub): the rule a printed number names, and the subsection within it ("" if none).
    None if there is no such rule, or no such subsection."""
    if num in labels[target]:
        return num, ""
    if re.sub(r"[A-Z]$", "", num) in labels[target]:       # "Rule 2.17E": paragraph E of rule 2.17
        return re.sub(r"[A-Z]$", "", num), ""
    parts = num.split(".")
    if len(parts) > 1 and target in DOTTED_SUBS:
        sub = parts[0] + "." + re.sub(r"[A-Za-z]$", "", parts[1])
        for base in (parts[0],):
            if base in labels[target] and sub in subs[target].get(base, ()):
                return base, sub
    return None


def subsections(key, rule):
    """The dotted subsection numbers printed at the start of a line of a rule: "190.2"."""
    if key not in DOTTED_SUBS or "." in rule["label"]:
        return []
    head = r"(?:Rule\s+)?" if key == "TRJA" else ""
    found = re.findall(r"(?m)^\s*" + head + "(" + re.escape(rule["label"]) + r"\.\d+)\.?(?=\s|$)", rule["text"])
    return list(dict.fromkeys(found))


# ---------------------------------------------------------------- the corpus

def key_of(label):
    """TxLaw.keyOf: the upper-cased bytes as one big-endian number."""
    return int.from_bytes(label.upper().encode(), "big")


def corpus(root):
    """code -> (sections: key -> (chapter index, section index), chapters: key -> chapter index),
    first occurrence, read from TxLaw/Gen (the order the kernel sees)."""
    out = {}
    for f in (root / "TxLaw" / "Gen").glob("*.lean"):
        secs, chaps, ci, si = {}, {}, -1, 0
        for line in open(f):
            m = re.match(r"def c(\d+) : Chapter := ⟨(0x[0-9A-F]+|\d+),", line)
            if m:
                ci, si = int(m.group(1)), 0
                chaps.setdefault(int(m.group(2), 0), ci)
                continue
            m = re.match(r"\s+⟨(0x[0-9A-F]+|\d+), \"", line)
            if m:
                secs.setdefault(int(m.group(1), 0), (ci, si))
                si += 1
        out[f.stem] = (secs, chaps)
    return out


# Citations that name nothing, each read against the rule, the PDF and the statutes.
# `where` says whether the words are the rule's own or a comment printed under it.
STALE = {
    ("TRCP", "166a", "CP", "10.006"):
        "Stale, in the 1997 comment (\"Tex Civ. Prac. & Rem. Code §§ 9.001-10.006\"). "
        "CPRC § 10.006 was repealed by H.B. 16, 89th Leg., 2nd C.S., § 12.10(1); chapter 10 now "
        "ends at § 10.005.",
    ("TRCP", "201", "CP", "20.002"):
        "Stale, in the 1999 comment (\"Rule 201.2 is based on Section 20.002 of the Civil Practice "
        "and Remedies Code\"). The state's file for chapter 20 holds only § 20.001, so this is not a "
        "parse fault. When § 20.002 left the code is not established here: no downloaded session law "
        "repeals it, and § 20.001's source note does not say.",
    ("TRCP", "216", "GV", "51.604"):
        "Stale, in the 1990 comment (additional jury fees, \"e.g., Texas Government Code § 51.604\"). "
        "Gov't Code § 51.604 was repealed by S.B. 41, 87th Leg., effective January 1, 2022.",
    ("TRCP", "308a", "FA", "14"):
        "Stale, in the rule's own words, twice (\"as provided under Chapter 14, Family Code\"). The "
        "Family Code was recodified in 1995 (Acts 1995, 74th Leg., ch. 20), which replaced the "
        "title that held chapter 14 with Title 5. Motions to enforce child support and possession "
        "orders are now in chapter 157 (§ 157.001).",
    ("TRE", "412", "CR", "38.872"):
        "A misprint in the 2025 comment: \"article 38.872\" for art. 38.372, \"Evidence of Victim's "
        "Past Sexual Behavior\", added by S.B. 535, 89th Leg., the bill the comment names.",
}

# the same for citations of rules
MISSING = {
    ("TRCP", "18a", "TRCP", "528"): "Stale, in a comment: Rule 528 was among Rules 523-591, repealed in 2013.",
    ("TRCP", "18b", "TRCP", "528"): "Stale, in a comment: Rule 528 was among Rules 523-591, repealed in 2013.",
    ("TRCP", "21", "TRCP", "72"): "History, in a comment: Rule 72 was consolidated into Rule 21.",
    ("TRCP", "21", "TRCP", "73"): "History, in a comment: Rule 73 was consolidated into Rule 21.",
    ("TRCP", "75b", "TRCP", "379"): "Stale, in the rule's own words (paragraph (b)): there is no Rule 379; "
        "the rules on the record on appeal moved to the Rules of Appellate Procedure.",
    ("TRCP", "500.9", "TRCP", "500.10"): "A misnumbering in the comment to 500.9: \"New Rule 500.10\". "
        "Part V has no Rule 500.10.",
    ("TRCP", "510.19", "TRCP", "501.5"): "Defect in the rule's own words (510.19(e)): notice is to be served "
        "\"using a method approved under Rule 501.5\". Rule 501 ends at 501.4, \"Service of Papers "
        "Other Than Citation\".",
    ("TRAP", "28", "TRAP", "283"): "A misprint in a comment: \"New Rule 283\" for 28.3 (checked on the page image).",
    ("TRAP", "28", "TRAP", "28.2"): "History, in comments: Rule 28.2 is repealed, as the 2023 comment says.",
    ("TRE", "101", "TRE", "1101"): "History, in a comment: Rule 1101 of the former Rules of Criminal Evidence.",
    ("TDRPC", "1.05", "TRE", "5.03"): "Stale, in 1.05(a) and its comment: \"Rule 5.03 of the Texas "
        "Rules of Criminal Evidence\". Those rules were merged into the Texas Rules of Evidence; the "
        "lawyer-client privilege is Rule 503.",
    ("TDRPC", "3.01", "TDRPC", "11"): "Not a citation of these rules: the comment means Federal Rule of Civil "
        "Procedure 11, named in the sentence before.",
}

# ---------------------------------------------------------------- Lean

def lean_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def hexkey(label):
    return f"0x{key_of(label):X}"


def chunks(out, name, typ, items, size=200):
    """def <name> : List (List <typ>), in pieces the elaborator takes without deep recursion."""
    parts = [items[i:i + size] for i in range(0, len(items), size)]
    for k, part in enumerate(parts):
        out.append(f"def {name}{k} : List {typ} := [")
        out.append(",\n".join("  " + x for x in part) + "]")
        out.append("")
    out.append(f"def {name} : List (List {typ}) := [" + ", ".join(f"{name}{k}" for k in range(len(parts))) + "]")
    out.append("")


def write_set(path, key, name, rules, refs):
    out = ["-- Generated by tools/court_rules.py from the official PDF. Do not edit.",
           "import TxLaw.CourtRulesData.Model", "",
           f"/-! {name} ({key}): {len(rules)} rules, and the citations in them. -/", "",
           "set_option maxRecDepth 100000", "", f"namespace TxLaw.CourtRulesData.Gen.{key}", "",
           "/-- The rules, in printed order: key, number, heading, subsection keys, lettered or",
           "numbered paragraphs, key of the heading they are gathered under (0 if none). -/",
           "def rules : List CourtRule := ["]
    rows = []
    for r in rules:
        subs = "[" + ", ".join(hexkey(s) for s in r["subs"]) + "]"
        group = hexkey(r["group"]) if r["group"] else 0
        rows.append(f"  ⟨{hexkey(r['label'])}, {lean_str(r['label'])}, {lean_str(r['heading'])}, {subs}, "
                    f"{r['paragraphs']}, {group}⟩")
    out.append(",\n".join(rows) + "]")
    out.append("")
    chunks(out, "ruleRefs", "RuleRef", refs["rule"])
    chunks(out, "groupRefs", "GroupRef", refs["group"])
    chunks(out, "missingRules", "MissingRule", refs["missing"])
    chunks(out, "sectionRefs", "SecRef", refs["sec"])
    chunks(out, "chapterRefs", "ChapRef", refs["chap"])
    chunks(out, "dangling", "Dangling", refs["dangling"])
    out.append(f"end TxLaw.CourtRulesData.Gen.{key}")
    path.write_text("\n".join(out) + "\n")


def write_check(path, keys, report):
    out = ["-- Generated by tools/court_rules.py. Do not edit."]
    out += [f"import TxLaw.CourtRulesData.{k}" for k in keys]
    out += ["import TxLaw.Corpus", "", "/-!",
            "# The court rules' citations, checked by the kernel", "",
            "For each set of rules: every citation of a rule that is taken to resolve names a rule",
            "(and, where it prints a dotted subsection, a subsection) that is there; every other rule",
            "citation names nothing; and every statute citation that names its code names a section or",
            "chapter of the corpus, or is listed as naming none.", "-/", "",
            "set_option maxRecDepth 100000", "", "namespace TxLaw.CourtRulesData", "",
            "/-- Each set's rules. -/", "def sets : RuleSet → List CourtRule"]
    out += [f"  | .{k} => Gen.{k}.rules" for k in keys]
    out.append("")
    for k in keys:
        g = f"Gen.{k}"
        out += [
            f"theorem {k}_keys_match : {g}.rules.all (fun r => keyOf r.label == r.key) = true := by",
            "  decide +kernel",
            f"theorem {k}_rule_refs_resolve : {g}.ruleRefs.all (·.all (RuleRef.ok sets)) = true := by",
            "  decide +kernel",
            f"theorem {k}_group_refs_resolve : {g}.groupRefs.all (·.all (GroupRef.ok sets)) = true := by",
            "  decide +kernel",
            f"theorem {k}_missing_rules_absent : {g}.missingRules.all (·.all (MissingRule.absent sets)) = true := by",
            "  decide +kernel",
            f"theorem {k}_section_refs_resolve : {g}.sectionRefs.all (·.all (SecRef.ok corpus)) = true := by",
            "  decide +kernel",
            f"theorem {k}_chapter_refs_resolve : {g}.chapterRefs.all (·.all (ChapRef.ok corpus)) = true := by",
            "  decide +kernel",
            f"theorem {k}_dangling_name_nothing : {g}.dangling.all (·.all (Dangling.absent corpus)) = true := by",
            "  decide +kernel", ""]

    def total(field):
        return sum(v.get(field, 0) for v in report.values() if isinstance(v, dict))

    def add(name, field):
        parts = " + ".join(f"count Gen.{k}.{field}" for k in keys)
        out.append(f"#guard {parts} == {name}")

    out += ["/-! The counts in results/court-rules.json, recomputed from the data. -/", "",
            "private def count {α} (xs : List (List α)) : Nat := xs.foldl (fun n x => n + x.length) 0", "",
            "#guard " + " + ".join(f"Gen.{k}.rules.length" for k in keys) + f" == {total('rules')}"]
    add(total("rule_refs"), "ruleRefs")
    add(total("group_refs"), "groupRefs")
    add(total("rule_refs_missing"), "missingRules")
    add(total("resolved_sections"), "sectionRefs")
    add(total("resolved_chapters"), "chapterRefs")
    add(total("not_found"), "dangling")
    out += ["", "/-! The stale statute citations, by name. -/", ""]
    for f in report["citation_faults"]:
        k, code, num = f["set"], f["code"], f["target"]
        rid = re.sub(r"[^A-Za-z0-9]", "_", f["rule"])
        tid = re.sub(r"[^A-Za-z0-9]", "_", num)
        name = f"{k}_{rid}_cites_missing_{code}_{tid}"
        if f"theorem {name} " in "\n".join(out):
            continue
        out += [f"/-- {k} rule {f['rule']} cites {code} {num}: no section and no chapter of that code has that",
                "number. -/",
                f"theorem {name} :",
                f"    ¬ HasSection corpus .{code} {hexkey(num)} ∧ ¬ HasChapter corpus .{code} {hexkey(num)} :=",
                f"  Dangling.nowhere (d := ⟨0, 0, .{code}, {hexkey(num)}⟩) (by decide +kernel)", ""]
    out.append("end TxLaw.CourtRulesData")
    path.write_text("\n".join(out) + "\n")


def main(root):
    raw = root / "data" / "raw" / "court-rules"
    out = root / "data" / "derived" / "text"
    gen = root / "TxLaw" / "CourtRulesData"
    out.mkdir(parents=True, exist_ok=True)
    gen.mkdir(parents=True, exist_ok=True)
    codes = corpus(root)

    split = collections.OrderedDict()
    extra = {}
    for key, (name, pattern) in SETS.items():
        pdf = raw / f"{key}.pdf"
        if not pdf.exists():
            continue
        rules, groups, placeholders = split_rules(text_lines(pdf), key, pattern)
        for r in rules:
            r["subs"] = subsections(key, r)
            r["paragraphs"] = len(re.findall(r"(?m)^\s*\([A-Za-z0-9]{1,4}\)\s", r["text"]))
        split[key] = rules
        extra[key] = {"group_headings": groups, "repeal_notes": placeholders}
        with open(out / f"{key}.jsonl", "w") as f:
            for r in rules:
                f.write(json.dumps({"label": r["label"], "chapter": "", "file": pdf.name,
                                    "heading": r["heading"], "text": r["text"], "source": name}) + "\n")

    labels = {k: {r["label"]: i for i, r in enumerate(v)} for k, v in split.items()}
    subs = {k: {r["label"]: set(r["subs"]) for r in v} for k, v in split.items()}
    report = collections.OrderedDict()
    faults, missing = [], []
    for key, rules in split.items():
        c = collections.Counter(rule_refs=0, group_refs=0, rule_refs_missing=0, statute_citations=0, resolved=0,
                                resolved_sections=0, resolved_chapters=0, not_found=0)
        refs = {"rule": [], "group": [], "missing": [], "sec": [], "chap": [], "dangling": []}
        for src, r in enumerate(rules):
            text = REPEAL_NOTE.sub(" ", r["heading"] + "\n" + r["text"])
            cm = COMMENT.search(text)
            flat = " ".join(text.split())
            if key == "TDRPC":                 # the PDF sets "1.02" as "1. 02" in places
                flat = re.sub(r"(?<![\d.])(\d)\. (0\d)(?!\d)", r"\1.\2", flat)
            comment_at = len(" ".join(text[:cm.start()].split())) if cm else len(flat)
            for target, num, pos in rule_citations(flat, key):
                if target is None or target not in labels:
                    c["rule_refs_other_bodies"] += 1
                    continue
                hit = resolve_rule(target, num, labels, subs)
                if not hit and num in extra[target]["group_headings"]:
                    c["group_refs"] += 1
                    first = next(i for i, x in enumerate(split[target]) if x["group"] == num)
                    refs["group"].append(f"⟨{src}, .{target}, {hexkey(num)}, {first}⟩")
                    continue
                c["rule_refs"] += 1
                if hit:
                    label, sub = hit
                    refs["rule"].append(f"⟨{src}, .{target}, {hexkey(label)}, {labels[target][label]}, "
                                        f"{hexkey(sub) if sub else 0}⟩")
                else:
                    c["rule_refs"] -= 1
                    c["rule_refs_missing"] += 1
                    base, _, minor = num.partition(".")
                    if minor and target in DOTTED_SUBS and base in labels[target]:
                        full = base + "." + re.sub(r"[a-z]$", "", minor.split(".")[0])
                        refs["missing"].append(f"⟨{src}, .{target}, {hexkey(base)}, {hexkey(full)}⟩")
                    else:
                        refs["missing"].append(f"⟨{src}, .{target}, {hexkey(num)}, 0⟩")
                    missing.append({"set": key, "rule": r["label"], "target_set": target, "target": num,
                                    "in_comment": pos >= comment_at,
                                    "reason": MISSING.get((key, r["label"], target, num), "not yet read"),
                                    "words": flat[max(0, pos - 60):pos + 80]})
            for kind, code, num, pos in statute_citations(flat):
                c["statute_citations"] += 1
                secs, chaps = codes[code]
                k = key_of(num)
                order = (("chap", chaps), ("sec", secs)) if kind == "chapter" else (("sec", secs), ("chap", chaps))
                for what, table in order:
                    if k in table:
                        c["resolved"] += 1
                        if what == "sec":
                            c["resolved_sections"] += 1
                            refs["sec"].append(f"⟨{src}, .{code}, {hexkey(num)}, {table[k][0]}, {table[k][1]}⟩")
                        else:
                            c["resolved_chapters"] += 1
                            refs["chap"].append(f"⟨{src}, .{code}, {hexkey(num)}, {table[k]}⟩")
                        break
                else:
                    c["not_found"] += 1
                    refs["dangling"].append(f"⟨0, {src}, .{code}, {hexkey(num)}⟩")
                    faults.append({"set": key, "rule": r["label"], "code": code, "target": num,
                                   "in_comment": pos >= comment_at,
                                   "reason": STALE.get((key, r["label"], code, num), "not yet read")})
        write_set(gen / f"{key}.lean", key, SETS[key][0], rules, refs)
        report[key] = {"name": SETS[key][0], "rules": len(rules), **c, **extra[key]}
    report["citation_faults"] = faults
    report["missing_rule_refs"] = missing
    write_check(gen / "Check.lean", list(split), report)
    (root / "results" / "court-rules.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({k: v for k, v in report.items() if isinstance(v, dict)}, indent=2))
    print(len(faults), "statute citations name no section or chapter;",
          len(missing), "rule citations name no rule")
    unread = [f for f in faults + missing if f["reason"] == "not yet read"]
    for f in unread:
        print("NOT YET READ", f)


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]).resolve())
