import TxLaw.Rules.Core

/-!
# Election Code §§ 254.063–254.064, 254.181–254.184: when a candidate's campaign finance reports are due

Written from the official text as downloaded (current through the 89th
Legislature, 2025): types, then the text clause by clause, then what follows.

What is modelled: the two semiannual reports of § 254.063(b)–(c) (due July 15
and January 15, covering through June 30 and December 31); the two additional
reports of an opposed candidate under § 254.064(b)–(c) (due the 30th and 8th
day before election day, covering through the 40th and from the 39th through
the 10th day before); the late-opposed rule of (d); the runoff report of (e);
modified reporting (§§ 254.181–254.184), which excuses an opposed candidate who
declared not to exceed $500 from all but the semiannual reports, and the 48-hour
report of § 254.183(b) if the maximum is exceeded late.
Each report is a `Report`: first day covered, last day covered, last day to
file, each a `Day`.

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

§ 1.006, which makes a report timely on the next business day when its last day is
a weekend or holiday, is applied by `Report.dueOn`; a report's `due` field is the
day chapter 254 names.

Not modelled: the 5 p.m./midnight hour of § 254.037; the difference between
"filed" (§ 254.063) and "must be received" (§ 254.064); final reports
(§ 254.065); whether a report whose period is empty is still due (`s183d` alone
takes a side); the
special near-election reports of § 254.038; officeholder reports
(§§ 254.093, 254.096); the contents of any report; who counts as a
"candidate" or has "an opponent whose name is to appear on the ballot" (an
input: the functions for (b)–(e) assume it, and `s064a` lists the reports
only when it holds); specific-purpose committees, under §§ 254.181–254.184 as
elsewhere; the statement a declaration of intent must contain (§ 254.182(b));
the 48 hours of § 254.183(b) counted in hours (two days here); § 254.183(b) for
a late-opposed candidate whose first report is the one under § 254.064(d).
`s064b`, `s064c` and `s064e` each describe one report and do not ask whether
modified reporting excuses it; `s064a` and `runoffReports` do. This is a reading
aid, not legal advice.
-/

namespace TxLaw.Rules.EL.CampaignReportSchedule

/-! ## 1. Types -/

/-- A required report: the days it covers and the last day for it. -/
structure Report where
  /-- First day of the period covered. -/
  first : Day
  /-- Last day of the period covered ("continuing through"). -/
  last : Day
  /-- Last day to file it (§ 254.063 "not later than") or for it to be
  received (§ 254.064 "must be received … not later than"). -/
  due : Day
  deriving DecidableEq, Repr

/-- Day `x` is in the period the report covers. -/
def Report.covers (r : Report) (x : Day) : Bool := r.first ≤ x && x ≤ r.last

/-- § 1.006(a): the last day the report is timely. `holiday` marks the state and
national holidays of § 1.006(f). -/
def Report.dueOn (holiday : Holidays) (r : Report) : Day :=
  r.due.rollPast fun d => isWeekend d || holiday d

/-- The earliest `Day`. Stands for "long before" where a day does not exist
(no treasurer appointment on record, no earlier report). -/
def longBefore : Day := ⟨0⟩

/-- What fixes where a period may begin, other than the date the text names. -/
structure Prior where
  /-- "the day the candidate's campaign treasurer appointment is filed".
  § 254.063(b)–(c), § 254.064(b), (d). Default: long before. -/
  treasurerFiled : Day := longBefore
  /-- The last day covered by "the last report required to be filed under this
  subchapter" (§ 254.063) or "under this chapter" (§ 254.064(b)), if any. -/
  lastCovered : Option Day := none
  deriving DecidableEq, Repr

/-- The day after the last report's period, or `longBefore` if there was none. -/
def Prior.dayAfterLast (p : Prior) : Day :=
  match p.lastCovered with
  | none => longBefore
  | some l => l.plus 1

/-- Political contributions accepted and political expenditures made on one day
"in connection with the election". § 254.181. -/
structure Money where
  day : Day
  contributions : Cents := 0
  expenditures : Cents := 0
  /-- The part of `expenditures` that is "a filing fee paid by a candidate",
  § 254.181(b). -/
  filingFee : Cents := 0
  deriving DecidableEq, Repr

/-- The election facts §§ 254.064 and 254.181–254.183 ask about. -/
structure Election where
  /-- Election day. -/
  day : Day
  /-- The candidate "has an opponent whose name is to appear on the ballot". (a)
  `s064a` and `s181a`, `s183b` read it; `s064b`–`s064e` describe the reports of a
  person who meets it. -/
  opposed : Bool := true
  /-- Treasurer appointment and last report. (b), (d) -/
  prior : Prior := {}
  /-- § 254.182(a): the candidate filed with the treasurer appointment "a written
  declaration of intent not to exceed $500". -/
  declared : Bool := false
  /-- What was accepted and spent, by day. § 254.181. -/
  money : List Money := []
  /-- The holidays of § 1.006(f), for the "filing deadline" of § 254.183(b). -/
  holidays : List Day := []
  deriving DecidableEq, Repr

/-- What (d) gives for a person who becomes opposed on a given day. -/
inductive DResult where
  /-- (d) does not apply: the person was opposed before the (b) period ended. -/
  | notApplicable
  /-- § 254.184(b): the person files under the modified schedule and has not
  exceeded $500, so owes no (d) report (`s181a`). -/
  | excused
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
def asApplicable (named : Day) (p : Prior) : Day :=
  ⟨max named.n (max p.treasurerFiled.n p.dayAfterLast.n)⟩

/-- § 254.063(b): "not later than July 15"; covers "beginning January 1, the day
the … appointment is filed, or the first day after the period covered by the
last report …, as applicable, and continuing through June 30." -/
def s063b (y : Nat) (p : Prior) : Report :=
  { first := asApplicable (date y 1 1) p
    last := date y 6 30
    due := date y 7 15 }

/-- § 254.063(c): "not later than January 15"; covers "beginning July 1, …, as
applicable, and continuing through December 31."
**A choice:** January 15 *of the next year*. The text names no year; January 15
of the same year comes before the period opens (`jan15_same_year_is_too_early`). -/
def s063c (y : Nat) (p : Prior) : Report :=
  { first := asApplicable (date y 7 1) p
    last := date y 12 31
    due := date (y + 1) 1 15 }

/-- § 254.064(b): received "not later than the 30th day before election day";
covers from the appointment or the day after the last report "under this
chapter", "as applicable", "through the 40th day before election day". -/
def s064b (e : Election) : Report :=
  { first := asApplicable longBefore e.prior, last := e.day.minus 40, due := e.day.minus 30 }

/-- § 254.064(c): received "not later than the eighth day before election day";
covers "beginning the 39th day before election day and continuing through the
10th day before election day". No alternative first day. -/
def s064c (e : Election) : Report :=
  { first := e.day.minus 39, last := e.day.minus 10, due := e.day.minus 8 }

/-- § 254.181(a)–(b): contributions "that in the aggregate exceed $500" or
expenditures "that in the aggregate exceed $500", a candidate's filing fee
"excluded from the $500 maximum expenditure". -/
def s181b (money : List Money) : Bool :=
  50000 < (money.map (·.contributions)).sum ||
    50000 < (money.map fun m => m.expenditures - m.filingFee).sum

/-- "The day the maximum is exceeded" (§ 254.183(b)–(c)): the first day by which
the totals pass `s181b`, if any.

**A choice:** a runoff is counted as part of the election the declaration was
filed for, so one $500 maximum covers the main election and the runoff. -/
def exceededOn (money : List Money) : Option Day :=
  money.foldl (fun first m =>
    if s181b (money.filter (·.day ≤ m.day)) then some (first.elim m.day (·.earlier m.day))
    else first) none

/-- §§ 254.181(a), 254.182(a), 254.183(a): an opposed candidate who filed the
declaration and has not exceeded $500 "may file a report under this subchapter
instead". By § 254.184(b) that candidate "is not required to file any reports"
other than the semiannual ones (`s063b`, `s063c`). -/
def s181a (e : Election) : Bool := e.opposed && e.declared && (exceededOn e.money).isNone

/-- § 254.183(b): the day the maximum was exceeded, when that is "after the
filing deadline prescribed by Subchapter C or E for the first report required
to be filed under the appropriate subchapter". On or before that deadline the
regular reports are simply due (§ 254.183(a)).

**A choice:** the "first report" is the first one modified reporting excused,
the 30-day report of § 254.064(b), not an earlier semiannual report, which was
due in any event; and its "filing deadline" is the day as extended by
§ 1.006(a). -/
def s183b (e : Election) : Option Day :=
  if e.opposed && e.declared then
    (exceededOn e.money).filter fun x => (s064b e).dueOn (fun d => e.holidays.contains d) < x
  else none

/-- § 254.183(b)–(c): the report filed "not later than 48 hours after the maximum
is exceeded", covering "the day the campaign treasurer appointment is filed"
through "the day the maximum is exceeded", here `x`. -/
def s183c (e : Election) (x : Day) : Report :=
  { first := e.prior.treasurerFiled, last := x, due := x.plus 2 }

/-- § 254.183(d): "The reporting period for the next report … begins on the day
after the last day of the period covered by the report filed under Subsection
(b)." `next` is a regular report, `x` the day the maximum was exceeded.

**A choice:** `next` is listed only if a day after `x` is left in its period. The
text moves the first day and does not say whether a report with no day left is
still owed, even when its deadline has not yet come. -/
def s183d (next : Report) (x : Day) : List Report :=
  if x < next.last then [{ next with first := next.first.later (x.plus 1) }] else []

/-- § 254.064(a): "for each election in which a person is a candidate and has an
opponent whose name is to appear on the ballot, the person shall file two reports."
The two are the (b) and (c) reports; none if the condition fails, and none under
modified reporting (`s181a`). A candidate who exceeded the $500 maximum after
the (b) deadline files the 48-hour report and then what is left of the (c)
report (§ 254.183(b)–(d)). -/
def s064a (e : Election) : List Report :=
  if !e.opposed || s181a e then []
  else match s183b e with
    | none => [s064b e, s064c e]
    | some x => s183c e x :: s183d (s064c e) x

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
report and its deadline (`d_last_nine_days_two_readings`).
Under modified reporting there is no (d) report (`s181a`, `excused`). -/
def s064d (e : Election) (becameOpposed : Day) : DResult :=
  if becameOpposed ≤ e.day.minus 40 then .notApplicable
  else if s181a e then .excused
  else if (s064c e).covers becameOpposed then
    .report { first := e.prior.treasurerFiled, last := (s064c e).last, due := (s064c e).due }
  else .noBOrCPeriod

/-- § 254.064(e): a runoff report received "not later than the eighth day before
runoff election day"; covers "beginning the ninth day before the date of the
main election and continuing through the 10th day before runoff election day". -/
def s064e (main runoff : Day) : Report :=
  { first := main.minus 9, last := runoff.minus 10, due := runoff.minus 8 }

/-- § 254.064(e) read with §§ 254.183(d), 254.184(b): the runoff reports an
opposed candidate in the runoff of election `e` owes. -/
def runoffReports (e : Election) (runoff : Day) : List Report :=
  if s181a e then []
  else match s183b e with
    | none => [s064e e.day runoff]
    | some x => s183d (s064e e.day runoff) x

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.EL, "254.063"), (.EL, "254.064"), (.EL, "254.037"), (.EL, "254.038"),
   (.EL, "254.065"), (.EL, "254.066"), (.EL, "254.093"), (.EL, "254.096"), (.EL, "254.181"),
   (.EL, "254.182"), (.EL, "254.183"), (.EL, "254.184"), (.EL, "1.006")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The semiannual reports, § 254.063 -/

/-- One year is 365 days, plus February 29 in a leap year: from 1 January to
the next 1 January. -/
theorem year_is_365_or_366_days (y : Nat) (hy : 1 ≤ y) :
    date (y + 1) 1 1 = (date y 1 1).plus (365 + if isLeapYear y then 1 else 0) := by
  obtain ⟨k, rfl⟩ : ∃ k, y = k + 1 := ⟨y - 1, by omega⟩
  simp only [date, Day.plus, isLeapYear, LawCore.Day.mk.injEq]
  by_cases h400 : (k + 1) % 400 = 0
  · have : (k + 1) % 100 = 0 ∧ (k + 1) % 4 = 0 := by omega
    simp [h400, this]
    omega
  · by_cases h100 : (k + 1) % 100 = 0
    · have : (k + 1) % 4 = 0 := by omega
      simp [h400, h100, this]
      omega
    · by_cases h4 : (k + 1) % 4 = 0 <;> simp [h400, h100, h4] <;> omega

/-- Each semiannual report is due exactly 15 days after its period closes, in
every year, leap or not: June 30 to July 15, December 31 to January 15. -/
theorem semiannual_due_15_days_after_close (y : Nat) (p : Prior) :
    (s063b y p).due = (s063b y p).last.plus 15 ∧ (s063c y p).due = (s063c y p).last.plus 15 := by
  simp only [s063b, s063c, date, Day.plus, LawCore.Day.mk.injEq]
  constructor <;> simp <;> omega

/-- The two named periods meet: July 1 is the day after June 30, and January 1
the day after December 31. So with nothing else intervening (the first report
is the last one filed, and the appointment is no later), the second report of a
year starts the day after the first ends, and the next year's first report the
day after the second ends: no day of the year is left out or counted twice. -/
theorem semiannual_periods_meet (y : Nat) (t : Day) :
    (t ≤ date y 7 1 →
      (s063c y { treasurerFiled := t, lastCovered := some (s063b y {}).last }).first
        = (s063b y {}).last.plus 1) ∧
    (t ≤ date (y + 1) 1 1 →
      (s063b (y + 1) { treasurerFiled := t, lastCovered := some (s063c y {}).last }).first
        = (s063c y {}).last.plus 1) := by
  simp only [s063b, s063c, asApplicable, Prior.dayAfterLast, date, Day.plus, Day.le_def,
    LawCore.Day.mk.injEq]
  constructor <;> intro ht <;> simp at ht ⊢ <;> omega

/-- **"January 15" names no year.** Read as January 15 of the same year, the
second report would be due before the period it covers begins (July 1). This is
why `s063c` takes the next year. (Years from 1: a `Day` cannot name a January
before 1 March of year 0.) -/
theorem jan15_same_year_is_too_early (y : Nat) (hy : 1 ≤ y) : date y 1 15 < date y 7 1 := by
  have h := year_is_365_or_366_days y hy
  simp only [date, Day.plus, Day.lt_def, LawCore.Day.mk.injEq] at h ⊢
  simp at h ⊢
  omega

/-- **"As applicable" does not say which first day governs.** A candidate opposed
in a May 3, 2025 election files an eight-day report covering through April 23.
For the July 15 report, "January 1" and "the first day after the period covered
by the last report" are both listed; read as January 1 the report repeats
January 1 – April 23, read as the latest it starts April 24. -/
theorem as_applicable_two_readings :
    let p : Prior := { lastCovered := some (s064c { day := date 2025 5 3 }).last }
    (s064c { day := date 2025 5 3 }).last = date 2025 4 23 ∧
    (s063b 2025 p).first = date 2025 4 24 ∧
    date 2025 1 1 < (s063b 2025 p).first := by
  decide

/-! ### The opposed candidate's reports, § 254.064(b)–(c) -/

/-- `covers` as a proposition, for `omega`. -/
theorem covers_eq (r : Report) (x : Day) :
    r.covers x = decide (r.first.n ≤ x.n ∧ x.n ≤ r.last.n) := by
  simp [Report.covers, Day.le_def]

/-- The 30-day and 8-day periods leave no gap and do not overlap: from the
first day of the (b) period through the 10th day before election day, every day
is covered by exactly one of them (40th day, then 39th). -/
theorem b_and_c_partition (e : Election) (h : 40 ≤ e.day.n) (x : Day)
    (h₁ : (s064b e).first ≤ x) (h₂ : x ≤ (s064c e).last) :
    (s064b e).covers x = !(s064c e).covers x := by
  rw [covers_eq, covers_eq, ← decide_not, decide_eq_decide]
  simp only [s064b, s064c, Day.minus, Day.le_def] at *
  omega

/-- For an opposed candidate who filed no declaration of intent (§ 254.182), every
day from the first day of the (b) period through the 10th day before election
day is covered by exactly one of the two reports § 254.064(a) requires; a
candidate without an opponent on the ballot has none. -/
theorem a_reports_cover_once (e : Election) (h : 40 ≤ e.day.n) (hd : e.declared = false) (x : Day)
    (h₁ : (s064b e).first ≤ x) (h₂ : x ≤ (s064c e).last) :
    (e.opposed = true → ((s064a e).filter (·.covers x)).length = 1) ∧
    (e.opposed = false → s064a e = []) := by
  have hp := b_and_c_partition e h x h₁ h₂
  constructor
  · intro ho
    have hr : s064a e = [s064b e, s064c e] := by simp [s064a, s181a, s183b, ho, hd]
    rw [hr]
    cases hc : (s064c e).covers x <;> simp_all [List.filter]
  · intro ho
    simp [s064a, ho]

/-- Each report is due after its period closes: 10 days after under (b), and
only 2 days after under (c) and (e). -/
theorem due_after_close (e : Election) (runoff : Day) (h : 40 ≤ e.day.n) (hr : 10 ≤ runoff.n) :
    (s064b e).due = (s064b e).last.plus 10 ∧ (s064c e).due = (s064c e).last.plus 2 ∧
    (s064e e.day runoff).due = (s064e e.day runoff).last.plus 2 := by
  simp only [s064b, s064c, s064e, Day.minus, Day.plus, LawCore.Day.mk.injEq]
  omega

/-- **The runoff period does not overlap the eight-day period; it begins the next
day.** The eight-day report covers through the 10th day before the main
election; the runoff report covers from the 9th. Every day from the 39th day
before the main election through the 10th day before the runoff is covered by
exactly one of the two. -/
theorem c_and_runoff_partition (e : Election) (runoff : Day) (h : 40 ≤ e.day.n) (x : Day)
    (h₁ : (s064c e).first ≤ x) (h₂ : x ≤ (s064e e.day runoff).last) :
    (s064c e).covers x = !(s064e e.day runoff).covers x := by
  rw [covers_eq, covers_eq, ← decide_not, decide_eq_decide]
  simp only [s064c, s064e, Day.minus, Day.le_def] at *
  omega

/-- The runoff report reaches back over the main election: its period includes
main election day and the nine days before it, which no report under (b) or (c)
covers. -/
theorem runoff_covers_main_election_day (e : Election) (runoff : Day) (h : 40 ≤ e.day.n)
    (hr : e.day.plus 10 ≤ runoff) :
    (s064e e.day runoff).covers e.day = true ∧ (s064b e).covers e.day = false ∧
    (s064c e).covers e.day = false := by
  simp only [covers_eq, decide_eq_true_eq, decide_eq_false_iff_not, s064b, s064c, s064e,
    Day.minus, Day.plus, Day.le_def] at *
  omega

/-- **The eight-day period can cover the same days as a semiannual period.**
(c) fixes the first day at the 39th day before election day, with no "first day
after the period covered by the last report" alternative, and § 254.063(c) fixes the last day at
December 31. For an election on January 28, 2025 the eight-day report covers
December 20, 2024 – January 18, 2025. The 30-day report covered through
December 19, so the semiannual report due January 15, 2025 covers December 20 –
December 31, 2024: the same twelve days, in two reports. Section 254.064(a)
requires its reports "in addition to other required reports" and neither
section says how the shared days are reported. -/
theorem semiannual_and_eight_day_overlap :
    let e : Election := { day := date 2025 1 28 }
    let semi := s063c 2024 { lastCovered := some (s064b e).last }
    (s064b e).last = date 2024 12 19 ∧
    (s064c e).first = date 2024 12 20 ∧ (s064c e).last = date 2025 1 18 ∧
    semi.first = date 2024 12 20 ∧
    semi.covers (date 2024 12 31) = true ∧
    (s064c e).covers (date 2024 12 31) = true := by
  decide

/-- **Under the latest-day reading a semiannual period can be empty.** For a
January 20, 2025 election, the eight-day report is due January 12, 2025 and
covers through January 10, 2025. It is the last report due before the
semiannual report due January 15, 2025, so that report's first day is
January 11, 2025 — after its last day, December 31, 2024. Neither section says
whether a report with an empty period is still due. -/
theorem semiannual_period_can_be_empty :
    let e : Election := { day := date 2025 1 20 }
    let semi := s063c 2024 { lastCovered := some (s064c e).last }
    (s064c e).last = date 2025 1 10 ∧ (s064c e).due = date 2025 1 12 ∧
    (s064c e).due < semi.due ∧
    semi.first = date 2025 1 11 ∧ semi.last < semi.first := by
  decide

/-! ### Late-opposed candidates, § 254.064(d) -/

/-- **(d) reaches back over reported days.** Its first report "begins the day the
candidate's campaign treasurer appointment is filed", with no "first day after
the period covered by the last report" alternative such as (b) has. A candidate who appointed a
treasurer on January 10, 2024 and becomes opposed on October 1, 2025, during
the eight-day period of the November 4, 2025 election, files a first report
covering January 10, 2024 – October 25, 2025, which includes June 30, 2025,
already covered by the report due July 15, 2025. A reader might supply (b)'s
alternative by analogy; the words of (d) do not. -/
theorem d_reaches_back :
    let p : Prior := { treasurerFiled := date 2024 1 10 }
    let e : Election := { day := date 2025 11 4, prior := p }
    s064d e (date 2025 10 1) =
        .report { first := date 2024 1 10, last := date 2025 10 25,
                  due := date 2025 10 27 } ∧
    (s063b 2025 p).covers (date 2025 6 30) = true := by
  decide

/-- **Two reports cover the day a person becomes opposed.** For the November 4,
2025 election, a person opposed from October 1, 2025 is inside the eight-day
period, due October 27, 2025; the semiannual report for the second half of
2025, due January 15, 2026, also covers October 1. (d) says "the report
covering the period" without saying which; `s064d` takes the eight-day one. -/
theorem d_two_reports_cover_the_day :
    let e : Election := { day := date 2025 11 4 }
    let x := date 2025 10 1
    (s064c e).covers x = true ∧ (s063c 2025 {}).covers x = true ∧
    (s064c e).due = date 2025 10 27 ∧ (s063c 2025 {}).due = date 2026 1 15 := by
  decide

/-- **(d) in the last nine days: two readings.** For the November 4, 2025
election, a person who becomes opposed on October 30, 2025 is past every (b)
and (c) period. Reading A: "the period" refers back to "a reporting period
prescribed by Subsection (b) or (c)", so no report qualifies and (d) supplies no
deadline (`s064d` gives `noBOrCPeriod`). Reading B: any report covering the day
qualifies; the semiannual report covers October 30 and is due January 15, 2026,
and with a December 13, 2025 runoff the (e) report also covers it, due
December 5, 2025. The text does not choose; this file does not either. -/
theorem d_last_nine_days_two_readings :
    let e : Election := { day := date 2025 11 4 }
    let x := date 2025 10 30
    let runoff := date 2025 12 13
    (s064b e).covers x = false ∧ (s064c e).covers x = false ∧ s064d e x = .noBOrCPeriod ∧
    (s063c 2025 {}).covers x = true ∧ (s063c 2025 {}).due = date 2026 1 15 ∧
    (s064e e.day runoff).covers x = true ∧ (s064e e.day runoff).due = date 2025 12 5 := by
  decide

/-- If a person not excused by modified reporting becomes opposed during the
eight-day period, (d)'s first report is due on the eight-day report's day and,
when the treasurer appointment came first, covers every day the eight-day report
would have covered. -/
theorem d_report_contains_eight_day_period (e : Election) (x : Day)
    (h₁ : e.day.minus 40 < x) (h₂ : x ≤ e.day.minus 10)
    (ht : e.prior.treasurerFiled ≤ e.day.minus 39) (hm : s181a e = false) :
    ∃ r, s064d e x = .report r ∧ r.due = (s064c e).due ∧
      ∀ y, (s064c e).covers y = true → r.covers y = true := by
  refine ⟨{ first := e.prior.treasurerFiled, last := (s064c e).last, due := (s064c e).due },
    ?_, rfl, ?_⟩
  · simp only [s064d, hm, Bool.false_eq_true, ite_false, covers_eq, decide_eq_true_eq, Day.minus,
      Day.le_def, Day.lt_def] at *
    split
    · omega
    · split
      · rfl
      · simp only [s064c, Day.minus] at *
        omega
  · intro y hy
    simp only [covers_eq, decide_eq_true_eq, s064c, Day.minus, Day.le_def] at *
    omega

/-! ### Worked cases -/

-- November 4, 2025: the 30-day report is due October 5 and covers through
-- September 25; the 8-day report is due October 27 and covers September 26 –
-- October 25.
example : s064b { day := date 2025 11 4 } =
    { first := longBefore, last := date 2025 9 25, due := date 2025 10 5 } ∧
    s064c { day := date 2025 11 4 } =
    { first := date 2025 9 26, last := date 2025 10 25,
      due := date 2025 10 27 } := by
  decide

-- A May 2, 2026 election with a runoff on June 13, 2026: the runoff report
-- covers April 23 – June 3 and is due June 5.
example : s064e (date 2026 5 2) (date 2026 6 13) =
    { first := date 2026 4 23, last := date 2026 6 3,
      due := date 2026 6 5 } := by
  decide

-- 2024 is a leap year (366 days, January 1 to December 31 inclusive); the
-- second report is still due 15 days after December 31.
example : daysBetween (date 2024 1 1) (date 2024 12 31) + 1 = 366 ∧
    daysBetween (s063c 2024 {}).last (s063c 2024 {}).due = 15 := by
  decide

/-! ### Modified reporting, §§ 254.181–254.184 -/

-- Declared, and took and spent $300: no 30-day, 8-day, (d) or runoff report.
#guard
  let e : Election :=
    { day := date 2025 11 4, declared := true,
      money := [{ day := date 2025 9 1, contributions := 30000, expenditures := 30000 }] }
  s064a e = [] && s064d e (date 2025 10 1) = .excused && runoffReports e (date 2025 12 13) = []

-- $500 exactly does not exceed; nor does $600 spent of which $100 was the filing fee.
#guard !s181b [{ day := date 2025 9 1, contributions := 50000 }] &&
  !s181b [{ day := date 2025 9 1, expenditures := 60000, filingFee := 10000 }] &&
  s181b [{ day := date 2025 9 1, expenditures := 60000 }]

-- Exceeded on Monday, October 6, 2025, the last day for the 30-day report
-- (October 5 is a Sunday): the regular reports are due (§ 254.183(a)).
#guard
  let e : Election :=
    { day := date 2025 11 4, declared := true,
      money := [{ day := date 2025 10 6, expenditures := 60000 }] }
  s064a e = [s064b e, s064c e]

-- Exceeded on October 10, 2025, over two days' spending: a 48-hour report
-- through that day, then the eight-day report from October 11.
#guard
  let e : Election :=
    { day := date 2025 11 4, declared := true,
      prior := { treasurerFiled := date 2025 8 1 },
      money := [{ day := date 2025 10 10, expenditures := 30000 },
                { day := date 2025 9 1, expenditures := 30000 }] }
  s064a e = [{ first := date 2025 8 1, last := date 2025 10 10, due := date 2025 10 12 },
             { first := date 2025 10 11, last := date 2025 10 25, due := date 2025 10 27 }]

-- Exceeded on October 30, 2025, after both deadlines: the 48-hour report alone,
-- and the runoff report begins October 31.
#guard
  let e : Election :=
    { day := date 2025 11 4, declared := true,
      money := [{ day := date 2025 10 30, contributions := 60000 }] }
  s064a e = [{ first := longBefore, last := date 2025 10 30, due := date 2025 11 1 }] &&
  runoffReports e (date 2025 12 13) =
    [{ first := date 2025 10 31, last := date 2025 12 3, due := date 2025 12 5 }]

/-! ## Weekends and holidays (§ 1.006) -/

/-- The report is never due earlier for § 1.006. -/
theorem Report.due_le_dueOn (holiday : Holidays) (r : Report) : r.due ≤ r.dueOn holiday :=
  LawCore.Day.le_rollPast _ _ _

/-- 15 January 2028 is a Saturday and Monday the 17th is Martin Luther King, Jr. Day,
a national holiday: the semiannual report is timely on Tuesday the 18th. -/
example : Report.dueOn (· == date 2028 1 17)
    { first := date 2027 7 1, last := date 2027 12 31, due := date 2028 1 15 }
    = date 2028 1 18 := by decide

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

/-- `s183b`. -/
def firstReportForModified : OpenQuestion where
  sections := [(.EL, "254.183"), (.EL, "254.064"), (.EL, "254.063"), (.EL, "1.006")]
  question := "In § 254.183(b), is \"the filing deadline ... for the first report required to be \
    filed under the appropriate subchapter\" the deadline of the first pre-election report that \
    modified reporting excused, or of any earlier report under the subchapter, such as a \
    semiannual one? And is it the day as extended by § 1.006(a)?"
  assumed := "The deadline of the § 254.064(b) 30-day report, as extended by § 1.006(a) \
    (`s183b`)."

/-- `s183d`, hence `s064a`, `runoffReports`. -/
def nothingLeftAfterMaximum : OpenQuestion where
  sections := [(.EL, "254.183"), (.EL, "254.064")]
  question := "When the report filed under § 254.183(b) already covers every day of a later \
    pre-election or runoff report (the maximum was exceeded on or after that report's last day), \
    is the later report still owed by its deadline?"
  assumed := "No: a report with no day left in its period is not listed (`s183d`)."

/-- `exceededOn`, `runoffReports`. -/
def maximumAndRunoff : OpenQuestion where
  sections := [(.EL, "254.181"), (.EL, "254.183"), (.EL, "254.064")]
  question := "Is a runoff part of \"the election\" for the $500 maximum of §§ 254.181-254.183 \
    and the declaration of § 254.182, or a separate election with its own maximum?"
  assumed := "Part of the same election: one declaration and one $500 maximum cover the main \
    election and the runoff (`exceededOn`, `runoffReports`)."

theorem firstReportForModified_settled : Settled firstReportForModified := sorry
theorem nothingLeftAfterMaximum_settled : Settled nothingLeftAfterMaximum := sorry
theorem maximumAndRunoff_settled : Settled maximumAndRunoff := sorry
theorem whichFirstDayApplies_settled : Settled whichFirstDayApplies := sorry

def januaryFifteenYear_statute : StatuteAnswer januaryFifteenYear where
  citation := "Tex. Elec. Code § 254.063(c)"
  code := .EL
  sect := "254.063"
  words := "The second report shall be filed not later than January 15. The report covers the period \
    beginning July 1, the day the candidate's campaign treasurer appointment is filed, or the \
    first day after the period covered by the last report required to be filed under this \
    subchapter, as applicable, and continuing through December 31."
  holding := "January 15 of the following year. The report covers activity through December 31, so it \
    cannot be due on the January 15 before that period ends. The next January 15 is the only \
    one that fits."
  changed := false

theorem afterAReportingPeriod_settled : Settled afterAReportingPeriod := sorry
theorem whichReportCoversThePeriod_settled : Settled whichReportCoversThePeriod := sorry
theorem dReportEndDay_settled : Settled dReportEndDay := sorry

end CaseLaw

end TxLaw.Rules.EL.CampaignReportSchedule
