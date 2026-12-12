import TxLaw.Cases.Harness
import TxLaw.Rules.FI.UsuryCeilings
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2025-american-pearl-v-nps/case.md`, formalized. -/

namespace Cases.AmericanPearlVNps

#date "the loan was made (8 May 2019)" (date 2019 5 8)

/-- A $375,100.85 loan from NPS to Pearl, a business, for business purposes. -/
def credit : FI.UsuryCeilings.Credit := { business := true, cardNoMerchantDiscount := false }

def loan : FI.UsuryCeilings.Agreement := { written := true, credit := credit }

/-- The 26-week Treasury bill auction rate for May 2019, taken as about 2.35
percent (not from a fetched source). Any figure below 9 percent gives the same
result: the computed rate (twice it) is under 18 percent. -/
def auction : FI.UsuryCeilings.Hbp := 2_3500

#rules credit auction

#disputed "For purposes of this dispute, the maximum lawful interest rate is 28% per year (§ 303.009(c))"
    "§ 303.009(c) is a limit on the computed ceilings, not a ceiling; with a computed rate near 4.75 percent, (a) gives 18 percent. The rate was not contested before the opinion, and a later motion for rehearing about it was dismissed." :
  FI.UsuryCeilings.weeklyCeiling credit auction = 28_00

#claim "What the text gives: the weekly ceiling for this May 2019 business loan was 18% (§ 303.009(a))" :
  FI.UsuryCeilings.weeklyCeiling credit auction = 18_00

end Cases.AmericanPearlVNps
