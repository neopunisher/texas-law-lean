import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2023-ex-parte-long-9411197/case.md`, formalized. -/

namespace Cases.C9411197

#date "the second application was filed" (date 2018 6 1)
def filed : Day := date 2018 6 1

/-- The *Atkins* claim, raised again on *Moore v. Texas*. -/
def writ (d : Day) : CR.HabeasCorpus.Application :=
  { judgment := { disposition := .death }, filed := d,
    priors := [{ filed := date 2008 1 1 }],
    claim :=
      { ground := .constitutional, newEvidence := true, presentedBefore := true,
        legalBasis := some { recognized := some (date 2017 3 28) },
        pleadsViolation := true } }

#rules (writ filed)

#disputed "The re-raised Atkins claim is decided on its merits"
  "Art. 11.071 § 5(a)(1) asks that the claims have not been presented previously; this one had been. Open question representedOnNewBasis." :
  CR.HabeasCorpus.screen11071 (writ filed) = .merits

end Cases.C9411197
