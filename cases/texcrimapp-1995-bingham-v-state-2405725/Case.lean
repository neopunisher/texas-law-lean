import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1995-bingham-v-state-2405725/case.md`, formalized. -/

namespace Cases.C2405725

#date "the offense was committed (stand-in; date not stated)" (date 1990 1 1)

def tammy : Witness := { testifiesAtTrial := false, affirmativeAct := true, sharedIntent := true }

#rules tammy

#claim "Her statement needs no corroboration under art. 38.14" :
  corroborationRequired tammy = false

#claim "No accomplice instruction was required" : accompliceCharge tammy = .none

#rejected "Court of appeals: the jury should have been told the statement requires corroboration" :
  accompliceCharge tammy = .instructAccomplice

end Cases.C2405725
