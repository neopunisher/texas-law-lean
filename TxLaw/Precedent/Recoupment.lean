import TxLaw.Authority

/-!
# An insurer's claim to be repaid what it paid for the insured

*Texas Ass'n of Counties County Government Risk Management Pool v. Matagorda
County*, 52 S.W.3d 128 (Tex. 2000), and *Excess Underwriters at Lloyd's, London
v. Frank's Casing Crew & Rental Tools, Inc.*, 246 S.W.3d 42 (Tex. 2008). Both
concerned money paid in settlement; *Zurich v. BNSF*, No. 25-0511 (Tex. Dec. 4,
2026), applies the rule to defense costs.

*Frank's Casing* also says, at 48, that an insured's acceptance of a defense
offered under a reservation of rights implies consent to the reservation. It
speaks of keeping the question open, not of adding a repayment term, and the
2026 opinion does not discuss the sentence.

Not modelled: equitable subrogation, Montana law. A reading aid, not legal advice.
-/

namespace TxLaw.Precedent.Recoupment

open TxLaw.Authority

def matagorda : Node :=
  { key := "52_SW3d_128", kind := .precedent
    cite := "Tex. Ass'n of Cntys. Cnty. Gov't Risk Mgmt. Pool v. Matagorda Cnty., 52 S.W.3d 128, 131-32 (Tex. 2000)"
    supplies := "A unilateral reservation-of-rights letter creates no right the policy lacks; it is an offer that silence does not accept, and an insurer that settles a disputed claim may seek reimbursement only with the insured's clear and unequivocal consent."
    source := "data/raw/scotx/precedents/52_SW3d_128.txt"
    words := "a unilateral reservation-of-rights letter cannot create rights not contained in the insurance policy"
    alsoRelies := ["Shoshone First Bank v. Pac. Emps. Ins. Co., 2 P.3d 510 (Wyo. 2000)",
      "2 Williston on Contracts (silence is not assent)"] }

def franksCasing : Node :=
  { key := "246_SW3d_42", kind := .precedent
    cite := "Excess Underwriters at Lloyd's, London v. Frank's Casing Crew & Rental Tools, Inc., 246 S.W.3d 42, 50-51 (Tex. 2008)"
    supplies := "Matagorda County stands: no reimbursement from a reservation letter, and none in equity; an agreement needs a meeting of the minds."
    source := "data/raw/scotx/precedents/246_SW3d_42.txt"
    words := "could not create a reimbursement obligation not contained in the insurance contract"
    restsOn := ["52_SW3d_128"] }

/-- What the insurer can point to. -/
structure Reimbursement where
  /-- The policy itself gives a right to be repaid. -/
  policyProvides : Bool := false
  /-- The insured expressly agreed to repay. -/
  expresslyAgreed : Bool := false
  /-- A meeting of the minds implied from conduct other than silence or taking
  the benefit, plain enough to be the "clear and unequivocal consent"
  *Matagorda County* requires. -/
  impliedMeetingOfMinds : Bool := false
  /-- The insurer sent a unilateral reservation-of-rights letter. -/
  unilateralLetter : Bool := false
  /-- The insured did not answer, and kept accepting the defense or payment. -/
  silentAndAccepted : Bool := false
  deriving DecidableEq, Repr

def mayRecoup (r : Reimbursement) : Bool :=
  r.policyProvides || r.expresslyAgreed || r.impliedMeetingOfMinds

/-- For contrast only, the rule the Court declined to follow (*Colony Insurance
Co. v. G & E Tires & Service, Inc.*, Fla. 2000): the letter plus acceptance of
the defense is enough. -/
def mayRecoupByLetter (r : Reimbursement) : Bool :=
  mayRecoup r || (r.unilateralLetter && r.silentAndAccepted)

/-- Letters and silence never change the answer. -/
theorem letters_do_not_matter (r : Reimbursement) (l s : Bool) :
    mayRecoup { r with unilateralLetter := l, silentAndAccepted := s } = mayRecoup r := rfl

end TxLaw.Precedent.Recoupment
