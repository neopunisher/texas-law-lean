import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1968-bass-v-state-2440171/case.md`, formalized. -/

namespace Cases.C2440171

#date "the offense was committed" (date 1964 12 16)

/-- Trial and appellate decision: the block's dated rules key on these. -/
def tried : Day := date 1966 6 1
def decided : Day := date 1968 2 14

def accompliceIssue : Review := { trial := tried, appealDecided := decided }

#rules accompliceIssue

#claim "Accomplice issue not submitted, no exception or request: no reversal" :
  reversal { accompliceIssue with trial := tried, appealDecided := decided } = some false

end Cases.C2440171
