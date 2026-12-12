import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1997-duron-v-state-1629039/case.md`, formalized. -/

namespace Cases.C1629039

#date "the indictment was presented" (date 1994 6 21)

def presented : Day := date 1994 6 21

def indictment : Charging :=
  { presented := presented, accusesPerson := true, offenseIdentifiable := true,
    defect := .showsDefenseOrBar, objected := none, trialDay := date 1994 9 22 }

#rules indictment

#claim "The paper is an indictment although it adds facts said to show no offense" :
  isChargingInstrument { indictment with presented := presented } = true

#claim "Not objected to before trial: the complaint is forfeited on appeal" :
  forfeited { indictment with presented := presented } = true

#rejected "The complaint may be raised for the first time on appeal (appellant)" :
  mayRaiseOnAppeal { indictment with presented := presented } = true

end Cases.C1629039
