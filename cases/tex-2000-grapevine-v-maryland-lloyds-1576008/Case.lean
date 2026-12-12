import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2000-grapevine-v-maryland-lloyds-1576008/case.md`, formalized. -/

namespace Cases.C1576008

/-- Stand-in: the federal suit was filed before May 1998. -/
def commenced : Day := date 1997 1 1
#date "the suit was filed (stand-in)" (date 1997 1 1)

def policySuit : FeeClaim :=
  { kind := .contract, payer := .corporation, commenced := commenced,
    wonOnClaim := true, damages := 1_00, presented := some (date 1996 11 1),
    insurerContract := true, insuranceStatuteGivesFees := false }

#rules policySuit

#claim "The insurer is liable for fees under § 38.001 although listed in § 38.006" :
  feesOwed { policySuit with commenced := commenced } = true

#claim "Not where the insurer is liable for fees under another statutory scheme" :
  feesOwed { policySuit with commenced := commenced, insuranceStatuteGivesFees := true } = false

#rejected "Maryland's reading: § 38.006 exempts a listed insurer outright" :
  insurerException { policySuit with commenced := commenced } = true

end Cases.C1576008
