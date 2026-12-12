import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `cases/texcrimapp-2000-geiken-1755481/case.md`, formalized. -/

namespace Cases.C1755481

#date "the application was filed (stand-in)" (date 1999 6 1)

def filed : Day := date 1999 6 1

def app (d : Day) : Application :=
  { judgment := { felony := true, disposition := .sentence },
    filed := d,
    inCustody := true,
    claim := { attacks := .sentenceAdministration, ground := .constitutional } }

#rules (app filed)

#claim "Art. 11.07 reaches the claim: it may be decided on the merits" :
  screen1107 (app filed) = .merits

end Cases.C1755481
