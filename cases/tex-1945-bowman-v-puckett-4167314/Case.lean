import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1945-bowman-v-puckett-4167314/case.md`, formalized. -/

namespace Cases.C4167314

#date "the Supreme Court decided the writ of error" (date 1945 6 27)

/-- The cross point that there is no evidence of gross negligence. -/
def noEvidencePoint : ReviewQuestion := .legalSufficiency

/-- The cross point that the finding is against the great weight of the
evidence. -/
def greatWeightPoint : ReviewQuestion := .factualSufficiency

#rules noEvidencePoint

#claim "The Supreme Court may review the no-evidence ruling" :
  higherCourtMayReview noEvidencePoint = true

#claim "The implied factual-insufficiency finding is conclusive, so the cause is remanded" :
  higherCourtMayReview greatWeightPoint = false

end Cases.C4167314
