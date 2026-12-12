import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2022-chambers-v-state-6458082/case.md`, formalized. -/

namespace Cases.C6458082

#date "the stop was made" (date 2017 4 1)
def obtained : Day := date 2017 4 1

/-- The sergeant's account: no rear plate. -/
def officerVersion : Evidence := { act := .stop, sawTrafficViolation := true }

/-- What the video and photos show: a plate on the truck. -/
def photoVersion : Evidence := { act := .stop, sawTrafficViolation := false }

#rules officerVersion obtained
#rules photoVersion obtained

#claim "The art. 38.23 instruction was due" :
  instruction3823On obtained officerVersion photoVersion true = true

#rejected "Court of appeals: no art. 38.23 instruction was due" :
  instruction3823On obtained officerVersion photoVersion true = false

end Cases.C6458082
