import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2004-ex-parte-townsend-1485332/case.md`, formalized. -/

namespace Cases.C1485332

open TxLaw.Rules.CR

#date "the application was filed (stand-in day)" (date 2003 1 1)

/-- A constitutional ground that the record of an appeal from the revocation
judgment could have carried. -/
def ground : HabeasCorpus.Claim :=
  { ground := .constitutional, couldHaveAppealed := true }

def filed : Day := date 2003 1 1

/-- The first art. 11.07 application in the cocaine case. -/
def application : HabeasCorpus.Application :=
  { filed := filed, inCustody := true, claim := ground }

#rules application

#claim "The stacking claim is forfeited: not cognizable" :
  HabeasCorpus.screen1107 application = .notCognizable

#rejected "Barley: the stacking claim may be decided on its merits" :
  HabeasCorpus.screen1107 application = .merits

end Cases.C1485332
