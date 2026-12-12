import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1972-lott-v-state-2454858/case.md`, formalized. -/

namespace Cases.C2454858

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the appeal was decided (offense date not given)" (date 1972 3 29)
def committed : Day := date 1972 3 29

def proceeding : Proceeding := { felony := true }

#rules proceeding

#claim "The 1946 and 1957 convictions were admissible despite their age" :
  extraneousAdmissible committed true false = true

end Cases.C2454858
