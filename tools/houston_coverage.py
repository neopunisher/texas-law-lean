#!/usr/bin/env python3
"""How much of the Houston Code of Ordinances has its rules written out in Lean.

usage: python3 -I tools/houston_coverage.py [root]

A live section is one that is not a "Reserved" range and whose heading is not "Reserved" or "Repealed". It is covered
when some TxLaw/Rules/Houston/*.lean file lists it in `houstonCites` (each file `#guard`s that its labels exist).
Every other live section should carry a reason in results/houston/rules-skips.json, which the rules-writing agents
filled in (administrative, procedural, incorporates-other-code, judgment, definitions-only, other, not-reached), or
checker-removed: listed by a writing agent, taken out by the checking agent because its rules were not written out.

Writes results/houston/rules-coverage.csv (one row per live section) and results/houston/rules-coverage.json.
"""
import collections
import csv
import glob
import json
import pathlib
import re
import sys


def main(root):
    root = pathlib.Path(root)
    rows = list(csv.DictReader(open(root / "results/houston/sections.csv")))
    live = [r for r in rows if r["label"] == r["last_label"] and r["heading"].strip().lower() not in ("reserved", "repealed")]
    files = {}
    for f in sorted(glob.glob(str(root / "TxLaw/Rules/Houston/*.lean"))):
        m = re.search(r"def houstonCites\s*:\s*List String\s*:=\s*\[(.*?)\]", open(f).read(), re.S)
        for lab in re.findall(r'"([^"]+)"', m.group(1)) if m else []:
            files[lab] = pathlib.Path(f).name
    skips = json.loads((root / "results/houston/rules-skips.json").read_text())
    out, per, why = [], collections.defaultdict(lambda: [0, 0]), collections.Counter()
    for r in live:
        lab, ch = r["label"], int(r["chapter"])
        per[ch][1] += 1
        if lab in files:
            per[ch][0] += 1
            out.append({"chapter": ch, "label": lab, "heading": r["heading"], "status": "covered", "file": files[lab], "reason": "", "note": ""})
        else:
            s = skips.get(lab, {"reason": "unaccounted", "note": ""})
            why[s["reason"]] += 1
            out.append({"chapter": ch, "label": lab, "heading": r["heading"], "status": "skipped", "file": "",
                        "reason": s["reason"], "note": s.get("note", "")})
    with open(root / "results/houston/rules-coverage.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(out[0].keys()))
        w.writeheader()
        w.writerows(out)
    covered = sum(1 for o in out if o["status"] == "covered")
    summary = {"live_sections": len(live), "covered": covered, "percent": round(100 * covered / len(live), 1),
               "rules_files": len(set(files.values())), "skipped_by_reason": dict(why.most_common()),
               "per_chapter": {ch: per[ch] for ch in sorted(per)}}
    (root / "results/houston/rules-coverage.json").write_text(json.dumps(summary, indent=1))
    print(json.dumps({k: v for k, v in summary.items() if k != "per_chapter"}, indent=1))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else ".")
