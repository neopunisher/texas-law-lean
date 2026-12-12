import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1985-williams-v-state-2403488/case.md`, formalized. -/

namespace Cases.C2403488

open TxLaw.Rules.PE.AssaultGrading

#date "the offense was committed (date not stated; stand-in)" (date 1977 6 1)
def committed : Day := date 1977 6 1

def onJennings : Facts :=
  { injury := { pain := true, impairment := true }, injuryMens := some .reckless,
    weapon := { usedOrExhibited := true, firearm := true } }

#rules onJennings committed

#claim "Ample evidence of aggravated assault by use of a deadly weapon (third degree)" :
  aggravatedGradeOn committed onJennings = .offense .third

end Cases.C2403488
