import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C1497998

#date "the appeal was decided on rehearing" (date 1977 4 6)

/-- Trial and appellate decision: `reversal` keys on these days. -/
def tried : Day := date 1976 1 1
def decided : Day := date 1977 4 6

def review : Review :=
  { trial := tried, appealDecided := decided,
    convictsOnUnallegedTheory := true }

#rules review

#claim "A charge submitting offenses the indictment does not allege is fundamental error: reversed" :
  reversal { review with trial := tried, appealDecided := decided } = some true

end Cases.C1497998
