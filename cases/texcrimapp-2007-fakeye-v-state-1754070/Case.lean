import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-2007-fakeye-v-state-1754070/case.md`. -/

namespace Cases.C1754070

#date "the plea was taken (date assumed; not in the opinion)" (date 2004 6 1)
def pleaDay : Day := date 2004 6 1
def decided : Day := date 2007 6 27

def plea : PleaContext := { charge := .felony }

/-- No deportation warning; a noncitizen; nothing shows he knew. -/
def noWarning : Complaint :=
  { item := .deportation, delivery := .omitted, citizenship := .notCitizen, didNotKnow := true }

#rules plea noWarning pleaDay decided

#claim "Omitting the deportation admonishment was harmful: reversal affirmed" :
  review plea noWarning pleaDay decided = .reversible

#claim "The conviction is not upheld" :
  (review plea noWarning pleaDay decided).upheld = some false

end Cases.C1754070
