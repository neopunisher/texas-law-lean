import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C1655534

#date "the appeal was decided on rehearing" (date 1987 11 4)

def omitted : Instruction :=
  { subject := .lawOfTheCase, raisedByEvidence := false, givenWrongly := true }

/-- Trial and appellate decision: `reversal` keys on these days. -/
def tried : Day := date 1979 2 21
def decided : Day := date 1987 11 4

def review : Review := { trial := tried, appealDecided := decided, contested := false }

#rules review omitted

#claim "Cobarrubio error is error" : isError omitted = true
#claim "Unobjected, on a matter the defense disclaimed: no egregious harm, affirmed" :
  reversal { review with trial := tried, appealDecided := decided } = some false
#rejected "Original submission: fundamental error, reversed" :
  reversal { review with trial := tried, appealDecided := decided } = some true

end Cases.C1655534
