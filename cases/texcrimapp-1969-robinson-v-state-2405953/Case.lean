import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2405953

open CR.StatementsAndSuppression

#date "the confession was made and the suit handed over" (date 1966 3 28)
def made : Day := date 1966 3 28

/-- The admission at the company store. -/
def atStore : Statement :=
  { custody := { toldFreeToLeave := true }
    trialBegan := some (date 1967 2 21)
    warnings := { silent := true }
    assertsFactAboutOffense := true
    factFoundTrue := true }

/-- The suit, handed over at home under a written consent to search. -/
def suit : Evidence := { act := .homeSearch, consent := true }

#rules atStore made
#rules suit made

#claim "Appellant was not in custody when he confessed" : inCustody atStore.custody = false

#claim "The oral confession was admissible" : admissibleOn made atStore = true

#claim "The suit handed over under consent was not to be excluded" :
  excludedOn made suit = false

end Cases.C2405953
