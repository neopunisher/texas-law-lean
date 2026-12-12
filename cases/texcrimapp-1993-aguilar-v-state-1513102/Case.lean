import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1993-aguilar-v-state-1513102/case.md`, formalized. -/

namespace Cases.C1513102

open TxLaw.Rules.CR.PleasAndWaivers

#date "the information was presented (January 1989)" (date 1989 1 1)

def dwiInfo : Charging :=
  { presented := date 1989 1 1, defect := .form, objected := none,
    trialDay := date 1989 12 1 }

/-- Art. 1.14(b) keys on the day of presentment. Naming it in each claim tells the
checker that the claim reads the text for that day. -/
def presented : Day := date 1989 1 1

#rules dwiInfo

#claim "The information vested jurisdiction despite the invalid complaint" :
  isChargingInstrument { dwiInfo with presented := presented } = true

#claim "The complaint defect could not be raised for the first time on appeal" :
  mayRaiseOnAppeal { dwiInfo with presented := presented } = false

#rejected "Court of Appeals: it may be raised for the first time on appeal" :
  mayRaiseOnAppeal { dwiInfo with presented := presented } = true

end Cases.C1513102
