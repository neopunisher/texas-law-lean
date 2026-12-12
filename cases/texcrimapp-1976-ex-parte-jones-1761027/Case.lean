import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-ex-parte-jones-1761027/case.md`, formalized. -/

namespace Cases.C1761027

open TxLaw.Rules.CR

#date "the indictments were presented (stand-in day)" (date 1973 1 1)
def presented : Day := date 1973 1 1

/-- Robbery by assault indictment with no allegation of an owner; no objection. -/
def indictment (d : Day) : PleasAndWaivers.Charging :=
  { presented := d, defect := .missingElement, objected := none, trialDay := date 1973 8 27 }

#rules (indictment presented)

#claim "The unobjected fundamental defect may still be raised after conviction" :
  PleasAndWaivers.forfeited (indictment presented) = false

#rejected "Dissent: by not moving to quash he lost the complaint" :
  PleasAndWaivers.forfeited (indictment presented) = true

#date "the habeas application was filed (stand-in day)" (date 1976 6 1)
def filed : Day := date 1976 6 1

/-- One of the three affirmed convictions: 25 years, mandate issued. -/
def application (d : Day) : HabeasCorpus.Application :=
  { filed := d, inCustody := true, claim := { ground := .jurisdiction } }

#rules (application filed)

#claim "The application is not dismissed: relief could be granted on it" :
  (HabeasCorpus.screen1107 (application filed)).dismisses = false

end Cases.C1761027
