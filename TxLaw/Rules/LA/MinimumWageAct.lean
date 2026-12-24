import TxLaw.Rules.Core

/-!
# Labor Code §§ 62.051–62.053, 62.201, 62.202, 62.205: Texas Minimum Wage Act —
# tipped employees, meal and lodging credits, liability, limitations, fees

From the official text (current through 2025), with §§ 62.003, 62.054, 62.151,
62.204 and 61.014, Labor Code § 1.002 and Gov't Code §§ 311.005, 311.014 and
311.016 (construction, applied to the Labor Code by § 1.002). Parts: 1. Types
(one pay period of one employee; cents, whole hours, `Day`s); 2. the
text, one definition per subdivision; 3. statements and proofs.

Given, not modelled: the federal minimum wage (`rate`, cents an hour; § 62.051
adopts "the federal minimum wage under Section 6" and federal law is not on
disk; figures in worked cases are illustrative); the amount "described as paid
to a tipped employee under" 29 U.S.C. § 203(m) (`amount3m`); which days are legal
holidays (`Holidays`; Saturdays and Sundays are computed).

Choices, each recorded in `CaseLaw`: the measuring period (`s051`;
`averaging_matters`, `compliant_is_aggregate`); "unpaid wages" (`unpaidWages`);
the § 62.201 list read as the rules for deciding whether § 62.051 was met
(`s201`); the § 62.053 credit added to the § 203(m) amount (`wagePaid`); and the
"second anniversary" of February 29, where the Code Construction Act points to
February 28 (`secondAnniversary`; `mar1_reading_differs` shows only what that
decides). Also shown: § 311.014(b), which reaches "any period", extends the
§ 62.202 deadline (`weekend_extends_deadline`, `holiday_extends_deadline`); a
timely action can fall outside
§ 62.204(1) (`timely_but_outside_204_window`). Drafting point: § 62.201 names
"Subchapter C", but Chapter 62 as printed has Subchapters A, B, D and E only.

Not modelled: § 62.057; which paragraph of §§ 62.152–62.154 and 62.157 an
exemption rests on (the section is named, the paragraph is a finding; the ages
of § 62.155, the months and receipts of § 62.158 and the agriculture exception
of § 62.159 are computed); §§ 62.006, 62.0515; who is an employer or employee
(§ 62.002); FLSA coverage and the due date (facts); §§ 62.203, 62.204(2)–(3);
what is "reasonable" in §§ 62.053 and 62.205 (given figures). A reading aid,
not legal advice.
-/

namespace TxLaw.Rules.LA.MinimumWageAct

/-! ## 1. Types -/

/-- The person § 62.155 asks about. -/
structure Youth where
  /-- Age in completed years. -/
  age : Nat
  /-- "a high school graduate or a graduate of a vocational training program". (1) -/
  graduate : Bool := false
  /-- "a student regularly enrolled in a high school, college, university, or
  vocational training program". (2) -/
  enrolledStudent : Bool := false
  /-- "a person who is employed in agriculture and whose pay is computed on a
  piece rate": outside (1) and (2). -/
  agriculturalPieceRate : Bool := false
  /-- "has a disability". (3) -/
  disability : Bool := false
  /-- "a client of vocational rehabilitation". (3)(B) -/
  vocationalRehabilitationClient : Bool := false
  /-- "participating in a cooperative school-work program". (3)(C) -/
  cooperativeSchoolWork : Bool := false
  deriving DecidableEq, Repr

/-- The "amusement or recreational establishment" § 62.158 asks about. -/
structure Establishment where
  /-- Months it operates "in a calendar year". (1) -/
  monthsOperated : Nat
  /-- Total receipts, in cents, for six months "of the preceding calendar
  year" (the six the employer points to: "any six months"). (2) -/
  sixMonthsReceipts : Nat
  /-- Total receipts, in cents, "for the other six months of the year". (2) -/
  otherSixMonthsReceipts : Nat
  deriving DecidableEq, Repr

/-- The exemption of Subchapter D claimed for this employment, by section. -/
inductive Exemption where
  /-- § 62.152(1)–(6): a member of a religious order, a minister, gratuitous
  service to a "religious, educational, charitable, or nonprofit organization",
  the Scouts, such an organization's camp, or house parents (a finding). -/
  | religiousOrNonprofit
  /-- § 62.153(1)–(3): "a bona fide executive, administrative, or professional
  capacity", "an outside salesperson or collector ... paid a commission", or one
  "who performs services for a political subdivision as an elected official or
  as a member of a legislative body" (a finding). -/
  | professionalSalesOrOfficial
  /-- § 62.154(1)–(2): "domestic services in or about a private home", or living
  there and furnishing "personal care for a resident of the home" (a finding). -/
  | domestic
  /-- § 62.155: certain youths and students. -/
  | youthOrStudent (y : Youth)
  /-- § 62.156: services performed "while imprisoned in the institutional
  division of the Texas Department of Criminal Justice or while confined in a
  local jail". -/
  | inmate
  /-- § 62.157: "the employer's brother, sister, brother-in-law, sister-in-law,
  child, spouse, parent, son-in-law, daughter-in-law, ward, or person in loco
  parentis to the employee". -/
  | family
  /-- § 62.158: employment in certain amusement and recreational establishments. -/
  | seasonalAmusement (e : Establishment)
  /-- § 62.159(a): "An employer that is not liable for payment of contributions
  to the unemployment compensation fund ... except with respect to employment
  of a person in agriculture." -/
  | noUnemploymentContributions (liableForContributions inAgriculture : Bool)
  /-- § 62.160(a): "employment of a person in dairy farming". -/
  | dairyFarming
  /-- § 62.160(b): "Sections 62.051-62.054 do not apply to an agricultural
  employer with respect to an employee engaged in the production of livestock". -/
  | livestockProduction
  /-- § 62.161: a nonprofit charitable organization serving "clients with
  disabilities" that "complies with federal regulations covering those
  activities is considered to have complied with this chapter". -/
  | shelteredWorkshop
  deriving DecidableEq, Repr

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
  /-- The exemption claimed for this employment under §§ 62.152–62.161, if any. -/
  exemption : Option Exemption := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 62.155: a person who "(1) is less than 18 years of age and is not a high
school graduate or a graduate of a vocational training program, other than a
person who is employed in agriculture and whose pay is computed on a piece
rate; (2) is less than 20 years of age and is a student regularly enrolled ...,
other than [the same]; or (3) has a disability and who is: (A) not more than
21 years of age; (B) a client of vocational rehabilitation; and
(C) participating in a cooperative school-work program". -/
def s155 (y : Youth) : Bool :=
  (y.age < 18 && !y.graduate && !y.agriculturalPieceRate)
    || (y.age < 20 && y.enrolledStudent && !y.agriculturalPieceRate)
    || (y.disability && y.age ≤ 21 && y.vocationalRehabilitationClient && y.cooperativeSchoolWork)

/-- § 62.158: an establishment that "(1) does not operate for more than seven
months in a calendar year; or (2) had average receipts for any six months of
the preceding calendar year of not more than 33-1/3 percent of its average
receipts for the other six months of the year". Both averages are over six
months, so a third of the average is a third of the total. -/
def s158 (e : Establishment) : Bool :=
  e.monthsOperated ≤ 7 || 3 * e.sixMonthsReceipts ≤ e.otherSixMonthsReceipts

/-- § 62.159(a): not liable for unemployment contributions, "except with
respect to employment of a person in agriculture". -/
def s159a (liableForContributions inAgriculture : Bool) : Bool :=
  !liableForContributions && !inAgriculture

/-- Whether the exemption claimed holds: §§ 62.155, 62.158 and 62.159 on their
terms, the others as found. -/
def Exemption.applies : Exemption → Bool
  | .youthOrStudent y => s155 y
  | .seasonalAmusement e => s158 e
  | .noUnemploymentContributions liable ag => s159a liable ag
  | _ => true

/-- § 62.151: the chapter does "not apply to a person covered by the Fair Labor
Standards Act"; with the Subchapter D exemptions, whether the chapter reaches
this employment at all. -/
def s151 (p : Period) : Bool := !p.flsaCovered && !p.exemption.any (·.applies)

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

/-- Every hour, separately, paid at least `rate`. -/
def perHourCompliant (rate : Nat) (pays : List Nat) : Bool := pays.all (rate ≤ ·)

/-- The pay for all the hours together at least `rate` times the hours. -/
def aggregateCompliant (rate : Nat) (pays : List Nat) : Bool :=
  rate * pays.length ≤ pays.sum

/-! ### Dates, for § 62.202 -/

/-- The "second anniversary" of a date: the same month and day two years later.
Labor Code § 1.002 applies the Code Construction Act; Gov't Code § 311.005(12)
says "'Year' means 12 consecutive months", so two years are 24 months counted
from a particular day, and § 311.014(c) ends such a period on the same day of
the concluding month "unless there are not that many days in the concluding
month, in which case the period ends on the last day of that month".
**A choice** (the one those rules point to, and what `plusYears` gives):
February 29 runs to February 28. -/
def secondAnniversary (d : Day) : Day := plusYears d 2

/-- The reading the Code Construction Act does not take: February 29 runs to
March 1. Kept only to show what the choice decides (`mar1_reading_differs`). -/
def secondAnniversaryMar1 (d : Day) : Day :=
  let (y, m, dd) := d.ymd
  if m == 2 && dd == 29 then date (y + 2) 3 1 else plusYears d 2

/-- Gov't Code § 311.014(b): "If the last day of any period is a Saturday,
Sunday, or legal holiday, the period is extended to include the next day that is
not a Saturday, Sunday, or legal holiday." `holiday d` says `d` is a legal
holiday (given). `Day.rollPast` looks at most 31 days ahead: a limit of the
model, not of the text. -/
def gv311_014b (holiday : Holidays) (d : Day) : Day :=
  d.rollPast fun x => isWeekend x || holiday x

/-- § 62.202: the action "must be brought not later than the second anniversary
of the date on which the unpaid wages are due and payable". The limitations
period is "any period" within Gov't Code § 311.014(b), so a last day that is a
Saturday, Sunday or legal holiday is extended. -/
def s202 (holiday : Holidays) (due filed : Day) : Bool :=
  filed ≤ gv311_014b holiday (secondAnniversary due)

/-- § 62.204(1): the plaintiff "is or has been employed by the defendant at any
time during the two years preceding the institution of the action", given the
last day of employment (on or before filing), or `none` if still employed. Two
years are counted as in `secondAnniversary`. -/
def s204_1 (lastDay : Option Day) (filed : Day) : Bool :=
  match lastDay with
  | none => true
  | some d => filed ≤ secondAnniversary d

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

/-- An exemption that holds leaves no liability under the chapter. -/
theorem exempt_no_liability (rate : Nat) (p : Period) (e : Exemption)
    (he : p.exemption = some e) (ha : e.applies = true) : s201 rate p = 0 := by
  simp [s201, unpaidWages, s051, s151, he, ha]

/-- § 62.155, at its edges: "less than 18" (17 is exempt, 18 is not, and at 17 a
graduate is not); "less than 20" for a student (19, not 20); "not more than 21"
for (3) (21, not 22); and piece-rate farm work is outside (1) and (2). -/
theorem youth_thresholds :
    s155 { age := 17 } = true ∧ s155 { age := 18 } = false ∧
    s155 { age := 17, graduate := true } = false ∧
    s155 { age := 19, enrolledStudent := true } = true ∧
    s155 { age := 20, enrolledStudent := true } = false ∧
    s155 { age := 17, agriculturalPieceRate := true } = false ∧
    s155 { age := 21, disability := true, graduate := true, vocationalRehabilitationClient := true,
           cooperativeSchoolWork := true } = true ∧
    s155 { age := 22, disability := true, graduate := true, vocationalRehabilitationClient := true,
           cooperativeSchoolWork := true } = false := by decide

/-- § 62.158: seven months of operation is exempt, eight is not unless the
receipts test is met; receipts of $10,000 against $30,000 are "not more than
33-1/3 percent", $10,000.01 are more. § 62.159(a): no exemption for a person
employed in agriculture. -/
theorem establishment_thresholds :
    s158 ⟨7, 1, 1⟩ = true ∧ s158 ⟨8, 1, 1⟩ = false ∧
    s158 ⟨12, 10_000_00, 30_000_00⟩ = true ∧ s158 ⟨12, 10_000_01, 30_000_00⟩ = false ∧
    s159a false false = true ∧ s159a false true = false := by decide

/-- The age decides: 40 hours unpaid at an illustrative $10 an hour is $800 of
liability for an 18-year-old non-graduate and none for a 17-year-old. -/
example :
    s201 10_00 { hoursWorked := 40, cashWage := 0, exemption := some (.youthOrStudent { age := 17 }) } = 0 ∧
    s201 10_00 { hoursWorked := 40, cashWage := 0, exemption := some (.youthOrStudent { age := 18 }) }
      = 800_00 := by decide

/-- § 62.153(3): an appointed member of a political subdivision's legislative
body is within the exemption though not elected; 40 unpaid hours give no
liability under the chapter. -/
example :
    s201 10_00 { hoursWorked := 40, cashWage := 0, exemption := some .professionalSalesOrOfficial }
      = 0 := by decide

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
    (hh : hoursDue p = pays.length) (hc : p.cashWage = pays.sum) :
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

theorem day_le_trans {a b c : Day} (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c := Nat.le_trans h1 h2

theorem le_nextDay (d : Day) : d ≤ d.plus 1 := Nat.le_succ d.n

theorem le_gv311_014b (holiday : Holidays) (d : Day) : d ≤ gv311_014b holiday d :=
  Day.le_rollPast _ d 31

/-- § 311.014(b) only extends: an action filed by the second anniversary is
timely whatever the calendar of holidays. -/
theorem extension_never_shortens (holiday : Holidays) (due filed : Day)
    (h : filed ≤ secondAnniversary due) : s202 holiday due filed = true := by
  simp only [s202, decide_eq_true_eq]
  exact day_le_trans h (le_gv311_014b holiday _)

/-- **§ 311.014(b) changes the result.** Wages due June 13, 2024; the second
anniversary, June 13, 2026, is a Saturday. Filed Monday, June 15: timely with
the extension, late without it; filed June 16: late either way. -/
theorem weekend_extends_deadline :
    s202 noHolidays (date 2024 6 13) (date 2026 6 15) = true ∧
    ¬ date 2026 6 15 ≤ secondAnniversary (date 2024 6 13) ∧
    s202 noHolidays (date 2024 6 13) (date 2026 6 16) = false := by
  decide

/-- **So does a legal holiday.** Wages due May 23, 2024; the second
anniversary, May 23, 2026, is a Saturday, and Monday, May 25 (Memorial Day) is
a legal holiday: Tuesday, May 26 is timely, and would be late were Monday not
a holiday. -/
theorem holiday_extends_deadline :
    s202 (· == date 2026 5 25) (date 2024 5 23) (date 2026 5 26) = true ∧
    s202 noHolidays (date 2024 5 23) (date 2026 5 26) = false := by
  decide

/-- What the February 28 choice decides (the Code Construction Act points to it).
Wages due February 29, 2024; filed March 1, 2026: after the anniversary under
`secondAnniversary`, on it under the March 1 count. (In 2026 February 28 is a
Saturday, so § 311.014(b) carries both to Monday, March 2, and the action is
timely either way.) Wages due February 29, 2028; filed Friday, March 1, 2030:
February 28, 2030 is a Thursday, nothing is extended, and the action is late
under `s202`, timely under the March 1 count. -/
theorem mar1_reading_differs :
    ¬ date 2026 3 1 ≤ secondAnniversary (date 2024 2 29) ∧
    date 2026 3 1 ≤ secondAnniversaryMar1 (date 2024 2 29) ∧
    s202 noHolidays (date 2024 2 29) (date 2026 3 1) = true ∧
    s202 noHolidays (date 2028 2 29) (date 2030 3 1) = false ∧
    date 2030 3 1 ≤ gv311_014b noHolidays (secondAnniversaryMar1 (date 2028 2 29)) := by
  decide

/-- **A timely action can fall outside § 62.204(1).** Employment ends
January 31, 2024; final wages fall due February 6, 2024 (six days later, as
§ 61.014(a) allows on discharge); filed February 5, 2026: timely under § 62.202
whatever days are holidays, but not employed "at any time during the two years
preceding the institution of the action". § 62.204 says only that the plaintiff
"recovers if" its findings are made, so this shows only that it does not reach
the case. -/
theorem timely_but_outside_204_window :
    ∃ lastDay due filed : Day, lastDay ≤ due ∧
      (∀ holiday, s202 holiday due filed = true) ∧ s204_1 (some lastDay) filed = false :=
  ⟨date 2024 1 31, date 2024 2 6, date 2026 2 5, by decide,
    fun holiday => extension_never_shortens holiday _ _ (by decide), by decide⟩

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
