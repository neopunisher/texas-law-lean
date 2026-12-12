import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1955-lebohm-v-city-of-galveston-2428513/case.md`, formalized. -/

namespace Cases.C2428513

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the case was decided (the injury date is not given)" (date 1955 1 19)

/-- Negligent street maintenance, a proprietary function: a common-law claim. -/
def claim : ClaimSource := .commonLaw

/-- Charter § 47 withdraws all liability for street defects. -/
def abolishes : Bool := true

/-- It puts nothing in the remedy's place. -/
def substituteRemedy : Bool := false

#rules claim abolishes substituteRemedy

#claim "Charter § 47, abolishing the claim with no substitute, violates art. I § 13" :
  abrogationViolates claim abolishes substituteRemedy = some true

#rejected "Court of Civil Appeals: the charter provision is a valid, absolute defense" :
  abrogationViolates claim abolishes substituteRemedy = some false

end Cases.C2428513
