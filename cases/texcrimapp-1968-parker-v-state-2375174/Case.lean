import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1968-parker-v-state-2375174/case.md`, formalized. -/

namespace Cases.C2375174

#date "the offense was committed" (date 1966 8 24)

/-- Trial and appellate decision: the block's dated rules key on these. -/
def tried : Day := date 1967 6 1
def decided : Day := date 1968 7 24

def murderWithoutMalice : Instruction := { subject := .lesserIncluded }
def review : Review := { trial := tried, appealDecided := decided }

#rules murderWithoutMalice
#rules review

#claim "Leaving out murder without malice, unrequested, was not error" :
  isError murderWithoutMalice = false

#claim "No objection and no requested charge: no reversal" :
  reversal { review with trial := tried, appealDecided := decided } = some false

end Cases.C2375174
