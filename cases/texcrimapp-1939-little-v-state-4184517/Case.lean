import TxLaw.Cases.Harness
import TxLaw.Rules.CN.LegislativeVoteThresholds
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4184517

open TxLaw.Rules.CN.LegislativeVoteThresholds

#date "the offense was committed" (date 1937 6 17)

/-- H.B. 1152 passed the House 108 to 0 (150 members). -/
def house : Vote := full .house 108 108
/-- It passed the Senate 29 to 0 (31 members). -/
def senate : Vote := full .senate 29 29

/-- Stand-in for the adjournment day, which the opinion does not give. -/
def adjournment : Day := date 1937 5 27

#rules house
#rules senate

#claim "The votes were two-thirds of all members of each house, by yeas and nays" :
  art3_39vote house senate = true

#claim "The act was in force on 17 June 1937, the day of the offense" :
  art3_39 false adjournment (some (date 1937 5 27)) house senate (date 1937 6 17) = true

end Cases.C4184517
