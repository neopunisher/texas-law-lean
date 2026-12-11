#!/usr/bin/env python3
"""How much of the statute text the rules blocks account for.

    python3 -I tools/coverage.py [project root] [--fail-under PCT] [--by-chapter CODE]

A section is *covered* when a passing rules block (one imported by
TxLaw/Rules.lean) names it in its `cites` list. A line is a line of a section's
official text in data/derived/text/<CODE>.jsonl (the section line, then one
line per lettered or numbered paragraph), so long sections weigh more than
short ones.

Covered means cited, not modelled: a block may cite a whole section and encode
only part of it, or cite a definition it uses. Read the percentage as an upper
bound on what is encoded.

Writes results/coverage.csv (one row per code) and results/coverage.json, and
prints a table. With --fail-under, exits 1 when overall line coverage is below
PCT percent. With --by-chapter, prints that code's chapters instead and writes
nothing.
"""
import csv
import json
import pathlib
import re
import sys

CITES = re.compile(r"def cites\s*:\s*List \(Code × String\)\s*:=\s*\[(.*?)\]\s*$", re.S | re.M)
PAIR = re.compile(r'\(\s*\.([A-Z0-9]{2})\s*,\s*"([^"]+)"\s*\)')
IMPORT = re.compile(r"^import (TxLaw\.Rules\.\S+)$", re.M)


def codes(root):
    """The codes in the corpus, in the order of `inductive Code` in TxLaw/Model.lean."""
    src = (root / "TxLaw" / "Model.lean").read_text()
    body = src[src.index("inductive Code where"):]
    body = body[:body.index("deriving")]
    return re.findall(r"^\s*\|\s*([A-Z0-9]{2})\b", body, re.M)


def cited(root):
    """(code, label) pairs cited by the blocks TxLaw/Rules.lean imports, with the blocks citing each."""
    out = {}
    for mod in IMPORT.findall((root / "TxLaw" / "Rules.lean").read_text()):
        path = root / (mod.replace(".", "/") + ".lean")
        m = CITES.search(path.read_text())
        if not m:
            continue
        for c, l in PAIR.findall(m.group(1)):
            out.setdefault((c, l.upper()), set()).add(mod.removeprefix("TxLaw.Rules."))
    return out


def lines_of(text):
    return sum(1 for ln in text.splitlines() if ln.strip())


def pct(a, b):
    return round(100 * a / b, 2) if b else 0.0


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    root = pathlib.Path(args[0] if args else pathlib.Path(__file__).resolve().parent.parent).resolve()
    fail_under = float(argv[argv.index("--fail-under") + 1]) if "--fail-under" in argv else None
    by_chapter = argv[argv.index("--by-chapter") + 1].upper() if "--by-chapter" in argv else None
    cites = cited(root)
    seen = set()
    rows = []
    chapters = {}
    for code in codes(root):
        path = root / "data" / "derived" / "text" / f"{code}.jsonl"
        if not path.exists():
            continue
        r = dict(code=code, sections=0, sections_covered=0, lines=0, lines_covered=0)
        for line in open(path):
            s = json.loads(line)
            n = lines_of(s["text"])
            hit = (code, s["label"].upper()) in cites
            if hit:
                seen.add((code, s["label"].upper()))
            r["sections"] += 1
            r["lines"] += n
            r["sections_covered"] += hit
            r["lines_covered"] += n * hit
            if code == by_chapter:
                ch = chapters.setdefault(s["chapter"], [0, 0, 0, 0])
                ch[0] += 1; ch[1] += hit; ch[2] += n; ch[3] += n * hit
        r["line_pct"] = pct(r["lines_covered"], r["lines"])
        r["section_pct"] = pct(r["sections_covered"], r["sections"])
        rows.append(r)

    if by_chapter:
        print(f"{'chapter':>10} {'sections':>14} {'lines':>16} {'line %':>7}")
        for ch, (s, sc, n, nc) in chapters.items():
            if sc:
                print(f"{ch:>10} {sc:>6} / {s:<6} {nc:>7} / {n:<7} {pct(nc, n):>6.1f}")
        print(f"({sum(1 for v in chapters.values() if not v[1])} of {len(chapters)} chapters have nothing cited)")
        return 0

    tot = dict(code="ALL", **{k: sum(r[k] for r in rows) for k in ("sections", "sections_covered", "lines", "lines_covered")})
    tot["line_pct"] = pct(tot["lines_covered"], tot["lines"])
    tot["section_pct"] = pct(tot["sections_covered"], tot["sections"])
    # Cites that name a code without text here (e.g. court rules) or a label the text lacks.
    unmatched = sorted(f"{c}:{l}" for c, l in cites if (c, l) not in seen)

    res = root / "results"
    with open(res / "coverage.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(tot))
        w.writeheader()
        w.writerows(rows + [tot])
    summary = {k: tot[k] for k in tot if k != "code"}
    summary["blocks"] = len({b for bs in cites.values() for b in bs})
    summary["cites_without_text"] = unmatched
    (res / "coverage.json").write_text(json.dumps(summary, indent=2) + "\n")

    print(f"{'code':>4} {'sections':>16} {'sec %':>6} {'lines':>18} {'line %':>7}")
    for r in rows + [tot]:
        print(f"{r['code']:>4} {r['sections_covered']:>6} / {r['sections']:<7} {r['section_pct']:>6.2f}"
              f" {r['lines_covered']:>7} / {r['lines']:<8} {r['line_pct']:>7.2f}")
    if unmatched:
        print(f"{len(unmatched)} cites match no section text: {' '.join(unmatched[:10])}{' ...' if len(unmatched) > 10 else ''}")
    if fail_under is not None and tot["line_pct"] < fail_under:
        print(f"FAIL: line coverage {tot['line_pct']}% is below {fail_under}%")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
