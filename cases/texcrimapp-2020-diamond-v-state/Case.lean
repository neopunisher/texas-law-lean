import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2020-diamond-v-state/case.md`, formalized. -/

namespace Cases.DiamondVState

-- Offense date not stated; § 49.04(d) applied, so on or after 1 September 2011.
#date "the offense was committed (earliest possible: § 49.04(d) took effect)" (date 2011 9 1)
def committed : Day := date 2011 9 1

/-- DWI, blood analysis 0.193; the jury found 0.15 or more. No priors mentioned. -/
def dwi : PE.DwiGrading.Case :=
  { offense := .dwi, analysisResult := 193 }

#rules dwi committed

#claim "Class A misdemeanor DWI (§ 49.04(d), 0.15 or more)" :
  PE.DwiGrading.gradeOn committed dwi = some .classA

#claim "§ 49.04(d) is met" :
  PE.DwiGrading.s4904dOn committed dwi = some true

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 49.04–49.09 as in force from 1 September 2011 (version v2011)" :
  PE.DwiGrading.versionOn committed = some .v2011

end Cases.DiamondVState
