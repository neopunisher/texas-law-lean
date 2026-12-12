import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2014-long-v-griffin-2831365/case.md`, formalized. -/

namespace Cases.C2831365

#date "the fee affidavit was filed (2001)" (date 2001 1 1)

def affidavit : FeeProof :=
  { services := true, who := true, whenDone := false, timeSpent := false, hourlyRate := true }

#rules affidavit

#claim "Legally insufficient evidence of a reasonable fee" :
  feeProofSufficient affidavit = false

#rejected "court of appeals: the evidence supports the fee award" :
  feeProofSufficient affidavit = true

end Cases.C2831365
