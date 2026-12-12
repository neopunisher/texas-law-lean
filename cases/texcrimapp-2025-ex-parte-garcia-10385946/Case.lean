import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2025-ex-parte-garcia-10385946/case.md`, formalized. -/

namespace Cases.C10385946

#date "the application was filed" (date 2025 1 6)
def filed : Day := date 2025 1 6

/-- The judgment adjudicating guilt, as it stood when the application was filed. -/
def judgment : CR.HabeasCorpus.Judgment :=
  { felony := true, disposition := .sentence, appealOpen := false }

def writ (d : Day) : CR.HabeasCorpus.Application :=
  { judgment := judgment, filed := d, inCustody := true,
    claim := { ground := .jurisdiction } }

#rules (writ filed)

#claim "At filing, art. 11.07 was the vehicle" :
  CR.HabeasCorpus.vehicle (writ filed).judgment = .art1107

#claim "The convicting court had no authority to grant relief from the judgment" :
  CR.HabeasCorpus.mayGrantRelief judgment .convictingCourt = false

#claim "The Court of Criminal Appeals could grant relief" :
  CR.HabeasCorpus.mayGrantRelief judgment .courtOfCriminalAppeals = true

#claim "The application is decided on its merits" :
  CR.HabeasCorpus.screen1107 (writ filed) = .merits

end Cases.C10385946
