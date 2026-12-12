#!/usr/bin/env python3
"""Topologically sort the authorities the formalized decisions rest on.

    python3 -I tools/authority_graph.py .

Reads every `TxLaw.Authority.Node` in TxLaw/ and in the cases that declare one,
checks that keys are unique, that each `restsOn` key exists, that there is no
cycle, and that each node's `words` occur in the file it names. Writes

  TxLaw/Graph.lean             the order, proved by the kernel to put every node
                               after what it rests on
  TxLaw/Authorities.lean       imports every module that declares a node, so that
                               `lake build` checks them
  results/authority-graph.json every node, with its level
  docs/SCOTX-2026-12-04.md     the decisions and the order, for reading

Run from the project root after `lake build`. Exits 1 if any check fails.
"""
import concurrent.futures
import json
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
DUMP = (ROOT / "tools/authority_dump.lean").read_text()
DAY = "2026-12-04"


def run_dump(text):
    with tempfile.NamedTemporaryFile("w", suffix=".lean", delete=False) as f:
        f.write(text)
        path = f.name
    env = dict(__import__("os").environ, TXLAW_CASE_OUT="")
    env.pop("TXLAW_CASE_OUT")
    p = subprocess.run(["lake", "env", "lean", path], cwd=ROOT, capture_output=True, text=True, env=env)
    pathlib.Path(path).unlink()
    nodes = [json.loads(l) for l in p.stdout.splitlines() if l.startswith('{"')]
    if p.returncode != 0:
        sys.exit("lean failed:\n" + (p.stdout + p.stderr)[-4000:])
    return nodes


def library_modules():
    out = []
    for f in sorted((ROOT / "TxLaw").rglob("*.lean")):
        if f.name in ("Graph.lean", "Authority.lean", "Authorities.lean"):
            continue
        if "TxLaw.Authority" in f.read_text():
            out.append(str(f.relative_to(ROOT))[:-5].replace("/", "."))
    return out


def collect():
    mods = library_modules()
    head = "import Lean\nimport TxLaw.Authority\n"
    subprocess.run(["lake", "build", *mods], cwd=ROOT, check=True, capture_output=True)
    nodes = run_dump(head + "".join(f"import {m}\n" for m in mods) + DUMP)
    cases = [f for f in sorted((ROOT / "cases").glob("*/Case.lean")) if "TxLaw.Authority.Node" in f.read_text()]
    with concurrent.futures.ThreadPoolExecutor(8) as ex:
        for case, got in zip(cases, ex.map(lambda f: run_dump(head + f.read_text() + "\n" + DUMP), cases)):
            own = [n for n in got if n["kind"] == "decision" and n["module"] == ""]
            if not own:
                sys.exit(f"{case}: no decision node")
            for n in got:
                if n["module"] == "":
                    n["file"] = str(case.relative_to(ROOT))
                    nodes.append(n)
    for n in nodes:
        n.setdefault("file", n["module"].replace(".", "/") + ".lean")
    return nodes


def normal(s):
    s = s.replace("“", '"').replace("”", '"').replace("’", "'").replace("‘", "'")
    s = s.replace("­", "")
    # page numbers and form feeds that pdftotext leaves between pages
    s = re.sub(r"\n[ \t\f]*\d{1,3}[ \t]*(?=\n)", "\n", s)
    return " ".join(s.split())


_SOURCES = {}


def source_text(path):
    if path not in _SOURCES:
        f = ROOT / path
        if not f.is_file():
            _SOURCES[path] = None
        elif f.suffix == ".jsonl":
            rows = (json.loads(l) for l in f.read_text().splitlines())
            _SOURCES[path] = normal("\n".join(r.get("text", "") for r in rows))
        else:
            _SOURCES[path] = normal(f.read_text(errors="replace"))
    return _SOURCES[path]


def check(nodes):
    bad = []
    by_key = {}
    for n in sorted(nodes, key=lambda n: (n["key"], n["decl"])):
        old = by_key.get(n["key"])
        if old is None:
            by_key[n["key"]] = n
        elif (old["cite"], old["kind"]) != (n["cite"], n["kind"]) or old["restsOn"] != n["restsOn"]:
            bad.append(f"key {n['key']} declared twice and differently: {old['decl']} ({old['file']}) "
                       f"and {n['decl']} ({n['file']})")
    for n in nodes:
        for d in n["restsOn"]:
            if d not in by_key:
                bad.append(f"{n['key']} ({n['file']}) rests on {d}, which has no node")
        if not n["words"] or not n["source"]:
            bad.append(f"{n['key']} ({n['file']}): no words or source")
            continue
        text = source_text(n["source"])
        if text is None:
            bad.append(f"{n['key']}: no file {n['source']}")
        elif normal(n["words"]) not in text:
            bad.append(f"{n['key']} ({n['file']}): words not found in {n['source']}: {n['words'][:80]}")
    return by_key, bad


def sort(by_key):
    """Levels: a node's level is one more than the highest level it rests on."""
    level, stack = {}, []

    def visit(k):
        if k in level:
            return level[k]
        if k in stack:
            sys.exit("cycle: " + " -> ".join(stack[stack.index(k):] + [k]))
        stack.append(k)
        deps = [d for d in by_key[k]["restsOn"] if d in by_key]
        level[k] = 1 + max((visit(d) for d in deps), default=-1)
        stack.pop()
        return level[k]

    for k in sorted(by_key):
        visit(k)
    order = sorted(by_key, key=lambda k: (level[k], by_key[k]["kind"] == "decision", k))
    return order, level


def write_lean(by_key, order):
    index = {k: i for i, k in enumerate(order)}
    rows = []
    for k in order:
        deps = ", ".join(str(index[d]) for d in sorted(set(by_key[k]["restsOn"]), key=lambda d: index.get(d, -1))
                         if d in index)
        rows.append(f'  ({json.dumps(k, ensure_ascii=False)}, [{deps}])')
    body = ",\n".join(rows)
    (ROOT / "TxLaw/Graph.lean").write_text(f"""/-!
# The order the authorities were formalized in

Generated by `tools/authority_graph.py`. Do not edit. Each entry is a node's
key and the positions, in this list, of the nodes it rests on.
-/

namespace TxLaw.Graph

set_option maxRecDepth 10000

def order : List (String × List Nat) := [
{body}
]

/-- Every entry rests only on entries before it. -/
def dependenciesFirst : List (String × List Nat) → Nat → Bool
  | [], _ => true
  | (_, deps) :: rest, i => deps.all (· < i) && dependenciesFirst rest (i + 1)

/-- The list is a topological order of the dependency graph. -/
theorem order_is_topological : dependenciesFirst order 0 = true := by decide +kernel

end TxLaw.Graph
""")


def claims(slug):
    f = ROOT / "cases" / slug / "report.json"
    if not f.is_file():
        return None
    return json.loads(f.read_text())["summary"]


def write_imports():
    mods = [m for m in library_modules() if m != "TxLaw.Authorities"]
    (ROOT / "TxLaw/Authorities.lean").write_text(
        "-- Generated by tools/authority_graph.py: every module that declares an authority node. Do not edit.\n"
        + "".join(f"import {m}\n" for m in mods) + "import TxLaw.Graph\n")


def write_doc(by_key, order, level):
    records = [json.loads(f.read_text()) for f in sorted((ROOT / "data/derived/scotx" / DAY).glob("*.json"))]
    L = ["# Supreme Court of Texas, opinions of 4 December 2026", "",
         "Generated by `python3 -I tools/authority_graph.py .`. The opinions are fetched by",
         f"`tools/fetch_scotx.py . {DAY}`; each decision is a case in `cases/`, and the rules",
         "it rests on are in `TxLaw/Rules/`, `TxLaw/CourtRules/` and `TxLaw/Precedent/`.",
         "Machine-written and not reviewed by a lawyer. Not legal advice.", "",
         "## Decisions", "",
         "| Docket | Case | What the Court did | Claims | Failing |", "|---|---|---|---|---|"]
    for r in sorted(records, key=lambda r: r["docket"][0]):
        slug = r["slug"]
        s = claims(slug) if slug in by_key else None
        name = f"[{r['name']}](../cases/{slug}/case.md)" if s else r["name"]
        disp = r["disposition"].replace("|", "\\|")
        L.append(f"| {', '.join(r['docket'])} | {name} | {disp} | "
                 f"{s['claims'] if s else 'not formalized'} | {s['claimsFailed'] if s else ''} |")
    edges = sum(len(set(n["restsOn"])) for n in by_key.values())
    kinds = {}
    for n in by_key.values():
        kinds[n["kind"]] = kinds.get(n["kind"], 0) + 1
    L += ["", "## Dependency order", "",
          f"{len(by_key)} nodes ({', '.join(f'{v} {k}' for k, v in sorted(kinds.items()))}), "
          f"{edges} edges. Level 0 rests on nothing formalized here; each later level rests only on "
          "earlier ones. `TxLaw/Graph.lean` has the same order, checked by the kernel.", ""]
    for lv in range(max(level.values()) + 1):
        L += [f"### Level {lv}", ""]
        for k in order:
            if level[k] != lv:
                continue
            n = by_key[k]
            rests = f" — rests on {', '.join('`' + d + '`' for d in n['restsOn'])}" if n["restsOn"] else ""
            L.append(f"- `{k}` ({n['kind']}) {n['cite']}: {n['supplies']}{rests}")
        L.append("")
    also = sorted({a for n in by_key.values() for a in n["alsoRelies"]})
    L += ["## Where the graph stops", "",
          f"{len(also)} authorities that the formalized ones rely on and that are not formalized "
          "themselves:", ""]
    L += [f"- {a}" for a in also]
    (ROOT / f"docs/SCOTX-{DAY}.md").write_text("\n".join(L) + "\n")


def main():
    nodes = collect()
    by_key, bad = check(nodes)
    order, level = sort(by_key)
    write_lean(by_key, order)
    write_imports()
    (ROOT / "results/authority-graph.json").write_text(json.dumps(
        [dict(by_key[k], level=level[k]) for k in order], indent=1, ensure_ascii=False) + "\n")
    write_doc(by_key, order, level)
    p = subprocess.run(["lake", "env", "lean", "TxLaw/Graph.lean"], cwd=ROOT, capture_output=True, text=True)
    if p.returncode != 0:
        bad.append("TxLaw/Graph.lean does not compile: " + p.stdout[-500:])
    print(f"{len(by_key)} nodes, {max(level.values()) + 1} levels, {len(bad)} problems")
    for b in bad:
        print(" ", b)
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
