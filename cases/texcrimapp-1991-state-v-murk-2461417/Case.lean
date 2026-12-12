import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1991-state-v-murk-2461417/case.md`, formalized. -/

namespace Cases.C2461417

open TxLaw.Rules.CR.PleasAndWaivers

#date "the information was presented (year assumed)" (date 1988 1 1)

def info : Charging :=
  { presented := date 1988 1 1, defect := .missingElement,
    objected := some (date 1988 6 1), trialDay := date 1988 6 1 }

/-- Art. 1.14(b) keys on the day of presentment. Naming it in each claim tells the
checker that the claim reads the text for that day. -/
def presented : Day := date 1988 1 1

#rules info

#claim "The information vested jurisdiction although it omitted the culpable mental state" :
  isChargingInstrument { info with presented := presented } = true

#rejected "Court of Appeals: the information charged no offense, so no jurisdiction" :
  isChargingInstrument { info with presented := presented } = false

#claim "He could not complain of the defect on appeal" :
  mayRaiseOnAppeal { info with presented := presented } = false

end Cases.C2461417
