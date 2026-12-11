#!/usr/bin/env python3
"""Check every rules file and write the coverage table.

    python3 -I tools/check_rules.py <project root> [--jobs N]

For each TxLaw/Rules/<CODE>/<Id>.lean:
  - compiles alone with `lake env lean`, with no errors and no warnings
  - contains no sorry, axiom, native_decide, unsafe or Mathlib import, except that a
    theorem inside `namespace CaseLaw` whose type is `Settled q` may be proved by
    `sorry` (a question only case law can settle; see TxLaw/Rules/Core.lean)
  - has a `cites` list, and every cited section is in the corpus
  - counts definitions, theorems and worked examples
  - a Houston file (TxLaw/Rules/Houston/) declares no def, abbrev, inductive or structure
    that TxLaw/Rules/Houston/Common.lean declares: it opens Common instead

Writes  TxLaw/Rules.lean        imports every file that passes
        results/rules.csv       one row per file
        results/rules.json      totals, including how many sections the passing files cite

A file that fails is left out of TxLaw/Rules.lean, so `lake build` stays green.
"""
import concurrent.futures
import csv
import json
import pathlib
import re
import subprocess
import sys

FORBIDDEN = re.compile(r"\bsorry\b|^\s*axiom\b|\bnative_decide\b|\bunsafe\b|^\s*import\s+Mathlib", re.M)
CITES = re.compile(r"def cites\s*:\s*List \(Code × String\)\s*:=\s*\[(.*?)\]\s*$", re.S | re.M)
PAIR = re.compile(r'\(\s*\.([A-Z0-9]{2})\s*,\s*"([^"]+)"\s*\)')


CASELAW_BLOCK = re.compile(r"^namespace CaseLaw\s*$(.*?)^end CaseLaw\s*$", re.S | re.M)
STUB = re.compile(r"^\s*theorem\s+(\S+)\s*:\s*Settled\s+\S+\s*:=\s*sorry\s*$", re.M)


def caselaw_lines(src):
    """Line numbers (1-based) inside `namespace CaseLaw ... end CaseLaw` blocks."""
    lines = set()
    for m in CASELAW_BLOCK.finditer(src):
        start = src.count("\n", 0, m.start()) + 1
        end = src.count("\n", 0, m.end()) + 1
        lines.update(range(start, end + 1))
    return lines


def strip_comments(src):
    src = re.sub(r"/-.*?-/", "", src, flags=re.S)
    return re.sub(r"--[^\n]*", "", src)


DECL = re.compile(r"^\s*(?:private\s+|protected\s+|@\[[^\]]*\]\s*)*(?:def|abbrev|inductive|structure)\s+(?:_root_\.TxLaw\.Rules\.)?([^\s:({\[]+)", re.M)
COMMON = pathlib.Path("TxLaw/Rules/Houston/Common.lean")


def declared(src):
    return set(DECL.findall(strip_comments(src))) - {"cites", "houstonCites"}


def check(root, path, common_names=frozenset()):
    rel = path.relative_to(root)
    src = path.read_text()
    code_only = strip_comments(src)
    stubs = []
    for m in CASELAW_BLOCK.finditer(code_only):
        stubs += STUB.findall(m.group(1))
    # the allowed stubs are removed before the forbidden-word scan; any other sorry still counts
    scan = CASELAW_BLOCK.sub(lambda m: STUB.sub("", m.group(0)), code_only)
    row = {"file": str(rel), "code": path.parent.name if path.parent.name != "Rules" else "",
           "block": path.stem, "lines": src.count("\n") + 1}
    row["theorems"] = len(re.findall(r"^\s*(?:private\s+)?theorem\s", code_only, re.M))
    row["examples"] = len(re.findall(r"^\s*example\b", code_only, re.M))
    row["defs"] = len(re.findall(r"^\s*(?:private\s+)?(?:def|abbrev)\s", code_only, re.M))
    row["forbidden"] = ";".join(sorted({m.group(0).strip() for m in FORBIDDEN.finditer(scan)}))
    row["caselaw_stubs"] = len(stubs)
    m = CITES.search(code_only)
    cites = PAIR.findall(m.group(1)) if m else []
    row["cites"] = " ".join(f"{c}:{l}" for c, l in cites)
    row["has_cites_guard"] = int("#guard citesExist cites" in code_only)
    # a Houston rules file uses the shared module rather than restating it
    own = declared(src) & common_names if rel.parent == COMMON.parent and rel != COMMON else set()
    row["redefines_common"] = " ".join(sorted(own))
    p = subprocess.run(["lake", "env", "lean", str(rel)], cwd=root, capture_output=True, text=True, timeout=900)
    out = (p.stdout + p.stderr).strip()
    allowed = caselaw_lines(src)
    msgs = re.split(r"\n(?=\S+\.lean:\d+:\d+: )", out) if out else []
    other = []
    for msg in msgs:
        m = re.match(r"\S+\.lean:(\d+):\d+: warning: declaration uses [`']sorry[`']\s*$", msg.strip())
        if not (m and int(m.group(1)) in allowed):
            other.append(msg)
    out = "\n".join(other).strip()
    row["compile_ok"] = int(p.returncode == 0 and "error" not in out)
    row["clean"] = int(row["compile_ok"] and out == "")
    row["messages"] = out[:500].replace("\n", " | ")
    row["passes"] = int(row["clean"] and not row["forbidden"] and bool(cites) and row["has_cites_guard"]
                        and not row["redefines_common"])
    return row, cites


def main(root, jobs):
    files = sorted(p for p in (root / "TxLaw" / "Rules").rglob("*.lean") if p.name != "Core.lean")
    # the shared modules must be built before files that import them can be compiled alone
    shared = ["TxLaw.Rules.Core"] + (["TxLaw.Rules.Houston.Common"] if (root / COMMON).exists() else [])
    subprocess.run(["lake", "build", *shared], cwd=root, capture_output=True, text=True, timeout=1800)
    common_names = frozenset(declared((root / COMMON).read_text())) if (root / COMMON).exists() else frozenset()
    rows, cited = [], set()
    with concurrent.futures.ThreadPoolExecutor(jobs) as ex:
        for row, cites in ex.map(lambda p: check(root, p, common_names), files):
            rows.append(row)
            if row["passes"]:
                cited.update(cites)
    rows.sort(key=lambda r: r["file"])
    res = root / "results"
    with open(res / "rules.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    good = [r for r in rows if r["passes"]]
    imports = ["-- Generated by tools/check_rules.py: every rules file that compiles cleanly. Do not edit.",
               "import TxLaw.Rules.Core"]
    imports += ["import " + r["file"][:-len(".lean")].replace("/", ".") for r in good]
    (root / "TxLaw" / "Rules.lean").write_text("\n".join(imports) + "\n")
    totals = {
        "files": len(rows), "passing": len(good),
        "failing": [r["file"] for r in rows if not r["passes"]],
        "codes": sorted({r["code"] for r in good if r["code"]}),
        "sections_cited_by_passing_files": len(cited),
        "theorems": sum(r["theorems"] for r in good),
        "worked_examples": sum(r["examples"] for r in good),
        "caselaw_questions": sum(r["caselaw_stubs"] for r in good),
        "lines": sum(r["lines"] for r in good),
    }
    (res / "rules.json").write_text(json.dumps(totals, indent=2) + "\n")
    print(json.dumps(totals, indent=2))
    for r in rows:
        if not r["passes"]:
            print("FAIL", r["file"], "forbidden=" + r["forbidden"], "cites=" + str(bool(r["cites"])),
                  "guard=" + str(r["has_cites_guard"]), "redefines=" + r["redefines_common"], r["messages"][:300])


if __name__ == "__main__":
    args = sys.argv[1:]
    jobs = int(args[args.index("--jobs") + 1]) if "--jobs" in args else 4
    main(pathlib.Path(args[0]).resolve(), jobs)
