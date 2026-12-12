import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C2438558

#date "the appeal was decided" (date 1977 2 16)

/-- Trial and appellate decision: `reversal` keys on these days. -/
def tried : Day := date 1973 6 1
def decided : Day := date 1977 2 16

def review : Review :=
  { trial := tried, appealDecided := decided, lawNeverApplied := true }

#rules review

#claim "Reversed for fundamental error although nobody objected" :
  reversal { review with trial := tried, appealDecided := decided } = some true
#rejected "No objection and no harm shown, so affirm (dissent)" :
  reversal { review with trial := tried, appealDecided := decided } = some false

end Cases.C2438558
