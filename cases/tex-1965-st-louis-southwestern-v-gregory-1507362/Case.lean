import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1507362

#date "the case was decided" (date 1965 1 27)

/-- "contrary to the overwhelming weight and preponderance of the evidence". -/
def greatWeightPoint : ReviewQuestion := .factualSufficiency

#rules greatWeightPoint

#claim "The Supreme Court has no jurisdiction to review the great-weight holding" :
  higherCourtMayReview greatWeightPoint = false

end Cases.C1507362
