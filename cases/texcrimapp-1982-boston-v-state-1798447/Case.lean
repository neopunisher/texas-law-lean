import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1982-boston-v-state-1798447/case.md`, formalized. -/

namespace Cases.C1798447

#date "the offense was committed" (date 1979 12 20)

/-- Trial (stand-in) and decision. -/
def tried : Day := date 1980 6 1
def decided : Day := date 1982 12 22

/-- Unobjected omission in the abstract definition of rape. -/
def definitionError : Review :=
  { trial := tried, appealDecided := decided, abstractOnly := true }

#rules definitionError

#claim "Flawed definition of the intended offense is not fundamental error: conviction affirmed" :
  reversal { definitionError with trial := tried, appealDecided := decided } = some false

#rejected "Court of appeals: fundamental error, reversal" :
  reversal { definitionError with trial := tried, appealDecided := decided } = some true

end Cases.C1798447
