import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1984-ex-parte-jones-5237813/case.md`, formalized. -/

namespace Cases.C5237813

def committed : Day := date 1983 5 1
#date "the offense was committed" committed

/-- A moustache kit and a curl activator, $5 to $20; one prior theft conviction. -/
def jones : Theft.Facts := { value := 10_00, priorTheftConvictions := 1 }
/-- The same with a second prior theft conviction, which was not alleged. -/
def twoPriors : Theft.Facts := { jones with priorTheftConvictions := 2 }

#rules jones

#claim "The primary count with one prior is a Class B misdemeanor" :
  Theft.grade jones = .classB

#rejected "Judgment of conviction: a felony on one prior theft conviction" :
  (Theft.grade jones).isFelony = true

#claim "Two prior theft convictions would have made it a felony" :
  (Theft.grade twoPriors).isFelony = true

end Cases.C5237813
