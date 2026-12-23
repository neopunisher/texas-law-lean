import TxLaw.Cases.Harness
import TxLaw.Rules.NR.OilGasProceedsTiming

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.NR.OilGasProceedsTiming

/-! *Concord Oil v. Pennzoil* (1998); see `case.md`. -/

namespace Cases.C2377751

#date "interest was decided" (date 1998 2 26)

def payment : Payment :=
  { sale := { product := .oil, firstMonthEnd := date 1990 1 31, saleMonthEnd := date 1990 1 31 },
    grounds := { titleDispute := true },
    paidOn := date 1998 2 26 }

#rules payment

#claim "The title dispute is a ground to withhold" :
  withholdingGround payment.grounds = true

#claim "No statutory interest is owed" :
  interestDays payment = 0

#rejected "Concord: interest runs although title is disputed, as Pennzoil is no innocent stakeholder" :
  0 < interestDays payment

end Cases.C2377751
