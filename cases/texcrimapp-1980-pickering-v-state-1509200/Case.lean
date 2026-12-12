import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1509200

#date "the offense was committed" (date 1976 10 5)
def committed : Day := date 1976 10 5

def bruisesAndBurns : PE.AssaultGrading.Facts :=
  { injury := { pain := true, impairment := true },
    injuryMens := some .intentional,
    victim := { age := 7 } }

def colon : PE.AssaultGrading.Facts :=
  { bruisesAndBurns with
    injury := { impairment := true, substantialRiskOfDeath := true,
                protractedLossOrImpairment := true } }

#rules bruisesAndBurns committed

#claim "The bruises and burns are not serious bodily injuries: no injury to a child" :
  PE.AssaultGrading.injuryGradeOn committed bruisesAndBurns = .noOffense

#claim "The colon injury with brain damage is serious bodily injury (the offense, for whoever caused it)" :
  PE.AssaultGrading.injuryGradeOn committed colon = .offense .second

end Cases.C1509200
