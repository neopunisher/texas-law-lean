import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2002-weaver-v-state/case.md`, formalized. -/

namespace Cases.WeaverVState

#date "the offense was committed" (date 2000 6 24)
def committed : Day := date 2000 6 24

/-- The three prior DWI convictions, for former § 49.09(e) (2000 text). The
1997 offense date is not given; the judgment date stands in for it (any date
after 24 June 1990 gives the same result). -/
def p1984 : PE.DwiGrading.Prior := { committed := date 1983 11 23, judgment := date 1984 1 17 }
def p1990 : PE.DwiGrading.Prior := { committed := date 1990 5 2, judgment := date 1990 8 10 }
def p1997 : PE.DwiGrading.Prior := { committed := date 1997 2 17, judgment := date 1997 2 17 }

/-- DWI on 24 June 2000; prior DWI convictions of 17 January 1984,
10 August 1990 and 17 February 1997. -/
def dwi : PE.DwiGrading.Case :=
  { offense := .dwi, priorOther := 3, record := [p1984, p1990, p1997] }

/-- Only the two convictions alleged in the indictment (1984, 1990); the 1997
conviction, proved to the judge, is in the record as the intervening one. -/
def dwiAsIndicted : PE.DwiGrading.Case :=
  { offense := .dwi, priorOther := 2,
    record := [p1984, p1990, { p1997 with alleged := false }] }

#rules dwi committed

#claim "Felony DWI (third degree): conviction reinstated" :
  PE.DwiGrading.gradeOn committed dwi = some .third

#claim "Felony DWI on the two priors alleged in the indictment" :
  PE.DwiGrading.gradeOn committed dwiAsIndicted = some .third

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 49.04–49.09 as in force from 1 January 2000 (version v2000)" :
  PE.DwiGrading.versionOn committed = some .v2000

end Cases.WeaverVState
