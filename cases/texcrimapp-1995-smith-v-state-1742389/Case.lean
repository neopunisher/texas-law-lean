import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges

/-! The facts of `cases/texcrimapp-1995-smith-v-state-1742389/case.md`, formalized. -/

namespace Cases.C1742389

#date "the offense was committed" (date 1988 8 1)

/-- Capital murder, death sought, one defendant, one alternate. -/
def trial : Trial :=
  { court := .district, grade := .capital, deathSought := true, alternates := 1 }

#rules trial

#claim "Fifteen ordinary challenges and one for the alternate may be used, each on its own kind" :
  d_usable (base trial).eachDefendant 1 15 1 = true

#claim "An alternate challenge cannot be used on the main jury" :
  d_usable (base trial).eachDefendant 1 16 0 = false

#claim "An ordinary challenge cannot be used on an alternate" :
  d_usable (base trial).eachDefendant 1 14 2 = false

#claim "With the extra challenge the court granted, fifteen used did not exhaust the main-jury challenges" :
  15 < (base trial).eachDefendant + 1

end Cases.C1742389
