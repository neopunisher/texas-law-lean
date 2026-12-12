import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2026-ex-parte-alejandrez-10968568/case.md`, formalized. -/

namespace Cases.C10968568

#date "the application was filed" (date 2025 1 1)
def filed : Day := date 2025 1 1

def writ (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d, inCustody := false, collateralConsequence := true,
    claim := { ground := .constitutional, newEvidence := true } }

#rules (writ filed)

#claim "The claim is decided on its merits although the sentence has discharged" :
  CR.HabeasCorpus.screen1107 (writ filed) = .merits

#claim "The application is not dismissed" :
  (CR.HabeasCorpus.screen1107 (writ filed)).dismisses = false

end Cases.C10968568
