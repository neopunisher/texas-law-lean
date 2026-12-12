import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.AssaultGrading

/-! The facts of `cases/texcrimapp-2008-landrian-v-state-1488121/case.md`, formalized. -/

namespace Cases.C1488121

#date "the offense was committed" (date 2003 12 19)
def committed : Day := date 2003 12 19

/-- Theory (1): knowingly causing bodily injury, the bottle a deadly weapon. -/
def weaponTheory : Facts := {
  injury := { pain := true, impairment := true }, injuryMens := some .knowing,
  weapon := { usedOrExhibited := true, capableAsUsed := true } }

/-- Theory (2): recklessly causing serious bodily injury (the lost eye). -/
def seriousTheory : Facts := {
  injury := { pain := true, protractedLossOrImpairment := true },
  injuryMens := some .reckless,
  weapon := { usedOrExhibited := true } }

#rules weaponTheory committed
#rules seriousTheory committed

#claim "Deadly-weapon theory: aggravated assault, second degree" :
  aggravatedGradeOn committed weaponTheory = .offense .second

#claim "Serious-injury theory: aggravated assault, second degree" :
  aggravatedGradeOn committed seriousTheory = .offense .second

#claim "Both theories rest on one bodily-injury assault" :
  s2201a1 weaponTheory = true ∧ s2201a1 seriousTheory = true

end Cases.C1488121
