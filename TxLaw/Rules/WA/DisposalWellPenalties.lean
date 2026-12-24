import TxLaw.Rules.Core

/-!
# Water Code §§ 27.031, 27.0321, 27.101, 27.1011: unpermitted oil and gas waste disposal wells

What the text says about:

* § 27.031: the offense of drilling, using or converting a disposal well for oil
  and gas waste without first getting a railroad commission permit, its three
  felony grades by the value of the waste disposed of, and the rule that the
  actor is prosecuted under this section or another law, "but not both";
* § 27.0321: the $100 nonrefundable application fee;
* § 27.101: the civil penalty a court may impose, up to $5,000 "for each day of
  noncompliance and for each act of noncompliance";
* § 27.1011: the civil penalty the railroad commission itself may assess, up to
  $10,000 "a day for each violation".

**The felony dates from 1 September 2025.** S.B. 1806 (89R) § 5 made § 27.031
an offense with the three grades of (b) and added (c); before that the section
was a bare prohibition ("No person may continue using a disposal well or begin
drilling a disposal well or converting an existing well ..."). By §§ 8–9 the
change reaches only an offense no element of which was committed before that
day. `a`, `applies`, `grade` and `c` are the current text; `gradeOn` asks the
date first.

Definitions used: § 27.002(1) ("commission" is the Texas Commission on
Environmental Quality), (3) ("railroad commission"), (6) ("oil and gas waste"),
(10) ("disposal well"). Punishment ranges come from `TxLaw.Rules.Core`
(Penal Code §§ 12.32–12.34).

Stated rather than settled: the two penalty sections give different maximums
for the same violation (`two_maximums_differ`); § 27.101's "for each day … and
for each act" can be counted two ways (`readings_of_27_101_differ`); § 27.1011's
words reach violations that § 27.101 sends to the commission under Chapter 7
(`tceq_violation_within_27_1011_words`); and neither section says whether a
court penalty and an assessed penalty may both be had for one violation
(`cumulation_matters`).

Not modelled: culpable mental state (§ 27.031(a) names none; Penal Code § 6.02
is not read here); what counts as the "value" of waste; Chapter 7 enforcement;
the criminal fine of § 27.105; the factors of § 27.1011(c), which are listed but
not weighted; procedure under §§ 27.1012–27.1014 and § 27.103; fines for
organizations (Penal Code § 12.51); venue under § 27.101(b). Where several acts
of noncompliance are counted, each is taken to last the same number of days;
`acts` and `days` are taken to be at least 1 (zero acts or zero days is no
violation the text describes), and theorems that need it say so.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.WA.DisposalWellPenalties

/-! ## 1. Types -/

/-- The acts listed in § 27.031(a). -/
inductive WellAct where
  /-- "begins drilling … a disposal well" -/
  | drilling
  /-- "begins … using a disposal well" -/
  | using
  /-- "converting an existing well into a disposal well" -/
  | converting
  /-- anything else -/
  | other
  deriving DecidableEq, Repr

/-- What § 27.031 asks about the conduct. -/
structure Conduct where
  /-- (a): which of the listed acts, if any. -/
  act : WellAct := .other
  /-- (a): "to dispose of oil and gas waste" (§ 27.002(6)). -/
  oilAndGasWaste : Bool := false
  /-- (a): a permit from the railroad commission was obtained first. -/
  permitFirst : Bool := false
  /-- (b): `none` if "no oil and gas waste has been disposed of"; otherwise
  `some v`, the "total value of the oil and gas waste disposed of", in cents. -/
  wasteDisposed : Option Nat := none
  deriving DecidableEq, Repr

/-- Who has jurisdiction over a provision, or who made the rule or issued the
order, permit, license or certificate. § 27.002(1), (3). -/
inductive Agency where
  /-- "railroad commission", § 27.002(3) -/
  | railroad
  /-- "commission", the Texas Commission on Environmental Quality, § 27.002(1) -/
  | tceq
  deriving DecidableEq, Repr

/-- What was violated. §§ 27.101(a), 27.1011(a). -/
inductive Breach where
  | provision | rule | order | license | permit | certificate
  deriving DecidableEq, Repr

/-- A violation of Chapter 27, for §§ 27.101 and 27.1011. -/
structure Violation where
  /-- §§ 27.101(a), 27.1011(a): the kind of thing violated. -/
  breach : Breach := .provision
  /-- § 27.101(a): "under the jurisdiction of the railroad commission" or "of the commission". -/
  agency : Agency := .railroad
  /-- § 27.101(a) "each act of noncompliance"; § 27.1011(b) "each violation".
  Assumed to be at least 1; the field does not enforce it, so `max101Additive`
  gives a nonzero figure for `acts := 0`, which the text does not describe. -/
  acts : Nat := 1
  /-- § 27.101(a) "each day of noncompliance"; § 27.1011(b) "a day".
  Assumed to be at least 1, as for `acts`. -/
  days : Nat := 1
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 27.031(a): "begins drilling or using a disposal well or converting an
existing well into a disposal well to dispose of oil and gas waste without first
obtaining a permit from the railroad commission". The text in force from 1
September 2025; for conduct that may be earlier, ask `gradeOn`. -/
def a (c : Conduct) : Bool :=
  c.act != .other && c.oilAndGasWaste && !c.permitFirst

/-- § 27.031(b)(1): third degree "if no oil and gas waste has been disposed of
or the total value … is less than $10,000". -/
def b1 (c : Conduct) : Bool :=
  match c.wasteDisposed with
  | none => true
  | some v => v < 10_000_00

/-- § 27.031(b)(2): second degree if "$10,000 or more but less than $100,000". -/
def b2 (c : Conduct) : Bool :=
  match c.wasteDisposed with
  | none => false
  | some v => 10_000_00 ≤ v && v < 100_000_00

/-- § 27.031(b)(3): first degree if "$100,000 or more". -/
def b3 (c : Conduct) : Bool :=
  match c.wasteDisposed with
  | none => false
  | some v => 100_000_00 ≤ v

/-- § 27.031(b), read literally: the offense "is" grade `g` if the subdivision
for `g` is met. -/
def applies (c : Conduct) : Grade → Bool
  | .third => b1 c
  | .second => b2 c
  | .first => b3 c
  | _ => false

/-- The grade under § 27.031(b). Since exactly one subdivision is met
(`one_grade_applies`), no choice is needed. -/
def grade (c : Conduct) : Grade :=
  if b3 c then .first else if b2 c then .second else .third

/-- S.B. 1806 (89R) § 9: "This Act takes effect September 1, 2025." -/
def sb1806Effective : Day := date 2025 9 1

/-- The § 27.031 felony grade, asking first when the conduct was committed.
S.B. 1806 § 8: "the changes in law made by this Act apply only to an offense
committed on or after the effective date of this Act ... an offense was
committed before the effective date of this Act if any element of the offense
was committed before that date." So `firstElement` is the day the earliest
element was committed. `none`: no felony under § 27.031, because (a) is not met
or because former law governs. Former § 27.031 prohibited the conduct without
making it a felony; a knowing or intentional violation then could carry a fine
under § 27.105(a), which is not modelled. -/
def gradeOn (firstElement : Day) (cd : Conduct) : Option Grade :=
  if sb1806Effective ≤ firstElement && a cd then some (grade cd) else none

/-- How a prosecution is brought, for § 27.031(c). -/
structure Prosecution where
  underThisSection : Bool := false
  underOtherLaw : Bool := false
  deriving DecidableEq, Repr

/-- § 27.031(c): if the conduct "also constitutes an offense under any other
law, the actor may be prosecuted under this section or the other law, but not
both". `alsoOther` is whether the conduct is an offense under another law. -/
def c (alsoOther : Bool) (p : Prosecution) : Bool :=
  !(alsoOther && p.underThisSection && p.underOtherLaw)

/-- § 27.0321(a): "a nonrefundable fee of $100" with each application. -/
def fee (applications : Nat) : Nat := applications * 100_00

/-- § 27.101(a): within the civil penalty if the violation is of "any provision
of this chapter under the jurisdiction of the railroad commission, any rule of
the railroad commission …, or any term, condition, or provision of a permit
issued by the railroad commission". Orders, licenses and certificates are not
listed. -/
def a101 (v : Violation) : Bool :=
  v.agency == .railroad && (v.breach == .provision || v.breach == .rule || v.breach == .permit)

/-- § 27.101(a), last sentence: "A violation under the jurisdiction of the
commission is enforceable as provided by Chapter 7." -/
def a101Chapter7 (v : Violation) : Bool := v.agency == .tceq

/-- § 27.101(a): "not exceeding $5,000 for each day of noncompliance and for
each act of noncompliance". **A choice:** each act on each day is one unit, so
the cap is $5,000 × acts × days. The other reading is `max101Additive`; see
`readings_of_27_101_differ`. -/
def max101 (v : Violation) : Nat := 5_000_00 * (v.acts * v.days)

/-- § 27.101(a), the other reading: $5,000 for each day, plus $5,000 for each act. -/
def max101Additive (v : Violation) : Nat := 5_000_00 * (v.days + v.acts)

/-- § 27.1011(a): "If a person violates the provisions of this chapter or a
rule, order, license, permit, or certificate issued under this chapter, the
person may be assessed a civil penalty by the railroad commission."
**A choice:** read as written. The words list every kind of `Breach` and do not
limit themselves to matters under the railroad commission's jurisdiction, so
this is true of every violation. The narrower reading is `a1011RailroadOnly`. -/
def a1011 (_ : Violation) : Bool := true

/-- § 27.1011(a), the narrower reading: only violations under the railroad
commission's jurisdiction, as in § 27.101(a). -/
def a1011RailroadOnly (v : Violation) : Bool := v.agency == .railroad

/-- § 27.1011(b): "may not exceed $10,000 a day for each violation. Each day a
violation continues may be considered a separate violation". -/
def max1011 (v : Violation) : Nat := 10_000_00 * (v.acts * v.days)

/-- Exposure if a court penalty under § 27.101 and an assessed penalty under
§ 27.1011 may both be had for one violation. Neither section says. -/
def exposureIfBoth (v : Violation) : Nat := max101 v + max1011 v

/-- Exposure if only one of the two may be had. -/
def exposureIfOne (v : Violation) : Nat := max (max101 v) (max1011 v)

/-- A § 27.031 offense, for the penalty sections, read as one act of violating
"a provision of this chapter under the jurisdiction of the railroad commission"
(§ 27.031 is the railroad commission's permit section) lasting `days` days.
Used only in the worked case below. -/
def asViolation (days : Nat) : Violation := { breach := .provision, agency := .railroad, days }

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.WA, "27.031"), (.WA, "27.0321"), (.WA, "27.101"), (.WA, "27.1011"), (.WA, "27.002"),
   (.WA, "27.1012"), (.WA, "27.1013"), (.WA, "27.1014"), (.WA, "27.102"), (.WA, "27.103"),
   (.WA, "27.105"), (.PE, "12.32"), (.PE, "12.33"), (.PE, "12.34")]

#guard citesExist cites

/-- Sections the dated rules account for: § 27.031 (`gradeOn`). -/
def versioned : List (Code × String) := [(.WA, "27.031")]

/-- `grade` when some waste was disposed of, as one chain of thresholds. -/
theorem grade_some (cd : Conduct) (v : Nat) :
    grade { cd with wasteDisposed := some v } =
      if 100_000_00 ≤ v then .first else if 10_000_00 ≤ v then .second else .third := by
  by_cases h1 : 100_000_00 ≤ v
  · simp [grade, b3, h1]
  · by_cases h2 : 10_000_00 ≤ v
    · simp [grade, b2, b3, h1, h2]
    · simp [grade, b2, b3, h1, h2]

/-- **The bands of § 27.031(b) leave no gap and do not overlap**: for any
conduct, exactly one grade applies, and it is `grade`. -/
theorem one_grade_applies (cd : Conduct) (g : Grade) :
    applies cd g = true ↔ g = grade cd := by
  rcases cd with ⟨act, w, p, _ | v⟩
  · cases g <;> simp [applies, grade, b1, b2, b3]
  · have hg := grade_some { act := act, oilAndGasWaste := w, permitFirst := p } v
    simp only at hg
    rw [hg]
    by_cases h1 : 100_000_00 ≤ v <;> by_cases h2 : 10_000_00 ≤ v <;>
      cases g <;> simp [applies, b1, b2, b3, h1, h2] <;> omega

/-- **An offense under § 27.031(a) with no waste disposed of is still a felony
of the third degree** ((b)(1): "if no oil and gas waste has been disposed of"):
drilling, using or converting without a permit is punished even before any
disposal. -/
theorem nothing_disposed_is_third (cd : Conduct) (_ : a cd = true)
    (hn : cd.wasteDisposed = none) :
    grade cd = .third ∧ (grade cd).isFelony = true := by
  have : grade cd = .third := by simp [grade, b2, b3, hn]
  rw [this]
  exact ⟨rfl, rfl⟩

/-- Every grade § 27.031(b) can give is a felony of at least the third degree. -/
theorem always_at_least_third (cd : Conduct) :
    Grade.third ≤ grade cd ∧ (grade cd).isFelony = true := by
  unfold grade
  repeat' split
  all_goals decide

/-- More waste never means a lower grade. -/
theorem grade_monotone (cd : Conduct) (v w : Nat) (h : v ≤ w) :
    grade { cd with wasteDisposed := some v } ≤ grade { cd with wasteDisposed := some w } := by
  show (grade _).rank ≤ (grade _).rank
  rw [grade_some, grade_some]
  repeat' split
  all_goals simp_all [Grade.rank]
  all_goals omega

/-- Disposing of nothing and disposing of waste worth less than $10,000 are
graded alike: (b)(1) puts both in the third degree. -/
theorem nothing_disposed_same_as_low_value (cd : Conduct) (v : Nat) (h : v < 10_000_00) :
    grade { cd with wasteDisposed := none } = grade { cd with wasteDisposed := some v } := by
  simp [grade, b2, b3, show ¬ 100_000_00 ≤ v by omega, show ¬ 10_000_00 ≤ v by omega]

/-- The value of the waste raises the possible prison term but not the Penal
Code fine: the fine attached to the § 27.031(b) grade is at most $10,000 at
every grade (Penal Code §§ 12.32(b), 12.33(b), 12.34(b)). This says nothing of
§ 27.105(a), not modelled here, under which a knowing or intentional violation
of a provision under the railroad commission's jurisdiction carries "a fine of
not more than $5,000 for each violation and for each day of violation"; and
§ 27.031(c) lets the State prosecute under that other law instead. -/
theorem fine_cap_does_not_grow (cd : Conduct) : maxFine (grade cd) = 10_000 := by
  unfold grade
  repeat' split
  all_goals rfl

/-- …while the longest term does grow: 10 years at (b)(1), life at (b)(3). -/
theorem confinement_grows :
    maxConfinement (grade { wasteDisposed := some 9_999_99 }) = .years 10 ∧
    maxConfinement (grade { wasteDisposed := some 100_000_00 }) = .life := by
  simp [grade, b2, b3, maxConfinement]

/-- § 27.031(c) bars only the pair: with an overlapping offense, either
prosecution alone is allowed. -/
example : c true { underThisSection := true } = true ∧
    c true { underOtherLaw := true } = true ∧
    c true { underThisSection := true, underOtherLaw := true } = false := by decide

/-- § 27.0321: an applicant who is turned down and applies again has paid $200
and gets none of it back. -/
example : fee 2 = 200_00 := rfl

/-- **Two maximums for the same violation.** One act of noncompliance on each
of two days, under the railroad commission's jurisdiction, is within both
§ 27.101 and § 27.1011 (on either reading of § 27.1011's scope, since
`a1011RailroadOnly` holds too). § 27.1011 caps the penalty at $20,000; § 27.101
caps it lower on either way of counting "for each day … and for each act":
$10,000 under `max101`, $15,000 under `max101Additive`. This is what the text
says, not a defect: the sections give different bodies different powers (a suit
in court under § 27.101(b); an assessment by the railroad commission after an
opportunity for hearing under § 27.1012). -/
theorem two_maximums_differ :
    ∃ v : Violation, a101 v = true ∧ a1011RailroadOnly v = true ∧
      max101 v = 10_000_00 ∧ max101Additive v = 15_000_00 ∧ max1011 v = 20_000_00 ∧
      max101 v < max1011 v ∧ max101Additive v < max1011 v :=
  ⟨{ days := 2 }, by simp [a101, a1011RailroadOnly, max101, max101Additive, max1011]⟩

/-- Under the `max101` reading (`CaseLaw.perDayAndPerAct`), the § 27.1011 cap
is always twice the § 27.101 cap. Under `max101Additive` it is not: for one
act on one day the two caps are equal, $10,000 each. -/
theorem admin_cap_is_twice_civil :
    (∀ v : Violation, max1011 v = 2 * max101 v) ∧
      max101Additive {} = max1011 {} := by
  refine ⟨fun v => ?_, by simp [max101Additive, max1011]⟩
  simp only [max101, max1011]
  omega

/-- **"For each day … and for each act" can be counted two ways, and neither
always gives more.** One act on one day: $5,000 counting each act on each day,
$10,000 counting days and acts separately. Three acts on each of three days:
$45,000 against $30,000. -/
theorem readings_of_27_101_differ :
    (max101 {} = 5_000_00 ∧ max101Additive {} = 10_000_00) ∧
    (max101 { acts := 3, days := 3 } = 45_000_00 ∧
      max101Additive { acts := 3, days := 3 } = 30_000_00) := by
  simp [max101, max101Additive]

/-- Each extra day of noncompliance raises both caps. -/
theorem caps_grow_with_days (v : Violation) (h : 1 ≤ v.acts) :
    max101 v < max101 { v with days := v.days + 1 } ∧
      max1011 v < max1011 { v with days := v.days + 1 } := by
  simp only [max101, max1011]
  constructor <;> rw [Nat.mul_add, Nat.mul_one] <;> omega

/-- § 27.1011 reaches a violation § 27.101 does not: an order of the railroad
commission. § 27.101(a) lists provisions, rules and permit terms only. -/
theorem order_only_assessed :
    ∃ v : Violation, a101 v = false ∧ a1011 v = true ∧ a1011RailroadOnly v = true :=
  ⟨{ breach := .order }, by decide⟩

/-- **§ 27.1011's words reach violations § 27.101 sends elsewhere.** A violation
of a provision under the jurisdiction of the commission (TCEQ) is enforceable
"as provided by Chapter 7" under § 27.101, yet falls within the words of
§ 27.1011(a), which lets the railroad commission assess it. The two readings of
§ 27.1011 part here; `a1011` (the words as written) is a recorded choice
(`CaseLaw.scopeOf27_1011`), and the content of this theorem is that `a101`,
`a101Chapter7` and `a1011RailroadOnly` disagree at the witness. Context weighs
toward the narrower reading: §§ 27.101(a), 27.102(a)–(b) and 27.105(a) each
split enforcement by jurisdiction and send violations under the commission's
jurisdiction to Chapter 7, and § 27.1013(a) speaks of "the permittee". -/
theorem tceq_violation_within_27_1011_words :
    ∃ v : Violation, a101 v = false ∧ a101Chapter7 v = true ∧ a1011 v = true ∧
      a1011RailroadOnly v = false :=
  ⟨{ agency := .tceq }, by decide⟩

/-- **Neither section says whether both penalties may be had.** § 27.031(c)'s
"not both" speaks only of prosecutions. For one act on one day, counting
§ 27.101 by `max101`, the exposure is $15,000 if both may be had and $10,000 if
only one. (Under `max101Additive` the figures would be $20,000 and $10,000; they
differ either way.) -/
theorem cumulation_matters :
    exposureIfBoth {} = 15_000_00 ∧ exposureIfOne {} = 10_000_00 := by
  simp [exposureIfBoth, exposureIfOne, max101, max1011]

/-! ### Worked cases -/

-- Boundaries of § 27.031(b).
example : grade { wasteDisposed := some 9_999_99 } = .third := by simp [grade, b2, b3]
example : grade { wasteDisposed := some 10_000_00 } = .second := by simp [grade, b2, b3]
example : grade { wasteDisposed := some 99_999_99 } = .second := by simp [grade, b2, b3]
example : grade { wasteDisposed := some 100_000_00 } = .first := by simp [grade, b3]
-- A well drilled without a permit but never used: third degree (see
-- `nothing_disposed_is_third`).
example : a { act := .drilling, oilAndGasWaste := true } = true ∧
    grade { act := .drilling, oilAndGasWaste := true } = .third := by decide
-- The same well, permit obtained first: no offense under (a).
example : a { act := .drilling, oilAndGasWaste := true, permitFirst := true } = false := by decide

/-- Thirty days of unpermitted disposal of $50,000 of waste: a second degree
felony (Penal Code fine up to $10,000, two to twenty years); a court penalty up
to $150,000 under § 27.101 (counted by `max101`); an assessed penalty up to
$300,000 under § 27.1011. If the violation is knowing or intentional,
§ 27.105(a) (not modelled) may allow a larger fine, $5,000 "for each violation
and for each day of violation". -/
example :
    grade { act := .using, oilAndGasWaste := true, wasteDisposed := some 50_000_00 } = .second ∧
    maxFine .second = 10_000 ∧
    max101 (asViolation 30) = 150_000_00 ∧ max1011 (asViolation 30) = 300_000_00 := by
  simp [grade, b2, b3, maxFine, max101, max1011, asViolation]

-- Unpermitted use of $500,000 of waste: no § 27.031 felony if any element came
-- before 1 September 2025, first degree from that day.
#guard gradeOn (date 2025 6 1)
  { act := .using, oilAndGasWaste := true, wasteDisposed := some 500_000_00 } == none
#guard gradeOn (date 2025 8 31)
  { act := .using, oilAndGasWaste := true, wasteDisposed := some 500_000_00 } == none
#guard gradeOn (date 2025 9 1)
  { act := .using, oilAndGasWaste := true, wasteDisposed := some 500_000_00 } == some .first
-- With a permit obtained first there is no offense on any day.
#guard gradeOn (date 2026 1 5)
  { act := .using, oilAndGasWaste := true, permitFirst := true } == none

/-! ### Questions for case law -/

namespace CaseLaw

/-- `max101`, `readings_of_27_101_differ`, `admin_cap_is_twice_civil`, `caps_grow_with_days`,
`cumulation_matters`, the thirty-day worked case. -/
def perDayAndPerAct : OpenQuestion where
  sections := [(.WA, "27.101")]
  question := "Under § 27.101(a), is the $5,000 cap 'for each day of noncompliance and for each \
    act of noncompliance' applied once for each act on each day, or once for each day plus once \
    for each act?"
  assumed := "Once for each act on each day: $5,000 × acts × days (`max101`)."

/-- `a1011`, `tceq_violation_within_27_1011_words`. -/
def scopeOf27_1011 : OpenQuestion where
  sections := [(.WA, "27.1011"), (.WA, "27.101"), (.WA, "27.102"), (.WA, "27.105"),
    (.WA, "27.1013")]
  question := "Does § 27.1011(a), which lets the railroad commission assess a penalty for \
    violating 'the provisions of this chapter or a rule, order, license, permit, or certificate \
    issued under this chapter', reach violations under the jurisdiction of the Texas Commission \
    on Environmental Quality, which § 27.101(a) makes enforceable under Chapter 7? Context \
    for the narrower reading: §§ 27.101(a), 27.102(a)-(b) and 27.105(a) each split enforcement \
    by jurisdiction and send the commission's violations to Chapter 7, and § 27.1013(a) speaks \
    of 'the permittee'."
  assumed := "Yes, read as written (`a1011`), not limited to the railroad commission's \
    jurisdiction (`a1011RailroadOnly`)."

theorem perDayAndPerAct_settled : Settled perDayAndPerAct := sorry
theorem scopeOf27_1011_settled : Settled scopeOf27_1011 := sorry

end CaseLaw

end TxLaw.Rules.WA.DisposalWellPenalties
