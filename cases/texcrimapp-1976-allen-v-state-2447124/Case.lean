import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.AssaultGrading

/-! The facts of `cases/texcrimapp-1976-allen-v-state-2447124/case.md`, formalized. -/

namespace Cases.C2447124

#date "the offense was committed" (date 1975 2 7)
def committed : Day := date 1975 2 7

/-- A kick to a uniformed officer's nose during an arrest: it hurt, swelled and
was sore for three or four days. -/
def kick : Facts := {
  injury := { pain := true }, injuryMens := some .intentional,
  victim := { roles := [.peaceOfficer], actorKnewRole := true, uniformOrBadge := true,
              performingDuty := true, dutyLawful := true } }

#rules kick committed

#rejected "Pain without bleeding or treatment supports no aggravated assault" :
  aggravatedGradeOn committed kick = .noOffense

#claim "Aggravated assault on a peace officer, third degree" :
  aggravatedGradeOn committed kick = .offense .third

end Cases.C2447124
