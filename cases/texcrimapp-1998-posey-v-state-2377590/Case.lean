import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1998-posey-v-state-2377590/case.md`, formalized. -/

namespace Cases.C2377590

#date "the offense was committed" (date 1993 11 7)

def mistakeOfFact : Instruction := { subject := .defensiveIssue }

#rules mistakeOfFact

#claim "Omitting the unrequested mistake-of-fact instruction was not error" :
  isError mistakeOfFact = false

#rejected "Court of appeals: the omission was egregiously harmful error, reversed" :
  (isError mistakeOfFact && s3619 false .egregious) = true

end Cases.C2377590
