/- Appended by tools/authority_graph.py to a file that imports, or declares,
`TxLaw.Authority.Node` values: prints one JSON object for each. Not a module of
its own (it has no imports: the script puts them first). -/

open Lean Meta in
unsafe def dumpAuthorityNodes : MetaM Unit := do
  let env ← getEnv
  let names := env.constants.fold (init := #[]) fun a n ci =>
    if ci.type.isConstOf ``TxLaw.Authority.Node then a.push n else a
  for n in names do
    let x ← evalExpr TxLaw.Authority.Node (mkConst ``TxLaw.Authority.Node) (mkConst n)
    let kind := match x.kind with
      | .statute => "statute" | .courtRule => "courtRule" | .constitution => "constitution"
      | .precedent => "precedent" | .decision => "decision"
    let module := match env.getModuleIdxFor? n with
      | some i => env.header.moduleNames[i.toNat]!.toString
      | none => ""
    IO.println (Json.mkObj [("decl", n.toString), ("module", module), ("key", x.key), ("kind", kind),
      ("cite", x.cite), ("supplies", x.supplies), ("source", x.source), ("words", x.words),
      ("restsOn", toJson x.restsOn), ("alsoRelies", toJson x.alsoRelies)]).compress

#eval show Lean.Meta.MetaM Unit from unsafe dumpAuthorityNodes
