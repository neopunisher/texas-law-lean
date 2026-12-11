import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2021-maciel-v-state/case.md`, formalized. -/

namespace Cases.MacielVState

#date "the offense was committed" (date 2016 1 31)
def committed : Day := date 2016 1 31

/-- DWI, analysis 0.15 or more (exact figure not given; the threshold is used). -/
def dwi : PE.DwiGrading.Case :=
  { offense := .dwi, analysisResult := 150 }

#rules dwi committed

#claim "DWI with an alcohol concentration of 0.15 or more, a Class A misdemeanor (§ 49.04(d))" :
  PE.DwiGrading.gradeOn committed dwi = some .classA

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 49.04–49.09 as in force from 1 September 2011 (version v2011)" :
  PE.DwiGrading.versionOn committed = some .v2011

end Cases.MacielVState
