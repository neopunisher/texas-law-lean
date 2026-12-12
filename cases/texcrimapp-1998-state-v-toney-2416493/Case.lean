import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C2416493

#date "the appeal was decided" (date 1998 10 7)

def partialInstruction : Instruction := { subject := .lawOfTheCase }

/-- Trial and appellate decision: `reversal` keys on these days. -/
def tried : Day := date 1996 1 1
def decided : Day := date 1998 10 7

def review : Review := { trial := tried, appealDecided := decided }

#rules review partialInstruction

#claim "Part of the required reasonable-doubt instruction missing is error" :
  isError partialInstruction = true
#claim "Unobjected: less than egregious harm does not reverse" :
  s3619 (preserved tried none) .some = false
#claim "Harm must be weighed: remanded to the court of appeals" :
  reversal { review with trial := tried, appealDecided := decided } = none
#rejected "Court of appeals: automatic reversal without a harm analysis" :
  reversal { review with trial := tried, appealDecided := decided } = some true

end Cases.C2416493
