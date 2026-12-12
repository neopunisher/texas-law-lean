import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-teal-v-state-2430739/case.md`, formalized. -/

namespace Cases.C2430739

open TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules.PE (AssaultGrading.Facts AssaultGrading.aggravatedGradeOn)

#date "the offense was committed" (date 1974 11 2)
def committed : Day := date 1974 11 2

def attemptedMurder : Offense :=
  { mental := .intentional, injury := 3, victim := "Brooks",
    elements := ["use of a deadly weapon"], attempt := true,
    averred := ["use of a deadly weapon"] }

def aggravatedAssault : Offense :=
  { mental := .reckless, injury := 2, victim := "Brooks",
    elements := ["use of a deadly weapon"] }

/-- Brooks shot in the arm with a pistol. -/
def shot : TxLaw.Rules.PE.AssaultGrading.Facts :=
  { injury := { pain := true, impairment := true }, injuryMens := some .intentional,
    weapon := { usedOrExhibited := true, firearm := true } }

#rules aggravatedAssault attemptedMurder
#rules shot committed

#disputed "Aggravated assault (causing serious bodily injury) is a lesser included offense of attempted murder"
  "an attempt 'tends but fails' (Penal Code § 15.01(a)) and proving it proves no serious injury, so assault by causing one is not proof of 'the same or less than all the facts' (art. 37.09(1)); the opinion quotes no averment of any injury" :
  lesserIncluded aggravatedAssault attemptedMurder = true

#disputed "Art. 37.09(1) is met: the same or less than all the facts"
  "an attempt 'tends but fails' (Penal Code § 15.01(a)) and proving it proves no serious injury, so assault by causing one is not proof of 'the same or less than all the facts' (art. 37.09(1))" :
  s3709_1 aggravatedAssault attemptedMurder = true

#claim "Aggravated assault is a felony of the third degree (1974 text)" :
  TxLaw.Rules.PE.AssaultGrading.aggravatedGradeOn committed shot = .offense .third

end Cases.C2430739
