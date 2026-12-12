import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1975-carvajal-v-state-1780914/case.md`, formalized. -/

namespace Cases.C1780914

open PE.AssaultGrading

def committed : Day := date 1974 1 6
#date "the offense was committed (about 6 January 1974)" committed

/-- A loaded, uncocked pistol pointed at a police officer. No injury. -/
def assault : Facts :=
  { threatened := true, threatMens := some .intentional, threatPerceived := true,
    weapon := { usedOrExhibited := true, firearm := true },
    victim := { roles := [.peaceOfficer], actorKnewRole := true, performingDuty := true } }

#rules assault committed

#claim "Affirmed: aggravated assault with a deadly weapon, third degree (former § 22.02(a)(3)), though the pistol was not cocked" :
  aggravatedGradeOn committed assault = .offense .third

end Cases.C1780914
