import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2006-ex-parte-sparks/case.md`, formalized. -/

namespace Cases.ExParteSparks

#date "the offense was committed" (date 2003 5 3)
def committed : Day := date 2003 5 3

/-- The two alleged priors, for former § 49.09(e) (2001 text). Neither the 1979
offense date nor the end of its sentence is given; the judgment date stands in
for both (any discharge before 3 May 1993 gives the same result; the court took
the conviction as unusable). -/
def p1979 : PE.DwiGrading.Prior := { committed := date 1979 8 17, judgment := date 1979 8 17 }
def p1997 : PE.DwiGrading.Prior := { committed := date 1997 6 24, judgment := date 1997 6 24 }

/-- DWI on 3 May 2003 with both alleged priors (1979 and 1997) counted, as the
current text (no § 49.09(e)) would count them. -/
def dwi : PE.DwiGrading.Case :=
  { offense := .dwi, priorOther := 2, record := [p1979, p1997] }

/-- The same with only the 1997 prior, the one former § 49.09(e) let the State
use. -/
def dwiUsablePriors : PE.DwiGrading.Case :=
  { offense := .dwi, priorOther := 1 }

#rules dwi committed

#claim "Not a felony: the 2003 offense 'could have been no more than a Class A misdemeanor'" :
  PE.DwiGrading.gradeOn committed dwi = some .classA

#claim "Class A misdemeanor on the one usable prior (§ 49.09(a))" :
  PE.DwiGrading.gradeOn committed dwiUsablePriors = some .classA

#rejected "As indicted and pleaded (set aside): felony of the third degree" :
  PE.DwiGrading.gradeOn committed dwi = some .third

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 49.04–49.09 as in force from 1 September 2001 (version v2001)" :
  PE.DwiGrading.versionOn committed = some .v2001

-- The same record on either side of H.B. 51 (eff. 1 Sept 2005), which repealed former
-- § 49.09(e): after it the 1979 prior counts, and the offense is a felony.
#claim "The same record: Class A on 31 August 2005, third degree from 1 September 2005 (H.B. 51 repealed (e))" :
  PE.DwiGrading.gradeOn (date 2005 8 31) dwi = some Grade.classA ∧
  PE.DwiGrading.gradeOn (date 2005 9 1) dwi = some Grade.third

end Cases.ExParteSparks
