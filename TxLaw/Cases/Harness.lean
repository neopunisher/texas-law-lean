import Lean
import TxLaw.Invalid

/-!
# Checking a case against the rules

A case file states the facts of one case as values of the types a rules block
defines (`TxLaw.Rules.Theft.Facts`, `TxLaw.Rules.PE.DwiGrading.Case`, ...), then
asks two things of them:

* `#rules facts shown` runs **every** definition of the block that defines the
  type of `facts`, wherever the given values can fill its arguments, and prints
  what each one says about this case. A definition whose last argument is a
  plain enumeration (like `applies f : Grade → Bool`) is run once for each
  value, so conflicts such as two grades applying show up. Optional arguments
  take their defaults. It also lists the
  block's open questions (`CaseLaw`), because some answers depend on them.
  When the first fact is a plain `Day` or `Date`, name the block:
  `#rules in GV.ComputationOfTime filed 30`.
* `#rejected "label" : p` is the same for a result the court rejected (a
  reversed lower court, a party's reading): it agrees when `p` is false.
* `#claim "label" : p` checks one statement about the case, such as what it was
  charged as or what was decided. It is proved by the kernel (`decide`) when it
  holds, and reported as failing, with both sides when it is an equation, when
  it does not. A failing claim is a warning, not an error, so the rest of the
  report still prints.
* `#disputed "label" "why" : p` records a known disagreement: a court said `p`,
  and the text, as the block reads it, does not give it. It passes while `p` is
  false, and fails the day the block starts giving `p`, so a change of reading
  cannot slip by. Use it only with the reason written in `case.md`.

`#rules` also lists the block's `Invalidation`s: words a court struck down
that the code still prints.

The values `#rules` prints are computed, not proved; the claims are proved.

When the environment variable `TXLAW_CASE_OUT` names a file, each command also
appends one JSON object per line to it, for `tools/case.py`.
-/

namespace TxLaw.Cases

open Lean Elab Command Meta
open Lean.Elab.Term (elabTerm elabType synthesizeSyntheticMVarsNoPostponing)

/-! ## Dates

`date y m d : Day` (from `TxLaw.Rules.Core`) is the type dated rules take, such
as `Theft.gradeOn`. Some blocks count days as plain numbers; `day y m d` is
the same day as a `Nat`. -/

/-- `date y m d` as a plain number of days (from 1 March of year 0; only
differences matter). -/
def day (y m d : Nat) : Nat := (TxLaw.Rules.date y m d).n

/-- Day of the week of a plain day number: Monday `0` to Sunday `6`. -/
def weekday (n : Nat) : Nat := (LawCore.Day.weekday ⟨n⟩)

example : day 2024 3 3 - day 2023 3 3 = 366 := by decide
example : weekday (day 2002 5 16) = 3 := by decide  -- a Thursday

/-! ## Evaluation -/

unsafe def evalStringImpl (e : Expr) : MetaM String := evalExpr String (mkConst ``String) e
@[implemented_by evalStringImpl] opaque evalString (e : Expr) : MetaM String

unsafe def evalBoolImpl (e : Expr) : MetaM Bool := evalExpr Bool (mkConst ``Bool) e
@[implemented_by evalBoolImpl] opaque evalBool (e : Expr) : MetaM Bool

/-- `repr v`, as a string, computed. -/
def showValue (v : Expr) : MetaM String := do
  evalString (← instantiateMVars (← mkAppM ``reprStr #[v]))

/-- Append one JSON line to `$TXLAW_CASE_OUT`, if set. -/
def emit (j : Json) : IO Unit := do
  if let some path ← IO.getEnv "TXLAW_CASE_OUT" then
    let h ← IO.FS.Handle.mk path .append
    h.putStrLn j.compress

/-- First paragraph of a docstring, on one line. -/
def firstPara (s : String) : String :=
  let p := (s.trimAscii.toString.splitOn "\n\n").headD ""
  " ".intercalate ((p.splitOn "\n").map (·.trimAscii.toString))

/-! ## Which definitions to run -/

/-- The last component of a name, or "" if it is a number. -/
def lastString (n : Name) : String :=
  match n with
  | .str _ s => s
  | _ => ""

/-- Not a rule: generated helpers, instances, projections, matchers, and the
block's own bookkeeping (`cites`, `CaseLaw`). -/
def isPlumbing (n : Name) : MetaM Bool := do
  let env ← getEnv
  let generated := ["ctorIdx", "toCtorIdx", "noConfusionType", "ctorElim", "ctorElimType",
    "cites", "historicalCites", "versioned"]
  return n.isInternalDetail || isAuxRecursor env n || isNoConfusion env n
    || isMatcherCore env n || env.isProjectionFn n || (← isInstance n)
    || generated.contains (lastString n)
    || n.components.any (fun c => c == `CaseLaw || (lastString c).startsWith "inst")

/-- An inductive type whose constructors take no arguments, with them. -/
def enumCtors? (ty : Expr) : MetaM (Option (List Name)) := do
  let ty ← whnfR ty
  let .const I [] := ty | return none
  let .inductInfo ii ← getConstInfo I | return none
  unless ii.numParams == 0 && ii.numIndices == 0 do return none
  for c in ii.ctors do
    let .ctorInfo ci ← getConstInfo c | return none
    unless ci.numFields == 0 do return none
  return some ii.ctors

/-- One way to run a definition on the case: the full application, and a
label naming any enumerated argument. -/
structure Run where
  label : String
  app : Expr
  type : Expr

/-- How to apply `n` to the given values: every required explicit argument is
filled by a value of its type, optional ones take their default, and at most one
trailing argument of an enumeration type is run for each constructor. -/
def runsFor (n : Name) (vals : Array (Expr × Expr)) : MetaM (List Run) := do
  let ci ← getConstInfo n
  unless ci.levelParams.isEmpty do return []
  forallTelescope ci.type fun xs body => do
    if body.isSort then return []
    let mut args : Array Expr := #[]
    let mut used : Array Bool := vals.map fun _ => false
    let mut enumIdx : Option (Nat × List Name) := none
    let mut filled := 0
    for i in [:xs.size] do
      let x := xs[i]!
      let ld ← x.fvarId!.getDecl
      unless ld.binderInfo.isExplicit do return []
      let ty := ld.type
      if ty.isOptParam then
        args := args.push ty.appArg!
        continue
      if ty.isAutoParam then return []
      -- fill from the case's values, first unused match by type
      let mut found := none
      for j in [:vals.size] do
        if !used[j]! then
          if ← isDefEq ty vals[j]!.2 then
            found := some j
            break
      match found with
      | some j =>
        used := used.set! j true
        args := args.push vals[j]!.1
        filled := filled + 1
      | none =>
        let restOptional ← (xs.extract (i + 1) xs.size).allM fun y =>
          return (← y.fvarId!.getType).isOptParam
        if enumIdx.isNone && restOptional then
          match ← enumCtors? ty with
          | some cs =>
            enumIdx := some (i, cs)
            args := args.push (mkConst ``Unit.unit)  -- placeholder
          | none => return []
        else return []
    if filled == 0 then return []
    -- the result may not mention the bound variables (no dependent results)
    if body.hasLooseBVars || (← pure (xs.any fun x => body.containsFVar x.fvarId!)) then return []
    let f := mkConst n
    match enumIdx with
    | none => return [{ label := "", app := mkAppN f args, type := body }]
    | some (i, cs) =>
      return cs.map fun c =>
        { label := lastString c, app := mkAppN f (args.set! i (mkConst c)), type := body }

/-- A module's name and its declarations, in source order. -/
def moduleDecls (idx : ModuleIdx) : MetaM (Name × Array Name) := do
  let env ← getEnv
  let md := env.header.moduleData[idx.toNat]!
  let mut withLine : Array (Nat × Name) := #[]
  for n in md.constNames do
    let line := (← findDeclarationRanges? n).map (·.range.pos.line) |>.getD 0
    withLine := withLine.push (line, n)
  let sorted := withLine.qsort (fun a b => a.1 < b.1 || (a.1 == b.1 && a.2.toString < b.2.toString))
  return (env.header.moduleNames[idx.toNat]!, sorted.map (·.2))

/-- The module that declares the head constant of `ty`. -/
def moduleOfType (ty : Expr) : MetaM (Option (Name × Array Name)) := do
  let some I := (← whnfR ty).getAppFn.constName? | return none
  let some idx := (← getEnv).getModuleIdxFor? I | return none
  return some (← moduleDecls idx)

/-! ## `#rules` -/

/-- `#rules v₁ v₂ ...`: run every definition of the block that defines the type
of `v₁` that the values can be given to. `#rules in GV.ComputationOfTime v₁ ...`
names the block (the module, without `TxLaw.Rules`), for a case whose first value
is a plain `Day` or `Date`, which no one block defines. -/
syntax (name := rulesCmd) "#rules " ("in " ident)? (ppSpace colGt term:max)+ : command

/-- Runs the open questions of a block: every `OpenQuestion` it declares. -/
def openQuestions (consts : Array Name) : MetaM (Array Json) := do
  let mut out := #[]
  for n in consts do
    let .defnInfo ci ← getConstInfo n | continue
    unless ci.type.isConstOf ``TxLaw.Rules.OpenQuestion do continue
    let q ← evalString (← mkAppM ``LawCore.OpenQuestion.question #[mkConst n])
    let a ← evalString (← mkAppM ``LawCore.OpenQuestion.assumed #[mkConst n])
    out := out.push (Json.mkObj [("name", toString n), ("question", q), ("assumed", a)])
  return out

/-- The holdings a block records against words still in the code. -/
def invalidations (consts : Array Name) : MetaM (Array Json) := do
  let mut out := #[]
  for n in consts do
    let .defnInfo ci ← getConstInfo n | continue
    unless ci.type.isConstOf ``TxLaw.Rules.Invalidation do continue
    let d ← evalString (mkApp (mkConst ``TxLaw.Rules.Invalidation.describe) (mkConst n))
    out := out.push (Json.mkObj [("name", toString n), ("describe", d)])
  return out

@[command_elab rulesCmd] def elabRules : CommandElab := fun stx => do
  let block := stx[1][1]
  let terms := stx[2].getArgs
  liftTermElabM do
    let mut vals : Array (Expr × Expr) := #[]
    let mut facts : Array Json := #[]
    for t in terms do
      let e ← instantiateMVars (← elabTerm t none)
      synthesizeSyntheticMVarsNoPostponing
      let e ← instantiateMVars e
      let ty ← instantiateMVars (← inferType e)
      vals := vals.push (e, ty)
      let shown ← try showValue e catch _ => pure "(no Repr)"
      facts := facts.push (Json.mkObj
        [("term", toString t.prettyPrint), ("type", toString (← ppExpr ty)), ("value", shown)])
    let env ← getEnv
    let (mod, consts) ← if block.isIdent then
        let m := `TxLaw.Rules ++ block.getId
        let some idx := env.getModuleIdx? m
          | throwErrorAt block "#rules: {m} is not a module this case imports"
        moduleDecls idx
      else
        let some found ← moduleOfType vals[0]!.2
          | throwError "#rules: cannot tell which rules block defines {← ppExpr vals[0]!.2}"
        pure found
    let mut rows : Array Json := #[]
    let mut text := s!"Rules in {mod}, run on this case:\n"
    for n in consts do
      let .defnInfo _ ← getConstInfo n | continue
      if ← isPlumbing n then continue
      let runs ← try runsFor n vals catch _ => pure []
      for r in runs do
        let value ← try
            some <$> showValue r.app
          catch _ => pure none
        let some value := value | continue
        let doc := (← findDocString? env n).map firstPara |>.getD ""
        let mut extra : List (String × Json) := []
        if ← isDefEq r.type (mkConst ``TxLaw.Rules.Grade) then
          let mc ← showValue (mkApp (mkConst ``TxLaw.Rules.maxConfinement) r.app)
          let mf ← showValue (mkApp (mkConst ``TxLaw.Rules.maxFine) r.app)
          extra := [("maxConfinement", mc), ("maxFine", mf)]
        let name := if r.label.isEmpty then toString n else s!"{n} .{r.label}"
        rows := rows.push (Json.mkObj ([("name", Json.str (toString n)), ("arg", Json.str r.label),
          ("type", Json.str (toString (← ppExpr r.type))), ("value", Json.str value),
          ("doc", Json.str doc)] ++ extra))
        text := text ++ s!"  {name.replace "TxLaw.Rules." ""} = {value}\n"
    let qs ← openQuestions consts
    unless qs.isEmpty do
      text := text ++ s!"\nOpen questions this block assumes an answer to ({qs.size}):\n"
      for q in qs do
        text := text ++ s!"  - {(q.getObjValAs? String "question").toOption.getD ""}\n" ++
          s!"    assumed: {(q.getObjValAs? String "assumed").toOption.getD ""}\n"
    let invs ← invalidations consts
    unless invs.isEmpty do
      text := text ++ s!"\nWords a court has held invalid ({invs.size}):\n"
      for i in invs do
        text := text ++ s!"  - {(i.getObjValAs? String "describe").toOption.getD ""}\n"
    logInfo text
    emit (Json.mkObj [("kind", "rules"), ("module", toString mod), ("facts", Json.arr facts),
      ("rows", Json.arr rows), ("openQuestions", Json.arr qs), ("invalidations", Json.arr invs)])

/-! ## `#date` -/

/-- `#date "the offense was committed" (date 2014 6 1)`: the day that decides
which text governs what follows, until the next `#date`. The checker lists every
amendment to a block's sections that took effect after it, and marks a result
that relies on the current text as possibly stale. Use the block's dated rules
(`gradeOn d`, ...) to get the text in force on that day. -/
syntax (name := dateCmd) "#date " str ppSpace term:max : command

@[command_elab dateCmd] def elabDate : CommandElab := fun stx => do
  let label := stx[1].isStrLit?.getD ""
  liftTermElabM do
    let e ← elabTerm stx[2] (some (mkConst ``LawCore.Day))
    synthesizeSyntheticMVarsNoPostponing
    let e ← instantiateMVars e
    let n ← evalString (← mkAppM ``toString #[mkApp (mkConst ``LawCore.Day.n) e])
    let shown ← showValue e
    logInfo m!"Governing date: {label}, {shown}"
    emit (Json.mkObj [("kind", "date"), ("label", label), ("day", n.toNat!), ("date", shown)])

/-- The rules modules a term uses, and whether it is given a `Day`
(so it can pick the text in force on that day). -/
def rulesUsed (e : Expr) : MetaM (Array String × Bool) := do
  let env ← getEnv
  let mut mods : Array String := #[]
  let mut dated := false
  for c in e.getUsedConstants do
    if c == ``TxLaw.Rules.date then dated := true
    if let some ci := env.find? c then
      if ci.type.isConstOf ``TxLaw.Rules.Day then dated := true
    if let some idx := env.getModuleIdxFor? c then
      let m := env.header.moduleNames[idx.toNat]!
      if (`TxLaw.Rules).isPrefixOf m && m != `TxLaw.Rules.Core && !mods.contains m.toString then
        mods := mods.push m.toString
  return (mods, dated)

/-! ## `#claim` and `#rejected` -/

/-- Check one statement. With `rejected := false` the court held `p`; with
`rejected := true` the court rejected `p` (a lower court's result it reversed,
a party's reading it refused), so the rules agree with the court when `p` is
false, and `¬ p` is what the kernel proves. -/
def checkClaim (label : String) (pStx : Syntax) (rejected : Bool)
    (disputed : Option String := none) : CommandElabM Unit :=
  liftTermElabM do
    let p ← elabType pStx
    synthesizeSyntheticMVarsNoPostponing
    let p ← instantiateMVars p
    let inst ← synthInstance (mkApp (mkConst ``Decidable) p)
    let pHolds ← evalBool (mkApp2 (mkConst ``Decidable.decide) p inst)
    -- what the court held, and its decision procedure
    let (q, qInst) ← if rejected then do
        let q := mkNot p
        pure (q, ← synthInstance (mkApp (mkConst ``Decidable) q))
      else pure (p, inst)
    let holds := if rejected then !pHolds else pHolds
    let mut sides : List (String × Json) := []
    if let some (_, a, b) := p.eq? then
      let sa ← try showValue a catch _ => pure "?"
      let sb ← try showValue b catch _ => pure "?"
      sides := [("lhs", sa), ("rhs", sb)]
    let mut status := if holds then "computed" else "fails"
    -- a recorded disagreement passes only while the statement is false
    if disputed.isSome then status := if holds then "fails" else "disputed"
    if holds && disputed.isNone then
      -- ask the kernel: `decide q` reduces to `true`
      let pf := mkApp3 (mkConst ``of_decide_eq_true) q qInst (← mkEqRefl (mkConst ``Bool.true))
      let ns ← getCurrNamespace
      let mut i := 1
      while (← getEnv).contains (ns ++ Name.mkSimple s!"claim{i}") do i := i + 1
      let thm := ns ++ Name.mkSimple s!"claim{i}"
      try
        addDecl (.thmDecl { name := thm, levelParams := [], type := q, value := pf })
        status := "proved"
      catch _ => pure ()
    let (mods, dated) ← rulesUsed p
    let pp := toString (← ppExpr p)
    let detail := match sides with
      | [("lhs", a), ("rhs", b)] => s!"\n  left side:  {a.getStr?.toOption.getD ""}\n  right side: {b.getStr?.toOption.getD ""}"
      | _ => ""
    let msg := match status, rejected with
      | "disputed", _ => m!"≠ {label}: the rules disagree, as recorded ({disputed.getD ""})\n  {pp}{detail}"
      | "fails", false =>
        if disputed.isSome then m!"✗ {label}: recorded as disputed, but the rules now give it\n  {pp}"
        else m!"✗ {label}: does not hold under these rules\n  {pp}{detail}"
      | "proved", false => m!"✓ {label}: proved by the kernel\n  {pp}"
      | "proved", true => m!"✓ {label}: rejected, and the rules agree (the kernel proves it false)\n  {pp}{detail}"
      | "computed", _ => m!"✓ {label}: agrees (computed; the kernel could not check it)\n  {pp}"
      | _, false => m!"✗ {label}: does not hold under these rules\n  {pp}{detail}"
      | _, true => m!"✗ {label}: the court rejected this, but it holds under these rules\n  {pp}{detail}"
    if status == "fails" then logWarning msg else logInfo msg
    emit (Json.mkObj ([("kind", Json.str "claim"), ("label", Json.str label),
      ("statement", Json.str pp), ("status", Json.str status), ("rejected", Json.bool rejected),
      ("modules", Json.arr (mods.map Json.str)), ("dated", Json.bool dated)] ++ sides
      ++ (match disputed with | some why => [("disputed", Json.str why)] | none => [])))

/-- `#claim "what was decided" : p`: the court held `p`. Proved by `decide`,
or reported as failing. -/
syntax (name := claimCmd) "#claim " str " : " term : command

/-- `#rejected "what the court of appeals held" : p`: the court rejected `p`.
The rules agree with the court when `p` is false. -/
syntax (name := rejectedCmd) "#rejected " str " : " term : command

/-- `#disputed "what the court said" "why the text does not give it" : p`. -/
syntax (name := disputedCmd) "#disputed " str ppSpace str " : " term : command

@[command_elab disputedCmd] def elabDisputed : CommandElab := fun stx =>
  checkClaim (stx[1].isStrLit?.getD "") stx[4] false (some (stx[2].isStrLit?.getD ""))

@[command_elab claimCmd] def elabClaim : CommandElab := fun stx =>
  checkClaim (stx[1].isStrLit?.getD "") stx[3] false

@[command_elab rejectedCmd] def elabRejected : CommandElab := fun stx =>
  checkClaim (stx[1].isStrLit?.getD "") stx[3] true

end TxLaw.Cases
