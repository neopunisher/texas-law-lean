import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.AssaultGrading

/-! The facts of `cases/texcrimapp-2006-olivas-v-state-1631136/case.md`, formalized. -/

namespace Cases.C1631136

#date "the offense was committed" (date 2001 12 12)
def committed : Day := date 2001 12 12

/-- Two shots into the truck she was driving, understood moments later. -/
def shots : Facts := {
  threatened := true, threatMens := some .intentional, threatPerceived := true,
  weapon := { usedOrExhibited := true, firearm := true } }

#rules shots committed

#claim "Aggravated assault by threat with a firearm, second degree" :
  aggravatedGradeOn committed shots = .offense .second

#claim "The threat is made out even if the victim must perceive it" :
  s2201a2 shots true = true

#rejected "Court of appeals: the evidence showed no aggravated assault (acquittal)" :
  aggravatedGradeOn committed shots = .noOffense

end Cases.C1631136
