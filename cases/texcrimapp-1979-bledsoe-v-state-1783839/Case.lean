import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties

/-! The facts of `cases/texcrimapp-1979-bledsoe-v-state-1783839/case.md`, formalized. -/

namespace Cases.C1783839

#date "the offense was committed" (date 1976 7 10)
def committed : Day := date 1976 7 10

/-- Stood by the car with a screwdriver and hanger near; nothing touched. -/
def carBurglary : Attempt :=
  { intended := .third, mind := { consciousObjective := true },
    step := .byCarWithToolsNothingTouched }

#rules carBurglary committed

#claim "No act beyond preparation: acquittal" :
  attemptGradeOn committed carBurglary = none

#rejected "Jury's conviction of attempted burglary of a vehicle" :
  (attemptGradeOn committed carBurglary).isSome = true

end Cases.C1783839
