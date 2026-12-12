import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1999-prystash-v-state-1773372/case.md`, formalized. -/

namespace Cases.C1773372

#date "the offense was committed" (date 1994 11 9)

/-- The anti-parties issue left out at the defense's request. -/
def appeal : Review :=
  { trial := date 1996 7 1, appealDecided := date 1999 9 15,
    defendantAskedForIt := true, punishmentPhase := true }

#rules appeal

#claim "Invited error: the omitted special issue he asked to drop does not reverse" :
  reversal appeal = some false

#rejected "He may complain of the omission although he requested it (Powell)" :
  reversal appeal = some true

#claim "Capital case: no separate reasonable-doubt instruction on extraneous offenses" :
  needsReasonableDoubtCharge true false true = false

end Cases.C1773372
