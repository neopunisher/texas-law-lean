import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2363218

#date "the plea of guilty was taken" (date 1977 9 1)
def pleaDay : Day := date 1977 9 1

/-- A bargain existed; the court did not reject it. -/
def bargain : Bool := true
def courtRejected : Bool := false

/-- The plea rested on a promise the prosecutor did not keep. -/
def state : PleaState := { unfulfillablePromise := true }

#rules state pleaDay

#claim "No art. 26.13(a)(2) right to withdraw: the court had not rejected the agreement" :
  mayWithdrawPlea bargain courtRejected pleaDay = false

#claim "A plea induced by a promise the State did not keep cannot stand" :
  mayAcceptPlea state pleaDay = false

end Cases.C2363218
