import TxLaw.Rules.Core

/-!
# Family Code §§ 153.312, 153.313: the standard possession schedule by distance

Written from the official text as downloaded (current through 2025), in three passes:

1. **Types** – the facts the sections ask about: distances, a calendar month, a
   summer (school dismissed and resumed), periods of possession, notices.
2. **The text, clause by clause** – one definition per subdivision, named
   `s312_a1`, `s312_b2A`, `s313_3B` … after the section and subdivision.
3. **Statements and proofs** – what follows from the text as written.

Time. Almost every period here begins and ends "at 6 p.m.", so a period is a
pair of days `[start, stop)` and lasts the days between them. Days are `Day`s
from `TxLaw.Rules.Core`, written `date 2026 7 1`. Hours appear only for the
Thursday and weekend periods.

What follows from the text, proved below:

* The default summer periods computed from their dates agree with the day
  counts the text states, in every year: July 1 to July 31 is 30 days
  (`s312_b2B_is_30_days`), June 15 to July 27 is 42 days (`s313_3B_is_42_days`).
  The farther parent's default starts earlier and also *ends* earlier
  (`farther_default_ends_earlier`).
* The 100-mile threshold partitions distance (`threshold_partitions`). This
  rests on a recorded choice: "the residence of the child" (§ 153.313) is read
  as the same place as "the primary residence of the child" (§ 153.312).
* A month has 4 or 5 Fridays, so the 1st/3rd/5th-Friday rule gives 2 or 3
  weekends, always more than the one-a-month alternative of § 153.313(1)
  (`weekends_per_month`). A fifth-Friday weekend is always followed by the next
  month's first-Friday weekend, seven days later (`fifth_friday_then_first`).
* A noticed summer election under § 153.312(b)(2)(A) or § 153.313(3)(A) can be
  made exactly when the summer leaves room for it (`noticed_election_exists_iff`);
  the text does not say what happens when it does not (`short_summer_no_election`).
  The defaults are fixed by date; unlike the noticed periods they carry no
  school-calendar bound (`default_can_run_past_school`).
* Under § 153.313(4) the managing conservator's second weekend depends on how the
  possessory conservator splits the 42 days (`splitting_changes_mc_weekends`);
  no § 153.312 summer period, noticed or default, exceeds 30 days
  (`s312_b2_periods_at_most_30`), and § 153.312(b)(3) has no two-weekend proviso.
* § 153.312(c) begins "Notwithstanding Section 153.316". This file reads that as
  displacing only the exchange-place terms of § 153.316, so the timeliness rule
  of § 153.316(8) still applies; the choice changes outcomes (`c_notice_choice`).

Written notice. § 153.316(8) makes any written notice timely if received or
postmarked by the time it is due. Every `noticeDay` and `notice` below is the
day the notice counts as given under that rule, which `s316_8_day` computes from
the day received and the postmark (`s316_8_day_spec`). `s312_c` and
`s313_1_election` take the day received and the postmark themselves.

"by April 1" and "by April 15". **A choice:** the named day is not carried past a
weekend or holiday; Gov't Code § 311.014(b) extends "the last day of any
period", and "by April 15" names a date (`april_deadlines_2028_two_answers`).

Not modelled: § 153.311 (mutual agreement); the holiday periods of § 153.314
except the Father's Day window used by § 153.312(b)(4) and § 153.313(5); the
holiday extensions of § 153.315; the alternative times of §§ 153.317 and
153.3171; how distance is measured (the text does not say); the general terms
of § 153.316 except (8) and the designated adult of (6) (part of the facts
`pickUpAndReturn` takes); which conservator has the child at a given hour when
periods conflict (the "supersede" clause of § 153.312(b)); the court's
best-interest finding beyond a yes/no input; the holiday periods that can displace
an "otherwise scheduled" weekend. § 153.313 itself grants no Thursday period.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.StandardPossessionSchedule

/-! ## 1. Types -/

/-- The two conservators the sections speak of. -/
inductive Conservator where
  | possessory | managing
  deriving DecidableEq, Repr

/-- Distances, in feet, so "100 miles or less" and "more than 100 miles" meet exactly.

**A choice:** § 153.312(a) measures to "the primary residence of the child",
§ 153.313 to "the residence of the child". Nothing in the printed text makes these
two places; the definite article most naturally picks the child's one primary
home, and § 153.3101 likewise speaks of where the child "primarily resides". So
one distance serves both sections. (§ 153.313(1) measures a third way, from when
"the parties begin to reside more than 100 miles apart"; see `s313_1_election`.) -/
structure Residence where
  /-- From the possessory conservator's residence to the child's (primary)
  residence. § 153.312(a); § 153.313, opening words. -/
  feetToChild : Nat
  deriving DecidableEq, Repr

/-- A calendar month. Theorems assume `28 ≤ length ≤ 31` and `firstWeekday < 7`. -/
structure Month where
  /-- Days in the month. -/
  length : Nat
  /-- Weekday of the 1st: 0 Monday, 1 Tuesday, …, 4 Friday, …, 6 Sunday. -/
  firstWeekday : Nat
  deriving DecidableEq, Repr

/-- A period of possession beginning at 6 p.m. on day `start` and ending at
6 p.m. on day `stop`. §§ 153.312(b)(2)(A), 153.313(3)(A), (5): "each period of
possession beginning and ending at 6 p.m. on each applicable day". -/
structure Period where
  start : Day
  stop : Day
  deriving DecidableEq, Repr

/-- Length in days. -/
def Period.days (p : Period) : Nat := daysBetween p.start p.stop

/-- The child's summer vacation. §§ 153.312(b)(2)(A), 153.313(3)(A), (5).
"School" is as § 153.3101 defines it. -/
structure Summer where
  /-- The day "the child's school is dismissed for the summer vacation". -/
  dismissed : Day
  /-- The day "school resumes at the end of the summer vacation". -/
  resumes : Day
  deriving DecidableEq, Repr

/-- A summer election: "not more than two separate periods". §§ 153.312(b)(2)(A),
153.313(3)(A), (5). -/
structure Election where
  first : Period
  second : Option Period := none
  deriving DecidableEq, Repr

def Election.periods (e : Election) : List Period := e.first :: e.second.toList

/-! ## 2. The text, clause by clause -/

/-! ### Calendar -/

/-- 6 p.m. is hour 18. -/
def sixPM : Nat := 18

/-- Month `mo` of year `y` as a `Month`. -/
def calMonth (y mo : Nat) : Month := ⟨daysInMonth y mo, (date y mo 1).weekday⟩

/-- An instant, in hours. -/
def at_ (day : Day) (hour : Nat) : Nat := day.n * 24 + hour

/-! ### The threshold -/

def feetPerMile : Nat := 5280

/-- § 153.312(a): "resides 100 miles or less from the primary residence of the child". -/
def s312_applies (r : Residence) : Bool := r.feetToChild ≤ 100 * feetPerMile

/-- § 153.313: "resides more than 100 miles from the residence of the child".
Uses the same distance as § 153.312(a); see the choice recorded on `Residence`. -/
def s313_applies (r : Residence) : Bool := 100 * feetPerMile < r.feetToChild

/-! ### Weekends and Thursdays -/

/-- The day of the month of the first Friday. -/
def firstFriday (m : Month) : Nat := (4 + 7 - m.firstWeekday % 7) % 7 + 1

/-- Every Friday of the month, in order. -/
def fridays (m : Month) : List Nat :=
  ((List.range 5).map fun k => firstFriday m + 7 * k).filter (· ≤ m.length)

/-- § 153.312(a)(1): weekends "beginning at 6 p.m. on the first, third, and fifth
Friday of each month". The Fridays that begin a weekend. -/
def s312_a1 (m : Month) : List Nat :=
  ([0, 2, 4].map fun k => firstFriday m + 7 * k).filter (· ≤ m.length)

/-- § 153.312(a)(1): the weekend runs from 6 p.m. Friday to "6 p.m. on the
following Sunday", two days later. -/
def s312_a1_period (friday : Day) : Period := ⟨friday, friday.plus 2⟩

/-- § 153.312(a)(2): "on Thursdays of each week during the regular school term
beginning at 6 p.m. and ending at 8 p.m., unless the court finds that
visitation under this subdivision is not in the best interest of the child". -/
def s312_a2 (duringRegularSchoolTerm notBestInterestFinding : Bool) : Bool :=
  duringRegularSchoolTerm && !notBestInterestFinding

/-- § 153.313(1), alternative: "not more than one weekend per month". The most
weekends a month can give under each option. -/
def s313_1_weekends (monthly : Bool) (m : Month) : Nat :=
  if monthly then 1 else (s312_a1 m).length

/-! ### Written notice -/

/-- § 153.316(8): written notice "shall be deemed to have been timely made if
received or, if applicable, postmarked before or at the time that notice is due". -/
def s316_8 (received : Day) (postmarked : Option Day) (due : Day) : Bool :=
  received ≤ due || postmarked.any (· ≤ due)

/-- § 153.316(8): the day a written notice counts as given, the postmark day
when that is earlier than the day received. This is what the `noticeDay` and
`notice` arguments below take. A telephonic notice (§ 153.313(1)) has no
postmark. -/
def s316_8_day (received : Day) (postmarked : Option Day) : Day :=
  postmarked.elim received received.earlier

/-- Comparing `s316_8_day` with a due day is the test of § 153.316(8). -/
theorem s316_8_day_spec (received : Day) (postmarked : Option Day) (due : Day) :
    s316_8 received postmarked due = decide (s316_8_day received postmarked ≤ due) := by
  cases postmarked with
  | none => exact Bool.or_false _
  | some p =>
    rw [Bool.eq_iff_iff]
    simp only [s316_8, s316_8_day, Option.any_some, Option.elim_some, Bool.or_eq_true,
      decide_eq_true_eq, Day.le_def, Day.earlier_n]
    omega

/-- § 153.313(1): the possessory conservator "gives the managing conservator
14 days' written or telephonic notice preceding a designated weekend".
**A choice:** the 14 days are counted to the day school recesses for that
weekend, because that is when the alternative weekend begins ("beginning at
6 p.m. on the day school recesses for the weekend"). -/
def s313_1_notice (noticeDay recessDay : Day) : Bool := noticeDay.plus 14 ≤ recessDay

/-- § 153.313(1): the election of the alternative is "by written notice given to
the managing conservator within 90 days after the parties begin to reside more
than 100 miles apart". **A choice:** "within 90 days after" is read as on or
after the day they begin to reside apart and no later than 90 days after it.
**A choice:** the opening of that window is tested on the day the notice is
received, and its close by § 153.316(8) (`s316_8`), which only helps the sender:
a notice mailed before the parties move apart and received after they do is not
made early by its postmark. -/
def s313_1_election (movedApart received : Day) (postmarked : Option Day := none) : Bool :=
  movedApart ≤ received && s316_8 received postmarked (movedApart.plus 90)

/-! ### Spring break -/

/-- § 153.312(b)(1): the possessory conservator "in even-numbered years", the
managing conservator "for the same period in odd-numbered years". -/
def s312_b1 (year : Nat) : Conservator :=
  if year % 2 = 0 then .possessory else .managing

/-- § 153.313(2): the possessory conservator "each year". -/
def s313_2 (_year : Nat) : Conservator := .possessory

/-! ### Summer -/

/-- "beginning not earlier than the day after the child's school is dismissed for
the summer vacation and ending not later than seven days before school resumes".
§§ 153.312(b)(2)(A), (b)(4); 153.313(3)(A), (5). -/
def withinSummer (s : Summer) (p : Period) : Bool :=
  s.dismissed.plus 1 ≤ p.start && p.stop.plus 7 ≤ s.resumes

/-- "at least seven consecutive days". -/
def atLeastSeven (p : Period) : Bool := p.start.plus 7 ≤ p.stop

/-- "separate periods". **A choice:** the second begins after the first ends; two
periods that meet at the same 6 p.m. would be one period. -/
def separate (p q : Period) : Bool := p.stop < q.start

/-- The shared shape of §§ 153.312(b)(2)(A), 153.313(3)(A) and 153.313(5):
`total` days "to be exercised in not more than two separate periods of at least
seven consecutive days each", inside the summer. **A choice:** "for 30 days"
(or 42, or 21) is read as exactly that many. -/
def extendedOk (total : Nat) (s : Summer) (e : Election) : Bool :=
  match e.second with
  | none => withinSummer s e.first && atLeastSeven e.first && e.first.days == total
  | some q =>
      withinSummer s e.first && withinSummer s q && atLeastSeven e.first && atLeastSeven q
        && separate e.first q && e.first.days + q.days == total

/-- § 153.312(b)(2)(A): with notice by April 1, "30 days" as elected. -/
def s312_b2A (s : Summer) (e : Election) : Bool := extendedOk 30 s e

/-- § 153.312(b)(2)(B): without notice, "30 consecutive days beginning at 6 p.m. on
July 1 and ending at 6 p.m. on July 31". -/
def s312_b2B (y : Nat) : Period := ⟨date y 7 1, date y 7 31⟩

/-- § 153.313(3)(A): with notice by April 1, "42 days" as elected. -/
def s313_3A (s : Summer) (e : Election) : Bool := extendedOk 42 s e

/-- § 153.313(3)(B): without notice, "42 consecutive days beginning at 6 p.m. on
June 15 and ending at 6 p.m. on July 27". -/
def s313_3B (y : Nat) : Period := ⟨date y 6 15, date y 7 27⟩

/-- "by April 1" (§§ 153.312(b)(2), 153.313(3)) of `y`, the summer's calendar year.
`noticeDay` is `s316_8_day` of the notice. **A choice:** April 1 is not carried
past a weekend or holiday (see `CaseLaw.aprilDeadlineOnAWeekend`). -/
def byApril1 (y : Nat) (noticeDay : Day) : Bool := noticeDay ≤ date y 4 1

/-- "by April 15" (§§ 153.312(b)(3)–(4), 153.313(4)–(5)) of the summer's year `y`.
`noticeDay` is `s316_8_day` of the notice. **A choice:** as for April 1, no
weekend or holiday extension. -/
def byApril15 (y : Nat) (noticeDay : Day) : Bool := noticeDay ≤ date y 4 15

/-- A notice given the December before is in time; one given on 16 April is not. -/
example : byApril15 2026 (date 2025 12 20) = true ∧ byApril15 2026 (date 2026 4 15) = true ∧
    byApril15 2026 (date 2026 4 16) = false ∧ byApril1 2026 (date 2026 4 2) = false := by decide

/-- Postmarked April 1 and received April 4 is by April 1; received April 4 with
no postmark, or postmarked April 2, is not. -/
example : byApril1 2026 (s316_8_day (date 2026 4 4) (some (date 2026 4 1))) = true ∧
    byApril1 2026 (s316_8_day (date 2026 4 4) none) = false ∧
    byApril1 2026 (s316_8_day (date 2026 4 4) (some (date 2026 4 2))) = false := by decide

/-- Two periods share some time. -/
def overlaps (p q : Period) : Bool := p.start < q.stop && q.start < p.stop

/-- § 153.314(5): Father's Day possession runs "beginning at 6 p.m. on the
Friday preceding Father's Day and ending on Father's Day at 6 p.m.".
`fathersDay` is that Sunday. The § 153.317(a)(6) election
(ending "at 8 a.m. on the Monday after Father's Day weekend"), which would widen
this window for the "interfere" test, is not modelled. -/
def fathersDayPeriod (fathersDay : Day) : Period := ⟨fathersDay.minus 2, fathersDay⟩

/-- The proviso of §§ 153.312(b)(4) and 153.313(5): the managing conservator's
time must "not interfere with the possessory conservator's period or periods of
extended summer possession or with Father's Day if the possessory conservator is
the father". **A choice:** "interfere" is read as overlap in time. -/
def noInterference (p : Period) (pc : List Period) (pcIsFather : Bool) (fathersDay : Day) : Bool :=
  !(pc.any (overlaps p)) && !(pcIsFather && overlaps p (fathersDayPeriod fathersDay))

/-- §§ 153.312(b)(3), 153.313(4): "provided that the managing conservator picks
up the child from the possessory conservator and returns the child to that same
place". "either parent may designate a competent adult to pick up and return the
child" (§ 153.316(6)), so each fact is also true when such an adult does it. -/
def pickUpAndReturn (picksUpFromPossessory returnsToSamePlace : Bool) : Bool :=
  picksUpFromPossessory && returnsToSamePlace

/-- § 153.312(b)(3): "if the managing conservator gives the possessory
conservator written notice by April 15 of each year", the managing conservator
has "any one weekend" "during one period of possession by the possessory
conservator under Subdivision (2)", "provided that" the managing conservator
does the pick-up and return (`pickUpAndReturn`). How many weekends, given the day
the notice for the summer of `y` was given, if one was; unlike § 153.313(4) there
is no proviso for a second one. -/
def s312_b3 (y : Nat) (notice : Option Day) (picksUp returns : Bool) : Nat :=
  if notice.any (byApril15 y) && pickUpAndReturn picksUp returns then 1 else 0

/-- § 153.312(b)(4) notice: "by April 15" or "14 days' written notice on or after
April 16". `friday` begins the designated weekend.
**A choice:** the 14 days are counted to that Friday, the day the designated
weekend begins; § 153.312(c) likewise counts its notice period to "the Friday that
begins that designated weekend". -/
def s312_b4_notice (y : Nat) (noticeDay friday : Day) : Bool :=
  byApril15 y noticeDay || (date y 4 16 ≤ noticeDay && noticeDay.plus 14 ≤ friday)

/-- § 153.312(b)(4): the managing conservator may designate one weekend in the
summer window "during which an otherwise scheduled weekend period of possession by
the possessory conservator will not take place", not interfering with extended
summer possession or Father's Day. The designated weekend begins on `friday`,
which must be a first, third or fifth Friday of its month under § 153.312(a)(1).
Holiday periods that might displace that weekend are not checked. -/
def s312_b4 (s : Summer) (pc : List Period) (pcIsFather : Bool)
    (fathersDay noticeDay friday : Day) : Bool :=
  let (y, mo, d) := friday.ymd
  (s312_a1 (calMonth y mo)).contains d
    && s312_b4_notice y noticeDay friday && withinSummer s (s312_a1_period friday)
    && noInterference (s312_a1_period friday) pc pcIsFather fathersDay

/-- § 153.312(c): the possessory conservator's notice of the pick-up place is due
"not later than the 15th day before the Friday that begins that designated weekend".
The rejected reading, kept only for `c_notice_choice`: it assumes both that the
"notwithstanding" displaces § 153.316(8) and that "must give … written notice"
means the notice is received by the due day. -/
def s312_c_received (received friday : Day) : Bool := received.plus 15 ≤ friday

/-- § 153.312(c) with § 153.316(8). **A choice:** "Notwithstanding Section 153.316"
is read as displacing only the provisions of § 153.316 that conflict with (c).
(c) sets a deadline and requires the possessory conservator to name the pick-up
place; that conflicts with the exchange-place terms of § 153.316(1)–(4), not with
(8), which only says how timeliness is measured. GV § 311.026(a) ("construed, if
possible, so that effect is given to both") points the same way. See
`c_notice_choice`. -/
def s312_c (received : Day) (postmarked : Option Day) (friday : Day) : Bool :=
  s316_8 received postmarked (friday.minus 15)

/-- § 153.313(4): with "written notice by April 15 of each year", one weekend
"during one period of possession" under (3), but "two nonconsecutive weekends"
if "a period of possession by the possessory conservator exceeds 30 days",
"and further provided that" the managing conservator does the pick-up and return
(`pickUpAndReturn`). `notice` is the day the notice for the summer of `y` was
given, if one was. -/
def s313_4 (y : Nat) (notice : Option Day) (pc : List Period) (picksUp returns : Bool) : Nat :=
  if !(notice.any (byApril15 y) && pickUpAndReturn picksUp returns) then 0
  else if pc.any (30 < ·.days) then 2 else 1

/-- § 153.313(5): with notice by April 15, the managing conservator "may designate
21 days" in the summer window, in "not more than two separate periods of at least
seven consecutive days each", not interfering with the possessory conservator's
extended summer possession or Father's Day. -/
def s313_5 (y : Nat) (s : Summer) (pc : List Period) (pcIsFather : Bool)
    (fathersDay noticeDay : Day) (mc : Election) : Bool :=
  byApril15 y noticeDay && extendedOk 21 s mc
    && mc.periods.all fun p => noInterference p pc pcIsFather fathersDay

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FA, "153.312"), (.FA, "153.313"), (.FA, "153.3101"), (.FA, "153.314"),
   (.FA, "153.316"), (.FA, "153.317"), (.GV, "311.014"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Default summer periods: dates and day counts agree -/

/-- July 1 at 6 p.m. to July 31 at 6 p.m. is the "30 consecutive days" of
§ 153.312(b)(2)(B), in every year. -/
theorem s312_b2B_is_30_days (y : Nat) : (s312_b2B y).days = 30 := by
  simp [s312_b2B, Period.days, daysBetween, date]
  omega

/-- June 15 at 6 p.m. to July 27 at 6 p.m. is the "42 consecutive days" of
§ 153.313(3)(B), in every year. -/
theorem s313_3B_is_42_days (y : Nat) : (s313_3B y).days = 42 := by
  simp [s313_3B, Period.days, daysBetween, date]
  omega

/-- Counted in hours, the same: 720 and 1,008 hours from 6 p.m. to 6 p.m. -/
theorem default_hours (y : Nat) :
    at_ (s312_b2B y).stop sixPM - at_ (s312_b2B y).start sixPM = 30 * 24 ∧
    at_ (s313_3B y).stop sixPM - at_ (s313_3B y).start sixPM = 42 * 24 := by
  simp [s312_b2B, s313_3B, at_, sixPM, date]
  omega

/-- The farther parent's default starts earlier but also ends earlier: July 28–31
fall in the default of § 153.312(b)(2)(B) and not in that of § 153.313(3)(B). -/
theorem farther_default_ends_earlier (y : Nat) :
    (s313_3B y).start < (s312_b2B y).start ∧ (s313_3B y).stop < (s312_b2B y).stop := by
  simp [s312_b2B, s313_3B, date, Day.lt_def]

/-! ### The 100-mile threshold -/

/-- "100 miles or less" and "more than 100 miles", measured to the same place
(the choice recorded on `Residence`): every distance falls under exactly one of
the two sections, with no gap and no overlap — exactly 100 miles is § 153.312. -/
theorem threshold_partitions (r : Residence) :
    s312_applies r = true ↔ s313_applies r = false := by
  simp only [s312_applies, s313_applies, feetPerMile]
  by_cases hc : r.feetToChild ≤ 100 * 5280
  · have : ¬ 100 * 5280 < r.feetToChild := by omega
    simp only [hc, this, decide_true, decide_false]
  · have : 100 * 5280 < r.feetToChild := by omega
    simp only [hc, this, decide_true, decide_false]
    decide

example : s312_applies ⟨100 * 5280⟩ = true ∧ s313_applies ⟨100 * 5280 + 1⟩ = true := by
  decide

/-! ### Weekends -/

/-- A month of 28 to 31 days has 4 or 5 Fridays, so the first, third and fifth
Fridays give 2 or 3 weekends — more than the "not more than one weekend per
month" of the § 153.313(1) alternative, in every month. -/
theorem weekends_per_month :
    ∀ L, L < 32 → 28 ≤ L → ∀ w, w < 7 →
      ((fridays ⟨L, w⟩).length = 4 ∧ (s312_a1 ⟨L, w⟩).length = 2 ∨
       (fridays ⟨L, w⟩).length = 5 ∧ (s312_a1 ⟨L, w⟩).length = 3) ∧
      s313_1_weekends true ⟨L, w⟩ < s313_1_weekends false ⟨L, w⟩ := by
  decide

/-- Encoding sanity check, not a statement about the law: every weekend Friday
computed for § 153.312(a)(1) is a Friday of the month. -/
theorem a1_fridays_are_fridays :
    ∀ L, L < 32 → 28 ≤ L → ∀ w, w < 7 → ∀ d, d < 32 →
      (s312_a1 ⟨L, w⟩).contains d = true → (fridays ⟨L, w⟩).contains d = true := by
  decide

/-- When a month has a fifth Friday, the next month's first Friday is exactly a
week later: the possessory conservator has two weekends in a row. -/
theorem fifth_friday_then_first :
    ∀ L, L < 32 → 28 ≤ L → ∀ w, w < 7 →
      (fridays ⟨L, w⟩).length = 5 →
      firstFriday ⟨0, (w + L) % 7⟩ + L = firstFriday ⟨L, w⟩ + 7 * 4 + 7 := by
  decide

/-- Friday 6 p.m. to Sunday 6 p.m. is 48 hours; Thursday 6 to 8 p.m. is 2. -/
example (f : Day) : at_ (s312_a1_period f).stop sixPM - at_ (s312_a1_period f).start sixPM = 48 := by
  simp only [s312_a1_period, at_, sixPM, Day.plus]; omega

/-! ### Spring break -/

/-- Distance changes who has spring break only in odd-numbered years. -/
theorem spring_break_differs_iff_odd (y : Nat) : s312_b1 y ≠ s313_2 y ↔ y % 2 = 1 := by
  simp only [s312_b1, s313_2]
  split <;> simp_all <;> omega

/-! ### Noticed summer elections -/

/-- A noticed election of `n` days can be made exactly when `n` is at least seven
and the summer window — from the day after dismissal to seven days before school
resumes — holds `n` days. -/
theorem noticed_election_exists_iff (n : Nat) (s : Summer) :
    (∃ e, extendedOk n s e = true) ↔ 7 ≤ n ∧ s.dismissed.plus (1 + n + 7) ≤ s.resumes := by
  constructor
  · rintro ⟨⟨p, q⟩, h⟩
    cases q with
    | none =>
      simp only [extendedOk, withinSummer, atLeastSeven, Period.days, Bool.and_eq_true,
        decide_eq_true_eq, beq_iff_eq, Day.le_def, Day.plus, daysBetween] at h ⊢
      omega
    | some q =>
      simp only [extendedOk, withinSummer, atLeastSeven, separate, Period.days,
        Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, Day.le_def, Day.lt_def, Day.plus,
        daysBetween] at h ⊢
      omega
  · rintro ⟨h1, h2⟩
    refine ⟨{ first := ⟨s.dismissed.plus 1, s.dismissed.plus (1 + n)⟩ }, ?_⟩
    simp only [extendedOk, withinSummer, atLeastSeven, Period.days, Bool.and_eq_true,
      decide_eq_true_eq, beq_iff_eq, Day.le_def, Day.plus, daysBetween] at h2 ⊢
    omega

/-- **Silent.** If the summer is short — dismissed on June 20, resuming July 20,
a 22-day window — a possessory conservator who gives the April 1 notice cannot
meet § 153.312(b)(2)(A), and (b)(2)(B) applies only to one who "does not give"
notice. The text does not say what the noticed conservator then has. -/
theorem short_summer_no_election :
    ¬ ∃ e, s312_b2A ⟨date 2025 6 20, date 2025 7 20⟩ e = true := by
  intro h
  exact absurd ((noticed_election_exists_iff 30 _).mp h).2 (by decide)

/-- The default is fixed by date; unlike (A) it carries no school-calendar bound.
The noticed periods of § 153.312(b)(2)(A) must end seven days before school
resumes; the default of (b)(2)(B) runs July 1–31 whatever the school calendar.
With school resuming July 27, 2026, the default runs past it. -/
theorem default_can_run_past_school :
    ∃ s : Summer, s.dismissed < (s312_b2B 2026).start ∧ s.resumes < (s312_b2B 2026).stop ∧
      withinSummer s (s312_b2B 2026) = false :=
  ⟨⟨date 2026 5 22, date 2026 7 27⟩, by decide⟩

/-- No § 153.312 summer period, noticed under (b)(2)(A) or default under
(b)(2)(B), exceeds 30 days; § 153.312(b)(3) has no two-weekend proviso like the
"exceeds 30 days" one of § 153.313(4). -/
theorem s312_b2_periods_at_most_30 (s : Summer) (e : Election) (h : s312_b2A s e = true)
    (y : Nat) : (∀ p ∈ e.periods, p.days ≤ 30) ∧ (s312_b2B y).days ≤ 30 := by
  refine ⟨?_, by rw [s312_b2B_is_30_days]; exact Nat.le_refl 30⟩
  intro p hp
  rcases e with ⟨a, _ | b⟩ <;>
    simp only [s312_b2A, extendedOk, withinSummer, atLeastSeven, separate, Period.days,
      Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, Day.le_def, Day.lt_def, Day.plus,
      daysBetween] at h <;>
    simp [Election.periods] at hp <;>
    rcases hp with rfl | rfl <;> simp only [Period.days, daysBetween] <;> omega

/-- Under § 153.313(4) the managing conservator's weekends depend on how the
possessory conservator splits the 42 days. The default 42 consecutive days give
two weekends; the same 42 days elected as 21 + 21 give one. -/
theorem splitting_changes_mc_weekends :
    let s : Summer := ⟨date 2026 5 22, date 2026 8 17⟩
    let split : Election := { first := ⟨date 2026 6 1, date 2026 6 22⟩,
                              second := some ⟨date 2026 7 6, date 2026 7 27⟩ }
    s313_3A s split = true ∧ (s313_3B 2026).days = 42 ∧
    s313_4 2026 (some (date 2026 4 15)) [s313_3B 2026] true true = 2 ∧
    s313_4 2026 (some (date 2026 4 15)) split.periods true true = 1 := by
  decide

/-! ### Notices -/

/-- **Two answers when the April day is a Saturday.** April 1 and 15, 2028 are
Saturdays. A notice given the following Monday is late on the date as named (the
reading taken) and in time if the day is rolled past the weekend, as
§ 311.014(b) does for the last day of a period. -/
theorem april_deadlines_2028_two_answers :
    byApril1 2028 (date 2028 4 3) = false ∧ byApril15 2028 (date 2028 4 17) = false ∧
    date 2028 4 3 ≤ (date 2028 4 1).rollPast isWeekend ∧
    date 2028 4 17 ≤ (date 2028 4 15).rollPast isWeekend := by
  decide

/-- Earlier notice never hurts under § 153.312(b)(4): if a notice day works for a
weekend, any earlier day does. -/
theorem b4_earlier_notice_never_hurts (y : Nat) (n n' f : Day) (hle : n' ≤ n)
    (h : s312_b4_notice y n f = true) : s312_b4_notice y n' f = true := by
  have h16 : (date y 4 16).n = (date y 4 15).n + 1 := by simp [date]; omega
  simp only [s312_b4_notice, byApril15, Bool.or_eq_true, Bool.and_eq_true,
    decide_eq_true_eq, Day.le_def, Day.plus] at *
  rw [h16] at *
  generalize (date y 4 15).n = a15 at *
  by_cases hc : n'.n ≤ a15
  · exact Or.inl hc
  · rcases h with h | ⟨h1, h2⟩
    · omega
    · right; constructor <;> omega

/-- On or after April 16 the § 153.312(b)(4) notice needs 14 days: notice given on
April 16, 2026 is enough for a weekend that begins 14 days later, not 13. -/
example : s312_b4_notice 2026 (date 2026 4 16) (date 2026 4 30) = true ∧
    s312_b4_notice 2026 (date 2026 4 16) (date 2026 4 29) = false := by decide

/-- **The choice made in `s312_c` changes outcomes.** A location notice under
§ 153.312(c) postmarked on the due day but received three days later is timely
under the reading adopted (§ 153.316(8) still applies), and would be late only on
the rejected reading `s312_c_received`, which needs two further steps: that the
"notwithstanding" reaches the timeliness rule of § 153.316(8), and that "must
give … written notice" means received. Neither step is supported by the printed
text, so this records a construction choice, not two answers. -/
theorem c_notice_choice :
    let friday := date 2026 6 26
    s312_c_received (friday.minus 12) friday = false ∧
    s312_c (friday.minus 12) (some (friday.minus 15)) friday = true := by
  decide

/-- The election of the § 153.313(1) alternative: 90 days after moving apart is
in time, 91 is not. -/
example : s313_1_election (date 2026 1 10) ((date 2026 1 10).plus 90) = true ∧
    s313_1_election (date 2026 1 10) ((date 2026 1 10).plus 91) = false := by decide

/-- Parties apart from January 10, 2026 (day 90 is April 10). Mailed January 8 and
received January 12 is in the window; so is postmarked April 10 and received April
14; postmarked April 11 and received April 14 is late. -/
example : s313_1_election (date 2026 1 10) (date 2026 1 12) (some (date 2026 1 8)) = true ∧
    s313_1_election (date 2026 1 10) (date 2026 4 14) (some (date 2026 4 10)) = true ∧
    s313_1_election (date 2026 1 10) (date 2026 4 14) (some (date 2026 4 11)) = false := by decide

/-! ### Worked cases -/

-- 2025 is a common year: July 1 is 181 days after January 1; 2024 is leap: 182.
example : daysBetween (date 2025 1 1) (date 2025 7 1) = 181 ∧
    daysBetween (date 2024 1 1) (date 2024 7 1) = 182 := by decide
-- August 2025 begins on a Friday: Fridays 1, 8, 15, 22, 29; weekends begin 1, 15, 29.
example : fridays ⟨31, 4⟩ = [1, 8, 15, 22, 29] ∧ s312_a1 ⟨31, 4⟩ = [1, 15, 29] := by decide
-- September 2025 begins on Monday; its first Friday, the 5th, follows the 29th by a week.
example : firstFriday ⟨30, (4 + 31) % 7⟩ = 5 := by decide
-- February 2026 (28 days, begins Sunday): four Fridays, two weekends (6th and 20th).
example : s312_a1 ⟨28, 6⟩ = [6, 20] := by decide
-- A Thursday in the school term, with no best-interest finding, is a Thursday period.
example : s312_a2 true false = true ∧ s312_a2 true true = false ∧ s312_a2 false false = false := by
  decide
-- Spring break 2026 (even) to the possessory conservator under either section; 2027 differs.
example : s312_b1 2026 = .possessory ∧ s312_b1 2027 = .managing ∧ s313_2 2027 = .possessory := by
  decide
-- The calendar: January 1, 2026 is a Thursday; August 2025 begins on a Friday,
-- February 2026 on a Sunday, June 2026 on a Monday.
example : (date 2026 1 1).weekday = 3 ∧ calMonth 2025 8 = ⟨31, 4⟩ ∧ calMonth 2026 2 = ⟨28, 6⟩ ∧
    calMonth 2026 6 = ⟨30, 0⟩ := by decide
-- June 2026: Fridays 5, 12, 19, 26; the possessory conservator's weekends begin 5 and 19.
example : s312_a1 (calMonth 2026 6) = [5, 19] := by decide
-- A § 153.312(b)(4) weekend on Father's Day weekend (June 19–21, 2026, a third-Friday
-- weekend) is barred when the possessory conservator is the father, allowed when not.
-- June 12 is a second Friday, so no weekend of his is "otherwise scheduled" then.
example :
    let s : Summer := ⟨date 2026 5 22, date 2026 8 17⟩
    let pc := [s312_b2B 2026]
    s312_b4 s pc true (date 2026 6 21) (date 2026 4 10) (date 2026 6 19) = false ∧
    s312_b4 s pc false (date 2026 6 21) (date 2026 4 10) (date 2026 6 19) = true ∧
    s312_b4 s pc false (date 2026 6 21) (date 2026 4 10) (date 2026 6 12) = false := by
  decide
-- With April 15 notice, the nearer managing conservator gets one weekend under
-- § 153.312(b)(3); the farther one, facing the 42-day default, gets two under § 153.313(4).
-- Notice on April 16, or none, gets neither anything.
example : s312_b3 2026 (some (date 2026 4 15)) true true = 1 ∧
    s313_4 2026 (some (date 2026 4 15)) [s313_3B 2026] true true = 2 ∧
    s312_b3 2026 (some (date 2026 4 16)) true true = 0 ∧ s312_b3 2026 none true true = 0 ∧
    s313_4 2026 (some (date 2026 4 16)) [s313_3B 2026] true true = 0 := by decide
-- Timely notice, but the managing conservator will not pick up from the possessory
-- conservator, or will not return the child to that place: no weekend under either section.
example : s312_b3 2026 (some (date 2026 4 15)) false true = 0 ∧
    s312_b3 2026 (some (date 2026 4 15)) true false = 0 ∧
    s313_4 2026 (some (date 2026 4 15)) [s313_3B 2026] false true = 0 ∧
    s313_4 2026 (some (date 2026 4 15)) [s313_3B 2026] true false = 0 := by decide
-- A § 153.313(5) notice postmarked April 15 and received April 18 is in time.
example : s313_5 2026 ⟨date 2026 5 22, date 2026 8 17⟩ [s313_3B 2026] false (date 2026 6 21)
    (s316_8_day (date 2026 4 18) (some (date 2026 4 15)))
    { first := ⟨date 2026 5 23, date 2026 6 13⟩ } = true := by decide

namespace CaseLaw

/-- `Residence`, `s312_applies`, `s313_applies`, `threshold_partitions`. -/
def sameResidence : OpenQuestion where
  sections := [(.FA, "153.312"), (.FA, "153.313"), (.FA, "153.3101")]
  question := "Is \"the residence of the child\" in § 153.313 the same place as \"the primary \
    residence of the child\" in § 153.312(a), so that one distance decides which section applies?"
  assumed := "Yes: one distance (`Residence.feetToChild`) serves both `s312_applies` and \
    `s313_applies`."

/-- `s312_c`, `c_notice_choice`. -/
def notwithstanding316 : OpenQuestion where
  sections := [(.FA, "153.312"), (.FA, "153.316"), (.GV, "311.026")]
  question := "Does \"Notwithstanding Section 153.316\" in § 153.312(c) displace the timeliness \
    rule of § 153.316(8) (notice timely if received or postmarked by the due day), or only the \
    exchange-place terms of § 153.316 that conflict with (c)?"
  assumed := "Only the conflicting exchange-place terms; § 153.316(8) still measures timeliness \
    of the (c) notice (`s312_c`), not `s312_c_received`."

/-- `s313_1_notice`. -/
def s313_1_noticeCountedTo : OpenQuestion where
  sections := [(.FA, "153.313")]
  question := "Under § 153.313(1), to what day are the \"14 days' written or telephonic notice \
    preceding a designated weekend\" counted?"
  assumed := "To the day school recesses for that weekend, when the alternative weekend begins \
    (`s313_1_notice`)."

/-- `s312_b4_notice`, `s312_b4`, `b4_earlier_notice_never_hurts`. -/
def s312_b4_noticeCountedTo : OpenQuestion where
  sections := [(.FA, "153.312")]
  question := "Under § 153.312(b)(4), to what day is the \"14 days' written notice on or after \
    April 16\" counted?"
  assumed := "To the Friday that begins the designated weekend, as § 153.312(c) counts its \
    notice (`s312_b4_notice`)."

/-- `s313_1_election`. -/
def within90DaysAfter : OpenQuestion where
  sections := [(.FA, "153.313")]
  question := "Under § 153.313(1), does an election \"within 90 days after the parties begin to \
    reside more than 100 miles apart\" include one given before that day, and is day 90 itself \
    in time?"
  assumed := "Only one received on or after the day the parties begin to reside apart, and \
    received or postmarked no later than the 90th day after it (`s313_1_election`)."

/-- `separate`, `extendedOk`, and so `s312_b2A`, `s313_3A`, `s313_5`. -/
def separatePeriods : OpenQuestion where
  sections := [(.FA, "153.312"), (.FA, "153.313")]
  question := "In §§ 153.312(b)(2)(A), 153.313(3)(A) and (5), are two periods that meet at the \
    same 6 p.m. (one ending as the other begins) \"separate periods\"?"
  assumed := "No: the second must begin after the first ends (`separate`)."

/-- `extendedOk`, `noticed_election_exists_iff`, `short_summer_no_election`. -/
def exactTotal : OpenQuestion where
  sections := [(.FA, "153.312"), (.FA, "153.313")]
  question := "Does a noticed election \"for 30 days\" (§ 153.312(b)(2)(A)), \"for 42 days\" \
    (§ 153.313(3)(A)) or \"designate 21 days\" (§ 153.313(5)) have to total exactly that many \
    days, or may it total fewer?"
  assumed := "Exactly that many days (`extendedOk`)."

/-- `noInterference`, and so `s312_b4`, `s313_5`. -/
def interfereMeansOverlap : OpenQuestion where
  sections := [(.FA, "153.312"), (.FA, "153.313"), (.FA, "153.314")]
  question := "In §§ 153.312(b)(4) and 153.313(5), when does the managing conservator's time \
    \"interfere with\" the possessory conservator's extended summer possession or Father's Day?"
  assumed := "Only when the two overlap in time (`noInterference`); adjacency is not interference."

/-- `byApril1`, `byApril15`, `april_deadlines_2028_two_answers`. -/
def aprilDeadlineOnAWeekend : OpenQuestion where
  sections := [(.FA, "153.312"), (.FA, "153.313"), (.GV, "311.014")]
  question := "When April 1 or April 15 is a Saturday, Sunday or legal holiday, is a written \
    notice due \"by\" that day under §§ 153.312(b) or 153.313 timely on the next business \
    day under Gov't Code § 311.014(b)?"
  assumed := "No: the named date is not a \"period\", so it is not extended (`byApril1`, \
    `byApril15`). The case law has not been searched for this."

theorem aprilDeadlineOnAWeekend_settled : Settled aprilDeadlineOnAWeekend := sorry
theorem sameResidence_settled : Settled sameResidence := sorry
theorem notwithstanding316_settled : Settled notwithstanding316 := sorry
theorem s313_1_noticeCountedTo_settled : Settled s313_1_noticeCountedTo := sorry
theorem s312_b4_noticeCountedTo_settled : Settled s312_b4_noticeCountedTo := sorry
theorem within90DaysAfter_settled : Settled within90DaysAfter := sorry
theorem separatePeriods_settled : Settled separatePeriods := sorry
theorem exactTotal_settled : Settled exactTotal := sorry
theorem interfereMeansOverlap_settled : Settled interfereMeansOverlap := sorry

end CaseLaw

end TxLaw.Rules.FA.StandardPossessionSchedule
