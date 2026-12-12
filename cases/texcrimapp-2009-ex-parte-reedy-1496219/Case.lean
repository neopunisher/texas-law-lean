import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2009-ex-parte-reedy-1496219/case.md`, formalized. -/

namespace Cases.C1496219

open TxLaw.Rules.CR.PleasAndWaivers

#date "the plea" (date 2004 12 1)
def pleaDay : Day := date 2004 12 1

def indictment : Charging :=
  { presented := date 2004 6 1, defect := .form, objected := none, trialDay := date 2004 12 1 }

#rules indictment

#claim "The indictment vested jurisdiction" :
  isChargingInstrument indictment = true

#claim "The unobjected defect cannot be raised after conviction" :
  mayRaiseOnAppeal indictment = false

#claim "Art. 1.14(a): post-conviction habeas corpus may be waived" :
  mayWaive .otherStatutory .capitalDeathWaived pleaDay = true

end Cases.C1496219
