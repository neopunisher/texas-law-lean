import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
open TxLaw.Rules TxLaw.Cases

/-! Nitcholas v. State (Tex. Crim. App. 1975). See case.md. -/

namespace Cases.C2407693

#date "the offense was committed" (date 1974 3 9)
def committed : Day := date 1974 3 9

/-- The air-conditioning unit. -/
def unit : Theft.Facts := { value := 586_00 }

#rules unit committed

#claim "Theft of property worth over $200 and under $10,000 is a third degree felony (dated rule)" :
  Theft.gradeOn committed unit = some .third

#claim "The same under today's text (undated rule)" :
  Theft.grade unit = .third

end Cases.C2407693
