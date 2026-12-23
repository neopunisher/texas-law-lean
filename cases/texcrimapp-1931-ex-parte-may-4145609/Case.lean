import TxLaw.Cases.Harness
import TxLaw.Rules.CN.LegislativeVoteThresholds
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1931-ex-parte-may-4145609/case.md`, formalized. -/

namespace Cases.C4145609

open TxLaw.Rules.CN.LegislativeVoteThresholds

#date "May was arrested" (date 1931 6 22)

def adjourned : Day := date 1931 5 23

/-- Record vote short of two-thirds of the members elected (count illustrative). -/
def house : Vote := { members := 150, present := 150, yeas := 99, yeasAndNays := true }
/-- Viva voce: no yeas and nays. -/
def senate : Vote := { members := 31, present := 31, yeas := 31, yeasAndNays := false }

#rules house senate

#claim "The bill did not receive the vote art. III § 39 requires for immediate effect" :
  art3_39vote house senate = false

#claim "The act was not yet in force on 22 June 1931" :
  art3_39 false adjourned (some (date 1931 5 23)) house senate (date 1931 6 22) = false

end Cases.C4145609
