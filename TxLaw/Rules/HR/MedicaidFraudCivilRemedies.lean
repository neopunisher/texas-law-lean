import TxLaw.Rules.Core

/-!
# Human Resources Code § 36.052: civil remedies for Medicaid fraud

From the official text, current through 2025 (last amended 2023, S.B. 745).

**Modelled.** § 36.052(a): liability for an unlawful act is the sum of
(1) the payment or benefit, (2) interest on it, (3) a civil penalty for each
unlawful act, in one of two ranges, and (4) twice the payment. (a)(3)(A) and
(B): the penalty ranges, whose ends are raised to the figures "imposed as
provided by 31 U.S.C. Section 3729(a)" when those are higher; the federal
figures are parameters. The persons (a)(3)(A) names, through § 48.002(a)(1)
and (a)(8)(A). (c): the reduced total of "not more than two times" the
payment, and its two findings, with the 30-day count under Government Code
§ 311.014 (made applicable by § 1.002).

**Stated as theorems, not settled quietly.** (c) sets a ceiling and no floor
(`c_has_no_floor`), though § 36.006 leaves other remedies open. (a)(2) fixes the rate and the period of interest but not
whether it compounds (`compounding_is_not_settled`). Whether (c) is mandatory
or permissive is a choice, resolved by § 311.016(1) ("May" creates
discretionary authority) and recorded (`may_reading_matters`).

**Not modelled.** Whether an unlawful act happened (§ 36.002) or the person
acted "knowingly" (§ 36.0011); the value of the payment or benefit itself;
which prejudgment interest rate is "in effect" (taken as a parameter); the
(b) factors, which guide the choice within the penalty range but do not move
it; venue under (d); the attorney general's options under (e); costs and fees
under § 36.007; calendar facts (weekends, holidays) for § 311.014(b), which
are supplied as a number of days. This is a reading aid, not legal advice.

Money is in cents (`5_500_00` is $5,500), typed `Nat` rather than Core's
`Cents` abbreviation because `omega` does not look through the abbreviation.
Days are day numbers.
-/

namespace TxLaw.Rules.HR.MedicaidFraudCivilRemedies

/-! ## 1. Types -/

/-- The figures "imposed as provided by 31 U.S.C. Section 3729(a)", in cents.
Federal law, not in this project: supplied. `0` means the federal figure does
not exceed the state one, so has no effect. Invariant expected of the caller:
`minimum` must not exceed `max 11_000_00 maximum`, or the (B) range is empty;
`withinA` checks this (`rangesOk`) rather than trusting it. -/
structure Federal where
  /-- The federal minimum penalty. (a)(3)(A), (a)(3)(B), "not less than" -/
  minimum : Nat := 0
  /-- The federal maximum penalty. (a)(3)(A), (a)(3)(B), "not more than" -/
  maximum : Nat := 0
  deriving DecidableEq, Repr

/-- A person injured by an unlawful act, described as § 48.002 describes. -/
structure Person where
  /-- Age in whole years. § 48.002(a)(1), (a)(8); "younger than 18" in (a)(3)(A) -/
  age : Nat
  /-- A mental, physical, or intellectual or developmental disability "that
  substantially impairs the person's ability to provide adequately for the
  person's care or protection". § 48.002(a)(8) -/
  disability : Bool := false
  /-- Has had the disabilities of minority removed. § 48.002(a)(8)(B) -/
  minorityRemoved : Bool := false
  deriving DecidableEq, Repr

/-- One unlawful act. (a)(3): the penalty is "for each unlawful act". -/
structure UnlawfulAct where
  /-- The persons the act results in injury to. (a)(3)(A), (a)(3)(B) -/
  injured : List Person := []
  deriving DecidableEq, Repr

/-- What (a) asks about the money and the acts. Days are day numbers. -/
structure Case where
  /-- "the amount of any payment or the value of any monetary or in-kind
  benefit", including any payment to a third party, in cents. (a)(1) -/
  payment : Nat
  /-- "the prejudgment interest rate in effect on the day the payment or
  benefit was received or paid", in basis points a year. (a)(2) -/
  rateBp : Nat := 0
  /-- The day the payment or benefit was received or paid. (a)(2) -/
  receivedDay : Nat := 0
  /-- "the date that the state recovers" the payment or value. (a)(2) -/
  recoveredDay : Nat := 0
  /-- The unlawful acts committed. (a)(3) -/
  acts : List UnlawfulAct := []
  deriving DecidableEq, Repr

/-- What (c) asks the trier of fact to find. -/
structure Report where
  /-- "the date on which the person first obtained the information". (c)(1) -/
  obtainedDay : Nat
  /-- The day the person furnished the information to the attorney general. (c)(1), (c)(2) -/
  furnishedDay : Nat
  /-- The person furnished "all information known to the person about the
  unlawful act". (c)(1) -/
  furnishedAll : Bool := true
  /-- Days by which the period is extended because its last day is a
  Saturday, Sunday or legal holiday (Gov't Code § 311.014(b)); supplied,
  since no calendar is modelled. -/
  extension : Nat := 0
  /-- The day the attorney general began "an investigation under this
  chapter", if one has begun. (c)(2) -/
  investigationDay : Option Nat := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 48.002(a)(1): "'Elderly person' means a person 65 years of age or older." -/
def elderly (p : Person) : Bool := 65 ≤ p.age

/-- § 48.002(a)(8)(A): a person with a disability who is "18 years of age or older". -/
def disabled8A (p : Person) : Bool := p.disability && 18 ≤ p.age

/-- § 48.002(a)(8) in full: (A), or (B) "under 18 years of age and who has had
the disabilities of minority removed". (a)(3)(A) cites only (8)(A). -/
def disabled8 (p : Person) : Bool :=
  p.disability && (18 ≤ p.age || (p.age < 18 && p.minorityRemoved))

/-- (a)(3)(A): "an elderly person, ... a person with a disability, as defined by
Section 48.002(a)(8)(A), or a person younger than 18 years of age". -/
def a3APerson (p : Person) : Bool := elderly p || disabled8A p || p.age < 18

/-- (a)(3)(A): an act "that results in injury to" a person it names. -/
def a3A (a : UnlawfulAct) : Bool := a.injured.any a3APerson

/-- (a)(3)(B): an act "that does not result in injury to a person described by
Paragraph (A)". -/
def a3B (a : UnlawfulAct) : Bool := !a3A a

/-- (a)(3)(A) and (B), lower end: "not less than $5,500 or the minimum amount
imposed as provided by 31 U.S.C. Section 3729(a), if that amount exceeds $5,500". -/
def a3Min (fed : Federal) : Nat := max 5_500_00 fed.minimum

/-- (a)(3)(A), upper end: "not more than $15,000 or the maximum amount ... if
that amount exceeds $15,000". -/
def a3AMax (fed : Federal) : Nat := max 15_000_00 fed.maximum

/-- (a)(3)(B), upper end: "not more than $11,000 or the maximum amount ... if
that amount exceeds $11,000". -/
def a3BMax (fed : Federal) : Nat := max 11_000_00 fed.maximum

/-- The highest penalty for one act: (A) if it injured a person (A) names, else (B). -/
def penaltyMax (fed : Federal) (a : UnlawfulAct) : Nat :=
  if a3A a then a3AMax fed else a3BMax fed

/-- (a)(3), "for each unlawful act": the lowest total penalty. -/
def totalPenaltyMin (fed : Federal) (acts : List UnlawfulAct) : Nat :=
  (acts.map fun _ => a3Min fed).sum

/-- (a)(3), "for each unlawful act": the highest total penalty. -/
def totalPenaltyMax (fed : Federal) (acts : List UnlawfulAct) : Nat :=
  (acts.map (penaltyMax fed)).sum

/-- (a)(1): "the amount of any payment or the value of any ... benefit". -/
def a1 (c : Case) : Nat := c.payment

/-- (a)(2): interest at the rate in effect on the day received, "for the period
from the date the benefit was received or paid to the date that the state
recovers". **A choice:** simple interest on a 365-day year, rounded down.
(a)(2) does not say; Finance Code § 304.104 says prejudgment interest "does
not compound", but § 304.101 confines that subchapter to wrongful death,
personal injury and property damage cases. Days counted as
`recoveredDay - receivedDay` (one endpoint excluded); the text does not say
whether both ends of the period count. See `compounding_is_not_settled`. -/
def a2 (c : Case) : Nat :=
  c.payment * c.rateBp * (c.recoveredDay - c.receivedDay) / (10000 * 365)

/-- (a)(4): "two times the amount of the payment or the value of the benefit". -/
def a4 (c : Case) : Nat := 2 * c.payment

/-- (a): the least a person is liable for: (1) + (2) + (3) at its floor + (4). -/
def fullMin (fed : Federal) (c : Case) : Nat :=
  a1 c + a2 c + totalPenaltyMin fed c.acts + a4 c

/-- (a): the most a person is liable for: (1) + (2) + (3) at its ceiling + (4). -/
def fullMax (fed : Federal) (c : Case) : Nat :=
  a1 c + a2 c + totalPenaltyMax fed c.acts + a4 c

/-- The federal figures leave the narrower (B) range non-empty, so every act
has some lawful penalty; (A)'s ceiling is never below (B)'s. -/
def rangesOk (fed : Federal) : Bool := a3Min fed ≤ a3BMax fed

/-- A total the trier of fact may assess under (a). The `rangesOk` guard stops
summed floors and ceilings from accepting a total when the per-act ranges are
empty and no per-act assignment exists. -/
def withinA (fed : Federal) (c : Case) (total : Nat) : Bool :=
  rangesOk fed && fullMin fed c ≤ total && total ≤ fullMax fed c

/-- (c)(1): furnished "all information known to the person about the unlawful
act not later than the 30th day after the date on which the person first
obtained the information". Gov't Code § 311.014(a) excludes the first day;
(b) extends a period ending on a weekend or holiday. -/
def c1 (r : Report) : Bool :=
  r.furnishedAll && r.furnishedDay ≤ r.obtainedDay + 30 + r.extension

/-- (c)(2): "at the time the person furnished all the information ..., the
attorney general had not yet begun an investigation under this chapter".
**A choice:** in whole days, an investigation begun on the day of furnishing
counts as already begun; the text speaks of a moment, which days cannot split. -/
def c2 (r : Report) : Bool :=
  match r.investigationDay with
  | none => true
  | some d => r.furnishedDay < d

/-- (c): the trier of fact "finds that" (1) and (2). -/
def cFound (r : Report) : Bool := c1 r && c2 r

/-- (c): "a total of not more than two times the amount of a payment or the
value of a benefit described by Subsection (a)(1)". -/
def withinC (c : Case) (total : Nat) : Bool := total ≤ 2 * a1 c

/-- A total the trier of fact may assess under § 36.052. **A choice:** (c) is
read as permissive: on the (c) findings the trier "may" stay within (c), or
assess under (a). Gov't Code § 311.016(1): "'May' creates discretionary
authority or grants permission". (a)'s "Except as provided by Subsection (c)"
is consistent with either reading. See `may_reading_matters`. -/
def permitted (fed : Federal) (c : Case) (r : Report) (total : Nat) : Bool :=
  withinA fed c total || (cFound r && withinC c total)

/-- Not adopted: a count of 30 days that includes the day the information was
obtained as day 1, so the last day is `obtainedDay + 29`. § 311.014(a) ("the
first day is excluded") rules this out; used only by `c1_inclusive_is_a_day_short`. -/
def c1Inclusive (r : Report) : Bool :=
  r.furnishedAll && r.furnishedDay ≤ r.obtainedDay + 29 + r.extension

/-- The other reading: on the (c) findings the ceiling of (c) binds. -/
def permittedMandatory (fed : Federal) (c : Case) (r : Report) (total : Nat) : Bool :=
  if cFound r then withinC c total else withinA fed c total

/-- Compound interest, compounded once a year for whole years. Not what this
file assumes: used only by `compounding_is_not_settled`. -/
def compoundAnnual (principal rateBp : Nat) : Nat → Nat
  | 0 => principal
  | n + 1 => let p := compoundAnnual principal rateBp n; p + p * rateBp / 10000

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.HR, "36.052"), (.HR, "36.006"), (.HR, "36.001"), (.HR, "36.0011"), (.HR, "36.007"), (.HR, "36.051"),
   (.HR, "48.002"), (.HR, "1.002"), (.GV, "311.002"), (.GV, "311.014"), (.GV, "311.016"),
   (.GV, "311.026"), (.FI, "304.003"), (.FI, "304.101"), (.FI, "304.102"), (.FI, "304.103"),
   (.FI, "304.104")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The penalty ranges -/

/-- The federal figures only raise the range: the floor is never below $5,500
and the ceilings never below $15,000 and $11,000. -/
theorem federal_only_raises (fed : Federal) :
    5_500_00 ≤ a3Min fed ∧ 15_000_00 ≤ a3AMax fed ∧ 11_000_00 ≤ a3BMax fed := by
  simp only [a3Min, a3AMax, a3BMax]
  omega

/-- Higher federal figures never lower either end of either range. -/
theorem federal_monotone (fed fed' : Federal)
    (hmin : fed.minimum ≤ fed'.minimum) (hmax : fed.maximum ≤ fed'.maximum) :
    a3Min fed ≤ a3Min fed' ∧ a3AMax fed ≤ a3AMax fed' ∧ a3BMax fed ≤ a3BMax fed' := by
  simp only [a3Min, a3AMax, a3BMax]
  omega

/-- Federal figures at or below the state ones change nothing: the range is
$5,500–$15,000 under (A) and $5,500–$11,000 under (B). -/
theorem federal_low_is_inert (fed : Federal)
    (hmin : fed.minimum ≤ 5_500_00) (hmax : fed.maximum ≤ 11_000_00) :
    a3Min fed = 5_500_00 ∧ a3AMax fed = 15_000_00 ∧ a3BMax fed = 11_000_00 := by
  simp only [a3Min, a3AMax, a3BMax]
  omega

/-- Neither range is empty, provided the federal minimum does not exceed the
federal maximum (a fact of federal law, assumed here, not proved). -/
theorem ranges_nonempty (fed : Federal) (h : fed.minimum ≤ fed.maximum) :
    a3Min fed ≤ a3BMax fed ∧ a3BMax fed ≤ a3AMax fed := by
  simp only [a3Min, a3AMax, a3BMax]
  omega

/-- The `rangesOk` guard in `withinA` holds whenever the federal minimum does
not exceed the federal maximum, and fails for a federal minimum above $11,000
supplied with no maximum: then (B) has no lawful penalty. -/
theorem rangesOk_iff (fed : Federal) :
    rangesOk fed = true ↔ fed.minimum ≤ max 11_000_00 fed.maximum := by
  unfold rangesOk a3Min a3BMax
  rw [decide_eq_true_iff, Nat.max_def, Nat.max_def]
  split <;> split <;> omega

/-- When the federal maximum reaches $15,000, (A) and (B) have the same
range: injury to an elderly person, a person with a disability or a child
then makes no difference to the bounds, only to the (b) factors. -/
theorem ranges_merge (fed : Federal) (h : 15_000_00 ≤ fed.maximum) :
    a3AMax fed = a3BMax fed := by
  simp only [a3AMax, a3BMax]
  omega

/-- Injury to a person (A) names can only raise the ceiling for that act. -/
theorem injury_never_lowers_ceiling (fed : Federal) (a : UnlawfulAct) :
    a3BMax fed ≤ penaltyMax fed a := by
  unfold penaltyMax a3AMax a3BMax
  split <;> omega

/-- "For each unlawful act": the floor of the total penalty is the number of
acts times the floor for one. -/
theorem totalPenaltyMin_eq (fed : Federal) (acts : List UnlawfulAct) :
    totalPenaltyMin fed acts = acts.length * a3Min fed := by
  unfold totalPenaltyMin
  induction acts with
  | nil => simp
  | cons a as ih => simp only [List.map_cons, List.sum_cons, List.length_cons] at *; rw [ih, Nat.succ_mul]; omega

/-- The floor of the total penalty never exceeds its ceiling. -/
theorem totalPenalty_min_le_max (fed : Federal) (h : fed.minimum ≤ fed.maximum)
    (acts : List UnlawfulAct) : totalPenaltyMin fed acts ≤ totalPenaltyMax fed acts := by
  unfold totalPenaltyMin totalPenaltyMax
  induction acts with
  | nil => simp
  | cons a as ih =>
    simp only [List.map_cons, List.sum_cons]
    have h1 := (ranges_nonempty fed h).1
    have h2 := injury_never_lowers_ceiling fed a
    omega

/-! ### Who (a)(3)(A) protects -/

/-- (a)(3)(A) cites only § 48.002(a)(8)(A), leaving out (8)(B) (minors with
the disabilities of minority removed). The omission has no effect: every such
person is "younger than 18" and named anyway. Reading the whole of (8) gives
the same persons. -/
theorem omitting_8B_changes_nothing (p : Person) :
    a3APerson p = (elderly p || disabled8 p || p.age < 18) := by
  cases p with
  | mk age dis rem =>
    by_cases h1 : 65 ≤ age <;> by_cases h2 : 18 ≤ age <;>
      cases dis <;> cases rem <;> simp [a3APerson, elderly, disabled8A, disabled8, h1, h2] <;> omega

/-- An injured adult under 65 with no disability is not named by (A): an
act injuring only such a person falls under (B). -/
example : a3B { injured := [{ age := 40 }] } = true := by decide

-- A 17-year-old is named by (A) whether or not disabled.
example : a3A { injured := [{ age := 17 }] } = true := by decide

/-! ### Subsection (c) -/

/-- The 30-day limit of (c)(1), counted with the first day included (day
obtained = day 1) and per § 311.014(a) (first day excluded). The inclusive count
is never more generous, and on exactly one day, the 30th after obtaining, the
two differ: § 311.014(a) gives the person the later deadline. -/
theorem c1_inclusive_is_a_day_short (r : Report) :
    (c1Inclusive r = true → c1 r = true) ∧
    (c1 r = true ∧ c1Inclusive r = false ↔
      r.furnishedAll = true ∧ r.furnishedDay = r.obtainedDay + 30 + r.extension) := by
  unfold c1 c1Inclusive
  cases r.furnishedAll <;> simp <;> omega

/-- The reduced ceiling of (c) is below the least liability under (a) by at
least the payment, the interest, and $5,500 for each act. -/
theorem reduction_saves_at_least (fed : Federal) (c : Case) :
    2 * a1 c + a1 c + a2 c + c.acts.length * 5_500_00 ≤ fullMin fed c := by
  have hp := totalPenaltyMin_eq fed c.acts
  have hf := (federal_only_raises fed).1
  have hm : c.acts.length * 5_500_00 ≤ c.acts.length * a3Min fed := Nat.mul_le_mul_left _ hf
  simp only [fullMin, a4, a1] at *
  omega

/-- Any total (c) allows is at most the least total (a) requires, and is
strictly less once there is a payment or an act. The reduced liability never
exceeds the full one. -/
theorem reduced_never_exceeds_full (fed : Federal) (c : Case) (total : Nat)
    (h : withinC c total = true) :
    total ≤ fullMin fed c ∧ (0 < c.payment ∨ c.acts ≠ [] → total < fullMin fed c) := by
  have hs := reduction_saves_at_least fed c
  have h' : total ≤ 2 * c.payment := of_decide_eq_true h
  simp only [a1] at hs
  refine ⟨by omega, fun hpos => ?_⟩
  rcases hpos with hp | ha
  · omega
  · have : 0 < c.acts.length := by
      cases hc : c.acts with
      | nil => exact absurd hc ha
      | cons _ _ => simp
    have : 5_500_00 ≤ c.acts.length * 5_500_00 := by
      have := Nat.mul_le_mul_right 5_500_00 this
      omega
    omega

/-- **(c) sets a ceiling and no floor.** Its words, "a total of not more than
two times" the payment, are met by a total of $0, and by any total below the
payment itself. (a)'s amounts are not carried into (c). § 36.052 itself does
not then require recovery of the payment; other remedies remain open under
§ 36.006 (except a § 32.039 administrative remedy for the same act), which this
file does not model. -/
theorem c_has_no_floor :
    ∃ (c : Case) (r : Report), cFound r = true ∧ c.payment = 10_000_00 ∧
      permitted {} c r 0 = true ∧ withinA {} c 0 = false :=
  ⟨{ payment := 10_000_00, acts := [{}] }, { obtainedDay := 0, furnishedDay := 10 },
   by simp [cFound, c1, c2, permitted, withinC, withinA, rangesOk, fullMin, fullMax, a1, a2, a4,
     totalPenaltyMin, totalPenaltyMax, penaltyMax, a3Min, a3BMax, a3A]⟩

/-- **A choice, and why it matters.** On the (c) findings, reading "may" as
permission (§ 311.016(1)) lets the trier still assess the full (a) total;
reading (c) as binding does not. The Code Construction Act resolves this for
the permissive reading unless "the context ... necessarily requires" otherwise. -/
theorem may_reading_matters :
    ∃ (c : Case) (r : Report) (total : Nat),
      permitted {} c r total = true ∧ permittedMandatory {} c r total = false :=
  ⟨{ payment := 10_000_00, acts := [{}] }, { obtainedDay := 0, furnishedDay := 10 },
   35_500_00,
   by simp [cFound, c1, c2, permitted, permittedMandatory, withinC, withinA, rangesOk, fullMin, fullMax,
     a1, a2, a4, totalPenaltyMin, totalPenaltyMax, penaltyMax, a3Min, a3BMax, a3A]⟩

/-- An investigation begun before the information is furnished defeats (c),
however promptly the person reported. -/
example : cFound { obtainedDay := 0, furnishedDay := 1, investigationDay := some 0 } = false := by
  decide

-- Day 30 after obtaining is in time; day 31 is not, unless § 311.014(b) extends it.
example : c1 { obtainedDay := 100, furnishedDay := 130 } = true := by decide
example : c1 { obtainedDay := 100, furnishedDay := 131 } = false := by decide
example : c1 { obtainedDay := 100, furnishedDay := 131, extension := 2 } = true := by decide

/-! ### Interest under (a)(2) -/

/-- The later the state recovers, the more interest accrues. -/
theorem interest_grows_with_delay (c : Case) (d : Nat) (h : c.recoveredDay ≤ d) :
    a2 c ≤ a2 { c with recoveredDay := d } := by
  simp only [a2]
  apply Nat.div_le_div_right
  apply Nat.mul_le_mul_left
  omega

/-- **(a)(2) does not say whether interest compounds.** $1,000 at 10% a year
for two years is $200 simple and $210 compounded yearly. This file computes
simple interest (`a2`); see its comment. -/
theorem compounding_is_not_settled :
    a2 { payment := 1_000_00, rateBp := 1000, receivedDay := 0, recoveredDay := 730 } = 200_00 ∧
      compoundAnnual 1_000_00 1000 2 - 1_000_00 = 210_00 := by
  simp [a2, compoundAnnual]

/-! ### Worked case -/

/-- A $20,000 payment, two unlawful acts, one injuring a 70-year-old, recovered
a year later at 5%, federal figures below the state ones. Under (a) the total
runs from $20,000 + $1,000 + $11,000 + $40,000 = $72,000 to
$20,000 + $1,000 + $26,000 + $40,000 = $87,000; under (c), at most $40,000. -/
example :
    let c : Case := { payment := 20_000_00, rateBp := 500, receivedDay := 0,
                      recoveredDay := 365, acts := [{ injured := [{ age := 70 }] }, {}] }
    fullMin {} c = 72_000_00 ∧ fullMax {} c = 87_000_00 ∧ 2 * a1 c = 40_000_00 := by
  simp [fullMin, fullMax, a1, a2, a4, totalPenaltyMin, totalPenaltyMax, penaltyMax,
    a3Min, a3AMax, a3BMax, a3A, a3APerson, elderly, disabled8A]

/-! ### Questions for case law

Written down, not decided. See `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- (c) is read as permissive (`permitted`, `may_reading_matters`). -/
def isCMandatory : OpenQuestion where
  sections := [(.HR, "36.052"), (.GV, "311.016")]
  question := "On the findings in § 36.052(c), must the total be held to two times the \
    payment, or may the trier of fact still assess the full liability under (a)?"
  assumed := "Permissive, per Gov't Code § 311.016(1) (`permitted`)."

/-- (a)(2) is silent on compounding (`compounding_is_not_settled`). -/
def doesInterestCompound : OpenQuestion where
  sections := [(.HR, "36.052")]
  question := "Is interest under § 36.052(a)(2) simple or compounded, and on what day count?"
  assumed := "Simple interest on a 365-day year, rounded down, days counted as \
    recoveredDay − receivedDay (one endpoint excluded) (`a2`)."

/-- (c)(2) is counted in whole days (`c2`, `cFound`). -/
def sameDayInvestigation : OpenQuestion where
  sections := [(.HR, "36.052")]
  question := "Under § 36.052(c)(2), when the attorney general begins an investigation on \
    the same day the person furnishes the information, had the attorney general \"not yet \
    begun an investigation\" at the time the information was furnished?"
  assumed := "No: an investigation begun on the day of furnishing counts as already begun, \
    so (c)(2) requires furnishedDay < investigationDay (`c2`)."

theorem isCMandatory_settled : Settled isCMandatory := sorry
theorem doesInterestCompound_settled : Settled doesInterestCompound := sorry
theorem sameDayInvestigation_settled : Settled sameDayInvestigation := sorry

end CaseLaw

end TxLaw.Rules.HR.MedicaidFraudCivilRemedies
