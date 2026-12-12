import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1999-gibson-v-state-2463936/case.md`, formalized. -/

namespace Cases.C2463936

#date "the offense was committed (day not given; stand-in, before the January 1996 indictment)" (date 1995 12 1)
def committed : Day := date 1995 12 1

/-- DWI with two involuntary manslaughter convictions from one crash. -/
def dwi : PE.DwiGrading.Case := { offense := .dwi, priorOther := 2 }

#rules dwi committed

#claim "Two convictions from one act are two: third degree felony DWI" :
  PE.DwiGrading.gradeIn .v2000 committed dwi = .third

#claim "Ten years is the maximum confinement for that grade" :
  maxConfinement (PE.DwiGrading.gradeIn .v2000 committed dwi) = .years 10

end Cases.C2463936
