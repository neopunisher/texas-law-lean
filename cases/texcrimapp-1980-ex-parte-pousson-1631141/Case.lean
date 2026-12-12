import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! *Ex parte Pousson*, 599 S.W.2d 820 (Tex. Crim. App. 1980). Facts in `case.md`. -/

namespace Cases.C1631141

#date "the theft indictment was presented (October Term 1975)" (date 1975 10 15)
def presented : Day := date 1975 10 15

/-- Theft of a car; "without the effective consent of the owner" is missing. -/
def theftIndictment (d : Day) : CR.PleasAndWaivers.Charging :=
  { presented := d, defect := .missingElement, trialDay := date 1976 6 1 }

#rules (theftIndictment presented)

#claim "The missing element was not forfeited by pleading guilty without objection" :
  CR.PleasAndWaivers.forfeited (theftIndictment presented) = false

#date "the application was filed (stand-in day)" (date 1980 1 1)
def filed : Day := date 1980 1 1

def theftGround (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d, claim := { ground := .jurisdiction, couldHaveAppealed := true } }

#rules (theftGround filed)

#claim "Relief on the theft conviction: the ground is decided on its merits" :
  CR.HabeasCorpus.screen1107 (theftGround filed) = .merits

end Cases.C1631141
