import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2005-getts-v-state-2334456/case.md`, formalized. -/

namespace Cases.C2334456

#date "the offense was committed (2002, before the May indictment; day stand-in)" (date 2002 3 1)
def committed : Day := date 2002 3 1

def p1984 : PE.DwiGrading.Prior :=
  { committed := date 1984 4 26, judgment := date 1984 4 26, released := date 1984 4 29 }
def p1997 : PE.DwiGrading.Prior := { committed := date 1997 9 11, judgment := date 1997 9 11 }

def dwi : PE.DwiGrading.Case := { offense := .dwi, priorOther := 2, record := [p1984, p1997] }

#rules dwi committed

#claim "The 1984 conviction is unavailable for enhancement" :
  PE.DwiGrading.barred2001 committed dwi.record p1984 = true

#claim "The 1997 conviction remains available" :
  PE.DwiGrading.barred2001 committed dwi.record p1997 = false

#rejected "Trial court: felony DWI on the 1984 and 1997 convictions" :
  PE.DwiGrading.gradeOn committed dwi = some .third

#disputed "Affirmed the reformation of the judgment to a Class B misdemeanor"
  "The 1997 conviction is still usable, and former § 49.09(a) makes a DWI after one conviction Class A; the Class A question was not raised or discussed" :
  PE.DwiGrading.gradeOn committed dwi = some .classB

end Cases.C2334456
