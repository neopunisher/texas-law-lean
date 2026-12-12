import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/texapp-2015-in-re-a-a-l-a-4279173/case.md`, formalized. -/

namespace Cases.C4279173

#date "the suit was filed" (date 2013 6 23)
def filed : Day := date 2013 6 23
def ordered : Day := date 2015 3 2

def dates : SuitDates := { filed := filed, ordered := ordered }

/-- J.A.: an earlier (E) termination (2004), eight convictions since 1997, and
children left with a mother he knew used drugs. -/
def ja : ParentFacts :=
  { priorTerminationOnDE := true, monthsSinceEarlierConservatorship := 111,
    acts := [.criminalConduct, .criminalConduct, .criminalConduct, .criminalConduct,
             .criminalConduct, .criminalConduct, .criminalConduct, .criminalConduct,
             .otherEndangering] }

#rules dates ja

#claim "Ground (M), a prior termination on endangerment grounds, is established" :
  groundProved { filed := filed, ordered := ordered } ja .priorTerminationDE = true

#claim "Ground (E) is established" :
  groundProved { filed := filed, ordered := ordered } ja .endangeringConduct = true

#claim "Termination of J.A.'s rights may be ordered" :
  mayTerminate { dates := { filed := filed, ordered := ordered }, parent := ja,
                 bestInterestFound := true } = true

end Cases.C4279173
