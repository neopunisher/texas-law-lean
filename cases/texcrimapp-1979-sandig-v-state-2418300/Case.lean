import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C2418300

#date "the appeal was decided" (date 1979 2 28)

/-- Trial and appellate decision: `reversal` keys on these days. -/
def tried : Day := date 1978 1 1
def decided : Day := date 1979 2 28

def review : Review :=
  { trial := tried, appealDecided := decided,
    convictsOnUnallegedTheory := true }

#rules review

#claim "The charge allowed conviction on means not alleged: fundamental error, reversed" :
  reversal { review with trial := tried, appealDecided := decided } = some true
#rejected "No harm shown, so affirm (dissent)" :
  reversal { review with trial := tried, appealDecided := decided } = some false

end Cases.C2418300
