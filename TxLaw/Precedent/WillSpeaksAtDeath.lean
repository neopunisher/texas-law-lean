import TxLaw.Authority

/-!
# Extrinsic evidence and an unambiguous will

*San Antonio Area Foundation v. Lang*, 35 S.W.3d 636 (Tex. 2000): extrinsic
evidence is not admissible to construe an unambiguous provision, but a will
speaks at the testator's death, and *Lang* used evidence of later sales to
decide what passed. *Estate of Long* (4 December 2026) applied the second half
to whether a named beneficiary still exists.
-/

namespace TxLaw.Precedent.WillSpeaksAtDeath

open TxLaw.Authority

def langConstruction : Node :=
  { key := "35_SW3d_636", kind := .precedent
    cite := "San Antonio Area Found. v. Lang, 35 S.W.3d 636, 641-42 (Tex. 2000)"
    supplies := "Extrinsic evidence cannot construe an unambiguous will provision; the will speaks at death, so later facts decide what passes."
    source := "data/raw/scotx/precedents/35_SW3d_636.txt"
    words := "A will speaks at the time of the testatrix’s death, and only the estate the testatrix then possessed passes under the terms of the will."
    alsoRelies := ["Shriner's Hosp. for Crippled Children of Tex. v. Stahl, 610 S.W.2d 147, 148-52 (Tex. 1980)",
      "Haley v. Gatewood, 12 S.W. 25 (Tex. 1889)"] }

inductive Purpose where
  /-- To show the words mean something else. -/
  | meaningOfWords
  /-- To show how things stood at the testator's death. -/
  | factsAtDeath
  deriving DecidableEq, Repr

structure Offer where
  /-- The provision is open to more than one construction. -/
  ambiguous : Bool
  purpose : Purpose
  /-- The evidence is relevant and otherwise competent. -/
  relevant : Bool := true
  deriving DecidableEq, Repr

/-- The court may consider evidence outside the instruments. -/
def mayConsider (o : Offer) : Bool :=
  o.relevant && (o.ambiguous || o.purpose == .factsAtDeath)

/-- The reading the court of appeals took in *Long*: nothing beyond the
instruments without an ambiguity, whatever the evidence is offered for. -/
def mayConsiderIfAmbiguousOnly (o : Offer) : Bool := o.relevant && o.ambiguous

/-- The four-corners rule still keeps out evidence of a different meaning. -/
theorem meaning_evidence_needs_ambiguity :
    mayConsider { ambiguous := false, purpose := .meaningOfWords } = false := by decide

/-- The two readings differ only on evidence of facts at death. -/
theorem readings_differ_only_on_facts (o : Offer) (h : o.purpose = .meaningOfWords) :
    mayConsider o = mayConsiderIfAmbiguousOnly o := by
  cases o with
  | mk a p r => subst h; cases a <;> cases r <;> rfl

end TxLaw.Precedent.WillSpeaksAtDeath
