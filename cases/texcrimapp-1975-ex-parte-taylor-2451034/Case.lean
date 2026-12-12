import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1975-ex-parte-taylor-2451034/case.md`, formalized. -/

namespace Cases.C2451034

open TxLaw.Rules.CR

#date "the application was filed (stand-in day)" (date 1974 1 1)
def filed : Day := date 1974 1 1

/-- Life for murder on a 1964 guilty plea; the range given left out death. No
prejudice shown. An earlier application had been decided. -/
def application (d : Day) : HabeasCorpus.Application :=
  { filed := d, inCustody := true,
    priors := [{ filed := date 1972 1 1 }],
    claim := { ground := .statutoryOnly } }

#rules (application filed)

#claim "A misadmonishment without prejudice is no ground on collateral attack" :
  HabeasCorpus.screen1107 (application filed) = .notCognizable

#claim "Relief is denied on the ground, not dismissed as subsequent" :
  (HabeasCorpus.screen1107 (application filed)).dismisses = false

#rejected "Earlier cases (overruled): the admonishment failure may be decided for him" :
  HabeasCorpus.screen1107 (application filed) = .merits

end Cases.C2451034
