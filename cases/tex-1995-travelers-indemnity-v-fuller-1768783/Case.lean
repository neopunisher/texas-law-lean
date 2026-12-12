import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1995-travelers-indemnity-v-fuller-1768783/case.md`, formalized. -/

namespace Cases.C1768783

#date "the appeal was decided" (date 1995 2 16)

/-- The daughter's claim for wrongful death, created by statute. -/
def source : ClaimSource := .statute

#rules source true false

#claim "The carrier's immunity does not violate open courts as to a wrongful death claim" :
  abrogationViolates source true false = some false

end Cases.C1768783
