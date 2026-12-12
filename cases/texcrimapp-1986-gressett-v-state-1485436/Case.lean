import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1986-gressett-v-state-1485436/case.md`, formalized. -/

namespace Cases.C1485436

open TxLaw.Rules.CR

#date "the refusal at the hospital" (date 1981 5 23)
def refused : Day := date 1981 5 23

/-- "No", to an officer's request for a blood test, at the hospital, not in custody. -/
def refusal : StatementsAndSuppression.Statement :=
  { medium := .oral, listener := .peaceOfficer, prompt := .attendantToArrest }

#rules refusal refused

#claim "Not the result of custodial interrogation" :
  StatementsAndSuppression.custodialInterrogation refusal = false

#claim "Art. 38.22 raises no bar to the refusal" :
  StatementsAndSuppression.statutoryBars refused refusal = []

#claim "The evidence of refusal was properly admitted" :
  StatementsAndSuppression.barsOn refused refusal = []

end Cases.C1485436
