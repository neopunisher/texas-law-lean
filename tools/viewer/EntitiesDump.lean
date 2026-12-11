import Lean.Data.Json
import TxLaw.Entities
open TxLaw.Entities

/-! Prints `TxLaw.Entities.stubs` and the neighbor map as JSON, for
`tools/entities.py` and the viewer. -/

def jstr (s : String) : String := (Lean.Json.str s).compress

def kindStr (k : Kind) : String := (reprStr k).replace "TxLaw.Entities.Kind." ""
def stateId (s : USState) : String := (reprStr s).replace "TxLaw.Entities.USState." ""

def main' : IO Unit := do
  let stubs := stubs.map fun s =>
    s!"\{\"id\":{jstr s.id},\"name\":{jstr s.name},\"kind\":{jstr (kindStr s.kind)},\"url\":{jstr s.witness.url},\"aliases\":[{",".intercalate (s.aliases.map jstr)}]}"
  let nb := USState.all.map fun s =>
    s!"{jstr (stateId s)}:[{",".intercalate ((neighbors s).map (jstr ∘ stateId))}]"
  IO.println s!"\{\"stubs\":[{",\n".intercalate stubs}],\n\"neighbors\":\{{",".intercalate nb}}}"

#eval main'
