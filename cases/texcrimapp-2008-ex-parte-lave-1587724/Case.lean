import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2008-ex-parte-lave-1587724/case.md`, formalized. -/

namespace Cases.C1587724

#date "the subsequent application was filed" (date 2007 9 1)
def filed : Day := date 2007 9 1

/-- The *Crawford* confrontation claim. -/
def writ (d : Day) : CR.HabeasCorpus.Application :=
  { judgment := { disposition := .death }, filed := d,
    priors := [{ filed := date 1998 1 26 }],
    claim :=
      { ground := .constitutional,
        legalBasis := some ⟨some (date 2004 3 8), some (date 2004 3 8)⟩,
        pleadsViolation := true } }

#rules (writ filed)

#disputed "The subsequent application is dismissed under § 5"
  "Art. 11.071 § 5(d) asks only whether the legal basis was recognized or could have been formulated; non-retroactivity (Ex parte Keith) is case law the block does not model." :
  CR.HabeasCorpus.screen11071 (writ filed) = .barred

end Cases.C1587724
