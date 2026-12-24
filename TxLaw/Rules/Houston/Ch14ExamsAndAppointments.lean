import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 14 (part 2): civil service Rules 4–10 —
classification, pay, examinations, lists, appointment, probation, promotion

Written from the printed code (Supplement No. 92; Chapter 14 as amended in its
entirety by Ord. No. 2015-1300), in three passes:

1. **Types** – minutes of the day, calendar days, candidates on a list.
2. **The text, clause by clause** – the minimum age (§ 14-58(3)), raising pay
   to the minimum (§ 14-72), longevity pay (§ 14-73), shift differentials
   (§ 14-74), examination notice, passing grade, review and appeal
   (§§ 14-79 to 14-93), the order of names on lists and how long lists last
   (§§ 14-99 to 14-104), certification and appointments (§§ 14-111 to
   14-115), probation (§§ 14-122 to 14-126) and promotion (§§ 14-131, 14-134).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Shift boundaries overlap.** § 14-74 defines the day shift as one that
  "begins between the hours of 5:00 a.m. and 12:00 noon", the second "between
  ... 12:00 noon and 6:00 p.m.", the third "between ... 6:00 p.m. and 5:00
  a.m." A shift starting at noon, 6 p.m. or 5 a.m. is in two shifts at once,
  and at noon and 6 p.m. the differential is two amounts
  (`shift_boundaries_overlap`, `noon_start_two_rates`). Read with "between"
  excluding its end, the shifts leave those three minutes out instead
  (`exclusive_reading_gaps`).
* **Five business days to look, five days to appeal.** § 14-91 lets an
  examinee inspect his papers "within five business days after the notice of
  the results"; § 14-92 allows an appeal "at any time during the five days
  immediately following notice". On notice given on a Friday, the inspection
  window runs to the next Friday and the appeal window to Wednesday, so an
  examinee who looks on Thursday, as § 14-91 allows, can no longer appeal what
  he finds (`review_outlasts_appeal`).
* **"The necessary number prescribed in subsection (a)".** § 14-111(d) and (e) speak of
  "the necessary number prescribed in subsection (a)"; subsection (a) says only
  that the director "shall certify ... the list of eligibles" and prescribes no
  number. How many names are certified depends on a number the text does not
  give (`certified_count_is_unstated`).
* **Promotion first, or the reemployment list first?** § 14-111(c) fills
  vacancies "by promotion, except when the commission deems" otherwise;
  § 14-111(d) certifies, first, "Former regular employees on a reemployment
  list", "subject to the limitations of the preceding section". Read alone, (c)
  points to the promotion list when the commission finds nothing
  (`promotion_or_reemployment_first`). § 14-142 bars it: "no other names shall
  be certified" until the laid-off have had "a reasonable opportunity to accept
  reemployment", so the reemployment list comes first
  (`reemployment_bars_other_names`), subject to § 14-142's numbered exceptions.
* **Probation absences are a cliff.** § 14-124(a): an absence without pay "for
  a period of over 30 calendar days" does not count toward probation. Thirty
  days away extends nothing; thirty-one extend probation by all thirty-one
  (`probation_absence_cliff`). § 14-73(b), for longevity, excludes only "the
  period in excess of 90 days" (`longevity_leave_no_cliff`).
* **A promotional tie that survives both tiebreaks.** § 14-101 breaks a tie on
  the promotional list by performance rating, then seniority, and stops there
  (`promotional_tie_can_remain`). § 14-99(a)-(b) speaks of the list made from
  "each examination" and orders equal ratings by order of application. A
  choice: § 14-99(b) decides what § 14-101 leaves tied (`promotionalListOrder`).

Not modelled: the commission's classification powers and their judgment
(§§ 14-56, 14-57, 14-59, 14-61 to 14-63, 14-65); the content of examinations
(§§ 14-83, 14-85, 14-88); the director's forms and procedures (§§ 14-110,
14-116, 14-123, 14-132, 14-133); § 14-142's numbered exceptions to the
reemployment list's priority. Holidays are not counted as non-business days
in § 14-91; city holidays would only lengthen the gap. A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.Houston.Ch14ExamsAndAppointments

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Local Government Code Chapter 143, whose police and fire classifications
§ 14-74 leaves out (fire fighters and police officers get their own shift pay
under § 143.047), and the state authority for municipal ordinances. -/
def cites : List (Code × String) := [(.LG, "143.047"), (.LG, "143.027"), (.LG, "51.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["14-58", "14-60", "14-64", "14-72", "14-73", "14-74", "14-79", "14-80", "14-81",
   "14-84", "14-86", "14-87", "14-88", "14-89", "14-91", "14-92", "14-93", "14-99", "14-100",
   "14-101", "14-102", "14-103", "14-104", "14-111", "14-112", "14-113", "14-114",
   "14-115", "14-122", "14-124", "14-125", "14-126", "14-131", "14-134", "14-142"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Classification and pay -/

/-- § 14-58(3): "The minimum age for employment in the classified service of the
city shall be 18 years." -/
def minimumAgeOk (age : Nat) : Bool := 18 ≤ age

/-- § 14-60: an employee whose position is reallocated "to correct an error in
its original allocation" may "continue therein, provided he legally occupies
that position by regular appointment". -/
def continuesAfterReallocation (errorCorrection regularAppointment : Bool) : Bool :=
  errorCorrection && regularAppointment

/-- § 14-64: "No employee shall be appointed, employed, or paid under any title
other than that of the class to which the position occupied by him is
allocated." -/
def paidUnderProperTitle (payTitle allocatedTitle : String) : Bool := payTitle == allocatedTitle

/-- § 14-72: when a compensation plan takes effect, pay "lower than the minimum
for that classification shall have their salary or wage increased to an amount
equal to the minimum"; pay above the maximum is "considered individually" (left as is here).
Cents per hour. -/
def adjustedPay (pay minimum : Cents) : Cents := max pay minimum

/-! ### § 14-73: longevity pay -/

/-- § 14-73(b): days of actual service. Military leave counts; "absent on leave
without pay in excess of 90 days" does not, "only the period in excess of 90
days" of an extended leave being left out. `lwop` lists each spell of leave
without pay, in days; `other` is time out of the city's service. -/
def serviceDays (calendarDays : Nat) (lwop : List Nat) (other : Nat) : Nat :=
  calendarDays - (lwop.map (fun d => d - 90)).sum - other

/-- § 14-73(b): the day from which the one-year periods of actual service run.
**A choice:** each day that does not count moves the hire date one day later. -/
def serviceStart (hired : Day) (lwop : List Nat) (other : Nat) : Day :=
  hired.plus ((lwop.map (fun d => d - 90)).sum + other)

/-- The one-year periods of service completed by `today`, counted no further
than the 25 that reach the cap. § 1-2: "year" means a calendar year, so a period
is complete on the anniversary of `start` (28 February for a 29 February start,
as `plusYears` counts). -/
def yearsOfService (start today : Day) : Nat :=
  (List.range 25).countP fun i => decide (plusYears start (i + 1) ≤ today)

/-- § 14-73(a): "$2.00 per bi-weekly pay period for each one year period of
actual service", and "shall not exceed $50.00 per bi-weekly pay period". Cents
per pay period: the rate earned on `today`. (b) makes it effective only "on the
first day of the first pay period following the employee's anniversary date of
employment"; pay periods are not facts here, so that start is not modelled. -/
def longevityPay (start today : Day) : Cents := min (2_00 * yearsOfService start today) 50_00

/-! ### § 14-74: shift differential -/

/- Minutes since midnight: Common's `hm` (`hm 18 0` is 6 p.m.). -/

inductive Shift where
  | day | second | third
  deriving DecidableEq, Repr

/-- § 14-74(a), with "between" including both ends: the shifts a shift starting
at minute `s` (below `minutesPerDay`) belongs to. The third shift wraps past midnight. -/
def shiftsOf (s : Nat) : List Shift :=
  (if inWindow (hm 5 0) (hm 12 0) s then [.day] else []) ++
  (if inWindow (hm 12 0) (hm 18 0) s then [.second] else []) ++
  (if inWindow (hm 18 0) (hm 5 0) s then [.third] else [])

/-- The same with "between" excluding both ends. -/
def shiftsOfExclusive (s : Nat) : List Shift :=
  (if hm 5 0 < s ∧ s < hm 12 0 then [.day] else []) ++
  (if hm 12 0 < s ∧ s < hm 18 0 then [.second] else []) ++
  (if hm 18 0 < s ∨ s < hm 5 0 then [.third] else [])

/-- § 14-74(b), (c): "$0.25 per hour" on the second shift, "$0.35 per hour" on
the third, for full-time regular employees "other than fire fighters and police
officers". Cents per hour. -/
def differential : Shift → Cents
  | .day => 0 | .second => 25 | .third => 35

/-- § 14-74(b), (c): what an employee on `shift` is paid under this section:
only "full-time regular employees of the city, other than fire fighters and
police officers". -/
def differentialPaid (fullTimeRegular fireFighterOrPolice : Bool) (shift : Shift) : Cents :=
  if fullTimeRegular && !fireFighterOrPolice then differential shift else 0

/-- Every differential a shift starting at `s` could claim, for an employee
§ 14-74 covers. -/
def differentials (s : Nat) : List Cents := (shiftsOf s).map differential

/-! ## 2. Examinations: §§ 14-79 to 14-93 -/

/-- § 14-79: no appointment, "except as otherwise provided for by law, until he
shall have signed a completed application ..., qualified by passing the
required examination, and been certified". The exception covers, for example,
an emergency placement "without regard to the rules governing other
appointments" (§ 14-113(d)) and the director's appointment of "any qualified
person" when there are no eligibles (§ 14-111(f)). -/
def mayBeAppointed (signedApplication passed certified : Bool)
    (otherwiseProvidedByLaw : Bool := false) : Bool :=
  otherwiseProvidedByLaw || (signedApplication && passed && certified)

/-- § 14-80: "Public notice of competitive group examinations shall be given at
least seven calendar days prior", unless waived for "special examinations" where
qualified applicants are hard to find. -/
def examNoticeOk (daysNotice : Nat) (waived : Bool) : Bool := 7 ≤ daysNotice || waived

/-- § 14-81: the notice states "the title, duties and pay", "the qualifications
required", "the time and place for making application", "the time and place of
examination". -/
structure ExamNotice where
  titleDutiesPay : Bool
  qualifications : Bool
  applicationTimePlace : Bool
  examTimePlace : Bool
  deriving DecidableEq, Repr

def ExamNotice.complete (n : ExamNotice) : Bool :=
  n.titleDutiesPay && n.qualifications && n.applicationTimePlace && n.examTimePlace

/-- § 14-84(c): grounds on which an applicant may be rejected. -/
structure ApplicantFacts where
  lacksNoticedQualification : Bool
  physicallyOrMentallyUnqualified : Bool
  dismissedForMisconduct : Bool
  falseMaterialStatement : Bool
  deceptionOrFraud : Bool
  deriving DecidableEq, Repr

def mayReject (a : ApplicantFacts) : Bool :=
  a.lacksNoticedQualification || a.physicallyOrMentallyUnqualified ||
  a.dismissedForMisconduct || a.falseMaterialStatement || a.deceptionOrFraud

/-- § 14-86: "unless a definite figure is set, the passing grade shall be 70,
based upon a total weight of 100". -/
def passingGrade (set : Option Nat) : Nat := set.getD 70

def passes (set : Option Nat) (score : Nat) : Bool := passingGrade set ≤ score

/-- § 14-87(b): "No additional applicant shall be admitted to the examination
room after any candidate has permanently absented himself". -/
def mayAdmit (someoneLeftForGood : Bool) : Bool := !someoneLeftForGood

/-- § 14-89: papers "shall be kept for a minimum of three years". -/
def papersRetentionYears : Nat := 3

/-- § 14-91: inspection "within five business days after the notice of the
results". The last day. Business days are Monday to Friday; holidays are not
skipped (`noHolidays`). -/
def reviewLastDay (notice : Day) : Day := plusBusinessDays noHolidays notice 5

/-- § 14-92: an appeal "at any time during the five days immediately following
notice". **A choice:** calendar days, as written. The last day. -/
def appealLastDay (notice : Day) : Day := periodEndStrict notice 5

/-- § 14-93: a corrected rating moves the name, but the correction "shall not
invalidate any appointment previously made from such list". -/
def appointmentStands (appointedBeforeCorrection : Bool) : Bool := appointedBeforeCorrection

/-! ## 3. Lists of eligibles: §§ 14-99 to 14-104 -/

/-- A candidate on a list. -/
structure Candidate where
  rating : Nat
  /-- order of application, earlier lower -/
  appliedOrder : Nat
  performance : Nat
  seniority : Nat
  deriving DecidableEq, Repr

/-- § 14-99(a), (b): names "in a descending scale order starting with the one
receiving the highest rating"; ties "by the order in which the application was
submitted". `a` ranks above `b`. -/
def aboveOriginal (a b : Candidate) : Bool :=
  b.rating < a.rating || (a.rating == b.rating && a.appliedOrder < b.appliedOrder)

/-- § 14-101's own steps: on a promotional list, ties go to "the higher
performance rating", then "greater seniority". -/
def abovePromotional (a b : Candidate) : Bool :=
  b.rating < a.rating ||
  (a.rating == b.rating && (b.performance < a.performance ||
    (a.performance == b.performance && b.seniority < a.seniority)))

/-- The promotional list's order: § 14-101, then, for candidates it leaves tied,
§ 14-99(b)'s "order in which the application was submitted". A choice:
§ 14-99(a) speaks of the list from "each examination", so (b) fills what
§ 14-101 leaves open. -/
def promotionalListOrder (a b : Candidate) : Bool :=
  abovePromotional a b ||
  (a.rating == b.rating && a.performance == b.performance && a.seniority == b.seniority &&
    a.appliedOrder < b.appliedOrder)

/-- § 14-100: "All lists of eligibles shall remain in existence for one year
unless sooner exhausted"; § 14-102(a): a laid-off employee's name "shall remain
thereon for a period of one year". In months. -/
def listLifeMonths : Nat := 12

def listAlive (monthsSinceMade : Nat) (exhausted : Bool) : Bool :=
  monthsSinceMade < listLifeMonths && !exhausted

/-- The reasons a name may be removed: the eight of § 14-103;
`examinationOffense`, § 14-104 ("In all cases, violation of this rule may
result in removal of the offending employee or candidate from all lists of
eligibles"); and `rejectionGround`, § 14-84(c) (on a ground for rejecting an
application, the commission "may cancel the eligibility" of one already on a
list); and `listError`, § 14-88 (the commission may "correct, amend, or revoke
any ... list ... when it appears that an error or injustice has been done";
its striking of an incapacitated eligible falls under `unqualified`). -/
inductive RemovalReason where
  | noInterview | declined | notLocated | continuedUnavailable | noReportAfterAppointment
  | death | lostWorkAuthority | unqualified
  | examinationOffense | rejectionGround | listError
  deriving DecidableEq, Repr

/-- Removal needs one of the reasons above. -/
def mayRemove (r : Option RemovalReason) : Bool := r.isSome

/-- § 14-104: what follows a violation of the examination rule, by who committed it. -/
inductive Violator where
  | cityEmployee | applicant | noncivilServiceEmployee
  deriving DecidableEq, Repr

inductive Consequence where
  /-- "grounds immediate indefinite suspension" -/
  | indefiniteSuspension
  /-- "shall cancel all present rights" to consideration -/
  | cancelRights
  /-- "grounds for the immediate discharge or termination" -/
  | discharge
  deriving DecidableEq, Repr

def consequence : Violator → Consequence
  | .cityEmployee => .indefiniteSuspension
  | .applicant => .cancelRights
  | .noncivilServiceEmployee => .discharge

/-! ## 4. Certification and appointment: §§ 14-111 to 14-115 -/

/-- § 14-111(d): "The eligibles to be certified ... chosen in this order: (1)
... reemployment list ... (2) ... promotion list ... (3) ... reappointment ...
(4) ... original employment list. All names on one of such lists shall be
exhausted before names from another list may be certified". `n` is "the
necessary number prescribed in subsection (a)", which (a) does not give.
§ 14-142 limits the order: "no other names shall be certified" until the
laid-off have had "a reasonable opportunity to accept reemployment", so while
any are still waiting (`reemployment`) no other list tops theirs up. -/
def certify (n : Nat) (reemployment promotion reappointment original : List String) :
    List String :=
  if !reemployment.isEmpty then reemployment.take n
  else (promotion ++ reappointment ++ original).take n

/-- Which list is drawn on first. -/
inductive Source where
  | reemployment | promotion | reappointment | original | none
  deriving DecidableEq, Repr

/-- § 14-111(d): the first non-empty list in its order. -/
def firstSourceD (reemployment promotion reappointment original : List String) : Source :=
  if !reemployment.isEmpty then .reemployment
  else if !promotion.isEmpty then .promotion
  else if !reappointment.isEmpty then .reappointment
  else if !original.isEmpty then .original
  else .none

/-- § 14-111(c) read alone: "Vacancies ... shall be filled by promotion, except
when the commission deems that the interests of the city may be served better"
by demotion, transfer, reemployment or original employment. § 14-142 limits it:
`firstSource`. -/
def firstSourceC (promotion : List String) (commissionDeemsOtherwise : Bool) (other : Source) :
    Source :=
  if commissionDeemsOtherwise || promotion.isEmpty then other else .promotion

/-- § 14-142 over § 14-111(c): while anyone laid off has not yet had "a
reasonable opportunity to accept reemployment", "no other names shall be
certified". `reemployment` lists those still waiting, after any exception of
§ 14-142(1)-(3) the commission has approved. -/
def firstSource (reemployment promotion : List String) (commissionDeemsOtherwise : Bool)
    (other : Source) : Source :=
  if !reemployment.isEmpty then .reemployment
  else firstSourceC promotion commissionDeemsOtherwise other

/-- § 14-112: "An appointment shall become effective as of the date on which the
appointee enters upon duty." -/
def effectiveDay (_appointedDay enteredDutyDay : Nat) : Nat := enteredDutyDay

#guard effectiveDay 10 5 == 5 && effectiveDay 5 10 == 10

/-- § 14-113(c): "No temporary appointment shall be made for a period of more
than six months, but may be extended by the commission". -/
def temporaryOk (months : Nat) (extendedByCommission : Bool) : Bool := months ≤ 6 || extendedByCommission

/-- § 14-113(d), (e): an emergency placement lasts no "longer than the duration
of the emergency"; "Successive or consecutive emergency appointments shall be
made only with express approval by the commission". The 90 working days are
the commission's aim ("with a view of limiting a person to a total of 90
working days"), not a fixed bar, so they are not a condition here. -/
def emergencyOk (withinEmergency successive approved : Bool) : Bool :=
  withinEmergency && (!successive || approved)

/-- § 14-113(e): the total the commission's approvals aim at, in working days. -/
def emergencyTargetWorkingDays : Nat := 90

/-- § 14-114: whose appointments need the commission's approval first. -/
inductive Appointment where
  | regularFromList | temporary | emergency
  deriving DecidableEq, Repr

/-- § 14-114(a)–(c): regular appointments from lists need no approval;
temporary ones need it before payroll is certified; emergency ones need none
before employment begins, but must be reported. -/
def needsApprovalFirst : Appointment → Bool
  | .regularFromList => false | .temporary => true | .emergency => false

/-- § 14-115(c): a move to a class "carrying a higher maximum salary shall be
deemed a promotion", to one with "a lower maximum salary ... a demotion". -/
inductive Move where
  | promotion | demotion | lateral
  deriving DecidableEq, Repr

def classifyMove (fromMax toMax : Cents) : Move :=
  if fromMax < toMax then .promotion else if toMax < fromMax then .demotion else .lateral

/-- § 14-115(b): a transfer between departments "only upon approval of the
commission and both department directors". -/
def interDepartmentTransferOk (commission fromDirector toDirector : Bool) : Bool :=
  commission && fromDirector && toDirector

/-! ## 5. Probation and promotion: §§ 14-122 to 14-134 -/

/-- § 14-122(a): "a probationary period of 12 consecutive months"; (b) "an
additional probationary period of six months" on promotion. § 1-2 makes a month
a calendar month. The length in days of the period beginning on `start`. -/
def probationDays (promotion : Bool) (start : Day) : Nat :=
  daysBetween start (plusMonths start (if promotion then 6 else 12))

/-- § 14-124(a): an absence without pay "for a period of over 30 calendar days
... shall not count", and the time must be served again. Days of probation
needed with one such absence of `absent` days. -/
def probationWithAbsence (promotion : Bool) (start : Day) (absent : Nat) : Nat :=
  probationDays promotion start + (if 30 < absent then absent else 0)

/-- § 14-124(b): a transfer to another department during probation starts "a
new probationary period at the time of his transfer". Days still to serve. -/
def remainingAfterTransfer (promotion : Bool) (transfer : Day) (_served : Nat) : Nat :=
  probationDays promotion transfer

/-- § 14-125(a): a probationer removed "shall not be entitled to a review or
hearing before the commission"; (b) one removed from a promotion is "restored to
his former classification ... unless the employee consents to other
placement". -/
def hearingOnRemoval (onProbation : Bool) : Bool := !onProbation

def restoredToFormer (removedFromPromotion consentsOtherwise : Bool) : Bool :=
  removedFromPromotion && !consentsOtherwise

/-- § 14-126: what the section asks before any credit. -/
structure PriorService where
  /-- the position "was not theretofore subject to civil service protections"
  and council or commission action made it a civil service position -/
  newlyCivilService : Bool
  /-- "the incumbent thereof qualifies for and continues to hold such position" -/
  incumbentQualifies : Bool
  /-- "without a break in service" -/
  noBreakInService : Bool
  departmentDirectorRecommends : Bool
  directorRecommends : Bool
  /-- the finding that duties "have not substantially changed" -/
  dutiesNotSubstantiallyChanged : Bool
  deriving DecidableEq, Repr

def PriorService.creditAvailable (p : PriorService) : Bool :=
  p.newlyCivilService && p.incumbentQualifies && p.noBreakInService &&
  p.departmentDirectorRecommends && p.directorRecommends && p.dutiesNotSubstantiallyChanged

/-- § 14-126: the commission may credit "all or a portion of his prior service
time or none" toward the appointment probation. `credited` is what it grants;
`start` is when that probation began. Days of probation left. -/
def probationAfterCredit (p : PriorService) (start : Day) (credited : Nat) : Nat :=
  probationDays false start - (if p.creditAvailable then credited else 0)

/-- § 14-131: "Promotions shall involve a definite change in duties or an
increase in responsibilities and an increase in pay grade and shall not be made
merely for the purpose of effecting an increase in compensation." **A choice:**
the pay grade goes with either alternative (compare § 14-115(c)). -/
def validPromotion (dutiesChange moreResponsibility gradeUp merelyForPay : Bool) : Bool :=
  (dutiesChange || moreResponsibility) && gradeUp && !merelyForPay

/-- § 14-134: a temporary promotion "shall continue only during such period of
sickness, disability or other absence". -/
def temporaryPromotionContinues (absenceContinues : Bool) : Bool := absenceContinues

/-! ## 6. Statements and proofs -/

/-! ### Pay -/

/-- Longevity reaches its $50 cap at 25 years and stays there. -/
theorem longevity_caps_at_25 (start today : Day) (h : plusYears start 25 ≤ today) :
    longevityPay start today = 50_00 := by
  have h25 : yearsOfService start today = 25 := by
    have : yearsOfService start today = (List.range 25).length := by
      refine List.countP_eq_length.mpr fun i hi => decide_eq_true ?_
      have hi' : i + 1 ≤ 25 := List.mem_range.mp hi
      exact Nat.le_trans (plusYears_mono hi' (Nat.le_refl start.n)) h
    simpa using this
  simp only [longevityPay, h25]
  decide

/- A year from 1 March 2027 takes in 29 February 2028: 365 days served is not
yet a year. -/
example : longevityPay (date 2027 3 1) (date 2028 2 29) = 0 ∧
    longevityPay (date 2027 3 1) (date 2028 3 1) = 2_00 := by decide

example : longevityPay (date 2000 1 1) (date 2024 1 1) = 48_00 ∧
    longevityPay (serviceStart (date 2027 3 1) [120] 0) (date 2028 3 30) = 0 ∧
    longevityPay (serviceStart (date 2027 3 1) [120] 0) (date 2028 3 31) = 2_00 := by decide

/-- A leave without pay of 120 days removes 30 days of service; one of 90 removes
none: no cliff. -/
theorem longevity_leave_no_cliff :
    serviceDays 3650 [120] 0 = 3620 ∧ serviceDays 3650 [90] 0 = 3650 ∧
    serviceDays 3650 [91] 0 = 3649 := by decide

/-- Pay below the new minimum is raised to it; pay above is left. -/
example : adjustedPay 1500 1800 = 1800 ∧ adjustedPay 2000 1800 = 2000 := by decide

/-! ### Shifts -/

/-- Starts at 5 a.m., noon and 6 p.m. each fall in two shifts. -/
theorem shift_boundaries_overlap :
    shiftsOf (hm 5 0) = [.day, .third] ∧ shiftsOf (hm 12 0) = [.day, .second] ∧
    shiftsOf (hm 18 0) = [.second, .third] := by decide

/-- A noon start is owed nothing or 25 cents an hour; a 6 p.m. start, 25 or 35. -/
theorem noon_start_two_rates :
    differentials (hm 12 0) = [0, 25] ∧ differentials (hm 18 0) = [25, 35] := by decide

/-- Every other start is in exactly one shift. -/
theorem other_starts_one_shift (s : Nat) (h : s < minutesPerDay)
    (h1 : s ≠ hm 5 0) (h2 : s ≠ hm 12 0) (h3 : s ≠ hm 18 0) : (shiftsOf s).length = 1 := by
  simp only [shiftsOf, inWindow, hm, minutesPerDay] at *
  by_cases a1 : 300 ≤ s <;> by_cases a2 : s ≤ 720 <;> by_cases a3 : 720 ≤ s <;>
    by_cases a4 : s ≤ 1080 <;> by_cases a5 : 1080 ≤ s <;> by_cases a6 : s ≤ 300 <;>
    simp [a1, a2, a3, a4, a5, a6] <;> omega

/-- Read exclusively, the three boundary minutes belong to no shift. -/
theorem exclusive_reading_gaps :
    shiftsOfExclusive (hm 5 0) = [] ∧ shiftsOfExclusive (hm 12 0) = [] ∧
    shiftsOfExclusive (hm 18 0) = [] := by decide

/-- A police officer or a part-time employee on the third shift gets nothing
under § 14-74. -/
example : differentialPaid true false .third = 35 ∧ differentialPaid true true .third = 0 ∧
    differentialPaid false false .third = 0 := by decide

/-! ### Examinations -/

/-- Notice of results on Friday 11 December 2026: the five-business-day review
runs to Friday 18 December; the five-day appeal to Wednesday 16 December.
Looking on Thursday 17 December is allowed, appealing then is late. -/
theorem review_outlasts_appeal :
    reviewLastDay (date 2026 12 11) = date 2026 12 18 ∧
    appealLastDay (date 2026 12 11) = date 2026 12 16 ∧
    appealLastDay (date 2026 12 11) < date 2026 12 17 ∧
    date 2026 12 17 ≤ reviewLastDay (date 2026 12 11) := by decide

/-- Notice on a Monday: the windows end Monday and Saturday; review still outlasts appeal. -/
example : reviewLastDay (date 2026 12 7) = date 2026 12 14 ∧
    appealLastDay (date 2026 12 7) = date 2026 12 12 := by decide

/-- Whatever the weekday of the notice, the review window ends no earlier than
the appeal window. -/
theorem review_never_shorter :
    (List.range 7).all (fun i =>
      let d : Day := (date 2026 12 7).plus i
      decide (appealLastDay d ≤ reviewLastDay d)) = true := by decide

/-- It ends strictly later on every day of the week but Sunday, when both end
on the following Friday. -/
theorem review_longer_except_sunday :
    (List.range 7).all (fun i =>
      let d : Day := (date 2026 12 7).plus i
      decide (appealLastDay d < reviewLastDay d) == (d.weekday != 6)) = true := by decide

/-- An emergency placement needs none of the three § 14-79 steps. -/
example : mayBeAppointed false false false = false ∧
    mayBeAppointed false false false true = true := by decide

/-- Default passing grade 70. -/
example : passes none 70 = true ∧ passes none 69 = false ∧ passes (some 60) 65 = true := by decide

/-- Six days' notice of an examination is short unless waived. -/
example : examNoticeOk 6 false = false ∧ examNoticeOk 6 true = true := by decide

/-! ### Lists -/

/-- On an original list, two different candidates with equal ratings are always
ordered one way or the other (applications are received in some order). -/
theorem original_ties_broken (a b : Candidate) (h : a.appliedOrder ≠ b.appliedOrder) :
    aboveOriginal a b = true ∨ aboveOriginal b a = true := by
  simp only [aboveOriginal, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
  omega

/-- Under § 14-101 alone, equal rating, performance and seniority leave the two
unordered. -/
theorem promotional_tie_can_remain :
    let a : Candidate := ⟨85, 1, 4, 10⟩
    let b : Candidate := ⟨85, 2, 4, 10⟩
    abovePromotional a b = false ∧ abovePromotional b a = false := by decide

/-- With § 14-99(b) behind it, the earlier application ranks higher. -/
example : promotionalListOrder ⟨85, 1, 4, 10⟩ ⟨85, 2, 4, 10⟩ = true ∧
    promotionalListOrder ⟨85, 2, 4, 10⟩ ⟨85, 1, 4, 10⟩ = false := by decide

/-- An examination offense is a ground for removal; no ground, no removal. -/
example : mayRemove (some .examinationOffense) = true ∧ mayRemove none = false := by decide

/-- A list made 12 months ago has expired. -/
example : listAlive 11 false = true ∧ listAlive 12 false = false := by decide

/-! ### Certification -/

/-- How many are certified depends on a number § 14-111(a) does not state. -/
theorem certified_count_is_unstated :
    certify 1 [] ["P1", "P2"] [] ["O"] = ["P1"] ∧
    certify 3 [] ["P1", "P2"] [] ["O"] = ["P1", "P2", "O"] := by decide

/-- A name from the original list is certified only once all earlier lists are
used up. -/
example : certify 3 [] ["P1", "P2"] [] ["O1", "O2"] = ["P1", "P2", "O1"] := by decide

/-- While a laid-off employee is still waiting, no other name is certified with
his, even short of the number wanted (§ 14-142). -/
example : certify 4 ["R"] ["P1", "P2"] [] ["O1", "O2"] = ["R"] := by decide

/-- With a reemployment list and a promotion list both standing, and no
commission finding, § 14-111(c) read alone points to promotion and (d) to
reemployment. -/
theorem promotion_or_reemployment_first :
    firstSourceC ["P"] false .reemployment = .promotion ∧
    firstSourceD ["R"] ["P"] [] [] = .reemployment := by decide

/-- § 14-142 settles it: while anyone laid off is still waiting, the
reemployment list comes first, whatever the promotion list holds and whatever
the commission deems. -/
theorem reemployment_bars_other_names (r : String) (rs ps : List String) (deems : Bool)
    (other : Source) : firstSource (r :: rs) ps deems other = .reemployment := by
  simp [firstSource]

/-- A move between classes is exactly one of promotion, demotion or lateral. -/
theorem move_trichotomy (a b : Cents) :
    (classifyMove a b = .promotion ↔ a < b) ∧ (classifyMove a b = .demotion ↔ b < a) ∧
    (classifyMove a b = .lateral ↔ a = b) := by
  unfold classifyMove
  rcases Nat.lt_trichotomy a b with h | h | h
  · have h' : ¬ b < a := Nat.lt_asymm h
    simp [h, h', Nat.ne_of_lt h]
  · subst h; simp
  · have h' : ¬ a < b := Nat.lt_asymm h
    simp [h, h', Nat.ne_of_gt h]

/-- A second emergency appointment needs the commission's express approval;
a first one needs only the emergency. -/
example : emergencyOk true true false = false ∧ emergencyOk true false false = true ∧
    emergencyOk false false false = false := by decide

/-- A seven-month temporary appointment needs the commission's extension. -/
example : temporaryOk 7 false = false ∧ temporaryOk 6 false = true := by decide

/-! ### Probation -/

/-- Six calendar months from 1 January 2027 are 181 days; twelve from 1 March
2027 take in a 29 February and are 366. -/
example : probationDays true (date 2027 1 1) = 181 ∧
    probationDays false (date 2027 3 1) = 366 := by decide

/-- An absence of 30 days without pay extends probation not at all; 31 days
extends it by 31. -/
theorem probation_absence_cliff :
    probationWithAbsence false (date 2026 1 1) 30 = 365 ∧
    probationWithAbsence false (date 2026 1 1) 31 = 396 := by decide

/-- A transfer after eleven months starts the year again. -/
example : remainingAfterTransfer false (date 2026 1 1) 335 = 365 := by decide

/-- Credit is open for a newly redesignated position, not for one that was
always civil service. -/
example : probationAfterCredit ⟨true, true, true, true, true, true⟩ (date 2026 1 1) 100 = 265 ∧
    probationAfterCredit ⟨false, true, true, true, true, true⟩ (date 2026 1 1) 100 = 365 := by
  decide

/-- A probationer gets no commission hearing on removal. -/
example : hearingOnRemoval true = false := by decide

/-- A promotion made only to raise pay is not a promotion under § 14-131. More
responsibility with a higher pay grade is enough without a change in duties. -/
example : validPromotion true true true true = false ∧
    validPromotion false true true false = true ∧
    validPromotion true false false false = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def shiftBetween : OpenQuestion where
  sections := [(.LG, "143.047")]
  question := "Houston Code § 14-74: is a shift that begins exactly at 5 a.m., noon or \
    6 p.m. a day, second or third shift, and which differential is owed?"
  assumed := "'Between' includes both ends (`shiftsOf`), so such a shift is in two \
    shifts; the exclusive reading (`shiftsOfExclusive`) puts it in none."

def fiveDays : OpenQuestion where
  sections := [(.LG, "51.001")]
  question := "Houston Code § 14-92: are 'the five days immediately following notice' \
    calendar days, or business days as in § 14-91?"
  assumed := "Calendar days, as written (`appealLastDay`)."

def certificationOrder : OpenQuestion where
  sections := [(.LG, "51.001")]
  question := "Houston Code § 14-111(c)–(d): when both a reemployment list and a \
    promotion list exist, which is certified first absent a commission finding?"
  assumed := "The reemployment list, under § 14-142's bar on certifying other names \
    (`firstSource`)."

def promotionalResidualTie : OpenQuestion where
  sections := [(.LG, "51.001")]
  question := "Houston Code §§ 14-99(b) and 14-101: when two candidates on a promotional \
    list are equal in rating, performance rating and seniority, does order of application \
    decide?"
  assumed := "Yes, § 14-99(b) fills the gap (`promotionalListOrder`)."

def promotionElements : OpenQuestion where
  sections := [(.LG, "51.001")]
  question := "Houston Code § 14-131: in 'a definite change in duties or an increase in \
    responsibilities and an increase in pay grade', is a higher pay grade needed when \
    there is a definite change in duties?"
  assumed := "Yes, with either alternative (`validPromotion`)."

def longevityYears : OpenQuestion where
  sections := [(.LG, "51.001")]
  question := "Houston Code § 14-73: how does leave that does not count move the end of \
    'each one year period of actual service', and when is a period complete for an \
    employee hired on 29 February?"
  assumed := "Each uncounted day moves the hire date a day later (`serviceStart`); the \
    anniversary of 29 February is 28 February (`yearsOfService`)."

theorem longevityYears_settled : Settled longevityYears := sorry
theorem promotionElements_settled : Settled promotionElements := sorry
theorem shiftBetween_settled : Settled shiftBetween := sorry
theorem fiveDays_settled : Settled fiveDays := sorry
theorem certificationOrder_settled : Settled certificationOrder := sorry
theorem promotionalResidualTie_settled : Settled promotionalResidualTie := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch14ExamsAndAppointments
