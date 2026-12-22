import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/invented-dwi-grading/case.md`, formalized.
An invented example, not a decided case. -/

namespace Cases.InventedDwiGrading

#date "the offenses are committed (invented)" (date 2026 3 1)

def ana : PE.DwiGrading.Case := { offense := .dwi, analysisResult := 170 }
def ben : PE.DwiGrading.Case := { offense := .dwi, priorOther := 2 }
def cy : PE.DwiGrading.Case := { offense := .dwi, openContainer := true }
def dee : PE.DwiGrading.Case :=
  { offense := .dwi, inSchoolCrossingZone := true, reducedLimitApplies := true }
def eli : PE.DwiGrading.Case := { offense := .dwiChild }
def fay : PE.DwiGrading.Case :=
  { offense := .assault, victimPeaceOfficerOrJudge := true, victimOnDuty := true }
def gus : PE.DwiGrading.Case := { offense := .manslaughter, deaths := 2 }
def plain : PE.DwiGrading.Case := { offense := .dwi }

#rules ana ben cy dee eli fay gus plain

#claim "Ana: 0.17 on the analysis makes it a Class A misdemeanor" :
  PE.DwiGrading.grade ana = Grade.classA

#claim "Ben: two prior convictions make it a third degree felony" :
  PE.DwiGrading.grade ben = Grade.third

#claim "Cy: an open container makes it a Class B misdemeanor" :
  PE.DwiGrading.grade cy = Grade.classB

#claim "Cy: with a minimum term of six days" :
  PE.DwiGrading.statedMinHours cy Grade.classB = 6 * 24

#claim "Dee: a school crossing zone makes it a state jail felony" :
  PE.DwiGrading.grade dee = Grade.stateJail

#claim "Eli: a child passenger makes it a state jail felony" :
  PE.DwiGrading.grade eli = Grade.stateJail

#claim "Fay: intoxication assault on an on-duty peace officer is a first degree felony" :
  PE.DwiGrading.grade fay = Grade.first

#claim "Gus: two deaths in one transaction make intoxication manslaughter a first degree felony" :
  PE.DwiGrading.grade gus = Grade.first

#claim "A plain first DWI is a Class B misdemeanor" :
  PE.DwiGrading.grade plain = Grade.classB

#claim "with a minimum of 72 hours" :
  PE.DwiGrading.statedMinHours plain Grade.classB = 72

end Cases.InventedDwiGrading
