import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1986-fain-v-state-2391803/case.md`, formalized. -/

namespace Cases.C2391803

open TxLaw.Rules.CR

#date "the trial (stand-in day)" (date 1983 1 1)

/-- The punishment paragraph on the sequence of the priors, stated wrongly. -/
def sequenceParagraph : JuryChargeAndPunishment.Instruction :=
  { subject := .lawOfTheCase, givenWrongly := true }

/-- No objection; sequence never disputed; decided after *Almanza*. -/
def appeal : JuryChargeAndPunishment.Review :=
  { trial := date 1983 1 1, appealDecided := date 1986 12 17, contested := false,
    punishmentPhase := true }

#rules appeal

#claim "The garbled sequence paragraph is charge error" :
  JuryChargeAndPunishment.isError sequenceParagraph = true

#claim "No objection and no contest about sequence: no reversal" :
  JuryChargeAndPunishment.reversal appeal = some false

end Cases.C2391803
