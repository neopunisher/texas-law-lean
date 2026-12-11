import TxLaw.Cases.Harness
import TxLaw.Rules.FI.UsuryCeilings
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2025-american-pearl-v-nps/case.md`, formalized. -/

namespace Cases.AmericanPearlVNps

#date "the loan was made (May 2019)" (date 2019 5 1)

/-- A $375,100.85 loan from NPS to Pearl, a business, for business purposes. -/
def credit : FI.UsuryCeilings.Credit := { business := true, cardNoMerchantDiscount := false }

def loan : FI.UsuryCeilings.Agreement := { written := true, credit := credit }

/-- The 26-week Treasury bill auction rate for May 2019, about 2.35 percent
(public data, not in the opinion). Any figure below 9 percent gives the same
result: the computed rate (twice it) is under 18 percent. -/
def auction : FI.UsuryCeilings.Hbp := 2_3500

#rules credit auction

#claim "For purposes of this dispute, the maximum lawful interest rate is 28% per year (§ 303.009(c))" :
  FI.UsuryCeilings.weeklyCeiling credit auction = 28_00

end Cases.AmericanPearlVNps
