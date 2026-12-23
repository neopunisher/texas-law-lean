import TxLaw.Cases.Harness
import TxLaw.Rules.FI.JudgmentInterest
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.FI.JudgmentInterest

/-! The facts of `cases/tex-2015-hooks-v-samson-lone-star-2831451/case.md`, formalized. -/

namespace Cases.C2831451

#date "the trial court's final judgment was rendered" (date 2008 12 1)

/-- Past due royalties under leases providing a late charge at "the maximum rate
allowed by law" (10_000 stands for "as much as the law allows"). -/
def royalties : Judgment :=
  { basis := .contract 10_000, award := 0, rendered := date 2008 12 1, satisfied := date 2008 12 1 }

/-- Every other recovery: no lease provision for interest. The 4.00% prime rate
of November 2008 is not stated in the opinion. -/
def otherRecoveries : Judgment :=
  { basis := .other 400, award := 0, rendered := date 2008 12 1, satisfied := date 2008 12 1 }

#rules royalties
#rules otherRecoveries

#claim "Past due royalties bear 18% postjudgment interest" :
  rate royalties = 1800

#claim "Other recoveries bear the statutory rate of 5%" :
  rate otherRecoveries = 500

#rejected "18% on the other recoveries too (the trial court)" :
  rate otherRecoveries = 1800

#rejected "5% on the past due royalties too (the court of appeals)" :
  rate royalties = 500

end Cases.C2831451
