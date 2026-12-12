import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of the case in `case.md`, formalized. -/

namespace Cases.C4176186

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the car was searched" (date 1925 3 13)
def obtained : Day := date 1925 3 13

/-- Stopped on suspicion; the back of the car opened without warrant or reply. -/
-- tried in October 1925, after art. 727a took effect; the day of the month is a stand-in
def carSearch : Evidence := { act := .vehicleSearch, trialBegan := some (date 1925 10 1) }

#rules carSearch obtained

#claim "The whisky should have been excluded (on rehearing)" : excludedOn obtained carSearch = true

/- The original opinion held the evidence admissible because it took the search
to be authorized, and expressly did not decide which day's law governed. Only its
result is recorded here; the block has no probable-cause field to test its reason. -/
#rejected "Admissible: the original affirmance, withdrawn on rehearing" :
  excludedOn obtained carSearch = false

end Cases.C4176186
