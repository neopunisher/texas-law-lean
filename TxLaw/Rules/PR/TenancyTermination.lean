import TxLaw.Rules.Core

/-!
# Property Code § 91.001: notice to end a monthly or month-to-month tenancy

From the official text, current through 2025 (last amended by Acts 1985, 69th
Leg., ch. 200, effective August 26, 1985). (b) and (c) give the day the tenancy
ends; (d) limits rent to that day; (e) says when the section does not apply.

This is the notice that ends the tenancy, not the notice to vacate that must
precede an eviction suit (§ 24.005).

**Modelled.** (a)–(e).

**Not modelled.** Whether a tenancy is monthly or month to month; what counts as
"a breach of contract recognized by law" (a finding); how notice is given or
received; a weekend or holiday on the last day (Gov't Code § 311.014(b)). A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.TenancyTermination

/-- "the rent-paying period". (b), (c) -/
inductive RentPeriod where
  /-- "at least one month". (b) -/
  | monthOrLonger
  /-- "less than a month", of this many days. (c) -/
  | days (n : Nat)
  deriving DecidableEq, Repr

structure Facts where
  /-- "A monthly tenancy or a tenancy from month to month". (a) -/
  monthlyTenancy : Bool := true
  period : RentPeriod := .monthOrLonger
  /-- "the day on which the notice is given". -/
  noticeGiven : Day
  /-- "the day given in the notice for termination"; `none` if it names none. -/
  dayInNotice : Option Day
  /-- (e)(1): "agreed in an instrument signed by both parties on a different
  period of notice to terminate the tenancy or that no notice is required". -/
  signedOtherNotice : Bool := false
  /-- (e)(2): "there is a breach of contract recognized by law". -/
  breach : Bool := false
  deriving DecidableEq, Repr

/-- (e): (a)–(d) "do not apply". -/
def excluded (f : Facts) : Bool := f.signedOtherNotice || f.breach

/-- The earliest day the notice can end the tenancy. (b)(2): "one month after the
day on which the notice is given". (c)(2): "the day following the expiration of
the period beginning on the day on which notice is given and extending for a
number of days equal to the number of days in the rent-paying period".
**A choice:** the period counts the day of notice as its first day, as "beginning
on the day" says, so the following day is `noticeGiven + n`. -/
def earliest (f : Facts) : Day :=
  match f.period with
  | .monthOrLonger => plusMonths f.noticeGiven 1
  | .days n => f.noticeGiven.plus n

/-- The other count of (c)(2): the day of notice excluded, as Gov't Code
§ 311.014(a) counts a period of days. -/
def earliestExcludingFirstDay (f : Facts) : Day :=
  match f.period with
  | .monthOrLonger => plusMonths f.noticeGiven 1
  | .days n => f.noticeGiven.plus (n + 1)

/-- (b), (c): "whichever of the following days is the later", the day given in
the notice or the earliest day. `none` when the section does not govern: (a),
(e). -/
def terminates (f : Facts) : Option Day :=
  if f.monthlyTenancy && !excluded f then
    some (match f.dayInNotice with
      | some d => d.later (earliest f)
      | none => earliest f)
  else none

/-- (d): when the tenancy ends on a day that "does not correspond to the
beginning or end of a rent-paying period, the tenant is liable for rent only up
to the date of termination". The days of rent owed for the period of
`periodDays` days beginning on `start`, when (d) limits it; `none` when (d) does
not: the day is the period's first or last, or (e) excludes the section. **A
choice:** the day of termination itself is not charged. -/
def limitedRentDays (f : Facts) (start end_ : Day) (periodDays : Nat) : Option Nat :=
  if !f.monthlyTenancy || excluded f then none
  else if end_ == start || end_ == start.plus (periodDays - 1) then none
  else some (min (daysBetween start end_) periodDays)

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PR, "91.001"), (.PR, "24.005"), (.GV, "311.014"), (.PR, "1.002")]

#guard citesExist cites

/-- **A notice never ends the tenancy before the day it names, nor before the
earliest day** (b) or (c) allows. -/
theorem terminates_not_early (f : Facts) (d : Day) (h : terminates f = some d) :
    (∀ x, f.dayInNotice = some x → x ≤ d) ∧ earliest f ≤ d := by
  unfold terminates at h
  split at h
  · injection h with h
    subst h
    split
    · next x hx =>
      refine ⟨fun y hy => ?_, ?_⟩
      · rw [hx] at hy
        injection hy with hy
        subst hy
        exact Day.le_later _ _
      · show (earliest f).n ≤ _
        rw [Day.later_n]
        exact Nat.le_max_right _ _
    · next hx =>
      exact ⟨fun y hy => by simp [hx] at hy, Nat.le_refl _⟩
  · exact absurd h (by simp)

/-- A signed agreement or a breach takes the tenancy out of the section. -/
theorem excluded_not_governed (f : Facts) (h : excluded f = true) : terminates f = none := by
  simp [terminates, h]

/-- The two counts of (c)(2) differ by one day. -/
theorem counts_differ_by_a_day (f : Facts) (n : Nat) (h : f.period = .days n) :
    daysBetween (earliest f) (earliestExcludingFirstDay f) = 1 := by
  simp [earliest, earliestExcludingFirstDay, h, daysBetween, Day.plus]
  omega

/-- Notice on 10 January naming 1 February: a monthly tenancy ends 10 February,
a month after the notice. -/
example : terminates { noticeGiven := date 2026 1 10, dayInNotice := some (date 2026 2 1) }
    = some (date 2026 2 10) := by decide
/-- Naming a later day: that day. -/
example : terminates { noticeGiven := date 2026 1 10, dayInNotice := some (date 2026 3 31) }
    = some (date 2026 3 31) := by decide
/-- Notice on 31 January: one month later is 28 February. -/
example : terminates { noticeGiven := date 2026 1 31, dayInNotice := some (date 2026 2 1) }
    = some (date 2026 2 28) := by decide
/-- A month-to-month tenancy with rent paid weekly, notice on 1 June: the seven days are 1–7 June, so 8 June. -/
example : terminates {
    period := .days 7, noticeGiven := date 2026 6 1,
    dayInNotice := some (date 2026 6 2) } = some (date 2026 6 8) := by decide
example : terminates {
    noticeGiven := date 2026 1 10, dayInNotice := some (date 2026 2 1),
    signedOtherNotice := true } = none := by decide
/-- Ending on 10 February with rent due from 1 February: nine days' rent.
Ending on 28 February, the period's last day: (d) does not limit it. -/
example : limitedRentDays { noticeGiven := date 2026 1 10, dayInNotice := none }
    (date 2026 2 1) (date 2026 2 10) 28 = some 9 := by decide
example : limitedRentDays { noticeGiven := date 2026 1 31, dayInNotice := none }
    (date 2026 2 1) (date 2026 2 28) 28 = none := by decide
/-- A notice that names no day: a month after it is given. -/
example : terminates { noticeGiven := date 2026 1 10, dayInNotice := none }
    = some (date 2026 2 10) := by decide

namespace CaseLaw

/-- `earliest` for a period shorter than a month. -/
def noticeDayCounts : OpenQuestion where
  sections := [(.PR, "91.001"), (.GV, "311.014")]
  question := "§ 91.001(c)(2) ends a tenancy of less than a month on 'the day following the \
    expiration of the period beginning on the day on which notice is given'. Is the day notice \
    is given the first day of that period, or is it excluded as Gov't Code § 311.014(a) counts \
    days?"
  assumed := "It is the first day (`earliest`), so a seven-day period from 1 June ends 7 June."

def noticeDayCounts_statute : StatuteAnswer noticeDayCounts where
  citation := "Tex. Prop. Code § 91.001(c)(2)"
  code := .PR
  sect := "91.001"
  words := "the day following the expiration of the period beginning on the day on which notice is \
    given and extending for a number of days equal to the number of days in the rent-paying \
    period."
  holding := "The day notice is given is the first day of the period, because § 91.001(c)(2) says the \
    period begins on that day. This specific wording displaces the general rule of Gov't Code \
    § 311.014(a) that the first day is excluded. For a weekly rent-paying period, notice given \
    on 1 June makes a seven-day period of 1 through 7 June, and the earliest termination day \
    under (c)(2) is the following day, 8 June."
  changed := false

/-- `limitedRentDays`. -/
def dayOfTermination : OpenQuestion where
  sections := [(.PR, "91.001")]
  question := "§ 91.001(d) makes the tenant liable for rent 'only up to the date of \
    termination'. Is rent owed for that day itself?"
  assumed := "No: days are counted from the period's first day to the day before termination."

theorem dayOfTermination_settled : Settled dayOfTermination := sorry

end CaseLaw

end TxLaw.Rules.PR.TenancyTermination
