import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/texapp-2015-in-re-j-s-4283484/case.md`, formalized. -/

namespace Cases.C4283484

#date "the petition was filed" (date 2014 4 2)
def filed : Day := date 2014 4 2
/-- The trial began 17 February 2015; stand-in for the order. -/
def ordered : Day := date 2015 2 17

def dates : SuitDates := { filed := filed, ordered := ordered }

/-- C.S.: did nothing about the handling of B.A., lived with daily drug use
around him, stayed with S.A. and planned to take J.S. to him. -/
def cs : ParentFacts := { acts := [.abuseOrNeglect, .unsafeHome, .otherEndangering] }

/-- S.A.: continuing drug use and rough handling of B.A. -/
def sa : ParentFacts := { acts := [.drugUse, .abuseOrNeglect] }

#rules dates cs

#claim "Ground (E) is established against C.S." :
  groundProved { filed := filed, ordered := ordered } cs .endangeringConduct = true

#claim "Ground (E) is established against S.A." :
  groundProved { filed := filed, ordered := ordered } sa .endangeringConduct = true

#claim "Termination of C.S.'s rights may be ordered" :
  mayTerminate { dates := { filed := filed, ordered := ordered }, parent := cs,
                 bestInterestFound := true } = true

#claim "Termination of S.A.'s rights may be ordered" :
  mayTerminate { dates := { filed := filed, ordered := ordered }, parent := sa,
                 bestInterestFound := true } = true

end Cases.C4283484
