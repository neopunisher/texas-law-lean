import TxLaw.Rules.Core

/-!
# Election Code § 85.001: the period for early voting by personal appearance

Written from the official text as downloaded (current through the 89th
Legislature, 2025): types, then the text clause by clause, then what follows
from it.

The section on disk carries **two versions** of (a) and of (e). The prior
versions run from the 17th (a) or 12th (e) day before election day through the
fourth day before; the versions as amended by Acts 2025, 89th Leg., R.S.,
ch. 1184 (S.B. 2753), § 15 run from the 12th (a) or ninth (e) day before
through the day before, "and include[s] Saturdays, Sundays, and holidays". The
compiler's notes in the downloaded page say the
prior text "Applies to elections ordered before the date the Secretary of State
issues the report required by" § 32 of that Act, and the amended text to
elections ordered on or after it. That date is not in the corpus, so here it is
an input (`version`), and both versions are modelled side by side.

What is modelled: the first and last day of the period under (a), (b) and (e);
the weekend and holiday roll of (c); the authority's later date under (d);
how long each period is under each version; which version an election gets.

Stated rather than settled: the versions give different periods for the same
election day (`versions_differ`), and two elections on the same day can get
different periods according to when they were ordered (`ordering_date_decides`);
(b) and (e) both reach a special legislative runoff resulting from a May
election and give different first days (`b_and_e_both_reach_a_may_runoff`);
(c) names only (a) and (b), so a period under (e) can begin on a state holiday
(`c_does_not_reach_e`); and (c) can cut the weekend out of an amended period
that (a) says "includes Saturdays, Sundays, and holidays"
(`roll_shortens_amended_period`).

Not modelled: which days are "legal state holidays" (an input; the code does
not define the phrase, and § 1.006(f)(2) defines only "state holiday", as
Gov't Code § 662.003(b)(1)–(6); the worked cases read the two alike, a choice); whether it is in
fact "not possible" to begin on the prescribed date under (d) (the authority's
date is an input); days and hours of voting within the period (§§ 85.005,
85.006); the dates of elections and runoffs themselves (§ 41.001 and others).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.EL.EarlyVotingPeriod

/-! ## 1. Types

Dates are `Day`s (`date 2026 11 3`). -/

/-- Which text of (a) and (e) governs. -/
inductive Version where
  /-- The text "prior to the amendments made by" S.B. 2753, § 15. -/
  | prior
  /-- The text "as amended by" S.B. 2753, § 15. -/
  | amended
  deriving DecidableEq, Repr

/-- The facts § 85.001 asks about an election. -/
structure Election where
  /-- "election day", from which (a), (b) and (e) all count. -/
  day : Day
  /-- (b): "a special runoff election for the office of state senator or state
  representative". -/
  specialLegislativeRunoff : Bool := false
  /-- (b): "a runoff primary election". -/
  runoffPrimary : Bool := false
  /-- (e): "an election held on the uniform election date in May". -/
  mayUniformDate : Bool := false
  /-- (e): "any resulting runoff election" of an election on the May uniform date. -/
  mayResultingRunoff : Bool := false
  /-- (d): "the earliest date practicable after the prescribed date as set by
  the authority ordering the election", if the authority set one because it was
  "not possible to begin early voting by personal appearance on the prescribed date". -/
  authoritySetStart : Option Day := none
  deriving DecidableEq, Repr

/-- A period of early voting: its first and last day, both included. -/
structure Period where
  /-- First day of early voting: (a), (b) or (e), after (c) and (d). -/
  first : Day
  /-- Last day of early voting: (a) or (e). -/
  last : Day
  deriving DecidableEq, Repr

/-- Calendar days in the period, counting both ends. -/
def Period.length (p : Period) : Nat := daysBetween p.first (p.last.plus 1)

/-! ## 2. The text, clause by clause -/

/-- (a): the period "begins on the 17th day before election day" (prior) or
"begins on the 12th day before election day" (amended). -/
def aFirst : Version → Day → Day
  | .prior, e => e.minus 17
  | .amended, e => e.minus 12

/-- (a): the period "continues through the fourth day before election day"
(prior) or "continues through the day before election day" (amended). -/
def aLast : Version → Day → Day
  | .prior, e => e.minus 4
  | .amended, e => e.minus 1

/-- (b): "For a special runoff election for the office of state senator or
state representative or for a runoff primary election". -/
def b (el : Election) : Bool := el.specialLegislativeRunoff || el.runoffPrimary

/-- (b): "the period begins on the 10th day before election day". The same
under both versions. -/
def bFirst (e : Day) : Day := e.minus 10

/-- (c)'s test of a day: "a Saturday, Sunday, or legal state holiday".
`holidays` lists the legal state holidays. (c) does not name national holidays,
as § 1.006(a) does. -/
def closed (holidays : List Day) (x : Day) : Bool :=
  isSaturday x || isSunday x || holidays.contains x

/-- (c): "the next regular business day" after `x`.

**A choice:** a regular business day is a day that is not a Saturday, Sunday or
legal state holiday; the code does not define the phrase. The search looks
`within` days ahead so that it stops. -/
def nextRegularBusinessDay (holidays : List Day) (x : Day) (within : Nat) : Day :=
  (x.plus 1).rollPast (closed holidays) within

/-- (c): "If the date prescribed by Subsection (a) or (b) for beginning the
period is a Saturday, Sunday, or legal state holiday, the early voting period
begins on the next regular business day." -/
def c (holidays : List Day) (x : Day) : Day :=
  if closed holidays x then nextRegularBusinessDay holidays x 14 else x

/-- (d): if it is "not possible to begin early voting by personal appearance on
the prescribed date", the period begins "on the earliest date practicable after
the prescribed date as set by the authority ordering the election".

**A choice:** the authority's date counts only if it is after the prescribed
date, as (d) requires; and the prescribed date is the one left after (c). -/
def d (prescribed : Day) (set : Option Day) : Day :=
  match set with
  | some s => if prescribed < s then s else prescribed
  | none => prescribed

/-- (e): "For an election held on the uniform election date in May and any
resulting runoff election". -/
def e (el : Election) : Bool := el.mayUniformDate || el.mayResultingRunoff

/-- (e): the period "begins on the 12th day before election day" (prior) or
"begins on the ninth day before election day" (amended). -/
def eFirst : Version → Day → Day
  | .prior, x => x.minus 12
  | .amended, x => x.minus 9

/-- (e): it "continues through the fourth day before election day" (prior) or
"continues through the day before election day" (amended). -/
def eLast : Version → Day → Day
  | .prior, x => x.minus 4
  | .amended, x => x.minus 1

/-- The period § 85.001 gives an election.

**Choices:**
* (e) is applied whole when it applies, even to an election (b) also names;
  see `b_and_e_both_reach_a_may_runoff`. (e) is the only subsection that states
  both ends of the period for the elections it names.
* (b) sets only the first day; the last day is (a)'s, which (a)'s "except as
  otherwise provided by this section" leaves standing.
* (c) is applied to the first day under (a) or (b) only, as it says; see
  `c_does_not_reach_e`. -/
def period (holidays : List Day) (v : Version) (el : Election) : Period :=
  if e el then ⟨d (eFirst v el.day) el.authoritySetStart, eLast v el.day⟩
  else if b el then ⟨d (c holidays (bFirst el.day)) el.authoritySetStart, aLast v el.day⟩
  else ⟨d (c holidays (aFirst v el.day)) el.authoritySetStart, aLast v el.day⟩

/-- Which version governs, from the compiler's notes to (a) and (e): the prior
text for "elections ordered before the date the Secretary of State issues the
report required by" S.B. 2753, § 32; the amended text for those "ordered on or
after" it. `reportIssuedOn` is `none` while no report has issued. -/
def version (reportIssuedOn : Option Day) (orderedOn : Day) : Version :=
  match reportIssuedOn with
  | some r => if r ≤ orderedOn then .amended else .prior
  | none => .prior

/-! ## 3. Statements and proofs -/

/-- Every section read. Only § 85.001 is formalized; § 1.006 and Gov't Code
§ 662.003 say what a state holiday is; §§ 2.025, 41.001, 41.007, 203.004 and
203.013 fix the election and runoff dates the witnesses use; the rest were read
for context. -/
def cites : List (Code × String) :=
  [(.EL, "85.001"), (.EL, "1.006"), (.EL, "2.025"), (.EL, "41.001"), (.EL, "41.007"),
   (.EL, "85.005"), (.EL, "85.006"), (.EL, "203.004"), (.EL, "203.013"),
   (.GV, "662.003")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Rolling the first day, (c) -/

/-- The search for the next regular business day always moves forward. -/
theorem next_after (holidays : List Day) (x : Day) (w : Nat) :
    x < nextRegularBusinessDay holidays x w :=
  Nat.lt_of_lt_of_le (Nat.lt_succ_self x.n) (Day.le_rollPast _ _ _)

/-- With no holidays, (c) moves a Saturday two days and a Sunday one, and
leaves a weekday alone. -/
theorem c_without_holidays (x : Day) :
    c [] x = if isSaturday x then x.plus 2 else if isSunday x then x.plus 1 else x := by
  have hc : closed [] = isWeekend := by
    funext y
    have : y.weekday < 7 := Nat.mod_lt _ (by decide)
    rw [Bool.eq_iff_iff]
    simp only [closed, isSaturday, isSunday, isWeekend, List.contains_nil, Bool.or_false,
      Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq]
    omega
  have hw : (x.plus 1).weekday = (x.weekday + 1) % 7 := weekday_plus x 1
  have hx : x.weekday < 7 := Nat.mod_lt _ (by decide)
  unfold c nextRegularBusinessDay
  rw [hc, show (14 : Nat) = 11 + 3 from rfl, rollPast_isWeekend]
  simp only [isWeekend, isSaturday, isSunday, hw, beq_iff_eq, decide_eq_true_eq]
  repeat' split
  all_goals first | rfl | omega

/-- With no holidays, a period begun under (c) begins on a weekday. -/
theorem c_lands_on_weekday (x : Day) : closed [] (c [] x) = false := by
  have h2 := weekday_plus x 2
  have h1 := weekday_plus x 1
  have hx : x.weekday < 7 := Nat.mod_lt _ (by decide)
  rw [c_without_holidays]
  simp only [closed, isSaturday, isSunday, List.contains_nil, Bool.or_false, beq_iff_eq,
    Bool.or_eq_false_iff, beq_eq_false_iff_ne, ne_eq]
  repeat' split
  all_goals omega

/-- Neither (c) nor (d) ever moves the first day earlier than (a) or (b) put it. -/
theorem first_not_before_prescribed (holidays : List Day) (v : Version) (el : Election)
    (hne : e el = false) :
    (if b el then bFirst el.day else aFirst v el.day) ≤ (period holidays v el).first := by
  have hc : ∀ x, x ≤ c holidays x := by
    intro x
    unfold c
    split
    · exact Nat.le_of_lt (next_after holidays x 14)
    · exact Nat.le_refl x.n
  have hd : ∀ x o, x ≤ d x o := by
    intro x o
    cases o with
    | none => exact Nat.le_refl x.n
    | some s => simp only [d, Day.le_def, Day.lt_def]; split <;> omega
  simp only [period, hne]
  split
  · exact Nat.le_trans (hc _) (hd _ _)
  · exact Nat.le_trans (hc _) (hd _ _)

/-- **Under the prior (a), a Tuesday election never starts on the 17th day.**
The 17th day before a Tuesday is a Saturday, so (c) always moves it, to the
Monday 15 days before when no holiday intervenes. Every November uniform
election date (§ 41.001(a)(3)) is a Tuesday. -/
theorem prior_tuesday_start (x : Day) (hTue : x.weekday = 1) (h : 17 ≤ x.n) :
    closed [] (aFirst .prior x) = true ∧ c [] (aFirst .prior x) = x.minus 15 := by
  have hSat : isSaturday (x.minus 17) = true := by
    simp only [isSaturday, Day.weekday, Day.minus, beq_iff_eq] at *
    omega
  refine ⟨by simp [aFirst, closed, hSat], ?_⟩
  rw [c_without_holidays]
  simp only [aFirst, hSat, ite_true]
  simp only [Day.plus, Day.minus, LawCore.Day.mk.injEq]
  omega

/-! ### The two versions -/

/-- Lengths before any roll under (c) or date under (d), for an election day far
enough from the first `Day` that nothing is cut short: the amendment shortened the
general period from 14 calendar days to 12, lengthened the runoff period of (b)
from 7 to 10 (it keeps the 10th-day start and takes (a)'s end, now the day
before election day rather than the fourth), and left the May period of (e) at
9 days, moved three days later at both ends. -/
theorem lengths (x : Day) (h : 17 ≤ x.n) :
    (Period.mk (aFirst .prior x) (aLast .prior x)).length = 14 ∧
    (Period.mk (aFirst .amended x) (aLast .amended x)).length = 12 ∧
    (Period.mk (bFirst x) (aLast .prior x)).length = 7 ∧
    (Period.mk (bFirst x) (aLast .amended x)).length = 10 ∧
    (Period.mk (eFirst .prior x) (eLast .prior x)).length = 9 ∧
    (Period.mk (eFirst .amended x) (eLast .amended x)).length = 9 := by
  simp only [Period.length, aFirst, aLast, bFirst, eFirst, eLast, daysBetween, Day.plus, Day.minus]
  omega

/-- **The versions give different periods for one election.** The general
election on Tuesday, 3 November 2026: under the prior (a) the 17th day before
is Saturday 17 October, so (c) opens voting Monday 19 October through Friday
30 October; under the amended (a), Thursday 22 October through Monday
2 November. -/
theorem versions_differ :
    period [] .prior { day := date 2026 11 3 } = ⟨date 2026 10 19, date 2026 10 30⟩ ∧
    period [] .amended { day := date 2026 11 3 } = ⟨date 2026 10 22, date 2026 11 2⟩ := by
  decide

/-- **Two elections held the same day can have different periods.** Which text
applies turns on when each was ordered relative to a report date that is not on
disk. Ordered the day before the report issues: prior text; ordered the day it
issues: amended text. -/
theorem ordering_date_decides :
    ∃ (r : Day) (el : Election),
      period [] (version (some r) (r.minus 1)) el ≠ period [] (version (some r) r) el :=
  ⟨date 2026 3 2, { day := date 2026 11 3 }, by decide⟩

/-! ### Where the subsections meet -/

/-- **(b) and (e) both reach one election and give different first days.** A
special election to fill a vacancy in the legislature falls on a uniform date
(§ 203.004(a)), such as Saturday 1 May 2027 (§ 41.001(a)(1)). Its runoff is
held 70 to 77 days after the final canvass (§ 2.025(d)); with the canvass
completed between 6 and 13 May 2027, Thursday 22 July 2027 is in that window.
That runoff is "a special runoff election for the office of ... state
representative" under (b) and a "resulting runoff election" under (e). (b)
opens voting Monday 12 July (10th day before); (e) Saturday 10 July (12th,
prior) or Tuesday 13 July (ninth, amended). Neither subsection yields to the
other in terms; each is specific in its own way (office against date), so this
is recorded, not announced as a defect. `period` applies (e). The first days
differ for every election day, not only this one: 10 is neither 12 nor 9. -/
theorem b_and_e_both_reach_a_may_runoff :
    let el : Election := { day := date 2027 7 22, specialLegislativeRunoff := true,
                           mayResultingRunoff := true }
    b el = true ∧ e el = true ∧
      bFirst el.day = date 2027 7 12 ∧
      eFirst .prior el.day = date 2027 7 10 ∧
      eFirst .amended el.day = date 2027 7 13 := by
  decide

/-- **(c) does not reach (e).** (c) moves a first day "prescribed by Subsection
(a) or (b)"; (e) prescribes its own. The May uniform election on Saturday
3 May 2025 (§ 41.001(a)(1)) was ordered before S.B. 2753 took effect
(1 September 2025, per the history line), so before any report that Act
requires, and had the prior period; its (e) first day, the 12th day
before, is Monday 21 April 2025, San Jacinto Day, a state holiday (Gov't Code
§ 662.003(b)(3), § 1.006(f)(2)). Nothing in the section moves that start,
though (c) would move the same day to Tuesday 22 April had (a) or (b)
prescribed it. Whether (c)'s omission of (e) was meant is not said. (A May
uniform election is on a Saturday, so its (e) start is a Monday under the prior
text and a Thursday under the amended one: only a holiday can be in issue.) -/
theorem c_does_not_reach_e :
    closed [date 2025 4 21]
        (period [date 2025 4 21] .prior { day := date 2025 5 3, mayUniformDate := true }).first
      = true ∧
    c [date 2025 4 21] (date 2025 4 21) = date 2025 4 22 := by
  decide

/-- **(c) can take the weekend out of an amended period.** The amended (a) says
the period "includes Saturdays, Sundays, and holidays"; but when its 12th day
before falls on a Saturday, (c) opens voting on the Monday, and the period is
10 days, not 12. Not a defect: (a) is "except as otherwise provided by this
section", and (c) is such a provision. -/
theorem roll_shortens_amended_period (x : Day) (h : 12 ≤ x.n)
    (hSat : isSaturday (x.minus 12) = true) :
    (period [] .amended { day := x }).length = 10 := by
  simp only [period, e, b, Bool.or_false, Bool.false_eq_true, ite_false, d, aFirst, aLast,
    Period.length]
  rw [c_without_holidays]
  simp only [hSat, ite_true]
  simp only [daysBetween, Day.plus, Day.minus]
  omega

/-! ### Worked cases -/

-- The May 2027 uniform election date is Saturday, 1 May 2027 (§ 41.001(a)(1)).
-- Prior (e): Monday 19 April through Tuesday 27 April.
example : period [] .prior { day := date 2027 5 1, mayUniformDate := true }
    = ⟨date 2027 4 19, date 2027 4 27⟩ := by decide
-- Amended (e): Thursday 22 April through Friday 30 April.
example : period [] .amended { day := date 2027 5 1, mayUniformDate := true }
    = ⟨date 2027 4 22, date 2027 4 30⟩ := by decide
-- A runoff primary on Tuesday 26 May 2026, prior text: (b) opens Saturday
-- 16 May, (c) moves it to Monday 18 May; (a) closes Friday 22 May.
example : period [] .prior { day := date 2026 5 26, runoffPrimary := true }
    = ⟨date 2026 5 18, date 2026 5 22⟩ := by decide
-- An election on Tuesday 8 December 2026, amended text (the date is only an
-- illustration of (c); it is not a uniform date, and a runoff would be on a
-- Saturday under § 2.025(a)): the 12th day before is Thanksgiving, 26 November,
-- a national holiday but not a state holiday under § 1.006(f)(2).
-- **A choice:** "legal state holiday" in (c) is read as § 1.006(f)(2)'s "state
-- holiday", so only the Friday after Thanksgiving is listed and (c) leaves the
-- Thursday alone ...
example : period [date 2026 11 27] .amended { day := date 2026 12 8 }
    = ⟨date 2026 11 26, date 2026 12 7⟩ := by decide
-- ... whereas if Thanksgiving were a "legal state holiday" the period would open
-- Monday 30 November, past the state holiday on Friday 27 November and the weekend.
example : period [date 2026 11 26, date 2026 11 27] .amended { day := date 2026 12 8 }
    = ⟨date 2026 11 30, date 2026 12 7⟩ := by decide
-- (d): the authority may set a later start; it may not set an earlier one.
example : period [] .amended { day := date 2026 11 3, authoritySetStart := some (date 2026 10 26) }
    = ⟨date 2026 10 26, date 2026 11 2⟩ := by decide
example : period [] .amended { day := date 2026 11 3, authoritySetStart := some (date 2026 10 20) }
    = ⟨date 2026 10 22, date 2026 11 2⟩ := by decide

namespace CaseLaw

/-- `period` applies (e) to a runoff (b) also names (`b_and_e_both_reach_a_may_runoff`). -/
def bOrEGoverns : OpenQuestion where
  sections := [(.EL, "85.001")]
  question := "When an election is both a special legislative runoff or runoff primary under \
    § 85.001(b) and a runoff resulting from a May uniform-date election under (e), which \
    subsection fixes the early voting period?"
  assumed := "(e) governs, both ends of the period (`period`)."

/-- `period` takes the last day of a (b) period from (a); `lengths` depends on it. -/
def bLastDay : OpenQuestion where
  sections := [(.EL, "85.001")]
  question := "§ 85.001(b) states only when the runoff period begins; does it end on the day \
    (a) gives (the fourth day before election day, or under the amended text the day before)?"
  assumed := "Yes: (b) sets only the first day and the last day is (a)'s (`period`, `aLast`)."

/-- `nextRegularBusinessDay` and `c` depend on this. -/
def regularBusinessDay : OpenQuestion where
  sections := [(.EL, "85.001")]
  question := "What is a \"regular business day\" under § 85.001(c)?"
  assumed := "Any day that is not a Saturday, Sunday or legal state holiday \
    (`closed`, `nextRegularBusinessDay`)."

/-- The holiday list given to `c` in the Thanksgiving worked cases depends on this. -/
def legalStateHoliday : OpenQuestion where
  sections := [(.EL, "85.001"), (.EL, "1.006"), (.GV, "662.003")]
  question := "Is a \"legal state holiday\" under § 85.001(c) the same as a \"state holiday\" \
    under § 1.006(f)(2) (Gov't Code § 662.003(b)(1)-(6)), so that a national holiday such as \
    Thanksgiving does not move the first day?"
  assumed := "Yes: only § 662.003(b)(1)-(6) days are listed as holidays in the worked cases."

/-- `d` and `period` depend on this. -/
def dPrescribedDate : OpenQuestion where
  sections := [(.EL, "85.001")]
  question := "Under § 85.001(d), is \"the prescribed date\" the first day after any move \
    under (c), and does an authority's date that is not after it have any effect?"
  assumed := "The prescribed date is the one left after (c), and the authority's date counts \
    only if later than it (`d`, `period`)."

/-- `period` and `c_does_not_reach_e` depend on this. -/
def cReachesE : OpenQuestion where
  sections := [(.EL, "85.001")]
  question := "Does § 85.001(c)'s weekend and holiday roll apply to a first day prescribed by \
    (e), though (c) names only Subsections (a) and (b)?"
  assumed := "No: (c) is applied only to first days under (a) or (b) (`period`)."

theorem bOrEGoverns_settled : Settled bOrEGoverns := sorry

def bLastDay_statute : StatuteAnswer bLastDay where
  citation := "Tex. Elec. Code § 85.001(a)-(b)"
  code := .EL
  sect := "85.001"
  words := "continues through the fourth day before election day, except as otherwise provided by this \
    section ... For a special runoff election for the office of state senator or state \
    representative or for a runoff primary election, the period begins on the 10th day before \
    election day."
  holding := "Yes. (a) fixes both ends 'except as otherwise provided by this section', and (b) provides \
    otherwise only for the day the period begins. So (a)'s last day stands: the fourth day \
    before election day, or the day before under the amended text. This does not decide the \
    separate overlap of (b) with (e)."
  changed := false

theorem regularBusinessDay_settled : Settled regularBusinessDay := sorry
theorem legalStateHoliday_settled : Settled legalStateHoliday := sorry
theorem dPrescribedDate_settled : Settled dPrescribedDate := sorry
theorem cReachesE_settled : Settled cReachesE := sorry

end CaseLaw

end TxLaw.Rules.EL.EarlyVotingPeriod
