import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2012-state-v-mazuca-2946578/case.md`, formalized. -/

namespace Cases.C2946578

open TxLaw.Rules.CR

#date "the evidence was obtained" (date 2008 12 11)

def obtained : Day := date 2008 12 11

/-- The ecstasy found after an unlawful stop, with arrest warrants discovered in
between and no flagrancy shown. -/
def ecstasy : StatementsAndSuppression.Evidence :=
  { act := .stop, sawTrafficViolation := false, interveningEvent := true,
    flagrantMisconduct := false }

/-- The same, had no warrant come to light. -/
def noWarrant : StatementsAndSuppression.Evidence :=
  { ecstasy with interveningEvent := false }

#rules ecstasy obtained

#claim "The motion to suppress should have been denied: the ecstasy is not excluded" :
  StatementsAndSuppression.excludedOn obtained ecstasy = false

#rejected "Trial court and court of appeals: the ecstasy is excluded" :
  StatementsAndSuppression.excludedOn obtained ecstasy = true

#claim "With no intervening warrant, evidence seized just after an illegal stop is suppressed" :
  StatementsAndSuppression.excludedOn obtained noWarrant = true

end Cases.C2946578
