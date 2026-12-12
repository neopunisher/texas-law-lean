import TxLaw.Authority

/-!
# Easement by estoppel: elements and scope

*Boerschig v. Rio Grande Electric Cooperative, Inc.*, 2026 WL 1468464 (Tex.
May 22, 2026), gives the three elements and the scope rule; *Goodenberger v.
Ellis*, 343 S.W.3d 536, 541 (Tex. App.—Dallas 2011, pet. denied), that the
elements apply when the representation is made. The text of *Boerschig* is not
on disk: its node quotes the 4 December 2026 opinion that states it
(*Orleans Harbour*, No. 24-1063).

The Third Court of Appeals had added a fourth element, a seller/purchaser
relationship between the owners (`existsUnderThirdCourt`); the Supreme Court
disapproved it on 4 December 2026. Whether words or conduct amounted to a
representation, and whether reliance was reasonable and detrimental, are
findings and are inputs. The equitable limits on enforcing the easement, and
silence as a representation, are not modelled.
-/

namespace TxLaw.Precedent.EasementByEstoppel

open TxLaw.Authority

def boerschig : Node :=
  { key := "Boerschig_2026_WL_1468464", kind := .precedent
    cite := "Boerschig v. Rio Grande Elec. Coop., Inc., ___ S.W.3d ___, 2026 WL 1468464, at *4, *9 (Tex. May 22, 2026)"
    supplies := "An easement by estoppel needs a representation, belief and detrimental reliance, and reaches only what was represented, as used in reliance and, after a sale, as noticed by the purchaser."
    source := "data/raw/scotx/2026-12-04/txt/241063.txt"
    words := "the owner of the burdened estate represented that an easement would be conveyed, (2) the holder believed the representation, and (3) the holder relied on the representation to its detriment."
    alsoRelies := ["Storms v. Tuck, 579 S.W.2d 447, 451 (Tex. 1979)",
      "Drye v. Eagle Rock Ranch, Inc., 364 S.W.2d 196 (Tex. 1962)"] }

def goodenberger : Node :=
  { key := "343_SW3d_536", kind := .precedent
    cite := "Goodenberger v. Ellis, 343 S.W.3d 536, 541 (Tex. App.—Dallas 2011, pet. denied)"
    supplies := "The elements of easement by estoppel apply at the time the representation creating the easement is made."
    source := "data/raw/scotx/precedents/343_SW3d_536.txt"
    words := "These elements apply at the time the representation creating the alleged easement is made."
    alsoRelies := ["Holden v. Weidenfeller, 929 S.W.2d 124, 131 (Tex. App.—San Antonio 1996, writ denied)"] }

/-- What a claimant shows about one representation. -/
structure Claim where
  /-- The owner of the burdened estate represented, by word or conduct, that an
  easement would be conveyed. -/
  represented : Bool
  /-- The holder believed it. -/
  believed : Bool
  /-- The holder relied on it to its detriment. -/
  reliedToDetriment : Bool
  /-- *Goodenberger*: the three were so at the time of the representation. -/
  atTimeOfRepresentation : Bool := true
  /-- Somewhere in the chain of title one tract was sold by the owner of the
  other ("vendor/vendee relationship"). -/
  sellerPurchaser : Bool := false
  deriving DecidableEq, Repr

/-- *Boerschig*, *Goodenberger*. -/
def established (c : Claim) : Bool :=
  c.represented && c.believed && c.reliedToDetriment && c.atTimeOfRepresentation

/-- The Third Court of Appeals' rule (*Scott v. Cannon*, 959 S.W.2d 712, 720),
disapproved on 4 December 2026. -/
def existsUnderThirdCourt (c : Claim) : Bool := established c && c.sellerPurchaser

/-- Uses of the burdened strip that a claim may ask for. -/
inductive Use where
  | accessToWater
  | generalRecreation
  deriving DecidableEq, Repr

structure Scope where
  /-- The landowner represented this much. -/
  represented : List Use
  /-- The holder actually used it this way in reasonable reliance. -/
  usedInReliance : List Use
  /-- The burdened land has since been sold. -/
  landSold : Bool := false
  /-- What the purchaser had notice of when buying. -/
  purchaserNotice : List Use := []
  deriving DecidableEq, Repr

/-- *Boerschig*, *9: representations, narrowed by reliance uses, narrowed
further by a purchaser's notice. -/
def within (s : Scope) (u : Use) : Bool :=
  s.represented.contains u && s.usedInReliance.contains u &&
    (!s.landSold || s.purchaserNotice.contains u)

/-- Use alone never widens an easement: what was not represented is outside it,
however long it was so used. -/
theorem not_represented_outside (s : Scope) (u : Use) (h : s.represented.contains u = false) :
    within s u = false := by
  unfold within; rw [h]; rfl

/-- A purchaser with no notice of a use takes free of it. -/
theorem no_notice_outside (s : Scope) (u : Use) (h : s.landSold = true)
    (n : s.purchaserNotice.contains u = false) : within s u = false := by
  unfold within; rw [h, n]; simp

/-- On the rule without the fourth element, a sale between the owners changes
nothing. -/
theorem sale_irrelevant (c : Claim) (b : Bool) :
    established { c with sellerPurchaser := b } = established c := rfl

end TxLaw.Precedent.EasementByEstoppel
