import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1996-dowthitt-v-state-1777832/case.md`, formalized. -/

namespace Cases.C1777832

#date "the offense was committed (13 June 1990)" (date 1990 6 13)

def delton : Witness := { affirmativeAct := true, sharedIntent := true }

def other : List Item :=
  [.presentNearScene, .withAccompliceNearOffense, .physicalTrace, .ownAdmission,
   .suspiciousConduct]

#rules delton other

#claim "Delton's testimony needs corroboration" : corroborationRequired delton = true

#claim "Delton was sufficiently corroborated" : maySustainConviction delton other = true

#date "the statements were made (20-21 June 1990)" (date 1990 6 20)
def made : Day := date 1990 6 20

/-- At the station, before he admitted anything. -/
def before : Custody := { atPoliceStation := true }

/-- After he said he was there during the murders. -/
def after : Custody :=
  { atPoliceStation := true, probableCauseManifested := true, otherRestraintSigns := true }

/-- The videotaped questioning after about 1 a.m. -/
def videotaped : Statement :=
  { custody := after, warnings := Warnings.full, answeredAfterWarnings := true,
    recording := some {}, offenseSection := "19.03", inPlaceOfDetention := true }

/-- The third written statement, signed about 3:55 a.m. -/
def thirdWritten : Statement :=
  { videotaped with medium := .written, recording := none }

/-- The statements taken after a warrantless arrest that art. 14.04 did not allow. -/
def afterArrest : Evidence := { act := .arrest, followsLawfulAdmission := true }

#rules videotaped made

#rules afterArrest made

#claim "No custody before the admission" : inCustody before = false

#claim "Custody began with the admission of presence" : inCustody after = true

#claim "The videotaped oral statements satisfy art. 38.22" : statutoryBars made videotaped = []

#claim "The third written statement satisfies art. 38.22" : statutoryBars made thirdWritten = []

#claim "Illegal arrest, but the taint was attenuated: the statements are not excluded" :
  excludedOn made afterArrest = false

end Cases.C1777832
