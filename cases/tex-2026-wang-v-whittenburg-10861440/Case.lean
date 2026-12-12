import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2026-wang-v-whittenburg-10861440/case.md`, formalized. -/

namespace Cases.C10861440

/-- Stand-in: the filing date is not given. -/
def commenced : Day := date 2022 1 1
#date "the suit was filed (stand-in)" (date 2022 1 1)

def suit : FeeClaim :=
  { kind := .contract, payer := .individual, commenced := commenced,
    wonOnClaim := true, damages := 216_112_00, presented := some (date 2021 10 1) }

#rules suit

#claim "Fees are owed for this suit" :
  feesOwed { suit with commenced := commenced } = true

#claim "No fees under § 38.001 without recovered damages" :
  feesOwed { suit with commenced := commenced, damages := 0 } = false

end Cases.C10861440
