import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1998-grant-v-state-1491418/case.md`, formalized. -/

namespace Cases.C1491418

open TxLaw.Rules.CR.PleasAndWaivers

#date "the information was presented (stand-in)" (date 1995 1 1)

/-- Stand-in for the day the information was presented. -/
def presented : Day := date 1995 1 1

/-- No pretrial objection; the first complaint was a directed-verdict motion at
trial. -/
def information : Charging :=
  { presented := presented, defect := .form,
    objected := some (date 1995 6 1), trialDay := date 1995 6 1 }

#rules information

#claim "The missing first name is forfeited under art. 1.14(b)" :
  forfeited { information with presented := presented } = true

#rejected "Court of appeals: Grant may raise it on appeal and be acquitted" :
  mayRaiseOnAppeal { information with presented := presented } = true

end Cases.C1491418
