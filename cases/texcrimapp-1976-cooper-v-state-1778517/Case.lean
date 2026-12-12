import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-cooper-v-state-1778517/case.md`, formalized. -/

namespace Cases.C1778517

open CR.StatementsAndSuppression

#date "the car was stolen" (date 1974 5 11)

/-- Cox, who took the car and testified against Cooper. -/
def cox : Witness := { affirmativeAct := true, sharedIntent := true }

/-- What the non-accomplice evidence showed: a theft, and an acquaintance with
Cox. The buried remains in the open yard are discussed in case.md. -/
def otherEvidence : List Item := [.offenseOccurred, .associationOnly]

#rules cox otherEvidence

#claim "Cox is an accomplice as a matter of law" :
  accompliceStatus cox = .asMatterOfLaw

#claim "Corroboration is required" :
  corroborationRequired cox = true

#claim "The other evidence does not tend to connect Cooper with the offense" :
  tendsToConnect otherEvidence = false

#rejected "Judgment below: the conviction may rest on Cox's testimony" :
  maySustainConviction cox otherEvidence = true

end Cases.C1778517
