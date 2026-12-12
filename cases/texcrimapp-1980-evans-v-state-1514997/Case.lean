import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1980-evans-v-state-1514997/case.md`, formalized. -/

namespace Cases.C1514997

#date "the offense was committed (stand-in; not stated)" (date 1978 1 15)

/-- Trial and appellate decision: the block's dated rules key on these. -/
def tried : Day := date 1978 6 1
def decided : Day := date 1980 7 16

def objection : Complaint := { means := .dictated }
def review : Review :=
  { trial := tried, appealDecided := decided, complaint := some objection }

#rules objection
#rules review

#claim "The dictated objection preserved the complaint without a written special charge" :
  preserved (date 1978 6 1) (some objection) = true

#rejected "State: nothing preserved, so no reversal" :
  reversal { review with trial := tried, appealDecided := decided } = some false

end Cases.C1514997
