import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2012-ex-parte-henderson-2945728/case.md`, formalized. -/

namespace Cases.C2945728

open TxLaw.Rules.CR.HabeasCorpus

#date "the subsequent application was filed" (date 2007 5 23)
def filed : Day := date 2007 5 23

def judgment : Judgment := { disposition := .death }

/-- The first writ application, denied in 2002. -/
def initialWrit : Prior := { filed := date 1998 11 17 }

/-- Claim 1: bare actual innocence on the changed medical opinion. -/
def innocence (filed : Day) : Application :=
  { judgment := judgment, filed := filed, priors := [initialWrit],
    claim := { ground := .actualInnocence, newEvidence := true,
               factAscertainable := some (date 2007 5 18) } }

/-- Claim 2: constitutional errors, pleaded with innocence. -/
def gateway (filed : Day) : Application :=
  { judgment := judgment, filed := filed, priors := [initialWrit],
    claim := { ground := .constitutional, newEvidence := true, rejectedOnAppeal := true,
               factAscertainable := some (date 2007 5 18),
               pleadsViolation := true, pleadsInnocence := true } }

#rules (innocence filed)

#claim "Article 11.071 is the vehicle" : vehicle judgment = .art11071

#claim "Claim 1 is not barred by art. 11.071 § 5" : barred11071 (innocence filed) = false

#claim "Claim 1 is open to a decision on the merits" : screen11071 (innocence filed) = .merits

#claim "Claim 2 is not barred by art. 11.071 § 5" : barred11071 (gateway filed) = false

#claim "Claim 2 is open to a decision on the merits" : screen11071 (gateway filed) = .merits

end Cases.C2945728
