import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1969-ysasaga-v-state-1729106/case.md`, formalized. -/

namespace Cases.C1729106

#date "the offense was committed" (date 1967 1 11)

def brock : Witness := { onlyPresentKnewOrHelpedAfter := true, unlawfulPartAfter := true }
def committed : Day := date 1967 1 11

#rules brock committed

#claim "Brock is an accomplice witness as a matter of law" :
  accompliceStatusOn committed brock = .asMatterOfLaw

#claim "The jury should have been instructed that he is an accomplice" :
  accompliceChargeOn committed brock = .instructAccomplice

end Cases.C1729106
