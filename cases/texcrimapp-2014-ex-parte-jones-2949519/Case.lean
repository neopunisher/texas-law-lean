import TxLaw.Cases.Harness
import TxLaw.Rules.PE.EvadingArrest
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.EvadingArrest

/-! Ex parte Jones (Tex. Crim. App. 2014). See case.md. -/

namespace Cases.C2949519

#date "the offense was committed (date not stated; after the 2011 amendment)" (date 2011 9 1)

def conduct : Conduct := {}

/-- A first flight in a motor vehicle. -/
def flight : Facts := { usedVehicle := true }

#rules flight conduct

#claim "Under S.B. 1416 the first vehicle flight is a third degree felony" :
  grade conduct .v2 flight = some .third

#claim "Taking the higher of the two printed subsections (b) also gives third degree" :
  harmonized flight = .third

#rejected "Appellant: the amendment is void and the offense is only a state jail felony" :
  harmonized flight = .stateJail

end Cases.C2949519
