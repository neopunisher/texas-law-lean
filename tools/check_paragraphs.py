#!/usr/bin/env python3
"""Check that every paragraph of every section reaches the derived text.

    python3 -I tools/check_paragraphs.py <project root> [text dir]

Each section's HTML is read a second time, with Python's own HTML parser and not
the patterns of tools/generate.py: every paragraph, row cell, table cell and
run of text outside them must appear in that section's `text`, `source` or
`note` in data/derived/text/<CODE>.jsonl (or in another directory given, to
measure an older copy), as often as the HTML prints it. Spaces and order are
not compared.

Chapter and subchapter headings, and the notes under them, lie outside every
section and are not looked for.

Exits 1 on a failure. Needs data/raw/html/.
"""
import collections
import html.parser
import importlib.util
import json
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("generate", HERE / "generate.py")
generate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(generate)

BLOCKS = {"p", "div", "td", "th", "pre"}


class Blocks(html.parser.HTMLParser):
    """The text of each innermost block, and of each run outside any, in order."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.open, self.found, self.run = [], [], []

    def end_run(self):
        text = "".join(self.run)
        if text.split():
            self.found.append(text)
        self.run = []

    def handle_starttag(self, tag, attrs):
        if tag in BLOCKS:
            self.end_run()
            self.open.append(tag)

    def handle_endtag(self, tag):
        if tag in BLOCKS:
            self.end_run()
            if tag in self.open:
                while self.open.pop() != tag:
                    pass

    def handle_data(self, data):
        self.run.append(data)


def blocks(span: str) -> list:
    p = Blocks()
    p.feed(span)
    p.close()
    p.end_run()
    return p.found


def squash(s: str) -> str:
    return "".join(s.split())


def missing(span: str, record: dict) -> tuple:
    """How many blocks the span has, and those the record lacks.

    Each line of the record answers for one block, so that a repeated line
    ("Affiant") has to be there as often as it is printed. Blocks that are a
    whole line are matched first; the rest, in order, each use up their part of
    a line (a schedule row or a table row holds more than one block).
    """
    lines = record["text"].split("\n") + [record["source"], record.get("note", "")]
    lines = [squash(line) for line in lines]
    whole = collections.defaultdict(list)
    for i, line in enumerate(lines):
        whole[line].append(i)
    found, rest, lost = blocks(span), [], []
    for block in found:
        if whole[squash(block)]:
            lines[whole[squash(block)].pop(0)] = ""
        else:
            rest.append(block)
    for block in rest:
        want = squash(block)
        for i, line in enumerate(lines):
            if want in line:
                lines[i] = line.replace(want, "\0", 1)
                break
        else:
            lost.append(" ".join(block.split()))
    return len(found), lost


def main(root: pathlib.Path, text_dir: pathlib.Path) -> int:
    total = count = 0
    by_code, failures = collections.Counter(), []
    corpus = generate.load_corpus(root, [], [])
    for code, chapters in corpus.items():
        with open(text_dir / f"{code}.jsonl", encoding="utf-8") as f:
            records = [json.loads(line) for line in f]
        sections = [(ch, s) for ch in chapters for s in ch.sections]
        if [(ch.file, s.label) for ch, s in sections] != [(r["file"], r["label"]) for r in records]:
            failures.append(f"{code}: the derived text does not list the sections of the download")
            continue
        for (ch, s), record in zip(sections, records):
            n, lost = missing(s.html, record)
            total += n
            count += len(lost)
            if lost:
                by_code[code] += len(lost)
                failures += [f"{code} {s.label}: missing: {t[:90]}" for t in lost]
    for line in failures[:40]:
        print(line)
    if by_code:
        print("by code:", " ".join(f"{c}={n}" for c, n in by_code.most_common()))
    print(f"{total} blocks looked for, {count} missing")
    return 1 if failures else 0


if __name__ == "__main__":
    root = pathlib.Path(sys.argv[1]).resolve()
    text = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else root / "data" / "derived" / "text"
    sys.exit(main(root, text))
