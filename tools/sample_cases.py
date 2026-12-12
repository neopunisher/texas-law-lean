#!/usr/bin/env python3
"""Draw a random sample of opinions to formalize, weighted toward reversals.

    python3 -I tools/sample_cases.py <project root> <blocks.json> [--seed N]

<blocks.json> is what `tools/case.py blocks` writes. Reads
data/derived/caselaw/case-index.csv (tools/index_cases.py) and writes
results/case-sample.csv: one row per drawn opinion, with its group and batch.

Groups: `existing` holds opinions citing a section some rules block already
models; each other group is a set of much-litigated sections that had no block,
so that a block and its cases are written together. Within a group the draw is
random, about 60% from judgments overturned (or partly), and spread over the
decades: each (decade, outcome) cell is shuffled and the cells are taken in
turn. Opinions already read (a case folder or a triage row) are left out.
"""
import collections
import csv
import json
import pathlib
import random
import re
import sys

# sections with no block when the sample was first drawn (2026-12-11)
GROUPS = {
    "habeas": ["CR 11.07", "CR 11.071"],
    "confessions": ["CR 38.22", "CR 38.23", "CR 38.14"],
    "pleas-waivers": ["CR 26.13", "CR 1.13", "CR 1.14", "CR 1.15"],
    "charge-punishment": ["CR 36.14", "CR 36.19", "CR 37.09", "CR 37.07"],
    "appeal-arrest": ["CR 44.01", "CR 14.01", "CR 15.17", "CR 35.16"],
    "culpability-parties": ["PE 6.02", "PE 6.03", "PE 7.01", "PE 7.02", "PE 15.01"],
    "assault": ["PE 22.01", "PE 22.02", "PE 22.04"],
    "sex-offenses": ["PE 22.011", "PE 22.021", "PE 21.11"],
    "robbery-burglary": ["PE 29.02", "PE 29.03", "PE 30.02"],
    "civil-jurisdiction": ["CP 51.014", "GV 22.225", "GV 22.001", "GV 311.034"],
    "civil-claims": ["CP 74.351", "CP 101.021", "CP 101.106", "CP 38.001", "FA 161.001"],
    "constitution": ["CN 1.13", "CN 1.15", "CN 1.17", "CN 2.1", "CN 5.6", "CN 11.5", "CN 16.50"],
}
QUOTA = {"existing": 1200, "old": 300}
PER_GROUP = 120
BATCH = 20
OVERTURNED_SHARE = 0.6


def read_already(root):
    seen = set()
    for f in (root / "cases").glob("*/case.md"):
        seen.update(re.findall(r"CourtListener cluster:\s*(\d+)", f.read_text()))
    for f in (root / "cases" / "triage").glob("*.md"):
        seen.update(re.findall(r"^\|\s*(\d+)\s*\|", f.read_text(), re.M))
    return seen


def draw(rows, n, rng):
    """`n` rows: OVERTURNED_SHARE of them overturned or mixed if there are
    enough, each share taken round-robin over decades."""
    def take(pool, k):
        cells = collections.defaultdict(list)
        for r in pool:
            cells[r["date"][:3]].append(r)
        for c in cells.values():
            # opinions citing the section more than once come off the top first
            rng.shuffle(c)
            c.sort(key=lambda r: r["strength"] >= 2)
        out = []
        while len(out) < k and any(cells.values()):
            for d in sorted(cells):
                if cells[d] and len(out) < k:
                    out.append(cells[d].pop())
        return out

    over = [r for r in rows if r["outcome"] in ("overturned", "mixed") or r["overrules"] == "1"]
    ids = {r["cluster"] for r in over}
    rest = [r for r in rows if r["cluster"] not in ids]
    first = take(over, round(n * OVERTURNED_SHARE))
    return first + take(rest, n - len(first))


def main(root, blocks, seed):
    csv.field_size_limit(sys.maxsize)
    index = list(csv.DictReader(open(root / "data/derived/caselaw/case-index.csv")))
    modelled = {c for m, b in json.load(open(blocks)).items() if "Houston" not in m for c in b["primary"]}
    seen = read_already(root)
    for r in index:
        r["cites"] = {}
        for part in filter(None, r["sections"].split(";")):
            key, n = part.rsplit("=", 1)
            r["cites"][key.replace(":", " ")] = int(n)
    pool = [r for r in index if r["cluster"] not in seen and 2500 <= int(r["chars"]) <= 200_000]

    rng = random.Random(seed)
    taken, out = set(), []
    # before the modern codes, only the Constitution of 1876 is still in the corpus
    constitution = sorted({s for r in pool for s in r["cites"] if s.startswith("CN ")})
    for group, sections in [("old", constitution), ("existing", sorted(modelled))] + list(GROUPS.items()):
        want = set(sections)
        rows = []
        for r in pool:
            hit = {s: n for s, n in r["cites"].items() if s in want}
            if not hit or r["cluster"] in taken or (group == "old" and not "1876" <= r["date"][:4] < "1960"):
                continue
            strength = max(hit.values())
            if group not in ("existing", "old") and strength < 2:
                continue
            rows.append({**r, "strength": strength, "hit": sorted(hit, key=lambda s: -hit[s])[:4]})
        picked = draw(rows, QUOTA.get(group, PER_GROUP), rng)
        # batches share sections, so one agent reads cases about the same rules
        picked.sort(key=lambda r: (r["hit"][0], r["date"]))
        for i, r in enumerate(picked):
            taken.add(r["cluster"])
            out.append({"group": group, "batch": f"{group}-{i // BATCH + 1:03d}", "cluster": r["cluster"],
                        "court": r["court"], "date": r["date"], "outcome": r["outcome"],
                        "overrules": r["overrules"], "cited_by": r["cited_by"],
                        "sections": ";".join(r["hit"]), "name": r["name"]})
        print(f"{group:20} drawn {len(picked):5} of {len(rows):6}", file=sys.stderr)

    path = root / "results" / "case-sample.csv"
    with open(path, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(out[0]), lineterminator="\n")
        w.writeheader()
        w.writerows(out)
    by = collections.Counter(r["outcome"] for r in out)
    eras = collections.Counter(r["date"][:3] + "0s" for r in out)
    print(f"{len(out)} opinions in {len({r['batch'] for r in out})} batches -> {path.relative_to(root)}")
    print("outcomes:", dict(by))
    print("decades:", dict(sorted(eras.items())))


if __name__ == "__main__":
    a = sys.argv[1:]
    seed = 20261211
    if "--seed" in a:
        i = a.index("--seed")
        seed = int(a[i + 1])
        del a[i:i + 2]
    if len(a) != 2:
        sys.exit(__doc__)
    main(pathlib.Path(a[0]).resolve(), pathlib.Path(a[1]), seed)
