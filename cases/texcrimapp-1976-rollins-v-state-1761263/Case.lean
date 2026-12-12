import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-rollins-v-state-1761263/case.md`, formalized. -/

namespace Cases.C1761263

open PE.AssaultGrading

def committed : Day := date 1975 1 1
#date "the offense was committed (not in the opinion; 1974 code)" committed

/-- A blow with a handgun to Miller's shoulder, which broke it. -/
def miller : Facts :=
  { injury := { pain := true }, injuryMens := some .intentional,
    weapon := { usedOrExhibited := true, firearm := true } }

#rules miller committed

#claim "Evidence sufficient: aggravated assault (third degree) by striking with a handgun" :
  aggravatedGradeOn committed miller = .offense .third

end Cases.C1761263
