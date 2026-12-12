import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1718835

#date "the plea of guilty was taken (day not stated; after August 29, 1977)" (date 1977 9 1)

/-- Plea bargain followed; suppression raised by written pretrial motion. -/
def appeal : BargainAppeal :=
  { agreedRecommendation := true, withinRecommendation := true,
    pretrialWrittenMotion := true }

#rules appeal

#claim "The search claim raised by written pretrial motion may be prosecuted on appeal" :
  mayProsecuteAppeal appeal = true

#claim "No permission of the trial court was needed for that claim" :
  needsPermission appeal = false

end Cases.C1718835
