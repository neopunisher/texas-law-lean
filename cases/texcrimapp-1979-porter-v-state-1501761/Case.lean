import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C1501761

#date "the appeal was decided" (date 1979 11 21)

def omitted : Instruction := { subject := .lawOfTheCase }

/-- Trial and appellate decision: `reversal` keys on these days. -/
def tried : Day := date 1978 1 1
def decided : Day := date 1979 11 21

def review : Review := { trial := tried, appealDecided := decided, elementOmitted := true }

#rules review omitted

#claim "Leaving the mental state out of the application paragraph was error without request" :
  isError omitted = true
#claim "The omission is fatal although nobody objected: reversed" :
  reversal { review with trial := tried, appealDecided := decided } = some true

end Cases.C1501761
