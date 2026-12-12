import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges

/-! The facts of `cases/texcrimapp-1976-batten-v-state-2447195/case.md`, formalized. -/

namespace Cases.C2447195

#date "the trial began" (date 1974 9 16)

/-- Capital murder tried in district court, one defendant; no death penalty
sought or submitted. -/
def trial : Trial := { court := .district, grade := .capital, deathSought := false }

#rules trial

#claim "The defendant was entitled to fifteen peremptory challenges" :
  (base trial).eachDefendant = 15

#rejected "Ten peremptory challenges, as the trial court allowed" :
  (base trial).eachDefendant = 10

end Cases.C2447195
