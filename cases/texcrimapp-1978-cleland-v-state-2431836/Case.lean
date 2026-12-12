import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C2431836

#date "the appeal was decided" (date 1978 4 12)

/-- Trial and appellate decision: `reversal` keys on these days. -/
def tried : Day := date 1975 1 1
def decided : Day := date 1978 4 12

def review : Review :=
  { trial := tried, appealDecided := decided,
    convictsOnUnallegedTheory := true }

#rules review

#claim "A theory not alleged was submitted: fundamental error, reversed" :
  reversal { review with trial := tried, appealDecided := decided } = some true
#rejected "Unobjected and harmless, so affirm (dissent)" :
  reversal { review with trial := tried, appealDecided := decided } = some false

end Cases.C2431836
