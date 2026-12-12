import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1968-stratman-v-state-2407372/case.md`, formalized. -/

namespace Cases.C2407372

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the appeal was decided (trial date not given)" (date 1968 12 18)

def proceeding : Proceeding := { felony := true, juryWaived := true }

#rules proceeding

#claim "Jury waived: no statute requires a separate punishment hearing" :
  bifurcated false false true = false

#claim "Before a jury on a plea of not guilty the trial is in two stages" :
  bifurcated false true true = true

end Cases.C2407372
