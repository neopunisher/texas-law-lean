import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-1996-travelers-v-mayfield-1639926/case.md`, formalized. -/

namespace Cases.C1639926

/-- Stand-in: the filing date is not given. -/
def commenced : Day := date 1995 1 1
#date "the suit was filed (stand-in)" (date 1995 1 1)

/-- The pending compensation review suit in which the fees were ordered. -/
def review : FeeClaim :=
  { kind := .other, payer := .corporation, commenced := commenced,
    wonOnClaim := false, presented := none, insurerContract := true }

/-- A claim on the compensation policy itself, for § 38.006. -/
def onPolicy : FeeClaim :=
  { review with kind := .contract, insuranceStatuteGivesFees := false }

#rules review

#claim "Travelers may not be ordered to pay the appointed counsel's fees" :
  feesOwed { review with commenced := commenced } = false

#disputed "§ 38.006 takes Travelers' compensation policy out of chapter 38"
  "Grapevine v. Maryland Lloyds (2000) later held § 38.006 applies only when another statute gives fees; the block follows it, though the plain words support the 1996 sentence" :
  insurerException { onPolicy with commenced := commenced } = true

end Cases.C1639926
