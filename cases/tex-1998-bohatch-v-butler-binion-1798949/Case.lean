import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-1998-bohatch-v-butler-binion-1798949/case.md`, formalized. -/

namespace Cases.C1798949

def commenced : Day := date 1991 10 18
#date "the suit was filed" (date 1991 10 18)

/-- The contract claim against the individual partner defendants. -/
def vsPartners : FeeClaim :=
  { kind := .contract, payer := .individual, commenced := commenced,
    wonOnClaim := true, damages := 35_000_00, presented := some (date 1991 9 1) }

/-- The same claim against the firm itself. -/
def vsFirm : FeeClaim := { vsPartners with payer := .partnership }

#rules vsFirm

#claim "Fee award affirmed against the partner defendants" :
  feesOwed { vsPartners with commenced := commenced } = true

#disputed "Fee award affirmed against the firm, a partnership"
  "Before September 2021 § 38.001 read 'from an individual or corporation', and a partnership is neither; the opinion affirmed the award without discussing the point" :
  feesOwed { vsFirm with commenced := commenced } = true

end Cases.C1798949
