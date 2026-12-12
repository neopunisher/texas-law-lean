import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1969-branch-v-state-2464455/case.md`, formalized. -/

namespace Cases.C2464455

#date "the offense was committed" (date 1966 4 4)

/-- Trial and appellate decision: the block's dated rules key on these. -/
def tried : Day := date 1968 6 1
def decided : Day := date 1969 6 18

def enhancementCharge : Review :=
  { trial := tried, appealDecided := decided, punishmentPhase := true }

#rules enhancementCharge

#claim "Unobjected omission in the enhancement charge is not fundamental: no reversal" :
  reversal { enhancementCharge with trial := tried, appealDecided := decided } = some false

end Cases.C2464455
