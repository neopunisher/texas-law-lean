import TxLaw.Rules.Core
import TxLaw.Rules.Houston.Common
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 14 (part 4): civil service Rules 14–19 —
hours, overtime, holidays, leave, discipline, records

Written from the printed code (Supplement No. 92; Chapter 14 as amended in its
entirety by Ord. No. 2015-1300, § 14-169 as added by Ord. No. 2022-267), in
three passes:

1. **Types** – hours, rates in cents, days.
2. **The text, clause by clause** – overtime and compensatory time
   (§ 14-168(a)–(c), (e)–(g)), holiday pay (§ 14-168(d)), prenatal, parental
   and infant leave (§ 14-169), the vacation schedule, its caps and payout
   (§ 14-170), funeral and military leave (§ 14-171), leave without pay
   (§ 14-172), outside work (§ 14-173), suspensions and their appeal
   (§ 14-182), conduct reports (§ 14-183), weapons (§ 14-184), reinstatement
   and the commission's 10-day wait (§§ 14-188, 14-189), refusal to testify
   (§ 14-192), record retention (§ 14-204) and payroll certification
   (§ 14-210).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Fifteen work days or ninety days.** § 14-7 (Article I) provides that
  "nothing herein shall prevent" a department director from suspending "for
  reasonable periods not exceeding 15 work days"; § 14-182(c) (Rule 15) lets him
  suspend "for any period of time not to exceed 90 days", with an appeal only
  from 16 days up. A 60-day suspension is within Rule 15 and past the 15 work
  days of Article I (`suspension_limits_conflict`). Whether this is a conflict
  depends on how § 14-7 is read: as a saving proviso it only guarantees the
  power to suspend up to 15 work days and does not forbid longer suspensions,
  which Rule 15 then authorizes; read as a cap, the two conflict. Both were
  enacted together by Ord. No. 2015-1300, so neither is the later law. The
  limits are also counted differently (work days, calendar days).
* **A short-notice call can pay less than a planned one.** § 14-168(d)(8) pays
  short-notice holiday work at 1 + 1½ times the hours worked; (d)(7)b. pays
  full-notice work at 1 + 1 times the hours worked plus holiday pay for the rest
  of the usual day; (8) pays "without regard to the employee's usual shift or
  regular scheduled hours", and (d)(2)'s holiday compensation is only for one
  who "does not work". For an employee whose usual 8-hour day falls on the
  holiday, who was told not to work and is then called in on short notice,
  two hours earn 5 hours' pay; two hours on full notice earn 10
  (`short_notice_pays_less`); short notice pays less whenever the hours
  worked are under two thirds of the usual day (`short_notice_less_iff`).
* **A leave of exactly 180 days cannot be cancelled.** § 14-172(a): the
  commission may approve leave without pay up to "a total of 180 calendar days";
  "A leave for less than 180 days and more than 14 calendar days may be
  cancelled". A leave of exactly 180 days is approvable and not cancellable
  (`exactly_180_not_cancellable`).
* **"Three days" or "three consecutive working days".** § 14-172(c) takes
  "Failure to return within three days from a leave" as evidence of job
  abandonment; § 14-155 requires "three consecutive working days". Ending a
  leave on a Thursday, the employee who is back Monday is outside three
  calendar days but has missed only one working day (`three_days_two_rules`).
  The two do not contradict: § 14-172(c) makes late return only "evidence" of
  abandonment, while § 14-155 deems it; but the measures differ.
* **Holiday hours: wait and be paid, leave and lose them.** § 14-168(d)(9)a.
  pays accrued holiday hours not used within 180 days; (9)e. forfeits those
  unused at separation. The same hours are paid to one who stays to day 181 and
  lost by one who leaves on day 179 (`holiday_hours_stay_or_lose`).
* **What a handgun license takes out of the weapons ban.** § 14-184(a) does
  not extend to "off-duty possession by a handgun license holder in a public
  area as authorized by state law", naming no weapon. A choice: it reaches a
  handgun only (`licenseExceptionWeapon`).

Checked and consistent: the vacation schedule never decreases with service
(`vacation_monotone`); 26 pay periods of sick allowance meet the 65-hour cap
exactly (in the companion file); short suspensions (up to 15 days) and long
ones (16 to 90) cover every whole number of days once
(`suspension_appeal_partition`).

Not modelled: what makes a business activity "tend to impair independence of
judgment" or a weapon "readily capable" of serious injury (§§ 14-183(a),
14-184(a)(1)e.), each a Bool input; the FLSA tests for exempt status
(§ 14-168(a)); furlough plans (§ 14-172(e)–(f)); hearings, oaths, counsel and
files (§§ 14-190, 14-191, 14-193, 14-194, 14-200 to 14-203, 14-211, 14-217).
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch14LeaveAndDiscipline

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Chapter 143 and 174 of the Local Government Code, which § 14-168 carves out
for police and fire, and § 143.046 (vacations) for comparison. -/
def cites : List (Code × String) := [(.LG, "143.046"), (.LG, "174.001"), (.LG, "143.052")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["14-142", "14-168", "14-169", "14-170", "14-171", "14-172", "14-173", "14-182", "14-183", "14-184",
   "14-188", "14-189", "14-192", "14-204", "14-210"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Overtime and compensatory time: § 14-168(a)–(c) -/

/-- § 14-168(a) "Overtime. Time actually worked in excess of 40 hours in a
workweek." "Time actually worked" counts leave and holidays, except a holiday
on a day off that is not worked. -/
def overtimeHours (onDuty paidLeave holidayOnWorkday : Nat) : Nat :=
  onDuty + paidLeave + holidayOnWorkday - 40

/-- § 14-168(c): cash "at the rate of 1½ times their regular rate of pay". Cents,
rounded down. -/
def overtimeCash (rate : Cents) (hours : Nat) : Cents := 3 * rate * hours / 2

/-- § 14-168(c): "compensatory time at the rate of 1½ hours for each overtime
hour worked", and (3)a. "shall not exceed 240". In half hours, so 240 hours is
480. **A choice:** time past the cap is simply not accrued here (federal law
would require it to be paid). -/
def compAccrue (balanceHalfHours overtime : Nat) : Nat := min (balanceHalfHours + 3 * overtime) 480

/-- § 14-168(c)(3)c.: comp time unused after 120 days is paid "at the greater
of" the three-year average rate and the last rate. -/
def compPayoutRate (avg3yr last : Cents) : Cents := max avg3yr last

/-- § 14-168(c)(3)b.: "must be used within 120 calendar days from the date
accrued". -/
def compStillUsable (accrued today : Nat) : Bool := today ≤ accrued + 120

/-- § 14-168(f): the "event-specific procedure" the mayor orders when declaring
"an extraordinary and/or catastrophic condition": the pay grades it extends
eligibility to ("exempt employees in specified pay grades") and any increase
of the quarterly hours or the days for use. What it does not raise stays as in
(e). -/
structure EventProcedure where
  grades : List Nat
  hoursPerQuarter : Nat := 40
  useDays : Nat := 120
  deriving DecidableEq, Repr

/-- § 14-168(e): straight-time comp for an exempt employee, "pay grades 26 and
below", at most "40 hours ... in any calendar year quarter". (f): a procedure
may raise these, but "shall in no case specify pay grades beyond pay grade 29"
and hours "shall in no case exceed 60". `none`: no procedure in force. -/
def exemptCompOk (procedure : Option EventProcedure) (grade hoursThisQuarter : Nat) : Bool :=
  match procedure with
  | none => grade ≤ 26 && hoursThisQuarter ≤ 40
  | some p =>
      (grade ≤ 26 || (p.grades.contains grade && grade ≤ 29)) &&
      hoursThisQuarter ≤ max 40 (min p.hoursPerQuarter 60)

/-- § 14-168(e)(5): used "within 120 calendar days" or "forfeited"; (f)(4): a
procedure may lengthen this, "in no case ... beyond 365 calendar days". -/
def exemptCompUseDays (procedure : Option EventProcedure) : Nat :=
  match procedure with
  | none => 120
  | some p => max 120 (min p.useDays 365)

/-- § 14-168(g): special assignment pay "may not be payable at more [than] 1½
times the employee's regular hourly rate". -/
def assignmentPayOk (rate pay : Cents) : Bool := 2 * pay ≤ 3 * rate

/-! ## 2. Holidays: § 14-168(d)

Pay in cents for one holiday; `rate` is the regular hourly rate. -/

/-- § 14-168(d)(2), (4), (5): scheduled to work and not working, "paid only
holiday compensation at one times the regular rate of pay for the number of
hours the employee is regularly scheduled". -/
def holidayNotWorked (rate : Cents) (scheduled : Nat) : Cents := rate * scheduled

/-- § 14-168(d)(7): full-notice hours worked are paid once and earn "holiday
premium pay" once more; (7)b. if fewer than the scheduled (or usual) hours are
worked, the rest are paid as holiday compensation. -/
def holidayFullNotice (rate : Cents) (worked usual : Nat) : Cents :=
  rate * worked + rate * worked + rate * (usual - worked)

/-- § 14-168(d)(8): short-notice hours are paid once and earn "short notice
premium pay" at "one and one-half times". Cents, rounded down. -/
def holidayShortNotice (rate : Cents) (worked : Nat) : Cents :=
  rate * worked + 3 * rate * worked / 2

/-- § 14-168(d)(3): a day off in lieu "must be granted and taken within 180
calendar days of the holiday or be paid"; (9)a. accrued holiday hours "must be
used on or before the 180th day ... or they shall be paid". Unused hours become
payable after day 180 unless (9)e. forfeited them by an earlier separation;
`separationDay` is `none` while the employee stays. -/
def holidayHoursPaid (holiday today : Nat) (separationDay : Option Nat) : Bool :=
  holiday + 180 < today &&
  (match separationDay with
   | none => true
   | some s => holiday + 180 < s)

/-- § 14-168(d)(9)e.: hours "not used on or before the date an eligible employee
separates ... are forfeited". -/
def holidayHoursForfeited (holiday separationDay : Nat) : Bool := separationDay ≤ holiday + 180

/-- § 14-168(d)(11): no holiday pay for one who is scheduled for and misses,
unpaid, the last workday before "(unless the day is an authorized furlough
day)" or the first after "(unless the day is an authorized furlough day)". Each
day has its own exception. -/
def holidayPayable (missedBeforeUnpaid beforeIsFurlough missedAfterUnpaid afterIsFurlough : Bool) :
    Bool :=
  !(missedBeforeUnpaid && !beforeIsFurlough) && !(missedAfterUnpaid && !afterIsFurlough)

/-! ## 3. Family leave: § 14-169 -/

/-- § 14-169(a): an eligible employee is "a full-time employee who has been
employed ... as a full-time employee for at least six continuous months".
(f): the section is "inapplicable to police officers and fire fighters serving
in positions that are classified under Chapter 143". -/
def familyLeaveEligible (fullTime : Bool) (continuousMonths : Nat)
    (chapter143PoliceOrFire : Bool := false) : Bool :=
  !chapter143PoliceOrFire && fullTime && 6 ≤ continuousMonths

/-- § 14-169(b), (c), (d): hours in a 12-month period. Parental leave: "a maximum
320 hours"; "Beginning September 1, 2023, ... a maximum of 480 hours". -/
inductive FamilyLeave where
  | prenatal | parental | infant
  deriving DecidableEq, Repr

def familyLeaveHours (k : FamilyLeave) (on : Day) : Nat :=
  match k with
  | .prenatal => 160
  | .parental => if date 2023 9 1 ≤ on then 480 else 320
  | .infant => 40

/-! ## 4. Vacation: § 14-170 -/

/-- § 14-170(a), (f): vacation is for "Full-time employees, excluding temporary
employees", and the section is "inapplicable to police officers and fire
fighters serving in positions that are classified under Chapter 143". The
definitions below are for those it applies to. -/
def vacationSectionApplies (fullTime temporary chapter143PoliceOrFire : Bool) : Bool :=
  fullTime && !temporary && !chapter143PoliceOrFire

/-- § 14-170(a): annual hours by year of service. "Years 1 through 4 80 hours
Year 5 120 hours Years 6 and 7 128 hours Years 8 and 9 136 hours Years 10 and
11 144 hours Year 12 152 hours Year 13 160 hours Year 14 168 hours Year 15 176
hours Year 16 184 hours Year 17 192 hours Year 18 and beyond 200 hours". -/
def vacationHours (year : Nat) : Nat :=
  if year ≤ 4 then 80
  else if year = 5 then 120
  else if year ≤ 7 then 128
  else if year ≤ 9 then 136
  else if year ≤ 11 then 144
  else if year ≤ 17 then 152 + 8 * (year - 12)
  else 200

/-- § 14-170(a)(1)–(2): "a maximum of 360 unused hours", or 720 for those
employed on 1 October 2003 with a vacation start before 1 January 2000 and no
gap since. -/
def vacationCap (employedOct2003 startBefore2000 continuous : Bool) : Nat :=
  if employedOct2003 && startBefore2000 && continuous then 720 else 360

/-- § 14-170(a), (c), (e): one year's accrual added to a balance. Nothing accrues
in the first six months but is credited after them; accruals stop at the cap
("accruals shall be suspended"); a personal unpaid leave of 80 or more hours
accrues nothing (left to the caller). A balance already over the cap, as
§ 14-142(5) can restore, is kept: nothing is added to it and nothing taken. -/
def vacationAfterYear (balance year cap : Nat) : Nat :=
  max balance (min (balance + vacationHours year) cap)

/-- § 14-170(c): "No employee will accumulate any vacation leave until he has
been in the city's service for a period of six months", and then gets what
"would have accrued". Hours available after `months` in the first year. -/
def firstYearAvailable (months : Nat) : Nat := if months < 6 then 0 else 80 * months / 12

/-- § 14-170(d)(2): the payout rate is the average hourly base pay of the last
60 days, unless "for at least another 60 calendar day period" the employee
had a higher base pay, then that, plus longevity. -/
def vacationPayoutRate (last60 bestOther60 longevity : Cents) : Cents :=
  max last60 bestOther60 + longevity

/-! ## 5. Other leave: §§ 14-171 to 14-173 -/

/-- § 14-171(b): "In the case of death in the immediate family, the department
director may excuse an employee for as many as three calendar days." -/
def funeralLeaveOk (days : Nat) : Bool := days ≤ 3

/-- § 14-171(d): a member of the uniformed forces "shall not accumulate leaves
with pay during absences which extend for periods of longer than one month".
`left` is the first day away, `returned` the day back; § 1-2: a calendar month,
so an absence that ends by the same date a month on is not longer. -/
def accruesDuringMilitary (left returned : Day) : Bool := decide (returned ≤ plusMonths left 1)

/- One month from 1 February 2028 is 29 days; from 1 March, 31. -/
example : accruesDuringMilitary (date 2028 2 1) (date 2028 3 1) = true ∧
    accruesDuringMilitary (date 2028 2 1) (date 2028 3 2) = false ∧
    accruesDuringMilitary (date 2028 3 1) (date 2028 4 1) = true := by decide

/-- § 14-172(a): who may approve leave without pay of `days` consecutive days
with `priorThisYear` already taken in the 12 months: the department director
"as many as 14 consecutive calendar days" (the text puts no yearly total on
these), the commission at most "90 consecutive calendar days ... at any one
time" but with later "extensions of a leave" up to "a total of 180 ... in one
12-month period"; beyond, the council. A leave of 91 to 180 days is therefore
the commission's, approved in two steps. Military leave is outside these
limits. -/
inductive Approver where
  | departmentDirector | commission | council
  deriving DecidableEq, Repr

def lwopApprover (days priorThisYear : Nat) : Approver :=
  if days ≤ 14 then .departmentDirector
  else if priorThisYear + days ≤ 180 then .commission
  else .council

/-- § 14-172(a): "A leave for less than 180 days and more than 14 calendar days
may be cancelled by the commission upon reasonable notice". -/
def lwopCancellable (days : Nat) : Bool := 14 < days && days < 180

/-- § 14-172(a): the commission may approve leave (with extensions) up to 180
days in a 12-month period. -/
def lwopCommissionMayApprove (totalDays : Nat) : Bool := totalDays ≤ 180

/-- § 14-172(c): "Failure to return within three days from a leave shall be
taken as evidence of job abandonment." Calendar days late. -/
def lwopAbandonmentEvidence (daysLate : Nat) : Bool := 3 < daysLate

/-- § 14-155 (Rule 12), for comparison: "absent for three consecutive working
days". -/
def abandonmentWorkingDays (workingDaysMissed : Nat) : Bool := 3 ≤ workingDaysMissed

/-- § 14-173: outside work needs written authorization, renewed "annually and/or
for each new work assignment"; records kept "for a minimum period of three
years". -/
def outsideWorkOk (authorizedInWriting : Bool) (monthsSinceAuthorization : Nat)
    (newAssignment : Bool) : Bool :=
  authorizedInWriting && monthsSinceAuthorization < 12 && !newAssignment

/-! ## 6. Discipline: §§ 14-182 to 14-192 -/

/-- § 14-7 (Article I): a temporary suspension "for reasonable periods not
exceeding 15 work days". -/
def suspensionOkArticleI (workDays : Nat) : Bool := workDays ≤ 15

/-- § 14-182(c) (Rule 15): "for any period of time not to exceed 90 days". -/
def suspensionOkRule15 (calendarDays : Nat) : Bool := calendarDays ≤ 90

/-- § 14-182(c): "up to 15 calendar days" — no right of appeal (a hearing may
be granted); "16 to 90 calendar days" — a right of appeal. -/
def appealOfRight (calendarDays : Nat) : Bool := 16 ≤ calendarDays && calendarDays ≤ 90

/-- § 14-182(a), (b): noncivil service employees have no commission review;
civil service employees may appeal indefinite suspension, demotion or pay cut,
which take effect immediately on written notice (d). § 14-188(a): "Any regular
employee in the classified service" may also appeal being "retired" or
"transferred"; `regular` is § 14-27's full-time employee past probation. -/
def commissionReview (civilService : Bool) (indefiniteOrDemotionOrPay : Bool) (days : Nat)
    (retiredOrTransferred : Bool := false) (regular : Bool := true) : Bool :=
  civilService &&
  (indefiniteOrDemotionOrPay || (regular && retiredOrTransferred) || appealOfRight days)

/-- § 14-183(c), (d): designated employees report gifts and real property "on
April 30 of each year, for the preceding calendar year". The day the
report is due in `year`. -/
def conductReportDue (year : Nat) : Day := date year 4 30

/-- § 14-184(a)(4)a.: "Any jackknife with a blade over three inches", in
sixteenths of an inch. -/
def jackknifeProhibited (bladeSixteenths : Nat) : Bool := 48 < bladeSixteenths

/-- What is carried, as far as § 14-184(a)'s two exceptions care. -/
inductive Carried where
  | handgun
  | otherFirearm
  | ammunition
  | notFirearmOrAmmunition
  deriving DecidableEq, Repr

/-- § 14-184(a): possession of a listed weapon on duty, in a city vehicle or on
city property is prohibited, except for those whose duties require it;
"off-duty possession by a handgun license holder in a public area as authorized
by state law" (a choice: of a handgun); and "a firearm or ammunition
transported or stored in a locked, privately owned motor vehicle in accordance
with state law". -/
def weaponViolation (listedWeapon onDutyOrCityPlace requiredByDuties offDutyLicensed
    lockedPrivateVehicle : Bool) (item : Carried) : Bool :=
  listedWeapon && onDutyOrCityPlace && !requiredByDuties &&
  !(offDutyLicensed && item == .handgun) &&
  !(lockedPrivateVehicle && item != .notFirearmOrAmmunition)

/-- § 14-188(b): discipline "because of membership in any political, religious,
or fraternal labor organizations" — the employee "shall be reinstated
immediately". -/
def reinstateForMembership (disciplinedForMembership : Bool) : Bool := disciplinedForMembership

/-- § 14-189: the commission "shall first direct, in writing, the attention of
the mayor to the purported injustice and take no action thereon for a period
of ten days following delivery". -/
def commissionMayAct (noticeDelivered today : Nat) (mayorCorrected : Bool) : Bool :=
  noticeDelivered + 10 < today && !mayorCorrected

/-- § 14-192: "Any employee indefinitely suspended for refusing to testify
before the commission shall have no right of appeal." `false` when this bars the
appeal; `true` leaves the question to §§ 14-182 and 14-188. -/
def appealAfterRefusal (indefinitelySuspended forRefusingToTestify : Bool) : Bool :=
  !(indefinitelySuspended && forRefusingToTestify)

/-- § 14-204: records "shall be kept for a period of three years"; failing
papers "may be destroyed after three years, computing from the date the list of
eligibles is created". Months. -/
def mayDestroy (monthsSinceList : Nat) : Bool := 36 ≤ monthsSinceList

/-- § 14-210(b): no warrant "unless ... the payroll, warrant, or check ...
bears the certification of the director". -/
def warrantMayIssue (directorCertified : Bool) : Bool := directorCertified

/-! ## 7. Statements and proofs -/

/-! ### Overtime -/

/-- 45 hours on duty: 5 hours' overtime, at $20 an hour, $150. -/
example : overtimeHours 45 0 0 = 5 ∧ overtimeCash 20_00 5 = 150_00 := by decide

/-- 32 hours on duty and a paid 8-hour holiday on a workday: no overtime. -/
example : overtimeHours 32 0 8 = 0 := by decide

/-- Compensatory time stops at 240 hours (480 half hours). -/
theorem comp_never_over_cap (b o : Nat) : compAccrue b o ≤ 480 := by
  simp only [compAccrue]; omega

example : compAccrue 470 10 = 480 := by decide

/-- Pay grade 27 earns exempt comp only under an event procedure that reaches
it. -/
example : exemptCompOk none 27 10 = false ∧
    exemptCompOk (some { grades := [27] }) 27 10 = true := by decide

/-- A procedure that specifies only grade 28 does not reach grade 27 or 29, and
leaves the 40 hours and the 120 days as they were; none can pass grade 29, 60
hours or 365 days. -/
example : exemptCompOk (some { grades := [28] }) 27 10 = false ∧
    exemptCompOk (some { grades := [28] }) 29 10 = false ∧
    exemptCompOk (some { grades := [28] }) 28 55 = false ∧
    exemptCompUseDays (some { grades := [28] }) = 120 ∧
    exemptCompOk (some ⟨[29, 30], 90, 500⟩) 30 10 = false ∧
    exemptCompOk (some ⟨[29, 30], 90, 500⟩) 29 61 = false ∧
    exemptCompUseDays (some ⟨[29, 30], 90, 500⟩) = 365 := by decide

/-! ### Holidays -/

/-- Rate $10: two short-notice hours pay $50; two full-notice hours in a usual
eight-hour day pay $100. -/
theorem short_notice_pays_less :
    holidayShortNotice 10_00 2 = 50_00 ∧ holidayFullNotice 10_00 2 8 = 100_00 := by decide

/-- With an even rate, short notice pays less than full notice exactly when the
hours worked are under twice the hours of the usual day left unworked (`k`),
that is, under two thirds of the usual day. -/
theorem short_notice_less_iff (r w k : Nat) (hr : 0 < r) :
    holidayShortNotice (2 * r) w < holidayFullNotice (2 * r) w (w + k) ↔ w < 2 * k := by
  simp only [holidayShortNotice, holidayFullNotice, Nat.add_sub_cancel_left, Nat.mul_assoc]
  have key : r * w < r * (2 * k) ↔ w < 2 * k := Nat.mul_lt_mul_left hr
  rw [Nat.mul_left_comm r 2 k] at key
  generalize r * w = x at key ⊢
  generalize r * k = y at key ⊢
  have h3 : 3 * (2 * x) / 2 = 3 * x := by omega
  rw [h3]
  show (2 * x + 3 * x : Nat) < 2 * x + 2 * x + 2 * y ↔ w < 2 * k
  constructor
  · intro h
    have hx : x < 2 * y := by omega
    exact key.mp hx
  · intro h
    have hx := key.mpr h
    omega

/-- A full eight-hour full-notice day pays double. -/
example : holidayFullNotice 10_00 8 8 = 160_00 ∧ holidayNotWorked 10_00 8 = 80_00 := by decide

/-- Holiday on day 0: separating on day 179 forfeits the hours; staying past day
180 gets them paid. -/
theorem holiday_hours_stay_or_lose :
    holidayHoursForfeited 0 179 = true ∧ holidayHoursPaid 0 181 none = true := by decide

/-- Separating on day 300, after the hours became payable, does not lose them;
separating on day 180 does. -/
example : holidayHoursPaid 0 301 (some 300) = true ∧
    holidayHoursPaid 0 301 (some 180) = false := by decide

/-- A furlough day before does not excuse an unpaid absence after. -/
example : holidayPayable true true true false = false ∧
    holidayPayable true true false false = true := by decide

/-! ### Family leave and vacation -/

/-- Parental leave rose from 320 to 480 hours on 1 September 2023. -/
example : familyLeaveHours .parental (date 2023 8 31) = 320 ∧
    familyLeaveHours .parental (date 2023 9 1) = 480 := by decide

/-- Five months of full-time work is not enough for § 14-169 leave. -/
example : familyLeaveEligible true 5 = false ∧ familyLeaveEligible true 6 = true := by decide

/-- A Chapter 143 police officer is outside §§ 14-169 and 14-170. -/
example : familyLeaveEligible true 24 true = false ∧
    vacationSectionApplies true false true = false ∧
    vacationSectionApplies true false false = true := by decide

/-- The vacation schedule as printed. -/
theorem vacation_table :
    (List.range 20).map vacationHours =
      [80, 80, 80, 80, 80, 120, 128, 128, 136, 136, 144, 144, 152, 160, 168, 176, 184, 192,
       200, 200] := by decide

/-- From year 18 on, 200 hours. -/
theorem vacation_from_18 (y : Nat) (h : 18 ≤ y) : vacationHours y = 200 := by
  unfold vacationHours
  simp only [show ¬ y ≤ 4 by omega, show ¬ y = 5 by omega, show ¬ y ≤ 7 by omega,
    show ¬ y ≤ 9 by omega, show ¬ y ≤ 11 by omega, show ¬ y ≤ 17 by omega, ite_false]

/-- It never exceeds 200 hours. -/
theorem vacation_le_200 (y : Nat) : vacationHours y ≤ 200 := by
  by_cases h : 18 ≤ y
  · rw [vacation_from_18 y h]; exact Nat.le_refl _
  · have : ∀ z, z < 18 → vacationHours z ≤ 200 := by decide
    exact this y (by omega)

/-- The schedule never decreases. -/
theorem vacation_monotone (a b : Nat) (h : a ≤ b) : vacationHours a ≤ vacationHours b := by
  by_cases hb : 18 ≤ b
  · rw [vacation_from_18 b hb]; exact vacation_le_200 a
  · have : ∀ x, x < 18 → ∀ z, z < 18 → x ≤ z → vacationHours x ≤ vacationHours z := by decide
    exact this a (by omega) b (by omega) h

/-- Accrual stops at the cap: 350 hours plus a year-5 accrual of 120 is held at 360. -/
example : vacationAfterYear 350 5 (vacationCap false false true) = 360 := by decide

/-- A reemployed layoff with 500 restored hours keeps all 500. -/
example : vacationAfterYear 500 5 360 = 500 := by decide

/-- Nothing is available until six months; then six months' worth at once. -/
example : firstYearAvailable 5 = 0 ∧ firstYearAvailable 6 = 40 := by decide

/-! ### Leave without pay -/

/-- 180 days may be approved but not cancelled; 179 may be both. -/
theorem exactly_180_not_cancellable :
    lwopCommissionMayApprove 180 = true ∧ lwopCancellable 180 = false ∧
    lwopCancellable 179 = true := by decide

/-- Who approves: 10 days, the department director; 60 days, the commission; a
second 100-day leave after 100 days this year, the council. -/
example : lwopApprover 10 0 = .departmentDirector ∧ lwopApprover 60 0 = .commission ∧
    lwopApprover 100 100 = .council := by decide

/-- A first leave of 100 days is the commission's (90 and an extension); one of
181 days is the council's. -/
example : lwopApprover 100 0 = .commission ∧ lwopApprover 181 0 = .council := by decide

/-- Leave ends Thursday; back on Monday, four calendar days on: evidence of
abandonment under § 14-172(c), yet only one working day (Friday) missed, far
from § 14-155's three. -/
theorem three_days_two_rules :
    lwopAbandonmentEvidence 4 = true ∧ abandonmentWorkingDays 1 = false := by decide

/-! ### Discipline -/

/-- A 60-day suspension satisfies Rule 15 and exceeds Article I's 15 work days
(60 calendar days hold at least 40 work days): a conflict if § 14-7 is read as a
cap, not if it is read as a saving proviso. -/
theorem suspension_limits_conflict :
    suspensionOkRule15 60 = true ∧ suspensionOkArticleI 40 = false := by decide

/-- Every suspension of 1 to 90 days is either appealable of right or not, and
the line falls between 15 and 16. -/
theorem suspension_appeal_partition (d : Nat) (h : d ≤ 90) :
    appealOfRight d = true ↔ 15 < d := by
  simp only [appealOfRight, Bool.and_eq_true, decide_eq_true_eq]; omega

/-- A noncivil service employee gets no commission review of a long suspension. -/
example : commissionReview false false 30 = false ∧ commissionReview true false 30 = true := by
  decide

/-- A regular civil service employee may appeal a transfer; one who is not
regular may not. A 30-day suspension for refusing to testify keeps its appeal;
an indefinite one does not. -/
example : commissionReview true false 0 true = true ∧
    commissionReview true false 0 true false = false ∧
    appealAfterRefusal false true = true ∧ appealAfterRefusal true true = false := by decide

/-- A sword in a locked private car is still prohibited; a firearm there is not.
A handgun license does not cover a sword. -/
example : weaponViolation true true false false true .notFirearmOrAmmunition = true ∧
    weaponViolation true true false false true .otherFirearm = false ∧
    weaponViolation true true false true false .notFirearmOrAmmunition = true ∧
    weaponViolation true true false true false .handgun = false := by decide

/-- A three-inch jackknife blade is allowed; 3 1/16 inches is not. -/
example : jackknifeProhibited 48 = false ∧ jackknifeProhibited 49 = true := by decide

/-- The commission may act on day 11 after notice to the mayor, not day 10. -/
example : commissionMayAct 0 10 false = false ∧ commissionMayAct 0 11 false = true := by decide

/-- Failing papers may go after 36 months. -/
example : mayDestroy 35 = false ∧ mayDestroy 36 = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def suspensionLimit : OpenQuestion where
  sections := [(.LG, "143.052")]
  question := "Houston Code §§ 14-7 and 14-182(c): may a department director suspend a \
    civil service employee without pay for more than 15 work days, up to 90 days?"
  assumed := "Both limits are modelled (`suspensionOkArticleI`, `suspensionOkRule15`); \
    neither is taken as the law."

def returnFromLeave : OpenQuestion where
  sections := [(.LG, "143.046")]
  question := "Houston Code § 14-172(c): are the 'three days' within which an employee \
    must return from leave calendar days or working days, as in § 14-155?"
  assumed := "Calendar days, as written (`lwopAbandonmentEvidence`)."

def licenseExceptionWeapon : OpenQuestion where
  sections := [(.LG, "143.052")]
  question := "Houston Code § 14-184(a): does the exception for 'off-duty possession by \
    a handgun license holder in a public area' reach any listed weapon other than a \
    handgun?"
  assumed := "No, a handgun only (`weaponViolation`)."

theorem licenseExceptionWeapon_settled : Settled licenseExceptionWeapon := sorry
theorem suspensionLimit_settled : Settled suspensionLimit := sorry
theorem returnFromLeave_settled : Settled returnFromLeave := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch14LeaveAndDiscipline
