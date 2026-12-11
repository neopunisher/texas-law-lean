import Lean.Data.Json
import TxLaw.Harris.Norms.S01
open TxLaw.Harris.Norm

/-! Prints every norm of the Harris Norms shards as one JSON object per line,
for `tools/viewer.py`: id, kind, source provision and lines, act, models. -/

def jstr (s : String) : String := (Lean.Json.str s).compress

def dumpShard (sh : Shard) : IO Unit := do
  for n in sh.norms do
    let lines := ",".intercalate (n.src.lines.map toString)
    let models := ",".intercalate (n.model.map fun m => jstr m.toString)
    IO.println s!"\{\"shard\":{jstr sh.id},\"id\":{jstr n.id},\"kind\":{jstr (toString (repr n.kind))},\"chap\":{n.src.chap},\"name\":{jstr n.src.name},\"lines\":[{lines}],\"act\":{jstr n.act},\"term\":{jstr n.term},\"model\":[{models}]}"

#eval dumpShard TxLaw.Harris.Norms.S01.shard
