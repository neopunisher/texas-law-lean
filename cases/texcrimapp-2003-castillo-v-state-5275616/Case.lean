import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2003-castillo-v-state-5275616/case.md`, formalized. -/

namespace Cases.C5275616

#date "the offense was committed (1999; day stand-in)" (date 1999 6 1)
def committed : Day := date 1999 6 1

def p1987 : PE.DwiGrading.Prior := { committed := date 1987 6 1, judgment := date 1987 12 1 }
def p1988 : PE.DwiGrading.Prior := { committed := date 1988 6 1, judgment := date 1988 12 1 }
/-- The intervening conviction, proved to the judge and not alleged. -/
def p1996 : PE.DwiGrading.Prior :=
  { committed := date 1996 6 1, judgment := date 1996 12 1, alleged := false }

def dwi : PE.DwiGrading.Case := { offense := .dwi, priorOther := 2, record := [p1987, p1988, p1996] }

#rules dwi committed

#claim "Felony DWI: the intervening 1996 conviction lets the remote priors be used" :
  PE.DwiGrading.gradeIn .v2000 committed dwi = .third

#rejected "Court of appeals: the judgment must be reformed to Class B DWI" :
  PE.DwiGrading.gradeIn .v2000 committed dwi = .classB

end Cases.C5275616
