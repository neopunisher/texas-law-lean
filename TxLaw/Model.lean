/-!
# The structural model

Texas statutes as data: a code is a list of chapters, a chapter is a list of
sections, and a tagged cross-reference names a code and a section or chapter in it.

Labels such as `31.03` or `42A.054` are compared as numbers, not strings. A
label's *key* is its upper-cased UTF-8 bytes read as one big-endian number
(`keyOf`). The kernel compares natural numbers quickly, and comparing keys is
all the checks below ever do.

The checks are `Bool`-valued functions, so the kernel can evaluate them on the
whole corpus. The theorems at the end say what a `true` answer means.
-/

namespace TxLaw

/-- The Texas Constitution and the thirty codes the state publishes, by the
state's own two-character abbreviations. -/
inductive Code where
  /-- Texas Constitution -/
  | CN
  /-- Agriculture Code -/
  | AG
  /-- Alcoholic Beverage Code -/
  | AL
  /-- Auxiliary Water Laws -/
  | WL
  /-- Business & Commerce Code -/
  | BC
  /-- Business Organizations Code -/
  | BO
  /-- Civil Practice and Remedies Code -/
  | CP
  /-- Code of Criminal Procedure -/
  | CR
  /-- Education Code -/
  | ED
  /-- Election Code -/
  | EL
  /-- Estates Code -/
  | ES
  /-- Family Code -/
  | FA
  /-- Finance Code -/
  | FI
  /-- Government Code -/
  | GV
  /-- Health and Safety Code -/
  | HS
  /-- Human Resources Code -/
  | HR
  /-- Insurance Code -/
  | IN
  /-- Insurance Code - Not Codified -/
  | I1
  /-- Labor Code -/
  | LA
  /-- Local Government Code -/
  | LG
  /-- Natural Resources Code -/
  | NR
  /-- Occupations Code -/
  | OC
  /-- Parks and Wildlife Code -/
  | PW
  /-- Penal Code -/
  | PE
  /-- Property Code -/
  | PR
  /-- Special District Local Laws Code -/
  | SD
  /-- Tax Code -/
  | TX
  /-- Transportation Code -/
  | TN
  /-- Utilities Code -/
  | UT
  /-- Water Code -/
  | WA
  /-- Vernon's Civil Statutes -/
  | CV
  deriving DecidableEq, Repr

/-- A label's key: its upper-cased bytes as one big-endian number. -/
def keyOf (label : String) : Nat :=
  label.toUpper.toUTF8.foldl (fun acc b => acc * 256 + b.toNat) 0

/-- One section (or article) of a chapter. -/
structure Section where
  /-- `keyOf label` -/
  key : Nat
  /-- The label as the state prints it, e.g. `31.03`. -/
  label : String
  /-- The heading, e.g. `THEFT`. -/
  heading : String
  /-- How many lettered or numbered paragraphs the section has. -/
  subdivisions : Nat
  deriving Repr

/-- One chapter file of a code. -/
structure Chapter where
  /-- `keyOf id` -/
  key : Nat
  /-- The chapter number, e.g. `31` or `42A`. -/
  id : String
  title : String
  /-- The chapter's sections, in the order the state prints them. -/
  sections : List Section
  deriving Repr

/-- The `n`th element of a list, counting from zero. -/
def nth : List α → Nat → Option α
  | [], _ => none
  | a :: _, 0 => some a
  | _ :: as, n + 1 => nth as n

/-- A tagged reference to a section. `chap` and `sec` say where the target is:
chapter number `chap` of the target code, section number `sec` of that chapter,
both counted from zero. `src` is the citing section's place in its own chapter
(or the number of sections in the chapter, for a reference in the chapter heading). -/
structure SecRef where
  src : Nat
  code : Code
  key : Nat
  chap : Nat
  sec : Nat

/-- A tagged reference to a whole chapter, with the chapter's place in its code. -/
structure ChapRef where
  src : Nat
  code : Code
  key : Nat
  chap : Nat

/-- A tagged reference claimed to name nothing in its target code. `chap` and
`src` locate the citing section. -/
structure Dangling where
  chap : Nat
  src : Nat
  code : Code
  key : Nat

/-- A section label claimed to be at two places in one code. -/
structure Duplicate where
  key : Nat
  chap₁ : Nat
  sec₁ : Nat
  chap₂ : Nat
  sec₂ : Nat

/-- Is the section at place `(chap, sec)` labelled `key`? -/
def sectionAt (chapters : List Chapter) (chap sec key : Nat) : Bool :=
  match nth chapters chap with
  | none => false
  | some ch =>
    match nth ch.sections sec with
    | none => false
    | some s => Nat.beq s.key key

/-- The reference's target is where the reference says it is. -/
def SecRef.ok (corpus : Code → List Chapter) (r : SecRef) : Bool :=
  sectionAt (corpus r.code) r.chap r.sec r.key

/-- The referenced chapter is where the reference says it is. -/
def ChapRef.ok (corpus : Code → List Chapter) (r : ChapRef) : Bool :=
  match nth (corpus r.code) r.chap with
  | none => false
  | some ch => Nat.beq ch.key r.key

/-- No chapter and no section of the target code carries the reference's key. -/
def Dangling.absent (corpus : Code → List Chapter) (d : Dangling) : Bool :=
  (corpus d.code).all fun ch =>
    !Nat.beq ch.key d.key && ch.sections.all fun s => !Nat.beq s.key d.key

/-- The label is at both places, and they are different places. -/
def Duplicate.ok (chapters : List Chapter) (d : Duplicate) : Bool :=
  sectionAt chapters d.chap₁ d.sec₁ d.key && sectionAt chapters d.chap₂ d.sec₂ d.key
    && !(Nat.beq d.chap₁ d.chap₂ && Nat.beq d.sec₁ d.sec₂)

/-! ## What the checks mean -/

/-- Code `c` has a section whose key is `k`. -/
def HasSection (corpus : Code → List Chapter) (c : Code) (k : Nat) : Prop :=
  ∃ ch, ch ∈ corpus c ∧ ∃ s, s ∈ ch.sections ∧ s.key = k

/-- Code `c` has a chapter whose key is `k`. -/
def HasChapter (corpus : Code → List Chapter) (c : Code) (k : Nat) : Prop :=
  ∃ ch, ch ∈ corpus c ∧ ch.key = k

theorem mem_of_nth {xs : List α} {i : Nat} {a : α} (h : nth xs i = some a) : a ∈ xs := by
  induction xs generalizing i with
  | nil => simp [nth] at h
  | cons x xs ih =>
    cases i with
    | zero =>
      simp [nth] at h
      simp [h]
    | succ n =>
      simp [nth] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem hasSection_of_sectionAt {chapters : List Chapter} {chap sec key : Nat}
    (h : sectionAt chapters chap sec key = true) :
    ∃ ch, ch ∈ chapters ∧ ∃ s, s ∈ ch.sections ∧ s.key = key := by
  unfold sectionAt at h
  split at h
  · contradiction
  · rename_i ch hch
    split at h
    · contradiction
    · rename_i s hs
      exact ⟨ch, mem_of_nth hch, s, mem_of_nth hs, Nat.eq_of_beq_eq_true h⟩

/-- A section reference that passes the check names a section that exists. -/
theorem SecRef.resolves {corpus : Code → List Chapter} {r : SecRef}
    (h : r.ok corpus = true) : HasSection corpus r.code r.key :=
  hasSection_of_sectionAt h

/-- A chapter reference that passes the check names a chapter that exists. -/
theorem ChapRef.resolves {corpus : Code → List Chapter} {r : ChapRef}
    (h : r.ok corpus = true) : HasChapter corpus r.code r.key := by
  unfold ChapRef.ok at h
  split at h
  · contradiction
  · rename_i ch hch
    exact ⟨ch, mem_of_nth hch, Nat.eq_of_beq_eq_true h⟩

/-- A reference that passes `absent` names no section and no chapter of its target code. -/
theorem Dangling.nowhere {corpus : Code → List Chapter} {d : Dangling}
    (h : d.absent corpus = true) :
    ¬ HasSection corpus d.code d.key ∧ ¬ HasChapter corpus d.code d.key := by
  unfold Dangling.absent at h
  rw [List.all_eq_true] at h
  constructor
  · intro ⟨ch, hch, s, hs, hk⟩
    have h1 := h ch hch
    rw [Bool.and_eq_true, List.all_eq_true] at h1
    have h2 := h1.2 s hs
    rw [hk, Nat.beq_refl] at h2
    contradiction
  · intro ⟨ch, hch, hk⟩
    have h1 := h ch hch
    rw [Bool.and_eq_true] at h1
    have h2 := h1.1
    rw [hk, Nat.beq_refl] at h2
    contradiction

/-- A duplicate that passes the check: the label really is at two different places. -/
theorem Duplicate.real {chapters : List Chapter} {d : Duplicate}
    (h : d.ok chapters = true) :
    sectionAt chapters d.chap₁ d.sec₁ d.key = true ∧
    sectionAt chapters d.chap₂ d.sec₂ d.key = true ∧
    (d.chap₁, d.sec₁) ≠ (d.chap₂, d.sec₂) := by
  unfold Duplicate.ok at h
  rw [Bool.and_eq_true, Bool.and_eq_true] at h
  refine ⟨h.1.1, h.1.2, ?_⟩
  intro heq
  have h3 := h.2
  injection heq with hc hs
  rw [hc, hs, Nat.beq_refl, Nat.beq_refl] at h3
  contradiction

/-- The form the per-code theorems take: every reference in every chapter's
list passes, so every one of them names a section that exists. -/
theorem sectionRefs_all_resolve {corpus : Code → List Chapter} {refs : List (List SecRef)}
    (h : refs.all (·.all (SecRef.ok corpus)) = true) :
    ∀ chunk, chunk ∈ refs → ∀ r, r ∈ chunk → HasSection corpus r.code r.key := by
  intro chunk hchunk r hr
  rw [List.all_eq_true] at h
  have h1 := h chunk hchunk
  rw [List.all_eq_true] at h1
  exact SecRef.resolves (h1 r hr)

theorem chapterRefs_all_resolve {corpus : Code → List Chapter} {refs : List (List ChapRef)}
    (h : refs.all (·.all (ChapRef.ok corpus)) = true) :
    ∀ chunk, chunk ∈ refs → ∀ r, r ∈ chunk → HasChapter corpus r.code r.key := by
  intro chunk hchunk r hr
  rw [List.all_eq_true] at h
  have h1 := h chunk hchunk
  rw [List.all_eq_true] at h1
  exact ChapRef.resolves (h1 r hr)

theorem dangling_all_nowhere {corpus : Code → List Chapter} {ds : List Dangling}
    (h : ds.all (Dangling.absent corpus) = true) :
    ∀ d, d ∈ ds → ¬ HasSection corpus d.code d.key ∧ ¬ HasChapter corpus d.code d.key := by
  intro d hd
  rw [List.all_eq_true] at h
  exact Dangling.nowhere (h d hd)

end TxLaw
