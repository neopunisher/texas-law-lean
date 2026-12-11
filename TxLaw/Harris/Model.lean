import TxLaw.Model

/-!
# The Harris County Code as data

Harris County's Commissioners Court adopts orders, rules and regulations; the
county publishes a selection of them, arranged into numbered chapters, as the
"Harris County Code" (harriscounty.municipalcodeonline.com). Its own notice
says the arrangement is for convenience and that the Court's orders, as kept by
the County Clerk, govern.

Unlike the state codes, the chapters do not share one numbering scheme: some
number sections `Sec 1.01`, some `Sec 7`, some use outline numbers (`II A`,
`5.1`) and some use only headings. So a chapter here is a list of
*provisions*, one per heading the site prints, identified by the site's own
anchor name (`Sec_1.01_Authority`), which is what its internal links point at.
Keys are `keyOf` of the anchor name, as in the state model.
-/

namespace TxLaw.Harris

/-- One heading of the county code and the text under it. -/
structure Provision where
  /-- `keyOf name` -/
  key : Nat
  /-- The site's anchor name, e.g. `Sec_1.01_Authority`. Unique in the book. -/
  name : String
  /-- `keyOf label`, `0` when there is no label. -/
  lkey : Nat
  /-- The number the heading prints, e.g. `1.01`, `VII`, `42B`; `""` when none. -/
  label : String
  heading : String
  /-- Nesting below the chapter heading, which is at depth 0. -/
  depth : Nat
  /-- How many paragraphs and list items of text the provision has. -/
  paragraphs : Nat
  deriving Repr

/-- One chapter of the county code, its provisions in printed order. The
chapter's own heading is provision 0. -/
structure HChapter where
  num : Nat
  title : String
  provisions : List Provision
  deriving Repr

/-- A link from one county provision to another. `chap`, `src`: where the link
is (chapter position in the code, provision position in the chapter).
`tchap`, `tprov`: where its target is. -/
structure InRef where
  chap : Nat
  src : Nat
  key : Nat
  tchap : Nat
  tprov : Nat

/-- A link to a county provision claimed not to exist. -/
structure InDangling where
  chap : Nat
  src : Nat
  key : Nat

/-- Is the provision at `(tchap, tprov)` the one named by `key`? -/
def InRef.ok (code : List HChapter) (r : InRef) : Bool :=
  match nth code r.tchap with
  | none => false
  | some ch =>
    match nth ch.provisions r.tprov with
    | none => false
    | some p => Nat.beq p.key r.key

/-- No provision of any chapter carries the key. -/
def InDangling.absent (code : List HChapter) (d : InDangling) : Bool :=
  code.all fun ch => ch.provisions.all fun p => !Nat.beq p.key d.key

/-! ## What the checks mean -/

/-- The county code has a provision named by key `k`. -/
def HasProvision (code : List HChapter) (k : Nat) : Prop :=
  ∃ ch, ch ∈ code ∧ ∃ p, p ∈ ch.provisions ∧ p.key = k

/-- A link that passes `InRef.ok` names a provision of the county code. -/
theorem InRef.resolves {code : List HChapter} {r : InRef} (h : r.ok code = true) :
    HasProvision code r.key := by
  unfold InRef.ok at h
  split at h
  · contradiction
  · rename_i ch hch
    split at h
    · contradiction
    · rename_i p hp
      exact ⟨ch, mem_of_nth hch, p, mem_of_nth hp, (Nat.beq_eq_true_eq _ _ ▸ h)⟩

/-- A link that passes `InDangling.absent` names no provision of the county code. -/
theorem InDangling.nowhere {code : List HChapter} {d : InDangling}
    (h : d.absent code = true) : ¬ HasProvision code d.key := by
  rintro ⟨ch, hch, p, hp, hk⟩
  unfold InDangling.absent at h
  have h1 := List.all_eq_true.mp h ch hch
  have h2 := List.all_eq_true.mp h1 p hp
  simp [hk] at h2

end TxLaw.Harris
