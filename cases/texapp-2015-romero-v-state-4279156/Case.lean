import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texapp-2015-romero-v-state-4279156/case.md`, formalized. -/

namespace Cases.C4279156

open TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules.PE

#date "the offense was committed" (date 2001 9 9)

def review : Review :=
  { trial := date 2013 1 1, appealDecided := date 2015 4 17, complaint := none,
    abstractOnly := true }

/-- Injury to a child, as charged: a result of conduct. -/
def offenseElements : List CulpabilityAndParties.Element := [.result]

#rules review

#claim "Unobjected error in the definition only: no egregious harm, affirmed" :
  reversal review = some false

#claim "Intent as to the nature of conduct did not belong in the charge" :
  CulpabilityAndParties.chargeDefinitionProper offenseElements .intentional .nature = false

#claim "Intent as to the result did" :
  CulpabilityAndParties.chargeDefinitionProper offenseElements .intentional .result = true

end Cases.C4279156
