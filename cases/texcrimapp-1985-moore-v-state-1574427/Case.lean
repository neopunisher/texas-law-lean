import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C1574427

#date "the appeal was decided" (date 1985 7 17)

def omitted : Instruction :=
  { subject := .lawOfTheCase, raisedByEvidence := false, givenWrongly := true }

/-- Trial and appellate decision: `reversal` keys on these days. -/
def tried : Day := date 1980 1 1
def decided : Day := date 1985 7 17

def review : Review := { trial := tried, appealDecided := decided, contested := false }

#rules review omitted

#claim "Unobjected error on an uncontested matter is not egregious: affirmed" :
  reversal { review with trial := tried, appealDecided := decided } = some false
#rejected "Fundamental error that reverses automatically" :
  reversal { review with trial := tried, appealDecided := decided } = some true

end Cases.C1574427
