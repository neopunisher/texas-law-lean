import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2021-do-v-state-5287197/case.md`, formalized. -/

namespace Cases.C5287197

#date "the offense was committed (day not in the opinion; stand-in)" (date 2017 1 1)
def committed : Day := date 2017 1 1

/-- A first DWI with breath results of 0.194 and 0.205. -/
def dwi : PE.DwiGrading.Case := { offense := .dwi, analysisResult := 194 }

#rules dwi committed

#claim "Class A misdemeanor DWI on the breath result (judgment of the court of appeals reversed)" :
  PE.DwiGrading.gradeOn committed dwi = some .classA

#claim "The one-year jail sentence is the maximum for that grade" :
  (PE.DwiGrading.gradeOn committed dwi).map maxConfinement = some (.years 1)

#rejected "Court of appeals: a Class B misdemeanor" :
  PE.DwiGrading.gradeOn committed dwi = some .classB

end Cases.C5287197
