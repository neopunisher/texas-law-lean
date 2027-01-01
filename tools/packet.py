#!/usr/bin/env python3
"""Put a rules block and the text it rests on in one file, for a reader.

    python3 -I tools/packet.py <project root> TxLaw/Rules/PE/Theft.lean [more blocks ...]
                               [--out FILE] [--no-source] [--no-refs] [--budget CHARS]

A reader of a block needs the block, every section it cites, and the sections
those refer to. Fetched one at a time with tools/show.py that is a dozen or
more commands, repeated by each reader of the same block. This writes it all
once, as Markdown:

  1. each block's Lean source (left out with --no-source);
  2. the whole text of every section in its `cites`, `courtCites` and
     `houstonCites` lists, with the amendment history show.py prints;
  3. one hop further: the sections that text refers to and the block does not
     cite (left out with --no-refs). Those the block's own source names come
     first, then those most of the cited sections refer to, then the shortest,
     until they reach --budget characters (default 60000); the rest are listed
     with their size and the command that prints them;
  4. what is not included: labels not in the corpus, chapters referred to as a
     whole, and sections over the budget.

The references in 3 are found by pattern in the state text ("Section 31.03",
"Article 42A.054, Code of Criminal Procedure", "Section 50, Article XVI, Texas
Constitution") and read from results/houston/citations.csv for Houston. A
pattern can miss a reference, so section 4 and the reader's own eye still
matter. Nothing outside the corpus is fetched.

Prints the packet, or writes it to --out and prints one summary line. Writes
no other file. The fingerprint in the header is a hash of the blocks and the
text used, so two packets with one fingerprint show the same law and Lean.

Needs data/derived/text/ (tools/inventory.py) and, for Houston blocks,
data/derived/houston/chapters/ (tools/houston.py).
"""
import csv
import hashlib
import json
import pathlib
import re
import sys

CITES = re.compile(r"def cites\s*:\s*List \(Code × String\)\s*:=\s*\[(.*?)\]\s*$", re.S | re.M)
PAIR = re.compile(r'\(\s*\.([A-Z0-9]{2})\s*,\s*"([^"]+)"\s*\)')
COURT_CITES = re.compile(r"def courtCites\s*:\s*List \(RuleSet × String\)\s*:=\s*\[(.*?)\]\s*$", re.S | re.M)
COURT_PAIR = re.compile(r'\(\s*\.([A-Z_0-9]+)\s*,\s*"([^"]+)"\s*\)')
HOUSTON_CITES = re.compile(r"def houstonCites\s*:\s*List String\s*:=\s*\[(.*?)\]\s*$", re.S | re.M)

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
LABEL = r"\d+[A-Z]?\.\d+[A-Za-z]?(?:-\d+)?"
PARTS = r"(?:\([A-Za-z0-9\-]{1,6}\))*"
SEP = r"(?:\s*,\s*(?:and|or)\s+|\s*,\s*|\s+(?:and|or|through|to)\s+)"
# "Section 31.03", "Sections 12.42(a) and 12.425", "Article 42A.054", "Art. 37.09"
REF = re.compile(r"\b(?:Sections?|Secs?\.|Articles?|Arts?\.)\s+(" + LABEL + PARTS
                 + r"(?:" + SEP + LABEL + PARTS + r")*)")
ONE = re.compile(LABEL)
# what may stand between the last label and the code's name: "(c) or (d), Code of Criminal
# Procedure", ", (d)(3), or (m), Family Code", " of Chapter 311, Government Code"
TAIL_CODE = re.compile(r"^(?:\s*,?\s*(?:(?:and|or)\s+)?(?:\([A-Za-z0-9\-]{1,6}\))+)*,?\s*"
                       r"(?:of\s+(?:Chapter|Subchapter|Title|Subtitle)\s+[\w.]+,\s*)?"
                       r"(?:of the\s+)?(?:Texas\s+)?(" + NAME_RE + r")\b")
# "Acts 2019, 86th Leg., R.S., Ch. 882 (H.B. 3171), Sec. 3.01(3)" is a section of an Act
ACT_BEFORE = re.compile(r"(?:\([HS]\.(?:B|J\.R)\. \d+\)|\bLeg\.|\b[RC]\.S\.|\b[Cc]h\. \d+)[^;]{0,30},\s*$")
# "Section 50, Article XVI, Texas Constitution" is label 16.50 in the corpus
CONST = re.compile(r"\bSections?\s+(\d+[A-Za-z\-]*(?:" + SEP + r"\d+[A-Za-z\-]*)*),\s+Article\s+([IVXL]+),\s+"
                   r"(?:of the\s+)?Texas Constitution")
CHAPTER = re.compile(r"\bChapters?\s+(\d+[A-Z]?)\b(?![.\d])(,?\s*(?:of the\s+)?(?:Texas\s+)?(" + NAME_RE + r"))?")
ROMAN = {"I": 1, "V": 5, "X": 10, "L": 50}
HOUSTON_HEAD = re.compile(r"^## Sec\. (\S+?)\. (.*)$")


def roman(s):
    total = 0
    for a, b in zip(s, s[1:] + " "):
        total += -ROMAN[a] if b in ROMAN and ROMAN[b] > ROMAN[a] else ROMAN[a]
    return total


class Corpus:
    """The downloaded text, read one code at a time as it is asked for."""

    def __init__(self, root):
        self.root, self.codes, self.chapters = root, {}, {}

    def code(self, code):
        if code not in self.codes:
            by_label = {}
            path = self.root / "data" / "derived" / "text" / f"{code}.jsonl"
            if path.exists():
                for line in open(path):
                    r = json.loads(line)
                    by_label.setdefault(r["label"].upper(), []).append(r)
            self.codes[code] = by_label
        return self.codes[code]

    def section(self, code, label):
        """Every printing of a section: a label can be printed twice."""
        return self.code(code).get(label.upper(), [])

    def houston(self, label):
        """(heading line, text) of a Houston section, or None."""
        ch = label.split("-")[0]
        if ch not in self.chapters:
            secs, cur = {}, None
            path = self.root / "data" / "derived" / "houston" / "chapters" / f"{int(ch):02d}.md" if ch.isdigit() else None
            if path and path.exists():
                for line in open(path):
                    m = HOUSTON_HEAD.match(line)
                    if m:
                        cur = secs.setdefault(m.group(1), [line.rstrip()[3:], []])
                    elif line.startswith("# "):
                        cur = None
                    elif cur:
                        cur[1].append(line.rstrip("\n"))
            self.chapters[ch] = {k: (h, "\n".join(t).strip()) for k, (h, t) in secs.items()}
        return self.chapters[ch].get(label)


def refs_in(text, own_code):
    """Sections and chapters a state section's text refers to, in order: (kind, code, label)."""
    found = []
    for m in CONST.finditer(text):
        for sec in re.findall(r"\d+[A-Za-z\-]*", m.group(1)):
            found.append((m.start(), "section", "CN", f"{roman(m.group(2))}.{sec}"))
    for m in REF.finditer(text):
        if ACT_BEFORE.search(text[max(0, m.start() - 70):m.start()]):
            continue
        tail = TAIL_CODE.match(text[m.end():m.end() + 70])
        code = CODE_NAMES[tail.group(1)] if tail else own_code
        for label in ONE.findall(m.group(1)):
            found.append((m.start(), "section", code, label))
    for m in CHAPTER.finditer(text):
        found.append((m.start(), "chapter", CODE_NAMES[m.group(3)] if m.group(3) else own_code, m.group(1)))
    return [f[1:] for f in sorted(found)]


def main(argv):
    if len(argv) < 2 or argv[0] in ("-h", "--help"):
        sys.exit(__doc__)
    root = pathlib.Path(argv[0]).resolve()
    out_path = None
    with_source, with_refs, budget, blocks = True, True, 60_000, []
    it = iter(argv[1:])
    for a in it:
        if a == "--out":
            out_path = pathlib.Path(next(it))
        elif a == "--budget":
            budget = int(next(it))
        elif a == "--no-source":
            with_source = False
        elif a == "--no-refs":
            with_refs = False
        elif a.startswith("--"):
            sys.exit(f"unknown option {a}\n{__doc__}")
        else:
            p = pathlib.Path(a)
            p = (p if p.is_absolute() else root / p).resolve()
            if not p.is_file():
                sys.exit(f"{a}: no such file")
            blocks.append(p)
    if not blocks:
        sys.exit("name at least one block")
    corpus = Corpus(root)

    # what each block cites: (kind, code, label) -> the blocks that cite it, in order
    cited, sources = {}, {}
    for p in blocks:
        src = sources[p] = p.read_text()
        keys = []
        m = CITES.search(src)
        keys += [("state", c, l) for c, l in (PAIR.findall(m.group(1)) if m else [])]
        m = COURT_CITES.search(src)
        keys += [("court", c, l) for c, l in (COURT_PAIR.findall(m.group(1)) if m else [])]
        m = HOUSTON_CITES.search(src)
        keys += [("houston", "Houston", l) for l in (re.findall(r'"([^"]+)"', m.group(1)) if m else [])]
        for k in keys:
            cited.setdefault(k, []).append(p.stem)

    def show(kind, code, label):
        """Markdown for one section, or None if it is not in the corpus."""
        if kind == "houston":
            got = corpus.houston(label)
            return got and f"### Houston Code § {got[0].removeprefix('Sec. ')}\n\n{got[1] or '(no text)'}\n"
        rows = corpus.section(code, label)
        parts = []
        for i, r in enumerate(rows, 1):
            nth = f"  (printing {i} of {len(rows)})" if len(rows) > 1 else ""
            mark = "Rule" if kind == "court" else "§"
            parts.append(f"### {code} {mark} {r['label']}. {r['heading']}{nth}\n\n{r['text']}\n"
                         + (f"\nSource: {r['source']}\n" if r.get("source") else "")
                         + (f"\nNote: {r['note']}\n" if r.get("note") else ""))
        return "\n".join(parts) or None

    def command(kind, code, label):
        if kind == "houston":
            return f"`grep -n '^## Sec. {label}\\.' -A40 data/derived/houston/chapters/{label.split('-')[0].zfill(2)}.md`"
        return f"`python3 -I tools/show.py {code} {label}`"

    body, missing, used = [], [], []
    body.append("## Cited text\n")
    for (kind, code, label), by in cited.items():
        text = show(kind, code, label)
        if text is None:
            missing.append(f"- {code} {label}: cited by {', '.join(by)} but not in the downloaded text")
            continue
        used.append(text)
        body.append(text.replace("\n", f"   [cited by {', '.join(by)}]\n", 1))

    # one hop: what the cited text refers to
    refs, chapters = {}, {}
    if with_refs:
        houston_rows = {}
        hc = root / "results" / "houston" / "citations.csv"
        if any(k[0] == "houston" for k in cited) and hc.exists():
            for r in csv.DictReader(open(hc)):
                houston_rows.setdefault(r["section"], []).append(r)
        for (kind, code, label) in cited:
            origin = f"{code} {label}"
            if kind == "houston":
                for r in houston_rows.get(label, []):
                    if r["target_code"] == "Charter" or r["result"] != "resolves":
                        continue
                    tkind = "houston" if r["target_code"] == "Houston" else "state"
                    if r["kind"] == "chapter":
                        chapters.setdefault((tkind, r["target_code"], r["target"]), []).append(origin)
                    elif r["kind"] == "section":
                        refs.setdefault((tkind, r["target_code"], r["target"]), []).append(origin)
            elif kind == "state":
                for r in corpus.section(code, label):
                    for rk, rcode, rlabel in refs_in(r["text"], code):
                        if rk == "chapter":
                            chapters.setdefault(("state", rcode, rlabel), []).append(origin)
                        elif rlabel.upper() != label.upper() or rcode != code:
                            refs.setdefault(("state", rcode, rlabel), []).append(origin)
        for k in cited:
            refs.pop(k, None)
        body.append("## Referred to by the cited text, not cited by the block\n")
        spent, over, absent = 0, [], []
        all_source = "\n".join(sources.values())
        named = [k for k in refs if re.search(r"(?<![\w.\-])" + re.escape(k[2]) + r"(?![\w\-]|\.\d)", all_source)]
        texts = {k: show(*k) for k in refs}
        # the rest: those most of the cited sections refer to first, then the shortest
        rest = sorted((k for k in refs if k not in named),
                      key=lambda k: (-len(set(refs[k])), len(texts[k] or "")))
        for key in named + rest:
            (kind, code, label), by = key, refs[key]
            by = list(dict.fromkeys(by))
            text = texts[key]
            if text is None:
                absent.append(f"{code} {label}")   # most often a section of an Act, not of the code
            elif spent + len(text) > budget:
                over.append(f"- {code} {label} ({len(text):,} chars, referred to by {', '.join(by)}): "
                            + command(kind, code, label))
            else:
                spent += len(text)
                used.append(text)
                body.append(text.replace("\n", f"   [referred to by {', '.join(by)}]\n", 1))
        if not refs:
            body.append("(none found)\n")
        if over:
            missing.append("Over the budget, so not printed here:")
            missing += over
        if chapters:
            missing.append("Chapters referred to as a whole (headings: `python3 -I tools/show.py CODE --chapter N`; "
                           "Houston: data/derived/houston/chapters/NN.md):")
            missing += [f"- {code} ch. {label} (referred to by {', '.join(dict.fromkeys(by))})"
                        for (_, code, label), by in chapters.items()]
        if absent:
            missing.append("Referred to, but no such label in the downloaded code (often a section of an Act): "
                           + ", ".join(absent))

    digest = hashlib.sha256("\x00".join([sources[p] for p in blocks] + used).encode()).hexdigest()[:12]
    rel = [str(p.relative_to(root)) if root in p.parents else str(p) for p in blocks]
    head = [f"# Packet: {', '.join(p.stem for p in blocks)}\n",
            "Written by tools/packet.py from the downloaded text. Read the whole packet before "
            "judging a block; fetch anything listed under \"Not included\" that a result turns on.",
            f"Fingerprint {digest}. {len(blocks)} block(s), {len(cited)} cited section(s)"
            + (f", {len(refs)} more referred to." if with_refs else ".") + "\n"]
    if any(k[0] == "houston" for k in cited):
        head.append("Houston text is extracted from the printed PDF and can garble a table. Each heading gives "
                    "the PDF page; to see page N as printed: "
                    "`pdftotext -f N -l N -layout data/raw/houston/code_of_ordinances.pdf -`\n")
    head.append("## Not included\n")
    head.append("\n".join(missing) + "\n" if missing else "Nothing: every cited and referred-to section is below.\n")
    if with_source:
        for p, r in zip(blocks, rel):
            src = sources[p]
            head.append(f"## Block: {r}  ({src.count(chr(10)) + 1} lines)\n\n```lean\n{src.rstrip()}\n```\n")
    else:
        head.append("## Blocks\n\n" + "\n".join(f"- {r}" for r in rel) + "\n")
    text = "\n".join(head + body)
    if out_path:
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(text)
        print(f"{out_path}: {len(text):,} chars (about {len(text) // 4:,} tokens), {len(cited)} cited, "
              f"{len(refs)} referred to, fingerprint {digest}"
              + (f", {sum(1 for m in missing if m.startswith('- '))} not included" if missing else ""))
    else:
        sys.stdout.write(text)


if __name__ == "__main__":
    main(sys.argv[1:])
