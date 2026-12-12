import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-2021-loch-v-state-4879492/case.md`. -/

namespace Cases.C4879492

#date "the plea was entered (day of month assumed)" (date 2016 6 1)
def pleaDay : Day := date 2016 6 1
def decided : Day := date 2021 4 28

def plea : PleaContext := { charge := .felony }

/-- No deportation warning; a Cambodian national already removable for earlier
convictions. -/
def noWarning : Complaint :=
  { item := .deportation, delivery := .omitted, citizenship := .notCitizen,
    removableAnyway := true, didNotKnow := true }

#rules plea noWarning pleaDay decided

#claim "The deportation admonishment was required" :
  required plea pleaDay .deportation = true

#claim "Omitting it was harmless: he was already removable" :
  review plea noWarning pleaDay decided = .harmless

#rejected "The omission was reversible error (court of appeals)" :
  review plea noWarning pleaDay decided = .reversible

end Cases.C4879492
