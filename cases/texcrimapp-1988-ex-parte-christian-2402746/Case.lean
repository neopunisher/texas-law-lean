import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1988-ex-parte-christian-2402746/case.md`, formalized. -/

namespace Cases.C2402746

open TxLaw.Rules.CR

#date "the application was filed (stand-in day)" (date 1987 1 1)

/-- The proof of sequence was insufficient, though pen packets were in evidence. -/
def application : HabeasCorpus.Application :=
  { filed := date 1987 1 1, inCustody := true, claim := { ground := .sufficiency } }

#rules application

#claim "The sequence complaint is a sufficiency claim, not cognizable on habeas corpus" :
  HabeasCorpus.screen1107 application = .notCognizable

end Cases.C2402746
