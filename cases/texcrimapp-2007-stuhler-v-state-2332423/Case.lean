import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2332423

#date "the offense was committed" (date 2003 3 31)
def committed : Day := date 2003 3 31

def constipation : PE.AssaultGrading.Facts :=
  { injury := { illness := true, impairment := true },
    injuryMens := some .intentional,
    victim := { age := 3 } }

def withMentalInjury : PE.AssaultGrading.Facts :=
  { constipation with injury := { illness := true, impairment := true, seriousMental := true } }

#rules constipation committed

#claim "The constipation is bodily injury, not serious bodily injury: third degree at most" :
  PE.AssaultGrading.injuryGradeOn committed constipation = .offense .third

#claim "The serious mental injury theory remains a first degree felony" :
  PE.AssaultGrading.injuryGradeOn committed withMentalInjury = .offense .first

#rejected "State: the constipation is serious bodily injury, a first degree offense" :
  PE.AssaultGrading.injuryGradeOn committed constipation = .offense .first

end Cases.C2332423
