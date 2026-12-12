import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1986-lecroy-v-hanlon-2432899/case.md`, formalized. -/

namespace Cases.C2432899

#date "the petition was tendered" (date 1985 9 5)

/-- The part of the district court filing fee sent to state general revenue. -/
def toGeneralRevenue : Cents := 40_00

#claim "The fee allocation to general revenue violates open courts" :
  filingFeeViolates toGeneralRevenue = true

end Cases.C2432899
