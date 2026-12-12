import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-1993-ector-county-v-stringer-2364492/case.md`, formalized. -/

namespace Cases.C2364492

def commenced : Day := date 1989 8 1
#date "the suit was filed (August 1989)" (date 1989 8 1)

def stringer : FeeClaim :=
  { kind := .renderedServices, payer := .government, commenced := commenced,
    wonOnClaim := false, presented := some (date 1989 7 1) }

#rules stringer

#claim "No attorney's fees: the constables did not succeed" :
  feesOwed { stringer with commenced := commenced } = false

#claim "No fees without success, whoever the payer" :
  feesOwed { stringer with commenced := commenced, payer := .individual } = false

#rejected "court of appeals: fees under § 38.001(1)" :
  feesOwed { stringer with commenced := commenced } = true

end Cases.C2364492
