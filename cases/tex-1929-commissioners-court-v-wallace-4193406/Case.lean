import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4193406

#date "Madison County made the contract" (date 1925 8 10)
def contracted : Day := date 1925 8 10

/-- $7,500 in warrants payable only out of delinquent taxes when collected; no
tax or sinking fund provided. The money was neither current revenue of the year
nor a fund then in hand. -/
def harperContract : Obligation := { principal := 7500_00, payableOnlyFromCollections := true }

#rules harperContract contracted

#claim "No debt was created: the contract is valid without a tax or sinking fund" :
  obligationValid contracted harperContract = true

#rejected "Court of Civil Appeals: void for want of interest and sinking fund provision" :
  obligationValid contracted harperContract = false

end Cases.C4193406
