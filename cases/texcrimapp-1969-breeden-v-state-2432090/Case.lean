import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1969-breeden-v-state-2432090/case.md`, formalized. -/

namespace Cases.C2432090

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the trial began" (date 1967 10 9)

def review : Review :=
  { trial := date 1967 10 9, appealDecided := date 1969 2 5, complaint := none,
    defendantAskedForIt := true }

#rules review

#claim "A jury trial on a plea of not guilty called for two stages" :
  bifurcated false true true = true

#claim "One-stage charge given at the defendant's request: no reversal" :
  reversal review = some false

end Cases.C2432090
