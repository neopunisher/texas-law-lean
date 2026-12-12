import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1570083

#date "the case was decided on rehearing" (date 1954 10 20)

/-- "no evidence" to support the answer to Special Issue No. 1. -/
def noEvidencePoint : ReviewQuestion := .legalSufficiency
/-- The answer was "against the overwhelming preponderance of the evidence". -/
def preponderancePoint : ReviewQuestion := .factualSufficiency

#rules noEvidencePoint
#rules preponderancePoint

#claim "The Supreme Court decides whether there was evidence for the finding" :
  higherCourtMayReview noEvidencePoint = true

#claim "The Supreme Court is without jurisdiction to decide the preponderance point" :
  higherCourtMayReview preponderancePoint = false

end Cases.C1570083
