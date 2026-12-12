import TxLaw.Cases.Harness
import TxLaw.Rules.IN.ResidentialPropertyClaimAttorneyFees
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.IN.ResidentialPropertyClaimAttorneyFees

/-! The facts of `case.md`, formalized. -/

namespace Cases.C9474209

#date "suit was filed" (date 2020 6 18)

/-- Counsel's statement that Safeco owed $29,500 more, used as the notice. The
day is a placeholder before suit. -/
def notice : Notice := { day := day 2020 1 1, amountOwed := 29_500_00 }

/-- After full payment of the appraisal amount plus interest, nothing is left
to award on the policy claim. Fee figures are placeholders. -/
def suit : Action :=
  { filingDay := day 2020 6 18, notice := some notice, judgment := 0,
    feesToPlea := 10_000_00, otherLaw := 10_000_00 }

#rules suit

#claim "§ 542A.007(c) bars fees: the (a)(3)(A) ratio is below 0.2" :
  S007.c suit.judgment (demand suit) = true

#claim "No attorney's fees may be awarded" :
  award suit = 0

end Cases.C9474209
