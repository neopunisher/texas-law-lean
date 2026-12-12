import TxLaw.Cases.Harness
import TxLaw.Rules.CP.TcpaMotionTimeline
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4444004

open TxLaw.Rules.CP.TcpaMotionTimeline

#date "the article was published; suit followed" (date 2013 3 31)

/-- No compulsory counterclaim, and the motion is not frivolous. -/
def fees : FeeFacts := {}

/-- The statutory claims: the trial court dismissed them. -/
def statutoryDismissed : Bool := true

/-- The defamation claim: not dismissed. -/
def defamationDismissed : Bool := false

#rules fees

#claim "Fees are mandatory for the dismissed statutory claims" :
  movantFees statutoryDismissed fees = .mandatory

#rejected "REVERSED (trial court): no fee award for the dismissed claims" :
  movantFees statutoryDismissed fees = .unavailable

#claim "No fee award on the defamation claim, which survives" :
  movantFees defamationDismissed fees = .unavailable

end Cases.C4444004
