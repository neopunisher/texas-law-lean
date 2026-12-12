import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2190027

#date "the case was decided" (date 2008 6 25)

/-- Whether the evidence was factually sufficient that the patient was alive. -/
def ownFactualReview : ReviewQuestion := .factualSufficiency
/-- Whether the court of appeals applied the correct standard of review. -/
def standardPoint : ReviewQuestion := .standardApplied

#rules ownFactualReview
#rules standardPoint

#claim "The Court of Criminal Appeals may not conduct its own factual-sufficiency analysis" :
  higherCourtMayReview ownFactualReview = false

#claim "It may decide whether the court of appeals applied the correct standard" :
  higherCourtMayReview standardPoint = true

end Cases.C2190027
