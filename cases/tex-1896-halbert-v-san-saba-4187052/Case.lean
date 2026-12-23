import TxLaw.Cases.Harness
import TxLaw.Rules.CN.LegislativeVoteThresholds
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1896-halbert-v-san-saba-4187052/case.md`, formalized. -/

namespace Cases.C4187052

open TxLaw.Rules.CN.LegislativeVoteThresholds

#date "the charter was granted" (date 1885 6 29)

/-- 19th Legislature, regular session (lrl.texas.gov; not in the opinion). -/
def adjourned : Day := date 1885 3 31

/-- No emergency vote; the figures do not matter. -/
def noVote : Vote := { members := 106, present := 0, yeas := 0, yeasAndNays := false }

#rules noVote noVote

#claim "Art. 566 still in force on 29 June: the act of 27 March was not yet in effect" :
  art3_39 false adjourned none noVote noVote (date 1885 6 29) = false

#claim "The act took effect on 30 June 1885" :
  art3_39 false adjourned none noVote noVote (date 1885 6 30) = true

#rejected "The act took effect on the ninetieth day, 29 June" :
  art3_39 false adjourned none noVote noVote (date 1885 6 29) = true

end Cases.C4187052
