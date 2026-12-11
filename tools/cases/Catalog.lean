import TxLaw.Cases.Harness
import TxLaw.Rules
import TxLaw.Rules.Theft

/-! Prints one JSON object per rules block, for `tools/case.py catalog`: its
module doc, the fact types it defines (with every field, its type and its
docstring), the definitions a case can be run through, and its open questions.
This is what someone formalizing a case reads to choose blocks and fill fields. -/

open Lean Meta TxLaw.Cases

def firstParas (s : String) (n : Nat) : String :=
  "\n\n".intercalate ((s.trimAscii.toString.splitOn "\n\n").take n)

def line (n : Name) : MetaM Nat := do
  return (← findDeclarationRanges? n).map (·.range.pos.line) |>.getD 0

def typeJson (I : Name) : MetaM (Option Json) := do
  let env ← getEnv
  let doc := (← findDocString? env I).getD ""
  if let some si := getStructureInfo? env I then
    let mut fields := #[]
    for f in si.fieldNames do
      let proj := I ++ f
      let some pi := env.find? proj | continue
      let ty ← forallTelescope pi.type fun _ b => ppExpr b
      let fdoc := (← findDocString? env proj).getD ""
      fields := fields.push (Json.mkObj [("name", f.toString), ("type", toString ty),
        ("doc", fdoc.trimAscii.toString)])
    return some (Json.mkObj [("name", I.toString), ("kind", "structure"), ("doc", doc.trimAscii.toString),
      ("fields", Json.arr fields)])
  let .inductInfo ii ← getConstInfo I | return none
  let mut ctors := #[]
  for c in ii.ctors do
    let cdoc := (← findDocString? env c).getD ""
    ctors := ctors.push (Json.mkObj [("name", lastString c), ("type", toString (← ppExpr (← getConstInfo c).type)),
      ("doc", cdoc.trimAscii.toString)])
  return some (Json.mkObj [("name", I.toString), ("kind", "inductive"), ("doc", doc.trimAscii.toString),
    ("constructors", Json.arr ctors)])

unsafe def evalStr (e : Expr) : MetaM String := evalExpr String (mkConst ``String) e

unsafe def catalog : MetaM Unit := do
  let env ← getEnv
  for idx in [:env.header.moduleNames.size] do
    let mod := env.header.moduleNames[idx]!
    unless (`TxLaw.Rules).isPrefixOf mod && mod != `TxLaw.Rules && mod != `TxLaw.Rules.Core do continue
    let consts := env.header.moduleData[idx]!.constNames
    let consts ← consts.mapM fun n => return (← line n, n)
    let consts := (consts.qsort (fun a b => a.1 < b.1)).map (·.2)
    let mdoc := match getModuleDoc? env mod with
      | some ds => "\n\n".intercalate (ds.toList.map (·.doc))
      | none => ""
    let mut types := #[]
    let mut typeNames : Array Name := #[]
    for n in consts do
      match ← getConstInfo n with
      | .inductInfo _ =>
        if let some j ← typeJson n then
          types := types.push j
          typeNames := typeNames.push n
      | _ => pure ()
    let mut fns := #[]
    let mut qs := #[]
    let mut cites := #[]
    let mut versioned := #[]
    for n in consts do
      let .defnInfo ci ← getConstInfo n | continue
      if ci.type.isConstOf ``TxLaw.Rules.OpenQuestion then
        qs := qs.push (Json.mkObj [("name", n.toString),
          ("question", ← evalStr (mkApp (mkConst ``TxLaw.Rules.OpenQuestion.question) (mkConst n))),
          ("assumed", ← evalStr (mkApp (mkConst ``TxLaw.Rules.OpenQuestion.assumed) (mkConst n)))])
        continue
      if lastString n == "cites" || lastString n == "versioned" then
        let s ← evalStr (← mkAppM ``reprStr #[mkConst n])
        -- "[(TxLaw.Code.PE, \"49.04\"), ...]" -> ["PE 49.04", ...]
        for part in s.splitOn "(TxLaw.Code." do
          match part.splitOn ", \"" with
          | [c, rest] =>
            let entry := Json.str s!"{c} {(rest.splitOn "\"").headD ""}"
            if lastString n == "cites" then cites := cites.push entry
            else versioned := versioned.push entry
          | _ => pure ()
        continue
      if ← isPlumbing n then continue
      -- a definition a case can go through: some argument is one of the block's own types
      let takesCase ← forallTelescope ci.type fun xs _ => xs.anyM fun x => do
        let t ← inferType x
        return typeNames.any fun I => t.getAppFn.isConstOf I
      unless takesCase do continue
      let sig ← Lean.PrettyPrinter.ppSignature n
      let doc := (← findDocString? env n).getD ""
      fns := fns.push (Json.mkObj [("name", n.toString), ("signature", toString sig.fmt),
        ("doc", (firstParas doc 1).replace "\n" " ")])
    IO.println (Json.mkObj [("module", mod.toString), ("doc", firstParas mdoc 2), ("types", Json.arr types),
      ("functions", Json.arr fns), ("openQuestions", Json.arr qs), ("cites", Json.arr cites), ("versioned", Json.arr versioned)]).compress

#eval catalog
