/-
Every `OpenQuestion`, `Ruling`, `AgOpinion` and `StatuteAnswer` in the rules blocks, as JSON:
data/derived/caselaw/questions.json and data/derived/caselaw/rulings.json.
Run from the project root, after `lake build TxLaw.Rules`:

    lake env lean tools/caselaw_dump.lean

`tools/check_rulings.py` runs it and checks the rulings against the opinions.
-/
import Lean
import TxLaw.Rules
open Lean Elab Command TxLaw TxLaw.Rules

private def moduleOf (env : Environment) (n : Name) : String :=
  match env.getModuleIdxFor? n with
  | some i => env.header.moduleNames[i.toNat]!.toString
  | none => ""

private def codeName (c : Code) : String :=
  (toString (repr c)).splitOn "." |>.getLast!

unsafe def dumpCaseLaw : CommandElabM Unit := do
  let env ← getEnv
  let mut qs : Array Json := #[]
  let mut rs : Array Json := #[]
  let mut stubs : Array Json := #[]
  let mut ags : Array Json := #[]
  let mut sts : Array Json := #[]
  for (n, ci) in env.constants.toList do
    unless (`TxLaw.Rules).isPrefixOf n do continue
    if n.isInternal then continue
    let ty := ci.type
    if ty == mkConst ``OpenQuestion then
      let q ← match env.evalConst OpenQuestion (← getOptions) n with
        | .ok q => pure q
        | .error e => throwError e
      let secs := q.sections.map fun (c, s) => Json.arr #[codeName c, s]
      qs := qs.push <| Json.mkObj [("name", n.toString), ("module", moduleOf env n),
        ("sections", Json.arr secs.toArray), ("question", q.question), ("assumed", q.assumed)]
    else if ty.isAppOfArity ``Ruling 1 then
      let qn := (ty.getArg! 0).constName?.getD .anonymous
      let q := ty.getArg! 0
      let field (f : Name) : Expr := mkApp2 (mkConst (``Ruling ++ f)) q (mkConst n)
      let str (f : Name) : CommandElabM String :=
        liftTermElabM <| Meta.evalExpr String (mkConst ``String) (field f)
      let citation ← str `citation
      let quote ← str `words
      let holding ← str `holding
      let currency ← str `currency
      let opinion ← liftTermElabM <| Meta.evalExpr Nat (mkConst ``Nat) (field `opinion)
      let changed ← liftTermElabM <| Meta.evalExpr Bool (mkConst ``Bool) (field `changed)
      let court ← liftTermElabM <| Meta.evalExpr Court (mkConst ``Court) (field `court)
      let highest := decide (court = Court.highest)
      rs := rs.push <| Json.mkObj [("name", n.toString), ("question", qn.toString),
        ("module", moduleOf env n), ("citation", citation), ("opinion", opinion),
        ("court", if highest then "highest" else "appeals"), ("words", quote),
        ("holding", holding), ("changed", changed), ("currency", currency)]
    else if ty.isAppOfArity ``AgOpinion 1 then
      let qn := (ty.getArg! 0).constName?.getD .anonymous
      let q := ty.getArg! 0
      let field (f : Name) : Expr := mkApp2 (mkConst (``AgOpinion ++ f)) q (mkConst n)
      let str (f : Name) : CommandElabM String :=
        liftTermElabM <| Meta.evalExpr String (mkConst ``String) (field f)
      let opinion ← liftTermElabM <| Meta.evalExpr Nat (mkConst ``Nat) (field `opinion)
      let agrees ← liftTermElabM <| Meta.evalExpr Bool (mkConst ``Bool) (field `agrees)
      let citation ← str `citation
      let words ← str `words
      let holding ← str `holding
      let currency ← str `currency
      ags := ags.push <| Json.mkObj [("name", n.toString), ("question", qn.toString),
        ("module", moduleOf env n), ("citation", citation), ("opinion", opinion),
        ("words", words), ("holding", holding), ("agrees", agrees), ("currency", currency)]
    else if ty.isAppOfArity ``StatuteAnswer 1 then
      let qn := (ty.getArg! 0).constName?.getD .anonymous
      let q := ty.getArg! 0
      let field (f : Name) : Expr := mkApp2 (mkConst (``StatuteAnswer ++ f)) q (mkConst n)
      let str (f : Name) : CommandElabM String :=
        liftTermElabM <| Meta.evalExpr String (mkConst ``String) (field f)
      let code ← liftTermElabM <| Meta.evalExpr Code (mkConst ``Code) (field `code)
      let changed ← liftTermElabM <| Meta.evalExpr Bool (mkConst ``Bool) (field `changed)
      let citation ← str `citation
      let sect ← str `sect
      let words ← str `words
      let holding ← str `holding
      sts := sts.push <| Json.mkObj [("name", n.toString), ("question", qn.toString),
        ("module", moduleOf env n), ("citation", citation), ("code", codeName code),
        ("sect", sect), ("words", words), ("holding", holding), ("changed", changed)]
    else if ty.isAppOfArity ``Settled 2 then  -- `LawCore.Settled {R} q`
      let qn := (ty.getArg! 1).constName?.getD .anonymous
      stubs := stubs.push <| Json.mkObj [("name", n.toString), ("question", qn.toString),
        ("module", moduleOf env n)]
  IO.FS.createDirAll "data/derived/caselaw"
  IO.FS.writeFile "data/derived/caselaw/questions.json" ((Json.arr qs).pretty ++ "\n")
  IO.FS.writeFile "data/derived/caselaw/rulings.json"
    ((Json.mkObj [("rulings", Json.arr rs), ("agOpinions", Json.arr ags),
      ("statuteAnswers", Json.arr sts), ("stubs", Json.arr stubs)]).pretty ++ "\n")
  IO.println s!"{qs.size} questions, {rs.size} rulings, {ags.size} AG opinions, {sts.size} statute answers, {stubs.size} stubs"

#eval! dumpCaseLaw
