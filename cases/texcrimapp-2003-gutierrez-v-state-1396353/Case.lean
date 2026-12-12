import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-2003-gutierrez-v-state-1396353/case.md`. -/

namespace Cases.C1396353

#date "the revocation hearing at which the plea of true was entered (day of month assumed)" (date 2000 1 15)
def heard : Day := date 2000 1 15

/-- A felony (attempted sexual assault) with an agreed punishment recommendation.
The plea was "true" at a revocation hearing. -/
def revocation : PleaContext := { charge := .felony, bargain := true, plea := .trueToViolation }

#rules revocation heard

#claim "No statutory right to withdraw the plea of true when the recommendation was rejected" :
  mayWithdrawPlea true true heard revocation = false

#claim "No art. 26.13 duty to say whether the court would follow the agreement" :
  required revocation heard .followOrReject = false

end Cases.C1396353
