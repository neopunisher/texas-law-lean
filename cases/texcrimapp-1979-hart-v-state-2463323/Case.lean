import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1979-hart-v-state-2463323/case.md`, formalized. -/

namespace Cases.C2463323

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed (date not stated; stand-in)" (date 1977 6 1)

/-- "attempt to cause the death of (complainant) by stabbing ... with a knife". -/
def attemptedMurder : Offense :=
  { mental := .intentional, injury := 3, victim := "complainant",
    elements := ["uses a knife as a deadly weapon"], attempt := true,
    averred := ["uses a knife as a deadly weapon"], injuryAverred := 1 }

def aggravatedBySeriousInjury : Offense :=
  { mental := .reckless, injury := 2, victim := "complainant" }

def aggravatedByWeapon : Offense :=
  { mental := .reckless, injury := 1, victim := "complainant",
    elements := ["uses a knife as a deadly weapon"] }

#rules aggravatedByWeapon attemptedMurder
#rules aggravatedBySeriousInjury attemptedMurder

#disputed "Attempted murder by stabbing includes aggravated assault by serious bodily injury"
  "an attempt 'tends but fails' (Penal Code § 15.01(a)) and proving it proves no serious injury, so assault by causing one is not proof of 'the same or less than all the facts' (art. 37.09(1)); 'by stabbing' averred a wound, not a serious one" :
  lesserIncluded aggravatedBySeriousInjury attemptedMurder = true

#claim "Attempted murder with a knife includes aggravated assault with a deadly weapon" :
  lesserIncluded aggravatedByWeapon attemptedMurder = true

#disputed "Art. 37.09(1) is met for both"
  "an attempt 'tends but fails' (Penal Code § 15.01(a)) and proving it proves no serious injury, so assault by causing one is not proof of 'the same or less than all the facts' (art. 37.09(1)); it is met for the deadly-weapon form only" :
  s3709_1 aggravatedBySeriousInjury attemptedMurder = true ∧
    s3709_1 aggravatedByWeapon attemptedMurder = true

end Cases.C2463323
