import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2009-ex-parte-akin-2942189/case.md`, formalized. -/

namespace Cases.C2942189

open TxLaw.Rules.CR.HabeasCorpus

#date "the application was filed (assumed)" (date 2008 1 1)
def filed : Day := date 2008 1 1

/-- The earlier writ, which sought and obtained an out-of-time petition. -/
def earlier : Prior := { filed := date 2006 6 1, attacks := .outOfTimeAppeal, result := .merits }

/-- The plea-offer ground: not presented before, nothing newly discovered. -/
def application (filed : Day) : Application :=
  { filed := filed, priors := [earlier],
    claim := { ground := .constitutional } }

#rules (application filed)

#claim "The plea-offer ground is open to a decision on the merits" :
  screen1107 (application filed) = .merits

#rejected "Trial court: the application is barred by art. 11.07 § 4" :
  barred1107 (application filed) = true

end Cases.C2942189
