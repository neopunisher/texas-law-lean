import TxLaw.Rules.Core

/-!
# Labor Code §§ 62.051–62.053, 62.201, 62.202, 62.205: Texas Minimum Wage Act —
# tipped employees, meal and lodging credits, liability, limitations, fees

From the official text (current through 2025), with §§ 62.003, 62.054, 62.151,
62.204 and 61.014, Labor Code § 1.002 and Gov't Code §§ 311.005, 311.014 and
311.016 (construction, applied to the Labor Code by § 1.002). Parts: 1. Types
(one pay period of one employee; cents, whole hours, calendar dates); 2. the
text, one definition per subdivision; 3. statements and proofs.

Given, not modelled: the federal minimum wage (`rate`, cents an hour; § 62.051
adopts "the federal minimum wage under Section 6" and federal law is not on
disk; figures in worked cases are illustrative); the amount 29 U.S.C. § 203(m)
"describes as paid to a tipped employee" (`amount3m`); which days are
Saturdays, Sundays or legal holidays (`closed`).

Choices, each recorded in `CaseLaw`: the measuring period (`s051`;
`averaging_matters`, `compliant_is_aggregate`); "unpaid wages" (`unpaidWages`);
the § 62.201 list read as the rules for deciding whether § 62.051 was met
(`s201`); the § 62.053 credit added to the § 203(m) amount (`wagePaid`); and the
"second anniversary" of February 29, where the Code Construction Act points to
February 28 (`secondAnniversary`; `mar1_reading_differs` shows only what that
decides). Also shown: § 311.014(b), which reaches "any period", extends the
§ 62.202 deadline (`weekend_extends_deadline`); a timely action can fall outside
§ 62.204(1) (`timely_but_outside_204_window`). Drafting point: § 62.201 names
"Subchapter C", but Chapter 62 as printed has Subchapters A, B, D and E only.

Not modelled: § 62.057; the exemptions of §§ 62.152–62.161 one by one (a flag);
§§ 62.006, 62.0515; who is an employer or employee (§ 62.002); FLSA coverage and
the due date (facts); §§ 62.203, 62.204(2)–(3); what is "reasonable" in
§§ 62.053 and 62.205 (given figures). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.LA.MinimumWageAct

/-! ## 1. Types -/

/-- One pay period of one employee: what Chapter 62 asks about. -/
structure Period where
  /-- Hours the employee "actually works or is on duty because of assigned
  working hours" (§ 62.054); for an employee outside § 62.054, the hours worked. -/
  hoursWorked : Nat
  /-- Additional hours "subject to call", not worked. § 62.054 -/
  onCallHours : Nat := 0
  /-- Whether, apart from § 62.054, the on-call hours count as hours of work.
  Chapter 62 does not say; taken as a fact. -/
  onCallCounted : Bool := false
  /-- The employee "lives on the premises of a business". § 62.054 -/
  livesOnPremises : Bool := false
  /-- The employee "is assigned certain working hours". § 62.054 -/
  assignedHours : Bool := false
  /-- Money the employer pays for the period, in cents. § 62.051 -/
  cashWage : Nat
  /-- Tips the employee customarily and regularly receives a month in the
  occupation, in cents. § 62.052(b) -/
  monthlyTips : Nat := 0
  /-- The amount 29 U.S.C. § 203(m) describes as paid to a tipped employee for
  the period, in cents (§ 62.052(a); federal, given): the cash wage plus any tip
  amount only, **excluding** meals and lodging, which enter through
  `mealsLodgingCost` (see `wagePaid`). -/
  amount3m : Nat := cashWage
  /-- "The reasonable cost to the employer of furnishing meals, lodging, or
  both", in cents. § 62.053 -/
  mealsLodgingCost : Nat := 0
  /-- Meals or lodging "customarily are furnished by the employer to
  employees". § 62.053(1) -/
  customarilyFurnished : Bool := false
  /-- The cost is "separately stated and identified in the earnings statement"
  under § 62.003. § 62.053(2) -/
  separatelyStated : Bool := false
  /-- The person is "covered by the Fair Labor Standards Act". § 62.151 -/
  flsaCovered : Bool := false
  /-- The employer is exempt for this employment under one of §§ 62.152–62.161. -/
  exemptUnderSubchD : Bool := false
  deriving DecidableEq, Repr

/-- A calendar date. § 62.202, § 62.204(1) -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 62.151: the chapter does "not apply to a person covered by the Fair Labor
Standards Act"; with the Subchapter D exemptions, whether the chapter reaches
this employment at all. -/
def s151 (p : Period) : Bool := !p.flsaCovered && !p.exemptUnderSubchD

/-- § 62.052(b): a "tipped employee" is one in an occupation in which the
employee "customarily and regularly receives more than $20 a month in tips". -/
def s052b (p : Period) : Bool := 20_00 < p.monthlyTips

/-- § 62.052(a): "the amount paid the employee by the employer is the amount
described as paid to a tipped employee under Section 3(m)". Otherwise, the
money paid. -/
def s052a (p : Period) : Nat := if s052b p then p.amount3m else p.cashWage

/-- § 62.053(1)–(2): meals or lodging customarily furnished, **and** the cost
separately stated and identified in the earnings statement. -/
def s053 (p : Period) : Bool := p.customarilyFurnished && p.separatelyStated

/-- § 62.053: the employer "may include the reasonable cost" of meals or
lodging "if" (1) and (2) hold. -/
def s053Credit (p : Period) : Nat := if s053 p then p.mealsLodgingCost else 0

/-- The wage paid for the period, computed under §§ 62.052 and 62.053.
**A choice:** for a tipped employee the § 62.053 credit is added to the
§ 62.052(a) amount: § 62.053 applies "in computing the wage paid to an employee"
without exception, and the § 203(m) amount is assumed to exclude board and
lodging (`amount3m`), so the cost is not counted twice. -/
def wagePaid (p : Period) : Nat := s052a p + s053Credit p

/-- § 62.054: an employee "who lives on the premises of a business and who is
assigned certain working hours plus additional hours when the employee is
subject to call". -/
def s054 (p : Period) : Bool := p.livesOnPremises && p.assignedHours

/-- Hours the employer must pay for. Under § 62.054 the employer "may not be
required to pay … for more than the number of hours the employee actually works
or is on duty"; otherwise the on-call hours count only if `onCallCounted`. -/
def hoursDue (p : Period) : Nat :=
  if s054 p then p.hoursWorked
  else p.hoursWorked + (if p.onCallCounted then p.onCallHours else 0)

/-- § 62.051: "an employer shall pay to each employee the federal minimum wage",
at `rate` cents an hour, where the chapter applies (§ 62.151).
**A choice:** the minimum wage is measured over the pay period (as § 62.003(d)
uses the term for earnings statements; that definition is limited to § 62.003),
as `rate` times the hours due, against the total wage paid. Chapter 62 does not
state the measuring period, and the federal provision it adopts is not on disk;
see `averaging_matters`. -/
def s051 (rate : Nat) (p : Period) : Nat :=
  if s151 p then rate * hoursDue p else 0

/-- The employer met § 62.051 for the period. -/
def compliant (rate : Nat) (p : Period) : Bool := s051 rate p ≤ wagePaid p

/-- "The unpaid wages" of § 62.201. **A choice:** the shortfall between the
minimum wage due and the wage paid (zero if none). The section does not define
the phrase; the minimum wage is the only wage the chapter requires. -/
def unpaidWages (rate : Nat) (p : Period) : Nat := s051 rate p - wagePaid p

/-- § 62.201: an employer who "violates Section 62.051, 62.052, 62.053, or
62.054" is liable "in the amount of the unpaid wages plus an additional equal
amount as liquidated damages".
**A choice:** liability arises only through a shortfall under § 62.051 computed
with §§ 62.052–62.054. Only § 62.051 is worded as a duty ("shall pay"); the
others compute the wage, permit a credit ("may include") or limit the hours
("may not be required to pay"), so they are read as rules for applying § 62.051. -/
def s201 (rate : Nat) (p : Period) : Nat := unpaidWages rate p + unpaidWages rate p

/-- § 62.205: "In addition to a judgment awarded to the plaintiff, the court
shall allow reasonable attorney's fees and costs". "Shall" imposes a duty
(Gov't Code § 311.016(2)); the fees and costs are given figures. -/
def s205 (judgment : Bool) (fees costs : Nat) : Nat := if judgment then fees + costs else 0

/-- Everything the defendant pays. Here a judgment is awarded exactly when the
§ 62.201 liability is positive (a modelling assumption; § 62.204 is not
otherwise modelled). -/
def recovery (rate : Nat) (p : Period) (fees costs : Nat) : Nat :=
  s201 rate p + s205 (0 < s201 rate p) fees costs

/-! ### The per-hour reading, for comparison -/

/-- Sum of a list of amounts. -/
def total : List Nat → Nat
  | [] => 0
  | a :: as => a + total as

/-- Every hour, separately, paid at least `rate`. -/
def perHourCompliant (rate : Nat) (pays : List Nat) : Bool := pays.all (rate ≤ ·)

/-- The pay for all the hours together at least `rate` times the hours. -/
def aggregateCompliant (rate : Nat) (pays : List Nat) : Bool :=
  rate * pays.length ≤ total pays

/-! ### Dates, for § 62.202 -/

def isLeap (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

def daysIn (y m : Nat) : Nat :=
  if m == 2 then (if isLeap y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30 else 31

/-- `d` is on or before `e`. -/
def Date.le (d e : Date) : Bool :=
  d.year < e.year || (d.year == e.year &&
    (d.month < e.month || (d.month == e.month && d.day ≤ e.day)))

/-- The day after `d`. -/
def nextDay (d : Date) : Date :=
  if d.day < daysIn d.year d.month then ⟨d.year, d.month, d.day + 1⟩
  else if d.month < 12 then ⟨d.year, d.month + 1, 1⟩ else ⟨d.year + 1, 1, 1⟩

/-- The "second anniversary" of a date: the same month and day two years later.
Labor Code § 1.002 applies the Code Construction Act; Gov't Code § 311.005(12)
says "'Year' means 12 consecutive months", so two years are 24 months counted
from a particular day, and § 311.014(c) ends such a period on the same day of
the concluding month "unless there are not that many days in the concluding
month, in which case the period ends on the last day of that month".
**A choice** (the one those rules point to): February 29 runs to February 28.
-/
def secondAnniversary (d : Date) : Date :=
  if d.month == 2 && d.day == 29 then ⟨d.year + 2, 2, 28⟩ else ⟨d.year + 2, d.month, d.day⟩

/-- The reading the Code Construction Act does not take: February 29 runs to
March 1. Kept only to show what the choice decides (`mar1_reading_differs`). -/
def secondAnniversaryMar1 (d : Date) : Date :=
  if d.month == 2 && d.day == 29 then ⟨d.year + 2, 3, 1⟩ else ⟨d.year + 2, d.month, d.day⟩

/-- Gov't Code § 311.014(b): "If the last day of any period is a Saturday,
Sunday, or legal holiday, the period is extended to include the next day that is
not a Saturday, Sunday, or legal holiday." `closed d` says `d` is such a day
(given; calendars are not modelled). The first `Nat` bounds how many days ahead
the search looks: a limit of the model, not of the text. -/
def gv311_014b (closed : Date → Bool) : Nat → Date → Date
  | 0, d => d
  | n + 1, d => if closed d then gv311_014b closed n (nextDay d) else d

/-- § 62.202: the action "must be brought not later than the second anniversary
of the date on which the unpaid wages are due and payable". The limitations
period is "any period" within Gov't Code § 311.014(b), so a last day that is a
Saturday, Sunday or legal holiday is extended (looking up to 14 days ahead). -/
def s202 (closed : Date → Bool) (due filed : Date) : Bool :=
  filed.le (gv311_014b closed 14 (secondAnniversary due))

/-- § 62.204(1): the plaintiff "is or has been employed by the defendant at any
time during the two years preceding the institution of the action", given the
last day of employment (on or before filing), or still employed. Two years are
counted as in `secondAnniversary`. -/
def s204_1 (stillEmployed : Bool) (lastDay filed : Date) : Bool :=
  stillEmployed || filed.le (secondAnniversary lastDay)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.LA, "62.051"), (.LA, "62.052"), (.LA, "62.053"), (.LA, "62.201"), (.LA, "62.202"),
   (.LA, "62.205"), (.LA, "62.002"), (.LA, "62.003"), (.LA, "62.054"), (.LA, "62.057"),
   (.LA, "62.151"), (.LA, "62.159"), (.LA, "62.160"), (.LA, "62.161"), (.LA, "62.203"),
   (.LA, "62.204"), (.LA, "61.014"), (.LA, "1.002"), (.GV, "311.014"), (.GV, "311.016"),
   (.LA, "62.001"), (.LA, "62.004"), (.LA, "62.005"), (.LA, "62.006"), (.LA, "62.0515"),
   (.LA, "62.152"), (.LA, "62.153"), (.LA, "62.154"), (.LA, "62.155"), (.LA, "62.156"),
   (.LA, "62.157"), (.LA, "62.158"), (.GV, "311.026"), (.GV, "311.005")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- No liability exactly when the wage paid meets the minimum wage due. -/
theorem no_liability_iff_compliant (rate : Nat) (p : Period) :
    s201 rate p = 0 ↔ compliant rate p = true := by
  simp only [s201, unpaidWages, compliant, decide_eq_true_eq]
  constructor <;> intro <;> omega

/-- A wage at or above the rate for every hour due yields no liability:
paying `w ≥ rate` an hour in cash to an employee who is not tipped. -/
theorem paid_at_rate_no_liability (rate w : Nat) (p : Period) (hw : rate ≤ w)
    (hcash : p.cashWage = w * hoursDue p) (htip : s052b p = false) : s201 rate p = 0 := by
  have h1 : rate * hoursDue p ≤ w * hoursDue p := Nat.mul_le_mul_right _ hw
  apply (no_liability_iff_compliant rate p).mpr
  simp only [compliant, s051, wagePaid, s052a, htip, decide_eq_true_eq]
  split <;> simp <;> omega

/-- Damages are exactly double the shortfall below the minimum wage due. -/
theorem damages_double_shortfall (rate : Nat) (p : Period) (h : s151 p = true) :
    s201 rate p = 2 * (rate * hoursDue p - wagePaid p) := by
  simp only [s201, unpaidWages, s051, h, ite_true]
  omega

/-- § 62.151: a person covered by the federal Act has no claim under the chapter. -/
theorem flsa_covered_no_liability (rate : Nat) (p : Period) (h : p.flsaCovered = true) :
    s201 rate p = 0 := by
  simp [s201, unpaidWages, s051, s151, h]

/-- § 62.052(b): "more than $20". Exactly $20 a month does not make a tipped
employee; one cent more does. -/
theorem tipped_threshold :
    s052b { hoursWorked := 0, cashWage := 0, monthlyTips := 20_00 } = false ∧
    s052b { hoursWorked := 0, cashWage := 0, monthlyTips := 20_01 } = true := by
  simp [s052b]

/-- § 62.053: unless both (1) customary furnishing and (2) a separate statement
in the earnings statement hold, the meal or lodging cost, whatever it is, adds
nothing to the wage paid. -/
theorem meals_count_only_under_both (p : Period) (x : Nat)
    (h : p.customarilyFurnished = false ∨ p.separatelyStated = false) :
    wagePaid { p with mealsLodgingCost := x } = wagePaid p := by
  rcases h with h | h <;> simp [wagePaid, s053Credit, s053, h, s052a, s052b]

/-- Under § 62.054, hours subject to call do not change the wage due. -/
theorem on_call_irrelevant_under_s054 (rate : Nat) (p : Period) (n : Nat)
    (h : s054 p = true) : s051 rate { p with onCallHours := n } = s051 rate p := by
  simp only [s054] at h
  simp [s051, hoursDue, s054, s151, h]

/-- When the employer complied, there is no judgment and no fee award. -/
theorem compliant_owes_nothing (rate : Nat) (p : Period) (fees costs : Nat)
    (h : compliant rate p = true) : recovery rate p fees costs = 0 := by
  have := (no_liability_iff_compliant rate p).mpr h
  simp [recovery, s205, this]

/-- When there is liability, fees and costs must be added (§ 62.205 "shall"). -/
theorem fees_added_on_liability (rate : Nat) (p : Period) (fees costs : Nat)
    (h : compliant rate p = false) :
    recovery rate p fees costs = s201 rate p + fees + costs := by
  have hpos : 0 < s201 rate p := by
    have h0 : s201 rate p ≠ 0 := fun h0 => by
      simp [(no_liability_iff_compliant rate p).mp h0] at h
    omega
  simp [recovery, s205, hpos, Nat.add_assoc]

/-! ### The measuring period -/

/-- `s051` is the aggregate reading: for a covered, non-tipped employee with no
meal credit, paid `pays` for the hours due one by one, `compliant` is
`aggregateCompliant`. -/
theorem compliant_is_aggregate (rate : Nat) (p : Period) (pays : List Nat)
    (h151 : s151 p = true) (htip : s052b p = false) (hmeal : s053Credit p = 0)
    (hh : hoursDue p = pays.length) (hc : p.cashWage = total pays) :
    compliant rate p = aggregateCompliant rate pays := by
  simp [compliant, aggregateCompliant, s051, h151, wagePaid, s052a, htip, hmeal, hh, hc]

/-- **The measuring period matters.** Two hours paid $20 and $0, against an
illustrative rate of $10 an hour: met over the period, not hour by hour.
Chapter 62 does not say which. -/
theorem averaging_matters :
    aggregateCompliant 10_00 [20_00, 0] = true ∧ perHourCompliant 10_00 [20_00, 0] = false := by
  decide

/-! ### Limitations

Three ordering facts, then what § 311.014(b) does to § 62.202. -/

theorem Date.le_trans {a b c : Date} (h1 : a.le b = true) (h2 : b.le c = true) :
    a.le c = true := by
  simp only [Date.le, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at *
  omega

theorem le_nextDay (d : Date) : d.le (nextDay d) = true := by
  unfold nextDay
  repeat' split
  all_goals (simp [Date.le]; try omega)

theorem le_gv311_014b (closed : Date → Bool) :
    ∀ n (d : Date), d.le (gv311_014b closed n d) = true
  | 0, d => by simp [gv311_014b, Date.le]
  | n + 1, d => by
    unfold gv311_014b
    split
    · exact Date.le_trans (le_nextDay d) (le_gv311_014b closed n (nextDay d))
    · simp [Date.le]

/-- § 311.014(b) only extends: an action filed by the second anniversary is
timely whatever the calendar of closed days. -/
theorem extension_never_shortens (closed : Date → Bool) (due filed : Date)
    (h : filed.le (secondAnniversary due) = true) : s202 closed due filed = true :=
  Date.le_trans h (le_gv311_014b closed 14 _)

/-- Saturday, June 13, and Sunday, June 14, 2026, as closed days. -/
def junWeekend2026 (d : Date) : Bool := d == ⟨2026, 6, 13⟩ || d == ⟨2026, 6, 14⟩

/-- **§ 311.014(b) changes the result.** Wages due June 13, 2024; the second
anniversary, June 13, 2026, is a Saturday. Filed Monday, June 15: timely with
the extension, late without it; filed June 16: late either way. -/
theorem weekend_extends_deadline :
    s202 junWeekend2026 ⟨2024, 6, 13⟩ ⟨2026, 6, 15⟩ = true ∧
    s202 (fun _ => false) ⟨2024, 6, 13⟩ ⟨2026, 6, 15⟩ = false ∧
    s202 junWeekend2026 ⟨2024, 6, 13⟩ ⟨2026, 6, 16⟩ = false := by
  decide

/-- What the February 28 choice decides (the Code Construction Act points to it).
Wages due February 29, 2024; filed March 1, 2026; no closed days, to isolate the
count: late under `secondAnniversary`, timely under the March 1 count. (In 2026
February 28 is a Saturday; § 311.014(b) would carry both to Monday, March 2.) -/
theorem mar1_reading_differs :
    s202 (fun _ => false) ⟨2024, 2, 29⟩ ⟨2026, 3, 1⟩ = false ∧
    (Date.le ⟨2026, 3, 1⟩ (secondAnniversaryMar1 ⟨2024, 2, 29⟩)) = true := by
  decide

/-- **A timely action can fall outside § 62.204(1).** Employment ends
January 31, 2024; final wages fall due February 6, 2024 (six days later, as
§ 61.014(a) allows on discharge); filed February 5, 2026: timely under § 62.202
whatever days are closed, but not employed "at any time during the two years
preceding the institution of the action". § 62.204 says only that the plaintiff
"recovers if" its findings are made, so this shows only that it does not reach
the case. -/
theorem timely_but_outside_204_window :
    ∃ lastDay due filed : Date, lastDay.le due = true ∧
      (∀ closed, s202 closed due filed = true) ∧ s204_1 false lastDay filed = false :=
  ⟨⟨2024, 1, 31⟩, ⟨2024, 2, 6⟩, ⟨2026, 2, 5⟩, by decide,
    fun closed => extension_never_shortens closed _ _ (by decide), by decide⟩

/-! ### Worked cases (illustrative rate: $10.00 an hour) -/

-- 40 hours at $9.50 in cash: $20 short, $40 owed under § 62.201.
example : s201 10_00 { hoursWorked := 40, cashWage := 380_00 } = 40_00 := by
  simp [s201, unpaidWages, s051, s151, hoursDue, s054, wagePaid, s052a, s052b, s053Credit, s053]

-- The same, with $30 of meals customarily furnished and stated on the earnings statement: no liability.
example : s201 10_00
    { hoursWorked := 40, cashWage := 380_00, mealsLodgingCost := 30_00,
      customarilyFurnished := true, separatelyStated := true } = 0 := by
  simp [s201, unpaidWages, s051, s151, hoursDue, s054, wagePaid, s052a, s052b, s053Credit, s053]

/-! ### Questions for case law: each choice above, left open on purpose
(see `OpenQuestion` in `TxLaw.Rules.Core`). -/

namespace CaseLaw

/-- `s051`, `compliant` and everything built on them (`averaging_matters`). -/
def measuringPeriod : OpenQuestion where
  sections := [(.LA, "62.051")]
  question := "Over what period is compliance with § 62.051 measured: each hour separately, \
    the workweek, or the pay period?"
  assumed := "The pay period: the minimum wage times the hours due, against the total wage \
    paid (`s051`, `compliant`), not hour by hour (`perHourCompliant`)."

/-- `unpaidWages`, `s201` and the liability theorems. -/
def meaningOfUnpaidWages : OpenQuestion where
  sections := [(.LA, "62.201")]
  question := "Are 'the unpaid wages' of § 62.201 the shortfall below the minimum wage, or all \
    wages left unpaid for the hours in question?"
  assumed := "The shortfall below the minimum wage due (`unpaidWages`)."

/-- `s201` and the liability theorems. -/
def violationsListed : OpenQuestion where
  sections := [(.LA, "62.201")]
  question := "Does § 62.201's list ('Section 62.051, 62.052, 62.053, or 62.054') create \
    separate violations, or name the rules (§§ 62.052–62.054) used to decide whether the \
    § 62.051 minimum wage was paid?"
  assumed := "The latter: liability arises only through a shortfall under § 62.051 computed \
    with §§ 62.052–62.054 (`s201`, `unpaidWages`, `wagePaid`, `hoursDue`)."

/-- `wagePaid` (`amount3m`). -/
def tippedMealCredit : OpenQuestion where
  sections := [(.LA, "62.052"), (.LA, "62.053")]
  question := "For a tipped employee, is the § 62.053 meal and lodging credit added to the \
    amount § 62.052(a) takes from 29 U.S.C. § 203(m), or is it already part of that amount?"
  assumed := "Added on top; the § 203(m) amount is taken to exclude board and lodging \
    (`wagePaid`, `amount3m`)."

/-- `secondAnniversary`, `s202`, `s204_1` (`mar1_reading_differs`). -/
def leapDayAnniversary : OpenQuestion where
  sections := [(.LA, "62.202"), (.GV, "311.005"), (.GV, "311.014")]
  question := "When unpaid wages are due on February 29, is the 'second anniversary' under \
    § 62.202 February 28 two years later, as Gov't Code §§ 311.005(12) and 311.014(c) point, \
    or March 1?"
  assumed := "February 28, counting 24 months under §§ 311.005(12) and 311.014(c) \
    (`secondAnniversary`)."

theorem measuringPeriod_settled : Settled measuringPeriod := sorry
theorem meaningOfUnpaidWages_settled : Settled meaningOfUnpaidWages := sorry
theorem violationsListed_settled : Settled violationsListed := sorry
theorem tippedMealCredit_settled : Settled tippedMealCredit := sorry
theorem leapDayAnniversary_settled : Settled leapDayAnniversary := sorry

end CaseLaw

end TxLaw.Rules.LA.MinimumWageAct
