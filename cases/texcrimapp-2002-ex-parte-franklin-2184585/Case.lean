import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2002-ex-parte-franklin-2184585/case.md`, formalized. -/

namespace Cases.C2184585

open TxLaw.Rules.CR

#date "the application was filed (stand-in day)" (date 1999 1 1)

/-- Actual innocence on newly discovered evidence. -/
def ground : HabeasCorpus.Claim := { ground := .actualInnocence, newEvidence := true }

/-- A first art. 11.07 application, from prison, after a final conviction. -/
def application : HabeasCorpus.Application :=
  { filed := date 1999 1 1, inCustody := true, claim := ground }

#rules application

#claim "The actual innocence claim is decided on its merits under art. 11.07" :
  HabeasCorpus.vehicle application.judgment = .art1107 ∧
    HabeasCorpus.screen1107 application = .merits

end Cases.C2184585
