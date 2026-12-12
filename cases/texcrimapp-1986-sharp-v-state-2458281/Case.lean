import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges

/-! The facts of `cases/texcrimapp-1986-sharp-v-state-2458281/case.md`, formalized. -/

namespace Cases.C2458281

#date "the case was transferred for trial" (date 1983 3 7)

/-- Capital murder, death sought, one defendant, two alternates. -/
def trial : Trial :=
  { court := .district, grade := .capital, deathSought := true, alternates := 2 }

/-- The same with four alternates (the number is not given). -/
def trialFour : Trial := { trial with alternates := 4 }

#rules trial

#claim "One additional challenge with two alternates" :
  p_d trial.alternates = some 1

#claim "Two additional challenges with four alternates" :
  p_d trialFour.alternates = some 2

#rejected "Four ordinary challenges usable against alternates (two alternates)" :
  d_usable (base trial).eachDefendant 1 11 4 = true

#rejected "Four ordinary challenges usable against alternates (four alternates)" :
  d_usable (base trialFour).eachDefendant 2 11 4 = true

end Cases.C2458281
