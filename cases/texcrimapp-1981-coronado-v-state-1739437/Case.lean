import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! *Coronado v. State* (Tex. Crim. App. 1981). Facts in `case.md`. -/

namespace Cases.C1739437

#date "the habeas application was filed (stand-in day)" (date 1981 1 1)
def filed : Day := date 1981 1 1

/-- A felony sentence; the direct appeal is still pending. -/
def application (d : Day) : CR.HabeasCorpus.Application :=
  { judgment := { appealOpen := true }, filed := d,
    claim := { ground := .jurisdiction, couldHaveAppealed := true } }

#rules (application filed)

#claim "No final conviction while the direct appeal is pending: the art. 11.07 application is not properly before the court" :
  CR.HabeasCorpus.screen1107 (application filed) = .noFinalConviction

def presented : Day := date 1979 1 1

/-- The indictment for delivery of cocaine, which did not say why cocaine was
a controlled substance in a penalty group. -/
def indictment (d : Day) : CR.PleasAndWaivers.Charging :=
  { presented := d, defect := .missingElement, trialDay := date 1980 1 1 }

#rules (indictment presented)

#claim "The indictment's defect was not forfeited by silence: reversed and dismissed on appeal" :
  CR.PleasAndWaivers.forfeited (indictment presented) = false

end Cases.C1739437
