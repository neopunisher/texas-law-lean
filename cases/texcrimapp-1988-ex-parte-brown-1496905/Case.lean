import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1988-ex-parte-brown-1496905/case.md`, formalized. -/

namespace Cases.C1496905

open TxLaw.Rules.CR

#date "the application was filed (stand-in day)" (date 1986 1 1)

/-- The proof of sequence was insufficient, though pen packets were in evidence. -/
def application : HabeasCorpus.Application :=
  { filed := date 1986 1 1, inCustody := true, claim := { ground := .sufficiency } }

#rules application

#claim "Sufficiency of the evidence of sequence is not cognizable on habeas corpus" :
  HabeasCorpus.screen1107 application = .notCognizable

#rejected "Ex parte Klasing, so far as overruled: the claim is decided on its merits" :
  HabeasCorpus.screen1107 application = .merits

end Cases.C1496905
