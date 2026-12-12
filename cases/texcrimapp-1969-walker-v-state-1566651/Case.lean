import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1969-walker-v-state-1566651/case.md`, formalized. -/

namespace Cases.C1566651

#date "the offense was committed" (date 1967 1 22)

/-- Trial and appellate decision: the block's dated rules key on these. -/
def tried : Day := date 1968 1 15
def decided : Day := date 1969 4 2

def probationCharge : Review :=
  { trial := tried, appealDecided := decided, punishmentPhase := true }

#rules probationCharge

#claim "Unobjected probation charge at punishment: nothing to review, no reversal" :
  reversal { probationCharge with trial := tried, appealDecided := decided } = some false

end Cases.C1566651
