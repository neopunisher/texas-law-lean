import TxLaw.Rules.Core

/-!
# Family Code §§ 3.001–3.003: separate and community property

From the official text, current through 2025 (all added by Acts 1997, 75th
Leg., ch. 7).

**Modelled.** The three kinds of separate property (§ 3.001), community property
as the rest (§ 3.002), and the presumption with its degree of proof (§ 3.003).

**Not modelled.** Partition and exchange agreements and survivorship agreements
(Tex. Const. art. XVI, § 15; Family Code ch. 4), which can make property
separate that this file calls community; tracing; mixed-character property;
income from separate property. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.MaritalPropertyCharacter

/-- How the spouse came by the property. -/
inductive Acquisition where
  /-- "owned or claimed by the spouse before marriage". § 3.001(1) -/
  | beforeMarriage
  /-- "acquired by the spouse during marriage by gift, devise, or descent". (2) -/
  | gift | devise | descent
  /-- "the recovery for personal injuries sustained by the spouse during
  marriage", of which `lostEarnings` is "recovery for loss of earning capacity
  during marriage". (3) -/
  | injuryRecovery (lostEarnings : Cents)
  /-- Acquired during marriage in any other way: wages, a purchase. -/
  | otherDuringMarriage
  deriving DecidableEq, Repr

/-- The property in two parts, in cents. -/
structure Character where
  separate : Cents
  community : Cents
  deriving DecidableEq, Repr

/-- §§ 3.001–3.002: the character the property has, given how it was acquired. -/
def actual (value : Cents) : Acquisition → Character
  | .beforeMarriage | .gift | .devise | .descent => ⟨value, 0⟩
  | .injuryRecovery lost => ⟨value - min lost value, min lost value⟩
  | .otherDuringMarriage => ⟨0, value⟩

/-- How strongly the acquisition is proved. -/
inductive Proof where
  | none | preponderance | clearAndConvincing
  deriving DecidableEq, Repr

/-- § 3.003: property possessed "during or on dissolution of marriage is
presumed to be community property", and separateness takes "clear and convincing
evidence". -/
def found (value : Cents) (a : Acquisition) (p : Proof) : Character :=
  if p == .clearAndConvincing then actual value a else ⟨0, value⟩

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FA, "3.001"), (.FA, "3.002"), (.FA, "3.003"), (.CN, "16.15")]

#guard citesExist cites

/-- **A preponderance never overcomes the presumption.** -/
theorem preponderance_is_not_enough (v : Cents) (a : Acquisition) :
    found v a .preponderance = ⟨0, v⟩ := rfl

/-- The two parts always add up to the whole. -/
theorem parts_add_up (v : Cents) (a : Acquisition) (p : Proof) :
    (found v a p).separate + (found v a p).community = v := by
  unfold found
  split
  · cases a <;> simp [actual]
    exact Nat.sub_add_cancel (Nat.min_le_right _ _)
  · simp

/-- A personal injury recovery is separate except the lost earning capacity. -/
example : found 100_000_00 (.injuryRecovery 30_000_00) .clearAndConvincing
    = ⟨70_000_00, 30_000_00⟩ := by decide
example : found 50_000_00 .gift .clearAndConvincing = ⟨50_000_00, 0⟩ := by decide
example : found 50_000_00 .gift .none = ⟨0, 50_000_00⟩ := by decide
example : found 80_00 .otherDuringMarriage .clearAndConvincing = ⟨0, 80_00⟩ := by decide

end TxLaw.Rules.FA.MaritalPropertyCharacter
