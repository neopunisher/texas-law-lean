import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1967-ex-parte-meadows-2464892/case.md`, formalized. -/

namespace Cases.C2464892

open TxLaw.Rules.CR

#date "the application was filed (stand-in day)" (date 1967 1 1)

/-- Robbery, 50 years, inmate; the only ground is that counsel filed no written
waiver of the ten days art. 494 gave to prepare. -/
def filed : Day := date 1967 1 1

def application (d : Day) : HabeasCorpus.Application :=
  { filed := d, inCustody := true, claim := { ground := .statutoryOnly } }

#rules (application filed)

#claim "A statutory violation is no ground for post-conviction relief: not cognizable" :
  HabeasCorpus.screen1107 (application filed) = .notCognizable

#rejected "Austin and Dowden (overruled): the art. 494 ground may be decided for the applicant" :
  HabeasCorpus.screen1107 (application filed) = .merits

end Cases.C2464892
