import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1996-medina-v-herrera-1686964/case.md`, formalized. -/

namespace Cases.C1686964

#date "suit was filed" (date 1993 10 28)

/-- An intentional tort claim against the employer that no statute takes away. -/
def source : ClaimSource := .commonLaw

-- `#rules` leaves `restrictedByLaw` at its default, `true`.
#rules source false false

#claim "Open courts is not violated: no statute abrogates the intentional tort claim" :
  abrogationViolates source false false (restrictedByLaw := false) = some false

end Cases.C1686964
