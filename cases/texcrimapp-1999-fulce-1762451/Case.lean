import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `cases/texcrimapp-1999-fulce-1762451/case.md`, formalized. -/

namespace Cases.C1762451

#date "the application was filed (stand-in)" (date 1998 1 1)

/-- Community supervision revoked, two years' imprisonment imposed. -/
def revoked : Judgment := { felony := true, disposition := .sentence }

def filed : Day := date 1998 1 1

def app (d : Day) : Application :=
  { judgment := revoked,
    filed := d,
    inCustody := true,
    collateralConsequence := true,
    claim := { ground := .jurisdiction } }

#rules (app filed)

#claim "Applicant is confined for § 3(c)" :
  confined filed (app filed).inCustody (app filed).collateralConsequence = true

#claim "Under art. 11.07 (not 11.072), and decided on the merits: relief granted" :
  screen1107 (app filed) = .merits

end Cases.C1762451
