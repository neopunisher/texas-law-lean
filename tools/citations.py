#!/usr/bin/env python3
"""Reference statistics beyond the tagged links. Executable checks, not proofs.

    python3 -I tools/citations.py <project root>

Writes to results/:
  reference-stats.json            every count below
  plain-citation-faults.csv       citations in plain words whose section or chapter does not exist
  link-word-mismatch.csv          links that point at a different code than the words name
  internal-ref-faults.csv         "Subsection (c)" and the like, where the section has no such part
  other-instruments.csv           what citations outside the corpus name (federal law, repealed codes, ...)
  most-cited-sections.csv         in-degree over tagged links
  most-cited-chapters.csv
  code-to-code.csv                tagged links from each code to each code
  amendment-years.csv             sections by the year of their latest amending Act
  most-amended-sections.csv
  bills-by-sections-touched.csv
  future-effective.csv            amendments whose effective date is after the run date

The finders are patterns. A fault row is a candidate to read, not a verdict.
"""
import collections
import csv
import datetime
import html
import importlib.util
import json
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("generate", HERE / "generate.py")
generate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(generate)

PARA = re.compile(r'<p style="text-indent:(\d+)ex;"[^>]*>(.*?)</p>', re.S)
NOTE = re.compile(r'<p class="left">(.*?)</p>', re.S)
LINK = re.compile(
    r'<a [^>]*GetStatute\.aspx\?Code=([A-Za-z0-9]*)&(?:amp;)?Value=[^"]*"[^>]*>(.*?)</a>', re.S | re.I
)

CODE_NAMES = {
    "Agriculture Code": "AG", "Alcoholic Beverage Code": "AL", "Business & Commerce Code": "BC",
    "Business and Commerce Code": "BC", "Business Organizations Code": "BO",
    "Civil Practice and Remedies Code": "CP", "Civil Practice & Remedies Code": "CP",
    "Code of Criminal Procedure": "CR", "Education Code": "ED", "Election Code": "EL",
    "Estates Code": "ES", "Family Code": "FA", "Finance Code": "FI", "Government Code": "GV",
    "Health and Safety Code": "HS", "Health & Safety Code": "HS", "Human Resources Code": "HR",
    "Insurance Code": "IN", "Labor Code": "LA", "Local Government Code": "LG",
    "Natural Resources Code": "NR", "Occupations Code": "OC", "Parks and Wildlife Code": "PW",
    "Parks & Wildlife Code": "PW", "Penal Code": "PE", "Property Code": "PR",
    "Special District Local Laws Code": "SD", "Tax Code": "TX", "Transportation Code": "TN",
    "Utilities Code": "UT", "Water Code": "WA",
}
NAME_RE = "|".join(re.escape(n) for n in sorted(CODE_NAMES, key=len, reverse=True))
TAIL_CODE = re.compile(r"^(?:\([^)]{1,12}\))*,?\s*(?:of the\s+)?(?:Texas\s+)?(" + NAME_RE + r")\b")
TAIL_SAME = re.compile(r"^(?:\([^)]{1,12}\))*,?\s*of this (?:code|chapter|subchapter|title|subtitle|part)\b")
TAIL_OTHER = re.compile(
    r"^(?:\s*\([^)]{1,12}\))*(?:,\s*(?:of\s+)?(?:the\s+)?([A-Z][A-Za-z&'.\- ]{2,70}?(?:Code|Act|Statutes|Rules|Constitution|Laws?)\b(?: of \d{4})?)"
    r"|,\s*(Chapter|Article|Title|Part|Acts|General Laws|Subchapter|Section)\b"
    r"|\s+of\s+(?:the|that|such|those|an?)\b)"
)
FEDERAL_BEFORE = re.compile(r"(U\.S\.C\.(?:A\.)?|\bUSC\b|C\.F\.R\.|\bCFR\b|\bTAC\b|T\.A\.C\.|Code of Federal Regulations|United States Code|Stat\.)\s*$")
FORMER_BEFORE = re.compile(r"\b(former|formerly|repealed)\b[^.;:]{0,45}$", re.I)
AS_EXISTED = re.compile(r"as (?:that|the|this|it|those) (?:law|section|sections|chapter|article|subchapter|code|provision)?\s*existed|as it existed|before its repeal|prior to its repeal|as repealed|as that law existed", re.I)
ROMAN = re.compile(r"^[ivxl]{2,}$")
SESSION_LAW_BEFORE = re.compile(r"\bSections?\s+\d+[A-Za-z]?(?:\([^)]*\))*(?:\s*(?:,|and|or)\s*\d+[A-Za-z]?(?:\([^)]*\))*)*,\s*$")
ANY_CODE = re.compile(NAME_RE)
SUBSECTIONED = re.compile(r"^\s*Sec\.\s*\d+[A-Za-z]?\.", re.M)
SEC_ITEM = re.compile(r"(?:\x01([A-Z0-9]*):)?(\d+[A-Z]?\.\d+[A-Z]?)\x02?")
CHAP_ITEM = re.compile(r"(?:\x01([A-Z0-9]*):)?(\d+[A-Z]?)\x02?(?![\d.])")
SEP = re.compile(r"(?:\([A-Za-z0-9\-]{1,6}\))*(?:\s*,\s*(?:and|or)\s+|\s*,\s*|\s+(?:and|or|through|to)\s+|\s*-\s*)")
LABELS = re.compile(r"^((?:\([A-Za-z0-9]+(?:-[A-Za-z0-9]+)?\)\s*)+)")
ONE_LABEL = re.compile(r"\(([A-Za-z0-9]+(?:-[A-Za-z0-9]+)?)\)")
INTERNAL = re.compile(
    r"\b(Subsections?|Subdivisions?|Paragraphs?|Subparagraphs?)\s+"
    r"((?:\([A-Za-z0-9]+(?:-[A-Za-z0-9]+)?\))+(?:(?:\s*,\s*(?:and|or)\s+|\s*,\s*|\s+(?:and|or|through|to)\s+|\s*-\s*)"
    r"(?:\([A-Za-z0-9]+(?:-[A-Za-z0-9]+)?\))+)*)"
)
QUALIFIED = re.compile(
    r"^\s*(?:,|of|or|and)?\s*(?:of\s+)?(?:Subsection|Subdivision|Paragraph|Section|Sections|Article|Sec\.|Art\.|Chapter|Rule)\s*[\(\dA-Z\x01]"
    r"|^\s*(?:,\s*)?of\s+(?:that|such|the|those|another|each)\b"
)
ACT = re.compile(r"Acts (\d{4}), (\d+)(?:st|nd|rd|th) Leg\.(?:, ([^,;]*?(?:R\.S\.|C\.S\.)))?(?:, [Cc]h\. (\d+))?(?: \(([HS])\.(B|J\.R)\. (\d+)\))?")
EFF = re.compile(r"eff\. ([A-Z][a-z]{2,8})\.? (\d{1,2}), (\d{4})")
MONTHS = {m: i + 1 for i, m in enumerate(
    ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"])}

NO_DEFAULT = {"CN", "CV", "I1", "WL"}  # collections of Acts: a bare "Section 3" is a section of the Act


def flat(fragment):
    return " ".join(html.unescape(re.sub(r"<[^>]+>", "", fragment)).split())


def marked(fragment):
    """Paragraph text in which a linked number N to code C reads \\x01C:N\\x02."""
    f = LINK.sub(lambda m: "\x01" + m.group(1).upper() + ":" + re.sub(r"<[^>]+>", "", m.group(2)) + "\x02", fragment)
    return flat(f)


def unmark(s):
    return re.sub(r"\x01[A-Z0-9]*:|\x02", "", s)


def items_at(text, pos, item_re):
    """A list of citation items starting at pos: [(link code or None, value)], and where it ends."""
    out = []
    while True:
        m = item_re.match(text, pos)
        if not m:
            break
        out.append((m.group(1), m.group(2)))
        pos = m.end()
        sep = SEP.match(text, pos)
        if not sep or not item_re.match(text, sep.end()):
            break
        pos = sep.end()
    return out, pos


def structure(paras, heading):
    """Paths of the lettered and numbered parts of a section, and each paragraph's own path."""
    paths, own, stack = set(), [], []
    for k, (indent, text) in enumerate(paras):
        if k == 0:
            i = text.find(heading) if heading else -1
            if i >= 0:
                text = text[i + len(heading):].lstrip(". ")
            else:
                m0 = re.match(r"^(?:Sec|Art)\.\s*\S+\s+.*?\.\s+(?=\()", text)
                text = text[m0.end():] if m0 else re.sub(r"^(Sec|Art)\.\s*\S+\s*", "", text)
        m = LABELS.match(text)
        if m:
            labs = ONE_LABEL.findall(m.group(1))
            popped = []
            while stack and stack[-1][0] >= indent:
                popped.append(stack.pop())
            # "(c)(1) ..." followed, further in, by "(2) ...": (2) is a sibling of (1)
            while stack and stack[-1][0] % 1 > 0.001 and label_type(stack[-1][1]) == label_type(labs[0]):
                stack.pop()
            # "(c)(1) ..." followed at the same indent by "(2) ...": (2) is still under (c)
            combined = [e for e in reversed(popped) if indent <= e[0] < indent + 0.5]
            if len(combined) > 1 and label_type(combined[0][1]) != label_type(labs[0]):
                for e in combined:
                    if label_type(e[1]) == label_type(labs[0]):
                        break
                    stack.append(e)
            base = (stack[-1][0] + 0.01) if stack and stack[-1][0] >= indent else indent
            for j, lab in enumerate(labs):
                indent_j = base + j * 0.01
                stack.append((indent_j, lab))
                paths.add(tuple(l for _, l in stack))
            own.append(tuple(l for _, l in stack))
            continue
            for j, lab in enumerate(ONE_LABEL.findall(m.group(1))):
                stack.append((indent + j * 0.01, lab))
                paths.add(tuple(l for _, l in stack))
        own.append(tuple(l for _, l in stack))
    return paths, own


def label_type(lab):
    if lab[0].isdigit():
        return "digit"
    return "upper" if lab[0].isupper() else "lower"


def split_refs(body):
    """'(e)(1)-(6)' -> [('e','1'), ('e','6')];  '(i)(2) or (j)' -> [('i','2'), ('j',)]."""
    out, prev = [], None
    for chunk in re.findall(r"(?:\([A-Za-z0-9]+(?:-[A-Za-z0-9]+)?\))+", body):
        chain = tuple(ONE_LABEL.findall(chunk))
        if prev:
            # a later item continues the list at the level whose labels look like its own:
            # the level of the item just named if that matches, else the highest that does
            t = label_type(chain[0])
            if len(chain) == 1 and label_type(prev[-1]) == t:
                at = len(prev) - 1
            else:
                at = next((d for d in range(len(prev)) if label_type(prev[d]) == t), None)
            if at:
                chain = prev[:at] + chain
        out.append(chain)
        prev = chain
    return out


RESERVED = re.compile(r"\breserved\b|\bexpired\b", re.I)


def missing_part(chain, paths, parents):
    """The first step of chain that the section does not have, or None.
    Below the top level a step counts as missing only if its parent is laid
    out as separate paragraphs; a list run into the sentence is not seen."""
    if chain[:1] not in paths:
        # "(i) ..., (ii) ..." run into a sentence is a list, not a subsection
        return None if ROMAN.match(chain[0]) else 1
    for k in range(1, len(chain)):
        if chain[: k + 1] in paths:
            continue
        return k + 1 if chain[:k] in parents else None
    return None


def main(root, today):
    res = root / "results"
    corpus = generate.load_corpus(root, [], [])
    sec_at, chap_at = set(), set()
    for code, chapters in corpus.items():
        for ch in chapters:
            chap_at.add((code, ch.id.upper()))
            for s in ch.sections:
                sec_at.add((code, s.label.upper()))

    c = collections.Counter()
    plain_faults, mismatch, internal_faults = [], [], []
    others = collections.Counter()
    in_sec, in_chap, matrix = collections.Counter(), collections.Counter(), collections.Counter()
    latest_year, n_acts, bills, future = collections.Counter(), [], collections.Counter(), []
    never = 0

    for code, _ in generate.CODES:
        for ch in corpus[code]:
            for s in ch.sections:
                # --- tagged link graph
                for tcode, value, _ in s.refs:
                    if not value:
                        continue
                    matrix[(code, tcode)] += 1
                    if (tcode, value.upper()) in sec_at:
                        in_sec[(tcode, value.upper())] += 1
                    elif (tcode, value.upper()) in chap_at:
                        in_chap[(tcode, value.upper())] += 1

                paras_html, notes_html = generate.paragraphs(s.html)
                paras = [(int(i), flat(p)) for i, p in paras_html]
                paras = [(i, t) for i, t in paras if t]
                mparas = [marked(p) for _, p in paras_html]
                mparas = [t for t in mparas if t]

                # --- citations in words
                para_codes = [{CODE_NAMES[n] for n in ANY_CODE.findall(unmark(t))} for t in mparas]
                section_codes = set().union(*para_codes) if para_codes else set()
                for text in mparas:
                    for m in re.finditer(r"\b(Sections?|Articles?|Chapters?)\s+(?=\x01|\d)", text):
                        word = m.group(1).lower()
                        is_chap = word.startswith("chapter")
                        items, end = items_at(text, m.end(), CHAP_ITEM if is_chap else SEC_ITEM)
                        if not items:
                            continue
                        kind = "chapter" if is_chap else "section"
                        tail = text[end:end + 110]
                        before = unmark(text[max(0, m.start() - 40):m.start()])
                        named = TAIL_CODE.match(unmark(tail))
                        if FEDERAL_BEFORE.search(before):
                            target, why = None, "federal or administrative citation"
                        elif FORMER_BEFORE.search(before) or AS_EXISTED.search(unmark(tail)):
                            target, why = None, "called former or repealed in the text"
                        elif is_chap and SESSION_LAW_BEFORE.search(before):
                            target, why = None, "chapter of a session law"
                        elif named:
                            target, why = CODE_NAMES[named.group(1)], ""
                        elif TAIL_SAME.match(unmark(tail)):
                            target, why = code, ""
                        else:
                            o = TAIL_OTHER.match(unmark(tail))
                            if o:
                                target, why = None, "names another instrument"
                                others[(o.group(1) or o.group(2) or "of the/that ...").strip()] += len(items)
                            elif code in NO_DEFAULT:
                                target, why = None, "bare number in a collection of Acts"
                            elif word.startswith("article") and code != "CR":
                                target, why = None, "bare article number outside the Code of Criminal Procedure"
                            else:
                                target, why = code, ""
                        for link_code, value in items:
                            c[f"{kind}_citations"] += 1
                            tagged = link_code is not None
                            c[f"{kind}_citations_{'tagged' if tagged else 'untagged'}"] += 1
                            if tagged and named and link_code and link_code != CODE_NAMES[named.group(1)]:
                                c["link_points_at_a_different_code_than_the_words"] += 1
                                mismatch.append((code, ch.id, s.label, kind, value, named.group(1), CODE_NAMES[named.group(1)], link_code,
                                                 unmark(text[max(0, m.start() - 60):end + 60])))
                            if tagged:
                                continue
                            if target is None:
                                c[f"untagged_{kind}_skipped: {why}"] += 1
                                continue
                            index = chap_at if is_chap else sec_at
                            if (target, value.upper()) in index:
                                c[f"untagged_{kind}_resolved"] += 1
                            elif not named and any((oc, value.upper()) in index for oc in section_codes):
                                # the code is named elsewhere in the section (a lead-in, or the end of a list)
                                c[f"untagged_{kind}_resolved_in_a_code_the_section_names"] += 1
                            else:
                                c[f"untagged_{kind}_faults"] += 1
                                plain_faults.append((code, ch.id, s.label, kind, target, value,
                                                     "named" if named else "same code assumed",
                                                     unmark(text[max(0, m.start() - 70):end + 50])))

                # --- references to parts of the same section
                paths, own = structure(paras, s.heading)
                parents = {p[:-1] for p in paths if len(p) > 1}
                if code in NO_DEFAULT or any(SUBSECTIONED.match(t) for _, t in paras[1:]):
                    c["internal_refs_in_articles_divided_into_sections_not_checked"] += sum(
                        len(INTERNAL.findall(t)) for _, t in paras)
                    paras = []
                for (indent, text), here in zip(paras, own):
                    for m in INTERNAL.finditer(text):
                        word = m.group(1).lower().rstrip("s")
                        if RESERVED.search(text[m.end():m.end() + 30]):
                            continue
                        before_i = text[max(0, m.start() - 60):m.start()]
                        if QUALIFIED.match(text[m.end():m.end() + 60]) or re.search(
                                r"(Section|Article|Sec\.|Art\.)\s+\d[\w.]*(\([^)]*\))*\s+(except|other than|and|or|but)\s+(those of|under|by|for)?\s*$", before_i):
                            c["internal_refs_pointing_elsewhere_not_checked"] += 1
                            continue
                        for chain in split_refs(m.group(2)):
                            c[f"internal_{word}_refs"] += 1
                            if word == "subsection":
                                ok = missing_part(chain, paths, parents) is None
                            else:
                                ok = any(missing_part(here[:d] + chain, paths, parents) is None
                                         for d in range(len(here), -1, -1))
                            if not ok:
                                c[f"internal_{word}_faults"] += 1
                                internal_faults.append((code, ch.id, s.label, word,
                                                        "".join(f"({x})" for x in chain),
                                                        " ".join("".join(f"({x})" for x in p) for p in sorted(paths) if len(p) == 1)[:80],
                                                        text[max(0, m.start() - 70):m.end() + 50]))

                # --- amendment history, from the source notes
                note = " ".join(flat(n) for n in notes_html)
                acts = ACT.findall(note)
                if acts:
                    latest_year[max(int(a[0]) for a in acts)] += 1
                    n_acts.append((len(acts), code, s.label, s.heading))
                    for year, leg, sess, chap, hs, kind, num in acts:
                        if num:
                            bills[(int(leg), (sess or "").strip(), f"{hs}.{kind} {num}", int(year))] += 1
                else:
                    never += 1
                for mon, day, year in EFF.findall(note):
                    mm = MONTHS.get(mon[:3])
                    if mm:
                        try:
                            d = datetime.date(int(year), mm, int(day))
                        except ValueError:
                            continue
                        if d > today:
                            future.append((d.isoformat(), code, s.label, s.heading))

    def dump(name, header, rows):
        with open(res / name, "w", newline="") as f:
            w = csv.writer(f)
            w.writerow(header)
            w.writerows(rows)

    dump("plain-citation-faults.csv",
         ["code", "chapter", "section", "kind", "target_code", "target", "how_code_was_found", "context"], plain_faults)
    dump("link-word-mismatch.csv",
         ["code", "chapter", "section", "kind", "target", "words_say", "words_code", "link_code", "context"], mismatch)
    dump("internal-ref-faults.csv",
         ["code", "chapter", "section", "kind", "cited_part", "parts_the_section_has", "context"], internal_faults)
    dump("other-instruments.csv", ["named", "citations"], others.most_common(300))
    dump("most-cited-sections.csv", ["code", "section", "tagged_references_in"],
         [(k[0], k[1], v) for k, v in in_sec.most_common(200)])
    dump("most-cited-chapters.csv", ["code", "chapter", "tagged_references_in"],
         [(k[0], k[1], v) for k, v in in_chap.most_common(200)])
    codes = [x for x, _ in generate.CODES]
    dump("code-to-code.csv", ["from\\to"] + codes, [[a] + [matrix[(a, b)] for b in codes] for a in codes])
    dump("amendment-years.csv", ["year_of_latest_act", "sections"], sorted(latest_year.items()))
    dump("most-amended-sections.csv", ["acts_in_source_note", "code", "section", "heading"],
         sorted(n_acts, reverse=True)[:200])
    dump("bills-by-sections-touched.csv", ["legislature", "session", "bill", "year", "source_note_entries"],
         [(k[0], k[1], k[2], k[3], v) for k, v in bills.most_common(200)])
    dump("future-effective.csv", ["effective", "code", "section", "heading"], sorted(set(future)))

    total_sections = sum(len(ch.sections) for chs in corpus.values() for ch in chs)
    cited = len(in_sec)
    stats = collections.OrderedDict()
    stats["run_date"] = today.isoformat()
    stats["sections"] = total_sections
    stats["citations_in_words"] = {k: v for k, v in sorted(c.items()) if not k.startswith("internal")}
    stats["internal_references"] = {k: v for k, v in sorted(c.items()) if k.startswith("internal")}
    stats["graph"] = {
        "sections_cited_at_least_once": cited,
        "sections_never_cited_by_a_tagged_link": total_sections - cited,
        "chapters_cited_at_least_once": len(in_chap),
        "links_within_the_same_code": sum(v for (a, b), v in matrix.items() if a == b),
        "links_to_another_code": sum(v for (a, b), v in matrix.items() if a != b),
    }
    stats["amendments"] = {
        "sections_with_no_Act_in_their_source_note": never,
        "sections_last_amended_2025": latest_year.get(2025, 0),
        "sections_last_amended_2015_or_later": sum(v for y, v in latest_year.items() if y >= 2015),
        "sections_last_amended_before_2000": sum(v for y, v in latest_year.items() if y < 2000),
        "distinct_bills_cited": len(bills),
        "amendments_effective_after_run_date": len(set(future)),
    }
    (res / "reference-stats.json").write_text(json.dumps(stats, indent=2) + "\n")
    print(json.dumps(stats, indent=2))


if __name__ == "__main__":
    day = datetime.date.fromisoformat(sys.argv[2]) if len(sys.argv) > 2 else datetime.date.today()
    main(pathlib.Path(sys.argv[1]).resolve(), day)
