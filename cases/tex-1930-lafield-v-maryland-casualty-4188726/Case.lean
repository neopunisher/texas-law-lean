import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4188726

#date "the writ of error was taken to the Court of Civil Appeals" (date 1929 6 1)
def appealed : Day := date 1929 6 1

/-- A district court judgment in a suit to set aside a compensation award. -/
def compensationAppeal : Appeal :=
  { kind := .civil, trialCourtsHaveJurisdiction := true, restrictedByLaw := false }

#rules compensationAppeal appealed

#claim "The Court of Civil Appeals had jurisdiction of the writ of error" :
  coaHasJurisdiction appealed compensationAppeal = some true

#rejected "Family: no appeal lies from the district court in a compensation case" :
  coaHasJurisdiction appealed compensationAppeal = some false

end Cases.C4188726
