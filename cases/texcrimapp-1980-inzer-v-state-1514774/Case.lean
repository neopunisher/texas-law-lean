import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1980-inzer-v-state-1514774/case.md`, formalized. -/

namespace Cases.C1514774

open CR.JuryChargeAndPunishment

#date "the trial (date not in the opinion; assumed)" (date 1977 1 1)

/-- The requested instruction to acquit if appellant was carrying the machete
directly home after lending it to his father; his testimony said he was. -/
def carryingHome : Instruction :=
  { subject := .defensiveIssue, requested := true, raisedByEvidence := true }

#rules carryingHome

#claim "Refusing the requested defensive instruction, raised by appellant's testimony, was error" :
  isError carryingHome = true

#rejected "Trial court: the instruction could be refused" :
  isError carryingHome = false

end Cases.C1514774
