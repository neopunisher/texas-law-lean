import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1983-burkholder-v-state-1676857/case.md`, formalized. -/

namespace Cases.C1676857

open TxLaw.Rules.PE.AssaultGrading

#date "the offense was committed" (date 1978 3 31)

/-- A pistol drawn and fired during an argument; nobody hurt. -/
def shot : Facts :=
  { threatened := true, threatMens := some .intentional,
    weapon := { usedOrExhibited := true, firearm := true } }

#rules shot

#rejected "Class A misdemeanor assault with no bodily injury (trial court)" :
  simpleGrade shot = .offense .classA

end Cases.C1676857
