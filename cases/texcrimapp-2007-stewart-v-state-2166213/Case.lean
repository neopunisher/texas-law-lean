import TxLaw.Cases.Harness
import TxLaw.Rules.HS.MarihuanaGrading
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.HS.MarihuanaGrading

/-! The facts of `cases/texcrimapp-2007-stewart-v-state-2166213/case.md`, formalized. -/

namespace Cases.C2166213

#date "the decision (the date of the stop is not given; it was earlier)" (date 2007 10 31)

/-- "approximately half an ounce" seized from Lavender. -/
def seized : Weight := ⟨1, 2⟩

/-- The one "bud" handed back. Its weight is not stated; 1/8 ounce is assumed. -/
def bud : Weight := ⟨1, 8⟩

/-- What the police kept: half an ounce less the bud. -/
def kept : Weight := ⟨3, 8⟩

#rules seized false

#claim "Half an ounce is possession of two ounces or less, a Class B misdemeanor" :
  Possession.grade (Possession.sub seized) = .classB

#claim "The missing bud would not have changed the category of the offense" :
  Possession.sub kept = Possession.sub seized

#claim "Handing back one bud without pay: Class B delivery (the court's remark)" :
  Delivery.grade (Delivery.sub bud false) = .classB

end Cases.C2166213
