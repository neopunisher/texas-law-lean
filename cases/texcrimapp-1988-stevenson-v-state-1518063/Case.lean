import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1518063

#date "the court decided the petition" (date 1988 5 25)

/-- Art. 32A.02: dismissal unless the State is ready by a set day. -/
def speedyTrialAct : Measure := .statutoryDeadlineForStateReadiness

#rules speedyTrialAct

#claim "The Speedy Trial Act violates art. II § 1" : measureViolates speedyTrialAct = true

#rejected "Court of appeals: the prosecution is dismissed under a valid art. 32A.02" :
  measureViolates speedyTrialAct = false

end Cases.C1518063
