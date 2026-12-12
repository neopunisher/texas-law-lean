import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1659874

#date "the evidence was obtained (stand-in date)" (date 1978 1 1)
def obtained : Day := date 1978 1 1

/-- The officer's account: under the minimum speed and weaving. -/
def officerAccount : Evidence := { act := .stop, sawTrafficViolation := true }

/-- Morr's and his passenger's account: 50 miles per hour, no weaving. -/
def defenseAccount : Evidence := { act := .stop }

#rules officerAccount obtained

#claim "On the officer's account the fruits of the stop are not excluded" :
  excludedOn obtained officerAccount = false

#claim "On the defense account the fruits of the stop are inadmissible" :
  excludedOn obtained defenseAccount = true

#claim "The jury had to be instructed under art. 38.23" :
  instruction3823On obtained officerAccount defenseAccount true = true

end Cases.C1659874
