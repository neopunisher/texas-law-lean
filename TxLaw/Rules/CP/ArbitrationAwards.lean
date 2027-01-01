import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code ch. 171: after the arbitration award

§§ 171.087, 171.088, 171.091, 171.098 and 51.016, from the official text,
current through 2025.

**Modelled.** The grounds to vacate and to modify, the 90-day limits, when the
court must confirm, and what can be appealed.

**Not modelled.** Rehearing (§ 171.089), the Federal Arbitration Act's own
grounds, and whether a ground is proved (findings). A reading aid, not legal
advice.
-/

namespace TxLaw.Rules.CP.ArbitrationAwards

/-- § 171.088(a). -/
inductive Vacatur where
  | corruptionFraudUndueMeans
  | evidentPartiality | arbitratorCorruption | arbitratorMisconduct
  | exceededPowers | refusedPostponement | refusedEvidence | prejudicialHearing
  | noAgreement
  deriving DecidableEq, Repr

/-- (a)(4) has three conditions of its own. -/
def noAgreementGround (agreementExisted adverselyDeterminedUnderB participatedWithoutObjecting : Bool) :
    Bool :=
  !agreementExisted && !adverselyDeterminedUnderB && !participatedWithoutObjecting

/-- § 171.088(b), first sentence: 90 days from delivery of the award. -/
def withinNinety (start filed : Day) : Bool := filed ≤ start.plus 90

/-- (b): under (a)(1) the second sentence counts from when the grounds were
known or should have been. A choice: it replaces the first sentence for (a)(1),
so a fraud found late can still be raised. -/
def vacaturTimely (g : Vacatur) (delivered groundsKnown filed : Day) : Bool :=
  match g with
  | .corruptionFraudUndueMeans => withinNinety groundsKnown filed
  | _ => withinNinety delivered filed

/-- § 171.091(a). -/
inductive Correction where
  | miscalculation | misdescription | notSubmitted | form
  deriving DecidableEq, Repr

def correctable (c : Correction) (meritsUnaffected : Bool) : Bool :=
  match c with
  | .miscalculation | .misdescription => true
  | .notSubmitted | .form => meritsUnaffected

inductive Action where
  | vacate | confirm | modifyThenConfirm | undecided
  deriving DecidableEq, Repr

/-- §§ 171.087, 171.088(c), 171.091(c): what the court does on application to
confirm, once the other applications are decided. -/
def disposition (vacateApplied vacateGranted modifyApplied modifyGranted : Bool) : Action :=
  if vacateApplied && vacateGranted then .vacate
  else if modifyApplied && modifyGranted then .modifyThenConfirm
  else .confirm

/-- § 171.098(a). -/
inductive Order where
  | judgment
  | denyCompel | grantCompel | grantStay | denyStay
  | confirmOrDenyConfirmation | modify
  | vacateNoRehearing | vacateWithRehearing
  deriving DecidableEq, Repr

def appealable : Order → Bool
  | .judgment | .denyCompel | .grantStay | .confirmOrDenyConfirmation | .modify
  | .vacateNoRehearing => true
  | .grantCompel | .denyStay | .vacateWithRehearing => false

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.CP, "171.087"), (.CP, "171.088"), (.CP, "171.091"), (.CP, "171.098"), (.CP, "171.021"),
   (.CP, "171.023"), (.CP, "51.016")]

#guard citesExist cites

/-- **With nothing offered against it, the award is confirmed.** -/
theorem confirm_by_default (x y : Bool) : disposition false x false y = .confirm := by
  cases x <;> cases y <;> rfl

/-- **Sending a case to arbitration is not appealable; refusing to is.** -/
theorem compel_one_way : appealable .grantCompel = false ∧ appealable .denyCompel = true :=
  ⟨rfl, rfl⟩

/-- **A late-found fraud is timely; a late-found excess of power is not.** -/
theorem fraud_tolled :
    vacaturTimely .corruptionFraudUndueMeans (date 2026 1 1) (date 2026 8 1) (date 2026 9 1) = true ∧
    vacaturTimely .exceededPowers (date 2026 1 1) (date 2026 8 1) (date 2026 9 1) = false := by decide

example : withinNinety (date 2026 1 1) (date 2026 4 1) = true := by decide
example : withinNinety (date 2026 1 1) (date 2026 4 2) = false := by decide
example : correctable .form false = false := by decide
example : noAgreementGround false false true = false := by decide

namespace CaseLaw

/-- `vacaturTimely`. -/
def fraudLimitation : OpenQuestion where
  sections := [(.CP, "171.088")]
  question := "§ 171.088(b) gives 90 days from delivery of the award, then says an application \
    under (a)(1) must be made not later than 90 days after the grounds are known. Does the second \
    sentence extend the first for fraud, or add a limit inside it?"
  assumed := "It replaces it: the 90 days run from knowledge (`vacaturTimely`)."

theorem fraudLimitation_settled : Settled fraudLimitation := sorry

end CaseLaw

end TxLaw.Rules.CP.ArbitrationAwards
