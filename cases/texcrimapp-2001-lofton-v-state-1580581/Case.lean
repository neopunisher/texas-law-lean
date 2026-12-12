import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.AssaultGrading

/-! The facts of `cases/texcrimapp-2001-lofton-v-state-1580581/case.md`, formalized. -/

namespace Cases.C1580581

#date "the offense was committed" (date 1997 6 23)
def committed : Day := date 1997 6 23

/-- Two blows to a uniformed officer's face during an arrest: pain and a cut. -/
def munoz : Facts := {
  injury := { pain := true, impairment := true }, injuryMens := some .reckless,
  victim := { roles := [.peaceOfficer], uniformOrBadge := true, actorKnewRole := true,
              performingDuty := true } }

#rules munoz committed

#claim "Assault on a public servant, third degree, on recklessness at least" :
  simpleGradeOn committed munoz = .offense .third

end Cases.C1580581
