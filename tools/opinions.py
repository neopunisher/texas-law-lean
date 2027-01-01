#!/usr/bin/env python3
"""data/opinions: the text of every opinion a `Ruling` or `AgOpinion` quotes, in git.

    python3 -I tools/opinions.py <project root>           (copy in what is newly relied on)
    python3 -I tools/opinions.py <project root> --prune   (also delete what nothing relies on)

Reads data/derived/caselaw/rulings.json (written by tools/caselaw_dump.lean, which
tools/check_rulings.py runs), so run the checker once after adding a ruling, then
this, then the checker again. The texts come from the gitignored data/raw, where
tools/caselaw_candidates.py and the samplers put them; court opinions are public
records, and the CourtListener copies carry no publisher's editorial matter.

data/opinions/index.json gives each opinion's court, filing date, name and
CourtListener cluster, so the checker needs nothing outside git. Where
CourtListener's court is wrong, set "court" by hand and say why in "court_note";
an entry with a note is never overwritten.
"""
import csv
import json
import pathlib
import re
import shutil
import sys

RAW = "data/raw/caselaw"
HEADER = re.compile(r"court: (\S+)\s+filed: (\d{4}-\d\d-\d\d)\s+CourtListener cluster: (\d+)")


def metadata(root):
    """opinion id -> {court, filed, name, cluster}, from every list the fetch tools write."""
    base = root / RAW
    found = {}

    def add(op, court, filed, name, cluster):
        if court:
            found.setdefault(str(op), {"court": court, "filed": filed or "", "name": name or "",
                                       "cluster": str(cluster or "")})

    runs = sorted(str(p.relative_to(base)) for p in base.glob("run-*/candidates.json"))
    for rel in ["candidates/candidates.json", "packets-wide/candidates.json", *runs]:
        if (base / rel).exists():
            for q in json.load(open(base / rel)):
                for c in q["candidates"]:
                    add(c["opinion"], c["court"], c.get("date_filed"), c.get("case_name"), c.get("cluster"))
    index = {}
    for r in csv.DictReader(open(root / "data/derived/caselaw/case-index.csv", newline="")):
        index[r["cluster"]] = r
    # sample files are named by cluster and hold one or more opinions
    for f in sorted((base / "sample").glob("*.txt")):
        text = f.read_text()
        head = HEADER.search(text[:600])
        row = index.get(head.group(3) if head else f.stem)
        for op in re.findall(r"^===== opinion (\d+) ", text, re.M):
            if head:
                add(op, head.group(1), head.group(2), text.split("\n", 1)[0], head.group(3))
            elif row:
                add(op, row["court"], row["date"], row["name"], row["cluster"])
    return found, index


def source(root, op):
    base = root / RAW
    runs = sorted(str(p.relative_to(base)) for p in base.glob("run-*/opinions"))
    for d in ("candidates/opinions", "packets-wide/opinions", *runs, "sample"):
        if (base / d / f"{op}.txt").exists():
            return base / d / f"{op}.txt"
    return None


def main(root, prune=False):
    d = json.load(open(root / "data/derived/caselaw/rulings.json"))
    out = root / "data/opinions"
    (out / "ag").mkdir(parents=True, exist_ok=True)
    path = out / "index.json"
    entries = json.load(open(path)) if path.exists() else {}
    found, clusters = metadata(root)
    relied = {str(r["opinion"]) for r in d["rulings"]}
    copied, missing = 0, []
    for op in sorted(relied, key=int):
        target = out / f"{op}.txt"
        if not target.exists():
            src = source(root, op)
            if not src:
                missing.append(f"{op}: no text on disk")
                continue
            shutil.copyfile(src, target)
            copied += 1
        if entries.get(op, {}).get("court_note"):
            continue
        head = HEADER.search(target.read_text()[:600])
        meta = found.get(op)
        if not meta and head:
            row = clusters.get(head.group(3), {})
            meta = {"court": head.group(1), "filed": head.group(2),
                    "name": row.get("name", ""), "cluster": head.group(3)}
        if meta:
            entries[op] = meta
        elif op not in entries:
            missing.append(f"{op}: no court known; add it to data/opinions/index.json with a court_note")
    ag = {str(r["opinion"]) for r in d.get("agOpinions", [])}
    for op in sorted(ag):
        target = out / "ag" / f"{op}.txt"
        if not target.exists():
            src = root / f"data/raw/ag-opinions/candidates/opinions/{op}.txt"
            if src.exists():
                shutil.copyfile(src, target)
                copied += 1
            else:
                missing.append(f"ag/{op}: no text on disk")
    unused = [f for f in out.glob("*.txt") if f.stem not in relied] + \
             [f for f in (out / "ag").glob("*.txt") if f.stem not in ag]
    if prune:
        for f in unused:
            f.unlink()
        entries = {k: v for k, v in entries.items() if k in relied}
    path.write_text(json.dumps(dict(sorted(entries.items(), key=lambda kv: int(kv[0]))), indent=1,
                               ensure_ascii=False) + "\n")
    print(json.dumps({"relied": len(relied), "ag": len(ag), "copied": copied,
                      "unused": len(unused), "pruned": bool(prune), "missing": len(missing)}))
    for m in missing:
        print("MISSING", m)
    return 1 if missing else 0


if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if x != "--prune"]
    if len(a) != 1:
        raise SystemExit(__doc__)
    sys.exit(main(pathlib.Path(a[0]).resolve(), "--prune" in sys.argv))
