import TxLaw.Rules.Core

/-!
# The 40-year limit on bonds and water contracts (a template block)

Four sections stand for about fifty near-identical ones across the codes:

* Government Code § 1473.006 (library bonds) and § 1432.008 (sports-center
  bonds): a bond "must mature not later than 40 years after its date".
* Special District Local Laws Code § 3851.155: bonds "may mature not more than
  40 years from their date of issue".
* Special District Local Laws Code § 6915.105: a district water contract "may
  not exceed 40 years".

What is modelled: calendar dates, the 40-year anniversary computed under the
Code Construction Act (Gov't Code §§ 311.005(12), 311.014(c), made applicable by
Gov't Code § 1.002 and Spec. Dist. Code § 1.002), and each section's test of a
maturity or expiry date against that anniversary.

If "its date" is the date the bond bears (a choice, `CaseLaw.whatIsItsDate`),
the two bond wordings count from different days: the Government Code from the
bond's own date, the Special District Code from its date of issue. A bond dated
before it is issued can pass one template and fail the other
(`dated_and_issue_wordings_differ`). The sections govern different issuers, so
this is a difference between templates, not a conflict for any one bond.

A 29 February start is settled by the text: a year is 12 months
(§ 311.005(12)), and a count of months whose day is missing ends on the last
day of the concluding month (§ 311.014(c)), so 29 February 2060 + 40 years is
28 February 2100 (`yearsAfter_eq_addMonths`). The water-contract section says
nothing about when its 40 years start (`water_contract_start_matters`).

Not modelled: who may issue the bonds or make the contracts, the purposes and
pledges of the surrounding sections, serial issues (each bond is tested on its
own), renewal or extension options in a water contract, and legal holidays
other than as a supplied predicate. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.FortyYearMaturityTemplate

/-! ## 1. Types -/

/-- A calendar date (Gregorian). Months are `1`–`12`. -/
structure Date where
  /-- Calendar year. -/
  year : Nat
  /-- Month, `1` = January. -/
  month : Nat
  /-- Day of the month, from `1`. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Gregorian leap year. A calendar fact, not a rule of law. -/
def leap (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

/-- Days in month `m` of year `y`. -/
def daysIn (y m : Nat) : Nat :=
  match m with
  | 2 => if leap y then 29 else 28
  | 4 | 6 | 9 | 11 => 30
  | _ => 31

/-- A real date: month `1`–`12`, day from `1` to the length of the month. -/
def Date.valid (d : Date) : Bool :=
  1 ≤ d.month && d.month ≤ 12 && 1 ≤ d.day && d.day ≤ daysIn d.year d.month

/-- A number that orders valid dates: `416 = 13 * 32`, so year outranks month
and month outranks day. -/
def Date.key (d : Date) : Nat := d.year * 416 + d.month * 32 + d.day

/-- "Not later than": `a` is on or before `b`. -/
def Date.le (a b : Date) : Bool := a.key ≤ b.key

/-- The day after `d`. -/
def Date.next (d : Date) : Date :=
  if d.day < daysIn d.year d.month then { d with day := d.day + 1 }
  else if d.month < 12 then ⟨d.year, d.month + 1, 1⟩
  else ⟨d.year + 1, 1, 1⟩

/-- A bond, as the maturity sections see it. -/
structure Bond where
  /-- The date the bond bears ("its date", §§ 1473.006, 1432.008). -/
  dated : Date
  /-- The date of issue (§ 3851.155). -/
  issued : Date := dated
  /-- The date the bond matures. -/
  maturity : Date
  deriving DecidableEq, Repr

/-- A district contract for the purchase or sale of water (§ 6915.105). -/
structure WaterContract where
  /-- The day the contract is signed. -/
  executed : Date
  /-- The day its term begins. -/
  effective : Date := executed
  /-- The day its term ends. -/
  expires : Date
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- "Year" means 12 consecutive months (§ 311.005(12)), and a count of months
"from a particular day" ends "on the same numerical day in the concluding month
... unless there are not that many days in the concluding month, in which case
the period ends on the last day of that month" (§ 311.014(c)). -/
def addMonths (d : Date) (k : Nat) : Date :=
  let t := d.year * 12 + (d.month - 1) + k
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.day (daysIn y m)⟩

/-- `n` years after `d`: the same month and day `n` years on, or the last day
of the month when that day does not exist. This follows from the text, not a
choice: § 311.005(12) makes a year 12 consecutive months, and § 311.014(c) ends
a count of months on the last day of the concluding month when the starting
day is missing there (proved: `yearsAfter_eq_addMonths`). Chapter 311 applies
through Gov't Code § 1.002 and Spec. Dist. Code § 1.002, and no bond section
provides otherwise. So 29 February 2060 + 40 years is 28 February 2100. -/
def yearsAfter (d : Date) (n : Nat) : Date :=
  ⟨d.year + n, d.month, min d.day (daysIn (d.year + n) d.month)⟩

/-- A contrast only, excluded by the text: a missing day rolling forward to the
first of the next month. § 311.014(c) rules this out; it is kept to show how
little turns on the point (`rollForward_differs_only_on_leap_day`). -/
def yearsAfterRollForward (d : Date) (n : Nat) : Date :=
  if d.day ≤ daysIn (d.year + n) d.month then ⟨d.year + n, d.month, d.day⟩
  else Date.next ⟨d.year + n, d.month, daysIn (d.year + n) d.month⟩

/-- The wording of §§ 1473.006 and 1432.008: "must mature not later than 40
years after its date". **A choice:** "its date" is the date the bond bears
(`Bond.dated`), not its date of issue; see `CaseLaw.whatIsItsDate`. -/
def afterItsDate (b : Bond) : Bool := b.maturity.le (yearsAfter b.dated 40)

/-- Gov't Code § 1473.006: "A bond issued under this subchapter must mature not
later than 40 years after its date." -/
def s1473_006 (b : Bond) : Bool := afterItsDate b

/-- Gov't Code § 1432.008: "A bond issued under this chapter must mature not
later than 40 years after its date." Same words as § 1473.006. -/
def s1432_008 (b : Bond) : Bool := afterItsDate b

/-- Spec. Dist. Code § 3851.155: "Bonds may mature not more than 40 years from
their date of issue." Read as a cap: the permission extends only to maturities
of not more than 40 years. Maturing exactly 40 years on is "not more than" 40
years. -/
def s3851_155 (b : Bond) : Bool := b.maturity.le (yearsAfter b.issued 40)

/-- Spec. Dist. Code § 6915.105: a district water contract "may not exceed 40
years". **A choice:** the text names no starting day; this counts the term from
its effective date (`WaterContract.effective`). See `CaseLaw.waterContractStart`. -/
def s6915_105 (c : WaterContract) : Bool := c.expires.le (yearsAfter c.effective 40)

/-- The other reading of § 6915.105: count from the day the contract is signed. -/
def s6915_105FromExecution (c : WaterContract) : Bool :=
  c.expires.le (yearsAfter c.executed 40)

/-- Saturday or Sunday. Sakamoto's method; `0` is Sunday. -/
def weekday (d : Date) : Nat :=
  let t : Nat := match d.month with
    | 1 => 0 | 2 => 3 | 3 => 2 | 4 => 5 | 5 => 0 | 6 => 3
    | 7 => 5 | 8 => 1 | 9 => 4 | 10 => 6 | 11 => 2 | _ => 4
  let y := if d.month < 3 then d.year - 1 else d.year
  (y + y / 4 - y / 100 + y / 400 + t + d.day) % 7

/-- § 311.014(b): "If the last day of any period is a Saturday, Sunday, or legal
holiday, the period is extended to include the next day that is not". Holidays
are supplied by the caller; `fuel` bounds the search. -/
def extend (holiday : Date → Bool) : Nat → Date → Date
  | 0, d => d
  | fuel + 1, d =>
    if weekday d == 6 || weekday d == 0 || holiday d then extend holiday fuel d.next else d

/-- § 1473.006 if § 311.014(b) reached the 40-year limit. **A choice** not made
by `s1473_006`, which does not extend; see `CaseLaw.weekendExtension`. -/
def s1473_006Extended (holiday : Date → Bool) (b : Bond) : Bool :=
  b.maturity.le (extend holiday 10 (yearsAfter b.dated 40))

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.GV, "1473.006"), (.GV, "1473.001"), (.GV, "1473.004"), (.GV, "1473.008"),
   (.GV, "1432.008"), (.GV, "1432.001"), (.GV, "1432.002"), (.GV, "1432.004"),
   (.GV, "1432.013"), (.GV, "1432.015"), (.GV, "1.002"), (.GV, "311.002"),
   (.GV, "311.003"), (.GV, "311.005"), (.GV, "311.011"), (.GV, "311.014"),
   (.GV, "311.021"), (.GV, "311.026"),
   (.SD, "3851.155"), (.SD, "3851.154"), (.SD, "6915.105"), (.SD, "6915.101"),
   (.SD, "6915.151"), (.SD, "1.001"), (.SD, "1.002")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

theorem daysIn_le (y m : Nat) : daysIn y m ≤ 31 := by
  unfold daysIn; split <;> (try split) <;> omega

theorem daysIn_ge (y m : Nat) : 28 ≤ daysIn y m := by
  unfold daysIn; split <;> (try split) <;> omega

/-- On valid dates the key gives the calendar order: earlier year, or same
year and earlier month, or same month and no later day. -/
theorem le_iff_lex (a b : Date) (ha : a.valid = true) (hb : b.valid = true) :
    a.le b = true ↔ (a.year < b.year ∨ (a.year = b.year ∧ a.month < b.month) ∨
      (a.year = b.year ∧ a.month = b.month ∧ a.day ≤ b.day)) := by
  have h1 := daysIn_le a.year a.month
  have h2 := daysIn_le b.year b.month
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at ha hb
  simp only [Date.le, decide_eq_true_eq]
  simp only [Date.key]
  omega

/-- The day after a valid date is strictly later. -/
theorem next_later (d : Date) (hv : d.valid = true) : d.key < d.next.key := by
  have h1 := daysIn_le d.year d.month
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  unfold Date.next
  repeat' split
  all_goals simp only [Date.key]; omega

/-- **The anniversary computed two ways agrees.** Counting `12 * n` months under
§ 311.014(c) (years being 12 months, § 311.005(12)) lands on `yearsAfter d n`. -/
theorem yearsAfter_eq_addMonths (d : Date) (h₁ : 1 ≤ d.month) (h₂ : d.month ≤ 12) (n : Nat) :
    addMonths d (12 * n) = yearsAfter d n := by
  have hy : (d.year * 12 + (d.month - 1) + 12 * n) / 12 = d.year + n := by omega
  have hm : (d.year * 12 + (d.month - 1) + 12 * n) % 12 + 1 = d.month := by omega
  simp only [addMonths, yearsAfter, hy, hm]

/-- The anniversary of a valid date is a valid date. -/
theorem yearsAfter_valid (d : Date) (hv : d.valid = true) (n : Nat) :
    (yearsAfter d n).valid = true := by
  have := daysIn_ge (d.year + n) d.month
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq]
  simp only [yearsAfter]
  omega

/-- A later starting day never gives an earlier anniversary. -/
theorem yearsAfter_mono (a b : Date) (ha : a.valid = true) (hb : b.valid = true)
    (h : a.le b = true) (n : Nat) : (yearsAfter a n).le (yearsAfter b n) = true := by
  rw [le_iff_lex _ _ (yearsAfter_valid a ha n) (yearsAfter_valid b hb n)]
  rcases (le_iff_lex a b ha hb).mp h with h | ⟨hy, hm⟩ | ⟨hy, hm, hd⟩
  · left; simp only [yearsAfter]; omega
  · right; left; simp only [yearsAfter]; omega
  · right; right
    simp only [yearsAfter, hy, hm, true_and]
    omega

/-- **The anniversary is the last good day.** For a bond with a valid date, a
maturity on the 40th anniversary of its date satisfies § 1473.006 and a
maturity one day later does not. -/
theorem anniversary_is_last_day (d : Date) (hv : d.valid = true) :
    s1473_006 { dated := d, maturity := yearsAfter d 40 } = true ∧
    s1473_006 { dated := d, maturity := (yearsAfter d 40).next } = false := by
  have := next_later _ (yearsAfter_valid d hv 40)
  simp only [s1473_006, afterItsDate, Date.le, decide_eq_true_eq, decide_eq_false_iff_not]
  omega

/-- **The two templates can differ.** A bond dated 1 January 2025, issued
1 March 2025 and maturing 15 February 2065 matures more than 40 years "after its
date" (§ 1473.006, with "its date" read as the dated date) but not more than 40
years "from [its] date of issue" (§ 3851.155). This turns on
`CaseLaw.whatIsItsDate`: if "its date" meant the date of issue, the two wordings
would be the same test. The sections govern different issuers (county library
bonds, sports-center bonds, one special district), so this compares two
templates; it is not two answers for any one bond. -/
theorem dated_and_issue_wordings_differ :
    ∃ b : Bond, s1473_006 b = false ∧ s3851_155 b = true :=
  ⟨{ dated := ⟨2025, 1, 1⟩, issued := ⟨2025, 3, 1⟩, maturity := ⟨2065, 2, 15⟩ }, by decide⟩

/-- When a bond is dated no later than it is issued, the Government Code
wording is the stricter one: a bond that passes § 1473.006 passes § 3851.155.
The order of the two dates is a hypothesis; neither section fixes it. -/
theorem dated_first_gv_is_stricter (b : Bond) (hd : b.dated.valid = true)
    (hi : b.issued.valid = true) (h : b.dated.le b.issued = true)
    (hgv : s1473_006 b = true) : s3851_155 b = true := by
  have hm := yearsAfter_mono _ _ hd hi h 40
  simp only [s1473_006, afterItsDate, s3851_155, Date.le, decide_eq_true_eq] at *
  omega

/-- The excluded roll-forward contrast departs from § 311.014(c) only for a
29 February start whose target year is not a leap year. -/
theorem rollForward_differs_only_on_leap_day (d : Date) (n : Nat) (hv : d.valid = true)
    (h : yearsAfter d n ≠ yearsAfterRollForward d n) :
    d.month = 2 ∧ d.day = 29 ∧ leap (d.year + n) = false := by
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  by_cases hle : d.day ≤ daysIn (d.year + n) d.month
  · exfalso; apply h
    simp only [yearsAfter, yearsAfterRollForward, hle, ite_true, Nat.min_eq_left hle]
  · have hd := hv.2
    have hm : d.month = 2 := by
      false_or_by_contra
      rename_i hne
      have : daysIn d.year d.month = daysIn (d.year + n) d.month := by
        simp only [daysIn]; split <;> simp_all
      omega
    rw [hm] at hd hle
    simp only [daysIn] at hd hle
    cases h1 : leap d.year <;> cases h2 : leap (d.year + n) <;> simp_all <;> omega

/-- Calendar arithmetic, not law: for a 40-year count, a 29 February start can
lack its anniversary day only when the anniversary year is a century year that
is not a leap year (e.g. 2060 → 2100). -/
theorem leap_question_needs_century (y : Nat) (h₁ : leap y = true) (h₂ : leap (y + 40) = false) :
    (y + 40) % 100 = 0 := by
  simp only [leap, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq, bne_iff_ne, ne_eq,
    Bool.and_eq_false_iff, Bool.or_eq_false_iff, beq_eq_false_iff_ne,
    bne_eq_false_iff_eq] at h₁ h₂
  omega

/-- **A leap-day bond.** Dated 29 February 2060, a bond under § 1473.006 may
mature on 28 February 2100 (the end of 480 months under § 311.014(c)) and not
on 1 March 2100. -/
theorem leap_day_bond_limit :
    addMonths ⟨2060, 2, 29⟩ (12 * 40) = ⟨2100, 2, 28⟩ ∧
    s1473_006 { dated := ⟨2060, 2, 29⟩, maturity := ⟨2100, 2, 28⟩ } = true ∧
    s1473_006 { dated := ⟨2060, 2, 29⟩, maturity := ⟨2100, 3, 1⟩ } = false := by decide

/-- **Whether § 311.014(b) reaches the limit matters.** A bond dated Friday
9 January 2026 has its 40th anniversary on Saturday 9 January 2066. Maturing on
Monday 11 January 2066 fails § 1473.006 read without extension and passes if
the period is extended past the weekend. -/
theorem weekend_extension_matters :
    ∃ b : Bond, s1473_006 b = false ∧ s1473_006Extended (fun _ => false) b = true :=
  ⟨{ dated := ⟨2026, 1, 9⟩, maturity := ⟨2066, 1, 11⟩ }, by decide⟩

/-- **The water-contract section does not say when its 40 years start.** A
contract signed 1 January 2025, effective 1 January 2027 and ending 30 June 2066
runs under 40 years from its effective date but over 40 from its signing. -/
theorem water_contract_start_matters :
    ∃ c : WaterContract, s6915_105 c = true ∧ s6915_105FromExecution c = false :=
  ⟨{ executed := ⟨2025, 1, 1⟩, effective := ⟨2027, 1, 1⟩, expires := ⟨2066, 6, 30⟩ }, by decide⟩

/-- Counting from signing is never more lenient than counting from the
effective date, when the contract is signed no later than it takes effect. -/
theorem execution_reading_is_stricter (c : WaterContract) (he : c.executed.valid = true)
    (hf : c.effective.valid = true) (h : c.executed.le c.effective = true)
    (hx : s6915_105FromExecution c = true) : s6915_105 c = true := by
  have hm := yearsAfter_mono _ _ he hf h 40
  simp only [s6915_105, s6915_105FromExecution, Date.le, decide_eq_true_eq] at *
  omega

/-! ### Worked cases -/

-- Dated 15 August 2025: maturing 15 August 2065 is good; 16 August 2065 is not.
example : s1473_006 { dated := ⟨2025, 8, 15⟩, maturity := ⟨2065, 8, 15⟩ } = true := by decide
example : s1473_006 { dated := ⟨2025, 8, 15⟩, maturity := ⟨2065, 8, 16⟩ } = false := by decide
-- Dated 29 February 2024: 2064 is a leap year, so the limit is 29 February 2064.
example : yearsAfter ⟨2024, 2, 29⟩ 40 = ⟨2064, 2, 29⟩ := by decide
-- § 1432.008 gives the same answer as § 1473.006 on the same bond.
example : s1432_008 { dated := ⟨2025, 1, 1⟩, issued := ⟨2025, 3, 1⟩, maturity := ⟨2065, 2, 15⟩ }
    = false := by decide
-- Same bond under § 3851.155, counted from issue on 1 March 2025: good.
example : s3851_155 { dated := ⟨2025, 1, 1⟩, issued := ⟨2025, 3, 1⟩, maturity := ⟨2065, 2, 15⟩ }
    = true := by decide
-- 9 January 2066 is a Saturday.
example : weekday ⟨2066, 1, 9⟩ = 6 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `afterItsDate`, `s1473_006`, `s1432_008`, `dated_and_issue_wordings_differ`. -/
def whatIsItsDate : OpenQuestion where
  sections := [(.GV, "1473.006"), (.GV, "1432.008")]
  question := "In 'must mature not later than 40 years after its date', is a bond's 'date' \
    the date it bears (its dated date) or its date of issue or delivery?"
  assumed := "The date the bond bears (`Bond.dated`, used by `afterItsDate`)."

/-- `s1473_006`, `s3851_155`, `weekend_extension_matters`. -/
def weekendExtension : OpenQuestion where
  sections := [(.GV, "1473.006"), (.SD, "3851.155"), (.GV, "311.014")]
  question := "Does § 311.014(b), which extends a period whose last day is a Saturday, Sunday \
    or legal holiday, extend a 40-year bond maturity limit?"
  assumed := "No: the limit ends on the anniversary whatever day it falls on (`s1473_006`, \
    not `s1473_006Extended`)."

/-- `s6915_105`, `water_contract_start_matters`. -/
def waterContractStart : OpenQuestion where
  sections := [(.SD, "6915.105")]
  question := "From what day is the 40-year limit on a district water contract in § 6915.105 \
    counted: the day it is signed or the day its term begins?"
  assumed := "The day its term begins (`WaterContract.effective`, used by `s6915_105`)."

theorem whatIsItsDate_settled : Settled whatIsItsDate := sorry
theorem weekendExtension_settled : Settled weekendExtension := sorry
theorem waterContractStart_settled : Settled waterContractStart := sorry

end CaseLaw

end TxLaw.Rules.GV.FortyYearMaturityTemplate
