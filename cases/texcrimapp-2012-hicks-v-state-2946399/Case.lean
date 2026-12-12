import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-2012-hicks-v-state-2946399/case.md`, formalized. -/

namespace Cases.C2946399

#date "the offense was committed" (date 2008 8 23)
def committed : Day := date 2008 8 23

/-- Aggravated assault as charged: intentionally or knowingly, bodily injury,
deadly weapon. -/
def charged : Offense :=
  { mental := .knowing, injury := 1, victim := "Angelo Jackson",
    elements := ["uses or exhibits a deadly weapon (firearm)"] }

/-- Aggravated assault by recklessly causing bodily injury with the weapon. -/
def reckless : Offense := { charged with mental := .reckless }

/-- Appellant's testimony: the gun "accidentally went off" in the struggle. -/
def appellantAccount : Account := { mentalShown := some .reckless }

/-- The offense the jury convicted of. -/
def shooting : TxLaw.Rules.PE.AssaultGrading.Facts :=
  { injury := { pain := true, impairment := true }
    injuryMens := some .reckless
    weapon := { usedOrExhibited := true, firearm := true } }

/-- The same act done knowingly, as the indictment alleged. -/
def shootingKnowing : TxLaw.Rules.PE.AssaultGrading.Facts :=
  { shooting with injuryMens := some .knowing }

#rules reckless charged
#rules shooting committed

#claim "Reckless aggravated assault is a lesser included offense of the offense charged" :
  lesserIncluded reckless charged = true

#rejected "Court of appeals: it is not a lesser included offense" :
  lesserIncluded reckless charged = false

#claim "The evidence raised it: a rational jury could find only recklessness" :
  secondStep reckless charged [appellantAccount] = true

#claim "Reckless aggravated assault with a deadly weapon: second degree" :
  TxLaw.Rules.PE.AssaultGrading.aggravatedGradeOn committed shooting = .offense .second

#claim "The same punishment range as the knowing offense" :
  TxLaw.Rules.PE.AssaultGrading.aggravatedGradeOn committed shootingKnowing = .offense .second

end Cases.C2946399
