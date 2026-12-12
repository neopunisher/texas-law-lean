import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1974-armentrout-v-state-1662019/case.md`, formalized. -/

namespace Cases.C1662019

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the trial began" (date 1974 1 8)
def tried : Day := date 1974 1 8

def objection : Complaint := { means := .writing }

/-- The reasonable-doubt instruction on malice at the punishment stage. -/
def maliceDoubt : Instruction :=
  { subject := .lawOfTheCase, requested := true, raisedByEvidence := true }

#rules maliceDoubt
#rules objection

#claim "The timely written objection preserved the complaint" :
  preserved tried (some objection) = true

#claim "Failing to give the benefit of the doubt on malice was error" :
  isError maliceDoubt = true

end Cases.C1662019
