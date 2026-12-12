import TxLaw.Cases.Harness
import TxLaw.Rules.PE.EvadingArrest
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.EvadingArrest

/-! Ex parte Carner (Tex. Crim. App. 2012). See case.md. -/

namespace Cases.C2540227

#date "the offense was committed" (date 2010 2 14)

def conduct : Conduct := {}

/-- A flight with no vehicle mentioned, by an actor with an evading conviction of
5 November 2008. -/
def flight : Facts := { priorConviction := true }

#rules flight conduct

#claim "State jail felony on the prior conviction (first printed (b))" :
  grade conduct .v1 flight = some .stateJail

#claim "State jail felony on the prior conviction (second printed (b))" :
  grade conduct .v2 flight = some .stateJail

end Cases.C2540227
