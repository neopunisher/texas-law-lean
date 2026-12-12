import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1991-selman-v-state-1665283/case.md`, formalized. -/

namespace Cases.C1665283

#date "the offense was committed (stand-in; date not stated)" (date 1985 1 1)

def selman : Witness := { chargedSameOrLesser := true, calledByState := false }

#rules selman

#claim "Selman is an accomplice as a matter of law" :
  accompliceStatus selman = .asMatterOfLaw

#claim "No accomplice instruction about a witness the State did not call" :
  accompliceCharge selman = .none

end Cases.C1665283
