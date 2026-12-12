import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1782118

#date "the case was decided" (date 1985 6 19)

/-- Whether the evidence of gross negligence was factually insufficient. -/
def insufficiencyPoint : ReviewQuestion := .factualSufficiency
/-- Whether the court of appeals used the correct definition of gross negligence. -/
def definitionPoint : ReviewQuestion := .standardApplied

#rules insufficiencyPoint
#rules definitionPoint

#claim "No jurisdiction to review factual insufficiency" :
  higherCourtMayReview insufficiencyPoint = false

#claim "Jurisdiction to decide whether the court of appeals used the correct rules of law" :
  higherCourtMayReview definitionPoint = true

end Cases.C1782118
