import TxLaw.Corpus

/-!
# Shared vocabulary for rules blocks

Things many sections talk about, defined once: offense grades and their
punishments (Penal Code ch. 12), money in cents, and the check that a rules
file's citations exist in the corpus. A rules file should use these rather
than define its own.
-/

namespace TxLaw.Rules

-- Money in cents, so "$100 or more" and "less than $100" meet exactly.
-- `$100` is `100_00`. From `lean-law-core`.
export LawCore (Cents)

/-! ## Dates

The law changes, and a case is governed by the text in force on some date
(for an offense, usually the day it was committed). A `Day` is a calendar day,
so a rule can take one and pick the version of the text in force on it. -/

-- `Day`, `date y m d`, `Day.ymd` and `Day.weekday` come from `lean-law-core`:
-- a calendar day numbered from 1 March of year 0, which the kernel computes with.
export LawCore (Day date)

-- So a rules file can still name `Day.weekday` and `Day.ymd` (in `simp only [...]`,
-- say): `Day` alone is an alias, and Lean does not look through it for a longer name.
namespace Day
export LawCore.Day (weekday ymd)
end Day

example : (date 2000 1 1).weekday = 5 := by decide   -- a Saturday
example : (date 2015 9 1).n - (date 2000 1 1).n = 5722 := by decide
example : (date 2024 2 29).ymd = (2024, 2, 29) := by decide

/-! ### Calendar arithmetic

Arithmetic the deadlines need, not law: a rules file uses these rather than a
calendar of its own. What a statute says about counting (which day is the
first, whether a weekend extends a period, what "a month" is) stays in the
file that reads that statute. -/

theorem _root_.LawCore.Day.le_def (a b : Day) : a ≤ b ↔ a.n ≤ b.n := Iff.rfl
theorem _root_.LawCore.Day.lt_def (a b : Day) : a < b ↔ a.n < b.n := Iff.rfl

/-- The day `k` days after `d`. -/
def _root_.LawCore.Day.plus (d : Day) (k : Nat) : Day := ⟨d.n + k⟩

/-- The day `k` days before `d`. -/
def _root_.LawCore.Day.minus (d : Day) (k : Nat) : Day := ⟨d.n - k⟩

-- `Day` is `LawCore.Day`, so these are declared in its namespace, where `d.plus 3`
-- looks. The aliases let a rules file still name them `Day.plus`, `Day.le_def`.
namespace Day
export LawCore.Day (le_def lt_def plus minus)
end Day

/-- The later of two days. -/
def _root_.LawCore.Day.later (a b : Day) : Day := if a ≤ b then b else a

/-- The earlier of two days. -/
def _root_.LawCore.Day.earlier (a b : Day) : Day := if a ≤ b then a else b

#guard (date 2026 1 31).later (date 2026 2 1) = date 2026 2 1
#guard (date 2026 1 31).earlier (date 2026 2 1) = date 2026 1 31

theorem _root_.LawCore.Day.le_later (a b : Day) : a ≤ a.later b := by
  unfold LawCore.Day.later; split
  · assumption
  · exact Nat.le_refl a.n

theorem _root_.LawCore.Day.earlier_le (a b : Day) : a.earlier b ≤ b := by
  unfold LawCore.Day.earlier; split
  · assumption
  · exact Nat.le_refl b.n

theorem _root_.LawCore.Day.later_n (a b : Day) : (a.later b).n = max a.n b.n := by
  unfold LawCore.Day.later; split <;> simp_all [LawCore.Day.le_def] <;> omega
theorem _root_.LawCore.Day.earlier_n (a b : Day) : (a.earlier b).n = min a.n b.n := by
  unfold LawCore.Day.earlier; split <;> simp_all [LawCore.Day.le_def] <;> omega

namespace Day
export LawCore.Day (later earlier le_later earlier_le later_n earlier_n)
end Day

/-- Days from `a` to `b`; `0` if `b` is not after `a`. -/
def daysBetween (a b : Day) : Nat := b.n - a.n

def isSaturday (d : Day) : Bool := d.weekday == 5
def isSunday (d : Day) : Bool := d.weekday == 6
def isWeekend (d : Day) : Bool := 5 ≤ d.weekday

/-- `holiday d`: a legal holiday. Which days are is rarely in the text a rules
file reads; a case supplies them. -/
abbrev Holidays := Day → Bool

def noHolidays : Holidays := fun _ => false

/-- A business day: Monday to Friday, and not a holiday. -/
def isBusinessDay (holiday : Holidays) (d : Day) : Bool := !isWeekend d && !holiday d

/-- Business days after `a`, up to and including `b`. -/
def businessDaysBetween (holiday : Holidays) (a b : Day) : Nat :=
  ((List.range (daysBetween a b)).filter fun i => isBusinessDay holiday (a.plus (i + 1))).length

/-- The day on which `k` business days after `a` have passed. -/
def plusBusinessDays (holiday : Holidays) (a : Day) (k : Nat) : Day :=
  go a k (7 * k + 31)
where
  go (d : Day) : Nat → Nat → Day
    | 0, _ => d
    | _, 0 => d
    | k + 1, fuel + 1 =>
      if isBusinessDay holiday (d.plus 1) then go (d.plus 1) k fuel else go (d.plus 1) (k + 1) fuel

/-- The first day from `d` on that is not `closed`, looking at most `fuel` days
ahead. With `closed` a weekend or holiday this is the usual "extended to
include the next day that is not a Saturday, Sunday, or legal holiday". -/
def _root_.LawCore.Day.rollPast (closed : Day → Bool) (d : Day) : (fuel : Nat := 31) → Day
  | 0 => d
  | k + 1 => if closed d then LawCore.Day.rollPast closed (d.plus 1) k else d

/-- Rolling forward never moves a day back. -/
theorem _root_.LawCore.Day.le_rollPast (closed : Day → Bool) (d : Day) (fuel : Nat) :
    d ≤ d.rollPast closed fuel := by
  induction fuel generalizing d with
  | zero => exact Nat.le_refl _
  | succ k ih =>
    simp only [LawCore.Day.rollPast]
    split
    · exact Nat.le_trans (Nat.le_succ d.n) (ih (d.plus 1))
    · exact Nat.le_refl _

/-- Rolling forward moves a day at most `fuel` days. -/
theorem _root_.LawCore.Day.rollPast_le (closed : Day → Bool) (d : Day) (fuel : Nat) :
    d.rollPast closed fuel ≤ d.plus fuel := by
  induction fuel generalizing d with
  | zero => exact Nat.le_refl _
  | succ n ih =>
    simp only [LawCore.Day.rollPast]
    split
    · have := ih (d.plus 1); simp only [LawCore.Day.le_def, LawCore.Day.plus] at *; omega
    · simp only [LawCore.Day.le_def, LawCore.Day.plus]; omega

/-- Every day `rollPast` passes over is closed. -/
theorem _root_.LawCore.Day.rollPast_skips_closed (closed : Day → Bool) (fuel : Nat) (d x : Day)
    (h1 : d ≤ x) (h2 : x < d.rollPast closed fuel) : closed x = true := by
  induction fuel generalizing d with
  | zero => exact absurd h2 (Nat.not_lt.mpr h1)
  | succ n ih =>
    simp only [LawCore.Day.rollPast] at h2
    split at h2
    · rename_i hc
      rcases Nat.eq_or_lt_of_le h1 with hx | hx
      · rw [← show d = x from congrArg LawCore.Day.mk hx]; exact hc
      · exact ih (d.plus 1) hx h2
    · exact absurd h2 (Nat.not_lt.mpr h1)

namespace Day
export LawCore.Day (rollPast le_rollPast rollPast_le rollPast_skips_closed)
end Day

def isLeapYear (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then (if isLeapYear y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30 else 31

/-- The same date `k` calendar months later, or the month's last day when that
month is shorter (31 January plus one month is 28 or 29 February). -/
def plusMonths (d : Day) (k : Nat) : Day :=
  let (y, m, dd) := d.ymd
  let t := y * 12 + (m - 1) + k
  let y' := t / 12
  let m' := t % 12 + 1
  date y' m' (min dd (daysInMonth y' m'))

/-- The same date `k` calendar years later; 29 February lands on 28 February
in a year without one. -/
def plusYears (d : Day) (k : Nat) : Day := plusMonths d (12 * k)

example : plusMonths (date 2026 1 31) 1 = date 2026 2 28 := by decide
example : plusYears (date 2024 2 29) 1 = date 2025 2 28 := by decide
example : plusMonths (date 2026 12 11) 1 = date 2027 1 11 := by decide
/-- Friday 11 December 2026 plus 3 business days is Wednesday the 16th. -/
example : plusBusinessDays noHolidays (date 2026 12 11) 3 = date 2026 12 16 := by decide
example : businessDaysBetween noHolidays (date 2026 12 11) (date 2026 12 16) = 3 := by decide
/-- Saturday 12 December 2026 rolls to Monday the 14th. -/
example : (date 2026 12 12).rollPast isWeekend = date 2026 12 14 := by decide

/-- The last day up to `d` that is not `closed`, looking at most `fuel` days
back: `rollPast` for a period counted back from an event. -/
def _root_.LawCore.Day.rollBack (closed : Day → Bool) (d : Day) : (fuel : Nat := 31) → Day
  | 0 => d
  | k + 1 => if closed d then LawCore.Day.rollBack closed (d.minus 1) k else d

namespace Day
export LawCore.Day (rollBack)
end Day

/-- Saturday 12 December 2026 rolls back to Friday the 11th. -/
example : (date 2026 12 12).rollBack isWeekend = date 2026 12 11 := by decide

/-- The weekday `k` days on. -/
theorem weekday_plus (d : Day) (k : Nat) : (d.plus k).weekday = (d.weekday + k) % 7 := by
  simp only [Day.weekday, Day.plus]; omega

/-- Rolling past a weekend: a Saturday moves two days, a Sunday one, and no other
day moves. -/
theorem rollPast_isWeekend (d : Day) (k : Nat) : d.rollPast isWeekend (k + 3) =
    if isSaturday d then d.plus 2 else if isSunday d then d.plus 1 else d := by
  have step : ∀ (x : Day) (k : Nat), x.rollPast isWeekend (k + 1) =
      if isWeekend x then (x.plus 1).rollPast isWeekend k else x := fun _ _ => rfl
  rw [show k + 3 = k + 1 + 1 + 1 from rfl, step, step, step]
  simp only [isWeekend, isSaturday, isSunday, Day.weekday, Day.plus, beq_iff_eq]
  have h : (d.n + 2) % 7 = 5 ∨ (d.n + 2) % 7 = 6 ∨ (d.n + 2) % 7 < 5 := by omega
  rcases h with h | h | h
  · simp [h, show (d.n + 1 + 2) % 7 = 6 by omega, show (d.n + 1 + 1 + 2) % 7 = 0 by omega]
  · simp [h, show (d.n + 1 + 2) % 7 = 0 by omega]
  · simp [show ¬ 5 ≤ (d.n + 2) % 7 by omega, show (d.n + 2) % 7 ≠ 5 by omega,
      show (d.n + 2) % 7 ≠ 6 by omega]

/-- Rolling back past a weekend: a Saturday moves one day, a Sunday two, and no
other day moves. -/
theorem rollBack_isWeekend (d : Day) (k : Nat) : d.rollBack isWeekend (k + 3) =
    if isSaturday d then d.minus 1 else if isSunday d then d.minus 2 else d := by
  have step : ∀ (x : Day) (k : Nat), x.rollBack isWeekend (k + 1) =
      if isWeekend x then (x.minus 1).rollBack isWeekend k else x := fun _ _ => rfl
  rw [show k + 3 = k + 1 + 1 + 1 from rfl, step, step, step]
  simp only [isWeekend, isSaturday, isSunday, Day.weekday, Day.minus, beq_iff_eq]
  have h : (d.n + 2) % 7 = 5 ∨ (d.n + 2) % 7 = 6 ∨ (d.n + 2) % 7 < 5 := by omega
  rcases h with h | h | h
  · simp [h, show (d.n - 1 + 2) % 7 = 4 by omega]
  · simp [h, show (d.n - 1 + 2) % 7 = 5 by omega, show (d.n - 2 + 2) % 7 = 4 by omega,
      Nat.sub_sub]
  · simp [show ¬ 5 ≤ (d.n + 2) % 7 by omega, show (d.n + 2) % 7 ≠ 5 by omega,
      show (d.n + 2) % 7 ≠ 6 by omega]

/-! ### Year, month and day

A `Date` is a day written as its year, month and day, for a rule or a theorem
about "the same numerical day" or "the month in which": those cannot be seen in
a `Day`, which is one number. A fact is a `Day`; a file that reasons about
months of every date uses `Date.ofDay` and the lemmas below, not a date type of
its own. -/

/-- A year, month and day. Not every value is a real date: see `Date.valid`. -/
structure Date where
  /-- Year, Gregorian calendar. -/
  year : Nat
  /-- Month, 1 (January) to 12 (December). -/
  month : Nat
  /-- Day of the month, from 1. -/
  day : Nat
  deriving DecidableEq, Repr

namespace Date

/-- The `Day` a date names. -/
def toDay (d : Date) : Day := date d.year d.month d.day

/-- The year, month and day of a `Day`. -/
def ofDay (x : Day) : Date := ⟨x.ymd.1, x.ymd.2.1, x.ymd.2.2⟩

/-- The date is on the calendar: 31 April and 29 February 2025 are not. -/
def valid (d : Date) : Bool :=
  1 ≤ d.month && d.month ≤ 12 && 1 ≤ d.day && d.day ≤ daysInMonth d.year d.month

/-- `a` is on or before `b`: by year, then month, then day. -/
def le (a b : Date) : Bool :=
  a.year < b.year || (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

/-- `a` is strictly before `b`. -/
def lt (a b : Date) : Bool := !b.le a

instance : LE Date := ⟨fun a b => a.le b = true⟩
instance : LT Date := ⟨fun a b => a.lt b = true⟩
instance (a b : Date) : Decidable (a ≤ b) := inferInstanceAs (Decidable (a.le b = true))
instance (a b : Date) : Decidable (a < b) := inferInstanceAs (Decidable (a.lt b = true))

/-- The later of two dates. -/
def later (a b : Date) : Date := if a.le b then b else a

/-- The earlier of two dates. -/
def earlier (a b : Date) : Date := if a.le b then a else b

/-- Months since January of year 0: "the month in which" a date falls. -/
def monthIndex (d : Date) : Nat := d.year * 12 + (d.month - 1)

/-- The same date `k` months later, or the month's last day when that month is
shorter: `plusMonths` on year, month and day (`plusMonths_eq`). -/
def plusMonths (d : Date) (k : Nat) : Date :=
  let i := d.monthIndex + k
  ⟨i / 12, i % 12 + 1, min d.day (daysInMonth (i / 12) (i % 12 + 1))⟩

/-- The same date `k` years later; 29 February lands on 28 February in a year
without one. `plusYears` on year, month and day (`plusYears_eq_plusMonths`). -/
def plusYears (d : Date) (k : Nat) : Date :=
  ⟨d.year + k, d.month, min d.day (daysInMonth (d.year + k) d.month)⟩

/-- The same date `k` months earlier, or the month's last day when that month is
shorter: `plusMonths`, counting back. For look-back periods ("a point two years
prior to"). Before January of year 0 it stays there. -/
def minusMonths (d : Date) (k : Nat) : Date :=
  let t := d.monthIndex - k
  ⟨t / 12, t % 12 + 1, min d.day (daysInMonth (t / 12) (t % 12 + 1))⟩

/-- The same date `k` years earlier; 29 February lands on 28 February in a year
without one. -/
def minusYears (d : Date) (k : Nat) : Date :=
  ⟨d.year - k, d.month, min d.day (daysInMonth (d.year - k) d.month)⟩
/-- The next calendar day. -/
def next (d : Date) : Date :=
  if d.day < daysInMonth d.year d.month then ⟨d.year, d.month, d.day + 1⟩
  else if d.month < 12 then ⟨d.year, d.month + 1, 1⟩
  else ⟨d.year + 1, 1, 1⟩

/-- `n` calendar days later, one `next` at a time. -/
def plusDays (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => d.next.plusDays n

end Date

#guard Date.ofDay (date 2024 2 29) == ⟨2024, 2, 29⟩ && (Date.mk 2024 2 29).toDay == date 2024 2 29
#guard (Date.mk 2024 2 29).valid && !(Date.mk 2025 2 29).valid && !(Date.mk 2025 4 31).valid
#guard (Date.mk 2025 12 31).lt ⟨2026, 1, 1⟩ && !(Date.mk 2026 1 1).lt ⟨2026, 1, 1⟩
#guard (Date.mk 2026 1 31).plusMonths 1 == ⟨2026, 2, 28⟩ && (Date.mk 2024 2 29).plusYears 1 == ⟨2025, 2, 28⟩
#guard (Date.mk 2025 12 31).next == ⟨2026, 1, 1⟩ && (Date.mk 2024 2 28).plusDays 2 == ⟨2024, 3, 1⟩
#guard (Date.mk 2025 3 31).minusMonths 1 == ⟨2025, 2, 28⟩ && (Date.mk 2025 1 15).minusMonths 2 == ⟨2024, 11, 15⟩
#guard (Date.mk 2024 2 29).minusYears 2 == ⟨2022, 2, 28⟩ && (Date.mk 2024 2 29).minusYears 4 == ⟨2020, 2, 29⟩
#guard (Date.mk 2026 3 1).later ⟨2026, 2, 28⟩ == ⟨2026, 3, 1⟩ && (Date.mk 2026 3 1).earlier ⟨2026, 2, 28⟩ == ⟨2026, 2, 28⟩

/-- Every month has 28 to 31 days. -/
theorem daysInMonth_bounds (y m : Nat) : 28 ≤ daysInMonth y m ∧ daysInMonth y m ≤ 31 := by
  unfold daysInMonth; repeat' split
  all_goals omega

/-- February has 28 or 29 days. -/
theorem daysInMonth_feb (y : Nat) : 28 ≤ daysInMonth y 2 ∧ daysInMonth y 2 ≤ 29 := by
  unfold daysInMonth; cases isLeapYear y <;> simp

/-- Every month but February has the same length each year. -/
theorem daysInMonth_table (y : Nat) :
    daysInMonth y 1 = 31 ∧ daysInMonth y 3 = 31 ∧ daysInMonth y 4 = 30 ∧ daysInMonth y 5 = 31 ∧
    daysInMonth y 6 = 30 ∧ daysInMonth y 7 = 31 ∧ daysInMonth y 8 = 31 ∧ daysInMonth y 9 = 30 ∧
    daysInMonth y 10 = 31 ∧ daysInMonth y 11 = 30 ∧ daysInMonth y 12 = 31 :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- `daysInMonth` without `Bool`s, for `simp` and `omega`. -/
theorem daysInMonth_eq (y m : Nat) :
    daysInMonth y m = if m = 2 then (if y % 4 = 0 ∧ (y % 100 ≠ 0 ∨ y % 400 = 0) then 29 else 28)
      else if m = 4 ∨ m = 6 ∨ m = 9 ∨ m = 11 then 30 else 31 := by
  simp [daysInMonth, isLeapYear, or_assoc]

namespace Date

/-- `valid`, as a statement about numbers, for `omega`. -/
theorem valid_iff (d : Date) : d.valid = true ↔
    1 ≤ d.month ∧ d.month ≤ 12 ∧ 1 ≤ d.day ∧ d.day ≤ daysInMonth d.year d.month := by
  simp [valid, and_assoc]
/-- `le`, as a statement about numbers, for `omega`. -/
theorem le_iff (a b : Date) : a.le b = true ↔
    a.year < b.year ∨ a.year = b.year ∧ (a.month < b.month ∨ a.month = b.month ∧ a.day ≤ b.day) := by
  simp [le]
/-- `lt`, as a statement about numbers, for `omega`. -/
theorem lt_iff (a b : Date) : a.lt b = true ↔
    a.year < b.year ∨ a.year = b.year ∧ (a.month < b.month ∨ a.month = b.month ∧ a.day < b.day) := by
  simp only [lt, Bool.not_eq_true', ← Bool.not_eq_true, le_iff]; omega
theorem le_def (a b : Date) : a ≤ b ↔
    a.year < b.year ∨ a.year = b.year ∧ (a.month < b.month ∨ a.month = b.month ∧ a.day ≤ b.day) :=
  le_iff a b
theorem lt_def (a b : Date) : a < b ↔
    a.year < b.year ∨ a.year = b.year ∧ (a.month < b.month ∨ a.month = b.month ∧ a.day < b.day) :=
  lt_iff a b
protected theorem le_refl (a : Date) : a.le a = true := by rw [le_iff]; omega
protected theorem le_trans {a b c : Date} (h₁ : a.le b = true) (h₂ : b.le c = true) :
    a.le c = true := by
  rw [le_iff] at *; omega
theorem le_of_not_le {a b : Date} (h : a.le b = false) : b.le a = true := by
  rw [← Bool.not_eq_true, le_iff] at h; rw [le_iff]; omega
theorem eq_of_le_of_le {a b : Date} (h₁ : a.le b = true) (h₂ : b.le a = true) : a = b := by
  obtain ⟨y, m, d⟩ := a; obtain ⟨y', m', d'⟩ := b
  rw [le_iff] at *; simp only [mk.injEq] at *; omega

/-! `Day.ymd` and `date` undo each other, and keep calendar order. -/

/-- `date` as one formula in the year (counted from March), without its 400-year eras. -/
theorem date_n (y m d : Nat) :
    (date y m d).n =
      365 * (if m ≤ 2 then y - 1 else y) + (if m ≤ 2 then y - 1 else y) / 4
        - (if m ≤ 2 then y - 1 else y) / 100 + (if m ≤ 2 then y - 1 else y) / 400
        + ((153 * ((m + 9) % 12) + 2) / 5 + d - 1) := by
  simp only [date]
  generalize (if m ≤ 2 then y - 1 else y) = y'
  omega

/-- The number of 1 March of year `y`: `Day`s are counted from 1 March of year 0. -/
def marchFirst (y : Nat) : Nat := 365 * y + y / 4 - y / 100 + y / 400

/-- From one 1 March to the next: 337 days and the February between. -/
theorem marchFirst_step (y : Nat) :
    marchFirst (y + 1) = marchFirst y + 337 + daysInMonth (y + 1) 2 := by
  have h4 : (y + 1) / 4 = y / 4 + (if (y + 1) % 4 = 0 then 1 else 0) := by split <;> omega
  have h100 : (y + 1) / 100 = y / 100 + (if (y + 1) % 100 = 0 then 1 else 0) := by split <;> omega
  have h400 : (y + 1) / 400 = y / 400 + (if (y + 1) % 400 = 0 then 1 else 0) := by split <;> omega
  have a1 : (y + 1) % 400 = 0 → (y + 1) % 100 = 0 := by omega
  have a2 : (y + 1) % 100 = 0 → (y + 1) % 4 = 0 := by omega
  have b1 : y / 100 ≤ y / 4 := by omega
  rw [daysInMonth_eq]
  simp only [marchFirst, h4, h100, h400]
  generalize y / 4 = q4 at *; generalize y / 100 = q100 at *; generalize y / 400 = q400 at *
  by_cases c4 : (y + 1) % 4 = 0 <;> by_cases c100 : (y + 1) % 100 = 0 <;>
    by_cases c400 : (y + 1) % 400 = 0 <;> simp_all <;> omega

/-- A later year begins later. -/
theorem marchFirst_mono {a b : Nat} (h : a < b) : marchFirst a + 365 ≤ marchFirst b := by
  induction b with
  | zero => omega
  | succ b ih =>
    have := marchFirst_step b
    have := daysInMonth_bounds (b + 1) 2
    rcases Nat.lt_or_ge a b with h' | h'
    · have := ih h'; omega
    · have : a = b := by omega
      subst this; omega

/-- Every day falls in one year counted from March. -/
theorem exists_marchYear (n : Nat) : ∃ y, marchFirst y ≤ n ∧ n < marchFirst (y + 1) := by
  induction n with
  | zero => exact ⟨0, by decide⟩
  | succ n ih =>
    obtain ⟨y, h₁, h₂⟩ := ih
    rcases Nat.lt_or_ge (n + 1) (marchFirst (y + 1)) with h | h
    · exact ⟨y, by omega, h⟩
    · have := marchFirst_mono (show y + 1 < y + 1 + 1 by omega)
      exact ⟨y + 1, h, by omega⟩

/-- `Day.ymd`'s formula for the year of a 400-year era. -/
def yearOfEra (r : Nat) : Nat := (r - r / 1460 + r / 36524 - r / 146096) / 365

/-- A later day of an era is never in an earlier year. -/
theorem yearOfEra_mono {r s : Nat} (h : r ≤ s) (hs : s < 146097) : yearOfEra r ≤ yearOfEra s := by
  induction s with
  | zero => have : r = 0 := by omega
            subst this; exact Nat.le_refl _
  | succ s ih =>
    rcases Nat.lt_or_ge s r with h' | h'
    · have : r = s + 1 := by omega
      subst this; exact Nat.le_refl _
    · refine Nat.le_trans (ih h' (by omega)) (Nat.div_le_div_right ?_)
      omega

/-- The formula is right on the first and last day of each year of an era. -/
theorem yearOfEra_ends : ∀ y < 400, yearOfEra (marchFirst y) = y ∧
    yearOfEra (marchFirst (y + 1) - 1) = y := by decide +kernel

/-- `yearOfEra` finds the year a day falls in. -/
theorem yearOfEra_spec (r : Nat) (h : r < 146097) :
    yearOfEra r < 400 ∧ marchFirst (yearOfEra r) ≤ r ∧ r < marchFirst (yearOfEra r + 1) := by
  obtain ⟨y, h₁, h₂⟩ := exists_marchYear r
  have hy : y < 400 := by
    rcases Nat.lt_or_ge y 400 with h' | h'
    · exact h'
    · have h400 : marchFirst 400 = 146097 := by decide
      rcases Nat.lt_or_eq_of_le h' with h'' | h''
      · have := marchFirst_mono h''; omega
      · subst h''; omega
  obtain ⟨e₁, e₂⟩ := yearOfEra_ends y hy
  have hle : marchFirst (y + 1) ≤ 146097 := by
    rcases Nat.lt_or_eq_of_le (show y + 1 ≤ 400 by omega) with h' | h'
    · have := marchFirst_mono h'
      have h400 : marchFirst 400 = 146097 := by decide
      omega
    · rw [h']; decide
  have m₁ := yearOfEra_mono h₁ h
  have m₂ := yearOfEra_mono (show r ≤ marchFirst (y + 1) - 1 by omega) (by omega)
  have : yearOfEra r = y := by omega
  rw [this]; exact ⟨hy, h₁, h₂⟩

/-- Each 400-year era has 146,097 days. -/
theorem marchFirst_era (e y : Nat) : marchFirst (y + e * 400) = e * 146097 + marchFirst y := by
  simp only [marchFirst]; omega

/-- What `Day.ymd` computes, for every day: the year (counted from March) and the
day of that year, split into months. -/
theorem ymd_spec (x : Day) : ∃ y doy, x.n = marchFirst y + doy ∧ doy < 337 + daysInMonth (y + 1) 2 ∧
    x.ymd = (if (5 * doy + 2) / 153 < 10 then y else y + 1,
      if (5 * doy + 2) / 153 < 10 then (5 * doy + 2) / 153 + 3 else (5 * doy + 2) / 153 - 9,
      doy - (153 * ((5 * doy + 2) / 153) + 2) / 5 + 1) := by
  obtain ⟨n⟩ := x
  have hr : n - n / 146097 * 146097 < 146097 := by omega
  have hx : n = n / 146097 * 146097 + (n - n / 146097 * 146097) := by omega
  obtain ⟨h1, h2, h3⟩ := yearOfEra_spec _ hr
  simp only [Day.ymd]
  rw [show (n - n / 146097 * 146097 - (n - n / 146097 * 146097) / 1460 + (n - n / 146097 * 146097) / 36524
      - (n - n / 146097 * 146097) / 146096) / 365 = yearOfEra (n - n / 146097 * 146097) from rfl]
  generalize n - n / 146097 * 146097 = r at *
  generalize n / 146097 = e at *
  generalize yearOfEra r = y at *
  subst hx
  have hs := marchFirst_step (y + e * 400)
  have e1 := marchFirst_era e y
  have e2 := marchFirst_era e (y + 1)
  rw [show y + 1 + e * 400 = y + e * 400 + 1 by omega] at e2
  have hd : 365 * y + y / 4 - y / 100 = marchFirst y := by
    have : y / 400 = 0 := by omega
    simp only [marchFirst, this]; omega
  have hf := daysInMonth_feb (y + e * 400 + 1)
  refine ⟨y + e * 400, r - marchFirst y, by omega, by omega, ?_⟩
  rw [hd]
  have hdoy : r - marchFirst y < 366 := by omega
  generalize r - marchFirst y = doy at *
  by_cases c : (5 * doy + 2) / 153 < 10
  · have : ¬ (5 * doy + 2) / 153 + 3 ≤ 2 := by omega
    simp [c, this]
  · have : (5 * doy + 2) / 153 - 9 ≤ 2 := by omega
    simp [c, this]

/-- `Day` numbers begin on 1 March of year 0, so a `Date` before that has none. -/
def numbered (d : Date) : Prop := 1 ≤ d.year ∨ 3 ≤ d.month

/-- The number of a date's `Day`: 1 March of its year (counted from March), and the days since. -/
theorem toDay_n (d : Date) : d.toDay.n =
    marchFirst (if d.month ≤ 2 then d.year - 1 else d.year)
      + ((153 * ((d.month + 9) % 12) + 2) / 5 + d.day - 1) := date_n _ _ _

/-- A `Day`'s year, month and day are a real date, and lead back to the `Day`. -/
theorem ofDay_spec (x : Day) :
    (ofDay x).valid = true ∧ (ofDay x).numbered ∧ (ofDay x).toDay = x := by
  obtain ⟨y, doy, h1, h2, h3⟩ := ymd_spec x
  have hb := daysInMonth_feb (y + 1)
  have hof : ofDay x = ⟨x.ymd.1, x.ymd.2.1, x.ymd.2.2⟩ := rfl
  have key : ∀ d : Date, ofDay x = d → (d.valid = true ∧ d.numbered ∧ d.toDay.n = x.n) →
      (ofDay x).valid = true ∧ (ofDay x).numbered ∧ (ofDay x).toDay = x := by
    rintro d hd ⟨a, b, c⟩
    rw [hd]; exact ⟨a, b, congrArg LawCore.Day.mk c⟩
  have hm : (5 * doy + 2) / 153 = 0 ∨ (5 * doy + 2) / 153 = 1 ∨ (5 * doy + 2) / 153 = 2 ∨
      (5 * doy + 2) / 153 = 3 ∨ (5 * doy + 2) / 153 = 4 ∨ (5 * doy + 2) / 153 = 5 ∨
      (5 * doy + 2) / 153 = 6 ∨ (5 * doy + 2) / 153 = 7 ∨ (5 * doy + 2) / 153 = 8 ∨
      (5 * doy + 2) / 153 = 9 ∨ (5 * doy + 2) / 153 = 10 ∨ (5 * doy + 2) / 153 = 11 := by omega
  rw [h3] at hof
  refine key _ hof ?_
  have t := daysInMonth_table y
  have t' := daysInMonth_table (y + 1)
  rw [valid_iff, toDay_n, h1]
  rcases hm with h | h | h | h | h | h | h | h | h | h | h | h <;> rw [h] <;>
    simp only [numbered, Nat.reduceLT, Nat.reduceAdd, Nat.reduceSub, Nat.reduceMul, Nat.reduceDiv,
      Nat.reduceMod, Nat.reduceLeDiff, ite_true, ite_false, Nat.add_sub_cancel, true_and, or_true, or_false] <;>
    omega

/-- A month from 1 to 12, one at a time. -/
theorem month_cases {m : Nat} (h₁ : 1 ≤ m) (h₂ : m ≤ 12) : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨
    m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by omega

/-- A real date falls before the next 1 March. -/
theorem toDay_lt_marchFirst {d : Date} (h : d.valid = true) (hn : d.numbered) :
    d.toDay.n < marchFirst ((if d.month ≤ 2 then d.year - 1 else d.year) + 1) := by
  obtain ⟨y, m, d⟩ := d
  rw [valid_iff] at h
  rw [toDay_n, marchFirst_step]
  simp only [numbered] at *
  obtain ⟨h1, h2, h3, h4⟩ := h
  have t := daysInMonth_table y
  have f := daysInMonth_feb (y + 1)
  have f' := daysInMonth_feb y
  rcases month_cases h1 h2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [Nat.reduceAdd, Nat.reduceMul, Nat.reduceDiv, Nat.reduceMod,
      Nat.reduceLeDiff, ite_true, ite_false, or_true, or_false] at * <;>
    first | omega | (rw [show y - 1 + 1 = y by omega]; omega)

/-- Dates in calendar order have their `Day`s in order. -/
theorem toDay_lt {a b : Date} (ha : a.valid = true) (hb : b.valid = true) (na : a.numbered)
    (h : a.lt b = true) : a.toDay < b.toDay := by
  have hend := toDay_lt_marchFirst ha na
  show a.toDay.n < b.toDay.n
  obtain ⟨y, m, d⟩ := a
  obtain ⟨y', m', d'⟩ := b
  rw [valid_iff] at ha hb
  rw [lt_iff] at h
  rw [toDay_n (Date.mk y' m' d')]
  simp only [numbered] at *
  have e₁ : m ≤ 2 ∧ (if m ≤ 2 then y - 1 else y) = y - 1 ∨
      3 ≤ m ∧ (if m ≤ 2 then y - 1 else y) = y := by split <;> omega
  have e₂ : m' ≤ 2 ∧ (if m' ≤ 2 then y' - 1 else y') = y' - 1 ∨
      3 ≤ m' ∧ (if m' ≤ 2 then y' - 1 else y') = y' := by split <;> omega
  have e₃ := toDay_n ⟨y, m, d⟩
  simp only at e₃
  generalize (if m ≤ 2 then y - 1 else y) = Y at *
  generalize (if m' ≤ 2 then y' - 1 else y') = Y' at *
  rcases Nat.lt_or_ge Y Y' with hy | hy
  · rcases Nat.lt_or_eq_of_le (show Y + 1 ≤ Y' from hy) with h' | h'
    · have := marchFirst_mono h'; omega
    · subst h'; omega
  · have he : Y = Y' := by omega
    subst he
    have hmp : (m + 9) % 12 < (m' + 9) % 12 ∨ m = m' ∧ d < d' := by omega
    rcases hmp with hmp | ⟨rfl, hd⟩
    · have t := daysInMonth_table y
      have f := daysInMonth_feb y
      obtain ⟨h1, h2, h3, h4⟩ := ha
      rcases month_cases h1 h2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
        omega
    · omega

/-- The order of dates is the order of their `Day`s. -/
theorem toDay_le_iff {a b : Date} (ha : a.valid = true) (hb : b.valid = true) (na : a.numbered)
    (nb : b.numbered) : a.toDay ≤ b.toDay ↔ a.le b = true := by
  constructor
  · intro h
    cases hc : a.le b with
    | true => rfl
    | false =>
      have := toDay_lt hb ha nb (by simp [lt, hc])
      exact absurd h (Nat.not_le.mpr this)
  · intro h
    cases hc : b.le a with
    | true => rw [eq_of_le_of_le h hc]; exact Nat.le_refl _
    | false => exact Nat.le_of_lt (toDay_lt ha hb na (by simp [lt, hc]))

/-- The order of `Day`s is the order of their years, months and days. -/
theorem ofDay_le_ofDay (a b : Day) : (ofDay a).le (ofDay b) = decide (a ≤ b) := by
  obtain ⟨va, na, ea⟩ := ofDay_spec a
  obtain ⟨vb, nb, eb⟩ := ofDay_spec b
  have := toDay_le_iff va vb na nb
  rw [ea, eb] at this
  rw [Bool.eq_iff_iff, decide_eq_true_eq]; exact this.symm

/-- A real date leads to its `Day` and back. -/
theorem ofDay_toDay {d : Date} (h : d.valid = true) (hn : d.numbered) : ofDay d.toDay = d := by
  obtain ⟨v, n, e⟩ := ofDay_spec d.toDay
  have h1 := (toDay_le_iff v h n hn).mp (by rw [e]; exact Nat.le_refl _)
  have h2 := (toDay_le_iff h v hn n).mp (by rw [e]; exact Nat.le_refl _)
  exact eq_of_le_of_le h1 h2

/-- Adding months always lands on a real date. -/
theorem plusMonths_valid {d : Date} (k : Nat) (h : 1 ≤ d.day) : (d.plusMonths k).valid = true := by
  have hb := daysInMonth_bounds ((d.monthIndex + k) / 12) ((d.monthIndex + k) % 12 + 1)
  rw [valid_iff]; simp only [plusMonths]; omega

/-- A later start, or more months, never gives an earlier end. -/
theorem plusMonths_mono {a b : Date} {j k : Nat} (ha : 1 ≤ a.month ∧ a.month ≤ 12)
    (hb : 1 ≤ b.month ∧ b.month ≤ 12) (hjk : j ≤ k) (h : a.le b = true) :
    (a.plusMonths j).le (b.plusMonths k) = true := by
  rw [le_iff] at *
  simp only [plusMonths, monthIndex]
  rcases Nat.lt_or_eq_of_le (show a.year * 12 + (a.month - 1) + j ≤ b.year * 12 + (b.month - 1) + k by
    omega) with h' | h'
  · omega
  · rw [h']; omega

/-- A year is twelve months. -/
theorem plusYears_eq_plusMonths {d : Date} (k : Nat) (h : 1 ≤ d.month ∧ d.month ≤ 12) :
    d.plusYears k = d.plusMonths (12 * k) := by
  have h1 : (d.monthIndex + 12 * k) / 12 = d.year + k := by simp only [monthIndex]; omega
  have h2 : (d.monthIndex + 12 * k) % 12 + 1 = d.month := by simp only [monthIndex]; omega
  simp only [plusYears, plusMonths, h1, h2]

/-- A later start, or more years, never gives an earlier anniversary. -/
theorem plusYears_mono {a b : Date} {j k : Nat} (hjk : j ≤ k) (h : a.le b = true) :
    (a.plusYears j).le (b.plusYears k) = true := by
  obtain ⟨y, m, d⟩ := a
  obtain ⟨y', m', d'⟩ := b
  rw [le_iff] at *
  simp only [plusYears] at *
  rcases Nat.lt_or_ge (y + j) (y' + k) with h' | h'
  · omega
  · have : y = y' := by omega
    have : j = k := by omega
    subst_vars
    rcases h with h | ⟨-, h | ⟨rfl, h⟩⟩
    · omega
    · omega
    · right; refine ⟨rfl, Or.inr ⟨rfl, ?_⟩⟩; omega

/-- The day after a real date is a real date. -/
theorem next_valid {d : Date} (h : d.valid = true) : d.next.valid = true := by
  have hb1 := daysInMonth_bounds d.year (d.month + 1)
  have hb2 := daysInMonth_bounds (d.year + 1) 1
  rw [valid_iff] at *
  simp only [next]
  split
  · simp only; omega
  · split <;> simp only <;> omega

/-- The day after a date with a `Day` has one. -/
theorem next_numbered {d : Date} (h : d.numbered) : d.next.numbered := by
  simp only [numbered, next] at *
  split
  · simpa using h
  · split <;> simp only <;> omega

/-- The day after a date is the next `Day`, across month ends, year ends and leap days. -/
theorem toDay_next {d : Date} (h : d.valid = true) (hn : d.numbered) :
    d.next.toDay = d.toDay.plus 1 := by
  apply congrArg LawCore.Day.mk (a₁ := d.next.toDay.n)
  obtain ⟨y, m, d⟩ := d
  rw [valid_iff] at h
  obtain ⟨h1, h2, h3, h4⟩ := h
  have t := daysInMonth_table y
  have s := marchFirst_step (y - 1)
  simp only [numbered] at *
  show (Date.next _).toDay.n = (Date.toDay _).n + 1
  rw [toDay_n, toDay_n]
  simp only [next]
  split
  · simp only; omega
  · have hd : d = daysInMonth y m := by omega
    subst hd
    rcases month_cases h1 h2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp only [Nat.reduceLT, Nat.reduceAdd, Nat.reduceMul, Nat.reduceDiv, Nat.reduceMod,
        Nat.reduceLeDiff, ite_true, ite_false, Nat.add_sub_cancel, or_true, or_false] at * <;>
      first | omega | (rw [show y - 1 + 1 = y by omega] at s; omega)

/-- Counting days on the calendar is counting `Day`s. -/
theorem plusDays_spec {d : Date} (h : d.valid = true) (hn : d.numbered) (k : Nat) :
    (d.plusDays k).valid = true ∧ (d.plusDays k).numbered ∧ (d.plusDays k).toDay = d.toDay.plus k := by
  induction k generalizing d with
  | zero => exact ⟨h, hn, by simp [plusDays, LawCore.Day.plus]⟩
  | succ k ih =>
    obtain ⟨a, b, c⟩ := ih (next_valid h) (next_numbered hn)
    refine ⟨a, b, ?_⟩
    rw [plusDays, c, toDay_next h hn]
    simp only [LawCore.Day.plus, LawCore.Day.mk.injEq]; omega
end Date

/-- `plusMonths` is `Date.plusMonths` on the day's year, month and day. -/
theorem plusMonths_eq (x : Day) (k : Nat) : plusMonths x k = ((Date.ofDay x).plusMonths k).toDay := rfl

/-- A later start, or more months, never gives an earlier end. -/
theorem plusMonths_mono {a b : Day} {j k : Nat} (hjk : j ≤ k) (h : a ≤ b) :
    plusMonths a j ≤ plusMonths b k := by
  obtain ⟨va, na, -⟩ := Date.ofDay_spec a
  obtain ⟨vb, nb, -⟩ := Date.ofDay_spec b
  have ma := (Date.valid_iff _).mp va
  have mb := (Date.valid_iff _).mp vb
  have hn : ∀ (d : Date) (k), d.numbered → 1 ≤ d.month → (d.plusMonths k).numbered := by
    intro d k h hm
    simp only [Date.numbered, Date.plusMonths, Date.monthIndex] at *; omega
  rw [plusMonths_eq, plusMonths_eq, Date.toDay_le_iff (Date.plusMonths_valid _ ma.2.2.1)
    (Date.plusMonths_valid _ mb.2.2.1) (hn _ _ na ma.1) (hn _ _ nb mb.1)]
  exact Date.plusMonths_mono ⟨ma.1, ma.2.1⟩ ⟨mb.1, mb.2.1⟩ hjk
    (by rw [Date.ofDay_le_ofDay]; exact decide_eq_true h)

/-- No months later is the same day. -/
theorem plusMonths_zero (x : Day) : plusMonths x 0 = x := by
  obtain ⟨v, -, e⟩ := Date.ofDay_spec x
  rw [plusMonths_eq]
  have : (Date.ofDay x).plusMonths 0 = Date.ofDay x := by
    rw [Date.valid_iff] at v
    generalize Date.ofDay x = d at *
    obtain ⟨y, m, d⟩ := d
    simp only at v
    have h1 : (y * 12 + (m - 1)) / 12 = y := by omega
    have h2 : (y * 12 + (m - 1)) % 12 + 1 = m := by omega
    simp only [Date.plusMonths, Date.monthIndex, Nat.add_zero, h1, h2, Date.mk.injEq, true_and]
    omega
  rw [this, e]

/-- Adding months never moves a day back. -/
theorem le_plusMonths (x : Day) (k : Nat) : x ≤ plusMonths x k := by
  have := plusMonths_mono (Nat.zero_le k) (Nat.le_refl x.n : x ≤ x)
  rwa [plusMonths_zero] at this

/-- A later start, or more years, never gives an earlier anniversary. -/
theorem plusYears_mono {a b : Day} {j k : Nat} (hjk : j ≤ k) (h : a ≤ b) :
    plusYears a j ≤ plusYears b k := plusMonths_mono (Nat.mul_le_mul_left 12 hjk) h

/-- Adding years never moves a day back. -/
theorem le_plusYears (x : Day) (k : Nat) : x ≤ plusYears x k := le_plusMonths x _

/-- Of two Februaries a year apart at most one has 29 days. -/
theorem daysInMonth_feb_feb (y : Nat) : daysInMonth y 2 + daysInMonth (y + 1) 2 ≤ 57 := by
  rw [daysInMonth_eq, daysInMonth_eq]; simp only [ite_true]; split <;> split <;> omega

namespace Date
theorem minusYears_eq_minusMonths {d : Date} (k : Nat) (h : 1 ≤ d.month ∧ d.month ≤ 12)
    (hk : k ≤ d.year) : d.minusYears k = d.minusMonths (12 * k) := by
  have h1 : (d.year * 12 + (d.month - 1) - 12 * k) / 12 = d.year - k := by omega
  have h2 : (d.year * 12 + (d.month - 1) - 12 * k) % 12 + 1 = d.month := by omega
  simp only [minusYears, minusMonths, monthIndex, h1, h2]

/-- From a later date, and fewer years back, is no earlier. -/
theorem minusYears_mono {a b : Date} {j k : Nat} (hjk : j ≤ k) (hj : k ≤ a.year)
    (h : a.le b = true) : (a.minusYears k).le (b.minusYears j) = true := by
  rw [le_iff] at *
  simp only [minusYears]
  rcases Nat.lt_or_eq_of_le hjk with hlt | rfl
  · omega
  · rcases h with h | ⟨hy, h | ⟨hm, h⟩⟩
    · omega
    · omega
    · rw [hy, hm]; omega
end Date

/-- A later date, or fewer months back, is no earlier (while the count stays on
the calendar, `hk`). -/
theorem Date.minusMonths_mono {a b : Date} {j k : Nat} (hjk : j ≤ k)
    (ha : 1 ≤ a.month ∧ a.month ≤ 12) (hb : 1 ≤ b.month ∧ b.month ≤ 12)
    (hk : k ≤ a.monthIndex) (h : a.le b = true) :
    (a.minusMonths k).le (b.minusMonths j) = true := by
  rw [le_iff] at *
  simp only [minusMonths, monthIndex] at *
  have hi : a.year * 12 + (a.month - 1) - k ≤ b.year * 12 + (b.month - 1) - j := by omega
  rcases Nat.lt_or_eq_of_le hi with hlt | heq
  · omega
  · rw [heq]
    have hd : a.day ≤ b.day := by omega
    omega

theorem Date.minusMonths_valid {d : Date} (k : Nat) (h : 1 ≤ d.day) :
    (d.minusMonths k).valid = true := by
  have := daysInMonth_bounds ((d.monthIndex - k) / 12) ((d.monthIndex - k) % 12 + 1)
  rw [valid_iff]; simp only [minusMonths]; omega

/-- The same date `k` months earlier, or the month's last day when that month is
shorter: the count Gov't Code § 311.014(c) makes, run backward. A count that
would pass the year 1 gives the first `Day` there is. -/
def minusMonths (d : Day) (k : Nat) : Day :=
  let e := (Date.ofDay d).minusMonths k
  if 1 ≤ e.year then e.toDay else ⟨0⟩

/-- `k` years earlier: 12 months each. -/
def minusYears (d : Day) (k : Nat) : Day := minusMonths d (12 * k)

#guard minusMonths (date 2025 8 31) 18 == date 2024 2 29 && minusMonths (date 2026 1 15) 1 == date 2025 12 15
#guard minusYears (date 2024 2 29) 2 == date 2022 2 28 && minusYears (date 2026 6 1) 10 == date 2016 6 1

/-- A later day, or fewer months back, is no earlier. -/
theorem minusMonths_mono {a b : Day} {j k : Nat} (hjk : j ≤ k) (h : a ≤ b) :
    minusMonths a k ≤ minusMonths b j := by
  have hd := decide_eq_true h
  rw [← Date.ofDay_le_ofDay] at hd
  have va := (Date.valid_iff _).1 (Date.ofDay_spec a).1
  have vb := (Date.valid_iff _).1 (Date.ofDay_spec b).1
  simp only [minusMonths]
  split
  · rename_i ha
    have hk : k ≤ (Date.ofDay a).monthIndex := by simp only [Date.minusMonths] at ha; omega
    have hm := Date.minusMonths_mono hjk ⟨va.1, va.2.1⟩ ⟨vb.1, vb.2.1⟩ hk hd
    have hy := (Date.le_iff _ _).1 hm
    have hb : 1 ≤ ((Date.ofDay b).minusMonths j).year := by omega
    rw [ite_eq_left hb]
    exact (Date.toDay_le_iff (Date.minusMonths_valid k va.2.2.1)
      (Date.minusMonths_valid j vb.2.2.1) (Or.inl ha) (Or.inl hb)).2 hm
  · exact Nat.zero_le _

theorem minusYears_mono {a b : Day} {j k : Nat} (hjk : j ≤ k) (h : a ≤ b) :
    minusYears a k ≤ minusYears b j := minusMonths_mono (Nat.mul_le_mul_left 12 hjk) h

/-- Counting back never lands later. -/
theorem minusMonths_le (x : Day) (k : Nat) : minusMonths x k ≤ x := by
  have v := (Date.valid_iff _).1 (Date.ofDay_spec x).1
  refine Nat.le_trans (minusMonths_mono (Nat.zero_le k) (Nat.le_refl x.n : x ≤ x)) ?_
  have h1 : ((Date.ofDay x).year * 12 + ((Date.ofDay x).month - 1)) / 12 = (Date.ofDay x).year := by
    omega
  have h2 : ((Date.ofDay x).year * 12 + ((Date.ofDay x).month - 1)) % 12 + 1
      = (Date.ofDay x).month := by omega
  have : (Date.ofDay x).minusMonths 0 = Date.ofDay x := by
    simp only [Date.minusMonths, Date.monthIndex, Nat.sub_zero, h1, h2, Nat.min_eq_left v.2.2.2]
  simp only [minusMonths, this]
  split
  · exact Nat.le_of_eq (congrArg (fun d : Day => d.n) (Date.ofDay_spec x).2.2)
  · exact Nat.zero_le _

/-- **How long months last**, from any day: one month 28 to 31 days, two 59 to 62,
six 181 to 184, a year 365 or 366, two years 730 or 731. -/
theorem plusMonths_bounds (x : Day) :
    (x.plus 28 ≤ plusMonths x 1 ∧ plusMonths x 1 ≤ x.plus 31) ∧
    (x.plus 59 ≤ plusMonths x 2 ∧ plusMonths x 2 ≤ x.plus 62) ∧
    (x.plus 181 ≤ plusMonths x 6 ∧ plusMonths x 6 ≤ x.plus 184) ∧
    (x.plus 365 ≤ plusMonths x 12 ∧ plusMonths x 12 ≤ x.plus 366) ∧
    (x.plus 730 ≤ plusMonths x 24 ∧ plusMonths x 24 ≤ x.plus 731) := by
  obtain ⟨v, nn, e⟩ := Date.ofDay_spec x
  simp only [LawCore.Day.le_def, LawCore.Day.plus, plusMonths_eq]
  rw [show x.n = (Date.ofDay x).toDay.n by rw [e]]
  generalize Date.ofDay x = d at *
  clear e
  obtain ⟨y, m, d⟩ := d
  obtain ⟨h1, h2, h3, h4⟩ := (Date.valid_iff _).mp v
  have hd : ∀ k, (y * 12 + (m - 1) + k) / 12 = y + (m - 1 + k) / 12 := by omega
  have hm : ∀ k, (y * 12 + (m - 1) + k) % 12 = (m - 1 + k) % 12 := by omega
  simp only [Date.toDay_n, Date.plusMonths, Date.monthIndex, hd, hm, Date.numbered] at *
  clear v hd hm
  have t0 := daysInMonth_table y
  have t1 := daysInMonth_table (y + 1)
  have t2 := daysInMonth_table (y + 2)
  have f0 := daysInMonth_feb y
  have f1 := daysInMonth_feb (y + 1)
  have f2 := daysInMonth_feb (y + 2)
  have g0 := daysInMonth_feb_feb y
  have g1 := daysInMonth_feb_feb (y + 1)
  have s0 : 1 ≤ y → Date.marchFirst y = Date.marchFirst (y - 1) + 337 + daysInMonth y 2 := fun h => by
    have := Date.marchFirst_step (y - 1)
    rwa [Nat.sub_add_cancel h] at this
  have s1 := Date.marchFirst_step y
  have s2 := Date.marchFirst_step (y + 1)
  rcases Date.month_cases h1 h2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [Nat.reduceAdd, Nat.reduceSub, Nat.reduceMul, Nat.reduceDiv, Nat.reduceMod, Nat.add_zero,
      Nat.reduceLeDiff, ite_true, ite_false, Nat.add_sub_cancel, or_true, or_false, Nat.add_assoc,
      show y + 2 - 1 = y + 1 from rfl] at * <;>
    omega

/-! ### Versions of a text

The law changes, and a rules file with dated rules has one constructor per
version of the text and the day each took effect. -/

/-- The member of `versions` in force on day `d`: the one that took effect
latest among those in effect on or before `d`, and `none` before all of them.
The order of `versions` does not matter. -/
def inForceOn {α : Type} (since : α → Day) (versions : List α) (d : Day) : Option α :=
  versions.foldl (fun best v =>
    if since v ≤ d then
      match best with
      | some b => if since b ≤ since v then some v else best
      | none => some v
    else best) none

/-- Offense grades, lowest first. Penal Code §§ 12.03–12.04. -/
inductive Grade where
  | classC | classB | classA | stateJail | third | second | first | capital
  deriving DecidableEq, Repr

/-- Position in the order of seriousness. -/
def Grade.rank : Grade → Nat
  | .classC => 0 | .classB => 1 | .classA => 2 | .stateJail => 3
  | .third => 4 | .second => 5 | .first => 6 | .capital => 7

instance : LE Grade := ⟨fun a b => a.rank ≤ b.rank⟩
instance (a b : Grade) : Decidable (a ≤ b) := inferInstanceAs (Decidable (a.rank ≤ b.rank))

def Grade.isFelony (g : Grade) : Bool := 3 ≤ g.rank
def Grade.isMisdemeanor (g : Grade) : Bool := g.rank < 3

/-- "The next higher category of offense", the words the Penal Code uses when
a fact shown at trial increases a grade. A first degree felony stays one: no
such provision reaches a capital felony. -/
def Grade.next : Grade → Grade
  | .classC => .classB | .classB => .classA | .classA => .stateJail
  | .stateJail => .third | .third => .second | .second => .first
  | .first => .first | .capital => .capital

/-- The next higher category is never lower. -/
theorem Grade.le_next (g : Grade) : g ≤ g.next := by
  cases g <;> decide

/-- Highest fine for an individual, in dollars. §§ 12.21(1), 12.22(1), 12.23,
12.32(b)–12.35(b). § 12.31 sets no fine for a capital felony. -/
def maxFine : Grade → Nat
  | .classC => 500 | .classB => 2_000 | .classA => 4_000
  | .stateJail | .third | .second | .first => 10_000
  | .capital => 0

/-- A term of confinement. -/
inductive Term where
  | none
  | days (n : Nat)
  | years (n : Nat)
  | life
  deriving DecidableEq, Repr

/-- Longest confinement. §§ 12.21(2), 12.22(2), 12.23, 12.31–12.35(a).
Not modelled: death and life without parole under § 12.31, and § 12.35(c),
which punishes some state jail felonies as third degree. -/
def maxConfinement : Grade → Term
  | .classC => .none | .classB => .days 180 | .classA => .years 1
  | .stateJail => .years 2 | .third => .years 10 | .second => .years 20
  | .first => .life | .capital => .life

/-- Shortest confinement for a felony. §§ 12.32(a)–12.35(a). Misdemeanors have no minimum. -/
def minConfinement : Grade → Term
  | .classC | .classB | .classA => .none
  | .stateJail => .days 180 | .third => .years 2 | .second => .years 2
  | .first => .years 5 | .capital => .life

/-- Below a capital felony, a higher grade never carries a lower maximum fine. -/
theorem maxFine_monotone (a b : Grade) (h : a ≤ b) (hb : b ≠ .capital) : maxFine a ≤ maxFine b := by
  have h' : a.rank ≤ b.rank := h
  cases a <;> cases b <;> simp [Grade.rank] at h' <;> simp [maxFine] at * 

/-- Class C is the only grade with no confinement. § 12.23. -/
theorem only_class_C_has_no_confinement (g : Grade) :
    maxConfinement g = .none ↔ g = .classC := by
  cases g <;> simp [maxConfinement]

/-! ## Terms many offenses turn on -/

/-- Culpable mental states, "from highest to lowest". Penal Code § 6.02(d). -/
inductive Culpability where
  | intentional | knowing | reckless | criminalNegligence
  deriving DecidableEq, Repr

def Culpability.rank : Culpability → Nat
  | .intentional => 3 | .knowing => 2 | .reckless => 1 | .criminalNegligence => 0

/-- § 6.02(e): "Proof of a higher degree of culpability than that charged
constitutes proof of the culpability charged." `m.proves c`: a finding of `m`
proves a charge that asks for `c`. -/
def Culpability.proves (m c : Culpability) : Bool := c.rank ≤ m.rank

/-- "Intentionally, knowingly, or recklessly": at least reckless. -/
example : Culpability.knowing.proves .reckless = true ∧
    Culpability.criminalNegligence.proves .reckless = false := by decide

/-- "Elderly individual": "a person 65 years of age or older". Penal Code
§ 22.04(c)(2), which §§ 31.01(10), 32.53 and others adopt. Age is in completed
years. -/
def isElderly (age : Nat) : Bool := 65 ≤ age

/-- Is every cited section in the corpus? Use with `#guard` in a rules file. -/
def citesExist (cites : List (Code × String)) : Bool :=
  cites.all fun (c, l) => (corpus c).any fun ch => ch.sections.any fun s => s.label == l


/-! ## Questions only case law can settle

Some questions the statute's words leave open: which of two grades governs,
whether two enhancements stack, what "reasonable" means. Texas courts have
answered many of them, but case law is not in this project yet (see
`docs/CASELAW.md`).

Such a question is written down, not decided. A rules file names it as an
`OpenQuestion` and states, inside `namespace CaseLaw`, that it is `Settled` the
way the file's definitions assume. That statement is proved by `sorry`, on
purpose and only there: `tools/check_rules.py` rejects `sorry` anywhere else,
and no other theorem may use one of these.

`Settled` is opaque, so nothing can prove it by accident, and nothing proved
here depends on it. When case law comes in, each stub is replaced by a citation
and either kept as the reading the courts adopted or rewritten. -/

/-- A question of interpretation the text does not settle: the sections it
is about, the question in plain words, and the answer the file's definitions
assume. `lean-law-core`'s `OpenQuestion`, over Texas citations. -/
abbrev OpenQuestion := LawCore.OpenQuestion (Code × String)

-- `Settled q`: Texas courts have answered `q` the way `q.assumed` says.
-- Opaque (`LawCore.Settled`): it can only be proved by citing case law.
export LawCore (Settled)

/-! ### Answers from Texas courts

When a Texas court has answered an open question, its stub
`theorem q_settled : Settled q := sorry` is replaced by a record of the answer,
`def q_ruling : Ruling q := { ... }`, and the file's definitions follow the
court: if the court read the text differently from `q.assumed`, the definitions
are rewritten and `q.assumed` restated to say what they now do.

The kernel cannot check a court. What is checked: `tools/check_rulings.py`
confirms that `words` occurs word for word in opinion `opinion` of the
CourtListener Texas slice (`data/raw/caselaw/candidates/opinions/<opinion>.txt`), and
a second reader confirmed that the passage decides the question rather than
mentioning it. See `docs/CASELAW.md`. -/

/-- Which court gave the answer. -/
inductive Court where
  /-- The Supreme Court of Texas (civil) or the Court of Criminal Appeals
  (criminal): binding statewide. -/
  | highest
  /-- A court of appeals, in a published opinion: binding in its district only,
  and other districts may disagree. -/
  | appeals
  deriving DecidableEq, Repr

/-- A Texas court's answer to the question `q`. -/
structure Ruling (q : OpenQuestion) where
  /-- Case name and citation, as a lawyer would cite it. -/
  citation : String
  /-- The CourtListener opinion id. -/
  opinion : Nat
  court : Court
  /-- The court's own words that answer the question, copied exactly. -/
  words : String
  /-- The answer, in plain words. -/
  holding : String
  /-- Whether the definitions were rewritten to follow the court (they did not
  match `q.assumed` as first written). -/
  changed : Bool
  /-- Amendments to the sections since the opinion, and why the answer still
  applies to the current text. -/
  currency : String

/-- **An opinion of the Attorney General of Texas** that answers an open
question. Courts treat these as persuasive, never binding (*City of Houston v.
Clark*, 197 S.W.3d 314, 324 (Tex. 2006)), so the question keeps its `Settled`
stub and the definitions are not rewritten to follow it: the record says what
the executive branch reads the text to mean, and whether that is the reading
assumed (`agrees`). Written as `def q_ag : AgOpinion q where ...`.
`tools/check_rulings.py` checks `words` against the opinion's text
(`data/raw/ag-opinions/candidates/opinions/<opinion>.txt`). -/
structure AgOpinion (q : OpenQuestion) where
  /-- As a lawyer would cite it: "Tex. Att'y Gen. Op. No. KP-0429 (2023)". -/
  citation : String
  /-- The CourtListener opinion id. -/
  opinion : Nat
  /-- The Attorney General's own words that answer the question, copied exactly. -/
  words : String
  /-- The answer, in plain words. -/
  holding : String
  /-- Whether the answer is `q.assumed`. -/
  agrees : Bool
  /-- Amendments to the sections since the opinion, any court decision since
  that departs from it, and why the answer still applies to the current text. -/
  currency : String

/-- **A statute's answer**: another provision, or the provision's own words,
decides an open question on its face (a definition, a rule of construction such
as Gov't Code ch. 311, a cross-referenced section). It takes the place of the
`Settled` stub. It is a reading of the text, not a court's holding, so it is
only for a question a lawyer would not argue once shown the words. Written as
`def q_statute : StatuteAnswer q where ...`. `tools/check_rulings.py` checks
`words` against the section's text (`data/derived/text/<code>.jsonl`). -/
structure StatuteAnswer (q : OpenQuestion) where
  /-- "Tex. Gov't Code § 311.005(13)". -/
  citation : String
  /-- The code and section the words are from. -/
  code : Code
  sect : String
  /-- The provision's own words, copied exactly. -/
  words : String
  /-- The answer in plain words, and why the words reach the question. -/
  holding : String
  /-- Whether the definitions were rewritten (they did not match
  `q.assumed` as first written). -/
  changed : Bool

end TxLaw.Rules
