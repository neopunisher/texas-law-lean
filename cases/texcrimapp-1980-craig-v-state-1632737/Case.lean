import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1980-craig-v-state-1632737/case.md`, formalized. -/

namespace Cases.C1632737

open TxLaw.Rules.PE.AssaultGrading

#date "the offense was committed" (date 1975 5 26)
def committed : Day := date 1975 5 26

/-- Officer Dove, uniformed, taking appellant into the jail, kicked in the groin. -/
def onDove : Facts :=
  { injury := { pain := true, impairment := true }, injuryMens := some .intentional,
    victim := { roles := [.peaceOfficer], actorKnewRole := true, uniformOrBadge := true,
                performingDuty := true, dutyLawful := true } }

#rules onDove committed

#claim "Aggravated assault on a peace officer, third degree (conviction affirmed)" :
  aggravatedGradeOn committed onDove = .offense .third

#claim "It falls under the peace officer clause of § 22.02(a)(2)" :
  s2202a2_1974 onDove = true ∧ s2202a1 onDove = false ∧ s2202a2 onDove = false

end Cases.C1632737
