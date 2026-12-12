import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1969-glenn-v-state-1762183/case.md`, formalized. -/

namespace Cases.C1762183

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the trial (offense date not given)" (date 1967 11 7)
def committed : Day := date 1967 11 7

def proceeding : Proceeding := { felony := true, pleaOfGuilty := true }

#rules proceeding

#claim "The 1964 suspended sentence was admissible at punishment" :
  extraneousAdmissible committed true false = true

end Cases.C1762183
