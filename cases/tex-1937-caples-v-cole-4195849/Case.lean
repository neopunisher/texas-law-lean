import TxLaw.Cases.Harness
import TxLaw.Rules.CN.LegislativeVoteThresholds
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1937-caples-v-cole-4195849/case.md`, formalized. -/

namespace Cases.C4195849

open TxLaw.Rules.CN.LegislativeVoteThresholds

#date "the act was approved" (date 1931 5 29)

def adjourned : Day := date 1931 5 23

/-- The House concurrence: 103 yeas, no nays. -/
def house : Vote := { members := 150, present := 103, yeas := 103, yeasAndNays := true }
/-- The Senate passage as amended: 31 yeas, no nays. -/
def senate : Vote := { members := 31, present := 31, yeas := 31, yeasAndNays := true }

#rules house senate

#claim "The final votes are two-thirds of all members of each House" :
  art3_39vote house senate = true

#claim "The act took effect on passage" :
  art3_39 false adjourned (some (date 1931 5 29)) house senate (date 1931 5 29) = true

#claim "The act was in force when Cole's patent issued on 19 August 1931" :
  art3_39 false adjourned (some (date 1931 5 29)) house senate (date 1931 8 19) = true

#rejected "Not in force until ninety days after adjournment, so not on 19 August" :
  art3_39 false adjourned (some (date 1931 5 29)) house senate (date 1931 8 19) = false

end Cases.C4195849
