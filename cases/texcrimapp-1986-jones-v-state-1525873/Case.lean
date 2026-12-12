import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C1525873

#date "the appeal was decided" (date 1986 11 26)

def omitted : Instruction := { subject := .lawOfTheCase }

/-- Trial and appellate decision: `reversal` keys on these days. -/
def tried : Day := date 1982 4 26
def decided : Day := date 1986 11 26

def review : Review := { trial := tried, appealDecided := decided }

#rules review omitted

#claim "Leaving sudden passion out of the murder paragraph was error" :
  isError omitted = true
#claim "Without an objection the harm must still be weighed: remanded" :
  reversal { review with trial := tried, appealDecided := decided } = none
#rejected "Court of appeals: the failure to object waived the error" :
  reversal { review with trial := tried, appealDecided := decided } = some false
#claim "Egregious harm reverses although nobody objected" :
  s3619 (preserved tried none) .egregious = true

end Cases.C1525873
