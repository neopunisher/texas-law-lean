import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! Gonzalez v. State (Tex. Crim. App. 2020). See case.md. -/

namespace Cases.C4802417

open TxLaw.Rules.PE

#date "the offense was committed" (date 2017 4 24)
def committed : Day := date 2017 4 24

/-- The Hummer reversing into a patrol car and injuring an officer, recklessly. -/
def reckless : AssaultGrading.Facts :=
  { injury := { pain := true }, injuryMens := some .reckless,
    weapon := { usedOrExhibited := true, capableAsUsed := true },
    victim := { roles := [.publicServant, .peaceOfficer], actorKnewRole := true,
                performingDuty := true } }

/-- The same act as alleged: intentionally or knowingly. -/
def knowing : AssaultGrading.Facts := { reckless with injuryMens := some .knowing }

#rules reckless committed

#claim "Reckless aggravated assault on a public servant with a deadly weapon is first degree" :
  AssaultGrading.aggravatedGradeOn committed reckless = .offense .first

#claim "The same as the charged knowing offense" :
  AssaultGrading.aggravatedGradeOn committed knowing =
    AssaultGrading.aggravatedGradeOn committed reckless

/-- The elements the two offenses share. -/
def shared : List String :=
  ["causes bodily injury to a public servant known to be one, lawfully discharging a duty",
   "uses or exhibits a deadly weapon"]

def charged : CR.JuryChargeAndPunishment.Offense :=
  { mental := .knowing, injury := 1, victim := "Officer Rogers", elements := shared }

def lesser : CR.JuryChargeAndPunishment.Offense := { charged with mental := .reckless }

#claim "The reckless offense is a lesser included offense of the knowing one (art. 37.09)" :
  CR.JuryChargeAndPunishment.lesserIncluded lesser charged = true

end Cases.C4802417
