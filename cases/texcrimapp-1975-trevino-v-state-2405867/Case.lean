import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1975-trevino-v-state-2405867/case.md`. -/

namespace Cases.C2405867

#date "the plea of guilty" (date 1974 9 11)
def pleaded : Day := date 1974 9 11

def indictment : Charging :=
  { presented := date 1973 1 1, defect := .form, trialDay := date 1974 9 11 }

def elements : List String :=
  ["delivered the check", "to obtain property", "with intent to defraud"]

def confession : Evidence := { form := .swornConfession, covers := elements }

def context : PleaContext := { bargain := true }

#rules indictment
#rules context pleaded

#claim "The notice complaint about the indictment may not be raised first on appeal" :
  mayRaiseOnAppeal { indictment with trialDay := pleaded } = false

#claim "The sworn written judicial confession, standing alone, supports the conviction" :
  sufficientEvidence elements [confession] {} pleaded = true

#claim "The warning that the recommendation does not bind the court was not then required" :
  required context pleaded .notBinding = false

end Cases.C2405867
