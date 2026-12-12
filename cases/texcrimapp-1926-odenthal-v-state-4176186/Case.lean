import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of the case in `case.md`, formalized. -/

namespace Cases.C4176186

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the car was searched" (date 1923 3 13)
def obtained : Day := date 1923 3 13

/-- Stopped on suspicion; the back of the car opened without warrant or reply. -/
-- tried after art. 727a took effect on 7 June 1925; the trial day is a stand-in
def carSearch : Evidence := { act := .vehicleSearch, trialBegan := some (date 1925 6 8) }

#rules carSearch obtained

#claim "The whisky should have been excluded (on rehearing)" : excludedOn obtained carSearch = true

#rejected "Admissible: the statute was not in force when the car was searched (original opinion)" :
  excludedOn obtained carSearch = false

end Cases.C4176186
