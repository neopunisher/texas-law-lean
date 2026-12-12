import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of the case in `case.md`, formalized. -/

namespace Cases.C4204082

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the car was searched (stand-in: the decision date)" (date 1931 2 4)
def obtained : Day := date 1931 2 4

/-- Warrantless search of the car after the sheriff smelled whisky. -/
def carSearch : Evidence :=
  { act := .vehicleSearch, sawOrSmelledContraband := true, sawTrafficViolation := true }

#rules carSearch obtained

#claim "The whisky found in the car was admissible" : excludedOn obtained carSearch = false

end Cases.C4204082
