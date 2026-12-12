import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1625272

#date "the plea of guilty was taken (day not stated)" (date 1979 10 1)
def pleaDay : Day := date 1979 10 1

def elements : List String := ["knowingly and intentionally", "possess", "heroin"]

def confession : Evidence := { form := .swornConfession, covers := elements }

def reports : Evidence := { form := .documents, covers := ["possess", "heroin"] }

def heroin : Conviction := { elements := elements, evidence := [confession, reports] }

def appeal : BargainAppeal :=
  { agreedRecommendation := true, withinRecommendation := true,
    pretrialWrittenMotion := true }

#rules heroin pleaDay
#rules appeal

#claim "The judicial confession with the stipulated evidence supports the plea" :
  evidenceSatisfied heroin pleaDay = true

#claim "The judicial confession covers every element on its own" :
  sufficientEvidence elements [confession] {} pleaDay = true

#claim "The pretrial matters may be appealed without permission" :
  mayProsecuteAppeal appeal = true

end Cases.C1625272
