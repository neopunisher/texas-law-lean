import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1994-autran-v-state-1756868/case.md`, formalized. -/

namespace Cases.C1756868

open TxLaw.Rules.CR

#date "the vehicle was searched" (date 1989 10 2)

def obtained : Day := date 1989 10 2

/-- The cocaine in the closed key box, found on inventory under department
policy after an arrest for a lane offense. -/
def keyBox : StatementsAndSuppression.Evidence :=
  { act := .vehicleSearch, sawTrafficViolation := true, inventory := true, closedContainer := true }

#rules keyBox obtained

#claim "The inventory did not justify opening the closed box: the cocaine is excluded" :
  StatementsAndSuppression.excludedOn obtained keyBox = true

#rejected "Court of appeals: the cocaine is not excluded" :
  StatementsAndSuppression.excludedOn obtained keyBox = false

end Cases.C1756868
