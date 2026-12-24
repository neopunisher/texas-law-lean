import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 34: police and fire protection

Written from the printed code (Supplement No. 92; Chapter 34 as amended through
Ord. No. 26-0335), in three passes:

1. **Types** – a classified employee's hours, leave and rates; a news media card
   and its calendar; an interrogation; a hazardous materials incident; a
   driving-track permit; a museum loan; a camera site.
2. **The text, article by article** – Art. I: the fingerprint fee and its five
   exemptions (§ 34-1), acting in a higher classification (§ 34-2), the 720-hour
   vacation cap and the payout on leaving (§ 34-3), authority while drinking
   (§ 34-4). Art. II: the 30-day temporary officer and the reserve force
   (§ 34-25), refusing to assist police (§ 34-27), the 90-day weapons rule
   (§ 34-28), police overtime, compensatory time, holidays, vacation and the
   prenatal, parental and infant leave (§ 34-35), the driving track's
   insurance, its 180-to-30-day application window and fees (§ 34-36), museum
   loans (§ 34-37), sexual-assault examination vouchers (§ 34-38), the mounted
   patrol's horses (§ 34-39), training priority (§ 34-40), the immigration
   report (§ 34-41). Art. III: the chief's ten years (§ 34-52), refusing a fire
   official (§ 34-58), firefighter overtime and holidays (§ 34-59), retirement
   at 65 (§ 34-60), hazardous materials charges, exemptions and the $250–$2,000
   fine (§ 34-61), Adopt-A-Fire Station (§ 34-62). Art. IV: news media cards
   (§§ 34-126 to 34-137). Art. V: subdivision security organizations
   (§§ 34-151 to 34-154). Art. VI: investigations of police officers and
   firefighters (§§ 34-160 to 34-169). Art. VIII: the public safety video
   program's limits on what a camera may watch (§§ 34-201 to 34-207).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **§ 34-28 points twice at nothing.** Unclaimed weapons are destroyed "after
  notice to such owner as provided in section 34-29 et seq.", which were
  repealed in 2000; and "antique" pistols go "pursuant to the provisions of
  article IV of this chapter", which is the news media identification article
  (`weapons_references_broken`). The editor's note under § 34-28 says former
  § 34-29 "can now be found within Article VII", which resolves the first
  pointer; nothing resolves the second. Read: disposal under Article VII.
* **§ 34-3(c) cites a reserved subsection.** "subsections (a) and (b)"; (a) is
  reserved (`vacation_reference_to_reserved`).
* **§ 34-3(b) may deduct twice.** The payout is "the full amount of his salary
  for the period of his accumulated vacation leave, minus any hours of vacation
  leave previously taken during the calendar year". If the accumulated balance
  already nets out hours taken, the deduction counts them again
  (`vacation_payout_readings_differ`). Both readings are modelled.
* **News media cards lapse before they can be renewed.** A card is "issued for
  the current calendar year" (§ 34-129), and renewal forms are submitted
  "Between January 1st and January 30th inclusive" (§ 34-136): after January of
  the card's year no renewal day comes until the card has expired, and January
  31 is outside the window (`no_renewal_before_expiry`, `january_31_outside`).
* **"Complainant" is defined for one subsection, which never uses it.**
  § 34-165(d): "As used in this subsection, 'complainant' means a person
  claiming to be the victim of police misconduct"; (c) and (e) use the word, (d)
  only defines it; and a firefighter's accuser is never a "complainant" under it
  (`complainant_definition_misplaced`).
* **The fire holiday lists disagree.** § 34-59(e)(3) gives an accrual for the
  shift worked to an Emergency Operations member called in on the listed
  holidays, a list without the day after Thanksgiving; (e)(4), for the same
  member, pays time and a half on a list that includes it. Called in that day,
  he accrues only the day-off holiday of (e)(2) (`day_after_thanksgiving_split`).
* **The police and fire comp time rules read differently.** Police comp time is
  cashed at the greater of "regular rate of pay over the last three years"
  (§ 34-35(d)(3)c.1.), fire at the "average regular rate" (§ 34-59); and
  comp time before April 15, 1986 is cashable for police and not for fire
  (`pre_1986_comp_time_split`). A holiday during paid leave is "observed" for
  police and "not observed" for fire (`holiday_during_leave_split`).
* **§ 34-4 says nothing about drinking on duty.** It strips authority only
  "at any time during which the officer is not engaged in the performance of
  his or her assigned work duties" (`on_duty_outside_34_4`). This is a limit on
  scope, not a gap: on-duty conduct is left to the chief's rules under § 34-23.
* **§ 34-128(h)(6) cites the wrong section for "emergency".** It refers to an
  emergency "as defined in section 34-131"; § 34-131 defines nothing, and
  "Emergency" is defined in § 34-126(1) (`emergency_definition_reference`).
* **§ 34-207(b) leaves out the right-of-way.** §§ 34-201 and 34-202 let cameras
  watch "the city's public rights-of-way" and owner-approved property, but
  § 34-207(b) says "the only locations subject to monitoring are those for which
  prior approval has been given by the property owner". Read literally, the
  city's own right-of-way, which no private owner approves, falls outside it
  (`row_dropped_by_207b`). Read with § 34-202's definition of "field of view",
  (b) speaks only of private property.
Checked and found consistent: § 34-61's $2,000 fine is within Local Government
Code § 54.001's limits because a rule on reporting hazardous materials releases
governs fire safety and public health; under the $500 cap for other ordinances it
would not be (`hazmat_fine_needs_category`).

Choices, each marked "**A choice:**" where made: days are counted from the
triggering event, day 0; "within N days" includes day N; "average" is the
arithmetic mean.

Not modelled: the creation of the departments and their divisions and the
duties of their officers (§§ 34-21 to 34-23, 34-46 to 34-51, 34-53 to 34-57);
the pension statute adopted by reference (§ 34-26); disposal of property by
state law (§§ 34-171 to 34-173); the program's application terms beyond its
monitoring limits (§§ 34-203 to 34-206); the heading-only § 34-63; § 34-24,
whose heading the scan prints as "See. 34-24". A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch34PoliceFire

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Chapter 34 cites: the police reserve force (Local
Government Code § 341.012), cooperation with immigration authorities
(Government Code § 752.053), the Solid Waste Disposal Act's hazardous
materials (Health and Safety Code § 361.001), and the cap on ordinance fines
(Local Government Code § 54.001). -/
def cites : List (Code × String) :=
  [(.LG, "341.012"), (.GV, "752.053"), (.HS, "361.001"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["34-1", "34-2", "34-3", "34-4", "34-25", "34-27", "34-28", "34-35", "34-36", "34-37",
   "34-38", "34-39", "34-40", "34-41", "34-52", "34-58", "34-59", "34-60", "34-61", "34-62",
   "34-126", "34-127", "34-128", "34-129", "34-130", "34-131", "34-132", "34-133", "34-134",
   "34-135", "34-136", "34-137", "34-151", "34-152", "34-153", "34-154",
   "34-160", "34-161", "34-162", "34-163", "34-164", "34-165", "34-166", "34-167", "34-168",
   "34-169", "34-201", "34-202", "34-207"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Article I: in general -/

/-- § 34-1(b): the five occasions when no fingerprint fee may be charged. -/
inductive PrintPurpose where
  | policeInvestigation | otherAgency | childSafety | cityLicense | cityEmployment
  | other
  deriving DecidableEq, Repr

/-- § 34-1(a), (c): a fee "based upon the cost", not above the fee schedule
amount "per set", not where (b) exempts it or state or federal law prohibits it,
and not "in excess of any fee limitation established by a valid and applicable
state or federal law" (`lawLimit`, if there is one). The largest fee chargeable,
in cents. -/
def printFee (p : PrintPurpose) (cost scheduleMax : Cents) (lawForbids : Bool)
    (lawLimit : Option Cents := none) : Cents :=
  match p with
  | .other =>
    if lawForbids then 0
    else match lawLimit with
      | some l => min (min cost scheduleMax) l
      | none => min cost scheduleMax
  | _ => 0

/-- § 34-2(a): a chief may designate an acting holder when a classified position
holder "is absent for one day or more", from "the next lower classification". -/
def mayDesignate (daysAbsent : Nat) (designeeRank holderRank : Nat) : Bool :=
  decide (1 ≤ daysAbsent) && designeeRank + 1 == holderRank

/-- § 34-2(b): paid "the base salary of the higher position plus his own longevity
pay"; (c) never a promotion. -/
def actingPay (higherBase ownLongevity : Cents) : Cents := higherBase + ownLongevity

/-- § 34-3(b): vacation "to a total of 720 working hours". -/
def vacationCapHours : Nat := 720

def accrueVacation (balance earned : Nat) : Nat := min (balance + earned) vacationCapHours

/-- § 34-3(b), on leaving the service, read with a gross balance (hours earned,
before this year's use): the accumulated hours "minus any hours of vacation leave
previously taken during the calendar year". -/
def payoutHoursGross (accumulated takenThisYear : Nat) : Nat := accumulated - takenThisYear

/-- The same, read with a balance already net of hours taken: the deduction is
applied again. -/
def payoutHoursNetThenDeduct (netBalance takenThisYear : Nat) : Nat := netBalance - takenThisYear

/-- The line-of-duty rule of § 34-3(b): "the full amount ... for the total number
of his working hours of accumulated vacation time", no deduction. -/
def payoutHoursLineOfDuty (balance : Nat) : Nat := balance

/-- § 34-3: the subsections, (a) and (d) reserved. (c) cites "(a) and (b)". -/
def section34_3 : List (Char × Bool) := [('a', false), ('b', true), ('c', true), ('d', false)]

/-- § 34-4: "No peace officer ... shall be entitled to exercise any authority of
his or her office while under the influence of alcohol at any time during which
the officer is not engaged in the performance of his or her assigned work
duties"; under the influence is "any measurable concentration". `none`: the
section does not speak. -/
def authorityBarred (alcohol : Nat) (onAssignedDuty : Bool) : Option Bool :=
  if onAssignedDuty then none else some (decide (0 < alcohol))

/-! ## 2. Article II: police department -/

/-- § 34-25(a): temporary officers "not to exceed 30 days". -/
def temporaryServiceOk (days : Nat) : Bool := days ≤ 30

/-- § 34-25(e): a reserve officer may carry a weapon only after council approves
the appointment, when the chief authorizes it, and while on official duty. -/
def reserveMayCarry (councilApproved chiefAuthorized onDuty : Bool) : Bool :=
  councilApproved && chiefAuthorized && onDuty

/-- § 34-27: refusing a police summons to assist is an offense only if the officer
is "dressed in the uniform ... or present[s] official police department
identification". -/
def refuseAssistOffense (summoned refused uniformOrId : Bool) : Bool :=
  summoned && refused && uniformOrId

/-- § 34-28: a weapon may be destroyed if not evidence, not ordered returned, and
"for a period of not less than 90 days has remained unidentified or unclaimed ...
after notice", or the owner cannot be found; before three officers of lieutenant
rank or higher. But "abandoned pistols which have been classified as 'antiques'
or 'collector's items' by a qualified expert" (`antiquePistol`) "shall be
disposed of pursuant to the provisions of article IV", so not destroyed under
this rule. -/
def mayDestroyWeapon (evidence orderedReturned : Bool) (daysSinceNotice : Nat)
    (ownerUnknown : Bool) (witnessesLtOrAbove : Nat) (antiquePistol : Bool := false) : Bool :=
  !antiquePistol && !evidence && !orderedReturned &&
  (decide (90 ≤ daysSinceNotice) || ownerUnknown) && decide (3 ≤ witnessesLtOrAbove)

/-- The articles of Chapter 34 as printed. § 34-28 sends antique pistols to
"article IV"; notice is under "section 34-29 et seq.", repealed. -/
def articleTitle : Nat → String
  | 1 => "In general" | 2 => "Police department" | 3 => "Fire department"
  | 4 => "News media identification" | 5 => "Subdivision security organizations"
  | 6 => "Investigation of employee misconduct" | 7 => "Disposal of abandoned, unclaimed, or other property"
  | 8 => "Public safety video program" | _ => ""

/-- §§ 34-29 to 34-34: "Reserved" (repealed by Ord. No. 00-394). -/
def repealed34_29 : Bool := true

#guard TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s =>
  s.label == "34-29" && s.heading == "Reserved"

/-! ### Overtime and compensatory time, §§ 34-35 and 34-59 -/

/-- § 34-35(a)(3): police overtime is "time actually worked in excess of the 40
hours in a workweek". § 34-59(a)(3): for firefighters on the 46.7-hour cycle,
in excess of "an average number of hours of actual work per week over a calendar
year of 46.7 hours". Hours in tenths. -/
def overtimeTenths (thresholdTenths workedTenths : Nat) : Nat := workedTenths - thresholdTenths

def policeThresholdTenths : Nat := 400
def fireCycleThresholdTenths : Nat := 467

/-- §§ 34-35(d), 34-59(d): "1 1/2 times their regular rate of pay or compensatory
time at the rate of 1 1/2 hours for each overtime hour". Compensatory hours, in
tenths, for overtime in tenths. -/
def compTenths (otTenths : Nat) : Nat := otTenths * 3 / 2

/-- Cash for overtime: one and a half times the regular hourly rate (cents),
for overtime in tenths of an hour. -/
def overtimeCash (rate : Cents) (otTenths : Nat) : Cents := rate * otTenths * 3 / 20

/-- §§ 34-35(d)(3)a., 34-59(d)(3)a.: compensatory time "shall not exceed 480". -/
def compCapHours : Nat := 480

def accrueComp (balance earned : Nat) : Nat := min (balance + earned) compCapHours

/-- §§ 34-35(d)(3)b.–c., 34-59: comp time "must be used within 365 calendar days";
if not, it is paid in cash. -/
def compMustBeCashed (daysSinceAccrual : Nat) : Bool := 365 < daysSinceAccrual

/-- § 34-59(d)(3)c.: cashed at the greater of "the employee's average regular rate of
pay over the employee's last three years" and the current rate. § 34-35 omits
"average"; read the same. **A choice:** the arithmetic mean of the three yearly rates. -/
def compCashRate (y1 y2 y3 current : Cents) : Cents := max ((y1 + y2 + y3) / 3) current

/-- § 34-35(d)(2): "Failure to file the prescribed form will be deemed to be an
election for compensatory time." § 34-59(d)(2): for firefighters comp time is at
the chief's discretion on request; otherwise cash. -/
inductive OtForm where
  | cash | comp
  deriving DecidableEq, Repr

def policeElection (filed : Option OtForm) : OtForm := filed.getD .comp

def fireElection (requestedComp chiefGrants : Bool) : OtForm :=
  if requestedComp && chiefGrants then .comp else .cash

/-- §§ 34-35(d)(3)f., 34-59(d)(3)f.: compensatory time accrued before April 15,
1986: cashable for police ("shall be entitled"), not for fire ("shall not be
entitled"). -/
inductive Dept where
  | police | fire
  deriving DecidableEq, Repr

def pre1986CompCashable : Dept → Bool
  | .police => true
  | .fire => false

/-- §§ 34-35(e)(5), 34-59(e)(5): a holiday during paid leave is "considered
observed" and not charged (police); "considered to have not been observed",
accrued, and charged against leave (fire). Whether the day is charged. -/
def holidayInLeaveCharged : Dept → Bool
  | .police => false
  | .fire => true

/-- § 34-35(e)(1)–(2): a police officer scheduled on a holiday gets a day off in
the same week or "half-pay in addition to regular pay"; called in for an
operational emergency, "time and one-half ... in addition to regular pay".
Pay in multiples of half the hourly rate, per hour worked. -/
def policeHolidayHalfRates (emergency dayOffGiven : Bool) : Nat :=
  if emergency then 2 + 3 else if dayOffGiven then 2 else 2 + 1

/-- § 34-35(e)(4): a holiday's hour value equals the scheduled shift, "However,
for purposes of computation of overtime, the holiday shall have a value of
eight hours." -/
def policeHolidayValue (forOvertime : Bool) (shiftHours : Nat) : Nat :=
  if forOvertime then 8 else shiftHours

/-- §§ 34-35(h), 34-59(j): "15 days of vacation with pay per year to be accrued at
a rate of 1 1/4 days per month"; after 15 years the schedule 16 to 22 days,
"23 or more years ... 22 days". -/
def vacationDays (years : Nat) : Nat :=
  if years ≤ 15 then 15 else min years 22

/-- Monthly accrual in quarter days: 1 1/4 days. -/
def monthlyQuarterDays : Nat := 5

/-- § 34-59(i), (j): a sick or vacation day is 12 hours off for a firefighter
fighting fires or delivering emergency medical services, 8 for others. -/
def fireDayHours (suppressionOrEms : Bool) : Nat := if suppressionOrEms then 12 else 8

/-- §§ 34-35(i)–(k), 34-59(k)–(m): the maximum hours of paid prenatal, parental
and infant wellness leave in a 12-month period. Parental leave rose from 320 to
480 hours "Beginning September 1, 2023". -/
def prenatalHours : Nat := 160
def parentalHours (onOrAfterSept2023 : Bool) : Nat := if onOrAfterSept2023 then 480 else 320
def infantHours : Nat := 40

/-! ### Fire holidays, § 34-59(e) -/

/-- The holidays named in § 34-59(e)(3)–(4). -/
inductive Holiday where
  | july4 | dec24 | dec25 | jan1 | mlk | memorial | labor | veterans | thanksgiving
  | dayAfterThanksgiving | other
  deriving DecidableEq, Repr

/-- The list of (e)(3), first sentence, and (e)(4): ten days. -/
def fullList : List Holiday :=
  [.july4, .dec24, .dec25, .jan1, .mlk, .memorial, .labor, .veterans, .thanksgiving,
   .dayAfterThanksgiving]

/-- The list of (e)(3), second sentence (called in, not normally scheduled): nine,
without the day after Thanksgiving. -/
def calledInAccrualList : List Holiday :=
  [.july4, .dec24, .dec25, .jan1, .mlk, .memorial, .labor, .veterans, .thanksgiving]

/-- § 34-59(e)(1): hours off for each holiday accrued: a. 12 in the Emergency
Operations Division on "the average of 46.7 hours per week work schedule"
(`emergencyOps467`); b. 12 in "the Office of Emergency Communications assigned
to a 12-hour work day" (`emergencyComms`); c. 10 on "a ten-hour work day"; d.
"Any other classified employee: 8 hours." Accrual and payout value: 8 hours. -/
def holidayHoursOff (shiftHours : Nat) (emergencyOps467 : Bool := false)
    (emergencyComms : Bool := false) : Nat :=
  if emergencyOps467 || (emergencyComms && shiftHours == 12) then 12
  else if shiftHours = 10 then 10 else 8

/-- § 34-59(e)(2), (3), (5): the holidays (8 hours each) that an Emergency
Operations member on the 46.7-hour schedule accrues for one holiday.
Normally scheduled to work it: on paid leave, it "is considered to have not been
observed and the holiday shall be accrued" ((e)(5)), one; on a holiday (e)(3)
does not list (`.other`), one, as for any employee "unable to take the holiday"
((e)(1)); on a listed day, two, "provided the member is physically on-duty and
completes the entire 24-hour shift" ((e)(3)). Not normally scheduled: the holiday "falls on a
regularly scheduled day off" and is accrued ((e)(2)), one; if he is called in on
a day of the second list, "one eight-hour accrual for the holiday shift worked"
((e)(3)) as well.
**A choice:** the called-in accrual is added to the day-off accrual; read as the
only one, (e)(3)'s second sentence would give nothing (e)(2) does not.
**A choice:** a scheduled member not on leave who does not complete the shift
of a listed day accrues none, though (e)(1) posts hours to one "unable to take the holiday". -/
def fireHolidayAccruals (h : Holiday) (normallyScheduled fullShift calledIn : Bool)
    (onPaidLeave : Bool := false) : Nat :=
  if normallyScheduled then
    if onPaidLeave || !fullList.contains h then 1 else if fullShift then 2 else 0
  else 1 + (if calledIn && calledInAccrualList.contains h then 1 else 0)

/-- § 34-59(e)(4): the called-in member is paid time and a half on the full list. -/
def fireCalledInTimeAndHalf (h : Holiday) (calledIn : Bool) : Bool := calledIn && fullList.contains h

/-- § 34-59(e)(6): accrued holidays paid on separation, "not to exceed a total of 11
holidays" for one hired on or after July 1, 2017, unless leaving for disability
or death; each valued at eight hours. Hours paid. -/
def holidayPayoutHours (accrued : Nat) (hiredAfterJuly2017 disabilityOrDeath : Bool) : Nat :=
  8 * (if hiredAfterJuly2017 && !disabilityOrDeath then min accrued 11 else accrued)

/-! ### The driving track, § 34-36; museum loans, § 34-37 -/

/-- § 34-36(a)(4): insurance "not less than $300,000.00 for each occurrence of
property damage and $1,000,000.00 for each person and $1,000,000.00 for each
occurrence for bodily injury or death". Cents. -/
structure Insurance where
  propertyPerOccurrence : Cents
  bodilyPerPerson : Cents
  bodilyPerOccurrence : Cents
  deriving DecidableEq, Repr

def insuranceOk (i : Insurance) : Bool :=
  decide (dollars 300_000 ≤ i.propertyPerOccurrence ∧ dollars 1_000_000 ≤ i.bodilyPerPerson ∧
    dollars 1_000_000 ≤ i.bodilyPerOccurrence)

/-- § 34-36(b): application "no earlier than 180 days and no later than 30 days
prior to the date use ... is desired". -/
def trackApplicationTimely (daysBefore : Nat) : Bool := decide (30 ≤ daysBefore ∧ daysBefore ≤ 180)

/-- § 34-36(c): the fee is charged "for each hour or portion of an hour"; minutes
requested. -/
def trackHoursCharged (minutes : Nat) : Nat := (minutes + 59) / 60

/-- § 34-36(c): the fee is returned only if the city withdraws the permit because
the event would interfere with government use. -/
def trackRefund (fee : Cents) (withdrawnForInterference : Bool) : Cents :=
  if withdrawnForInterference then fee else 0

/-- § 34-36(a), (b): the permit issues, first come first served, "upon proper
application therefor and payment of the permit fee" if (1) no interference, (2)
the chief's safety regulations are met, (3) the indemnity is signed, (4) the
insurance is furnished; and "The insurance policy must be approved by the city
attorney prior to the granting of any permit". A proper application is on the
supplied form (`onForm`), 180 to 30 days ahead. (e) no spectator fee; (f) no
alcohol. -/
def trackPermitIssues (noInterference safetyRegs indemnity : Bool) (i : Insurance) (feePaid : Bool)
    (onForm : Bool) (daysBefore : Nat) (policyApproved : Bool) : Bool :=
  onForm && trackApplicationTimely daysBefore && noInterference && safetyRegs && indemnity &&
  insuranceOk i && policyApproved && feePaid

/-- § 34-37(a): the city is liable for a lost loaned item only for "gross
negligence of City of Houston employees while working within the course and
scope of their employment" (`inScope`), and then for no more than the lesser of
$5,000 and the lender's stated value. Cents. -/
def museumLiability (grossNegligence inScope : Bool) (statedValue : Cents) : Cents :=
  if grossNegligence && inScope then min (dollars 5_000) statedValue else 0

/-- § 34-37(f): when the museum closes, the lender has 30 days from notice to take
the item; then it is stored at the lender's risk; "after one year of storage"
it is deemed an unrestricted gift. `noticed` is the day of the notice; the year
of storage is a calendar year (§ 1-2). **A choice:** it runs from the last of the
thirty days, and the gift is complete on that day's anniversary
(`CaseLaw.yearOfStorage`). -/
inductive LoanStatus where
  | lenderMayTake | storedAtLenderRisk | giftToMuseum
  deriving DecidableEq, Repr

def loanStatus (noticed today : Day) (reasonableEfforts : Bool) : LoanStatus :=
  if today ≤ noticed.plus 30 then .lenderMayTake
  else if decide (plusYears (noticed.plus 30) 1 ≤ today) && reasonableEfforts then .giftToMuseum
  else .storedAtLenderRisk

/-- § 34-38(c): no voucher for a sexual assault examination is paid "without the
approval of the director of the public health". -/
def voucherPayable (requestedByPolice healthDirectorApproved : Bool) : Bool :=
  requestedByPolice && healthDirectorApproved

/-- § 34-39: touching a horse "which is in use on official duties by an officer of
the Houston Police Mounted Patrol" (`inPatrolUse`), mounted or not, in a way one
"knows or should reasonably believe" would alarm it is an offense; the officer's
own control of his mount is not. -/
def horseOffense (contact shouldKnowAlarming isMountedOfficerControl inPatrolUse : Bool) : Bool :=
  contact && inPatrolUse && shouldKnowAlarming && !isMountedOfficerControl

/-- § 34-40: outside officers attend a police training course only "after city
needs have been accommodated". Seats left for them. -/
def outsideSeats (capacity cityEnrollees : Nat) : Nat := capacity - cityEnrollees

/-- § 34-41(d): a public memorandum to each council member each quarter. -/
def immigrationReportsPerYear : Nat := 4

/-! ## 3. Article III: fire department -/

/-- § 34-52(a): the fire chief needs "at least ten years' experience as a
firefighter" with "two years of such time" as senior captain or higher (or the
equivalent elsewhere). -/
def fireChiefEligible (yearsFirefighter yearsSeniorCaptainOrAbove : Nat) : Bool :=
  decide (10 ≤ yearsFirefighter ∧ 2 ≤ yearsSeniorCaptainOrAbove ∧
    yearsSeniorCaptainOrAbove ≤ yearsFirefighter)

/-- § 34-58: "Any person refusing to comply with any reasonable orders given by the
chief of the fire department, or any official in the fire department, shall be
deemed guilty of a misdemeanor." Reasonableness is a judgment input. -/
def refuseFireOrderOffense (refused reasonable : Bool) : Bool := refused && reasonable

/-- § 34-60: retired "on the birthdate at which he attains the age of 65". -/
def mayRemainOnDuty (age : Nat) : Bool := age < 65

/-! ### Hazardous materials, § 34-61 -/

/-- The facts of a hazardous materials incident. -/
structure HazmatIncident where
  /-- (b) paid the voluntary annual contribution for the year of the incident -/
  contributed : Bool
  /-- (c)(1) the individual was not acting for a business -/
  notForBusiness : Bool
  /-- (c)(2) private, noncommercial use for his own property, uncompensated -/
  privateUse : Bool
  /-- (c)(3) consumer forms, quantities and containers -/
  consumerQuantities : Bool
  /-- (d) a mutual aid contract for reciprocal service without charge -/
  reciprocalAid : Bool
  /-- (f) material of the city, the State or a subdivision, or the federal government -/
  governmental : Bool
  deriving DecidableEq, Repr

/-- § 34-61(b)–(d), (f): is the responsible party charged for the team's service? -/
def hazmatCharged (i : HazmatIncident) : Bool :=
  !(i.contributed || (i.notForBusiness && i.privateUse && i.consumerQuantities) ||
    i.reciprocalAid || i.governmental)

/-- § 34-61(c) last sentence and (e): every responsible party must still report,
"immediately upon discovery". The (c) individual exemption does not lift the duty. -/
def mustReport (i : HazmatIncident) : Bool := !i.governmental

/-- § 34-61(e): "a fine of not less than $250.00 nor more than $2,000.00". Cents. -/
def hazmatFine : Cents × Cents := (dollars 250, dollars 2_000)

/-- Local Government Code § 54.001(b): a city's fine is capped at $2,000 for
ordinances governing fire safety, zoning, or public health and sanitation (other
than dumping of refuse, capped higher), and at $500 otherwise. -/
-- Unlike Common.stateCap, two tiers only: `false` also covers dumping refuse, which § 54.001(b) caps at $4,000.
def lgFineCap (fireSafetyOrHealth : Bool) : Cents :=
  if fireSafetyOrHealth then dollars 2_000 else dollars 500

/-- Where the categories coincide, `lgFineCap` gives Common's `stateCap`. -/
example : lgFineCap true = stateCap .fireSafety ∧ lgFineCap true = stateCap .publicHealthSanitation ∧
    lgFineCap false = stateCap .ordinary := by decide

/-- § 34-62(c), (d): a donation meets the criteria if on the master list or the
chief agrees, new, and free of corporate logos; and "The donating party shall
apply in writing and the application must be approved by the fire chief or his
designated representative prior to the acceptance of any donations." -/
def donationAcceptable (onList chiefAgrees isNew noLogos appliedInWriting applicationApproved : Bool) :
    Bool :=
  (onList || chiefAgrees) && isNew && noLogos && appliedInWriting && applicationApproved

/-! ## 4. Article IV: news media identification -/

/-- § 34-127: cards go to representatives of media that "regularly" cover police,
fire and municipal events, or self-employed reporters who "routinely" do, each
"principally, actively, and routinely employed" in gathering news. -/
def cardQualifies (regularCoverage principallyEmployed : Bool) : Bool :=
  regularCoverage && principallyEmployed

/-- § 34-128(h)(2)–(3): cards are not transferable, and "If the card is presented
or used by any person other than the one to whom it is issued, it shall be
forfeited forthwith without appeal". -/
def cardForfeited (holder user : Nat) : Bool := holder != user

/-- § 34-131(b): a vehicle card "only to holders of personal cards". -/
def vehicleCardIssuable (holdsPersonalCard qualifies : Bool) : Bool := holdsPersonalCard && qualifies

/-- § 34-130(a): a cardholder enters police or fire lines "except where such
admission would be dangerous to human life or substantially interfere";
the official in charge decides. The card "does not in itself authorize access to
buildings or private property" inside the lines. -/
def mayEnterLine (card dangerous interferes privateProperty : Bool) (building : Bool := false) : Bool :=
  card && !dangerous && !interferes && !privateProperty && !building

/-- § 34-129: a card is "issued for the current calendar year": valid through
December 31 of the year of issue. Days of the year, 1 to 365. -/
def cardValid (issueYear year : Nat) : Bool := issueYear == year

/-- § 34-136: renewal "Between January 1st and January 30th inclusive". -/
def renewalWindow (month day : Nat) : Bool := month == 1 && decide (1 ≤ day ∧ day ≤ 30)

/-- § 34-128(h)(6) refers to an emergency "as defined in section 34-131"; the
definition is § 34-126(1). The sections of Article IV that define "emergency". -/
def definesEmergency : List String := ["34-126"]

/-- § 34-132: a temporary card lasts "no more than one month". -/
def temporaryCardOk (months : Nat) : Bool := months ≤ 1

/-- § 34-133(b): the five grounds of revocation. -/
def cardRevocable (resisted obstructed interferedFire endangered unqualified : Bool) : Bool :=
  resisted || obstructed || interferedFire || endangered || unqualified

/-- § 34-134: crossing a line unauthorized, counterfeiting or using another's card,
and failing to surrender a revoked card "within three days after notice" are each
punished by "not less than $100.00 nor more than $500.00". -/
def lineFine : Cents × Cents := (dollars 100, dollars 500)

/-- § 34-134(c): a revoked card "shall be surrendered to the police chief within
three days after notice of revocation". Whether the holder has failed to.
`surrenderedOn`: the day it was surrendered, counting the day of notice as day
0, if it has been; `daysElapsed`: days since notice, which count while it has
not. -/
def surrenderLate (surrenderedOn : Option Nat) (daysElapsed : Nat) : Bool :=
  match surrenderedOn with
  | some d => decide (3 < d)
  | none => decide (3 < daysElapsed)

/-- § 34-135: the board has three members; a written appeal "within seven (7) days";
a decision within "twenty-one (21) days". -/
def appealBoardSize : Nat := 3

def mediaAppealTimely (daysAfterDenial : Nat) : Bool := daysAfterDenial ≤ 7

def boardDecisionDue (filedDay : Nat) : Nat := filedDay + 21

/-- § 34-137: address changes "within five (5) days"; return of the card "within
ten (10) days" after leaving the employer or the beat. -/
def addressNoticeTimely (days : Nat) : Bool := days ≤ 5
def cardReturnTimely (days : Nat) : Bool := days ≤ 10

/-! ## 5. Article V: subdivision security organizations -/

/-- § 34-151(3): what makes an "organization"; § 34-152: its seven
qualifications. -/
structure SecurityOrg where
  licensedGuardCompany : Bool
  commissionedOfficers : Bool
  patrolHoursPerWeek : Nat
  dispatchHoursPerWeek : Nat
  receivesDigitalAlarms : Bool
  answersAllAlarms : Bool
  noCityCost : Bool
  /-- § 34-151(3): "a non-profit corporation, organization, or association" -/
  nonProfit : Bool
  /-- § 34-151(3): "organized by and maintained for the sole benefit of property
  owners within the residential subdivision" -/
  byAndForOwners : Bool
  /-- § 34-151(3): the subdivision is "located within the city" -/
  inCity : Bool
  deriving DecidableEq, Repr

/-- § 34-151(3): a subdivision security organization. -/
def isOrganization (o : SecurityOrg) : Bool := o.nonProfit && o.byAndForOwners && o.inCity

/-- § 34-152: an organization that meets the seven requirements. "twenty-four-hour
a day, seven-day a week": 168 hours. -/
def orgQualified (o : SecurityOrg) : Bool :=
  isOrganization o &&
  o.licensedGuardCompany && o.commissionedOfficers && decide (168 ≤ o.patrolHoursPerWeek) &&
  decide (168 ≤ o.dispatchHoursPerWeek) && o.receivesDigitalAlarms && o.answersAllAlarms &&
  o.noCityCost

/-- § 34-153: a qualified organization "may apply for and receive access" on a
written application, equipment provided to the city, and written agreement to
the chief's rules. -/
def radioMayApply (o : SecurityOrg) (applied equipmentDonated agreedRules : Bool) : Bool :=
  orgQualified o && applied && equipmentDonated && agreedRules

/-- § 34-154: "Upon approval by the chief of police as provided in section 34-153
..., the organization shall have access". The chief "may suspend or revoke any
such approval"; until he does, it stands. `approved`: the chief has approved
under § 34-153, on the conditions of `radioMayApply`. -/
def radioAccess (approved suspendedOrRevoked : Bool) : Bool := approved && !suspendedOrRevoked

/-- § 34-154(1)–(3): whether the chief may suspend or revoke, "upon a finding" that
the organization or its guard company is no longer qualified, has failed to
substantially comply with the rules, or impairs or overloads the system. -/
def radioRevocable (noLongerQualified substantialNoncompliance overloads : Bool) : Bool :=
  noLongerQualified || substantialNoncompliance || overloads

/-! ## 6. Article VI: investigations of employee misconduct -/

/-- § 34-160 "Punitive action means a disciplinary suspension, indefinite
suspension, demotion in rank, or any combination". An "employee" has completed
probation. -/
def coveredEmployee (classified probationDone : Bool) : Bool := classified && probationDone

/-- An interrogation, for §§ 34-161 to 34-168. -/
structure Interrogation where
  duringWorkingHours : Bool
  chiefFindsSerious : Bool
  paidOvertime : Bool
  atHome : Bool
  employeeConsentsHome : Bool
  writtenNoticeGiven : Bool
  /-- the complainant is a peace officer, or verified the complaint under oath,
  or it is a certified anonymous complaint -/
  complaintVerified : Bool
  /-- (f) an on-the-scene investigation the limits would unreasonably hinder -/
  onScene : Bool
  threatened : Bool
  unreasonablyLong : Bool
  /-- § 34-166: "reasonable interruptions to permit the employee to attend to
  personal physical necessities" were allowed -/
  interruptionsAllowed : Bool
  deriving DecidableEq, Repr

/-- §§ 34-161, 34-163, 34-165, 34-166, 34-167: the interrogation is lawful. -/
def interrogationOk (i : Interrogation) : Bool :=
  (i.duringWorkingHours || (i.chiefFindsSerious && i.paidOvertime)) &&
  (!i.atHome || i.employeeConsentsHome) &&
  (i.onScene || (i.writtenNoticeGiven && i.complaintVerified)) &&
  !i.threatened && !i.unreasonablyLong && i.interruptionsAllowed

/-- § 34-162: time missed for the investigation may not be weighed in discipline.
The time counted against the employee is always zero. -/
def missedTimeWeighed (_hours : Nat) : Nat := 0

/-- § 34-164: the employee "has the right to inquire and, on inquiry, to be
informed of the identities of all investigators". A breach is a refusal after inquiry. -/
def identityBreach (inquired disclosed : Bool) : Bool := inquired && !disclosed

/-- § 34-168: either side may record "If prior notification of intent to record ...
is given to the other party". -/
def mayRecord (priorNotice : Bool) : Bool := priorNotice

/-- § 34-169(a): a written reprimand or adverse finding goes in the file only after
the employee may read and sign it (or a refusal is noted); (b) a response "no
later than the tenth day after" the employee was asked to sign; (c) the same ten
days after notice of punitive action. -/
def responseTimely (daysAfter : Nat) : Bool := daysAfter ≤ 10

/-- Who may be a "complainant" under § 34-165(d): "a person claiming to be the
victim of police misconduct". -/
def isComplainant (claimsVictim : Bool) (accused : Dept) : Bool :=
  claimsVictim && accused == .police

/-- The subsections of § 34-165 that use the word "complainant" other than to define it. -/
def usesComplainant : List Char := ['c', 'e']

/-! ## 7. Article VIII: public safety video program -/

/-- §§ 34-201, 34-202 "Field of view", 34-207(b): a camera may watch a place only
if it is the right-of-way identified by the department, or property whose owner
approved in writing in advance; accessible to the public with no reasonable
expectation of privacy; not the interior of a structure; and identified as prone
to criminal activity. -/
structure Place where
  rightOfWay : Bool
  ownerApproved : Bool
  publiclyAccessible : Bool
  interior : Bool
  proneToCrime : Bool
  deriving DecidableEq, Repr

def mayMonitor (p : Place) : Bool :=
  (p.rightOfWay || p.ownerApproved) && p.publiclyAccessible && !p.interior && p.proneToCrime

/-- § 34-207(b) read literally: "the only locations subject to monitoring are those
for which prior approval has been given by the property owner, are accessible to the
general public ..., and are areas identified by the department as prone to criminal
activity". The right-of-way is not named. -/
def mayMonitor207b (p : Place) : Bool :=
  p.ownerApproved && p.publiclyAccessible && !p.interior && p.proneToCrime

/-! ## 8. Statements and proofs -/

/-- No fee for fingerprints a city license requires; otherwise the lesser of cost
and the schedule. -/
example : printFee .cityLicense 40_00 25_00 false = 0 := by decide
example : printFee .other 40_00 25_00 false = 25_00 := by decide
/-- A $10 limit set by state law beats both cost and schedule. -/
example : printFee .other 40_00 25_00 false (some 10_00) = 10_00 := by decide

/-- The fee never exceeds the schedule amount. -/
theorem print_fee_capped (p : PrintPurpose) (c m : Cents) (b : Bool) (l : Option Cents) :
    printFee p c m b l ≤ m := by
  cases p <;> cases b <;> cases l <;>
    first
    | exact Nat.zero_le _
    | exact Nat.min_le_right _ _
    | exact Nat.le_trans (Nat.min_le_left _ _) (Nat.min_le_right _ _)

/-- A sergeant (rank 3) may act as lieutenant (rank 4) after one day's absence, not
as captain (rank 5). -/
example : mayDesignate 1 3 4 = true ∧ mayDesignate 1 3 5 = false ∧ mayDesignate 0 3 4 = false := by
  decide

/-- Vacation accrual stops at 720 hours. -/
theorem vacation_capped (b e : Nat) : accrueVacation b e ≤ 720 := Nat.min_le_right _ _

/-- An officer with 400 hours earned who took 80 this year: paid for 320 on the
gross reading. If the 400 is already net of the 80, the second reading pays 240. -/
theorem vacation_payout_readings_differ :
    payoutHoursGross 400 80 = 320 ∧ payoutHoursNetThenDeduct 320 80 = 240 ∧
    payoutHoursLineOfDuty 320 = 320 := by decide

/-- § 34-3(c) cites (a), which is reserved. -/
theorem vacation_reference_to_reserved : section34_3.lookup 'a' = some false := by decide

/-- On duty, § 34-4 is silent whatever the alcohol; off duty, any trace bars authority. -/
theorem on_duty_outside_34_4 (a : Nat) : authorityBarred a true = none := rfl
example : authorityBarred 1 false = some true ∧ authorityBarred 0 false = some false := by decide

/-- A temporary officer may serve 30 days, not 31. -/
example : temporaryServiceOk 30 = true ∧ temporaryServiceOk 31 = false := by decide

/-- A plainclothes officer without identification cannot make refusal an offense. -/
example : refuseAssistOffense true true false = false := by decide

/-- § 34-28 sends antique pistols to Article IV, which is the news media article,
and its notice to §§ 34-29 ff., which are reserved. -/
theorem weapons_references_broken :
    articleTitle 4 = "News media identification" ∧ repealed34_29 = true ∧
    articleTitle 7 = "Disposal of abandoned, unclaimed, or other property" := by decide

/-- A weapon unclaimed for 89 days after notice may not be destroyed; at 90, before
three lieutenants, it may. -/
example : mayDestroyWeapon false false 89 false 3 = false ∧
    mayDestroyWeapon false false 90 false 3 = true ∧
    mayDestroyWeapon false false 90 false 2 = false := by decide

/-- An antique pistol unclaimed for 100 days is not destroyed. -/
example : mayDestroyWeapon false false 100 false 3 true = false := by decide

/-- Ten overtime hours earn fifteen hours of comp time. -/
example : compTenths 100 = 150 := by decide

/-- Comp time stops at 480 hours. -/
theorem comp_capped (b e : Nat) : accrueComp b e ≤ 480 := Nat.min_le_right _ _

/-- The comp payout rate is never below the current rate. -/
theorem comp_rate_at_least_current (a b c d : Cents) : d ≤ compCashRate a b c d :=
  Nat.le_max_right _ _

/-- A police officer who files nothing gets comp time; a firefighter who asks
nothing gets cash. -/
example : policeElection none = .comp ∧ fireElection false true = .cash := by decide

/-- Comp time from before April 15, 1986 is cashable for police and not for fire. -/
theorem pre_1986_comp_time_split :
    pre1986CompCashable .police = true ∧ pre1986CompCashable .fire = false := by decide

/-- A holiday during vacation: not charged for police, charged for fire. -/
theorem holiday_during_leave_split :
    holidayInLeaveCharged .police = false ∧ holidayInLeaveCharged .fire = true := by decide

/-- A police holiday counts 8 hours toward overtime whatever the shift. -/
example : policeHolidayValue true 10 = 8 ∧ policeHolidayValue false 10 = 10 := by decide

/-- The monthly rate of 1 1/4 days adds up to the 15 days a year. -/
theorem monthly_rate_adds_up : 12 * monthlyQuarterDays = 4 * vacationDays 0 := by decide

/-- The vacation table rises one day a year from year 16 to year 22 and stays at
22; it never falls. -/
theorem vacation_table :
    vacationDays 15 = 15 ∧ vacationDays 16 = 16 ∧ vacationDays 22 = 22 ∧ vacationDays 30 = 22 := by
  decide

theorem vacation_monotone (y : Nat) : vacationDays y ≤ vacationDays (y + 1) := by
  simp only [vacationDays]; split <;> split <;> omega

/-- A firefighter's 15 vacation days are 180 hours on suppression, 120 otherwise. -/
example : 15 * fireDayHours true = 180 ∧ 15 * fireDayHours false = 120 := by decide

/-- Called in on the day after Thanksgiving, an Emergency Operations member not
normally scheduled accrues nothing for the shift worked under (e)(3), only the
day-off holiday of (e)(2), but is paid time and a half under (e)(4); called in on
Thanksgiving, he accrues both. -/
theorem day_after_thanksgiving_split :
    fireHolidayAccruals .dayAfterThanksgiving false false true = 1 ∧
    fireHolidayAccruals .dayAfterThanksgiving false false false = 1 ∧
    fireCalledInTimeAndHalf .dayAfterThanksgiving true = true ∧
    fireHolidayAccruals .thanksgiving false false true = 2 := by decide

/-- Christmas on a day off, not called in: one accrual. Scheduled but on paid
leave: one. Scheduled and working a holiday (e)(3) does not list: one. -/
example : fireHolidayAccruals .dec25 false false false = 1 ∧
    fireHolidayAccruals .dec25 true false false true = 1 ∧
    fireHolidayAccruals .other true true false = 1 := by decide

/-- A scheduled member who works the full Christmas shift accrues two holidays, 16 hours. -/
example : 8 * fireHolidayAccruals .dec25 true true false = 16 := by decide

/-- One accrued holiday (8 hours) buys 12 hours off on a 24-hour schedule. -/
example : holidayHoursOff 24 true = 12 ∧ holidayHoursOff 12 false true = 12 ∧
    holidayHoursOff 12 = 8 ∧ holidayHoursOff 10 = 10 ∧ holidayHoursOff 8 = 8 := by decide

/-- A firefighter hired in 2018 who leaves with 20 accrued holidays is paid for 11
(88 hours); on disability, for 20 (160 hours). -/
example : holidayPayoutHours 20 true false = 88 ∧ holidayPayoutHours 20 true true = 160 := by decide

/-- The 46.7-hour average is 6.7 hours a week above the 40-hour threshold. -/
example : fireCycleThresholdTenths - policeThresholdTenths = 67 := by decide

/-- Parental leave rose by half. -/
example : 2 * parentalHours true = 3 * parentalHours false := by decide

set_option maxRecDepth 8000 in
/-- The track application window is 151 days long. -/
theorem track_window_days : ((List.range 200).filter trackApplicationTimely).length = 151 := by
  decide

/-- Outside the 200 days counted there is no timely day. -/
theorem track_window_bounded (d : Nat) (h : trackApplicationTimely d = true) : d ≤ 180 := by
  simp only [trackApplicationTimely, decide_eq_true_eq] at h; omega

/-- Ninety-one minutes on the track is two hours' fee. -/
example : trackHoursCharged 91 = 2 ∧ trackHoursCharged 60 = 1 := by decide

/-- The per-occurrence bodily injury limit equals the per-person limit, so a policy
meeting the per-person minimum with an equal aggregate satisfies both. -/
example : insuranceOk ⟨dollars 300_000, dollars 1_000_000, dollars 1_000_000⟩ = true ∧
    insuranceOk ⟨dollars 300_000, dollars 1_000_000, dollars 999_999⟩ = false := by decide

/-- A loaned item worth $8,000 lost by gross negligence on the job: $5,000; by
ordinary negligence, or outside the scope of employment: nothing. -/
example : museumLiability true true (dollars 8_000) = dollars 5_000 ∧
    museumLiability false true (dollars 8_000) = 0 ∧
    museumLiability true false (dollars 8_000) = 0 := by decide

/-- After the museum closes, the item becomes the museum's a year after the
thirty days: notice 1 March 2027, storage from 31 March 2027 to 31 March 2028,
396 days after notice. -/
example : loanStatus (date 2027 3 1) (date 2027 3 31) true = .lenderMayTake ∧
    loanStatus (date 2027 3 1) (date 2028 3 30) true = .storedAtLenderRisk ∧
    loanStatus (date 2027 3 1) (date 2028 3 31) true = .giftToMuseum := by decide

/-- A rider guiding his own horse commits no § 34-39 offense, nor does one who
prods a patrol horse that is not in use on official duties. -/
example : horseOffense true true true true = false ∧ horseOffense true true false false = false ∧
    horseOffense true true false true = true := by decide

/-- A track permit needs the city attorney's approval of the policy and an
application in time. -/
example :
    let i : Insurance := ⟨dollars 300_000, dollars 1_000_000, dollars 1_000_000⟩
    trackPermitIssues true true true i true true 60 true = true ∧
    trackPermitIssues true true true i true true 60 false = false ∧
    trackPermitIssues true true true i true true 29 true = false := by decide

/-- No donation is accepted before the written application is approved. -/
example : donationAcceptable true false true true true true = true ∧
    donationAcceptable true false true true false false = false := by decide

/-- A card does not open a city building inside a fire line. -/
example : mayEnterLine true false false false = true ∧
    mayEnterLine true false false false true = false := by decide

/-- A candidate with 12 years, 2 as senior captain, is eligible; with 1, not. -/
example : fireChiefEligible 12 2 = true ∧ fireChiefEligible 12 1 = false ∧
    fireChiefEligible 9 5 = false := by decide

/-- A firefighter may serve until the day before the 65th birthday. -/
example : mayRemainOnDuty 64 = true ∧ mayRemainOnDuty 65 = false := by decide

/-- A homeowner spilling consumer pool chemicals at home is not charged, but must
still report; a business that paid the annual contribution is not charged either. -/
example : hazmatCharged ⟨false, true, true, true, false, false⟩ = false ∧
    mustReport ⟨false, true, true, true, false, false⟩ = true ∧
    hazmatCharged ⟨true, false, false, false, false, false⟩ = false ∧
    hazmatCharged ⟨false, false, false, false, false, false⟩ = true := by decide

/-- § 34-61(e)'s $2,000 ceiling fits the fire-safety and public-health cap, which
is the category the section falls in; it would not fit the $500 cap for other
ordinances. The $250 floor fits either. -/
theorem hazmat_fine_needs_category :
    hazmatFine.2 ≤ lgFineCap true ∧ ¬ hazmatFine.2 ≤ lgFineCap false ∧
    hazmatFine.1 ≤ lgFineCap false := by decide

/-- A renewal day is always in January. A card issued in 2026 is invalid on 1
January 2027, and after January 2026 no renewal day comes before then. -/
theorem no_renewal_before_expiry (m d : Nat) (h : renewalWindow m d = true) : m = 1 := by
  simp only [renewalWindow, Bool.and_eq_true, beq_iff_eq] at h; exact h.1

example : cardValid 2026 2027 = false := by decide

/-- January 31 is outside the renewal window. -/
theorem january_31_outside : renewalWindow 1 31 = false ∧ renewalWindow 1 30 = true := by decide

/-- A vehicle card needs a personal card. -/
theorem vehicle_needs_personal (q : Bool) : vehicleCardIssuable false q = false := rfl

/-- An appeal on day 7 is timely; the board must decide by day 28 from denial. -/
example : mediaAppealTimely 7 = true ∧ mediaAppealTimely 8 = false ∧ boardDecisionDue 7 = 28 := by
  decide

/-- A revoked card surrendered on day 3 is on time, on day 10 late; still held on
day 4, late. -/
example : surrenderLate (some 3) 30 = false ∧ surrenderLate (some 10) 30 = true ∧
    surrenderLate none 3 = false ∧ surrenderLate none 4 = true := by decide

/-- A guard company patrolling 12 hours a day is not qualified. -/
example : orgQualified ⟨true, true, 84, 168, true, true, true, true, true, true⟩ = false := by decide

/-- A for-profit company meeting all of § 34-152's items is not an organization,
so it cannot qualify. -/
example : orgQualified ⟨true, true, 168, 168, true, true, true, false, true, true⟩ = false ∧
    orgQualified ⟨true, true, 168, 168, true, true, true, true, true, true⟩ = true := by decide

/-- No application for radio access without qualification. -/
theorem radio_needs_qualification (o : SecurityOrg) (h : orgQualified o = false)
    (a b c : Bool) : radioMayApply o a b c = false := by
  simp [radioMayApply, h]

/-- No access before the chief approves; a ground for revocation does not end an
approval until he acts on it. -/
example : radioAccess false false = false ∧ radioRevocable false true false = true ∧
    radioAccess true false = true ∧ radioAccess true true = false := by decide

/-- An interrogation at the employee's home without consent is unlawful even during
working hours with full notice. -/
example : interrogationOk ⟨true, false, false, true, false, true, true, false, false, false, true⟩ =
    false := by decide

/-- Off-hours interrogation needs both the chief's finding and overtime pay. -/
example : interrogationOk ⟨false, true, false, false, false, true, true, false, false, false, true⟩ =
      false ∧
    interrogationOk ⟨false, true, true, false, false, true, true, false, false, false, true⟩ = true := by
  decide

/-- Refusing the employee any break makes an otherwise lawful interrogation
unlawful. -/
example : interrogationOk ⟨true, false, false, false, false, true, true, false, false, false, false⟩ =
    false := by decide

/-- § 34-165(d)'s definition reaches only accusers of police misconduct and is
scoped to (d), while the word is used only in (c) and (e). -/
theorem complainant_definition_misplaced :
    isComplainant true .fire = false ∧ isComplainant true .police = true ∧
    'd' ∉ usesComplainant := by decide

/-- A written response on day 10 is timely. -/
example : responseTimely 10 = true ∧ responseTimely 11 = false := by decide

/-- A camera may watch a public parking lot whose owner approved; never the inside
of a store, approval or not. -/
example : mayMonitor ⟨false, true, true, false, true⟩ = true := by decide
theorem no_interiors (r o a c : Bool) : mayMonitor ⟨r, o, a, true, c⟩ = false := by
  simp [mayMonitor]

/-- A street corner on the city's right-of-way, identified as prone to crime: within
§§ 34-201 and 34-202, outside § 34-207(b) read literally. -/
theorem row_dropped_by_207b :
    mayMonitor ⟨true, false, true, false, true⟩ = true ∧
    mayMonitor207b ⟨true, false, true, false, true⟩ = false := by decide

/-- § 34-128(h)(6)'s "as defined in section 34-131" points at a section that defines
nothing; "emergency" is defined in § 34-126. -/
theorem emergency_definition_reference :
    "34-131" ∉ definesEmergency ∧ "34-126" ∈ definesEmergency := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def vacationPayout : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 34-3(b): is the lump-sum vacation payout the accumulated \
    balance less hours taken in the year of separation, where the balance already \
    nets out hours taken?"
  assumed := "Both readings are modelled (`payoutHoursGross`, `payoutHoursNetThenDeduct`)."

def complainantScope : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 34-165(d): does 'complainant' as defined for 'this \
    subsection' govern subsections (a)–(f), and does it reach complaints against \
    firefighters?"
  assumed := "The definition is read as applying to the whole section, as written \
    limited to police misconduct (`isComplainant`)."

def calledInDayOff : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 34-59(e)(2)–(3): does an Emergency Operations member called in \
    on a holiday that falls on his day off accrue a holiday for the day off and another for \
    the shift worked, or only one?"
  assumed := "Two on a day of (e)(3)'s second list (`fireHolidayAccruals`)."

def partialHolidayShift : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 34-59(e)(1), (3): does an Emergency Operations member scheduled \
    on a listed holiday who does not complete the 24-hour shift, and is not on paid leave, accrue \
    a holiday?"
  assumed := "No (`fireHolidayAccruals`)."

theorem vacationPayout_settled : Settled vacationPayout := sorry
theorem calledInDayOff_settled : Settled calledInDayOff := sorry
theorem partialHolidayShift_settled : Settled partialHolidayShift := sorry
theorem complainantScope_settled : Settled complainantScope := sorry

def yearOfStorage : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 34-37(f): when does the 'one year of storage' begin, and is \
    the item a gift on its anniversary or only the day after?"
  assumed := "It begins on the last of the lender's thirty days; a gift from the \
    anniversary of that day (`loanStatus`)."

theorem yearOfStorage_settled : Settled yearOfStorage := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch34PoliceFire
