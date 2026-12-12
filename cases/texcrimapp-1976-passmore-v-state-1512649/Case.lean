import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-passmore-v-state-1512649/case.md`, formalized. -/

namespace Cases.C1512649

open CR.StatementsAndSuppression

#date "the offense was committed (4 March 1975)" (date 1975 3 4)

/-- The undercover agent: took the license offered to him, meaning to get
evidence; never charged. -/
def baylor : Witness :=
  { affirmativeAct := true, sharedIntent := false, chargedSameOrLesser := false }

#rules baylor

#claim "An undercover agent who does not bring about the crime is not an accomplice" :
  accompliceStatus baylor = .notAccomplice

#claim "No accomplice instruction was due, as a matter of law or of fact" :
  accompliceCharge baylor = .none

#claim "Art. 38.14 asks no corroboration of his testimony" :
  corroborationRequired baylor = false

end Cases.C1512649
