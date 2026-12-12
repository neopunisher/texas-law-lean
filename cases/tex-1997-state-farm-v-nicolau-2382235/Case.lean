import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1997-state-farm-v-nicolau-2382235/case.md`, formalized. -/

namespace Cases.C2382235

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the case was decided" (date 1997 7 9)

/-- State Farm's points: no evidence of bad faith or malice. -/
def noEvidencePoint : ReviewQuestion := .legalSufficiency

#rules noEvidencePoint

#claim "The Supreme Court may review the no-evidence points" :
  higherCourtMayReview noEvidencePoint = true

#claim "The Supreme Court may not reweigh the evidence" :
  higherCourtMayReview .factualSufficiency = false

#rejected "Reweighing the court of appeals' view of the facts" :
  higherCourtMayReview .factualSufficiency = true

end Cases.C2382235
