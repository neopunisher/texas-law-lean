import TxLaw.Cases.Harness
import TxLaw.Rules.HS.MarihuanaGrading
open TxLaw.Rules TxLaw.Cases

/-! Enriquez v. State, 21 S.W.3d 277 (Tex. Crim. App. 2000). See case.md. -/

namespace Cases.EnriquezVState

#date "the offense was committed (not stated; before the 1999 appeal)" (date 1997 1 1)

/-- 105 bundles, each weighing "between 3.6 and 8.5 pounds": at least
105 × 3.6 = 378 pounds = 6,048 ounces. A lower bound; the total is not stated. -/
def total : HS.MarihuanaGrading.Weight := ⟨6_048, 1⟩
/-- The one bundle the court of appeals relied on: 7.44 pounds = 119.04 ounces. -/
def oneBundle : HS.MarihuanaGrading.Weight := ⟨11_904, 100⟩
/-- Remuneration is not stated; above one-fourth ounce it does not matter. -/
def paid : Bool := true

#rules total paid
#rules oneBundle paid

#claim "Convicted of delivering between 50 and 2,000 pounds (§ 481.120(b)(5))" :
  HS.MarihuanaGrading.Delivery.sub total paid = .b5

#claim "The lesser offense on the one 7.44-pound bundle is § 481.120(b)(4) (5 to 50 pounds)" :
  HS.MarihuanaGrading.Delivery.sub oneBundle paid = .b4

end Cases.EnriquezVState
