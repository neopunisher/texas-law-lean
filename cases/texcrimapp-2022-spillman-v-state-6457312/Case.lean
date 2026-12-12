import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.AssaultGrading

/-! The facts of `cases/texcrimapp-2022-spillman-v-state-6457312/case.md`, formalized. -/

namespace Cases.C6457312

#date "the offenses were committed" (date 2016 8 12)
def committed : Day := date 2016 8 12

/-- A police officer making a traffic stop. -/
def officer : Victim := {
  roles := [.peaceOfficer], actorKnewRole := true, performingDuty := true, dutyLawful := true }

/-- Officer Carper: pain and a torn knee ligament, recklessly caused. -/
def carper : Facts := {
  injury := { pain := true, impairment := true }, injuryMens := some .reckless,
  victim := officer }

/-- Officer Reeves: a scraped, bleeding elbow, recklessly caused. -/
def reeves : Facts := {
  injury := { impairment := true }, injuryMens := some .reckless, victim := officer }

#rules carper committed

#claim "Assault of a public servant (Carper): third-degree felony" :
  simpleGradeOn committed carper = .offense .third

#claim "Assault of a public servant (Reeves): third-degree felony" :
  simpleGradeOn committed reeves = .offense .third

-- Under today's text, § 22.01(b-2) would make the same facts second degree.
example : simpleGrade carper = .offense .second := by decide

end Cases.C6457312
