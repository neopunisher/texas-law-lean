import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2019-rohrmoos-v-utsw-4614290/case.md`, formalized. -/

namespace Cases.C4614290

#date "the Supreme Court decided the appeal" (date 2019 4 26)

def howard : FeeProof :=
  { services := true, who := true, whenDone := false, timeSpent := false, hourlyRate := true }

#rules howard

#claim "Howard's testimony is legally insufficient to support the fee award" :
  feeProofSufficient howard = false

#rejected "court of appeals: the testimony is sufficient" :
  feeProofSufficient howard = true

end Cases.C4614290
