import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.AssaultGrading

/-! The facts of `cases/texcrimapp-1977-johnson-v-state-1497841/case.md`, formalized. -/

namespace Cases.C1497841

#date "the new Penal Code text compared under the savings provision" (date 1974 1 1)
def compared : Day := date 1974 1 1

/-- An assault on a searching officer with no bodily injury and no weapon. -/
def speed : Facts := {
  injuryMens := some .intentional,
  threatened := true, threatMens := some .knowing,
  contact := true, contactMens := some .intentional, knewContactOffensive := true,
  victim := { roles := [.peaceOfficer], actorKnewRole := true, performingDuty := true } }

#rules speed compared

#claim "Punishment could not be assessed under § 22.02: no bodily injury to the officer" :
  aggravatedGradeOn compared speed = .noOffense

end Cases.C1497841
