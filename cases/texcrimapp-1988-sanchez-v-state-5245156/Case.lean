import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1988-sanchez-v-state-5245156/case.md`, formalized. -/

namespace Cases.C5245156

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed" (date 1983 10 6)

def attemptedCapitalMurder : Offense :=
  { mental := .intentional, injury := 3, victim := "Arlene Mullin",
    elements := ["in the course of kidnapping"], attempt := true }

def aggravatedAssault : Offense :=
  { mental := .reckless, injury := 2, victim := "Arlene Mullin" }

/-- Appellant's testimony: no intent to kill or to do serious harm. -/
def appellant : Account := { mentalShown := some .reckless }

#rules aggravatedAssault attemptedCapitalMurder

#disputed "Aggravated assault is a lesser included offense of attempted capital murder"
  "an attempt 'tends but fails' (Penal Code § 15.01(a)) and proving it proves no serious injury, so assault by causing one is not proof of 'the same or less than all the facts' (art. 37.09(1)); the opinion quotes no averment of any injury" :
  lesserIncluded aggravatedAssault attemptedCapitalMurder = true

#disputed "Art. 37.09(1) is met on the words"
  "an attempt 'tends but fails' (Penal Code § 15.01(a)) and proving it proves no serious injury, so assault by causing one is not proof of 'the same or less than all the facts' (art. 37.09(1)); the opinion quotes no averment of any injury" :
  s3709_1 aggravatedAssault attemptedCapitalMurder = true

#claim "The testimony raised guilt of aggravated assault only" :
  secondStep aggravatedAssault attemptedCapitalMurder [appellant] = true

#disputed "Appellant was entitled to the aggravated assault instruction"
  "an attempt 'tends but fails' (Penal Code § 15.01(a)) and proving it proves no serious injury, so assault by causing one is not proof of 'the same or less than all the facts' (art. 37.09(1)); the opinion quotes no averment of any injury" :
  defenseEntitled true aggravatedAssault attemptedCapitalMurder [appellant] = true

#rejected "Court of appeals: aggravated assault was not raised by the evidence" :
  secondStep aggravatedAssault attemptedCapitalMurder [appellant] = false

end Cases.C5245156
