#!/usr/bin/env python3
"""Check that fee schedule rows reach the derived text.

    python3 -I tools/check_schedule_rows.py [project root]

The state lays a schedule out as <div> pairs, not paragraphs, so a parser that
reads only <p> drops the amounts. This checks known rows in
data/derived/text/, in order, and, when data/raw/html/ is there, that every row
in the download comes out of generate.paragraphs. Exits 1 on a failure.
"""
import importlib.util
import json
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("generate", HERE / "generate.py")
generate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(generate)

# (code, section, lines that must appear in this order)
KNOWN = [
    ("GV", "51.318", [
        "(1) for issuing a subpoena, including one copy $8;",
        "(i) printed on paper $1;",
        "(b) for each page or part of a page over 10 pages $0.10;",
    ]),
    ("LG", "133.151", ["(3) the statewide electronic filing system fund 21.8978 percent; and"]),
    ("EL", "172.024", ["(1) United States senator $5,000", "(16) county surveyor 75"]),
    # an unindented row that finishes the item before it
    ("ED", "54.006", ["(B) during the first, second, or third class day 80 percent"]),
]
CELL = re.compile(r'<div class="full"><div[^>]*>')


def check_text(root: pathlib.Path) -> list:
    failures = []
    for code, label, wanted in KNOWN:
        path = root / "data" / "derived" / "text" / f"{code}.jsonl"
        texts = [r["text"] for r in map(json.loads, open(path, encoding="utf-8")) if r["label"] == label]
        lines = [line.strip() for text in texts for line in text.split("\n")]
        at = 0
        for line in wanted:
            if line in lines[at:]:
                at = lines.index(line, at) + 1
            else:
                failures.append(f"{code} {label}: missing or out of order: {line}")
    return failures


def check_raw(root: pathlib.Path) -> tuple:
    """Every non-empty row of every section is in the paragraphs parsed from it."""
    failures, rows = [], 0
    for code, chapters in generate.load_corpus(root, [], []).items():
        for ch in chapters:
            for s in ch.sections:
                body = [generate.text_of(inner) for _, inner in generate.paragraphs(s.html)[0]]
                for m in CELL.finditer(s.html):
                    row = next(generate.BLOCK.finditer(s.html, m.start()))
                    if row.start() != m.start():
                        failures.append(f"{code} {s.label}: a row of another shape")
                        continue
                    text = generate.text_of(row["left"] + " " + row["right"])
                    if text:
                        rows += 1
                        if not any(text in p for p in body):
                            failures.append(f"{code} {s.label}: row not parsed: {text[:70]}")
    return rows, failures


def main(root: pathlib.Path) -> int:
    failures = check_text(root)
    print(f"derived text: {sum(len(w) for _, _, w in KNOWN)} known rows looked for")
    if (root / "data" / "raw" / "html").is_dir():
        rows, raw_failures = check_raw(root)
        failures += raw_failures
        print(f"download: {rows} schedule rows parsed")
    else:
        print("download: data/raw/html is not here, not checked")
    for f in failures:
        print("FAIL", f)
    print(f"{len(failures)} failures")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main(pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else HERE.parent).resolve()))
