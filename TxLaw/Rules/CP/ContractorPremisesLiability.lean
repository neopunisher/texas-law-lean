import TxLaw.Rules.Core

/-!
# Civil Practice & Remedies Code ch. 95: a property owner and a contractor's injuries

From the official text, current through 2025 (added by Acts 1995, 74th Leg.,
ch. 136).

**Modelled.** Which claims the chapter reaches (§§ 95.001–95.002), the owner's
two conditions of liability (§ 95.003), and the deduction of workers'
compensation benefits (§ 95.004).

**Not modelled.** Negligence itself and its defenses: where the chapter does not
bar a claim, the claimant must still prove it. Whether control or knowledge
existed is a finding. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.ContractorPremisesLiability

inductive Defendant where
  | propertyOwner | contractor | subcontractor
  deriving DecidableEq, Repr

/-- Who was hurt, or whose property was damaged. § 95.002(1) -/
inductive Injured where
  | owner | contractor | subcontractor
  /-- An employee of a contractor or of a subcontractor. -/
  | contractorEmployee
  /-- A passer-by, customer or anyone else. -/
  | otherPerson
  deriving DecidableEq, Repr

/-- What the owner kept a say in. § 95.003(1) -/
inductive Control where
  /-- "the right to order the work to start or stop". -/
  | startOrStop
  /-- "to inspect progress or receive reports". -/
  | inspectOrReceiveReports
  /-- "some control over the manner in which the work is performed". -/
  | mannerOfWork
  deriving DecidableEq, Repr

structure Claim where
  /-- "a claim for damages caused by negligence". § 95.001(1) -/
  negligence : Bool := true
  defendant : Defendant
  injured : Injured
  /-- The property is "primarily used for commercial or business purposes".
  § 95.001(3) -/
  commercialProperty : Bool := true
  /-- It "arises from the condition or use of an improvement" that "the
  contractor or subcontractor constructs, repairs, renovates, or modifies".
  § 95.002(2) -/
  fromImprovementWorkedOn : Bool := true
  control : List Control := []
  /-- "actual knowledge of the danger or condition". § 95.003(2) -/
  actualKnowledge : Bool := false
  /-- "failed to adequately warn". § 95.003(2) -/
  failedToWarn : Bool := false
  deriving DecidableEq, Repr

/-- § 95.002 with § 95.001: does the chapter apply to the claim? A property
owner is one who owns commercial or business property. -/
def applies (c : Claim) : Bool :=
  c.negligence && c.injured != .otherPerson && c.fromImprovementWorkedOn &&
    (c.defendant != .propertyOwner || c.commercialProperty)

/-- § 95.003(1): control of the manner of work, not the rights it sets aside. -/
def controls (c : Claim) : Bool := c.control.contains .mannerOfWork

/-- § 95.003(1)–(2), both: "unless ... (1) ...; and (2) ...". -/
def exceptionMet (c : Claim) : Bool := controls c && c.actualKnowledge && c.failedToWarn

/-- § 95.003 speaks of a property owner and harm to "a contractor,
subcontractor, or an employee" of one. -/
def reachedBy003 (c : Claim) : Bool :=
  c.defendant == .propertyOwner &&
    (c.injured == .contractor || c.injured == .subcontractor || c.injured == .contractorEmployee)

inductive Result where
  /-- The chapter does not apply; other law governs. -/
  | chapterDoesNotApply
  /-- § 95.003: "A property owner is not liable". -/
  | ownerNotLiable
  /-- The chapter does not bar the claim. -/
  | notBarred
  deriving DecidableEq, Repr

def result (c : Claim) : Result :=
  if !applies c then .chapterDoesNotApply
  else if reachedBy003 c && !exceptionMet c then .ownerNotLiable
  else .notBarred

/-- § 95.004's own scope: harm "to a contractor, a subcontractor, or an employee"
of one, from an improvement being worked on. It does not ask for negligence; a
property owner is still one of commercial or business property. -/
def reachedBy004 (c : Claim) : Bool :=
  (c.injured == .contractor || c.injured == .subcontractor || c.injured == .contractorEmployee) &&
    c.fromImprovementWorkedOn && (c.defendant != .propertyOwner || c.commercialProperty)

/-- § 95.004: the judge deducts workers' compensation benefits from the damages,
only if the carrier's "subrogation rights have been waived". -/
def afterDeduction (c : Claim) (damages benefits : Cents) (subrogationWaived : Bool) : Cents :=
  if reachedBy004 c && subrogationWaived then damages - benefits else damages

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CP, "95.001"), (.CP, "95.002"), (.CP, "95.003"), (.CP, "95.004")]

#guard citesExist cites

/-- **Control without knowledge, or knowledge without control, is not enough.** -/
theorem both_conditions_needed (c : Claim) (h : controls c = false ∨ c.actualKnowledge = false) :
    exceptionMet c = false := by
  rcases h with h | h <;> simp [exceptionMet, h]

/-- **The right to stop the work, inspect it or get reports is not control.** -/
theorem stop_and_inspect_is_not_control (c : Claim)
    (h : c.control = [.startOrStop, .inspectOrReceiveReports]) : controls c = false := by
  simp [controls, h]

/-- The chapter does not protect an owner from a passer-by's claim. -/
theorem passerby_outside_chapter (c : Claim) (h : c.injured = .otherPerson) :
    result c = .chapterDoesNotApply := by
  simp [result, applies, h]

example : result { defendant := .propertyOwner, injured := .contractorEmployee }
    = .ownerNotLiable := by decide
example : result {
    defendant := .propertyOwner, injured := .contractorEmployee,
    control := [.mannerOfWork], actualKnowledge := true, failedToWarn := true }
    = .notBarred := by decide
example : result { defendant := .contractor, injured := .subcontractor } = .notBarred := by decide
example : result {
    defendant := .propertyOwner, injured := .contractor, commercialProperty := false }
    = .chapterDoesNotApply := by decide
private def employeeSues : Claim :=
  { defendant := .propertyOwner, injured := .contractorEmployee }

example : afterDeduction employeeSues 500_000_00 80_000_00 true = 420_000_00 := by decide
example : afterDeduction employeeSues 500_000_00 80_000_00 false = 500_000_00 := by decide
/-- A passer-by's damages are not reduced. -/
example : afterDeduction { defendant := .contractor, injured := .otherPerson }
    500_000_00 80_000_00 true = 500_000_00 := by decide

end TxLaw.Rules.CP.ContractorPremisesLiability
