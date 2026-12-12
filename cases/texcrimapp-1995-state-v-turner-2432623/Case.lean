import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1995-state-v-turner-2432623/case.md`, formalized. -/

namespace Cases.C2432623

open TxLaw.Rules.CR.PleasAndWaivers

#date "the indictment was presented" (date 1993 1 11)

def indictment : Charging :=
  { presented := date 1993 1 11, defect := .barredByLimitationsOnItsFace,
    objected := some (date 1993 3 8), trialDay := date 1993 3 8 }

def theft : CR.CriminalLimitations.Facts := { kind := .theft }

def alleged : CR.CriminalLimitations.Dates :=
  { committed := date 1987 8 29, presented := date 1993 1 11 }

/-- Art. 1.14(b) keys on the day of presentment. Naming it in each claim tells the
checker that the claim reads the text for that day. -/
def presented : Day := date 1993 1 11

#rules indictment
#rules theft alleged (CR.CriminalLimitations.periodOf theft)

#claim "The theft is barred by limitations on the face of the indictment" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf theft) alleged = false

#claim "The indictment still vested jurisdiction" :
  isChargingInstrument { indictment with presented := presented } = true

#claim "The objection on the day of trial was too late: forfeited" :
  forfeited { indictment with presented := presented } = true

#rejected "Court of Appeals: limitations is a defense, not forfeited on the day of trial" :
  forfeited { indictment with presented := presented } = false

end Cases.C2432623
