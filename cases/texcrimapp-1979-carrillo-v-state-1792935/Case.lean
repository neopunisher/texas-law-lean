import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1979-carrillo-v-state-1792935/case.md`, formalized. -/

namespace Cases.C1792935

#date "the offense was committed" (date 1972 5 4)

def couling : Witness := { affirmativeAct := true, sharedIntent := true }
def chapa : Witness := { affirmativeAct := true }
def taylor : Witness := { onlyPresentKnewOrHelpedAfter := true }

/-- What Chapa and Taylor testified to. -/
def other : List Item := [.eyewitness, .ownAdmission]

#rules couling other

#rules chapa

#claim "Chapa was not an accomplice as a matter of law" :
  accompliceStatus chapa ≠ .asMatterOfLaw

#claim "Taylor was not an accomplice" :
  accompliceStatus taylor = .notAccomplice

#claim "Chapa and Taylor sufficiently corroborate Couling" :
  maySustainConviction couling other = true

end Cases.C1792935
