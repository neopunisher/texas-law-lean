import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1982-doyle-v-state-1659784/case.md`, formalized. -/

namespace Cases.C1659784

#date "the offense was committed (stand-in; not stated)" (date 1977 1 15)

/-- Trial and appellate decision: the block's dated rules key on these. -/
def tried : Day := date 1978 1 15
def decided : Day := date 1982 4 28

def omittedMentalState : Instruction := { subject := .lawOfTheCase, givenWrongly := true }
def review : Review := { trial := tried, appealDecided := decided, elementOmitted := true }

#rules omittedMentalState
#rules review

#claim "Omitting the culpable mental state from the application paragraph was error" :
  isError omittedMentalState = true

#claim "Fundamental error: reversed without objection" :
  reversal { review with trial := tried, appealDecided := decided } = some true

end Cases.C1659784
