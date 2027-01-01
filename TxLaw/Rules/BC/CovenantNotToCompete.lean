import TxLaw.Rules.Core

/-!
# Business and Commerce Code §§ 15.50–15.52: covenants not to compete

From the official text, current through 2025 (§§ 15.50, 15.501 and 15.52
amended or added effective September 1, 2025). The block applies the current
text; which agreements the 2025 act reaches is not modelled.

**Modelled.** The general standard (§ 15.50(a)), the physician and health care
practitioner requirements (§§ 15.50(b)–(d), 15.501), the burden of proof and
reformation (§ 15.51(b), (c)).

**Not modelled.** § 15.05, and what is reasonable (a finding). A reading aid,
not legal advice.
-/

namespace TxLaw.Rules.BC.CovenantNotToCompete

inductive Worker where
  | physician | dentist | nurse | physicianAssistant | other
  deriving DecidableEq, Repr

structure Covenant where
  /-- (a): "ancillary to or part of an otherwise enforceable agreement". -/
  ancillary : Bool
  /-- Time, area and scope are reasonable and no greater than necessary. -/
  reasonable : Bool
  /-- (b)(2) / 15.501(b)(1): the buyout, and the salary and wages it may not exceed. -/
  buyout : Option Cents := none
  annualPay : Cents := 0
  /-- The day employment ended and the day the covenant expires. -/
  ended : Day := date 2026 1 1
  expires : Day := date 2027 1 1
  /-- Radius in miles around the primary practice location. -/
  radiusMiles : Nat := 0
  conspicuouslyWritten : Bool := false
  /-- (b)(1)(A)–(C) and (3): patient list, records, format, acute care. -/
  patientTerms : Bool := false
  deriving Repr

/-- The four requirements §§ 15.50(b) and 15.501(b) share. -/
def practitionerTerms (c : Covenant) : Bool :=
  c.buyout.any (· ≤ c.annualPay) && decide (c.expires ≤ plusYears c.ended 1) &&
    decide (c.radiusMiles ≤ 5) && c.conspicuouslyWritten

/-- § 15.50(d): a physician discharged involuntarily without good cause. -/
def voidOnDischarge (w : Worker) (involuntary goodCause : Bool) : Bool :=
  w == .physician && involuntary && !goodCause

/-- Enforceable as written. A choice: (a) applies to every covenant, and the
profession's requirements come on top of it ("subject to any applicable
provision of Subsection (b) and Section 15.501"). -/
def enforceable (w : Worker) (c : Covenant) (involuntary goodCause : Bool) : Bool :=
  c.ancillary && c.reasonable && !voidOnDischarge w involuntary goodCause &&
    match w with
    | .physician => practitionerTerms c && c.patientTerms
    | .dentist | .nurse | .physicianAssistant => practitionerTerms c
    | .other => true

/-- § 15.51(b): the promisee carries the burden when the agreement is mainly for
personal services. -/
def promiseeHasBurden (primarilyPersonalServices : Bool) : Bool := primarilyPersonalServices

structure Remedy where
  damages : Bool
  injunction : Bool
  deriving DecidableEq, Repr

/-- § 15.51(a), (c): what may be awarded for a breach before any reformation. An
unreasonable but ancillary covenant is reformed and enforced only by injunction. -/
def remedy (ancillary reasonable : Bool) : Remedy :=
  if !ancillary then ⟨false, false⟩
  else if reasonable then ⟨true, true⟩
  else ⟨false, true⟩

/-- (c): fees for the promisor, in a personal-services case. -/
def promisorFees (personalServices knewUnreasonable soughtTooMuch : Bool) : Bool :=
  personalServices && knewUnreasonable && soughtTooMuch

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.BC, "15.50"), (.BC, "15.501"), (.BC, "15.51"), (.BC, "15.52"), (.BC, "15.05")]

#guard citesExist cites

/-- **No covenant survives without an enforceable agreement to hang on.** -/
theorem ancillary_needed (w : Worker) (c : Covenant) (i g : Bool) (h : c.ancillary = false) :
    enforceable w c i g = false := by simp [enforceable, h]

/-- **Overbreadth costs the damages, not the injunction.** -/
theorem overbroad_no_damages : remedy true false = ⟨false, true⟩ := rfl

def sixMiles : Covenant :=
  { ancillary := true, reasonable := true, buyout := some 100_000_00, annualPay := 100_000_00, radiusMiles := 6, conspicuouslyWritten := true }

example : enforceable .nurse sixMiles false true = false := by decide
example : enforceable .nurse { sixMiles with radiusMiles := 5 } false true = true := by decide
example : enforceable .physician { sixMiles with radiusMiles := 5 } false true = false := by decide
example : enforceable .other sixMiles false true = true := by decide
/-- The good-cause rule is for physicians alone. -/
example : voidOnDischarge .nurse true false = false := by decide

end TxLaw.Rules.BC.CovenantNotToCompete
