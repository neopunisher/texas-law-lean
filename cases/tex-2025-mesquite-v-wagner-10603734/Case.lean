import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2025-mesquite-v-wagner-10603734/case.md`, formalized. -/

namespace Cases.C10603734

#date "the dog bite" (date 2020 3 29)

def bite : TortFacts :=
  { harm := .personalInjury, employeeAtFault := true, property := .usedByEmployee,
    discretionaryAct := true, objectiveGoodFaith := true, onAssignedWork := true }

#rules bite

#claim "The officer's official immunity bars the waiver for his use of the police dog" :
  immunityWaived bite = false

end Cases.C10603734
