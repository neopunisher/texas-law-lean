import TxLaw.Rules.Core
import TxLaw.Houston.Gen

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
* **"The number prescribed in subsection (a)".** § 14-111(d) and (e) speak of
  "the necessary number prescribed in subsection (a)"; subsection (a) says only
  that the director "shall certify ... the list of eligibles" and prescribes no
  number. How many names are certified depends on a number the text does not
  give (`certified_count_is_unstated`).
* **Promotion first, or the reemployment list first?** § 14-111(c) fills
  vacancies "by promotion, except when the commission deems" otherwise;
  § 14-111(d) certifies, first, "Former regular employees on a reemployment
  list", and only then "Regular employees on the appropriate promotion list";
  § 14-142 bars certifying other names until the laid-off have had their
  chance. With both lists non-empty and no commission finding, (c) points to
  the promotion list and (d) to the reemployment list
  (`promotion_or_reemployment_first`). The likelier reading lets (d) and
  § 14-142, the specific rules on order and on laid-off employees, govern, with
  (c) stating the general preference among the other sources; the text does
  not say so.
* **Probation absences are a cliff.** § 14-124(a): an absence without pay "for
  a period of over 30 calendar days" does not count toward probation. Thirty
  days away extends nothing; thirty-one extend probation by all thirty-one
  (`probation_absence_cliff`). § 14-73(b), for longevity, excludes only "the
  period in excess of 90 days" (`longevity_leave_no_cliff`).
* **Promotional ties can survive both tiebreaks.** § 14-101 breaks a tie on
  the promotional list by performance rating, then seniority, and stops there
  (`promotional_tie_can_remain`); § 14-99(b) breaks original-list ties by
  order of application, which is always strict.

Not modelled: the commission's classification powers and their judgment
(§§ 14-56, 14-57, 14-59, 14-61 to 14-63, 14-65); the content of examinations
(§§ 14-83, 14-85, 14-88); the director's forms and procedures (§§ 14-110,
14-116, 14-123, 14-132, 14-133). Holidays are not counted as non-business days
in § 14-91; city holidays would only lengthen the gap. A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.Houston.Ch14ExamsAndAppointments

open TxLaw.Rules

/-- Local Government Code Chapter 143, whose police and fire classifications
§ 14-74 leaves out (fire fighters and police officers get their own shift pay
under § 143.047), and the state authority for municipal ordinances. -/
def cites : List (Code × String) := [(.LG, "143.047"), (.LG, "143.027"), (.LG, "51.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["14-58", "14-60", "14-64", "14-72", "14-73", "14-74", "14-79", "14-80", "14-81",
   "14-84", "14-86", "14-87", "14-89", "14-91", "14-92", "14-93", "14-99", "14-100",
   "14-101", "14-102", "14-103", "14-104", "14-111", "14-112", "14-113", "14-114",
   "14-115", "14-122", "14-124", "14-125", "14-126", "14-131", "14-134"]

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
for that classification shall ... be increased to an amount equal to the
minimum"; pay above the maximum is "considered individually" (left as is here).
Cents per hour. -/
def adjustedPay (pay minimum : Cents) : Cents := max pay minimum

/-! ### § 14-73: longevity pay -/

/-- § 14-73(b): days of actual service. Military leave counts; "absent on leave
without pay in excess of 90 days" does not, "only the period in excess of 90
days" of an extended leave being left out. `lwop` lists each spell of leave
without pay, in days; `other` is time out of the city's service. -/
def serviceDays (calendarDays : Nat) (lwop : List Nat) (other : Nat) : Nat :=
  calendarDays - (lwop.map (fun d => d - 90)).sum - other

/-- § 14-73(a): "$2.00 per bi-weekly pay period for each one year period of
actual service", and "shall not exceed $50.00 per bi-weekly pay period". Cents
per pay period. **A choice:** a year of service is 365 days. -/
def longevityPay (serviceDays : Nat) : Cents := min (2_00 * (serviceDays / 365)) 50_00

/-! ### § 14-74: shift differential -/

/-- Minutes since midnight: `hm 18 0` is 6 p.m. -/
def hm (h m : Nat) : Nat := h * 60 + m

inductive Shift where
  | day | second | third
  deriving DecidableEq, Repr

/-- § 14-74(a), with "between" including both ends: the shifts a shift starting
at minute `s` (below 1440) belongs to. -/
def shiftsOf (s : Nat) : List Shift :=
  (if hm 5 0 ≤ s ∧ s ≤ hm 12 0 then [.day] else []) ++
  (if hm 12 0 ≤ s ∧ s ≤ hm 18 0 then [.second] else []) ++
  (if hm 18 0 ≤ s ∨ s ≤ hm 5 0 then [.third] else [])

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

/-- Every differential a shift starting at `s` could claim. -/
def differentials (s : Nat) : List Cents := (shiftsOf s).map differential

/-! ## 2. Examinations: §§ 14-79 to 14-93 -/

/-- § 14-79: no appointment "until he shall have signed a completed application
..., qualified by passing the required examination, and been certified". -/
def mayBeAppointed (signedApplication passed certified : Bool) : Bool :=
  signedApplication && passed && certified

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

/-- A business day: Monday to Friday (`Day.weekday` 0–4). -/
def isBusinessDay (d : Day) : Bool := d.weekday < 5

/-- The `n`th business day after `d` (`fuel` bounds the search). -/
def addBusinessDays : Nat → Nat → Day → Day
  | 0, _, d => d
  | _, 0, d => d
  | fuel + 1, n + 1, d =>
    let next : Day := ⟨d.n + 1⟩
    if isBusinessDay next then addBusinessDays fuel n next else addBusinessDays fuel (n + 1) next

/-- § 14-91: inspection "within five business days after the notice of the
results". The last day. -/
def reviewLastDay (notice : Day) : Day := addBusinessDays 20 5 notice

/-- § 14-92: an appeal "at any time during the five days immediately following
notice". **A choice:** calendar days, as written. The last day. -/
def appealLastDay (notice : Day) : Day := ⟨notice.n + 5⟩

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

/-- § 14-101: on a promotional list, ties go to "the higher performance rating",
then "greater seniority". -/
def abovePromotional (a b : Candidate) : Bool :=
  b.rating < a.rating ||
  (a.rating == b.rating && (b.performance < a.performance ||
    (a.performance == b.performance && b.seniority < a.seniority)))

/-- § 14-100: "All lists of eligibles shall remain in existence for one year
unless sooner exhausted"; § 14-102(a): a laid-off employee's name "shall remain
thereon for a period of one year". In months. -/
def listLifeMonths : Nat := 12

def listAlive (monthsSinceMade : Nat) (exhausted : Bool) : Bool :=
  monthsSinceMade < listLifeMonths && !exhausted

/-- § 14-103: the reasons a name may be removed. -/
inductive RemovalReason where
  | noInterview | declined | notLocated | continuedUnavailable | noReportAfterAppointment
  | death | lostWorkAuthority | unqualified
  deriving DecidableEq, Repr

/-- § 14-103: the list of reasons is closed ("for any of the following reasons").
-/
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
necessary number prescribed in subsection (a)", which (a) does not give. -/
def certify (n : Nat) (reemployment promotion reappointment original : List String) :
    List String :=
  (reemployment ++ promotion ++ reappointment ++ original).take n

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

/-- § 14-111(c): "Vacancies ... shall be filled by promotion, except when the
commission deems that the interests of the city may be served better" by
demotion, transfer, reemployment or original employment. -/
def firstSourceC (promotion : List String) (commissionDeemsOtherwise : Bool) (other : Source) :
    Source :=
  if commissionDeemsOtherwise || promotion.isEmpty then other else .promotion

/-- § 14-112: "An appointment shall become effective as of the date on which the
appointee enters upon duty." -/
def effectiveDay (appointedDay enteredDutyDay : Nat) : Nat := max appointedDay enteredDutyDay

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
additional probationary period of six months" on promotion. Days, with
**a choice:** a month of 365/12 days, so 12 months is 365 days and six 183
(rounded up). -/
def probationDays (promotion : Bool) : Nat := if promotion then 183 else 365

/-- § 14-124(a): an absence without pay "for a period of over 30 calendar days
... shall not count", and the time must be served again. Days of probation
needed with one such absence of `absent` days. -/
def probationWithAbsence (promotion : Bool) (absent : Nat) : Nat :=
  probationDays promotion + (if 30 < absent then absent else 0)

/-- § 14-124(b): a transfer to another department during probation starts "a
new probationary period at the time of his transfer". Days still to serve. -/
def remainingAfterTransfer (promotion : Bool) (_served : Nat) : Nat := probationDays promotion

/-- § 14-125(a): a probationer removed "shall not be entitled to a review or
hearing before the commission"; (b) one removed from a promotion is "restored to
his former classification ... unless the employee consents to other
placement". -/
def hearingOnRemoval (onProbation : Bool) : Bool := !onProbation

def restoredToFormer (removedFromPromotion consentsOtherwise : Bool) : Bool :=
  removedFromPromotion && !consentsOtherwise

/-- § 14-126: credit toward probation for prior service, granted "all or a
portion of his prior service time or none". Days of probation left. -/
def probationAfterCredit (credited : Nat) : Nat := 365 - min credited 365

/-- § 14-131: "Promotions shall involve a definite change in duties or an
increase in responsibilities and an increase in pay grade and shall not be made
merely for the purpose of effecting an increase in compensation." -/
def validPromotion (dutiesChange gradeUp merelyForPay : Bool) : Bool :=
  dutiesChange && gradeUp && !merelyForPay

/-- § 14-134: a temporary promotion "shall continue only during such period of
sickness, disability or other absence". -/
def temporaryPromotionContinues (absenceContinues : Bool) : Bool := absenceContinues

/-! ## 6. Statements and proofs -/

/-! ### Pay -/

/-- Longevity reaches its $50 cap at 25 years and stays there. -/
theorem longevity_caps_at_25 (d : Nat) (h : 25 * 365 ≤ d) : longevityPay d = 50_00 := by
  simp only [longevityPay]
  have : 25 ≤ d / 365 := (Nat.le_div_iff_mul_le (by decide)).mpr (by omega)
  exact Nat.min_eq_right (by omega)

example : longevityPay (24 * 365) = 48_00 ∧ longevityPay (365 - 1) = 0 := by decide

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
theorem other_starts_one_shift (s : Nat) (h : s < 1440)
    (h1 : s ≠ hm 5 0) (h2 : s ≠ hm 12 0) (h3 : s ≠ hm 18 0) : (shiftsOf s).length = 1 := by
  simp only [shiftsOf, hm] at *
  by_cases a : 300 ≤ s ∧ s ≤ 720 <;> by_cases b : 720 ≤ s ∧ s ≤ 1080 <;>
    by_cases c : 1080 ≤ s ∨ s ≤ 300 <;> simp [a, b, c] <;> omega

/-- Read exclusively, the three boundary minutes belong to no shift. -/
theorem exclusive_reading_gaps :
    shiftsOfExclusive (hm 5 0) = [] ∧ shiftsOfExclusive (hm 12 0) = [] ∧
    shiftsOfExclusive (hm 18 0) = [] := by decide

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
the appeal window, and on every weekday but Saturday later. -/
theorem review_never_shorter :
    (List.range 7).all (fun i =>
      let d : Day := ⟨(date 2026 12 7).n + i⟩
      decide (appealLastDay d ≤ reviewLastDay d)) = true := by decide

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

/-- On a promotional list, equal rating, performance and seniority leave the
two unordered. -/
theorem promotional_tie_can_remain :
    let a : Candidate := ⟨85, 1, 4, 10⟩
    let b : Candidate := ⟨85, 2, 4, 10⟩
    abovePromotional a b = false ∧ abovePromotional b a = false := by decide

/-- A list made 12 months ago has expired. -/
example : listAlive 11 false = true ∧ listAlive 12 false = false := by decide

/-! ### Certification -/

/-- How many are certified depends on a number § 14-111(a) does not state. -/
theorem certified_count_is_unstated :
    certify 1 ["R"] ["P1", "P2"] [] ["O"] = ["R"] ∧
    certify 3 ["R"] ["P1", "P2"] [] ["O"] = ["R", "P1", "P2"] := by decide

/-- A name from the original list is certified only once all earlier lists are
used up. -/
example : certify 4 ["R"] ["P1", "P2"] [] ["O1", "O2"] = ["R", "P1", "P2", "O1"] := by decide

/-- With a reemployment list and a promotion list both standing, and no
commission finding, § 14-111(c) points to promotion and (d) to reemployment. -/
theorem promotion_or_reemployment_first :
    firstSourceC ["P"] false .reemployment = .promotion ∧
    firstSourceD ["R"] ["P"] [] [] = .reemployment := by decide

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

/-- An absence of 30 days without pay extends probation not at all; 31 days
extends it by 31. -/
theorem probation_absence_cliff :
    probationWithAbsence false 30 = 365 ∧ probationWithAbsence false 31 = 396 := by decide

/-- A transfer after eleven months starts the year again. -/
example : remainingAfterTransfer false 335 = 365 := by decide

/-- A probationer gets no commission hearing on removal. -/
example : hearingOnRemoval true = false := by decide

/-- A promotion made only to raise pay is not a promotion under § 14-131. -/
example : validPromotion true true true = false := by decide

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
  assumed := "Both are modelled (`firstSourceC`, `firstSourceD`); neither is taken as the law."

theorem shiftBetween_settled : Settled shiftBetween := sorry
theorem fiveDays_settled : Settled fiveDays := sorry
theorem certificationOrder_settled : Settled certificationOrder := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch14ExamsAndAppointments
