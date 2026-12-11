import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2021-harrell-v-state/case.md`, formalized. -/

namespace Cases.HarrellVState

-- "In March 2017"; the day is not given.
#date "the offense was committed (March 2017; first of the month used)" (date 2017 3 1)
def committed : Day := date 2017 3 1

/-- DWI with one prior DWI conviction alleged; BAC "over .09" three hours later. -/
def dwi : PE.DwiGrading.Case :=
  { offense := .dwi, priorOther := 1, analysisResult := 90 }

#rules dwi committed

#claim "Class A misdemeanor DWI: one prior DWI conviction (§ 49.09(a))" :
  PE.DwiGrading.gradeOn committed dwi = some .classA

#claim "§ 49.09(a) is met" :
  PE.DwiGrading.s4909aOn committed dwi = some true

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 49.04–49.09 as in force from 1 September 2011 (version v2011)" :
  PE.DwiGrading.versionOn committed = some .v2011

end Cases.HarrellVState
