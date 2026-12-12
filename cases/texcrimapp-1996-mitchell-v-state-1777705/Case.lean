import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1996-mitchell-v-state-1777705/case.md`, formalized. -/

namespace Cases.C1777705

#date "the offense was committed" (date 1992 2 20)

/-- The reasonable-doubt instruction on extraneous offenses, asked for. -/
def asked : Instruction := { subject := .punishmentBurden, requested := true }

/-- The refused request, on appeal. -/
def appeal : Review :=
  { trial := date 1994 1 1, appealDecided := date 1996 10 2,
    complaint := some { means := .writing, specialRequest := true },
    punishmentPhase := true }

#rules asked appeal

#claim "A reasonable-doubt instruction is owed for the unadjudicated extraneous offenses" :
  needsReasonableDoubtCharge true false = true

#claim "Refusing the requested instruction was error" :
  isError asked = true

#rejected "Court of appeals: the judge alone decides the burden; no instruction is owed" :
  isError asked = false

#claim "Harm is weighed on remand (no automatic result)" :
  reversal appeal = none

end Cases.C1777705
