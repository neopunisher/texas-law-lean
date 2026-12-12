import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-ex-parte-arnold-1569194/case.md`, formalized. -/

namespace Cases.C1569194

open TxLaw.Rules.CR

#date "the habeas application was filed (stand-in day)" (date 1978 1 1)
def filed : Day := date 1978 1 1

/-- Felony DWI on a guilty plea, two years probated; the prior used to make it a
felony had been dismissed after probation. -/
def application (d : Day) : HabeasCorpus.Application :=
  { judgment := { disposition := .communitySupervision }, filed := d,
    inCustody := false, claim := { ground := .jurisdiction } }

#rules (application filed)

#disputed "Partial relief granted to a probationer on an art. 11.07 application"
  "Art. 11.07 reaches only a final felony conviction; a probated sentence was not a final conviction. The court did not address it." :
  (HabeasCorpus.screen1107 (application filed)).dismisses = false

end Cases.C1569194
