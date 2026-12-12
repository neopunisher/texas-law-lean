#!/usr/bin/env python3
"""Check citations of a lettered or numbered part of a section. Not a proof.

    python3 -I tools/subsection_refs.py <project root> [<root that holds data/raw>]

The Lean check and tools/citations.py stop at the section: "Section
7.187(2)(D)" passes as soon as § 7.187 exists. This looks for (2)(D) inside it,
for two kinds of citation:

  - tagged links followed by a part, e.g. "Section 7.187(1)(A)": reported
    when the part is missing, or printed as repealed or expired
  - "Subsection (c)" and the like, naming a part of the citing section:
    reported only when that part is printed as repealed or expired (a part
    that is not there is already in results/internal-ref-faults.csv)

Untagged citations of another section are not looked at, and neither is which
printing of a section a citation means: a part counts if any printing has it.

Writes results/subsection-faults.csv. Every row is a candidate to read.
"""
import collections
import csv
import importlib.util
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent


def load(name):
    spec = importlib.util.spec_from_file_location(name, HERE / f"{name}.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


generate, citations = load("generate"), load("citations")

LINK = re.compile(
    r'<a [^>]*GetStatute\.aspx\?Code=([A-Za-z0-9]*)&(?:amp;)?Value=([^"&]*)[^"]*"[^>]*>(.*?)</a>', re.S | re.I
)
CHAIN = r"(?:\([A-Za-z0-9]{1,4}(?:-[A-Za-z0-9]{1,3})?\))+"
AFTER_LINK = re.compile(
    r"\x01([A-Z0-9]*):([^\x02]*)\x02(" + CHAIN
    + r"(?:(?:\s*,\s*(?:and|or)\s+|\s*,\s*|\s+(?:and|or|through|to)\s+|\s*-\s*)" + CHAIN + r")*)"
)
DEAD = re.compile(r"^(?:\([^)]*\)\s*)+(?:Repealed|Expired)\b")
# "Sec. 1.01. HEADING. (a) Repealed": the heading comes off before DEAD is tried
HEADING = re.compile(r"^(?:Sec|Art)\.[^()]*(?=(?:\([^)]*\)\s*)+(?:Repealed|Expired)\b)")


# "Article III, Section 52, Subsection (b)" is a subsection of the Constitution
OF_ANOTHER = re.compile(r"\b(?:Article|Art\.|Section|Sec\.)\s+[\dIVXL][\w.\-]*(?:\([^)]*\))*,\s*$")


def unmark(s):
    return re.sub(r"\x01[^\x02]*\x02", "", s)


# Fee schedules are laid out as pairs of <div>s, which generate.paragraphs skips.
ROW = re.compile(
    r'<div style="text-indent:(\d+)ex;" class="left">(.*?)</div>\s*<div class="right">(.*?)</div>', re.S
)
ACT = re.compile(r"Acts \d{4}, \d+(?:st|nd|rd|th) Leg\.")


def body_of(section):
    """The section's paragraphs as [(indent, html)], schedule rows included."""
    rows_as_p = ROW.sub(lambda m: f'<p style="text-indent:{m.group(1)}ex;">{m.group(2)} {m.group(3)}</p>', section.html)
    return generate.paragraphs(rows_as_p)[0]


def same_level(chains):
    """Drop "(C)" from "Section 3.414(d), or (C) any other party": a later item
    of a list is labelled like some level of the one before it."""
    out = []
    for c in chains:
        if out and (citations.label_type(c[-1]) not in {citations.label_type(x) for x in out[-1]}
                    or citations.ROMAN.match(c[-1])):
            break
        out.append(c)
    return out


def marked(fragment):
    """Paragraph text in which a link to code C, value V reads N\\x01C:V\\x02."""
    f = LINK.sub(lambda m: re.sub(r"<[^>]+>", "", m.group(3)) + f"\x01{m.group(1).upper()}:{m.group(2)}\x02", fragment)
    return citations.flat(f)


def shown(chain):
    return "".join(f"({x})" for x in chain)


class Parts:
    """The parts of one section label: every printing of it taken together."""

    def __init__(self):
        self.paths, self.text, self.divided = set(), collections.defaultdict(list), False

    def add(self, section):
        paras = [(int(i), citations.flat(p)) for i, p in body_of(section)]
        paras = [(i, t) for i, t in paras if t]
        # An article of the civil statutes is divided into "Sec. 1.", "Sec. 2.":
        # its (a) belongs to one of those, so it is not checked.
        # So is anything numbered "1." rather than "(1)".
        self.divided |= any(citations.SUBSECTIONED.match(t) or re.match(r"\d+\.\s", t) for _, t in paras[1:])
        paths, own = citations.structure(paras, section.heading)
        # Uneven indents nest (4) under (1), or leave (1) beside (a): allow both readings.
        letter = None
        for path in sorted(paths, key=len):
            flat_path = []
            for label in path:
                if flat_path and citations.label_type(flat_path[-1]) == citations.label_type(label):
                    flat_path.pop()
                flat_path.append(label)
            self.paths.add(tuple(flat_path))
        for here in own:
            if len(here) >= 1 and citations.label_type(here[0]) == "lower":
                letter = here[0]
            elif letter and here and citations.label_type(here[0]) == "digit":
                self.paths |= {(letter,) + here[:k] for k in range(1, len(here) + 1)}
        self.paths |= paths
        for (_, text), here in zip(paras, own):
            self.text[here].append(HEADING.sub("", text))

    def missing(self, chain):
        """None if the section has the part, or runs it into a sentence."""
        if chain in self.paths:
            return None
        depth = next(k for k in range(1, len(chain) + 1) if chain[:k] not in self.paths)
        label = f"({chain[depth - 1]})"
        where = self.text[chain[: depth - 1]] if depth > 1 else [t for ts in self.text.values() for t in ts]
        # "... if: (1) ...; or (2) ..." lays the part out inside one paragraph
        if any(t.find(label) > 8 and re.search(r"[:;,]\s*(?:and\s+|or\s+)?" + re.escape(label), t) for t in where):
            return None
        return depth

    def state(self, chain):
        if self.missing(chain) is not None:
            return "missing"
        for k in range(1, len(chain) + 1):
            texts = self.text.get(chain[:k])
            if texts and all(DEAD.match(t) for t in texts):
                return "repealed or expired"
        return None

    def elsewhere(self, chain):
        """The same part under a level the citation leaves out: (1) as (a)(1)."""
        hits = sorted(p for p in self.paths if len(p) == len(chain) + 1 and p[1:] == chain)
        return shown(hits[0]) if hits else ""


def main(root, data_root):
    corpus = generate.load_corpus(data_root, [], [])
    index = {}
    for code, chapters in corpus.items():
        for ch in chapters:
            for s in ch.sections:
                index.setdefault((code, s.label.upper()), Parts()).add(s)

    rows, seen, count = [], set(), collections.Counter()
    for code, _ in generate.CODES:
        for ch in corpus[code]:
            for s in ch.sections:
                own_parts = index[(code, s.label.upper())]
                for _, fragment in body_of(s):
                    text = marked(fragment)
                    plain = unmark(text)
                    # "(g) Repealed by Acts ..., Sec. 6.01(10)" numbers a section of an Act
                    if DEAD.match(plain):
                        continue
                    found = []  # (how, target code, target label, chain, start, text searched)
                    for m in AFTER_LINK.finditer(text):
                        tcode, value = m.group(1), m.group(2).strip()
                        # what precedes the printed number, not including it
                        before = re.sub(r"[\w.\-]+$", "", unmark(text[:m.start()]))[-60:]
                        tail = unmark(text[m.end():m.end() + 110])
                        # "Acts 2019, 86th Leg., ..., Sec. 4.001(a)(11)" is a section of an Act
                        if ACT.search(before) or (ACT.search(plain) and re.search(r"\bSec(?:\.|tion)\s*$", before)
                                                  and re.search(r"Acts \d{4}[^\n]{0,90}$", before)):
                            count["section of an Act"] += 1
                            continue
                        if citations.FORMER_BEFORE.search(before) or citations.AS_EXISTED.search(tail):
                            count["called former in the text"] += 1
                            continue
                        for chain in same_level(citations.split_refs(m.group(3))):
                            found.append(("linked citation", tcode, value, chain, m.start(), text))
                    for m in citations.INTERNAL.finditer(plain):
                        if not m.group(1).lower().startswith("subsection"):
                            continue
                        before = plain[max(0, m.start() - 60):m.start()]
                        if citations.RESERVED.search(plain[m.end():m.end() + 30]) or citations.QUALIFIED.match(
                                plain[m.end():m.end() + 60]) or citations.FORMER_BEFORE.search(before) or OF_ANOTHER.search(before):
                            continue
                        for chain in citations.split_refs(m.group(2)):
                            found.append(("subsection of this section", code, s.label, chain, m.start(), plain))
                    for how, tcode, value, chain, at, searched in found:
                        parts = index.get((tcode, value.upper()))
                        if parts is None or parts.divided or tcode in citations.NO_DEFAULT:
                            continue
                        if how == "subsection of this section" and own_parts.divided:
                            continue
                        count[f"{how}: checked"] += 1
                        state = parts.state(chain)
                        if state is None or (state == "missing" and how != "linked citation"):
                            continue
                        key = (code, s.label, how, tcode, value.upper(), chain)
                        if key in seen:
                            continue
                        seen.add(key)
                        count[f"{how}: {state}"] += 1
                        rows.append((code, ch.id, s.label, how, tcode, value, shown(chain), state,
                                     parts.elsewhere(chain) if state == "missing" else "",
                                     unmark(searched[max(0, at - 90):at + 90])))

    with open(root / "results" / "subsection-faults.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["code", "chapter", "section", "how_cited", "target_code", "target", "cited_part", "state",
                    "found_as", "context"])
        w.writerows(rows)
    for k, v in sorted(count.items()):
        print(f"{v:7}  {k}")
    print(f"{len(rows):7}  rows")


if __name__ == "__main__":
    root = pathlib.Path(sys.argv[1]).resolve()
    main(root, pathlib.Path(sys.argv[2]).resolve() if len(sys.argv) > 2 else root)
