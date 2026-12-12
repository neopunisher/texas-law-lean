import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1972-jones-v-state-1751825/case.md`, formalized. -/

namespace Cases.C1751825

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the appeal was decided (offense date not given)" (date 1972 5 3)
def committed : Day := date 1972 5 3

def proceeding : Proceeding := { felony := true }

#rules proceeding

#claim "The parade photographs (no conviction) were not admissible at punishment" :
  extraneousAdmissible committed false true = false

#rejected "State: the photographs were admissible to show character" :
  extraneousAdmissible committed false true = true

end Cases.C1751825
