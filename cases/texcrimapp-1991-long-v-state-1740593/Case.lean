import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges

/-! The facts of `cases/texcrimapp-1991-long-v-state-1740593/case.md`, formalized. -/

namespace Cases.C1740593

#date "the offense was committed" (date 1986 9 27)

/-- Capital murder, death sought, one defendant, one alternate. -/
def trial : Trial :=
  { court := .district, grade := .capital, deathSought := true, alternates := 1 }

#rules trial

#claim "One challenge for the one alternate" :
  p_d trial.alternates = some 1

#claim "Sixteen challenges in all for the defendant" :
  defendantTotal trial = some 16

#claim "Sixteen challenges in all for the State" :
  stateTotal trial = some 16

#rejected "The fifteenth ordinary challenge used on a prospective alternate" :
  d_usable (base trial).eachDefendant 1 14 2 = true

end Cases.C1740593
