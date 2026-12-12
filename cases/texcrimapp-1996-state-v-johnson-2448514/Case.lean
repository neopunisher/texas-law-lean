import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2448514

#date "the sons took the evidence" (date 1991 9 29)
def obtained : Day := date 1991 9 29

/-- Taken from the funeral home by the decedent's sons, in a burglary. -/
def sonsTaking : Evidence := { getter := .privatePerson, act := .other, brokeStatute := true }

#rules sonsTaking obtained

#claim "Evidence a private person took in violation of law is suppressed" :
  excludedOn obtained sonsTaking = true

#rejected "State: art. 38.23 does not reach a private person who is not a police agent" :
  excludedOn obtained sonsTaking = false

end Cases.C2448514
