import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1531149

#date "the offense was committed" (date 1977 5 17)
def committed : Day := date 1977 5 17

def negligentDeath : PE.AssaultGrading.Facts :=
  { injury := { pain := true, impairment := true, death := true },
    injuryMens := some .criminalNegligence,
    victim := { age := 4 } }

def intentionalDeath : PE.AssaultGrading.Facts :=
  { negligentDeath with injuryMens := some .intentional }

#rules negligentDeath committed

#claim "A criminally negligent death of a child is injury to a child" :
  PE.AssaultGrading.injuryGradeOn committed negligentDeath = .offense .second

#claim "Intentional injury to a child" :
  PE.AssaultGrading.injuryGradeOn committed intentionalDeath = .offense .second

#claim "The same conduct is aggravated assault, whose elements injury to a child repeats" :
  PE.AssaultGrading.aggravatedGradeOn committed intentionalDeath = .offense .third

end Cases.C1531149
