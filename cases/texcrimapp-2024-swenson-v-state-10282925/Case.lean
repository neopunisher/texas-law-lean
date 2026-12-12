import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties

/-! The facts of `cases/texcrimapp-2024-swenson-v-state-10282925/case.md`, formalized. -/

namespace Cases.C10282925

#date "the offense was committed" (date 2020 4 11)
def committed : Day := date 2020 4 11

/-- Hunted a particular officer with loaded firearms in reach. -/
def hunt : Attempt :=
  { intended := .first, aggravated := some .capital, capitalOfPeaceOfficer := true,
    mind := { consciousObjective := true }, step := .huntedTargetWithLoadedGun }

#rules hunt committed

#claim "Attempted capital murder (first degree felony): conviction stands" :
  attemptGradeOn committed hunt = some .first

#rejected "Court of appeals: mere preparation, acquittal" :
  attemptGradeOn committed hunt = none

end Cases.C10282925
