import TxLaw.Cases.Harness
import TxLaw.Rules.CN.TaxSaleRedemption
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.TaxSaleRedemption

/-! The facts of `case.md`, formalized. -/

namespace Cases.C10603731

#date "the constable's deed was recorded" (date 2007 2 9)

/-- The constable's deed to Thompson, recorded 9 February 2007. -/
def recorded : TxLaw.Rules.CN.TaxSaleRedemption.Date := ⟨2007, 2, 9⟩

/-- The lease from Thompson's husband, dated 3 August 2009: the only dated
evidence of notice the court discusses. -/
def lease : TxLaw.Rules.CN.TaxSaleRedemption.Date := ⟨2009, 8, 3⟩

#rules recorded lease

#claim "3 August 2009 is outside the two-year period that began to run on 9 February 2007" :
  aTimely recorded lease = false

end Cases.C10603731
