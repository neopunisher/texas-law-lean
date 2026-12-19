#!/usr/bin/env python3
"""Static CI gates. No Lean build, standard library only.

    python3 -I tools/ci_gates.py [project root]

Checks, over every Lean file under TxLaw/ and TxLaw.lean:
  1. no `axiom`, `opaque`, `native_decide`, `admit`, `import Mathlib`,
     `implemented_by`, `@[extern]` and no `unsafe` declaration
     (comments and string literals are ignored);
  2. `sorry` appears only as `theorem <name>_settled : Settled <q> := sorry`
     inside `namespace CaseLaw ... end CaseLaw`, the one form
     tools/check_rules.py allows (a question only case law can settle);
  3. every file is reachable from TxLaw.lean through `import` lines, so
     `lake build` kernel-checks it (an orphan is silently never built);
  4. every import of a TxLaw module names a file that exists;
  5. every tools/*.py compiles.
Exit status 1 and one line per violation if anything fails.
"""
import pathlib
import py_compile
import re
import sys
import tempfile

root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
errors = []


def err(path, line, msg):
    errors.append(f"{path.relative_to(root)}:{line}: {msg}")


def blank_comments(src):
    """Replace comments and string literals by spaces, keeping newlines."""
    out, i, n = [], 0, len(src)
    while i < n:
        if src.startswith("/-", i):
            depth, j = 1, i + 2
            while j < n and depth:
                if src.startswith("/-", j):
                    depth, j = depth + 1, j + 2
                elif src.startswith("-/", j):
                    depth, j = depth - 1, j + 2
                else:
                    j += 1
            out.append(re.sub(r"[^\n]", " ", src[i:j]))
            i = j
        elif src.startswith("--", i):
            j = src.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i))
            i = j
        elif src[i] == '"':
            j = i + 1
            while j < n and src[j] != '"':
                j += 2 if src[j] == "\\" else 1
            out.append(re.sub(r"[^\n]", " ", src[i:j + 1]))
            i = j + 1
        else:
            out.append(src[i])
            i += 1
    return "".join(out)


FORBIDDEN = [
    (re.compile(r"\baxiom\b"), "axiom"),
    (re.compile(r"(?m)^\s*(?:private\s+|protected\s+|noncomputable\s+)*opaque\b"), "opaque declaration"),
    (re.compile(r"\bnative_decide\b"), "native_decide"),
    (re.compile(r"\badmit\b"), "admit"),
    (re.compile(r"(?m)^\s*import\s+Mathlib"), "import Mathlib"),
    (re.compile(r"\bimplemented_by\b"), "implemented_by"),
    (re.compile(r"@\[[^\]]*\bextern\b"), "@[extern]"),
    (re.compile(r"(?m)^\s*(?:private\s+|protected\s+|noncomputable\s+|partial\s+)*unsafe\s+\w"), "unsafe declaration"),
]
SORRY = re.compile(r"\bsorry\b")
STUB = re.compile(r"\btheorem\s+\S+_settled\s*:\s*Settled\s+\S+\s*:=\s*sorry\b")
# The case harness runs `evalExpr` in MetaM, which needs `unsafe` + `implemented_by`.
# It is metaprogramming: no theorem depends on it (tools/ci/Axioms.lean checks that).
META_OK = {"TxLaw/Cases/Harness.lean": {"implemented_by", "unsafe declaration", "opaque declaration"}}
CASELAW = re.compile(r"^namespace CaseLaw\s*$(.*?)^end CaseLaw\s*$", re.S | re.M)
IMPORT = re.compile(r"(?m)^\s*import\s+(TxLaw[\w.]*)")

files = sorted(root.glob("TxLaw/**/*.lean")) + [root / "TxLaw.lean"]
mod_of = {}
for f in files:
    rel = f.relative_to(root).with_suffix("")
    mod_of[".".join(rel.parts)] = f

imports = {}
for mod, f in mod_of.items():
    raw = f.read_text(encoding="utf-8")
    src = blank_comments(raw)
    for rx, what in FORBIDDEN:
        for m in rx.finditer(src):
            if what in META_OK.get(str(f.relative_to(root)), ()):
                continue
            err(f, src.count("\n", 0, m.start()) + 1, f"forbidden: {what}")
    stubs = [(m.start(), m.end()) for m in STUB.finditer(src)]
    inside = [(m.start(), m.end()) for m in CASELAW.finditer(src)]
    for m in SORRY.finditer(src):
        ok = any(a <= m.start() < b for a, b in stubs) and any(a <= m.start() < b for a, b in inside)
        if not ok:
            err(f, src.count("\n", 0, m.start()) + 1,
                "`sorry` outside `theorem <q>_settled : Settled <q> := sorry` in namespace CaseLaw")
    imports[mod] = IMPORT.findall(src)
    for dep in imports[mod]:
        if dep not in mod_of:
            err(f, 1, f"imports {dep}, which is not a file under TxLaw/")

seen, todo = set(), ["TxLaw"]
while todo:
    m = todo.pop()
    if m in seen or m not in imports:
        continue
    seen.add(m)
    todo.extend(imports[m])
for mod in sorted(set(mod_of) - seen):
    err(mod_of[mod], 1, "not imported (directly or not) by TxLaw.lean, so `lake build` never checks it")

with tempfile.TemporaryDirectory() as tmp:
    for py in sorted((root / "tools").rglob("*.py")):
        try:
            py_compile.compile(str(py), cfile=str(pathlib.Path(tmp) / "x.pyc"), doraise=True)
        except py_compile.PyCompileError as e:
            err(py, 1, f"does not compile: {e.msg.strip().splitlines()[-1]}")

if errors:
    print("\n".join(errors))
    print(f"\n{len(errors)} violation(s) in {len(files)} Lean files")
    sys.exit(1)
print(f"static gates passed: {len(files)} Lean files, {len(seen)} reachable from TxLaw.lean")
