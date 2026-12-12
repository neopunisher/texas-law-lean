import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1792372

#date "the indictment was presented (no later than the plea)" (date 1966 9 12)

def presentedDay : Day := date 1966 9 12

/-- Conversion by bailee, no value alleged, never objected to. -/
def indictment : Charging :=
  { presented := presentedDay, defect := .missingElement, trialDay := presentedDay }

#rules indictment

#claim "The failure to allege value could be raised for the first time on the appeal from revocation" :
  mayRaiseOnAppeal { indictment with presented := presentedDay } = true

#rejected "Ex parte Roberts: the unobjected defect could no longer be attacked" :
  forfeited { indictment with presented := presentedDay } = true

end Cases.C1792372
