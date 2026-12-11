#!/usr/bin/env python3
"""Put the Houston Code PDF's text back in reading order.

Reads   data/derived/houston/words.tsv   (`pdftotext -tsv` of the Municode publication PDF)
Writes  data/derived/houston/code.txt     one line of print per line, in reading order

The printed code is set in two columns. `pdftotext` without `-layout` reads
across them, so a section can come out before the one printed above it. Here
each page is rebuilt from line positions instead:

- the running head (y < 80) and the foot (y > 720: "Supp. No. 72", the page
  number, "[The next page is 1959]") are dropped;
- a line that crosses the gutter (a chapter title, a wide table) cuts the page
  into bands; inside a band the left column is read before the right.

Every page starts with a line "@@page <pdf page>", so later steps can say
where a section was printed.

    python3 -I tools/houston_text.py <project root>
"""
import csv
import pathlib
import sys

HEAD_MAX_Y = 80.0
FOOT_MIN_Y = 720.0
COLUMN_PITCH = 239.0  # left edge of a column to the gutter, in points


def pages(tsv):
    """Yield (page number, [(left, top, right, text)]) from pdftotext -tsv."""
    page, lines, cur = None, [], None
    with open(tsv, newline="", encoding="utf-8") as f:
        rows = csv.reader(f, delimiter="\t", quoting=csv.QUOTE_NONE)
        next(rows)
        for row in rows:
            level = row[0]
            if level == "1":
                if page is not None:
                    yield page, lines
                page, lines, cur = int(row[1]), [], None
            elif level == "4":
                left, top, width = float(row[6]), float(row[7]), float(row[8])
                cur = [left, top, left + width, []]
                lines.append(cur)
            elif level == "5" and cur is not None:
                cur[3].append(row[11])
    if page is not None:
        yield page, lines


def order(lines):
    """Reading order of one page's body lines."""
    body = [(l, t, r, " ".join(w)) for l, t, r, w in lines if w and HEAD_MAX_Y <= t <= FOOT_MIN_Y]
    if not body:
        return []
    x0 = min(l for l, _, _, _ in body)
    gutter = x0 + COLUMN_PITCH
    spans = sorted(t for l, t, r, _ in body if l < gutter - 4 and r > gutter + 4)
    cuts = [float("-inf")] + spans + [float("inf")]
    out = []
    for a, b in zip(cuts, cuts[1:]):
        band = [x for x in body if a < x[1] < b or x[1] == a]
        if not band:
            continue
        spanning = sorted((x for x in band if x[1] == a), key=lambda x: x[1])
        left = sorted((x for x in band if x[1] != a and x[0] < gutter), key=lambda x: (x[1], x[0]))
        right = sorted((x for x in band if x[1] != a and x[0] >= gutter), key=lambda x: (x[1], x[0]))
        out += spanning + left + right
    return [x[3] for x in out]


def main(root):
    root = pathlib.Path(root)
    src = root / "data/derived/houston/words.tsv"
    dst = root / "data/derived/houston/code.txt"
    n = 0
    with open(dst, "w", encoding="utf-8") as out:
        for page, lines in pages(src):
            out.write(f"@@page {page}\n")
            for text in order(lines):
                out.write(text + "\n")
            n += 1
    print(f"{n} pages -> {dst}")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else ".")
