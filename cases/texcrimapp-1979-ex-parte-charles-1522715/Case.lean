import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1979-ex-parte-charles-1522715/case.md`, formalized. -/

namespace Cases.C1522715

open TxLaw.Rules.CR

#date "the indictment was presented (stand-in day)" (date 1976 9 1)
def presented : Day := date 1976 9 1

/-- Delivery of a "dangerous drug" without the fact that makes it one. -/
def indictment (d : Day) : PleasAndWaivers.Charging :=
  { presented := d, defect := .missingElement, objected := none, trialDay := date 1977 5 2 }

#rules (indictment presented)

#claim "The missing element may be raised for the first time on habeas corpus" :
  PleasAndWaivers.forfeited (indictment presented) = false

end Cases.C1522715
