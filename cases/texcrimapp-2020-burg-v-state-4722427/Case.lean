import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2020-burg-v-state-4722427/case.md`, formalized. -/

namespace Cases.C4722427

-- A stand-in: the opinion gives no offense date (see case.md).
#date "the offense was committed" (date 2014 1 1)
def committed : Day := date 2014 1 1

/-- A first DWI; the blood drawn under the warrant showed 0.212. -/
def dwi : PE.DwiGrading.Case := { offense := .dwi, analysisResult := 212 }

#rules dwi committed

#claim "DWI with an analysis of 0.212 is a Class A misdemeanor (§ 49.04(d))" :
  PE.DwiGrading.gradeOn committed dwi = some .classA

#claim "One year in jail (suspended) is within the range for the grade" :
  (PE.DwiGrading.gradeOn committed dwi).map maxConfinement = some (.years 1)

#claim "The $1,500 fine is within the range for the grade" :
  (PE.DwiGrading.gradeOn committed dwi).map (fun g => decide (1500 ≤ maxFine g)) = some true

end Cases.C4722427
