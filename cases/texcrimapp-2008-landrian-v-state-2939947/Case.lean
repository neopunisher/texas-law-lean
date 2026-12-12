import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.AssaultGrading

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2939947

#date "the offense was committed" (date 2003 12 19)
def committed : Day := date 2003 12 19

/-- One charged theory: recklessly causing serious bodily injury (the loss of
the left eye) by throwing a bottle. No weapon finding is used. -/
def reckless : Facts :=
  { injury := { pain := true, impairment := true, protractedLossOrImpairment := true },
    injuryMens := some .reckless }

/-- The other: knowingly causing bodily injury while using the bottle, found by
the jury to be a deadly weapon. Serious bodily injury is not used. -/
def knowingWithBottle : Facts :=
  { injury := { pain := true, impairment := true },
    injuryMens := some .knowing,
    weapon := { usedOrExhibited := true, capableAsUsed := true } }

/-- Bodily injury with neither aggravating factor. -/
def bare : Facts := { injury := { pain := true }, injuryMens := some .reckless }

#rules reckless committed

#claim "Recklessly causing serious bodily injury: aggravated assault, second degree" :
  aggravatedGradeOn committed reckless = .offense .second

#claim "Causing bodily injury using the bottle as a deadly weapon: aggravated assault, second degree" :
  aggravatedGradeOn committed knowingWithBottle = .offense .second

#claim "The mental states are equivalent for the bodily injury: reckless also suffices with the bottle" :
  aggravatedGradeOn committed { knowingWithBottle with injuryMens := some .reckless }
    = .offense .second

#claim "Bodily injury assault without an aggravating factor is Class A" :
  simpleGradeOn committed bare = .offense .classA

#claim "and is no aggravated assault" :
  aggravatedGradeOn committed bare = .noOffense

end Cases.C2939947
