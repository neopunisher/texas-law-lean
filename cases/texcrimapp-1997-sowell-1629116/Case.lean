import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `cases/texcrimapp-1997-sowell-1629116/case.md`, formalized. -/

namespace Cases.C1629116

#date "the second application was filed" (date 1996 9 25)

/-- The first application, denied 30 August 1995 (that day stands in for its
filing day). -/
def first : Prior := { filed := date 1995 8 30, attacks := .judgment, result := .merits }

/-- The second application: a lost appeal; the statement relied on was made at
trial, before the first application (1 January 1995 stands in). -/
def filed : Day := date 1996 9 25

def second (d : Day) : Application :=
  { filed := d,
    priors := [first],
    claim :=
      { attacks := .outOfTimeAppeal, ground := .constitutional,
        factAscertainable := some (date 1995 1 1) } }

#rules (second filed)

#claim "Dismissed under § 4 as a subsequent application" :
  screen1107 (second filed) = .barred

#claim "The application is dismissed" :
  (screen1107 (second filed)).dismisses = true

end Cases.C1629116
