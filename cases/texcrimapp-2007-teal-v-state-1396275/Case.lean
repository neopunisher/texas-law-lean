import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2007-teal-v-state-1396275/case.md`, formalized. -/

namespace Cases.C1396275

open TxLaw.Rules.CR.PleasAndWaivers

#date "the indictment was presented (2004, day assumed)" (date 2004 7 1)

def indictment : Charging :=
  { presented := date 2004 7 1, defect := .missingElement,
    objected := some (date 2005 1 1), trialDay := date 2005 1 1 }

#rules indictment

#claim "The indictment vested the district court with jurisdiction" :
  isChargingInstrument indictment = true

#rejected "Court of Appeals: the district court never acquired jurisdiction" :
  isChargingInstrument indictment = false

#claim "Objecting after the jury was empaneled was too late: forfeited" :
  forfeited indictment = true

end Cases.C1396275
