import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1985-burns-v-state-1503963/case.md`, formalized. -/

namespace Cases.C1503963

#date "the offense was committed" (date 1981 3 28)

def harris : Witness := { chargedSameOrLesser := true }

#rules harris

#claim "Harris is an accomplice as a matter of law" :
  accompliceStatus harris = .asMatterOfLaw

#claim "The jury should have been instructed that he is an accomplice" :
  accompliceCharge harris = .instructAccomplice

#rejected "Trial court: whether Harris is an accomplice is a question for the jury" :
  accompliceCharge harris = .submitStatusToJury

end Cases.C1503963
