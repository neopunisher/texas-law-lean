import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-2008-bartlett-v-state-1590521/case.md`, formalized. -/

namespace Cases.C1590521

#date "the offense was committed" (date 2005 8 7)

/-- The guilt-phase paragraph about the refusal of a breath test: it draws the
jury's attention to that one item of evidence. -/
def refusalInstruction : Paragraph := { singlesOutEvidence := true }

#rules refusalInstruction

#claim "The instruction on the refusal of a breath test is a forbidden comment on the evidence" :
  s3614_forbidden refusalInstruction = true

#rejected "Court of appeals: the instruction was not a forbidden comment on the weight of the evidence" :
  s3614_forbidden refusalInstruction = false

end Cases.C1590521
