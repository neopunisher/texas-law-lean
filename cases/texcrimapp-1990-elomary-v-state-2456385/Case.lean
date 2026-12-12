import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CriminalMischief
open TxLaw.Rules TxLaw.Cases

/-! Elomary v. State (Tex. Crim. App. 1990). See case.md. -/

namespace Cases.C2456385

#date "the offense was committed" (date 1988 1 17)

/-- The Jaguar's quarter panel, repair estimate $518.40. -/
def car : PE.CriminalMischief.Facts := { loss := 518_40, act := .damaged }

#rules car

#claim "Damaging the car, a loss of over $200 and under $750, is a Class A misdemeanor" :
  PE.CriminalMischief.gradeLiteral car = .classA

end Cases.C2456385
