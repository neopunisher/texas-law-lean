import TxLaw.Rules.Core

/-!
# Government Code § 311.014 and § 311.005(10), (12): computation of time

The Code Construction Act's three rules for counting time, with the two
definitions of § 311.005 that feed them. Written from the official text as
downloaded (current through the 89th Legislature, 2025), in three passes:

1. **Types** – days are `Day`s from `TxLaw.Rules.Core`; a calendar date with
   its year, month and day visible, which (c) needs; which date follows which.
2. **The text, clause by clause** – § 311.014(a), (b), (c) and § 311.005(10),
   (12), each as its own definition named after its subdivision.
3. **Statements and proofs** – what follows from the text as written.

What is modelled: (a) first day excluded, last day included; (b) a last day
that is a Saturday, Sunday or legal holiday moves to the next day that is none
of those; (c) months counted to the same numerical day, or to the last day of
a shorter month; a week as seven days and a year as twelve months.

Chapter 311 does not list the "legal holidays" of (b); the term is defined in
§ 662.021, so the holiday calendar is an input here, and
`legal_holiday_is_defined_elsewhere` shows what that definition changes.
(a) does not say which day is "the first day"; the reading taken is marked at
`a`, and the Court of Criminal Appeals has since read it the same way
(`CaseLaw.whichIsTheFirstDay_ruling`). Section 311.014 speaks only of periods counted forward from a day; nothing
here counts backward. A consequence of (c) worth knowing: counting months is
not additive, because the clamp to a shorter month loses the starting day
(`months_not_additive`, bounded by `months_staged_differ_by_at_most_three`).

Not modelled: § 311.002 (the chapter reaches codes, their amendments and rules
under them, not every statute); "unless the statute or context ... requires a
different definition" in § 311.005; periods of hours; periods counted backward
from an event ("not later than the 10th day before"); § 312.011(7), (18), which
define "month" as "a calendar month" and "year" as "a calendar year". Section
312.011 sits in Subchapter B of chapter 312, which § 312.001 ("This subchapter
applies to ... all civil statutes") does not reach; its only stated limit is
"unless a different meaning is apparent from the context". How it bears on
§ 311.005(12) is not modelled. Also not modelled: any other statute or court
rule with its own way of counting.

**Do not date the end of a sentence or of community supervision with this
file.** *Nesbit v. State*, 227 S.W.3d 64, 68-69 (Tex. Crim. App. 2007), held
that such a restraint includes the first day it operates and excludes the
anniversary: ten years of community supervision from 29 April 1994 ended on
28 April 2004, a day before the date `yearsEnd` gives. That rule is not in the
words of § 311.014 and is not modelled.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.ComputationOfTime

/-! ## 1. Types -/

/-- A calendar date. § 311.014(c) speaks of "the same numerical day in the
concluding month", so months and days of the month have to be visible, which
they are not in a `Day`. The statements about (c) below are about these
fields; `Date.serial` gives the `Day`. -/
structure Date where
  /-- Year, Gregorian calendar; 1 or later. -/
  year : Nat
  /-- Month, 1 (January) to 12 (December). -/
  month : Nat
  /-- "the day of the month", (c): 1 to 31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- A date that exists on the calendar. `daysInMonth` (leap years included) is
not in the Texas text; (c) presupposes it when it asks whether "there are not
that many days in the concluding month". -/
def Date.valid (d : Date) : Bool :=
  1 ≤ d.year && 1 ≤ d.month && d.month ≤ 12 && 1 ≤ d.day && d.day ≤ daysInMonth d.year d.month

/-- The `Day` of a date. `serial_next` proves that the day after a date is the
next `Day`. -/
def Date.serial (d : Date) : Day := date d.year d.month d.day

/-- The day after a date. -/
def Date.next (d : Date) : Date :=
  if d.day < daysInMonth d.year d.month then { d with day := d.day + 1 }
  else if d.month < 12 then { d with month := d.month + 1, day := 1 }
  else { year := d.year + 1, month := 1, day := 1 }

/-- The date `n` calendar days after a date, one `next` at a time. -/
def Date.after (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => d.next.after n

/-- A date's place in calendar order: later dates have larger values. Used only
to say "not earlier" about two dates. -/
def Date.ord (d : Date) : Nat := (d.year * 12 + d.month) * 32 + d.day

/-! ## 2. The text, clause by clause

`a`, `b`, `c` are § 311.014(a), (b), (c). `def10` and `def12` are
§ 311.005(10) and (12). -/

/-- § 311.005(10): "'Week' means seven consecutive days." A number of weeks,
in days. -/
def def10 (weeks : Nat) : Nat := 7 * weeks

/-- § 311.005(12): "'Year' means 12 consecutive months." A number of years, in
months. Section 311.005 does not define "month". -/
def def12 (years : Nat) : Nat := 12 * years

/-- § 311.014(a): "In computing a period of days, the first day is excluded and
the last day is included." The last day of a period of `n` days.

The text does not say which day is "the first day". Here it is the day the
period is counted from (the day of the act or event), so that a period of `n`
days ends `n` days after it. This was first a choice; the Court of Criminal
Appeals has since read (a) the same way (`CaseLaw.whichIsTheFirstDay_ruling`). -/
def a (first : Day) (n : Nat) : Day := first.plus n

/-- (b)'s test: "a Saturday, Sunday, or legal holiday". Which days are legal
holidays is the argument `holiday`; chapter 311 does not list them. -/
def bClosed (holiday : Holidays) (d : Day) : Bool := isSaturday d || isSunday d || holiday d

/-- § 311.014(b): "If the last day of any period is a Saturday, Sunday, or
legal holiday, the period is extended to include the next day that is not a
Saturday, Sunday, or legal holiday." The new last day, given the old one.

**A choice:** the search looks at `within` days, starting with `last`, so that
it always stops; `none` means none of them qualified. The text assumes such a
day exists. `b_finds` says the bound never hides a day that is there, and
`b_no_holidays` that three days are enough when no holiday intervenes. Core's
`Day.rollPast` is the same search without the `none`. -/
def b (holiday : Holidays) (last : Day) : (within : Nat) → Option Day
  | 0 => none
  | within + 1 => if bClosed holiday last then b holiday (last.plus 1) within else some last

/-- § 311.014(c): "If a number of months is to be computed by counting the
months from a particular day, the period ends on the same numerical day in the
concluding month as the day of the month from which the computation is begun,
unless there are not that many days in the concluding month, in which case the
period ends on the last day of that month."

**A choice:** the text does not define "the concluding month". It is taken to
be the month `months` months after the month of `start`, because that is the
month reached by counting `months` months from the starting month. On `Day`s
this is Core's `plusMonths`; it is written out here on year, month and day
because the statements below are about them. -/
def c (start : Date) (months : Nat) : Date :=
  let k := start.year * 12 + (start.month - 1) + months
  { year := k / 12, month := k % 12 + 1, day := min start.day (daysInMonth (k / 12) (k % 12 + 1)) }

example : (c ⟨2027, 1, 31⟩ 1).serial = plusMonths (date 2027 1 31) 1 ∧
    (c ⟨2028, 2, 29⟩ 12).serial = plusYears (date 2028 2 29) 1 := by decide

/-- A period of weeks, by (a) through § 311.005(10). **A choice:** § 311.014
has no rule for weeks by name; seven "consecutive days" each are counted as a
period of days. -/
def weeksEnd (first : Day) (weeks : Nat) : Day := a first (def10 weeks)

/-- A period of years, by (c) through § 311.005(12). § 311.014 has no rule for
years by name; "12 consecutive months" counted from a particular day are
counted as (c) counts months. This was first a choice; a published court of
appeals opinion has since counted years this way
(`CaseLaw.yearsCountedAsMonths_ruling`). Not the last day of a sentence or of
community supervision, which *Nesbit v. State* (Tex. Crim. App. 2007) puts a
day earlier. -/
def yearsEnd (start : Date) (years : Nat) : Date := c start (def12 years)

/-- (a) then (b): the last day of a period of `n` days from `first`.

**A choice:** the search in (b) is given 14 days, here and in
`monthsDeadline`, so that it is computable. It returns `none` only if a
caller-supplied `holiday` closes 14 days in a row (`b_finds`: if a qualifying
day lies within the 14, it is found). The longest closed run in the worked
cases below, Thanksgiving through Sunday under § 662.021, is four days. -/
def daysDeadline (holiday : Holidays) (first : Date) (n : Nat) : Option Day :=
  b holiday (a first.serial n) 14

/-- (c) then (b): the last day of a period of `n` months from `start`. (b)
speaks of "the last day of any period", so it reaches periods of months too. -/
def monthsDeadline (holiday : Holidays) (start : Date) (n : Nat) : Option Day :=
  b holiday (c start n).serial 14

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. Only §§ 311.014 and 311.005(10), (12) are
formalized; the rest were read for context (scope, other definitions of
"month" and "year", and what a "legal holiday" might be). -/
def cites : List (Code × String) :=
  [(.GV, "311.014"), (.GV, "311.005"), (.GV, "311.002"), (.GV, "311.003"), (.GV, "311.011"),
   (.GV, "311.016"), (.GV, "311.026"), (.GV, "312.001"), (.GV, "312.011"), (.GV, "662.001"),
   (.GV, "662.003"), (.GV, "662.004"), (.GV, "662.005"), (.GV, "662.021"), (.GV, "662.022")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The calendar underneath -/

theorem daysIn_bounds (y m : Nat) : 28 ≤ daysInMonth y m ∧ daysInMonth y m ≤ 31 := by
  unfold daysInMonth
  repeat' split
  all_goals omega

/-- Two `Day`s with the same number are the same day. -/
theorem Day.eq_of_n {a b : Day} (h : a.n = b.n) : a = b := by
  cases a; cases b; simp_all

/-- Core's `date` as one formula in the year (counted from March), without its
400-year eras. -/
theorem date_n (y m d : Nat) :
    (date y m d).n =
      365 * (if m ≤ 2 then y - 1 else y) + (if m ≤ 2 then y - 1 else y) / 4
        - (if m ≤ 2 then y - 1 else y) / 100 + (if m ≤ 2 then y - 1 else y) / 400
        + ((153 * ((m + 9) % 12) + 2) / 5 + d - 1) := by
  simp only [date]
  generalize (if m ≤ 2 then y - 1 else y) = y'
  omega

/-- From the last day of February to 1 March, leap year or not. -/
theorem feb_to_march (y : Nat) (hy : 1 ≤ y) :
    Date.serial ⟨y, 3, 1⟩ = (Date.serial ⟨y, 2, daysInMonth y 2⟩).plus 1 := by
  apply Day.eq_of_n
  have h4 : y / 4 = (y - 1) / 4 + (if y % 4 = 0 then 1 else 0) := by split <;> omega
  have h100 : y / 100 = (y - 1) / 100 + (if y % 100 = 0 then 1 else 0) := by split <;> omega
  have h400 : y / 400 = (y - 1) / 400 + (if y % 400 = 0 then 1 else 0) := by split <;> omega
  have a1 : y % 400 = 0 → y % 100 = 0 := by omega
  have a2 : y % 100 = 0 → y % 4 = 0 := by omega
  have b1 : (y - 1) / 100 ≤ (y - 1) / 4 := by omega
  simp only [Date.serial, Day.plus, date_n, daysInMonth, isLeapYear]
  simp
  rw [h4, h100, h400]
  generalize (y - 1) / 4 = q4 at *
  generalize (y - 1) / 100 = q100 at *
  generalize (y - 1) / 400 = q400 at *
  by_cases c4 : y % 4 = 0 <;> by_cases c100 : y % 100 = 0 <;> by_cases c400 : y % 400 = 0 <;>
    simp_all <;> omega

/-- `Day`s follow the calendar: the day after any date is the next `Day`,
across month ends, year ends and leap days. -/
theorem serial_next (d : Date) (h : d.valid = true) : d.next.serial = d.serial.plus 1 := by
  obtain ⟨y, m, dd⟩ := d
  simp [Date.valid] at h
  simp only [Date.next]
  split
  · apply Day.eq_of_n
    simp only [Date.serial, Day.plus, date_n]
    omega
  · next hlt =>
    have hdd : dd = daysInMonth y m := by omega
    subst hdd
    have hm : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10
        ∨ m = 11 ∨ m = 12 := by omega
    rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    case inr.inl => simpa using feb_to_march y h.1.1.1.1
    all_goals apply Day.eq_of_n
    all_goals simp [Date.serial, Day.plus, date_n, daysInMonth]
    all_goals omega

-- 1 January 1970 was a Thursday (`3`), as Core's `Day.weekday` has it.
example : (Date.serial ⟨1970, 1, 1⟩).weekday = 3 := by decide

/-! ### (a): days -/

/-- The day after a real date is a real date. -/
theorem next_valid (d : Date) (h : d.valid = true) : d.next.valid = true := by
  obtain ⟨y, m, dd⟩ := d
  have hb := daysIn_bounds y m
  have hb1 := daysIn_bounds y (m + 1)
  have hb2 := daysIn_bounds (y + 1) 1
  simp [Date.valid] at h
  simp only [Date.next]
  split
  · simp [Date.valid]; omega
  · split
    · simp [Date.valid]; omega
    · simp [Date.valid]; omega

/-- (a) on the calendar: a period of `n` days counted from a real date ends on
the date reached by stepping forward one calendar day `n` times. The starting
date is the excluded "first day"; the `n`th step is the included last day. A
one-day period from a date ends on the next date. -/
theorem a_counts_calendar_days (n : Nat) : ∀ (d : Date), d.valid = true →
    a d.serial n = (d.after n).serial := by
  induction n with
  | zero => intro d _; simp [a, Date.after, Day.plus]
  | succ n ih =>
    intro d h
    rw [Date.after, ← ih d.next (next_valid d h), serial_next d h]
    exact Day.eq_of_n (by simp only [a, Day.plus]; omega)

/-- § 311.005(10) with (a): a period of whole weeks ends on the weekday it
began on. -/
theorem weeks_end_on_the_same_weekday (first : Day) (weeks : Nat) :
    (weeksEnd first weeks).weekday = first.weekday := by
  simp only [weeksEnd, a, def10, Day.weekday, Day.plus]
  omega

/-! ### (b): Saturdays, Sundays and legal holidays -/

/-- What (b) returns, in one statement: not earlier, not a Saturday, Sunday or
holiday, and every day passed over was one. -/
theorem b_core (holiday : Holidays) (within : Nat) : ∀ (last r : Day),
    b holiday last within = some r →
    last ≤ r ∧ bClosed holiday r = false ∧ ∀ d, last ≤ d → d < r → bClosed holiday d = true := by
  induction within with
  | zero => intro last r h; simp [b] at h
  | succ n ih =>
    intro last r h
    simp only [b] at h
    split at h
    · have ⟨h₁, h₂, h₃⟩ := ih (last.plus 1) r h
      refine ⟨Nat.le_of_succ_le h₁, h₂, fun d hd hlt => ?_⟩
      by_cases hd' : d = last
      · subst hd'; assumption
      · exact h₃ d (Nat.lt_of_le_of_ne hd fun hn => hd' (Day.eq_of_n hn.symm)) hlt
    · injection h with h
      subst h
      exact ⟨Nat.le_refl _, by simp_all, fun d hd hlt => absurd hlt (Nat.not_lt.mpr hd)⟩

/-- The extended last day is never a Saturday, a Sunday or a legal holiday. -/
theorem b_never_weekend_or_holiday (holiday : Holidays) (last r : Day) (within : Nat)
    (h : b holiday last within = some r) :
    isSaturday r = false ∧ isSunday r = false ∧ holiday r = false := by
  have := (b_core holiday within last r h).2.1
  simpa [bClosed, and_assoc] using this

/-- (b) only extends: the last day never moves earlier. -/
theorem b_never_earlier (holiday : Holidays) (last r : Day) (within : Nat)
    (h : b holiday last within = some r) : last ≤ r :=
  (b_core holiday within last r h).1

/-- The bound in `b` hides nothing: if a qualifying day lies within the days
searched, `b` finds one. -/
theorem b_finds (holiday : Holidays) (within : Nat) : ∀ (last : Day) (k : Nat), k < within →
    bClosed holiday (last.plus k) = false → (b holiday last within).isSome = true := by
  induction within with
  | zero => intro last k hk; omega
  | succ n ih =>
    intro last k hk hopen
    simp only [b]
    split
    · next hclosed =>
      cases k with
      | zero => simp_all [Day.plus]
      | succ k' =>
        exact ih (last.plus 1) k' (by omega) (by rw [← hopen]; simp only [Day.plus]; congr 2; omega)
    · rfl

/-- With no legal holiday in the way, (b) is: Saturday to Monday, Sunday to
Monday, any other day unchanged. -/
theorem b_no_holidays (last : Day) :
    b noHolidays last 3 =
      some (if isSaturday last then last.plus 2 else if isSunday last then last.plus 1 else last) := by
  have h1 : (last.n + 1 + 2) % 7 = ((last.n + 2) % 7 + 1) % 7 := by omega
  have h2 : (last.n + 1 + 1 + 2) % 7 = ((last.n + 2) % 7 + 2) % 7 := by omega
  have hw : (last.n + 2) % 7 = 0 ∨ (last.n + 2) % 7 = 1 ∨ (last.n + 2) % 7 = 2 ∨
      (last.n + 2) % 7 = 3 ∨ (last.n + 2) % 7 = 4 ∨ (last.n + 2) % 7 = 5 ∨ (last.n + 2) % 7 = 6 := by
    omega
  simp only [b, bClosed, isSaturday, isSunday, noHolidays, Day.weekday, Day.plus, Bool.or_false,
    h1, h2]
  rcases hw with hw | hw | hw | hw | hw | hw | hw <;> simp [hw]

/-- A later last day never gives an earlier extended day, whatever the holidays. -/
theorem b_monotone (holiday : Holidays) (l₁ l₂ : Day) (w₁ w₂ : Nat) (r₁ r₂ : Day) (hl : l₁ ≤ l₂)
    (h₁ : b holiday l₁ w₁ = some r₁) (h₂ : b holiday l₂ w₂ = some r₂) : r₁ ≤ r₂ := by
  have ⟨_, _, hbetween⟩ := b_core holiday w₁ l₁ r₁ h₁
  have ⟨hge, hopen, _⟩ := b_core holiday w₂ l₂ r₂ h₂
  cases Nat.lt_or_ge r₂.n r₁.n with
  | inl hlt => simp [hbetween r₂ (Nat.le_trans hl hge) hlt] at hopen
  | inr hge' => exact hge'

/-- A period of whole weeks that begins on a Saturday or Sunday never ends on
its nominal last day: that day is the same weekday, so (b) always moves it. -/
theorem whole_weeks_from_a_weekend_always_extend (holiday : Holidays) (first : Day)
    (weeks within : Nat) (r : Day) (hw : isSaturday first = true ∨ isSunday first = true)
    (h : b holiday (weeksEnd first weeks) within = some r) : weeksEnd first weeks < r := by
  have hsame := weeks_end_on_the_same_weekday first weeks
  have ⟨hle, hopen, _⟩ := b_core holiday within _ r h
  have hne : r ≠ weeksEnd first weeks := by
    intro heq
    rw [heq] at hopen
    simp [bClosed, isSaturday, isSunday, hsame] at hopen hw
    omega
  exact Nat.lt_of_le_of_ne hle fun hn => hne (Day.eq_of_n hn.symm)

/-- Christmas week 2026 under § 662.021, which lists as legal holidays the
national holidays and the state holidays of § 662.003(b)(1)–(6): 25 December
only. -/
def legalHolidays662 : Holidays := fun d => d == date 2026 12 25

/-- The same week if "legal holiday" took in every state holiday of
§ 662.003(b), including (7) "the 24th day of December" and (8) "the 26th day
of December". -/
def allStateHolidays : Holidays := fun d =>
  d == date 2026 12 24 || d == date 2026 12 25 || d == date 2026 12 26

/-- What § 662.021's exclusion of § 662.003(b)(7)–(8) changes for (b): a
period whose last day is Thursday, 24 December 2026 ends that day under the
§ 662.021 list, where it would run to Monday, 28 December if 24 and 26
December counted. Chapter 311 has no entry for "legal holiday", but § 662.021
("A legal holiday includes only the following days") defines the term and
§ 311.011(b) has words with a meaning "by legislative definition" read that
way. So this is not an open reading: the second computation is the one the
statutes rule out. Formally, it shows only that (b) turns on its holiday
argument; the legal point is the definition elsewhere. -/
theorem legal_holiday_is_defined_elsewhere :
    b legalHolidays662 (date 2026 12 24) 14 = some (date 2026 12 24) ∧
    b allStateHolidays (date 2026 12 24) 14 = some (date 2026 12 28) := by
  decide

/-! ### (c): months, and years as twelve of them -/

/-- (c) always names a real date. -/
theorem c_valid (start : Date) (n : Nat) (h : start.valid = true) : (c start n).valid = true := by
  have valid_iff : ∀ d : Date, d.valid = true ↔
      1 ≤ d.year ∧ 1 ≤ d.month ∧ d.month ≤ 12 ∧ 1 ≤ d.day ∧ d.day ≤ daysInMonth d.year d.month := by
    intro d
    simp [Date.valid, and_assoc]
  rw [valid_iff] at h ⊢
  have hb := daysIn_bounds (c start n).year (c start n).month
  simp only [c] at hb ⊢
  omega

/-- Counting from the 31st always ends on the last day of the concluding
month, whichever month that is. -/
theorem c_from_the_31st_ends_on_the_last_day (start : Date) (n : Nat) (h : start.day = 31) :
    (c start n).day = daysInMonth (c start n).year (c start n).month := by
  have hb := daysIn_bounds ((start.year * 12 + (start.month - 1) + n) / 12)
    ((start.year * 12 + (start.month - 1) + n) % 12 + 1)
  simp only [c, h]
  omega

/-- Counting from the 28th or earlier always ends on the same numerical day:
every month has that many days. -/
theorem c_same_numerical_day (start : Date) (n : Nat) (h : start.day ≤ 28) :
    (c start n).day = start.day := by
  have hb := daysIn_bounds ((start.year * 12 + (start.month - 1) + n) / 12)
    ((start.year * 12 + (start.month - 1) + n) % 12 + 1)
  simp only [c]
  omega

/-- A later starting day never gives an earlier end, for the same number of months. -/
theorem c_later_start_never_ends_earlier (s₁ s₂ : Date) (n : Nat) (h₁ : s₁.valid = true)
    (h₂ : s₂.valid = true) (h : s₁.ord ≤ s₂.ord) : (c s₁ n).ord ≤ (c s₂ n).ord := by
  obtain ⟨y₁, m₁, d₁⟩ := s₁
  obtain ⟨y₂, m₂, d₂⟩ := s₂
  simp [Date.valid] at h₁ h₂
  have hb₁ := daysIn_bounds y₁ m₁
  have hb₂ := daysIn_bounds y₂ m₂
  have hc₁ := daysIn_bounds ((y₁ * 12 + (m₁ - 1) + n) / 12) ((y₁ * 12 + (m₁ - 1) + n) % 12 + 1)
  have hc₂ := daysIn_bounds ((y₂ * 12 + (m₂ - 1) + n) / 12) ((y₂ * 12 + (m₂ - 1) + n) % 12 + 1)
  simp only [Date.ord, c] at *
  by_cases hsame : y₁ * 12 + m₁ = y₂ * 12 + m₂
  · have hy : y₁ = y₂ := by omega
    have hm : m₁ = m₂ := by omega
    subst hy hm
    omega
  · omega

/-- A consequence of (c): counting months is not additive. Two months counted
from 31 January 2027 end on 31 March; one month from 31 January ends on
28 February, and one month from 28 February ends on 28 March. The clamp to a
shorter month loses the original numerical day. (c) answers each set of facts
on its own; whether a period is one count of months or several is for the
statute that creates it. -/
theorem months_not_additive :
    c (c ⟨2027, 1, 31⟩ 1) 1 = ⟨2027, 3, 28⟩ ∧ c ⟨2027, 1, 31⟩ 2 = ⟨2027, 3, 31⟩ := by decide

/-- How far apart the two counts can be: counting `m` months and then `n` more
lands in the same month as counting `m + n` at once, never later, and at most
three days earlier (31 less 28, the shortest month). -/
theorem months_staged_differ_by_at_most_three (s : Date) (m n : Nat) (h : s.day ≤ 31) :
    (c (c s m) n).year = (c s (m + n)).year ∧ (c (c s m) n).month = (c s (m + n)).month ∧
    (c (c s m) n).day ≤ (c s (m + n)).day ∧ (c s (m + n)).day ≤ (c (c s m) n).day + 3 := by
  obtain ⟨y, mo, d⟩ := s
  simp only at h
  have hk : (y * 12 + (mo - 1) + m) / 12 * 12 + ((y * 12 + (mo - 1) + m) % 12 + 1 - 1) + n
      = y * 12 + (mo - 1) + (m + n) := by omega
  have hb := daysIn_bounds ((y * 12 + (mo - 1) + m) / 12) ((y * 12 + (mo - 1) + m) % 12 + 1)
  simp only [c, hk]
  refine ⟨trivial, trivial, ?_, ?_⟩ <;> omega

/-- Four different starting days, one last day: one month from 28, 29, 30 or
31 January 2027 ends on 28 February. -/
theorem four_starts_one_end :
    ∀ d ∈ [28, 29, 30, 31], c ⟨2027, 1, d⟩ 1 = ⟨2027, 2, 28⟩ := by decide

/-- § 311.005(12) with (c): a period of years ends on the same month and day,
that many years on — except from 29 February. -/
theorem years_end_on_the_same_date (start : Date) (n : Nat) (h : start.valid = true)
    (hleap : ¬ (start.month = 2 ∧ start.day = 29)) :
    yearsEnd start n = { start with year := start.year + n } := by
  obtain ⟨y, m, d⟩ := start
  simp [Date.valid] at h
  have hy : (y * 12 + (m - 1) + 12 * n) / 12 = y + n := by omega
  have hm : (y * 12 + (m - 1) + 12 * n) % 12 + 1 = m := by omega
  have hb := daysIn_bounds (y + n) m
  have hd : min d (daysInMonth (y + n) m) = d := by
    by_cases h2 : m = 2
    · subst h2
      have : daysInMonth y 2 ≤ 29 := by unfold daysInMonth; simp; split <;> omega
      simp at hleap
      omega
    · have : daysInMonth (y + n) m = daysInMonth y m := by simp [daysInMonth, h2]
      omega
  simp only [yearsEnd, c, def12, hy, hm, hd]

/-- The exception: a year from 29 February 2028 ends on 28 February 2029.
And, as `months_not_additive` shows for months, years counted through (c) are
not additive: four years from 29 February 2028 end on 29 February 2032, but
four successive one-year counts, each from the end of the last, end on
28 February 2032, because the first lands on the 28th. -/
theorem years_from_leap_day :
    yearsEnd ⟨2028, 2, 29⟩ 1 = ⟨2029, 2, 28⟩ ∧
    yearsEnd ⟨2028, 2, 29⟩ 4 = ⟨2032, 2, 29⟩ ∧
    yearsEnd (yearsEnd (yearsEnd (yearsEnd ⟨2028, 2, 29⟩ 1) 1) 1) 1 = ⟨2032, 2, 28⟩ := by
  decide

/-! ### Worked cases -/

-- 30 days from Thursday, 10 December 2026: (a) ends on 9 January 2027, a
-- Saturday; (b) extends it to Monday, 11 January.
example : a (date 2026 12 10) 30 = date 2027 1 9 := by decide
example : isSaturday (date 2027 1 9) = true := by decide
example : daysDeadline noHolidays ⟨2026, 12, 10⟩ 30 = some (date 2027 1 11) := by decide
-- One month from Sunday, 31 January 2027: (c) ends on 28 February, a Sunday;
-- (b) extends it to Monday, 1 March.
example : monthsDeadline noHolidays ⟨2027, 1, 31⟩ 1 = some (date 2027 3 1) := by decide
-- One month from 31 January 2028, a leap year: 29 February, a Tuesday; no extension.
example : monthsDeadline noHolidays ⟨2028, 1, 31⟩ 1 = some (date 2028 2 29) := by decide
-- A period ending on Thanksgiving, 26 November 2026 (§ 662.003(a)(8)), with the
-- Friday after it (§ 662.003(b)(6)) also a legal holiday under § 662.021: four
-- days pass before Monday, 30 November.
example : b (fun d => d == date 2026 11 26 || d == date 2026 11 27)
    (date 2026 11 26) 14 = some (date 2026 11 30) := by decide
-- Two weeks from a Thursday is a Thursday.
example : weeksEnd (date 2026 12 10) 2 = date 2026 12 24 := by decide

namespace CaseLaw

/-- `a`, and through it `daysDeadline`, `weeksEnd` and `a_counts_calendar_days`. -/
def whichIsTheFirstDay : OpenQuestion where
  sections := [(.GV, "311.014")]
  question := "In § 311.014(a), \"the first day is excluded\": is \"the first day\" the day of \
    the act or event from which the period runs, or the first day after it?"
  assumed := "The day of the act or event, so a period of n days ends n days after it (`a`)."

/-- `weeksEnd`, `weeks_end_on_the_same_weekday`, `whole_weeks_from_a_weekend_always_extend`. -/
def weeksCountedAsDays : OpenQuestion where
  sections := [(.GV, "311.014"), (.GV, "311.005")]
  question := "§ 311.014 has no rule for periods of weeks. Is a period of weeks counted under \
    § 311.014(a) as a period of days, through § 311.005(10) (\"seven consecutive days\")?"
  assumed := "Yes: n weeks are counted under (a) as 7 * n days (`weeksEnd`)."

/-- `yearsEnd`, `years_end_on_the_same_date`, `years_from_leap_day`. -/
def yearsCountedAsMonths : OpenQuestion where
  sections := [(.GV, "311.014"), (.GV, "311.005")]
  question := "§ 311.014 has no rule for periods of years. Is a period of years counted under \
    § 311.014(c) as a number of months, through § 311.005(12) (\"12 consecutive months\"), \
    so that a year from 29 February ends on 28 February?"
  assumed := "Yes: n years are counted under (c) as 12 * n months (`yearsEnd`)."

def whichIsTheFirstDay_ruling : Ruling whichIsTheFirstDay where
  citation := "Ex parte Vieira, No. PD-0690-22, slip op. at 9-10 (Tex. Crim. App. Sept. 27, 2023)"
  opinion := 9881356
  court := .highest
  words := "The “first day” is the day from which the computation begins but it is also \
    excluded from the computed period. So Article 12.04 does not enable Section 311.014(c) to \
    work from the day after the day of the offense. By its plain language, the time period in \
    Section 311.014(c) can run only from the day the computation period begins—even though that \
    day is excluded—and the day the computation begins for limitations purposes is, under the \
    plain language of Article 12.02, the day of the offense."
  holding := "\"The first day\" of § 311.014(a) is the day the period is counted from (for a \
    period running from an event, the day of the event itself), and it is that day that is \
    excluded; the day after it does not become a new first day. Rejecting the State's attempt \
    to exclude the offense day and then count from the next day, the court held a two-year \
    indictment returned on July 9, 2021, for a July 7, 2019, offense time-barred. So a period of \
    n days ends n days after the event, as `a` reads it."
  changed := false
  currency := "§ 311.014 has not been amended since its enactment (Acts 1985, 69th Leg., \
    ch. 479, eff. Sept. 1, 1985); the court read the text now in force."

theorem weeksCountedAsDays_settled : Settled weeksCountedAsDays := sorry

def yearsCountedAsMonths_ruling : Ruling yearsCountedAsMonths where
  citation := "Salahat v. Kincaid, 195 S.W.3d 342, 343-44 (Tex. App.—Fort Worth 2006, no pet.)"
  opinion := 9643224
  court := .appeals
  words := "Under the Code Construction Act, a year is defined as twelve consecutive months. ... \
    Thus, in accordance with the above, two years, or twenty-four months, from February 25, 2002 \
    is February 25, 2004."
  holding := "Yes. A period of years is counted as 12 months a year through § 311.005(12), and \
    the months are counted under § 311.014(c) to the same numerical day: two years from \
    February 25, 2002, ended February 25, 2004, and the court held limitations ran on that \
    day. The court did not have a 29 February start; the end on 28 February follows from \
    (c)'s own clamp to the last day of a shorter concluding month once years are counted as \
    months. No Supreme Court or Court of Criminal Appeals holding found adopts that count for \
    periods of years generally (Ex parte Vieira (Tex. Crim. App. 2023) reasoned the same way \
    but left open whether (c) applies to criminal limitations). For periods other than a \
    restraint on liberty, no published court of appeals opinion found counts years another \
    way. The answer does not reach the length of a restraint: Nesbit v. State, 227 S.W.3d 64, 68-69 (Tex. Crim. App. 2007), held \
    that a sentence of imprisonment or a term of community supervision includes the first day \
    its restrictions operate and excludes the anniversary, so ten years from April 29, 1994, \
    ended April 28, 2004, not the April 29 that (c)'s same numerical day gives; Pino v. State, \
    189 S.W.3d 911, 914-15 (Tex. App.—Texarkana 2006, no pet.), had held the same for \
    deferred community supervision."
  changed := false
  currency := "§ 311.014 has not been amended since 1985. § 311.005 was amended by H.B. 229 \
    (89th Leg., eff. Sept. 1, 2025), which added definitions (14) to (20) of sex-related terms; \
    (12) (\"'Year' means 12 consecutive months\") is unchanged, so the answer applies to the \
    current text."

end CaseLaw

end TxLaw.Rules.GV.ComputationOfTime
