import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! *Ex parte Tipton*, 617 S.W.2d 262 (Tex. Crim. App. 1981). Facts in `case.md`. -/

namespace Cases.C1739027

#date "the application was filed (stand-in day)" (date 1981 1 1)
def filed : Day := date 1981 1 1

def application (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d, claim := { ground := .jurisdiction, couldHaveAppealed := true } }

#rules (application filed)

#claim "A void indictment is open to collateral attack although it could have been raised on appeal" :
  CR.HabeasCorpus.screen1107 (application filed) = .merits

def presented : Day := date 1980 1 1

def indictment (d : Day) : CR.PleasAndWaivers.Charging :=
  { presented := d, defect := .missingElement, trialDay := date 1980 6 1 }

#rules (indictment presented)

#claim "The omission was not forfeited by failure to object before trial" :
  CR.PleasAndWaivers.forfeited (indictment presented) = false

end Cases.C1739027
