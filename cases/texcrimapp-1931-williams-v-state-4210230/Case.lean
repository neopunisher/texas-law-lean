import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of the case in `case.md`, formalized. -/

namespace Cases.C4210230

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the car was searched (stand-in: the decision date)" (date 1931 6 17)
def obtained : Day := date 1931 6 17

/-- The back of the car raised on suspicion that it was loaded. -/
def carSearch : Evidence := { act := .vehicleSearch }

#rules carSearch obtained

#claim "The testimony about the whisky found by the search was inadmissible" :
  excludedOn obtained carSearch = true

#rejected "Admissible (trial court)" : excludedOn obtained carSearch = false

end Cases.C4210230
