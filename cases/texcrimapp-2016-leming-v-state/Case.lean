import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2016-leming-v-state/case.md`, formalized. -/

namespace Cases.LemingVState

#date "the offense was committed" (date 2012 1 20)
def committed : Day := date 2012 1 20

/-- DWI in Longview, 20 January 2012, with two prior DWI convictions. -/
def dwi : PE.DwiGrading.Case :=
  { offense := .dwi, priorOther := 2 }

#rules dwi committed

#claim "Felony DWI, a felony of the third degree, because of two prior DWI convictions (§ 49.09(b)(2))" :
  PE.DwiGrading.gradeOn committed dwi = some .third

#claim "§ 49.09(b)(2) is the subsection met" :
  PE.DwiGrading.s4909b2On committed dwi = some true

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 49.04–49.09 as in force from 1 September 2011 (version v2011)" :
  PE.DwiGrading.versionOn committed = some .v2011

end Cases.LemingVState
