import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-2020-ebs-solutions-v-hegar-10018417/case.md`, formalized. -/

namespace Cases.C10018417

#date "the appeal was decided" (date 2020 5 8)

/-- Tax Code § 112.108: prepayment is required, with an exception for a taxpayer
unable to pay. -/
def requiresPrepayment : Bool := true
def inabilityException : Bool := true

#claim "Prepayment with an inability-to-pay exception does not violate open courts" :
  prepaymentViolates requiresPrepayment inabilityException = false

#rejected "Section 112.108 is an unconstitutional barrier (court of appeals)" :
  prepaymentViolates requiresPrepayment inabilityException = true

end Cases.C10018417
