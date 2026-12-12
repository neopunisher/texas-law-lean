import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2003-armendariz-v-state-1495683/case.md`, formalized. -/

namespace Cases.C1495683

open TxLaw.Rules.CR

#date "the car was stopped" (date 1999 6 10)

def obtained : Day := date 1999 6 10

/-- The arrest for the traffic offense Deputy Paquette saw, taken as his. -/
def arrest : AppealsArrestAndStrikes.Arrest :=
  { peaceOfficer := true, offense := .classC, perceived := .theOffense }

/-- The traffic stop that led to the consent search. -/
def stop : StatementsAndSuppression.Evidence :=
  { act := .stop, sawTrafficViolation := true }

#rules arrest
#rules stop obtained

#claim "Art. 14.01(b) authorizes the arrest for the offense within view" :
  AppealsArrestAndStrikes.authorized1401 arrest = true

#claim "The cocaine is not excluded under art. 38.23" :
  StatementsAndSuppression.excludedOn obtained stop = false

#rejected "Court of appeals: the cocaine must be suppressed" :
  StatementsAndSuppression.excludedOn obtained stop = true

end Cases.C1495683
