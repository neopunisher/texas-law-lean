import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1984-thiel-v-state-1483947/case.md`, formalized. -/

namespace Cases.C1483947

open CR.JuryChargeAndPunishment

#date "the offense was committed" (date 1978 8 28)

/-- The complaint about the abstract paragraph on escape: no objection, no
requested instruction. -/
def review : Review :=
  { trial := date 1979 1 1, appealDecided := date 1984 9 26, complaint := none,
    abstractOnly := true }

#rules review

#claim "The complaint about the charge was not preserved" :
  preserved review.trial review.complaint = false

#claim "Affirmed: the unobjected complaint about the charge does not reverse" :
  reversal review = some false

end Cases.C1483947
