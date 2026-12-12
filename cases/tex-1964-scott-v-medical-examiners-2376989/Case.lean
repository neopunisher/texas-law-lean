import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2376989

#date "the Board revoked the license and the appeal was taken" (date 1962 8 18)

/-- Art. 4506: trial de novo, to a jury, of the Board's revocation order. -/
def appealProvision : Measure := .deNovoReviewOfAgencyDecision (policyMaking := false)

#rules appealProvision

#claim "The trial de novo requirement of art. 4506 does not violate art. II § 1" :
  measureViolates appealProvision = false

#rejected "Court of civil appeals: the appeal provision violates art. II § 1" :
  measureViolates appealProvision = true

end Cases.C2376989
