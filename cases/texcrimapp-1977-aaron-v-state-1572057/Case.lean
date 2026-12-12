import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1977-aaron-v-state-1572057/case.md`, formalized. -/

namespace Cases.C1572057

#date "the offense was committed" (date 1973 2 17)
def committed : Day := date 1973 2 17

/-- A felony tried to a jury. -/
def trial : Proceeding := { felony := true }

#rules trial committed

#claim "Louisiana offenses not shown to be final convictions: not admissible at punishment" :
  extraneousAdmissible committed false true = false

#claim "A final prior conviction, though not alleged for enhancement, is admissible" :
  extraneousAdmissible committed true false = true

end Cases.C1572057
