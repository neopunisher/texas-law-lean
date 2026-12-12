import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges

/-! The facts of `cases/texcrimapp-1988-cumbo-v-state-2402789/case.md`, formalized. -/

namespace Cases.C2402789

#date "the offense was committed" (date 1985 9 12)

/-- Capital murder, death sought, one defendant, district court. -/
def trial : Trial := { court := .district, grade := .capital, deathSought := true }

#rules trial

#claim "The defendant was allotted fifteen peremptory challenges" :
  (base trial).eachDefendant = 15

end Cases.C2402789
