import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1983-rocha-v-state-2407723/case.md`, formalized. -/

namespace Cases.C2407723

open TxLaw.Rules.CR.JuryChargeAndPunishment in
/-- Attempted murder as indicted: the murder attempted, and the averred shooting. -/
def attemptedMurder : Offense :=
  { mental := .intentional, injury := 3, victim := "Victor Velasquez",
    elements := ["shooting him with a handgun"], attempt := true,
    averred := ["shooting him with a handgun"], injuryAverred := 1 }

open TxLaw.Rules.CR.JuryChargeAndPunishment in
/-- Aggravated assault as charged, on the culpable state in dispute. -/
def recklessAggravatedAssault : Offense :=
  { mental := .reckless, injury := 1, victim := "Victor Velasquez",
    elements := ["shooting him with a handgun"] }

open TxLaw.Rules.PE.AssaultGrading in
def shooting : Facts := {
  injury := { pain := true, impairment := true }, injuryMens := some .reckless,
  weapon := { usedOrExhibited := true, firearm := true } }

#date "the appeal was decided on rehearing" (date 1983 4 13)

#rules recklessAggravatedAssault attemptedMurder

#claim "Reckless aggravated assault is a lesser included offense of the attempted murder alleged" :
  CR.JuryChargeAndPunishment.lesserIncluded recklessAggravatedAssault attemptedMurder = true

#date "the offense was committed (before 1 September 1979; exact day not stated)" (date 1978 1 1)
def committed : Day := date 1978 1 1

#rules shooting committed

#claim "Aggravated assault (third degree): shooting him and causing bodily injury" :
  PE.AssaultGrading.aggravatedGradeOn committed shooting = .offense .third

end Cases.C2407723
