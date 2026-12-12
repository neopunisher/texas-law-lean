import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `cases/texcrimapp-1997-rawlinson-1617182/case.md`, formalized. -/

namespace Cases.C1617182

#date "the second application was filed" (date 1996 9 17)

/-- The 1991 application against the deadly weapon finding in the judgment,
granted on the merits. -/
def first : Prior := { filed := date 1991 4 30, attacks := .judgment, result := .merits }

/-- The 1996 application: ineffective assistance on appeal. -/
def filed : Day := date 1996 9 17

def second (d : Day) : Application :=
  { filed := d,
    priors := [first],
    claim := { attacks := .outOfTimeAppeal, ground := .constitutional } }

#rules (second filed)

#claim "The merits may not be considered: barred under § 4" :
  screen1107 (second filed) = .barred

#claim "The application is dismissed" :
  (screen1107 (second filed)).dismisses = true

end Cases.C1617182
