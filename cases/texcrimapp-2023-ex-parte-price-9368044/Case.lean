import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2023-ex-parte-price-9368044/case.md`, formalized. -/

namespace Cases.C9368044

#date "the offense was committed" (date 2018 8 22)
def committed : Day := date 2018 8 22

def p1990 : PE.DwiGrading.Prior := { committed := date 1990 11 2, judgment := date 1990 11 2 }
def p2017 : PE.DwiGrading.Prior := { committed := date 2017 1 26, judgment := date 2017 1 26 }

/-- DWI on 22 August 2018 with intoxication convictions dated 1990 and 2017. -/
def dwi : PE.DwiGrading.Case := { offense := .dwi, priorOther := 2, record := [p1990, p2017] }

#rules dwi committed

#claim "DWI third or more is a third degree felony" :
  PE.DwiGrading.gradeOn committed dwi = some .third

#claim "It carries at most 10 years, so the 18-year sentence exceeds the offense's range" :
  (PE.DwiGrading.gradeOn committed dwi).map maxConfinement = some (.years 10)

end Cases.C9368044
