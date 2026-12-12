import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1983-olveda-v-state-1502560/case.md`, formalized. -/

namespace Cases.C1502560

#date "the offense was committed (stand-in; not stated)" (date 1979 1 15)

/-- Trial and appellate decision: the block's dated rules key on these. -/
def tried : Day := date 1980 1 15
def decided : Day := date 1983 3 16

def review : Review :=
  { trial := tried, appealDecided := decided, abstractOnly := true }

#rules review

#claim "Unobjected omission of a definition: no reversal" :
  reversal { review with trial := tried, appealDecided := decided } = some false

#rejected "Court of appeals: fundamental error, reversed" :
  reversal { review with trial := tried, appealDecided := decided } = some true

end Cases.C1502560
