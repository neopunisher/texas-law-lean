import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2009-ex-parte-marsh-2942140/case.md`, formalized. -/

namespace Cases.C2942140

open TxLaw.Rules.CR.HabeasCorpus

#date "the applications were filed (assumed)" (date 2008 1 1)
def filed : Day := date 2008 1 1

/-- Inferred: an earlier application challenging the convictions, decided on the
merits. The date is a placeholder. -/
def earlier : Prior := { filed := date 2000 1 1 }

/-- Ground 1: credit for juvenile detention in 1986. -/
def timeCredit (filed : Day) : Application :=
  { filed := filed, priors := [earlier],
    claim := { attacks := .sentenceAdministration, ground := .constitutional } }

/-- Grounds 2 and 3: mandatory-supervision eligibility and good time after the
2005 revocation. The facts did not exist before it (stand-in day). -/
def supervision (filed : Day) : Application :=
  { filed := filed, priors := [earlier],
    claim := { attacks := .sentenceAdministration, ground := .constitutional,
               factAscertainable := some (date 2005 6 1) } }

#rules (timeCredit filed)
#rules (supervision filed)

#disputed "Ground 1 (time credit) is open to a decision on the merits"
  "Ex parte Whiteside (2000) applies § 4 to a later time-credit claim once an application challenging the conviction has been decided. The opinion does not describe the earlier application and does not discuss § 4 for this ground." :
  screen1107 (timeCredit filed) = .merits

#claim "Grounds 2 and 3 (mandatory supervision, good time) are open to a decision on the merits" :
  screen1107 (supervision filed) = .merits

end Cases.C2942140
