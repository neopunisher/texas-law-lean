import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2010-ex-parte-marin-2943349/case.md`, formalized. -/

namespace Cases.C2943349

open TxLaw.Rules.CR.HabeasCorpus

#date "the application was filed (assumed)" (date 2010 3 1)
def filed : Day := date 2010 3 1

/-- WR-72,316-01, dismissed for non-compliance. -/
def first : Prior := { filed := date 2009 7 15, result := .dismissed, considered := false }

/-- WR-72,316-02, only about an out-of-time petition, denied. -/
def second : Prior := { filed := date 2010 1 20, attacks := .outOfTimeAppeal, result := .merits }

/-- The ineffective-assistance grounds. -/
def application (filed : Day) : Application :=
  { filed := filed, priors := [first, second],
    claim := { ground := .constitutional } }

#rules (application filed)

#claim "The ineffective-assistance grounds are open to a decision on the merits" :
  screen1107 (application filed) = .merits

#rejected "Trial court: the application is subsequent and barred by § 4" :
  barred1107 (application filed) = true

end Cases.C2943349
