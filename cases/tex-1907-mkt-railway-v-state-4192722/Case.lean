import TxLaw.Cases.Harness
import TxLaw.Rules.CN.LegislativeVoteThresholds
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1907-mkt-railway-v-state-4192722/case.md`, formalized. -/

namespace Cases.C4192722

open TxLaw.Rules.CN.LegislativeVoteThresholds

#date "the act was approved" (date 1905 4 17)

/-- 29th Legislature, regular session (lrl.texas.gov; not in the opinion). -/
def adjourned : Day := date 1905 4 15

/-- No emergency vote; the figures do not matter. -/
def noVote : Vote := { members := 133, present := 0, yeas := 0, yeasAndNays := false }

#rules noVote noVote

#claim "Not in force when approved: no emergency declaration" :
  art3_39 false adjourned none noVote noVote (date 1905 4 17) = false

#claim "Not in force before 14 July 1905" :
  art3_39 false adjourned none noVote noVote (date 1905 7 13) = false

#disputed "The act went into effect on 14 July 1905"
  "Art. III § 39 as this Court construed it in Halbert (1896): ninety full days must expire after adjournment on 15 April 1905, so the first day in force is 15 July; 14 July is the ninetieth day"
  : art3_39 false adjourned none noVote noVote (date 1905 7 14) = true

#claim "On the Halbert count the act is in force from 15 July 1905" :
  art3_39 false adjourned none noVote noVote (date 1905 7 15) = true

end Cases.C4192722
