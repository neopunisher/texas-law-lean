#!/usr/bin/env python3
"""Print the official text of sections.

    python3 -I tools/show.py PE 31.03 31.08        sections by label
    python3 -I tools/show.py PE --chapter 31       every section heading in a chapter
    python3 -I tools/show.py PE --grep "theft"     labels whose heading or text matches

Needs data/derived/text/, written by tools/inventory.py.
"""
import json
import pathlib
import re
import sys

root = pathlib.Path(__file__).resolve().parent.parent
code, args = sys.argv[1].upper(), sys.argv[2:]
rows = [json.loads(line) for line in open(root / "data" / "derived" / "text" / f"{code}.jsonl")]
if args and args[0] == "--chapter":
    for r in rows:
        if r["chapter"].upper() == args[1].upper():
            print(f'{r["label"]:14} {r["heading"]}  ({len(r["text"])} chars)')
elif args and args[0] == "--grep":
    pat = re.compile(args[1], re.I)
    for r in rows:
        if pat.search(r["heading"]) or pat.search(r["text"]):
            print(f'{r["label"]:14} {r["heading"]}')
else:
    want = {a.upper() for a in args}
    for r in rows:
        if r["label"].upper() in want:
            print(f'=== {code} {r["label"]}  [{r["file"]}]')
            print(r["text"])
            print(f'--- source: {r["source"]}\n')
