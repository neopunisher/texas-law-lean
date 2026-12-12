import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/texapp-2015-auz-v-cisneros-4278875/case.md`, formalized. -/

namespace Cases.C4278875

#date "the suit was filed (2012 cause number)" (date 2012 4 1)

def affidavit : FeeProof :=
  { services := true, who := true, whenDone := false, timeSpent := false, hourlyRate := true }

#rules affidavit

#claim "The affidavit does not prove reasonable and necessary fees" :
  feeProofSufficient affidavit = false

#rejected "trial court: fees of $20,250 proved as a matter of law" :
  feeProofSufficient affidavit = true

end Cases.C4278875
