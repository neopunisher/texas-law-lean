import TxLaw.Rules.Core
import TxLaw.Rules.Houston.Common
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 14 (part 5): Article III, sick leave and
injury; Article IV, military leave

Written from the printed code (Supplement No. 92; Chapter 14 as amended in its
entirety by Ord. No. 2015-1300 and, for fire fighters, Ord. No. 2017-462), in
three passes:

1. **Types** – hours in tenths, benefit years, rates in cents.
2. **The text, clause by clause** – active status and the benefit year
   (§ 14-220), who is covered (§§ 14-221, 14-225, 14-142(4)), outside work and charging
   (§§ 14-222, 14-223), the benefit amount (§ 14-224), injury leave
   (§ 14-226), the 64-hour verification rule (§ 14-227), coordination with
   other benefits (§ 14-228), the accommodation rule (§ 14-229), the
   compensable plan's allowance, annual addition, 1,040-hour threshold and
   payout (§ 14-231), personal leave hours (§ 14-232), frozen days (§ 14-233),
   wellness leave (§§ 14-235, 14-245), the modified plan's accrual, FIFO
   charging, valuation and discharge pay (§§ 14-241 to 14-244), and military
   leave and differential pay (§§ 14-251 to 14-256).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **A repealed state section.** §§ 14-252 and 14-254 rely on "section 431.005
  of the Texas Government Code" for full-pay military leave. No such section is
  in the Government Code now; the paid leave for public employees on military
  duty is § 437.202 (Acts 2013, 83rd Leg., ch. 1217). § 14-254's carve-out
  ("shall not be payable for any period during which the employee is entitled
  to compensation thereunder") points at nothing as written; read as pointing
  to § 437.202, its paid workdays a fiscal year come first
  (`state_paid_days_come_first`): 15 under Subsection (a), and up to 7 more
  under (a-1) for a state disaster call-up (`statePaidWorkdays`).
* **Two readings of coordination.** § 14-228 says sick benefits "shall be
  reduced by an amount equal to the other benefits", and then "so that the
  employee shall not receive more than an amount equal to his base salary".
  The first is a full offset; the second only trims what exceeds base pay. For
  a part-day benefit they differ (`coordination_readings_differ`); for a full
  day they agree (`coordination_full_day_agree`).
* **A short suspension.** § 14-220 says more than 80 consecutive unpaid hours
  "for any reason" is not active status, and also that suspensions "of 15
  calendar days or less" are; 15 calendar days can hold 88 work hours
  (`suspension_readings_differ`).
* **One long absence.** § 14-227's "each absence ... after 64 hours ... whether
  taken cumulatively or in a single event" may or may not reach the absence that
  itself runs past 64 hours (`verification_readings_differ`).

Checked and consistent: the October "addition" of § 14-231(d) is "additional
sick leave time allowance hours in an amount equal to the difference between the
number of hours received and the number of hours used", on top of the unused
hours, which stay in the balance; each unused hour is matched once more
(`unused_hours_count_twice`), up to the 1,040-hour ceiling. The text calls it
"the annualized addition for unused hours", so this is a designed bonus, not a
double count by mistake. 26 biweekly allowances of 2.5 hours make exactly the
65-hour yearly cap, and a 27-period year is held to 65 (`allowance_fits_cap`);
the modified plan's monthly accrual makes 15 days a year (`fifteen_days`);
the personal-leave tables never give more for more sick use
(`personal_leave_nonincreasing`); § 14-220's 15-day line for suspensions is
also § 14-182(c)'s line for an appeal.

Not modelled: what is a "bona fide" illness (§ 14-220), a "reasonable
accommodation" or "undue hardship" (§ 14-229), Bool inputs where they matter;
the long-term disability option (§ 14-234); restoration after a military leave
(§ 14-225(b)); Executive Order 1-33. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch14SickAndMilitaryLeave

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state's paid military leave for public employees (the successor to the
§ 431.005 the ordinance names), Chapter 143's sick leave rule for police and
fire, and the specific-over-general canon. -/
def cites : List (Code × String) := [(.GV, "437.202"), (.LG, "143.045"), (.GV, "311.026")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["14-142", "14-220", "14-221", "14-222", "14-223", "14-224", "14-225", "14-226", "14-227", "14-228",
   "14-229", "14-231", "14-232", "14-233", "14-235", "14-241", "14-242", "14-243", "14-244",
   "14-245", "14-252", "14-253", "14-254", "14-255", "14-256"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. General rules: §§ 14-220 to 14-229 -/

/-- § 14-220 "Benefit year means a plan year commencing on September 1 of each
calendar year and ending on August 31 of the next". The calendar year in which
the benefit year containing `d` began. -/
def benefitYear (d : Day) : Nat :=
  let (y, m, _) := d.ymd
  if 9 ≤ m then y else y - 1

/-- § 14-220 "Activestatus": kept during paid leave, "an unpaid absence of 80
consecutive work hours or less", and "temporary disciplinary suspensions of 15
calendar days or less". `suspensionDays` is the length of the suspension that
the absence is, `0` if it is not one. **A choice:** the sentence naming
suspensions decides a suspension, over "in excess of 80 consecutive work hours
for any reason" (the specific over the general; Gov't Code § 311.026 states that
canon for statutes). -/
def activeStatus (unpaidConsecutiveHours suspensionDays : Nat) : Bool :=
  if suspensionDays = 0 then unpaidConsecutiveHours ≤ 80 else suspensionDays ≤ 15

/-- § 14-220, the other reading: "in excess of 80 consecutive work hours for any
reason" takes in a suspension's hours too. -/
def activeStatusAnyReason (unpaidConsecutiveHours suspensionDays : Nat) : Bool :=
  unpaidConsecutiveHours ≤ 80 && suspensionDays ≤ 15

/-- § 14-220 "Full-time means regularly assigned to work not less than 40 hours
per week"; § 14-221: no benefits for part-time or emergency employees, and "No
employee may be covered by both plans." -/
def coveredBySickLeave (weeklyHours : Nat) (emergency : Bool) : Bool :=
  40 ≤ weeklyHours && !emergency

/-- § 14-222: "No employee shall engage in any outside employment on any day for
which the employee has requested or received compensable or uncompensated sick
leave", nor workers' compensation benefits. -/
def outsideWorkViolation (sickOrCompDay workedOutside : Bool) : Bool :=
  sickOrCompDay && workedOutside

/-- § 14-223: benefits "will only be charged for days and hours upon which an
employee is regularly scheduled to work", never overtime hours. Hours charged. -/
def hoursCharged (absentHours scheduledHours : Nat) : Nat := min absentHours scheduledHours

/-- § 14-224: benefits on "then current base pay plus any permanent pay
components, such as longevity pay, assignment pay or bilingual pay". Cents per
hour. -/
def benefitRate (base longevity assignment bilingual : Cents) : Cents :=
  base + longevity + assignment + bilingual

/-- § 14-225(a): the modified plan is open only to those "employed by the city
since on or before August 31, 1985, without a break in service" who did not
convert to the income protection plan; everyone else is in the compensable
plan, save for reinstatement after a layoff (§ 14-225(b), `plan`). -/
inductive Plan where
  | compensable | modified
  deriving DecidableEq, Repr

/-- § 14-142(4): an employee "laid off under the Rule 11 provisions and placed on
a reemployment list who returns to regular employment": the plan "participated
in at the time of layoff", the layoff's effective date and the day of return. -/
structure Layoff where
  planThen : Plan
  effective : Day
  returned : Day

/-- § 14-225(b): a rehire after a break in service is in the compensable plan
"unless entitled to restoration of modified sick leave plan membership ...
following a layoff"; § 14-142(4): one who returns "within one year of the layoff
effective date, shall be immediately reinstated to" the plan held at layoff.
`layoff` is the layoff the employee has returned from, if that was the break;
it then decides alone. -/
def plan (hired : Day) (breakSince converted : Bool) (layoff : Option Layoff := none) : Plan :=
  match layoff with
  | some l => if l.returned ≤ plusYears l.effective 1 then l.planThen else .compensable
  | none =>
    if hired ≤ date 1985 8 31 && !breakSince && !converted then .modified else .compensable

/-- § 14-226(a), (c): injury leave "not to exceed 12 months' duration", and then
council may grant more "not to exceed an additional 12 months, to be granted in
increments of three months". Months of extension asked for. -/
def injuryExtensionOk (months : Nat) : Bool := months ≤ 12 && months % 3 == 0

/-- § 14-227: "each absence for an eligible reason after 64 hours within a
benefit year ... must be verified by an attending health care provider's
statement". Hours used before this absence. **A choice:** "whether taken
cumulatively or in a single event" describes how the 64 hours were used, so the
absence that itself runs past them needs no statement under this rule. -/
def needsVerification (usedBefore : Nat) (shiftsOfUnusualDuration : Bool) : Bool :=
  !shiftsOfUnusualDuration && 64 ≤ usedBefore

/-- § 14-227, the other reading: "in a single event" reaches the one absence that
goes past 64 hours. `hours` is the length of this absence. -/
def needsVerificationInEvent (usedBefore hours : Nat) (shiftsOfUnusualDuration : Bool) : Bool :=
  !shiftsOfUnusualDuration && 64 < usedBefore + hours

/-- § 14-228(2): coordination "shall not extend to payments expressly made
thereunder for the reimbursement of actual medical expenses". What is left of a
payment to coordinate: the `other` of the two readings below. Cents. -/
def coordinable (payment medicalReimbursement : Cents) : Cents := payment - medicalReimbursement

/-- § 14-228, read as a full offset: "reduced by an amount equal to the other
benefits". `other` is what `coordinable` leaves. Cents. -/
def coordinatedOffset (benefit other : Cents) : Cents := benefit - other

/-- § 14-228, read as a cap: reduced only "so that the employee shall not receive
more than an amount equal to his base salary plus any other permanent pay
components". -/
def coordinatedCap (benefit other cap : Cents) : Cents := min benefit (cap - other)

/-- § 14-229(c): the commission "shall not transfer the employee to another
department if there is a vacancy in the employee's department that the employee
is qualified to perform with or without reasonable accommodation"; (f) the
employee pays his own physician, "The city shall pay all other costs". -/
def mayTransferOut (qualifyingVacancyAtHome : Bool) : Bool := !qualifyingVacancyAtHome

/-! ## 2. The compensable sick leave plan: §§ 14-231 to 14-235

Hours in tenths: `25` is 2.5 hours, `10400` is 1,040 hours. -/

/-- § 14-231(b): "a biweekly sick leave time allowance of 2.5 hours per biweekly
payroll period up to a maximum of 65 hours per benefit year". -/
def yearlyAllowance (payPeriods : Nat) : Nat := min (25 * payPeriods) 650

/-- § 14-231(d), (f): the October addition: "the difference between the number of
hours received and the number of hours used", but none "that would cause the
employee's available ... hours to exceed 1,040" (520 for classified fire
fighters). **A choice:** the addition is cut to what fits. -/
def threshold (fireFighter : Bool) : Nat := if fireFighter then 5200 else 10400

def octoberAddition (balance received used : Nat) (fireFighter : Bool) : Nat :=
  min (received - used) (threshold fireFighter - balance)

/-- § 14-231(e), (g): on discharge, hours "in excess of 1,040 hours shall be
payable ... at the employee's rate of base pay, plus longevity"; the first
1,040 "shall have no value". Cents, with `rate` per hour. -/
def dischargePay (balance : Nat) (rate : Cents) (fireFighter : Bool) : Cents :=
  (balance - threshold fireFighter) * rate / 10

/-- § 14-232(a): personal leave hours earned, by minutes of sick leave used in
the preceding benefit year. (2) Others: "None 24; From one minute to eight
hours 16; From eight hours and one minute to 16 hours 8; More than 16 hours
None". (1) Classified fire fighters: "None 16; From one minute to eight hours
8; More than 8 hours None". -/
def personalLeave (fireFighter : Bool) (minutesUsed : Nat) : Nat :=
  if fireFighter then
    if minutesUsed = 0 then 16 else if minutesUsed ≤ 480 then 8 else 0
  else
    if minutesUsed = 0 then 24 else if minutesUsed ≤ 480 then 16
    else if minutesUsed ≤ 960 then 8 else 0

/-- § 14-233(a): frozen days are used only on "exhaustion of sick leave time
allowances"; "may not be utilized ... while compensable sick leave plan time
allowances remain available". -/
def mayUseFrozen (allowanceLeft : Nat) : Bool := allowanceLeft == 0

/-- § 14-233(b): frozen days not used, payable "upon termination of employment
... or ... death", at their 31 August 1985 value "regardless of whether the
employee is earning a lesser or greater amount at the time of termination". -/
def frozenPay (days : Nat) (value1985 : Cents) (_currentDaily : Cents) : Cents := days * value1985

/-- §§ 14-224, 14-225(c): "frozen days shall be payable as provided in section
14-224 of this Code when utilized by an active employee", on "then current base
pay plus any permanent pay components". `currentDaily` is that sum for a day. -/
def frozenUsePay (days : Nat) (currentDaily : Cents) : Cents := days * currentDaily

/-- §§ 14-235(a), 14-245: "up to eight hours of wellness leave" each benefit
year; § 14-235(d) unused hours are "canceled on August 31". -/
def wellnessOk (hoursThisYear : Nat) : Bool := hoursThisYear ≤ 8

/-! ## 3. The modified sick leave plan: §§ 14-241 to 14-244

Days in quarters: `5` is 1¼ days. -/

/-- § 14-241(a): "benefit sick days at the rate of 1¼ eight-hour working days
for each full month ... so that they shall be eligible to receive 15 eight-hour
benefit days per benefit year"; (b) "accumulated without limitation". -/
def modifiedAccrualQuarters (fullMonths : Nat) : Nat := 5 * fullMonths

/-- § 14-242: days used are charged "First to frozen days", then to the earliest
year's unused days, and so on to the current year. `buckets` lists balances in
quarter days, oldest first (frozen days first); the result is what remains. -/
def chargeFifo : List Nat → Nat → List Nat
  | [], _ => []
  | b :: bs, n => if n ≤ b then (b - n) :: bs else 0 :: chargeFifo bs (n - b)

/-- § 14-243: a year's per-day value is the average of the daily rate of base
pay plus longevity over the biweekly cycles that began in the year. Cents,
rounded down. -/
def perDayValue (dailyRates : List Cents) : Cents :=
  if dailyRates.isEmpty then 0 else dailyRates.sum / dailyRates.length

/-- § 14-244: on discharge or death, the remaining days of each year are paid at
that year's value (frozen days at their 1985 value). `buckets` pairs quarter
days with per-day values; cents, the total rounded down. -/
def modifiedDischargePay (buckets : List (Nat × Cents)) : Cents :=
  (buckets.map fun (q, v) => q * v).sum / 4

/-! ## 4. Military leave: §§ 14-251 to 14-256 -/

/-- § 14-253(b), (c): on active duty an employee may use "up to eighty (80)
hours of accrued leave per pay period"; "Sick leave hours and no-value PTO
hours may not be used." -/
def militaryLeaveUseOk (hours : Nat) (isSickOrNoValuePto : Bool) : Bool :=
  hours ≤ 80 && !isSickOrNoValuePto

/-- § 14-254(a): an employee "whose military salary is less than his city salary
shall be entitled to compensation for the difference", but not "prior to the
reporting of the employee for the military call up or following the employee's
discharge", nor for any period of state full-pay leave; § 14-256: "limited to a
period of 90 calendar days from the date that the employee is called up, unless
the city council" extends it. Cents for one day `day`; it, `reportedDay` and
`dischargedDay` are counted from call-up. -/
def militaryDifferential (city military : Cents) (day : Nat) (statePaidDay councilExtended : Bool)
    (reportedDay : Nat := 0) (dischargedDay : Option Nat := none) : Cents :=
  if statePaidDay || (90 ≤ day && !councilExtended) || day < reportedDay
      || dischargedDay.any (· < day) then 0
  else city - military

/-- Government Code § 437.202(a): paid leave "for not more than 15 workdays in
a fiscal year"; (a-1): "In addition", for one "called to state active duty ...
in response to a disaster", "not to exceed seven workdays in a fiscal year" —
what § 14-254 means by § 431.005, read forward. The most in one fiscal year. -/
def statePaidWorkdays (stateDisasterDuty : Bool) : Nat :=
  if stateDisasterDuty then 15 + 7 else 15

/-- The section numbers § 14-252 and § 14-254 cite, and the one that carries the
rule now. -/
def citedStateSection : String := "431.005"
def currentStateSection : String := "437.202"

/-- § 14-255: on military leave the employee is "not ... an active employee"
and "For all other purposes ... on leave without pay status". -/
def activeWhileOnMilitaryLeave : Bool := false

/-! ## 5. Statements and proofs -/

/-! ### General -/

/-- 1 September 2026 opens benefit year 2026; 31 August 2026 is in 2025's. -/
example : benefitYear (date 2026 9 1) = 2026 ∧ benefitYear (date 2026 8 31) = 2025 := by decide

/-- Hired 31 August 1985 with no break: modified plan; 1 September 1985:
compensable. -/
example : plan (date 1985 8 31) false false = .modified ∧
    plan (date 1985 9 1) false false = .compensable := by decide

/-- Laid off from the modified plan on 15 January 2026: back by 15 July, still in
it; back after the year, compensable. -/
example :
    plan (date 1980 3 1) true false (some ⟨.modified, date 2026 1 15, date 2026 7 15⟩) = .modified ∧
    plan (date 1980 3 1) true false (some ⟨.modified, date 2026 1 15, date 2027 1 16⟩)
      = .compensable := by decide

/-- A two-week unpaid absence of 80 hours keeps active status; 81 does not; a
16-day suspension does not. -/
example : activeStatus 80 0 = true ∧ activeStatus 81 0 = false ∧ activeStatus 0 16 = false := by
  decide

/-- A 15-day suspension holding 88 work hours: active on the suspension
sentence, not on the "for any reason" sentence. -/
theorem suspension_readings_differ :
    activeStatus 88 15 = true ∧ activeStatusAnyReason 88 15 = false := by decide

/-- Injury extensions come in 3, 6, 9 or 12 months. -/
example : ((List.range 13).filter injuryExtensionOk) = [0, 3, 6, 9, 12] := by decide

/-- The 64th hour needs no note; the next absence does. -/
example : needsVerification 63 false = false ∧ needsVerification 64 false = true := by decide

/-- One 200-hour illness with nothing used before: the readings part. -/
theorem verification_readings_differ :
    needsVerification 0 false = false ∧ needsVerificationInEvent 0 200 false = true := by decide

/-- An $80 payment that only reimburses medical expenses reduces nothing. -/
example : coordinatedOffset 100_00 (coordinable 80_00 80_00) = 100_00 ∧
    coordinatedCap 100_00 (coordinable 80_00 80_00) 100_00 = 100_00 := by decide

/-- A half-day benefit of $100 with $80 of workers' compensation and a $200 day:
$20 on the full offset, $100 on the cap reading. -/
theorem coordination_readings_differ :
    coordinatedOffset 100_00 80_00 = 20_00 ∧ coordinatedCap 100_00 80_00 200_00 = 100_00 := by
  decide

/-- When the benefit is the whole day's pay, the readings agree. -/
theorem coordination_full_day_agree (cap other : Nat) (h : other ≤ cap) :
    coordinatedOffset cap other = coordinatedCap cap other cap := by
  simp only [coordinatedOffset, coordinatedCap]
  show (cap - other : Nat) = min cap (cap - other)
  omega

/-- The cap reading never pays less than the offset reading. -/
theorem cap_reading_ge_offset (b o c : Nat) (h : b ≤ c) :
    coordinatedOffset b o ≤ coordinatedCap b o c := by
  simp only [coordinatedOffset, coordinatedCap]
  show (b - o : Nat) ≤ min b (c - o)
  omega

/-! ### Compensable plan -/

/-- 26 pay periods give exactly 65 hours; 27 are held to 65. -/
theorem allowance_fits_cap : yearlyAllowance 26 = 650 ∧ yearlyAllowance 27 = 650 := by decide

/-- 400 hours on the books, 65 received, 15 used: 50 unused hours stay in the
balance and 50 more are added in October (a matching bonus, as written). -/
theorem unused_hours_count_twice :
    let balance := 4000 + 650 - 150
    octoberAddition balance 650 150 false = 500 ∧ balance + 500 = 5000 := by decide

/-- The addition never pushes the balance past 1,040 hours (520 for fire
fighters). -/
theorem addition_respects_threshold (b r u : Nat) (ff : Bool) (h : b ≤ threshold ff) :
    b + octoberAddition b r u ff ≤ threshold ff := by
  simp only [octoberAddition]; omega

/-- Leaving with 1,100 hours at $30 an hour: 60 hours paid, $1,800; with 1,040,
nothing. -/
example : dischargePay 11000 30_00 false = 1_800_00 ∧ dischargePay 10400 30_00 false = 0 := by
  decide

/-- A fire fighter's threshold is 520: 600 hours pays 80. -/
example : dischargePay 6000 30_00 true = 2_400_00 := by decide

/-- Personal leave: none used, 24 hours; exactly eight hours used, 16; eight
hours and a minute, 8; more than 16 hours, none. -/
example : personalLeave false 0 = 24 ∧ personalLeave false 480 = 16 ∧
    personalLeave false 481 = 8 ∧ personalLeave false 961 = 0 ∧
    personalLeave true 1 = 8 ∧ personalLeave true 481 = 0 := by decide

/-- Using more sick leave never earns more personal leave. -/
theorem personal_leave_nonincreasing (ff : Bool) (a b : Nat) (h : a ≤ b) :
    personalLeave ff b ≤ personalLeave ff a := by
  cases ff <;> simp only [personalLeave, Bool.false_eq_true, ite_true, ite_false] <;>
    by_cases ha0 : a = 0 <;> by_cases hb0 : b = 0 <;>
    by_cases ha1 : a ≤ 480 <;> by_cases hb1 : b ≤ 480 <;>
    by_cases ha2 : a ≤ 960 <;> by_cases hb2 : b ≤ 960 <;>
    simp [ha0, hb0, ha1, hb1, ha2, hb2] <;> omega

/-- Frozen days wait until the allowance is gone. -/
example : mayUseFrozen 1 = false ∧ mayUseFrozen 0 = true := by decide

/-- A frozen day worth $80 in 1985, on $200 a day now: $80 cashed out, $200
used. -/
example : frozenPay 1 80_00 200_00 = 80_00 ∧ frozenUsePay 1 200_00 = 200_00 := by decide

/-! ### Modified plan -/

/-- Twelve full months make 15 days (60 quarter days). -/
theorem fifteen_days : modifiedAccrualQuarters 12 = 15 * 4 := by decide

/-- Using 7 days against 3 frozen days, 2 from 2020 and 10 from 2021: frozen days
go first, then 2020's, then 2 of 2021's (in quarter days). -/
example : chargeFifo [12, 8, 40] 28 = [0, 0, 32] := by decide

/-- FIFO charging takes exactly the days used when there are enough. -/
theorem fifo_preserves_total (bs : List Nat) (n : Nat) (h : n ≤ bs.sum) :
    (chargeFifo bs n).sum + n = bs.sum := by
  induction bs generalizing n with
  | nil => simp at h; simp [chargeFifo, h]
  | cons b bs ih =>
    simp only [chargeFifo]
    split
    · simp; omega
    · simp only [List.sum_cons] at h ⊢
      have := ih (n - b) (by omega)
      omega

/-- Valuation: daily rates of $200 and $210 average to $205. -/
example : perDayValue [200_00, 210_00] = 205_00 := by decide

/-- Discharge pay adds each year's days at its own value: 3, 2 and 8 days. -/
example : modifiedDischargePay [(12, 150_00), (8, 200_00), (32, 205_00)] = 2_490_00 := by decide

/-- One month's accrual, 1¼ days, at $200 a day is $250. -/
example : modifiedDischargePay [(modifiedAccrualQuarters 1, 200_00)] = 250_00 := by decide

/-! ### Military leave -/

/-- The cited section is not the one that now carries the rule. -/
theorem cited_section_moved : citedStateSection ≠ currentStateSection := by decide

/-- City $250 a day, military $180: $70 a day, not on a state paid day, and not
from day 90 unless the council extends. -/
theorem state_paid_days_come_first :
    militaryDifferential 250_00 180_00 5 true false = 0 ∧
    militaryDifferential 250_00 180_00 20 false false = 70_00 ∧
    militaryDifferential 250_00 180_00 90 false false = 0 ∧
    militaryDifferential 250_00 180_00 90 false true = 70_00 := by decide

/-- Nothing before reporting on day 10 or after discharge on day 30; both of
those days are paid. A state disaster call-up has 22 state-paid workdays. -/
example : militaryDifferential 250_00 180_00 3 false false 10 = 0 ∧
    militaryDifferential 250_00 180_00 10 false false 10 = 70_00 ∧
    militaryDifferential 250_00 180_00 30 false false 0 (some 30) = 70_00 ∧
    militaryDifferential 250_00 180_00 50 false false 0 (some 30) = 0 ∧
    statePaidWorkdays false = 15 ∧ statePaidWorkdays true = 22 := by decide

/-- A military salary above the city salary earns no differential. -/
example : militaryDifferential 180_00 250_00 10 false false = 0 := by decide

/-- 80 hours of vacation a pay period may be used; sick hours may not. -/
example : militaryLeaveUseOk 80 false = true ∧ militaryLeaveUseOk 8 true = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def coordination : OpenQuestion where
  sections := [(.LG, "143.045")]
  question := "Houston Code § 14-228: are sick leave benefits reduced by the full amount \
    of other wage-replacement benefits, or only so far as needed to keep the total at base \
    pay?"
  assumed := "Both readings are modelled (`coordinatedOffset`, `coordinatedCap`)."

def suspensionAsUnpaidAbsence : OpenQuestion where
  sections := [(.GV, "311.026")]
  question := "Houston Code § 14-220: is an employee on a suspension of 15 calendar days \
    or less, but more than 80 consecutive work hours, on active status for sick leave \
    purposes?"
  assumed := "Yes: the sentence on suspensions governs (`activeStatus`)."

def verificationSingleEvent : OpenQuestion where
  sections := [(.LG, "143.045")]
  question := "Houston Code § 14-227: must the one absence that itself runs past 64 hours \
    in a benefit year be verified by a provider's statement?"
  assumed := "No: only absences after 64 hours have been used (`needsVerification`)."

def militaryCrossReference : OpenQuestion where
  sections := [(.GV, "437.202")]
  question := "Houston Code §§ 14-252, 14-254 cite Government Code § 431.005, which no \
    longer exists; is the reference read as to § 437.202?"
  assumed := "Yes: state paid days (`statePaidWorkdays`) displace the differential."

theorem coordination_settled : Settled coordination := sorry
theorem suspensionAsUnpaidAbsence_settled : Settled suspensionAsUnpaidAbsence := sorry
theorem verificationSingleEvent_settled : Settled verificationSingleEvent := sorry
theorem militaryCrossReference_settled : Settled militaryCrossReference := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch14SickAndMilitaryLeave
