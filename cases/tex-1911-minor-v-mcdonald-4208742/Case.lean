import TxLaw.Cases.Harness
import TxLaw.Rules.CN.LegislativeVoteThresholds
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4208742

open TxLaw.Rules.CN.LegislativeVoteThresholds

#date "the veto was filed" (date 1911 4 1)

/-- S.B. 11: presented and adjourned 11 March 1911, objections filed 1 April. -/
def sb11 : Presentment :=
  { presented := date 1911 3 11, adjournment := date 1911 3 11,
    returnPrevented := true, action := .files (date 1911 4 1) }

#rules sb11

#claim "1 April was outside the twenty days after adjournment" :
  art4_14_twentyDays (date 1911 3 11) (date 1911 4 1) = false

#claim "S.B. 11 became law" : art4_14_law sb11 = true

#rejected "The veto was filed in time (Sundays excepted), so S.B. 11 did not become law" :
  art4_14_law sb11 = false

end Cases.C4208742
