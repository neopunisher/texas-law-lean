import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2026-ex-parte-mejia-10779376/case.md`, formalized. -/

namespace Cases.C10779376

#date "the second application was filed" (date 2025 9 1)
def filed : Day := date 2025 9 1

/-- The actual-innocence claim of the -02 application. -/
def innocence (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d,
    priors := [{ filed := date 2014 9 1, result := .merits }],
    claim :=
      { ground := .actualInnocence, newEvidence := true,
        pleadsViolation := true, pleadsInnocence := true } }

#rules (innocence filed)

#claim "The actual-innocence claim is decided on its merits" :
  CR.HabeasCorpus.screen1107 (innocence filed) = .merits

#rejected "The innocence claim is barred as subsequent (dissent)" :
  CR.HabeasCorpus.barred1107 (innocence filed) = true

end Cases.C10779376
