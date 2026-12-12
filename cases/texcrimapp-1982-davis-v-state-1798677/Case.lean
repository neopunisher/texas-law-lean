import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1982-davis-v-state-1798677/case.md`, formalized. -/

namespace Cases.C1798677

#date "the offense was committed" (date 1978 1 9)
def committed : Day := date 1978 1 9

/-- Aggravated rape, a felony tried to a jury. -/
def trial : Proceeding := { felony := true }

#rules trial committed

#claim "The misdemeanor conviction for unauthorized use was admissible" :
  extraneousAdmissible committed true false = true

#claim "The recital that he had been charged with felony theft should have been deleted" :
  extraneousAdmissible committed false true = false

end Cases.C1798677
