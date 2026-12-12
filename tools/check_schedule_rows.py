#!/usr/bin/env python3
"""Check that fee schedule rows and tables reach the derived text.

    python3 -I tools/check_schedule_rows.py [project root]

The state lays a schedule out as <div> pairs or as a <table>, not as paragraphs,
so a parser that reads only <p> drops the amounts. This checks known rows in
data/derived/text/, in order. When data/raw/html/ is there it also checks that
every row and table cell in the download comes out of generate.paragraphs, and
that no section has text outside the three layouts. Exits 1 on a failure.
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
    # tables: a wrapped row, a caption above its table, a cell empty between others
    ("AG", "12.020", ["Provision | Amount of Penalty", "and 134 | not more than $5,000"]),
    ("FA", "154.129", ["Number of children before the court", "| | 1 | 2 | 3 | 4 | 5 | 6 | 7",
                       "Number of | 0 | 20.00 | 25.00 | 30.00 | 35.00 | 40.00 | 40.00 | 40.00"]),
    ("TX", "11.22", ["12,000 | 70 and over"]),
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
    """Every non-empty row and cell of every section is in the paragraphs parsed
    from it, and nothing with text lies outside what the parser reads."""
    failures, rows, cells = [], 0, 0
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
                for cell in map(generate.text_of, generate.TABLE_CELL.findall(s.html)):
                    if cell:
                        cells += 1
                        if not any(cell in p for p in body):
                            failures.append(f"{code} {s.label}: cell not parsed: {cell[:70]}")
                rest = generate.text_of(re.sub(r"</?pre[^>]*>", "", generate.BLOCK.sub(" ", s.html)))
                if rest:
                    failures.append(f"{code} {s.label}: text in no paragraph, row or table: {rest[:70]}")
    return rows, cells, failures


def main(root: pathlib.Path) -> int:
    failures = check_text(root)
    print(f"derived text: {sum(len(w) for _, _, w in KNOWN)} known rows looked for")
    if (root / "data" / "raw" / "html").is_dir():
        rows, cells, raw_failures = check_raw(root)
        failures += raw_failures
        print(f"download: {rows} schedule rows and {cells} table cells looked for")
    else:
        print("download: data/raw/html is not here, not checked")
    for f in failures:
        print("FAIL", f)
    print(f"{len(failures)} failures")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main(pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else HERE.parent).resolve()))
