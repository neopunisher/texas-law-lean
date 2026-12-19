/-
CI axiom audit.  Run after `lake build`:

    lake env lean tools/ci/Axioms.lean

Imports `TxLaw` and walks every constant that lives in a `TxLaw.*` module. The
transitive axioms of all of them must be among `propext`, `Classical.choice`
and `Quot.sound`. That rules out `axiom` declarations, `native_decide`
(`Lean.ofReduceBool`) and stray `sorry` (`sorryAx`).

One exception, matching tools/check_rules.py: a theorem named `*_settled` of
type `Settled q` may be proved by `sorry`. Those are skipped, and so is
anything that only reaches `sorryAx` through them (none today).
Exits nonzero (an error) on a violation.
-/
import Lean
import TxLaw

open Lean Elab Command

private def allowed : List Name := [`propext, `Classical.choice, `Quot.sound]

private def isSettledStub (n : Name) : Bool :=
  match n with
  | .str _ s => s.endsWith "_settled"
  | _ => false

private def inTxLaw (env : Environment) (n : Name) : Bool :=
  match env.getModuleIdxFor? n with
  | some i => (`TxLaw).isPrefixOf env.header.moduleNames[i]!
  | none => false

run_cmd liftTermElabM do
  let env ← getEnv
  let mut names : Array Name := #[]
  let mut settled : Nat := 0
  for (n, ci) in env.constants.map₁.toList do
    if !inTxLaw env n then continue
    if n.isInternal then continue
    match ci with
    | .thmInfo _ | .defnInfo _ | .opaqueInfo _ | .axiomInfo _ =>
      if isSettledStub n then settled := settled + 1 else names := names.push n
    | _ => pure ()
  let mut reached : Array Name := #[]
  let mut offenders : Array Name := #[]
  for n in names do
    let ax ← collectAxioms n
    for a in ax do
      unless reached.contains a do reached := reached.push a
    if ax.any (!allowed.contains ·) then offenders := offenders.push n
  logInfo m!"axiom audit: {names.size} TxLaw constants checked, {settled} `_settled` stubs skipped"
  logInfo m!"axioms reached: {reached.toList}"
  unless offenders.isEmpty do
    throwError "{offenders.size} constants reach axioms outside {allowed}, e.g. {offenders.toList.take 20}"
