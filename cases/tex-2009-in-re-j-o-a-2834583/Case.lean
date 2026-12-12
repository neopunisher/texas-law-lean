import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2009-in-re-j-o-a-2834583/case.md`, formalized. -/

namespace Cases.C2834583

#date "the suit was filed" (date 2005 10 1)
def filed : Day := date 2005 10 1
def ordered : Day := date 2007 2 16

def dates : SuitDates := { filed := filed, ordered := ordered }

/-- Daily marijuana use, a positive test before the final hearing, and domestic
violence in the marriage. -/
def timothy : ParentFacts := { acts := [.drugUse, .drugUse, .domesticViolence] }

#rules dates timothy

#claim "Ground (E): legally sufficient evidence of endangering conduct" :
  groundProved { filed := filed, ordered := ordered } timothy .endangeringConduct = true

#rejected "Court of appeals: no legally sufficient evidence of endangering conduct" :
  groundProved { filed := filed, ordered := ordered } timothy .endangeringConduct = false

end Cases.C2834583
