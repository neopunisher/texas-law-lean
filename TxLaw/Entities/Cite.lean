import Lean.Elab.Term
import TxLaw.Corpus
import TxLaw.Houston.Gen
import TxLaw.Harris.Code

/-!
# A citation the kernel can look up

A provision this project holds, in the state codes, the Houston Charter, the
Houston Code or the Harris County Code, named by its label and by the label's
key. The key is a number literal written by `key%` when the file is elaborated
(the kernel does not run `keyOf`), so `Cite.ok` compares numbers only and
`Cite.present_of_ok` says what a `true` answer means: the provision is in the
data.

It does not say what the provision says. `tools/entities.py defs` checks that
the words quoted from each provision occur in its downloaded text.
-/

namespace TxLaw.Entities

/-- `key% "31.03"` is `keyOf "31.03"` as a number literal. -/
elab "key% " s:str : term => return Lean.mkNatLit (keyOf s.getString)

/-- Which body of text a provision is in. -/
inductive Book where
  /-- A state code, the Constitution or Vernon's Civil Statutes. -/
  | state (code : Code)
  /-- The Charter of the City of Houston; labels are `article§section`. -/
  | charter
  /-- The Houston Code of Ordinances. -/
  | houston
  /-- The Harris County Code; labels are the site's anchor names. -/
  | harris
  deriving DecidableEq, Repr

structure Cite where
  book : Book
  label : String
  /-- `keyOf label`, as a literal. -/
  key : Nat
  deriving Repr

/-- Does one of the chapters have a section keyed `k`? -/
def anyKey (chapters : List Chapter) (k : Nat) : Bool :=
  chapters.any fun ch => ch.sections.any fun s => Nat.beq s.key k

def anyHouston (chapters : List Houston.HChapter) (k : Nat) : Bool :=
  chapters.any fun ch => ch.sections.any fun s => Nat.beq s.key k

def anyHarris (chapters : List Harris.HChapter) (k : Nat) : Bool :=
  chapters.any fun ch => ch.provisions.any fun p => Nat.beq p.key k

/-- The provision is in the data. -/
def Cite.ok (c : Cite) : Bool :=
  match c.book with
  | .state code => anyKey (corpus code) c.key
  | .charter => anyHouston Houston.Gen.charter c.key
  | .houston => anyHouston Houston.Gen.code c.key
  | .harris => anyHarris Harris.code c.key

/-- What `Cite.ok` establishes. -/
def Cite.Present (c : Cite) : Prop :=
  match c.book with
  | .state code => HasSection corpus code c.key
  | .charter => ∃ ch ∈ Houston.Gen.charter, ∃ s ∈ ch.sections, s.key = c.key
  | .houston => ∃ ch ∈ Houston.Gen.code, ∃ s ∈ ch.sections, s.key = c.key
  | .harris => Harris.HasProvision Harris.code c.key

theorem Cite.present_of_ok {c : Cite} (h : c.ok = true) : c.Present := by
  obtain ⟨book, label, key⟩ := c
  cases book <;>
    simp only [Cite.ok, anyKey, anyHouston, anyHarris, List.any_eq_true] at h <;>
    obtain ⟨ch, hch, s, hs, hk⟩ := h <;>
    exact ⟨ch, hch, s, hs, Nat.eq_of_beq_eq_true hk⟩

/-! ## Writing a citation -/

/-- `code% GV "311.005"`: a section of a state code. -/
macro "code% " c:ident s:str : term =>
  `(Cite.mk (Book.state $(Lean.mkIdent (`TxLaw.Code ++ c.getId))) $s (key% $s))

/-- `charter% "I§1"`: a section of the Houston Charter. -/
macro "charter% " s:str : term => `(Cite.mk Book.charter $s (key% $s))

/-- `hou% "1-2"`: a section of the Houston Code. -/
macro "hou% " s:str : term => `(Cite.mk Book.houston $s (key% $s))

/-- `harris% "Sec_…"`: a heading of the Harris County Code. -/
macro "harris% " s:str : term => `(Cite.mk Book.harris $s (key% $s))

end TxLaw.Entities
