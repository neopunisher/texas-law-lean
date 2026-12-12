import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1640211

#date "the breath test was given (stand-in date)" (date 1990 1 1)
def obtained : Day := date 1990 1 1

/-- The State's version: observed for the full 15 minutes. -/
def observed : Evidence := { act := .personSearch, incidentToLawfulArrest := true }

/-- The other version: not continuously observed, so the test was not made as
art. 6701l-5 required. -/
def notObserved : Evidence := { observed with brokeStatute := true }

#rules observed obtained

#claim "A breath result taken in breach of the testing statute is excluded" :
  excludedOn obtained notObserved = true

#claim "A breath result taken as the statute requires is not excluded" :
  excludedOn obtained observed = false

#claim "The trial judge should have given the art. 38.23 instruction" :
  instruction3823On obtained observed notObserved true = true

end Cases.C1640211
