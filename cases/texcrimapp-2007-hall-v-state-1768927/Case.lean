import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-2007-hall-v-state-1768927/case.md`, formalized. -/

namespace Cases.C1768927

#date "the opinion was delivered" (date 2007 5 9)

/-- Murder as the indictment alleged it, first theory: caused the death of an
individual by shooting him with a gun, with intent to cause death. -/
def murderIntentToKill : Offense :=
  { mental := .intentional, injury := 3, victim := "the individual",
    elements := ["shot the individual with a gun"] }

/-- Second theory: intent to cause serious bodily injury and an act clearly
dangerous to human life. -/
def murderIntentToInjure : Offense :=
  { mental := .intentional, injury := 3, victim := "the individual",
    elements := ["shot the individual with a gun",
                 "committed an act clearly dangerous to human life"] }

/-- Aggravated assault by threat: threatened another with imminent bodily
injury, intentionally, knowingly or recklessly, by displaying a deadly weapon,
a gun. -/
def assaultByThreat : Offense :=
  { mental := .reckless, injury := 0, victim := "the individual",
    elements := ["threatened the individual with imminent bodily injury",
                 "displayed a deadly weapon, a gun"] }

#rules murderIntentToKill assaultByThreat

#claim "Aggravated assault by threat is not included in murder with intent to kill, as alleged" :
  lesserIncluded assaultByThreat murderIntentToKill = false

#claim "Nor in murder with intent to injure and an act clearly dangerous to human life" :
  lesserIncluded assaultByThreat murderIntentToInjure = false

end Cases.C1768927
