import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/texapp-2015-in-re-x-f-h-4280179/case.md`, formalized. -/

namespace Cases.C4280179

#date "the suits were filed" (date 2012 10 23)
def filed : Day := date 2012 10 23
def ordered : Day := date 2015 5 11

def dates : SuitDates := { filed := filed, ordered := ordered }

/-- Continuing drug use, criminal conduct and untreated mental illness. -/
def mother : ParentFacts :=
  { acts := [.drugUse, .drugUse, .drugUse, .criminalConduct, .criminalConduct,
             .criminalConduct, .criminalConduct, .otherEndangering] }

#rules dates mother

#claim "Ground (E) is established" :
  groundProved { filed := filed, ordered := ordered } mother .endangeringConduct = true

#claim "Termination of the mother's rights may be ordered" :
  mayTerminate { dates := { filed := filed, ordered := ordered }, parent := mother,
                 bestInterestFound := true } = true

end Cases.C4280179
