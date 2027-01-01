import TxLaw.Model

/-!
# A city or county code as data

The same idea as the state codes (`TxLaw.Model`), for any local code that the
general parsers read (`tools/local_lean.py` and the `tools/local_<vendor>.py`
readers). A code is a list of chapters, a chapter is a list of sections, and a
citation names a section or chapter of the same code, or of a Texas code.

Local codes number their sections in two ways. Some number through the whole
code (`5-12`); others restart in every chapter (`Section 1.01` in each). So a
citation that names nothing is claimed absent either from the citing chapter
(`Missing.absentIn`) or from the whole code (`Missing.absent`), and each
jurisdiction's `Check.lean` says which.

What the theorems say is about the parsed headings. A citation listed as naming
nothing names no heading the parser found: it may be a misprint in the code, a
repealed section, or a heading printed in a shape the parser does not read.
-/

namespace TxLaw.Local

/-- One section of a local code. -/
structure LSection where
  /-- `keyOf label` -/
  key : Nat
  /-- As printed: `1.01`, `5-12`. -/
  label : String
  heading : String
  /-- How many lettered or numbered paragraphs begin a printed line. -/
  subdivisions : Nat
  deriving Repr

/-- A chapter of a local code. -/
structure LChapter where
  /-- `keyOf id` -/
  key : Nat
  /-- The chapter's number or, where chapters have none, its short name. -/
  id : String
  title : String
  sections : List LSection
  deriving Repr

/-- Is the section at place `(chap, sec)` keyed `key`? -/
def sectionAt (code : List LChapter) (chap sec key : Nat) : Bool :=
  match nth code chap with
  | none => false
  | some ch =>
    match nth ch.sections sec with
    | none => false
    | some s => Nat.beq s.key key

/-- A citation of a section of the same code, made in section `src` of chapter
`from`, with the place of its target. -/
structure Ref where
  «from» : Nat
  src : Nat
  key : Nat
  chap : Nat
  sec : Nat

/-- A citation of a chapter of the same code. -/
structure ChRef where
  «from» : Nat
  src : Nat
  key : Nat
  chap : Nat

/-- A citation claimed to name nothing. `chap` is the chapter it was looked for
in, which is the citing chapter. -/
structure Missing where
  chap : Nat
  src : Nat
  key : Nat

def Ref.ok (code : List LChapter) (r : Ref) : Bool :=
  sectionAt code r.chap r.sec r.key

def ChRef.ok (code : List LChapter) (r : ChRef) : Bool :=
  match nth code r.chap with
  | none => false
  | some ch => Nat.beq ch.key r.key

/-- No section of the citing chapter carries the key. -/
def Missing.absentIn (code : List LChapter) (d : Missing) : Bool :=
  match nth code d.chap with
  | none => false
  | some ch => ch.sections.all fun s => !Nat.beq s.key d.key

/-- No section of any chapter carries the key. -/
def Missing.absent (code : List LChapter) (d : Missing) : Bool :=
  code.all fun ch => ch.sections.all fun s => !Nat.beq s.key d.key

/-- No chapter carries the key. -/
def Missing.noChapter (code : List LChapter) (d : Missing) : Bool :=
  code.all fun ch => !Nat.beq ch.key d.key

/-- A citation of a section of a Texas code. -/
structure StateRef where
  «from» : Nat
  ref : TxLaw.SecRef

structure StateChapRef where
  «from» : Nat
  ref : TxLaw.ChapRef

structure StateDangling where
  «from» : Nat
  ref : TxLaw.Dangling

/-- A section label claimed to be printed at two places. -/
structure Twice where
  key : Nat
  chap₁ : Nat
  sec₁ : Nat
  chap₂ : Nat
  sec₂ : Nat

def Twice.ok (code : List LChapter) (d : Twice) : Bool :=
  sectionAt code d.chap₁ d.sec₁ d.key && sectionAt code d.chap₂ d.sec₂ d.key
    && !(Nat.beq d.chap₁ d.chap₂ && Nat.beq d.sec₁ d.sec₂)

/-! ## What the checks mean -/

/-- Some chapter has a section keyed `k`. -/
def HasSection (code : List LChapter) (k : Nat) : Prop :=
  ∃ ch, ch ∈ code ∧ ∃ s, s ∈ ch.sections ∧ s.key = k

/-- A citation that passes names a section that exists. -/
theorem Ref.resolves {code : List LChapter} {r : Ref} (h : r.ok code = true) :
    HasSection code r.key := by
  unfold Ref.ok sectionAt at h
  split at h
  · contradiction
  · rename_i ch hch
    split at h
    · contradiction
    · rename_i s hs
      exact ⟨ch, mem_of_nth hch, s, mem_of_nth hs, Nat.eq_of_beq_eq_true h⟩

/-- A citation that passes `absent` names no section of the code. -/
theorem Missing.nowhere {code : List LChapter} {d : Missing} (h : d.absent code = true) :
    ¬ HasSection code d.key := by
  intro ⟨ch, hch, s, hs, hk⟩
  unfold Missing.absent at h
  rw [List.all_eq_true] at h
  have h1 := h ch hch
  rw [List.all_eq_true] at h1
  have h2 := h1 s hs
  rw [hk, Nat.beq_refl] at h2
  contradiction

end TxLaw.Local
