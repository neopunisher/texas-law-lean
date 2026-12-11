import TxLaw.Rules.Core

/-!
# Election Code §§ 254.063–254.064: when a candidate's campaign finance reports are due

Written from the official text as downloaded (current through the 89th
Legislature, 2025): types, then the text clause by clause, then what follows.

What is modelled: the two semiannual reports of § 254.063(b)–(c) (due July 15
and January 15, covering through June 30 and December 31); the two additional
reports of an opposed candidate under § 254.064(b)–(c) (due the 30th and 8th
day before election day, covering through the 40th and from the 39th through
the 10th day before); the late-opposed rule of (d); the runoff report of (e).
Each report is a `Report`: first day covered, last day covered, last day to
file. Days are whole day numbers; `toDay` turns a calendar date into one.

Stated rather than settled: "as applicable" in §§ 254.063(b)–(c) and
254.064(b) does not say which of the listed first days governs
(`as_applicable_two_readings`); "January 15" in § 254.063(c) names no year
(`jan15_same_year_is_too_early`); the eight-day report's fixed first day lets it
cover the same days as a semiannual report (`semiannual_and_eight_day_overlap`);
(d) starts its report at the treasurer appointment, reaching back over days
already reported (`d_reaches_back`); (d) points to "the report covering the
period during which the person becomes an opposed candidate" without saying
which kind of report: more than one report can cover that day
(`d_two_reports_cover_the_day`), and for a day in the last nine days before
election day only a semiannual (or runoff) report does, so whether (d) yields a
deadline then depends on the reading (`d_last_nine_days_two_readings`); under the
latest-day reading of "as applicable" a semiannual period can be empty
(`semiannual_period_can_be_empty`).

Proved from the text: the 30-day and 8-day periods meet with no gap or overlap
(40th day, then 39th: `b_and_c_partition`); the runoff period of (e) begins on
the 9th day before the main election, the day after the eight-day period ends,
so those two do not overlap either (`c_and_runoff_partition`); every report is
due after its period closes (`due_after_close`,
`semiannual_due_15_days_after_close`).

Not modelled: the weekend and holiday rule of § 1.006 (which can move a
deadline); the 5 p.m./midnight hour of § 254.037; the difference between
"filed" (§ 254.063) and "must be received" (§ 254.064); final reports
(§ 254.065); whether a report whose period is empty is still due; the
special near-election reports of § 254.038; officeholder reports
(§§ 254.093, 254.096); the contents of any report; who counts as a
"candidate" or has "an opponent whose name is to appear on the ballot" (an
input: the functions for (b)–(e) assume it, and `s064a` lists the two reports
only when it holds). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.EL.CampaignReportSchedule

/-! ## 1. Types

Days are natural numbers, consecutive days consecutive numbers. `toDay` counts
days in the proleptic Gregorian calendar, so day differences are exact. -/

/-- A calendar date. Only used to name days in worked cases and in the
semiannual schedule. -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- Gregorian leap year. -/
def isLeap (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Days in years `0 … y-1`. Year 0 is counted as a leap year. -/
def daysBeforeYear (y : Nat) : Nat := 365 * y + (y + 3) / 4 - (y + 99) / 100 + (y + 399) / 400

/-- Days in the months before month `m` of a common year. -/
def daysBeforeMonth : Nat → Nat
  | 1 => 0 | 2 => 31 | 3 => 59 | 4 => 90 | 5 => 120 | 6 => 151
  | 7 => 181 | 8 => 212 | 9 => 243 | 10 => 273 | 11 => 304 | _ => 334

/-- February 29, if the year has one. -/
def leapDay (y : Nat) : Nat := if isLeap y then 1 else 0

/-- The day number of a date. -/
def toDay (d : Date) : Nat :=
  daysBeforeYear d.year + daysBeforeMonth d.month
    + (if 2 < d.month then leapDay d.year else 0) + d.day

/-- A required report: the days it covers and the last day for it. -/
structure Report where
  /-- First day of the period covered. -/
  first : Nat
  /-- Last day of the period covered ("continuing through"). -/
  last : Nat
  /-- Last day to file it (§ 254.063 "not later than") or for it to be
  received (§ 254.064 "must be received … not later than"). -/
  due : Nat
  deriving DecidableEq, Repr

/-- Day `x` is in the period the report covers. -/
def Report.covers (r : Report) (x : Nat) : Bool := r.first ≤ x && x ≤ r.last

/-- What fixes where a period may begin, other than the date the text names. -/
structure Prior where
  /-- "the day the candidate's campaign treasurer appointment is filed".
  § 254.063(b)–(c), § 254.064(b), (d). Default 0: long before. -/
  treasurerFiled : Nat := 0
  /-- The last day covered by "the last report required to be filed under this
  subchapter" (§ 254.063) or "under this chapter" (§ 254.064(b)), if any. -/
  lastCovered : Option Nat := none
  deriving DecidableEq, Repr

/-- The day after the last report's period, or 0 if there was none. -/
def Prior.dayAfterLast (p : Prior) : Nat :=
  match p.lastCovered with
  | none => 0
  | some l => l + 1

/-- The election facts § 254.064 asks about. -/
structure Election where
  /-- Election day, as a day number. -/
  day : Nat
  /-- The candidate "has an opponent whose name is to appear on the ballot". (a)
  Only `s064a` reads it; `s064b`–`s064e` describe the reports of a person who meets it. -/
  opposed : Bool := true
  /-- Treasurer appointment and last report. (b), (d) -/
  prior : Prior := {}
  deriving DecidableEq, Repr

/-- What (d) gives for a person who becomes opposed on a given day. -/
inductive DResult where
  /-- (d) does not apply: the person was opposed before the (b) period ended. -/
  | notApplicable
  /-- (d) applies and fixes the first report. -/
  | report (r : Report)
  /-- (d) applies but no report under (b) or (c) covers the day. Whether a
  semiannual or runoff report then supplies the deadline is a matter of reading:
  see `d_last_nine_days_two_readings`. -/
  | noBOrCPeriod
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- **A choice** for "…, as applicable": the period begins on the **latest** of
the listed days. The text lists the days but does not say which applies when
more than one exists; the latest is the reading under which a report does not
re-cover days already covered by an earlier report. It does not stop a later
report whose first day is fixed (§ 254.064(c)) from covering the same days
(`semiannual_and_eight_day_overlap`), nor (d) (`d_reaches_back`); and it can
put the first day after the last (`semiannual_period_can_be_empty`). See
`as_applicable_two_readings`. -/
def asApplicable (named : Nat) (p : Prior) : Nat :=
  max named (max p.treasurerFiled p.dayAfterLast)

/-- § 254.063(b): "not later than July 15"; covers "beginning January 1, the day
the … appointment is filed, or the first day after the period covered by the
last report …, as applicable, and continuing through June 30." -/
def s063b (y : Nat) (p : Prior) : Report :=
  { first := asApplicable (toDay ⟨y, 1, 1⟩) p
    last := toDay ⟨y, 6, 30⟩
    due := toDay ⟨y, 7, 15⟩ }

/-- § 254.063(c): "not later than January 15"; covers "beginning July 1, …, as
applicable, and continuing through December 31."
**A choice:** January 15 *of the next year*. The text names no year; January 15
of the same year comes before the period opens (`jan15_same_year_is_too_early`). -/
def s063c (y : Nat) (p : Prior) : Report :=
  { first := asApplicable (toDay ⟨y, 7, 1⟩) p
    last := toDay ⟨y, 12, 31⟩
    due := toDay ⟨y + 1, 1, 15⟩ }

/-- § 254.064(b): received "not later than the 30th day before election day";
covers from the appointment or the day after the last report "under this
chapter", "as applicable", "through the 40th day before election day". -/
def s064b (e : Election) : Report :=
  { first := asApplicable 0 e.prior, last := e.day - 40, due := e.day - 30 }

/-- § 254.064(c): received "not later than the eighth day before election day";
covers "beginning the 39th day before election day and continuing through the
10th day before election day". No alternative first day. -/
def s064c (e : Election) : Report :=
  { first := e.day - 39, last := e.day - 10, due := e.day - 8 }

/-- § 254.064(a): "for each election in which a person is a candidate and has an
opponent whose name is to appear on the ballot, the person shall file two reports."
The two are the (b) and (c) reports; none if the condition fails. -/
def s064a (e : Election) : List Report :=
  if e.opposed then [s064b e, s064c e] else []

/-- § 254.064(d): a person who "becomes an opposed candidate after a reporting
period prescribed by Subsection (b) or (c)" files a first report by "the
regular deadline for the report covering the period during which the person
becomes an opposed candidate"; its period "begins the day the candidate's
campaign treasurer appointment is filed".
**A choice:** "after a reporting period" is read as after the (b) period has
ended (after the 40th day before), and the first report is taken to end where
the regular report it replaces ends. "The report covering the period" is taken
to be the (b)/(c) report, not the § 254.063 semiannual report (or the (e)
runoff report) that also covers the day (`d_two_reports_cover_the_day`). On
that reading no report qualifies for a day after the 10th day before election
day, and the result is `noBOrCPeriod`; another reading takes the semiannual
report and its deadline (`d_last_nine_days_two_readings`). -/
def s064d (e : Election) (becameOpposed : Nat) : DResult :=
  if becameOpposed ≤ e.day - 40 then .notApplicable
  else if (s064c e).covers becameOpposed then
    .report { first := e.prior.treasurerFiled, last := (s064c e).last, due := (s064c e).due }
  else .noBOrCPeriod

/-- § 254.064(e): a runoff report received "not later than the eighth day before
runoff election day"; covers "beginning the ninth day before the date of the
main election and continuing through the 10th day before runoff election day". -/
def s064e (main runoff : Nat) : Report :=
  { first := main - 9, last := runoff - 10, due := runoff - 8 }

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.EL, "254.063"), (.EL, "254.064"), (.EL, "254.037"), (.EL, "254.038"),
   (.EL, "254.065"), (.EL, "254.066"), (.EL, "254.093"), (.EL, "254.096"), (.EL, "1.006")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The calendar

Helper facts so that `omega` can reason about `toDay` in every year. -/

theorem step4 (y : Nat) : (y + 1 + 3) / 4 = (y + 3) / 4 + (if y % 4 = 0 then 1 else 0) := by
  split <;> omega
theorem step100 (y : Nat) :
    (y + 1 + 99) / 100 = (y + 99) / 100 + (if y % 100 = 0 then 1 else 0) := by
  split <;> omega
theorem step400 (y : Nat) :
    (y + 1 + 399) / 400 = (y + 399) / 400 + (if y % 400 = 0 then 1 else 0) := by
  split <;> omega
theorem centuries_le_quads (y : Nat) : (y + 99) / 100 ≤ (y + 3) / 4 := by omega

/-- One year is 365 days, plus February 29 in a leap year. -/
theorem daysBeforeYear_succ (y : Nat) :
    daysBeforeYear (y + 1) = daysBeforeYear y + 365 + leapDay y := by
  unfold daysBeforeYear leapDay isLeap
  have a := step4 y
  have b := step100 y
  have c := step400 y
  have d := centuries_le_quads y
  have d' := centuries_le_quads (y + 1)
  generalize (y + 1 + 3) / 4 = A at *
  generalize (y + 1 + 99) / 100 = B at *
  generalize (y + 1 + 399) / 400 = C at *
  generalize (y + 3) / 4 = A' at *
  generalize (y + 99) / 100 = B' at *
  generalize (y + 399) / 400 = C' at *
  by_cases h400 : y % 400 = 0
  · have : y % 100 = 0 ∧ y % 4 = 0 := by omega
    simp_all; omega
  · by_cases h100 : y % 100 = 0
    · have : y % 4 = 0 := by omega
      simp_all; omega
    · by_cases h4 : y % 4 = 0 <;> simp_all <;> omega

/-- Day number of a date after February. -/
theorem toDay_late (y m d : Nat) (hm : 2 < m) :
    toDay ⟨y, m, d⟩ = daysBeforeYear y + daysBeforeMonth m + leapDay y + d := by
  simp [toDay, hm]

/-- Day number of a date in January or February. -/
theorem toDay_early (y m d : Nat) (hm : m ≤ 2) :
    toDay ⟨y, m, d⟩ = daysBeforeYear y + daysBeforeMonth m + d := by
  simp [toDay]
  omega

/-! ### The semiannual reports, § 254.063 -/

/-- Each semiannual report is due exactly 15 days after its period closes, in
every year, leap or not: June 30 to July 15, December 31 to January 15. -/
theorem semiannual_due_15_days_after_close (y : Nat) (p : Prior) :
    (s063b y p).due = (s063b y p).last + 15 ∧ (s063c y p).due = (s063c y p).last + 15 := by
  have h := daysBeforeYear_succ y
  simp only [s063b, s063c]
  rw [toDay_late y 7 15 (by decide), toDay_late y 6 30 (by decide),
    toDay_late y 12 31 (by decide), toDay_early (y + 1) 1 15 (by decide)]
  simp only [daysBeforeMonth]
  omega

/-- The two named periods meet: July 1 is the day after June 30, and January 1
the day after December 31. So with nothing else intervening (the first report
is the last one filed, and the appointment is no later), the second report of a
year starts the day after the first ends, and the next year's first report the
day after the second ends: no day of the year is left out or counted twice. -/
theorem semiannual_periods_meet (y t : Nat) :
    (t ≤ toDay ⟨y, 7, 1⟩ →
      (s063c y { treasurerFiled := t, lastCovered := some (s063b y {}).last }).first
        = (s063b y {}).last + 1) ∧
    (t ≤ toDay ⟨y + 1, 1, 1⟩ →
      (s063b (y + 1) { treasurerFiled := t, lastCovered := some (s063c y {}).last }).first
        = (s063c y {}).last + 1) := by
  have h := daysBeforeYear_succ y
  simp only [s063b, s063c, asApplicable, Prior.dayAfterLast]
  rw [toDay_late y 7 1 (by decide), toDay_late y 6 30 (by decide),
    toDay_late y 12 31 (by decide), toDay_early (y + 1) 1 1 (by decide)]
  simp only [daysBeforeMonth]
  constructor <;> intro ht <;> omega

/-- **"January 15" names no year.** Read as January 15 of the same year, the
second report would be due before the period it covers begins (July 1). This is
why `s063c` takes the next year. -/
theorem jan15_same_year_is_too_early (y : Nat) : toDay ⟨y, 1, 15⟩ < toDay ⟨y, 7, 1⟩ := by
  rw [toDay_late y 7 1 (by decide), toDay_early y 1 15 (by decide)]
  simp only [daysBeforeMonth]
  omega

/-- **"As applicable" does not say which first day governs.** A candidate opposed
in a May 3, 2025 election files an eight-day report covering through April 23.
For the July 15 report, "January 1" and "the first day after the period covered
by the last report" are both listed; read as January 1 the report repeats
January 1 – April 23, read as the latest it starts April 24. -/
theorem as_applicable_two_readings :
    let p : Prior := { lastCovered := some (s064c { day := toDay ⟨2025, 5, 3⟩ }).last }
    (s064c { day := toDay ⟨2025, 5, 3⟩ }).last = toDay ⟨2025, 4, 23⟩ ∧
    (s063b 2025 p).first = toDay ⟨2025, 4, 24⟩ ∧
    toDay ⟨2025, 1, 1⟩ < (s063b 2025 p).first := by
  simp [s063b, s064c, asApplicable, Prior.dayAfterLast, toDay, daysBeforeYear,
    daysBeforeMonth, leapDay, isLeap]

/-! ### The opposed candidate's reports, § 254.064(b)–(c) -/

/-- `covers` as a proposition, for `omega`. -/
theorem covers_eq (r : Report) (x : Nat) :
    r.covers x = decide (r.first ≤ x ∧ x ≤ r.last) := by
  simp [Report.covers]

/-- The 30-day and 8-day periods leave no gap and do not overlap: from the
first day of the (b) period through the 10th day before election day, every day
is covered by exactly one of them (40th day, then 39th). -/
theorem b_and_c_partition (e : Election) (h : 40 ≤ e.day) (x : Nat)
    (h₁ : (s064b e).first ≤ x) (h₂ : x ≤ (s064c e).last) :
    (s064b e).covers x = !(s064c e).covers x := by
  rw [covers_eq, covers_eq, ← decide_not, decide_eq_decide]
  simp only [s064b, s064c] at *
  omega

/-- For an opposed candidate, every day from the first day of the (b) period
through the 10th day before election day is covered by exactly one of the two
reports § 254.064(a) requires; a candidate without an opponent on the ballot
has none. -/
theorem a_reports_cover_once (e : Election) (h : 40 ≤ e.day) (x : Nat)
    (h₁ : (s064b e).first ≤ x) (h₂ : x ≤ (s064c e).last) :
    (e.opposed = true → ((s064a e).filter (·.covers x)).length = 1) ∧
    (e.opposed = false → s064a e = []) := by
  have hp := b_and_c_partition e h x h₁ h₂
  constructor
  · intro ho
    simp only [s064a, ho, ite_true]
    cases hc : (s064c e).covers x <;> simp_all [List.filter]
  · intro ho
    simp [s064a, ho]

/-- Each report is due after its period closes: 10 days after under (b), and
only 2 days after under (c) and (e). -/
theorem due_after_close (e : Election) (runoff : Nat) (h : 40 ≤ e.day) (hr : 10 ≤ runoff) :
    (s064b e).due = (s064b e).last + 10 ∧ (s064c e).due = (s064c e).last + 2 ∧
    (s064e e.day runoff).due = (s064e e.day runoff).last + 2 := by
  simp only [s064b, s064c, s064e]
  omega

/-- **The runoff period does not overlap the eight-day period; it begins the next
day.** The eight-day report covers through the 10th day before the main
election; the runoff report covers from the 9th. Every day from the 39th day
before the main election through the 10th day before the runoff is covered by
exactly one of the two. -/
theorem c_and_runoff_partition (e : Election) (runoff : Nat) (h : 40 ≤ e.day) (x : Nat) (h₁ : (s064c e).first ≤ x)
    (h₂ : x ≤ (s064e e.day runoff).last) :
    (s064c e).covers x = !(s064e e.day runoff).covers x := by
  rw [covers_eq, covers_eq, ← decide_not, decide_eq_decide]
  simp only [s064c, s064e] at *
  omega

/-- The runoff report reaches back over the main election: its period includes
main election day and the nine days before it, which no report under (b) or (c)
covers. -/
theorem runoff_covers_main_election_day (e : Election) (runoff : Nat) (h : 40 ≤ e.day)
    (hr : e.day + 10 ≤ runoff) :
    (s064e e.day runoff).covers e.day = true ∧ (s064b e).covers e.day = false ∧
    (s064c e).covers e.day = false := by
  simp only [covers_eq, decide_eq_true_eq, decide_eq_false_iff_not, s064b, s064c, s064e]
  omega

/-- **The eight-day period can cover the same days as a semiannual period.**
(c) fixes the first day at the 39th day before election day, with no "first day
after the last report" alternative, and § 254.063(c) fixes the last day at
December 31. For an election on January 28, 2025 the eight-day report covers
December 20, 2024 – January 18, 2025. The 30-day report covered through
December 19, so the semiannual report due January 15, 2025 covers December 20 –
December 31, 2024: the same twelve days, in two reports. Section 254.064(a)
requires its reports "in addition to other required reports" and neither
section says how the shared days are reported. -/
theorem semiannual_and_eight_day_overlap :
    let e : Election := { day := toDay ⟨2025, 1, 28⟩ }
    let semi := s063c 2024 { lastCovered := some (s064b e).last }
    (s064b e).last = toDay ⟨2024, 12, 19⟩ ∧
    (s064c e).first = toDay ⟨2024, 12, 20⟩ ∧ (s064c e).last = toDay ⟨2025, 1, 18⟩ ∧
    semi.first = toDay ⟨2024, 12, 20⟩ ∧
    semi.covers (toDay ⟨2024, 12, 31⟩) = true ∧
    (s064c e).covers (toDay ⟨2024, 12, 31⟩) = true := by
  simp [s063c, s064b, s064c, asApplicable, Prior.dayAfterLast, Report.covers, toDay,
    daysBeforeYear, daysBeforeMonth, leapDay, isLeap]

/-- **Under the latest-day reading a semiannual period can be empty.** For a
January 20, 2025 election, the eight-day report is due January 12, 2025 and
covers through January 10, 2025. It is the last report due before the
semiannual report due January 15, 2025, so that report's first day is
January 11, 2025 — after its last day, December 31, 2024. Neither section says
whether a report with an empty period is still due. -/
theorem semiannual_period_can_be_empty :
    let e : Election := { day := toDay ⟨2025, 1, 20⟩ }
    let semi := s063c 2024 { lastCovered := some (s064c e).last }
    (s064c e).last = toDay ⟨2025, 1, 10⟩ ∧ (s064c e).due = toDay ⟨2025, 1, 12⟩ ∧
    (s064c e).due < semi.due ∧
    semi.first = toDay ⟨2025, 1, 11⟩ ∧ semi.last < semi.first := by
  simp [s063c, s064c, asApplicable, Prior.dayAfterLast, toDay,
    daysBeforeYear, daysBeforeMonth, leapDay, isLeap]

/-! ### Late-opposed candidates, § 254.064(d) -/

/-- **(d) reaches back over reported days.** Its first report "begins the day the
candidate's campaign treasurer appointment is filed", with no "first day after
the last report" alternative such as (b) has. A candidate who appointed a
treasurer on January 10, 2024 and becomes opposed on October 1, 2025, during
the eight-day period of the November 4, 2025 election, files a first report
covering January 10, 2024 – October 25, 2025, which includes June 30, 2025,
already covered by the report due July 15, 2025. A reader might supply (b)'s
alternative by analogy; the words of (d) do not. -/
theorem d_reaches_back :
    let p : Prior := { treasurerFiled := toDay ⟨2024, 1, 10⟩ }
    let e : Election := { day := toDay ⟨2025, 11, 4⟩, prior := p }
    s064d e (toDay ⟨2025, 10, 1⟩) =
        .report { first := toDay ⟨2024, 1, 10⟩, last := toDay ⟨2025, 10, 25⟩,
                  due := toDay ⟨2025, 10, 27⟩ } ∧
    (s063b 2025 p).covers (toDay ⟨2025, 6, 30⟩) = true := by
  simp [s064d, s063b, s064c, asApplicable, Prior.dayAfterLast, Report.covers, toDay,
    daysBeforeYear, daysBeforeMonth, leapDay, isLeap]

/-- **Two reports cover the day a person becomes opposed.** For the November 4,
2025 election, a person opposed from October 1, 2025 is inside the eight-day
period, due October 27, 2025; the semiannual report for the second half of
2025, due January 15, 2026, also covers October 1. (d) says "the report
covering the period" without saying which; `s064d` takes the eight-day one. -/
theorem d_two_reports_cover_the_day :
    let e : Election := { day := toDay ⟨2025, 11, 4⟩ }
    let x := toDay ⟨2025, 10, 1⟩
    (s064c e).covers x = true ∧ (s063c 2025 {}).covers x = true ∧
    (s064c e).due = toDay ⟨2025, 10, 27⟩ ∧ (s063c 2025 {}).due = toDay ⟨2026, 1, 15⟩ := by
  simp [s063c, s064c, asApplicable, Prior.dayAfterLast, Report.covers, toDay,
    daysBeforeYear, daysBeforeMonth, leapDay, isLeap]

/-- **(d) in the last nine days: two readings.** For the November 4, 2025
election, a person who becomes opposed on October 30, 2025 is past every (b)
and (c) period. Reading A: "the period" refers back to "a reporting period
prescribed by Subsection (b) or (c)", so no report qualifies and (d) supplies no
deadline (`s064d` gives `noBOrCPeriod`). Reading B: any report covering the day
qualifies; the semiannual report covers October 30 and is due January 15, 2026,
and with a December 13, 2025 runoff the (e) report also covers it, due
December 5, 2025. The text does not choose; this file does not either. -/
theorem d_last_nine_days_two_readings :
    let e : Election := { day := toDay ⟨2025, 11, 4⟩ }
    let x := toDay ⟨2025, 10, 30⟩
    let runoff := toDay ⟨2025, 12, 13⟩
    (s064b e).covers x = false ∧ (s064c e).covers x = false ∧ s064d e x = .noBOrCPeriod ∧
    (s063c 2025 {}).covers x = true ∧ (s063c 2025 {}).due = toDay ⟨2026, 1, 15⟩ ∧
    (s064e e.day runoff).covers x = true ∧ (s064e e.day runoff).due = toDay ⟨2025, 12, 5⟩ := by
  simp [s064d, s063c, s064b, s064c, s064e, asApplicable, Prior.dayAfterLast, Report.covers, toDay,
    daysBeforeYear, daysBeforeMonth, leapDay, isLeap]

/-- If a person becomes opposed during the eight-day period, (d)'s first report
is due on the eight-day report's day and, when the treasurer appointment came
first, covers every day the eight-day report would have covered. -/
theorem d_report_contains_eight_day_period (e : Election) (x : Nat)
    (h₁ : e.day - 40 < x) (h₂ : x ≤ e.day - 10) (ht : e.prior.treasurerFiled ≤ e.day - 39) :
    ∃ r, s064d e x = .report r ∧ r.due = (s064c e).due ∧
      ∀ y, (s064c e).covers y = true → r.covers y = true := by
  refine ⟨{ first := e.prior.treasurerFiled, last := (s064c e).last, due := (s064c e).due },
    ?_, rfl, ?_⟩
  · simp only [s064d, covers_eq, decide_eq_true_eq]
    split
    · omega
    · split
      · rfl
      · simp only [s064c] at *
        omega
  · intro y hy
    simp only [covers_eq, decide_eq_true_eq, s064c] at *
    omega

/-! ### Worked cases -/

-- November 4, 2025: the 30-day report is due October 5 and covers through
-- September 25; the 8-day report is due October 27 and covers September 26 –
-- October 25.
example : s064b { day := toDay ⟨2025, 11, 4⟩ } =
    { first := 0, last := toDay ⟨2025, 9, 25⟩, due := toDay ⟨2025, 10, 5⟩ } ∧
    s064c { day := toDay ⟨2025, 11, 4⟩ } =
    { first := toDay ⟨2025, 9, 26⟩, last := toDay ⟨2025, 10, 25⟩,
      due := toDay ⟨2025, 10, 27⟩ } := by
  simp [s064b, s064c, asApplicable, Prior.dayAfterLast, toDay, daysBeforeYear,
    daysBeforeMonth, leapDay, isLeap]

-- A May 2, 2026 election with a runoff on June 13, 2026: the runoff report
-- covers April 23 – June 3 and is due June 5.
example : s064e (toDay ⟨2026, 5, 2⟩) (toDay ⟨2026, 6, 13⟩) =
    { first := toDay ⟨2026, 4, 23⟩, last := toDay ⟨2026, 6, 3⟩,
      due := toDay ⟨2026, 6, 5⟩ } := by
  simp [s064e, toDay, daysBeforeYear, daysBeforeMonth, leapDay, isLeap]

-- 2024 is a leap year (366 days, January 1 to December 31 inclusive); the
-- second report is still due 15 days after December 31.
example : toDay ⟨2024, 12, 31⟩ - toDay ⟨2024, 1, 1⟩ + 1 = 366 ∧
    (s063c 2024 {}).due - (s063c 2024 {}).last = 15 := by
  simp [s063c, toDay, daysBeforeYear, daysBeforeMonth, leapDay, isLeap]

namespace CaseLaw

/-- `asApplicable`, hence `s063b`, `s063c`, `s064b`; see `as_applicable_two_readings`. -/
def whichFirstDayApplies : OpenQuestion where
  sections := [(.EL, "254.063"), (.EL, "254.064")]
  question := "When more than one of the first days listed in § 254.063(b)-(c) or § 254.064(b) \
    exists (the named date, the day the treasurer appointment is filed, the day after the \
    last report's period), which one does \"as applicable\" select?"
  assumed := "The latest of them (`asApplicable`), so a report does not re-cover days an \
    earlier report covered."

/-- `s063c`; see `jan15_same_year_is_too_early`. -/
def januaryFifteenYear : OpenQuestion where
  sections := [(.EL, "254.063")]
  question := "§ 254.063(c) says the second report is due \"not later than January 15\" \
    without naming a year: which January 15?"
  assumed := "January 15 of the year after the period covered (`s063c`)."

/-- `s064d` (its `notApplicable` test). -/
def afterAReportingPeriod : OpenQuestion where
  sections := [(.EL, "254.064")]
  question := "In § 254.064(d), does a person \"become an opposed candidate after a reporting \
    period prescribed by Subsection (b) or (c)\" once the (b) period has ended (after the \
    40th day before election day), or only after some other point, such as the end of the \
    (c) period?"
  assumed := "Once the (b) period has ended: (d) applies to a person who becomes opposed \
    after the 40th day before election day (`s064d`)."

/-- `s064d` (its `noBOrCPeriod` result); see `d_two_reports_cover_the_day`,
`d_last_nine_days_two_readings`. -/
def whichReportCoversThePeriod : OpenQuestion where
  sections := [(.EL, "254.064"), (.EL, "254.063")]
  question := "In § 254.064(d), is \"the report covering the period during which the person \
    becomes an opposed candidate\" only a (b) or (c) report, or any report covering that \
    day, such as a § 254.063 semiannual report or a § 254.064(e) runoff report?"
  assumed := "Only a (b) or (c) report; for a day after the 10th day before election day no \
    report qualifies and `s064d` gives `noBOrCPeriod`."

/-- `s064d` (the `last` of its report); see `d_report_contains_eight_day_period`. -/
def dReportEndDay : OpenQuestion where
  sections := [(.EL, "254.064")]
  question := "§ 254.064(d) says when the first report's period begins and when the report \
    is due, but not when its period ends: where does it end?"
  assumed := "Where the (c) report it replaces ends, the 10th day before election day \
    (`s064d`)."

theorem whichFirstDayApplies_settled : Settled whichFirstDayApplies := sorry
theorem januaryFifteenYear_settled : Settled januaryFifteenYear := sorry
theorem afterAReportingPeriod_settled : Settled afterAReportingPeriod := sorry
theorem whichReportCoversThePeriod_settled : Settled whichReportCoversThePeriod := sorry
theorem dReportEndDay_settled : Settled dReportEndDay := sorry

end CaseLaw

end TxLaw.Rules.EL.CampaignReportSchedule
