import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.AssaultGrading

/-! The facts of `cases/texcrimapp-2010-teeter-v-state-2943046/case.md`, formalized. -/

namespace Cases.C2943046

#date "the offense was committed" (date 2007 2 25)
def committed : Day := date 2007 2 25

/-- Count two: a threat with a pistol against a known officer on duty, with no
perception of it to be proved. -/
def pointed : Facts := {
  threatened := true, threatMens := some .intentional, threatPerceived := false,
  weapon := { usedOrExhibited := true, firearm := true },
  victim := { roles := [.peaceOfficer], actorKnewRole := true, performingDuty := true } }

#rules pointed committed

#claim "A threat does not require that the victim knew of it" :
  s2201a2 pointed = true

#claim "The pleaded conduct is aggravated assault by use of a deadly weapon" :
  s2202a2 pointed = true ∧ aggravatedGradeOn committed pointed ≠ .noOffense

#rejected "State: without the victim's awareness there is no assault by threat" :
  simpleGradeOn committed pointed = .noOffense

end Cases.C2943046
