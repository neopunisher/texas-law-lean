import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1496678

#date "the applicant was arrested" (date 1985 6 13)

/-- C.C.P. art. 32A.02, enforced by art. 28.061. -/
def speedyTrialAct : Measure := .statutoryDeadlineForStateReadiness

#rules speedyTrialAct

#claim "The Speedy Trial Act violates art. II § 1, so no relief under art. 28.061" :
  measureViolates speedyTrialAct = true

#rejected "Court of appeals: the Act is valid and the indictments must be dismissed" :
  measureViolates speedyTrialAct = false

end Cases.C1496678
