import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! *Ex parte Elliott*, 746 S.W.2d 762 (Tex. Crim. App. 1988). Facts in `case.md`. -/

namespace Cases.C1521026

#date "the indictment was presented (stand-in: the day of the conduct)" (date 1981 11 22)
def presented : Day := date 1981 11 22

def indictment (d : Day) : CR.PleasAndWaivers.Charging :=
  { presented := d, defect := .missingElement, trialDay := date 1982 6 1 }

#rules (indictment presented)

#claim "The omitted bet or offer to bet was not forfeited by silence" :
  CR.PleasAndWaivers.forfeited (indictment presented) = false

#date "the application was filed (stand-in day)" (date 1987 1 1)
def filed : Day := date 1987 1 1

/-- On parole when he applies. -/
def application (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d, inCustody := true,
    claim := { ground := .jurisdiction, couldHaveAppealed := true } }

#rules (application filed)

#claim "A parolee may challenge the fundamentally defective indictment: decided on the merits" :
  CR.HabeasCorpus.screen1107 (application filed) = .merits

end Cases.C1521026
