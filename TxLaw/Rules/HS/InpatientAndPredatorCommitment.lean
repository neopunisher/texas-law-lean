import TxLaw.Rules.Core

/-!
# Health and Safety Code §§ 574.034 and 841.003: civil commitment

From the official text, current through 2025 (574.034 amended September 2025).

**Modelled.** The criteria, evidence, limits and length of an order for
temporary inpatient mental health services (§ 574.034(a), (d), (g), (h)), and
who is a sexually violent predator (§ 841.003).

**Not modelled.** Extended services (§ 574.035), Chapter 841's procedure and its
burden of proof (§ 841.062), and what offenses are "sexually violent"
(§ 841.002(8), a finding per conviction). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.Commitment

/-! ## § 574.034: temporary inpatient mental health services -/

/-- (a)(2). -/
inductive Criterion where
  | harmToSelf | harmToOthers | deterioration
  deriving DecidableEq, Repr

structure Proof where
  mentalIllness : Bool
  harmToSelf : Bool := false
  harmToOthers : Bool := false
  /-- (a)(2)(C)(i)–(iii). -/
  severeDistress : Bool := false
  functionalDeterioration : Bool := false
  cannotDecideOnTreatment : Bool := false
  /-- (d): the clear and convincing evidence includes expert testimony. -/
  expertTestimony : Bool := false
  /-- (d): a recent overt act or continuing pattern tending to confirm likely harm. -/
  conductConfirmsHarm : Bool := false
  /-- (d)(2): or tending to confirm distress and deterioration. -/
  conductConfirmsDeterioration : Bool := false
  conductWaived : Bool := false
  /-- (h): charged with an offense involving actual, attempted or threatened serious bodily injury. -/
  chargedWithViolentOffense : Bool := false
  deriving Repr

def meets (p : Proof) : Criterion → Bool
  | .harmToSelf => p.harmToSelf
  | .harmToOthers => p.harmToOthers
  | .deterioration => p.severeDistress && p.functionalDeterioration && p.cannotDecideOnTreatment

/-- (d), as written: conduct confirming either (1) or (2), whichever criterion is found. -/
def evidenceSuffices (p : Proof) : Bool :=
  p.expertTestimony && (p.conductWaived || p.conductConfirmsHarm || p.conductConfirmsDeterioration)

/-- (a), (d) and (h): may the order rest on criterion `c`? -/
def mayOrder (p : Proof) (c : Criterion) : Bool :=
  p.mentalIllness && meets p c && evidenceSuffices p && !p.chargedWithViolentOffense

/-- (g): the longest period an order may specify, in days. -/
def maxDays (longerFoundNecessary : Bool) : Nat := if longerFoundNecessary then 90 else 45

/-! ## § 841.003: sexually violent predator -/

structure History where
  /-- Convictions of sexually violent offenses, and whether a sentence was imposed on each. -/
  convictions : List Bool := []
  /-- A conviction under Penal Code § 21.02 with a sentence imposed. -/
  continuousAbuseSentenced : Bool := false
  /-- (b)(1): a first qualifying event (a conviction however sentenced, a deferred
  adjudication plea, or a juvenile commitment), by its day. -/
  firstEvent : Option Day := none
  /-- (b)(2): a later offense with a conviction and sentence imposed, by the day committed. -/
  laterSentencedOffense : Option Day := none
  deriving Repr

/-- (b). -/
def repeatOffender (h : History) : Bool :=
  (1 < h.convictions.length && h.convictions.any id) || h.continuousAbuseSentenced ||
    (match h.firstEvent, h.laterSentencedOffense with
     | some e, some l => decide (e < l)
     | _, _ => false)

/-- (a). -/
def predator (h : History) (behavioralAbnormality : Bool) : Bool :=
  repeatOffender h && behavioralAbnormality

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.HS, "574.034"), (.HS, "841.002"), (.HS, "841.003"), (.PE, "21.02")]

#guard citesExist cites

/-- **No order without expert testimony**, even when conduct is waived. -/
theorem expert_needed (p : Proof) (c : Criterion) (h : p.expertTestimony = false) :
    mayOrder p c = false := by simp [mayOrder, evidenceSuffices, h]

/-- Harm to others is found; the only confirming conduct shows deterioration. -/
def crossed : Proof :=
  { mentalIllness := true, harmToOthers := true, expertTestimony := true,
    conductConfirmsDeterioration := true }

/-- **The confirming conduct need not match the criterion**, as (d) is written. -/
theorem conduct_need_not_match : mayOrder crossed .harmToOthers = true := by decide

/-- **One conviction of one offense other than § 21.02 never suffices alone.** -/
theorem single_conviction (x b : Bool) : predator { convictions := [x] } b = false := by
  cases x <;> cases b <;> decide

/-- **Two convictions, neither sentenced, do not count** under the first path. -/
theorem no_sentence_no_repeat : repeatOffender { convictions := [false, false] } = false := by
  decide

example : predator { convictions := [true, false] } true = true := by decide
example : predator { continuousAbuseSentenced := true } true = true := by decide
example : predator { firstEvent := some (date 2010 1 1),
                     laterSentencedOffense := some (date 2015 1 1) } false = false := by decide
example : maxDays false = 45 := by decide

namespace CaseLaw

/-- `conduct_need_not_match`. -/
def confirmingConductMatches : OpenQuestion where
  sections := [(.HS, "574.034")]
  question := "§ 574.034(d) asks for conduct confirming 'the likelihood of serious harm ... or \
    the proposed patient's distress and ... deterioration'. Must it confirm the criterion on \
    which the order rests?"
  assumed := "No: either will do, as (d) is written."

theorem confirmingConductMatches_settled : Settled confirmingConductMatches := sorry

end CaseLaw

end TxLaw.Rules.HS.Commitment
