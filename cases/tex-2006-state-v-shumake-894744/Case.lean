import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2006-state-v-shumake-894744/case.md`, formalized. -/

namespace Cases.C894744

#date "the drowning (stand-in: the opinion gives no date)" (date 2001 7 1)

def culvert : Premises :=
  { unitActuallyKnew := true, claimantKnew := false, failedToWarnOrMakeSafe := true,
    recreationalUse := true, grossNegligenceOrMalice := true }

def drowning : TortFacts :=
  { harm := .death, employeeAtFault := true, premises := some culvert }

#rules drowning

#claim "Immunity is waived: gross negligence is pleaded for a premises defect on recreational land" :
  immunityWaived drowning = true

#rejected "The State: the recreational use statute reinstates immunity" :
  immunityWaived drowning = false

#claim "The State is immunized to the extent of the elevated standard: ordinary negligence does not waive" :
  immunityWaived { drowning with premises := some { culvert with grossNegligenceOrMalice := false } } = false

end Cases.C894744
