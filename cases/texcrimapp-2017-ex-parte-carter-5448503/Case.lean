import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2017-ex-parte-carter-5448503/case.md`, formalized. -/

namespace Cases.C5448503

#date "the applications were filed" (date 2016 1 1)
def filed : Day := date 2016 1 1

/-- A record-based complaint about the cumulation order, pressed as a due
process violation, that could have been raised on direct appeal. -/
def writ (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d,
    claim := { ground := .constitutional, couldHaveAppealed := true } }

#rules (writ filed)

#claim "The improper-cumulation claim is not cognizable" :
  CR.HabeasCorpus.screen1107 (writ filed) = .notCognizable

#claim "The applications are denied, not dismissed" :
  (CR.HabeasCorpus.screen1107 (writ filed)).dismisses = false

#rejected "The claim may be decided on its merits" :
  CR.HabeasCorpus.screen1107 (writ filed) = .merits

end Cases.C5448503
