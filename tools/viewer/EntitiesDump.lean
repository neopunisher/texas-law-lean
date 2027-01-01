import Lean.Data.Json
import TxLaw.Entities.Meanings
open TxLaw TxLaw.Entities

/-! Prints `TxLaw.Entities.stubs`, the neighbor map and what Texas law says
each stub is (`meanings`, `wordDefs`, `constructionAct`) as JSON, for
`tools/entities.py` and the viewer. -/

def jstr (s : String) : String := (Lean.Json.str s).compress
def jarr (l : List String) : String := "[" ++ ",".intercalate l ++ "]"

/-- The last part of a constructor's printed name. -/
def ctor {α} [Repr α] (a : α) : String := ((reprStr a).splitOn ".").getLast!

def kindStr (k : Kind) : String := ctor k
def stateId (s : USState) : String := ctor s

def jcite (c : Cite) : String :=
  let (book, code) := match c.book with
    | .state code => ("state", ctor code)
    | .charter => ("charter", "")
    | .houston => ("houston", "")
    | .harris => ("harris", "")
  s!"\{\"book\":{jstr book},\"code\":{jstr code},\"label\":{jstr c.label}}"

def jground (g : Ground) : String :=
  s!"\{\"role\":{jstr (ctor g.role)},\"cite\":{jcite g.cite},\"words\":{jstr g.words}}"

def jmeaning (m : Meaning) : String :=
  s!"\{\"id\":{jstr m.id},\"standing\":{jstr (ctor m.standing)},\"says\":{jstr m.says},\"notHere\":{jstr m.notHere},\"grounds\":{jarr (m.grounds.map jground)}}"

def jscope : Scope → String
  | .chapters c l => s!"\{\"kind\":\"chapters\",\"code\":{jstr (ctor c)},\"values\":{jarr (l.map jstr)}}"
  | .sections c l => s!"\{\"kind\":\"sections\",\"code\":{jstr (ctor c)},\"values\":{jarr (l.map jstr)}}"
  | .harrisCode => "{\"kind\":\"harris\",\"code\":\"HARRIS\",\"values\":[]}"

def jdef (d : WordDef) : String :=
  s!"\{\"stub\":{jstr d.stub},\"phrase\":{jstr d.phrase},\"scope\":{jscope d.scope},\"sameThing\":{d.sameThing},\"ground\":{jground d.ground}}"

def main' : IO Unit := do
  let stubs := stubs.map fun s =>
    s!"\{\"id\":{jstr s.id},\"name\":{jstr s.name},\"kind\":{jstr (kindStr s.kind)},\"url\":{jstr s.witness.url},\"aliases\":{jarr (s.aliases.map jstr)}}"
  let nb := USState.all.map fun s =>
    s!"{jstr (stateId s)}:{jarr ((neighbors s).map (jstr ∘ stateId))}"
  let act := allCodesCited.filterMap fun c =>
    (constructionAct c).map fun cite => s!"{jstr (ctor c)}:{jcite cite}"
  IO.println s!"\{\"stubs\":[{",\n".intercalate stubs}],\n\"neighbors\":\{{",".intercalate nb}},\n\"meanings\":[{",\n".intercalate (meanings.map jmeaning)}],\n\"wordDefs\":[{",\n".intercalate (wordDefs.map jdef)}],\n\"constructionAct\":\{{",".intercalate act}}}"

#eval main'
