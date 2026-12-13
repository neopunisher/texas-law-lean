#!/usr/bin/env python3
"""Check the numeric thresholds in the rules blocks against the words they quote,
with Semantica (github.com/richardsondx/semantica). A pilot: optional, not in CI.

    pip install "git+https://github.com/richardsondx/semantica@0b70dd0e6a63da09b3bd658804afce1efc241ae0"
    python3 -I tools/semantica_check.py <project root>

What it looks at. A definition in TxLaw/Rules whose doc comment quotes the statute
and whose body is a conjunction of comparisons, such as

    /-- (e)(2)(A): "$100 or more but less than $750" -/
    def e2A (f : Facts) : Bool := 100_00 ≤ f.value && f.value < 750_00

Semantica grounds the quote clause by clause (its compositional pipeline, C1). Its
grounded comparisons are on one number (age, amount, fine, days, hours...). The
definition's comparisons are on one number too (here f.value). The numeric part
of each is checked by Semantica's kernel over every boundary point. Conjuncts
that are not comparisons (yes/no facts) are left out, as Semantica leaves out
the words it carries as opaque.

Verdicts, one row per definition in results/semantica.csv:
  VERIFIED        the quote grounds fully and the numeric parts agree
  ATOMS_MATCH     every condition Semantica grounded has an equivalent comparison
                  in the definition, but the quote has numbers it did not ground
  COMPLEMENT      the definition tests the other side of the quoted line
  REFUTED         a grounded condition has no equivalent in the definition; the
                  counterexample is the boundary point where they differ
  UNPAIRED        the doc comment quotes several clauses and none matches, or it
                  heads a run of definitions; the quote may belong to another one
  UPSTREAM_BUG    the quote uses wording Semantica is known to ground wrongly at the
                  pinned commit ("not less than", "million"); not checked
  NOT_GROUNDED    Semantica grounded no comparison in the quote
  NO_MATCH        Semantica's grounded numbers are on more than one variable, or the
                  definition compares more than one field; not checked

A REFUTED row is a finding to read by hand: either the definition is wrong, the
quote in its doc comment is not the clause the definition encodes, or Semantica
read the words wrongly. Semantica's money unit is the cent, as ours is; ages are
in years. A field whose name says minutes, hours, days, months or years is
compared after an exact conversion (one hour is 60 minutes); business days and
day/year pairs are not converted and come out NO_MATCH.

Writes  results/semantica.csv   one row per definition checked
        results/semantica.json  totals and the Semantica commit
"""
import csv
import json
import pathlib
import re
import sys

try:
    from semantica.compositional import interpret_source_compositional
    from semantica.kernel import check_equivalence
    from semantica.sir import Expr, Domain
except ImportError:
    sys.exit("semantica is not installed; see the top of this file for the pinned install line")

SEMANTICA_COMMIT = "0b70dd0e6a63da09b3bd658804afce1efc241ae0"

# Wording that grounds wrongly at SEMANTICA_COMMIT (reported upstream):
#   "not less than three days"        grounds as days < 3
#   "not more than 90 days prior"     grounds as days > 90
#   "in no event less than 15 days"   grounds as days < 15
#   "not redeemed within 30 days"     grounds as days >= 30 (within is <= 30)
#   "at least $3 million"             grounds as amount >= 300 cents
# A negation before "more than" / "less than" is flipped or dropped in some
# clauses and not others, so every such quote is set aside.
UPSTREAM_BUG = re.compile(
    r"\b(?:not|no)\b(?:\W+\w+){0,3}?\W+(?:less|fewer|more|greater|later|earlier)\s+than\b"
    r"|\bnot\b(?:\W+\w+){0,3}?\W+within\b"
    r"|\b(?:million|billion)\b", re.I)

# Units. Semantica's variables carry a unit; a Lean field's unit is read from
# its name. Exact conversions only: a year is not a whole number of days.
REF_UNIT = {"age": "year", "years": "year", "months": "month", "days": "day",
            "hours": "hour", "minutes": "minute"}
LEAN_UNIT = [("minute", "minute"), ("hour", "hour"), ("businessday", None), ("day", "day"),
             ("month", "month"), ("year", "year"), ("age", "year")]
SCALE = {("year", "month"): 12, ("day", "hour"): 24, ("hour", "minute"): 60, ("day", "minute"): 1440}


def lean_unit(term):
    name = term.split(".")[-1].lower()
    for key, unit in LEAN_UNIT:
        if key in name:
            return unit or "other"
    return None

DOC_DEF = re.compile(
    r"/--(?P<doc>(?:(?!-/).)*?)-/\s*"
    r"(?:@\[[^\]]*\]\s*)?(?:private\s+|protected\s+)?(?:def|abbrev)\s+(?P<name>[^\s:({\[]+)"
    r"(?P<params>(?:\s*[(\[{][^)\]}]*[)\]}])*)\s*:\s*(?:Bool|Prop)\s*:=\s*"
    r"(?P<body>.*?)(?=\n\s*\n|\n\s*/--|\n\s*(?:def|theorem|abbrev|example|structure|inductive|end|namespace|@\[)\b)",
    re.S)
QUOTE = re.compile(r"[\"“]([^\"”]{3,400})[\"”]")
NUM = r"\d[\d_]*"
TERM = r"[A-Za-z_][\w.']*"
ATOM = re.compile(rf"^\(?\s*(?:(?P<l>{TERM})\s*(?P<op>≤|≥|<|>|=|<=|>=)\s*(?P<r>{NUM})"
                  rf"|(?P<l2>{NUM})\s*(?P<op2>≤|≥|<|>|=|<=|>=)\s*(?P<r2>{TERM}))\s*\)?$")
FLIP = {"<": ">", ">": "<", "≤": "≥", "≥": "≤", "=": "="}
ASCII = {"<=": "≤", ">=": "≥"}
SIR_OP = {"≤": "<=", "≥": ">=", "<": "<", ">": ">", "=": "=="}
NUMBER_WORDS = r"one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|fifteen|twenty|thirty|sixty|ninety"
NUMBERS = re.compile(rf"\$?\d[\d,]*(?:\.\d+)?|\b(?:{NUMBER_WORDS})\b", re.I)


def lean_atoms(body):
    """The comparisons of a body that is a conjunction, as (term, op, n).
    None if the body is anything else (a disjunction, a call, a match...)."""
    body = re.sub(r"--[^\n]*", "", body)
    body = " ".join(body.split())
    if re.search(r"\|\||∨|\bif\b|\bmatch\b|\bfun\b|¬|!|\bnot\b|\+|\*|-(?!-)|/", body):
        return None
    out = []
    for part in re.split(r"&&|∧", body):
        part = part.strip()
        while part.startswith("(") and part.endswith(")") and part.count("(") == 1:
            part = part[1:-1].strip()
        if not part:
            return None
        m = ATOM.match(part)
        if m:
            if m.group("l"):
                term, op, n = m.group("l"), m.group("op"), m.group("r")
            else:
                term, op, n = m.group("r2"), FLIP[ASCII.get(m.group("op2"), m.group("op2"))], m.group("l2")
            out.append((term, ASCII.get(op, op), int(n.replace("_", ""))))
        elif re.fullmatch(rf"\(?\s*{TERM}\s*\)?", part) and part not in ("true", "false"):
            continue  # a yes/no fact, which the comparison check leaves out
        else:
            return None
    return out


def flatten_and(e):
    if e.kind == "and":
        for a in e.args:
            yield from flatten_and(a)
    else:
        yield e


def grounded_atoms(expr):
    """Semantica's grounded comparisons, if the reference is a conjunction."""
    atoms = []
    for leaf in flatten_and(expr):
        if leaf.kind == "compare" and isinstance(leaf.value, int):
            atoms.append((leaf.var, leaf.op, leaf.value))
        elif leaf.kind in ("var", "const"):
            continue
        else:
            return None
    return atoms


def sir(atoms, var):
    exprs = [Expr.compare(var, SIR_OP.get(op, op), n) for _, op, n in atoms]
    e = exprs[0]
    for x in exprs[1:]:
        e = Expr("and", args=(e, x))
    return e


def domain(var, consts):
    pts = {0}
    for c in consts:
        pts.update({max(c - 1, 0), c, c + 1})
    pts.add(max(pts) + 1)
    return Domain(variables={var: {"type": "int", "values": sorted(pts)}})


NEG = {"<": "≥", "≥": "<", ">": "≤", "≤": ">"}


def complement(r, a, var, dom):
    """The definition is the negation of the quoted condition (it tests the other
    side of the line, e.g. a child is under the "18 years of age or older" adult)."""
    if r[1] not in NEG:
        return False
    neg = (r[0], NEG[r[1]], r[2])
    return check_equivalence(sir([neg], var), sir([a], var), dom).state == "VERIFIED"


def check(quote, atoms):
    if UPSTREAM_BUG.search(quote):
        return "UPSTREAM_BUG", "", ""
    try:
        interp = interpret_source_compositional(quote)
    except Exception as e:  # Semantica refuses: open texture, opaque-only modality...
        return "NOT_GROUNDED", "", f"refused: {str(e)[:120]}"
    ref = grounded_atoms(interp.expr)
    reference = str(interp.expr)
    if not ref:
        return "NOT_GROUNDED", reference, ""
    rvars = {v for v, _, _ in ref}
    lterms = {t for t, _, _ in atoms}
    if len(rvars) != 1 or len(lterms) != 1:
        return "NO_MATCH", reference, ""
    var = rvars.pop()
    ref = [(var, {"<=": "≤", ">=": "≥", "==": "="}.get(op, op), n) for _, op, n in ref]
    ru, lu = REF_UNIT.get(var), lean_unit(next(iter(lterms)))
    if ru and not lu:
        return "NO_MATCH", reference, f"the quote counts {ru}s; the definition's field names no unit"
    if ru and lu and ru != lu:
        k = SCALE.get((ru, lu))
        if not k:
            return "NO_MATCH", reference, f"units differ: {ru} in the quote, {lu} in the definition"
        # "within one hour" on minutes is minutes <= 60; a strict bound scales the same way
        ref = [(v, op, n * k) for v, op, n in ref]
    consts = [n for _, _, n in ref] + [n for _, _, n in atoms]
    dom = domain(var, consts)
    # every condition Semantica grounded must have an equivalent comparison
    for r in ref:
        rs = sir([r], var)
        if not any(check_equivalence(rs, sir([a], var), dom).state == "VERIFIED" for a in atoms):
            if len(ref) == 1 and len(atoms) == 1 and complement(r, atoms[0], var, dom):
                return "COMPLEMENT", reference, ""
            res = check_equivalence(rs, sir(atoms, var), dom)
            return "REFUTED", reference, json.dumps(res.counterexample or {})
    # numbers the quote states, leaving out subdivision marks and citations
    bare = re.sub(r"\(\w{1,4}\)|(?:Chapter|Section|Sec\.|Title|Subchapter|Article|§+)\s*[\w.\-]+", "", quote)
    numbers = len(NUMBERS.findall(bare))
    if numbers > len(ref):
        return "ATOMS_MATCH", reference, ""
    res = check_equivalence(sir(ref, var), sir(atoms, var), dom)
    if res.state == "VERIFIED":
        # the check has teeth: moving any one boundary by one must be refuted
        strict = {"<": "≤", "≤": "<", ">": "≥", "≥": ">"}
        muts = [atoms[:i] + [(t, strict[op], n)] + atoms[i + 1:]
                for i, (t, op, n) in enumerate(atoms) if op in strict]
        caught = sum(check_equivalence(sir(ref, var), sir(m, var), dom).state != "VERIFIED" for m in muts)
        return "VERIFIED", reference, f"boundary mutations refuted: {caught}/{len(muts)}"
    return "REFUTED", reference, json.dumps(res.counterexample or {})


def main(root):
    root = pathlib.Path(root)
    rows = []
    for path in sorted((root / "TxLaw" / "Rules").rglob("*.lean")):
        src = path.read_text()
        for m in DOC_DEF.finditer(src):
            atoms = lean_atoms(m.group("body"))
            if not atoms:
                continue
            quotes = QUOTE.findall(m.group("doc"))
            if not quotes:
                continue
            line = src.count("\n", 0, m.start("name")) + 1
            results = [(q, *check(" ".join(q.split()), atoms)) for q in quotes]
            # one row per definition: a doc comment often quotes several clauses, so the
            # definition counts as checked if any quote matches it
            order = ["VERIFIED", "ATOMS_MATCH", "COMPLEMENT", "UPSTREAM_BUG", "REFUTED", "UNPAIRED", "NO_MATCH", "NOT_GROUNDED"]
            refuted = [r for r in results if r[1] == "REFUTED"]
            grounded = [r for r in results if r[1] not in ("NOT_GROUNDED",)]
            shared = re.match(r"\s*\n\s*(?:private\s+)?(?:def|abbrev)\b", src[m.end():])
            if refuted and (len(grounded) > 1 or (shared and len(quotes) > 1)):
                # several quoted clauses and none matches, or one comment over a run of
                # definitions: the quote may belong to another one, so no pairing is claimed
                results = [(q, "UNPAIRED", ref, d) for q, _, ref, d in refuted]
            q, verdict, reference, detail = min(results, key=lambda r: order.index(r[1]))
            rows.append({
                "file": str(path.relative_to(root)), "line": line, "def": m.group("name"),
                "verdict": verdict, "quote": " ".join(q.split()),
                "lean": " ∧ ".join(f"{t} {op} {n}" for t, op, n in atoms),
                "semantica": reference, "counterexample": detail})
    out = root / "results"
    with open(out / "semantica.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]) if rows else ["file"])
        w.writeheader()
        w.writerows(rows)
    totals = {}
    for r in rows:
        totals[r["verdict"]] = totals.get(r["verdict"], 0) + 1
    summary = {"semantica_commit": SEMANTICA_COMMIT, "definitions_checked": len(rows),
               "verdicts": dict(sorted(totals.items()))}
    (out / "semantica.json").write_text(json.dumps(summary, indent=1) + "\n")
    print(json.dumps(summary, indent=1))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else ".")
