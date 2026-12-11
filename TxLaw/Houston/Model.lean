import TxLaw.Model

/-!
# The City of Houston: Charter and Code of Ordinances as data

The same idea as the state codes (`TxLaw.Model`), for one city. A chapter of the
Code (or an article of the Charter) is a list of sections; a citation names a
section, a chapter, a Charter section, or a section or chapter of a Texas code.

Two differences from the state data:

- The source is the printed looseleaf edition, so citations are found in plain
  words, not read from tagged links.
- Each Code section also carries its *rank*: for `28-81` it is `81000`, for
  `10-301.1` it is `301001`. Ranks order sections as the Code numbers them,
  which `keyOf` does not (`"28-9" > "28-10"` as bytes). Each chapter's outline
  gives every article and division a range of section numbers, and ranks let
  the kernel check that the sections printed under it fall in that range.

Charter sections are keyed by article and section together (`keyOf "IIa§7"`),
since section numbers restart in every article.
-/

namespace TxLaw.Houston

/-- One section of the Code, or of a Charter article. -/
structure HSection where
  /-- `keyOf label` (for the Charter, `keyOf (article ++ "§" ++ label)`) -/
  key : Nat
  /-- As printed: `28-81`, or `7a` in the Charter. -/
  label : String
  heading : String
  /-- How many lettered or numbered paragraphs begin a printed line. -/
  subdivisions : Nat
  /-- Number × 1000 + decimal part; `0` for the Charter. -/
  rank : Nat
  /-- The page of the publication PDF where the heading is printed. -/
  page : Nat
  deriving Repr

/-- A chapter of the Code, or an article of the Charter. -/
structure HChapter where
  key : Nat
  id : String
  title : String
  sections : List HSection
  deriving Repr

/-- Is the section at place `(chap, sec)` keyed `key`? -/
def sectionAt (chapters : List HChapter) (chap sec key : Nat) : Bool :=
  match nth chapters chap with
  | none => false
  | some ch =>
    match nth ch.sections sec with
    | none => false
    | some s => Nat.beq s.key key

/-- A citation of a Code (or Charter) section from section `src` of chapter
`from`, with the place of its target. -/
structure LocalRef where
  «from» : Nat
  src : Nat
  key : Nat
  chap : Nat
  sec : Nat

/-- A citation of a chapter of the Code. -/
structure LocalChapRef where
  «from» : Nat
  src : Nat
  key : Nat
  chap : Nat

/-- A citation claimed to name nothing. -/
structure LocalDangling where
  «from» : Nat
  src : Nat
  key : Nat

def LocalRef.ok (chapters : List HChapter) (r : LocalRef) : Bool :=
  sectionAt chapters r.chap r.sec r.key

def LocalChapRef.ok (chapters : List HChapter) (r : LocalChapRef) : Bool :=
  match nth chapters r.chap with
  | none => false
  | some ch => Nat.beq ch.key r.key

/-- No section of any chapter carries the key. -/
def LocalDangling.absent (chapters : List HChapter) (d : LocalDangling) : Bool :=
  chapters.all fun ch => ch.sections.all fun s => !Nat.beq s.key d.key

/-- No chapter carries the key. -/
def LocalDangling.noChapter (chapters : List HChapter) (d : LocalDangling) : Bool :=
  chapters.all fun ch => !Nat.beq ch.key d.key

/-- A citation of a section of a Texas code, made in Code section `(from, src)`.
The inner `SecRef`'s `src` repeats `src`. -/
structure StateRef where
  «from» : Nat
  ref : TxLaw.SecRef

structure StateChapRef where
  «from» : Nat
  ref : TxLaw.ChapRef

structure StateDangling where
  «from» : Nat
  ref : TxLaw.Dangling

/-- An article or division of a chapter: `count` sections from place `first`,
and the range of section numbers the chapter outline gives it. -/
structure Part where
  chap : Nat
  first : Nat
  count : Nat
  lo : Nat
  hi : Nat

/-- Every section of the part has a rank in `[lo, hi]`. -/
def Part.ok (chapters : List HChapter) (p : Part) : Bool :=
  match nth chapters p.chap with
  | none => false
  | some ch =>
    let secs := (ch.sections.drop p.first).take p.count
    Nat.beq secs.length p.count && secs.all fun s => Nat.ble p.lo s.rank && Nat.ble s.rank p.hi

/-- The section at `(chap, sec)` has a rank outside `[lo, hi]`. -/
structure OutOfRange where
  chap : Nat
  sec : Nat
  lo : Nat
  hi : Nat

def OutOfRange.ok (chapters : List HChapter) (o : OutOfRange) : Bool :=
  match nth chapters o.chap with
  | none => false
  | some ch =>
    match nth ch.sections o.sec with
    | none => false
    | some s => Nat.blt s.rank o.lo || Nat.blt o.hi s.rank

/-- A label printed at two places. -/
structure HDuplicate where
  key : Nat
  chap₁ : Nat
  sec₁ : Nat
  chap₂ : Nat
  sec₂ : Nat

def HDuplicate.ok (chapters : List HChapter) (d : HDuplicate) : Bool :=
  sectionAt chapters d.chap₁ d.sec₁ d.key && sectionAt chapters d.chap₂ d.sec₂ d.key
    && !(Nat.beq d.chap₁ d.chap₂ && Nat.beq d.sec₁ d.sec₂)

/-! ## What the checks mean -/

/-- Some chapter has a section keyed `k`. -/
def HasSection (chapters : List HChapter) (k : Nat) : Prop :=
  ∃ ch, ch ∈ chapters ∧ ∃ s, s ∈ ch.sections ∧ s.key = k

theorem hasSection_of_sectionAt {chapters : List HChapter} {chap sec key : Nat}
    (h : sectionAt chapters chap sec key = true) : HasSection chapters key := by
  unfold sectionAt at h
  split at h
  · contradiction
  · rename_i ch hch
    split at h
    · contradiction
    · rename_i s hs
      exact ⟨ch, mem_of_nth hch, s, mem_of_nth hs, Nat.eq_of_beq_eq_true h⟩

/-- A citation that passes names a section that exists. -/
theorem LocalRef.resolves {chapters : List HChapter} {r : LocalRef}
    (h : r.ok chapters = true) : HasSection chapters r.key :=
  hasSection_of_sectionAt h

/-- A citation that passes `absent` names no section. -/
theorem LocalDangling.nowhere {chapters : List HChapter} {d : LocalDangling}
    (h : d.absent chapters = true) : ¬ HasSection chapters d.key := by
  intro ⟨ch, hch, s, hs, hk⟩
  unfold LocalDangling.absent at h
  rw [List.all_eq_true] at h
  have h1 := h ch hch
  rw [List.all_eq_true] at h1
  have h2 := h1 s hs
  rw [hk, Nat.beq_refl] at h2
  contradiction

/-- A part that passes: every section in it is numbered inside its outline range. -/
theorem Part.within {chapters : List HChapter} {p : Part} (h : p.ok chapters = true) :
    ∃ ch, ch ∈ chapters ∧ ∀ s, s ∈ (ch.sections.drop p.first).take p.count →
      p.lo ≤ s.rank ∧ s.rank ≤ p.hi := by
  unfold Part.ok at h
  split at h
  · contradiction
  · rename_i ch hch
    refine ⟨ch, mem_of_nth hch, fun s hs => ?_⟩
    rw [Bool.and_eq_true, List.all_eq_true] at h
    have := h.2 s hs
    rw [Bool.and_eq_true] at this
    exact ⟨Nat.le_of_ble_eq_true this.1, Nat.le_of_ble_eq_true this.2⟩

end TxLaw.Houston
