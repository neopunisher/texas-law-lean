import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-1995-great-american-v-north-austin-mud-2426768/case.md`, formalized. -/

namespace Cases.C2426768

/-- Stand-in: suit filed after the April 1989 notice. -/
def commenced : Day := date 1990 1 1
#date "the suit was filed (stand-in)" (date 1990 1 1)

def onBond : FeeClaim :=
  { kind := .contract, payer := .corporation, commenced := commenced,
    wonOnClaim := true, damages := 397_503_20, presented := some (date 1989 4 4),
    insurerContract := true, insuranceStatuteGivesFees := false }

#rules onBond

#claim "The surety is liable for attorney's fees under § 38.001 on its bond" :
  feesOwed { onBond with commenced := commenced } = true

end Cases.C2426768
