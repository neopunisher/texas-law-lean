import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1997-arevalo-v-state-1788563/case.md`, formalized. -/

namespace Cases.C1788563

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the appeal was decided" (date 1997 3 19)
def decided : Day := date 1997 3 19

def sexualAssault : Offense :=
  { mental := .knowing, elements := ["sexual assault"] }

def aggravatedSexualAssault : Offense :=
  { mental := .knowing, elements := ["sexual assault", "aggravating circumstance"] }

#rules sexualAssault aggravatedSexualAssault decided

#claim "Sexual assault is a lesser included offense of aggravated sexual assault" :
  lesserIncluded sexualAssault aggravatedSexualAssault = true

#claim "The second prong applies to the State as well as to defendants" :
  stateNeedsSecondStep decided = some true

#rejected "The State may have the lesser instruction with no evidence of only the lesser (court of appeals)" :
  stateMaySubmit decided sexualAssault aggravatedSexualAssault [] = some true

end Cases.C1788563
