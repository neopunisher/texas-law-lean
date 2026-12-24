import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 14 (part 1): civil service — Article I and Rules 1–3

Written from the printed code (Supplement No. 92; Chapter 14 as amended in its
entirety by Ord. No. 2015-1300), in three passes:

1. **Types** – commission positions and years, workers' hours, grievances and
   their calendar-day deadlines.
2. **The text, clause by clause** – the staggered three-year commission terms
   (§ 14-1), the director's age (§ 14-2), the applicant's minimum age (§ 14-5),
   15-work-day suspensions (§ 14-7), transfers (§ 14-8), the offenses of
   §§ 14-9, 14-11, 14-14, 14-17 and their penalty (§ 14-16, § 1-6), the 401(a)
   plan diversion (§ 14-18), full- and part-time (§ 14-27), task-system
   workweeks (§ 14-28), reinstatement orders (§ 14-37(g), (h)), quorum and vote
   (§§ 14-47, 14-48), and the grievance procedure (§§ 14-50 to 14-55.7).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The 401(a) diversion is a cliff.** § 14-18 applies only when the
  termination benefit is "exceeding $5,000.00", and then diverts to the plan the
  lesser of the whole benefit and the federal contribution limit. A departing
  employee owed $5,000 receives $5,000 in cash; one owed $5,000.01 receives
  none (`plan_diversion_cliff`), so more benefit means less cash
  (`cash_not_monotone`).
* **The grievance clock has no end at step IV.** Every step from filing to
  the request for commission review has a deadline, together 235 calendar
  days of stated maxima besides time for service (`stated_maxima_total`), but
  § 14-55(5)f. sets none for the commission's own order.
* **When the 30 days to grieve start.** § 14-52 runs them from "the
  occurrence ... or the date on which the grievant knew or should have known".
  Read as a discovery rule (the later of the two), a grievant who learns late
  still has 30 days; read as whichever comes first, the discovery date never
  helps, since one cannot know of an act before it occurs
  (`discovery_reading_matters`). The discovery reading is the natural one (the
  second alternative would otherwise be idle), so this is a minor ambiguity.
* **Whether a grievability referral extends the 30 days.** § 14-54(2) suspends
  "all subsequent time frames in the grievance step process"; § 14-52 calls its
  own period "mandatory and jurisdictional". Read here as not reaching the
  filing period (`filingDeadline`); the other reading is
  `filingDeadlineIfSuspended` (`referral_reading_matters`).
* **Whether false marking must be willful to be forbidden.** § 14-11 opens
  "willfully or corruptly" but gives marking its own "corruptly or falsely"; the
  parallel § 14-104 says "willfully and falsely mark". Read here as forbidding a
  false mark without more (`examOffense`); the other reading is
  `examOffenseMarkingGated` (`marking_reading_matters`). The § 14-16(a) penalty
  needs willfulness either way (`marking_readings_agree_when_willful`).

Things that look like problems and are not:

* § 14-48's "majority vote in the meeting assembled" and § 14-47's quorum of
  two: whether "majority" counts members present or all three, an action needs
  two votes (`two_votes_either_way`).
* § 14-52's "30 calendar days (including weekends and official city
  holidays)" displaces § 1-2's roll-forward rule, which yields to what "is
  otherwise provided" (`grievance_deadline_does_not_roll`).
* The step III hearing must be noticed at least ten days ahead and held within
  60 days of the request; both can be met for any hearing day from the tenth
  to the sixtieth after the request (`step3_notice_fits`).

Not modelled: the commission's and director's powers and duties stated without
a number or a condition (§§ 14-3, 14-4, 14-6, 14-12, 14-13, 14-15, 14-33 to
14-38 except 14-37(g)–(h), 14-45, 14-46, 14-49, 14-53, 14-55.4 to 14-55.6);
the step III and IV hearing procedure beyond its deadlines; whether conduct is
"willful", "corrupt", "retaliatory" or "for the good of the service", each a
Bool input. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch14CivilServiceGeneral

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Chapter 143 of the Local Government Code (fire fighter and police civil
service), which §§ 14-1(c), 14-17 and 14-18 carve out, and the state authority
for enforcing ordinances by fine. -/
def cites : List (Code × String) := [(.LG, "143.006"), (.LG, "143.002"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["14-1", "14-2", "14-5", "14-7", "14-8", "14-9", "14-10", "14-11", "14-14", "14-16",
   "14-17", "14-18", "14-27", "14-28", "14-37", "14-47", "14-48", "14-50", "14-51",
   "14-52", "14-54", "14-55", "14-55.1", "14-55.2", "14-55.3", "14-55.7"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. § 14-1: the commission -/

/-- § 14-1(a): "three civil service commission positions ... Position One,
Position Two, and Position Three." -/
inductive Position where
  | one | two | three
  deriving DecidableEq, Repr

/-- § 14-1(a)(2): "The initial term of Position One shall expire on June 14,
1986; ... Position Two ... June 14, 1985; ... Position Three ... June 14, 1984."
-/
def initialExpiry : Position → Nat
  | .one => 1986 | .two => 1985 | .three => 1984

/-- § 14-1(a)(3): "the term of office for each position ... shall be three
years, to commence on June 15 and to expire on June 14." A term of `p` expires
on 14 June of year `y`. -/
def expiresIn (p : Position) (y : Nat) : Bool :=
  initialExpiry p ≤ y && (y - initialExpiry p) % 3 == 0

/-- § 14-1(a)(4): an appointee who does not "qualify within ten days after
appointment" leaves a vacancy, filled "for the unexpired term". -/
def qualifyDays : Nat := 10

/-- § 14-1(b): the organizational meeting falls "No sooner than June 15, and no
later than June 30"; a day of June. -/
def organizationalDayOk (juneDay : Nat) : Bool := 15 ≤ juneDay && juneDay ≤ 30

/-! ## 2. Article I: people, ages, suspensions, offenses -/

/-- § 14-2(a): the director "shall be over 21 years of age". **A choice:** "over
21" means at least 21 years and a day; on whole years, 22 or more is safe and
21 is read as over only after the birthday. Here: age in whole years `> 21`, or
21 and past the birthday. -/
def directorAgeOk (years : Nat) (pastBirthday : Bool) : Bool :=
  21 < years || (years == 21 && pastBirthday)

/-- § 14-5(a): "the minimum age of applicants for original employment in such
classified civil service shall be 18 years"; (b) the application must be filed
"prior to the date of examination". -/
def mayTakeExam (age : Nat) (authorizedToWork : Bool) (filedDay examDay : Nat) : Bool :=
  18 ≤ age && authorizedToWork && decide (filedDay < examDay)

/-- § 14-7: a department director may suspend "for reasonable periods not
exceeding 15 work days". -/
def suspensionOk (workDays : Nat) (reasonable : Bool) : Bool := workDays ≤ 15 && reasonable

/-- § 14-8: a transfer between departments "for the good of the service,
provided such transfer is satisfactory to the director of the department to
which the employee is transferred and to the director of the department from
which he is transferred." -/
def transferOk (goodOfService toDirectorOk fromDirectorOk : Bool) : Bool :=
  goodOfService && toDirectorOk && fromDirectorOk

/-- § 14-10: competition may be suspended for a vacancy needing "peculiar and
exceptional qualifications of a scientific, professional or educational
character", on "satisfactory evidence that ... competition ... is
impracticable", for "some designated person"; "no such suspension shall be
general". -/
def competitionSuspendable (exceptional impracticable designatedPerson general : Bool) : Bool :=
  exceptional && impracticable && designatedPerson && !general

/-- § 14-9: "an offense for any such officer or employee to willfully fail or
refuse so to aid and assist, or to willfully hinder, obstruct or delay the
civil service commission". "Such officer or employee" is one of the city's. -/
def failsToAssist (cityOfficerOrEmployee willfulRefusal willfulObstruction : Bool) : Bool :=
  cityOfficerOrEmployee && (willfulRefusal || willfulObstruction)

/-- § 14-11: what no person, officer or employee may do, or "aid in so doing". -/
structure ExamConduct where
  /-- "willfully or corruptly" -/
  willfulOrCorrupt : Bool
  /-- "defeat, deceive or obstruct any person in respect to his right of
  examination" -/
  obstructsRight : Bool
  /-- "corruptly or falsely mark, grade, estimate or report upon the examination
  or proper standing of any person examined": its own two words, not
  "willfully or corruptly" -/
  corruptOrFalseGrading : Bool
  /-- "any false representation concerning the same or concerning the person
  examined" -/
  falseRepresentation : Bool
  /-- furnishes "any special or secret information" -/
  secretInformation : Bool
  /-- "for the purpose of either improving or injuring the prospects or chances"
  of a person examined -/
  toImproveOrInjureProspects : Bool
  deriving DecidableEq, Repr

/-- § 14-11. "willfully or corruptly" governs obstruction, representation and
information; only the information clause has the purpose.

**A choice:** the marking clause has its own "corruptly or falsely", and the
opening "willfully or corruptly" is not carried into it (carried over, its
"corruptly" would add nothing). -/
def examOffense (c : ExamConduct) : Bool :=
  (c.willfulOrCorrupt && c.obstructsRight) ||
  c.corruptOrFalseGrading ||
  (c.willfulOrCorrupt && c.falseRepresentation) ||
  (c.willfulOrCorrupt && c.secretInformation && c.toImproveOrInjureProspects)

/-- The other reading: the opening "willfully or corruptly" governs the marking
clause too. -/
def examOffenseMarkingGated (c : ExamConduct) : Bool :=
  examOffense { c with corruptOrFalseGrading := c.willfulOrCorrupt && c.corruptOrFalseGrading }

/-- § 14-14(b): "No officer or agent of the city shall willfully pay ... any
salary or wages ... unless such person is occupying an office or place of
employment according to the provisions of the Charter and ordinances ... and
is entitled to payment therefor". -/
def improperPayment (cityOfficerOrAgent willful occupiesProperly entitled : Bool) : Bool :=
  cityOfficerOrAgent && willful && !(occupiesProperly && entitled)

/-- § 14-16(a): "a willful failure, refusal or neglect to perform such duty, or
the willful doing of any act prohibited, shall constitute an offense": what
this chapter forbids is punishable under it only if done willfully. -/
def punishableUnder14_16 (prohibited willful : Bool) : Bool := prohibited && willful

/- § 14-16(a): the offender "shall be punished as provided by section 1-6": "a
fine of not exceeding $500.00", "Each day any violation ... shall continue shall
constitute a separate offense". Highest total over `days` days: Common's
`generalMaxFine`. -/

/-- § 14-16(b): on conviction the office "shall, by force of such conviction,
be rendered vacant", and the person is "incapable of holding any appointive
office". -/
def eligibleForOffice (convictedUnder14_16 : Bool) : Bool := !convictedUnder14_16

/-- § 14-17(a): "A city employee commits an offense if the city employee pays or
offers to pay anything of value to another city employee with the intent to
hasten the retirement or resignation of the other city employee in order to
gain a promotion ... or an opportunity therefor." -/
def paysToHasten (actorCityEmployee otherCityEmployee paysOrOffers intentToHasten
    forPromotion : Bool) : Bool :=
  actorCityEmployee && otherCityEmployee && paysOrOffers && intentToHasten && forPromotion

/-- § 14-17(b): "solicits or accepts anything of value from another city employee
upon the representation that such payment will hasten the retirement or
resignation of the city employee making the solicitation or accepting the
payment in order to gain a promotion ... for the city employee solicited or
making the payment". No intent to retire is required. -/
def solicitsToHasten (actorCityEmployee otherCityEmployee solicitsOrAccepts
    representedWillHasten forPromotion : Bool) : Bool :=
  actorCityEmployee && otherCityEmployee && solicitsOrAccepts && representedWillHasten &&
  forPromotion

/-- § 14-17(d): "punished by a fine of exactly $500.00". In cents. -/
def hastenRetirementFine : Cents := dollars 500

/-! ### § 14-18: the 401(a) plan -/

/-- § 14-18(a): applies to an employee, "other than a police officer or fire
fighter classified under Chapter 143", entitled on termination "to a combined
gross benefit amount exceeding $5,000.00" for unused vacation and sick leave,
but not "if the termination results from the death of an active city
employee". Amounts in cents. -/
def planApplies (benefit : Cents) (ch143 death : Bool) : Bool :=
  decide (5_000_00 < benefit) && !ch143 && !death

/-- § 14-18(c): the employee forfeits cash for "the lesser of: (1) the combined
gross termination benefit amount, or (2) the amount of any applicable
contribution limit", which goes to the plan. -/
def toPlan (benefit limit : Cents) (ch143 death : Bool) : Cents :=
  if planApplies benefit ch143 death then min benefit limit else 0

/-- What is left to pay in cash. -/
def cashPaid (benefit limit : Cents) (ch143 death : Bool) : Cents :=
  benefit - toPlan benefit limit ch143 death

/-! ## 3. Rule 1: definitions and task-system employees -/

/-- § 14-27 "Full-time ... employees who are scheduled to work 80 hours per pay
period throughout the year"; "Part-time ... less than 80 hours per pay
period". § 14-28(c): "Task system employees shall be considered to be full-time
employees", though their weeks vary. -/
def fullTime (scheduledHours : Nat) (throughoutYear : Bool) (taskSystem : Bool := false) : Bool :=
  taskSystem || (scheduledHours == 80 && throughoutYear)

def partTime (scheduledHours : Nat) (taskSystem : Bool := false) : Bool :=
  !taskSystem && scheduledHours < 80

/-- § 14-27 "Probationary employee. An employee who has not completed his first
year of employment after original appointment or reappointment", in months. -/
def probationary (monthsSinceAppointment : Nat) : Bool := monthsSinceAppointment < 12

/-- § 14-27 "Promotional probationary employee. An employee who has completed his
probationary period after original appointment or reappointment ..., but has
not completed the necessary six months in a position to which he has been
promoted." The probationary period is the first year (`probationary`);
`monthsSinceAppointment` is the time that counts toward it (§ 14-124 leaves some
out: Ch14ExamsAndAppointments). -/
def promotionalProbationary (monthsSinceAppointment monthsSincePromotion : Nat) : Bool :=
  !probationary monthsSinceAppointment && monthsSincePromotion < 6

/-- § 14-28(a)(2), (d): task-system work requires "the actual performance of an
average of 40 hours of work per week" "on an annually adjusted basis". § 14-28(e):
"Notwithstanding" those, the commission may by order find "that an average of a
lesser number of hours of productive effort is equivalent". Total hours over
`weeks` weeks; `orderedHours`: the lesser number such an order found, if one; a
figure of 40 or more is not a "lesser number" and is ignored. -/
def taskAverageOk (totalHours weeks : Nat) (orderedHours : Option Nat := none) : Bool :=
  totalHours == (orderedHours.filter (· < 40)).getD 40 * weeks

/-- § 14-28(e): for an equivalent workweek the commission sets "minimum time in
attendance work hour requirements, which shall in no event be less than 32
hours per week". -/
def equivalentMinimumOk (minimumHours : Nat) : Bool := 32 ≤ minimumHours

/-- § 14-28(d): the annual report of hours is due "by the thirty-first day of
January of the next year". Day of the next year (1 = 1 January). -/
def taskReportTimely (dayOfNextYear : Nat) : Bool := dayOfNextYear ≤ 31

/-! ## 4. Rules 2–3: the commission's orders, quorum and vote -/

/-- § 14-37(g): the actions against "any employee". -/
inductive AdverseAction where
  | demotion
  | indefiniteSuspension
  /-- "reduced in rank or compensation" -/
  | reduction
  | suspension
  | transfer
  deriving DecidableEq, Repr

/-- § 14-37(h) names only demotion, indefinite suspension and reduction in rank
or compensation: not a suspension for a term, and not a transfer. -/
def AdverseAction.withinH : AdverseAction → Bool
  | .demotion | .indefiniteSuspension | .reduction => true
  | .suspension | .transfer => false

/-- § 14-37(g): "The commission shall order reinstatement without loss of pay
for any employee who has been demoted, indefinitely suspended, reduced in rank
or compensation, suspended or transferred for religious, racial or political
reasons"; (h) the same for a classified employee whose demotion, indefinite
suspension or reduction "was not affected in a manner consistent with these
rules", found after a hearing. -/
def mustReinstate (action : AdverseAction)
    (forbiddenReason classified foundInconsistentAfterHearing : Bool) : Bool :=
  forbiddenReason || (classified && action.withinH && foundInconsistentAfterHearing)

/-- The commission has three members (§ 14-1(a)); alternates sit in their place
(§ 14-1(c)). -/
def members : Nat := 3

/-- § 14-47: "Two members of the commission shall constitute a quorum". -/
def quorum (present : Nat) : Bool := 2 ≤ present

/-- § 14-48: "by authority of majority vote in the meeting assembled", read as a
majority of those present. -/
def carriesOfPresent (present ayes : Nat) : Bool := quorum present && present < 2 * ayes

/-- The same, read as a majority of the three members. -/
def carriesOfMembers (present ayes : Nat) : Bool := quorum present && members < 2 * ayes

/-! ## 5. The grievance procedure: §§ 14-50 to 14-55.7

Days are calendar days: § 14-52 counts "30 calendar days (including weekends
and official city holidays)", and every later step says "calendar days". -/

/-- § 14-50: the grievable issues. -/
inductive Issue where
  /-- (1) "Nonselection for a promotion to a referred position" -/
  | nonselection
  /-- (2) "Hazardous working conditions not intrinsic to the job" -/
  | hazard
  /-- (3) an overall rating "of less than acceptable or effective" -/
  | lowRating
  /-- (4) "Failure to receive a performance rating if delayed more than six
  months"; the day the rating was due and the day of the grievance -/
  | noRating (due asked : Day)
  /-- (5) unpaid overtime or compensatory time, "if eligible, appropriate, and worked" -/
  | unpaidOvertime (eligibleAndWorked : Bool)
  /-- (6) "Written reprimand" -/
  | reprimand
  /-- § 14-55.7(4): a complaint alleging discrimination or whistleblower
  retaliation, "not grievable" -/
  | discrimination
  /-- anything else (§ 14-55.7(1)–(3): employee concerns programs, classification
  challenges) -/
  | other
  deriving DecidableEq, Repr

/-- § 14-50, § 14-55.7. § 1-2: calendar months, so a rating is delayed more than
six months once the day six months after it was due has passed. -/
def grievable : Issue → Bool
  | .nonselection | .hazard | .lowRating | .reprimand => true
  | .noRating due asked => plusMonths due 6 < asked
  | .unpaidOvertime e => e
  | .discrimination | .other => false

/-- § 14-51(1): "at least four calendar days notice of any step meeting unless
a shorter period is mutually agreed upon". -/
def stepNoticeOk (daysNotice : Nat) (agreedShorter : Bool) : Bool := 4 ≤ daysNotice || agreedShorter

/-- § 14-51(13): subpoenas "limited to a maximum of five fact witnesses per
grievance", step III only. -/
def subpoenasOk (step witnesses : Nat) : Bool := step == 3 && witnesses ≤ 5

/-- § 14-51(14): the grievance "shall become moot" if the grievant resigns or
is indefinitely suspended while it is pending. -/
def moot (resigned indefinitelySuspended : Bool) : Bool := resigned || indefinitelySuspended

/-- § 14-52: within 30 calendar days "after the occurrence of the action or
inaction or the date on which the grievant knew or should have known".
**A choice:** the later of the two (a discovery rule).

**A choice:** a grievability referral adds nothing. § 14-54(2) suspends "all
subsequent time frames in the grievance step process"; the referral is of "the
grievance", and § 14-52 says of its own period that it "shall be mandatory and
jurisdictional". -/
def filingDeadline (occurred knew : Nat) : Nat := max occurred knew + 30

/-- The other reading: from the earlier of the two. -/
def filingDeadlineEarlier (occurred knew : Nat) : Nat := min occurred knew + 30

/-- The other reading of § 14-54(2): a request for a grievability determination
made before filing suspends the filing period too, for `suspended` days. -/
def filingDeadlineIfSuspended (occurred knew suspended : Nat) : Nat :=
  filingDeadline occurred knew + suspended

/-- § 14-55.1(b)(3): before accepting, the coordinator checks the grievance is
"Grievable", "Complete", "Timely filed", and "Executed by a civil service
protected employee". -/
def coordinatorAccepts (i : Issue) (complete : Bool) (received deadline : Nat)
    (protectedEmployee : Bool) : Bool :=
  grievable i && complete && decide (received ≤ deadline) && protectedEmployee

/-- § 14-55: each stated limit, in calendar days, in order. -/
structure StepLimits where
  /-- § 14-52: file "within 30 calendar days" -/
  file : Nat := 30
  /-- (1)a.: step I meeting "concluded no later than 30 calendar days after" receipt -/
  step1Meeting : Nat := 30
  /-- (1)b.: written response "not later than ten calendar days after" the meeting -/
  step1Response : Nat := 10
  /-- (2)a.[2]: with no response, "an additional ten calendar days" to schedule step II -/
  step1Default : Nat := 10
  /-- (2)a.[3]: the step II form "no later than the tenth calendar day after" service -/
  step2Form : Nat := 10
  /-- (2)b.[2]: step II meeting "no later than 45 calendar days after" the form -/
  step2Meeting : Nat := 45
  /-- (2)c.: written response "Within ten calendar days after" the meeting -/
  step2Response : Nat := 10
  /-- (2)c.[2]: with no response, "an additional ten calendar days" to refer -/
  step2Default : Nat := 10
  /-- (4)a.: step III request "on or before the tenth calendar day following service" -/
  step3Request : Nat := 10
  /-- (4)b.: hearing concluded "within 60 calendar days after" the request -/
  step3Hearing : Nat := 60
  /-- (4)i.: determination "within 15 calendar days after the date the hearing concludes" -/
  determination : Nat := 15
  /-- (4)j.: served "on or before the fifth calendar day following receipt by the director" -/
  determinationServed : Nat := 5
  /-- (5)a.: step IV request "on or before the tenth calendar day following service" -/
  step4Request : Nat := 10
  deriving Repr

def limits : StepLimits := {}

/-- § 14-55(4)a.: notice of the step III hearing "at least ten calendar days
before the hearing". -/
def step3NoticeDays : Nat := 10

/-- § 14-55(5)c.: the opposing party's response "at least seven calendar days
before the scheduled commission review". -/
def step4ResponseDays : Nat := 7

/-- The longest path through the steps by the stated limits, from the
triggering event to the last day to ask for commission review, leaving out
time for service: each response given on its last day and each step taken on
its last day. -/
def statedMaxima (l : StepLimits) : Nat :=
  l.file + l.step1Meeting + l.step1Response + l.step2Form + l.step2Meeting +
  l.step2Response + l.step3Request + l.step3Hearing + l.determination +
  l.determinationServed + l.step4Request

/-- § 14-55.2: examiners are appointed "for a term of one year", are not city
employees, and are removed "by a majority vote of the commission". -/
def examinerOk (termYears : Nat) (cityEmployee : Bool) : Bool := termYears == 1 && !cityEmployee

/-- § 14-55.3: who did what to whom. One person may fill several of these. -/
structure Retaliation where
  actorIsSupervisor : Bool
  actorIsGrievant : Bool
  targetIsGrievant : Bool
  /-- "a supervisor or another employee" -/
  targetIsEmployee : Bool
  retaliatoryAct : Bool
  /-- for the grievance participation the clause names -/
  forGrievanceParticipation : Bool
  deriving DecidableEq, Repr

/-- § 14-55.3: "a violation ... for any supervisor to take any retaliatory
action against any grievant for utilizing or participating in any of the
grievance procedures", and "for a grievant to retaliate against a supervisor or
another employee for participating in a grievance". -/
def retaliation (r : Retaliation) : Bool :=
  r.retaliatoryAct && r.forGrievanceParticipation &&
  ((r.actorIsSupervisor && r.targetIsGrievant) || (r.actorIsGrievant && r.targetIsEmployee))

/-! ### § 14-55.7: classification challenges, discrimination, appeals to court -/

/-- § 14-55.7(3)b., c.: the department director has "ten calendar days" to act
on a classification challenge; otherwise the coordinator forwards it for a job
audit. -/
def classificationActionDays : Nat := 10

/-- § 14-55.7(3)e.: the department director's response to the director's
determination "within ten calendar days of receipt". -/
def classificationResponseDays : Nat := 10

/-- § 14-55.7(3)f.: the employee's request for commission review "within ten
calendar days after the employee's receipt"; "At least ten calendar days'
notice" of the review; the director's determination to the commission "at least
five calendar days before". -/
def reviewRequestDays : Nat := 10
def reviewNoticeDays : Nat := 10
def determinationToCommissionDays : Nat := 5

/-- § 14-55.7(4): the "discrimination factors" include "age 40 years and over".
-/
def ageProtected (age : Nat) : Bool := 40 ≤ age

/-- § 14-55.7(5): the city may seek a declaratory judgment; "The appeal must be
filed within thirty days after the date of the commission's order". -/
def cityAppealTimely (orderDay filedDay : Nat) : Bool := decide (filedDay ≤ orderDay + 30)

/-! ## 6. Statements and proofs -/

/-! ### The commission -/

/-- The initial terms ran three, two and one years from 15 June 1983. -/
theorem initial_terms_staggered :
    initialExpiry .one - 1983 = 3 ∧ initialExpiry .two - 1983 = 2 ∧ initialExpiry .three - 1983 = 1 := by
  decide

/-- From 1986 on, exactly one position's term expires each year. -/
theorem one_expiry_per_year (y : Nat) (h : 1986 ≤ y) :
    (expiresIn .one y && !expiresIn .two y && !expiresIn .three y) ||
    (!expiresIn .one y && expiresIn .two y && !expiresIn .three y) ||
    (!expiresIn .one y && !expiresIn .two y && expiresIn .three y) := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le h
  have e1 : 1986 + k - 1986 = k := by omega
  have e2 : 1986 + k - 1985 = k + 1 := by
    rw [show 1986 + k = (k + 1) + 1985 by omega, Nat.add_sub_cancel]
  have e3 : 1986 + k - 1984 = k + 2 := by
    rw [show 1986 + k = (k + 2) + 1984 by omega, Nat.add_sub_cancel]
  have l1 : 1986 ≤ 1986 + k := by omega
  have l2 : 1985 ≤ 1986 + k := by omega
  have l3 : 1984 ≤ 1986 + k := by omega
  simp only [expiresIn, initialExpiry, e1, e2, e3, l1, l2, l3, decide_true, Bool.true_and]
  have : k % 3 = 0 ∨ k % 3 = 1 ∨ k % 3 = 2 := by omega
  rcases this with h | h | h <;> simp [Nat.add_mod, h]

/-- In 2026, Position Three's term expires (1984 + 3·14). -/
example : expiresIn .three 2026 = true ∧ expiresIn .one 2026 = false ∧
    expiresIn .two 2026 = false := by decide

/-- The organizational meeting window is 16 days of June. -/
example : ((List.range 31).filter organizationalDayOk).length = 16 := by decide

/-! ### Ages, suspensions -/

/-- An 18-year-old may apply for original employment, a 17-year-old may not;
the application must come before the examination day. -/
example : mayTakeExam 18 true 5 6 = true ∧ mayTakeExam 17 true 5 6 = false ∧
    mayTakeExam 30 true 6 6 = false := by decide

/-- On the 21st birthday a person is not yet "over 21"; the day after, he is. -/
example : directorAgeOk 21 false = false ∧ directorAgeOk 21 true = true := by decide

/-- A three-week suspension (15 work days) is the most § 14-7 allows. -/
example : suspensionOk 15 true = true ∧ suspensionOk 16 true = false := by decide

/-! ### Offenses and penalties -/

/-- The § 14-17 fine is fixed at the § 1-6 maximum: no lower fine is open to the
court. -/
theorem retirement_fine_is_general_max : hastenRetirementFine = generalMaxFine 1 := by decide

/-- A week of willful refusal to assist the commission: up to $3,500. -/
example : generalMaxFine 7 = 3_500_00 := by decide

/-- Grading an examination falsely is, on the reading taken, forbidden by
§ 14-11 without more, but § 14-16(a) punishes it only if done willfully. -/
example : examOffense ⟨false, false, true, false, false, false⟩ = true ∧
    punishableUnder14_16 (examOffense ⟨false, false, true, false, false, false⟩) false = false := by
  decide

/-- A false mark made neither willfully nor corruptly is forbidden on one
reading of § 14-11 and not on the other. -/
theorem marking_reading_matters :
    examOffense ⟨false, false, true, false, false, false⟩ = true ∧
    examOffenseMarkingGated ⟨false, false, true, false, false, false⟩ = false := by decide

/-- For conduct done willfully or corruptly the two readings agree. -/
theorem marking_readings_agree_when_willful (c : ExamConduct) (h : c.willfulOrCorrupt = true) :
    examOffense c = examOffenseMarkingGated c := by
  simp [examOffense, examOffenseMarkingGated, h]

/-- Secret information furnished willfully, but with no purpose of helping or
hurting anyone's chances, is not within § 14-11; with that purpose it is. -/
example : examOffense ⟨true, false, false, false, true, false⟩ = false ∧
    examOffense ⟨true, false, false, false, true, true⟩ = true := by decide

/-- § 14-9 and § 14-14(b) reach only the city's own people. -/
example : failsToAssist false false true = false ∧ failsToAssist true false true = true ∧
    improperPayment false true false false = false ∧
    improperPayment true true false false = true := by decide

/-- Taking money on the representation that it will hasten one's own retirement
is an offense under (b) with no intent to retire; (a) needs a city employee on
both sides. -/
example : solicitsToHasten true true true true true = true ∧
    paysToHasten false true true true true = false ∧
    paysToHasten true true true true true = true := by decide

/-! ### § 14-18 -/

/-- With a contribution limit of $23,000: owed $5,000, all of it in cash; owed
$5,000.01, none of it in cash. -/
theorem plan_diversion_cliff :
    cashPaid 5_000_00 23_000_00 false false = 5_000_00 ∧
    cashPaid 5_000_01 23_000_00 false false = 0 := by decide

/-- More benefit can mean less cash. -/
theorem cash_not_monotone :
    ∃ a b : Cents, a < b ∧ cashPaid b 23_000_00 false false < cashPaid a 23_000_00 false false :=
  ⟨5_000_00, 5_000_01, by decide, by decide⟩

/-- Above the limit, cash is the excess over it. -/
theorem cash_above_limit (b limit : Cents) (h1 : 5_000_00 < b) (h2 : limit ≤ b) :
    cashPaid b limit false false = b - limit := by
  simp [cashPaid, toPlan, planApplies, h1, Nat.min_eq_right h2]

/-- A police officer under Chapter 143, or an employee who dies in service, is
paid all in cash. -/
example : cashPaid 50_000_00 23_000_00 true false = 50_000_00 ∧
    cashPaid 50_000_00 23_000_00 false true = 50_000_00 := by decide

/-! ### Rule 1 -/

/-- Full-time and part-time do not overlap; above 80 hours is neither (an
overtime-scheduled employee is left out of both definitions), and so is one
scheduled for 80 hours only part of the year, unless on the task system. -/
theorem full_part_disjoint (h : Nat) (y t : Bool) :
    ¬ (fullTime h y t = true ∧ partTime h t = true) := by
  cases t <;> simp [fullTime, partTime]
  omega

example : fullTime 84 true = false ∧ partTime 84 = false := by decide
example : fullTime 80 true = true ∧ fullTime 80 false = false ∧ partTime 80 = false := by decide
/-- A task-system employee in a 64-hour pay period is full-time (§ 14-28(c)). -/
example : fullTime 64 false true = true ∧ partTime 64 true = false := by decide

/-- No one is both a probationary and a promotional probationary employee. -/
theorem probation_kinds_disjoint (a p : Nat) :
    ¬ (probationary a = true ∧ promotionalProbationary a p = true) := by
  simp +contextual [promotionalProbationary]

/-- Appointed 8 months ago and promoted 2 months ago: probationary only. -/
example : probationary 8 = true ∧ promotionalProbationary 8 2 = false ∧
    promotionalProbationary 12 2 = true := by decide

/-- A task-system year of 52 weeks needs 2,080 hours; an equivalent workweek
needs at least 32 hours of attendance. -/
example : taskAverageOk 2080 52 = true ∧ equivalentMinimumOk 31 = false := by decide

/-- With an order finding 36 hours equivalent, 1,872 hours over 52 weeks does. -/
example : taskAverageOk 1872 52 = false ∧ taskAverageOk 1872 52 (some 36) = true := by decide

/-! ### Quorum and vote -/

/-- With a quorum present, both readings of "majority" need two votes. -/
theorem two_votes_either_way (present ayes : Nat) (hp : present ≤ 3) :
    carriesOfPresent present ayes = carriesOfMembers present ayes := by
  simp only [carriesOfPresent, carriesOfMembers, quorum, members]
  by_cases hq : 2 ≤ present
  · have h' : (present < 2 * ayes) ↔ (3 < 2 * ayes) := by omega
    by_cases h3 : 3 < 2 * ayes
    · simp [hq, h3, h'.mpr h3]
    · simp [hq, h3, mt h'.mp h3]
  · simp [hq]

/-- One member alone can do nothing. -/
example : carriesOfPresent 1 1 = false := by decide

/-! ### Grievances -/

/-- A rating due 31 August 2027 is not yet six months and more late on
29 February 2028; it is the next day. -/
example : grievable (.noRating (date 2027 8 31) (date 2028 2 29)) = false ∧
    grievable (.noRating (date 2027 8 31) (date 2028 3 1)) = true := by decide

/-- Discrimination complaints are never grievable. -/
example : grievable .discrimination = false := by decide

/-- The 30 days run on weekends and holidays: an event on day 0 must be grieved
by day 30, whatever day of the week that is. -/
theorem grievance_deadline_does_not_roll (d : Nat) : filingDeadline d d = d + 30 := by
  simp [filingDeadline]

/-- With a grievability request pending for 20 days, a grievance received on day
45 is late on the reading taken and timely on the suspension reading. -/
theorem referral_reading_matters :
    coordinatorAccepts .reprimand true 45 (filingDeadline 0 0) true = false ∧
    coordinatorAccepts .reprimand true 45 (filingDeadlineIfSuspended 0 0 20) true = true := by
  decide

/-- Discovered 40 days after the event: timely to day 70 on the discovery
reading, barred after day 30 on the earlier reading. -/
theorem discovery_reading_matters :
    filingDeadline 0 40 = 70 ∧ filingDeadlineEarlier 0 40 = 30 := by decide

/-- The discovery reading is never stricter. -/
theorem discovery_never_stricter (o k : Nat) : filingDeadlineEarlier o k ≤ filingDeadline o k := by
  simp only [filingDeadlineEarlier, filingDeadline]; omega

/-- The coordinator rejects a grievance received on day 31 for an event on day 0. -/
example : coordinatorAccepts .reprimand true 31 (filingDeadline 0 0) true = false := by decide

/-- The stated limits from the event to the last day to ask for step IV review:
235 calendar days, besides service; after that the commission has no deadline. -/
theorem stated_maxima_total : statedMaxima limits = 235 := by decide

/-- A step III hearing can be noticed ten days ahead and held within 60 days:
for any hearing day from 10 to 60 after the request there is a day, not before
the request, on which the notice can be served. -/
theorem step3_notice_fits (requestDay hearingDay : Nat)
    (hlo : requestDay + step3NoticeDays ≤ hearingDay)
    (hhi : hearingDay ≤ requestDay + limits.step3Hearing) :
    ∃ noticeDay, requestDay ≤ noticeDay ∧ noticeDay + step3NoticeDays ≤ hearingDay ∧
      hearingDay ≤ requestDay + limits.step3Hearing :=
  ⟨requestDay, Nat.le_refl _, hlo, hhi⟩

example : ∃ noticeDay, 0 ≤ noticeDay ∧ noticeDay + step3NoticeDays ≤ 10 ∧
    10 ≤ 0 + limits.step3Hearing :=
  step3_notice_fits 0 10 (by decide) (by decide)

/-- Subpoenas: five witnesses at step III, none at step I or II. -/
example : subpoenasOk 3 5 = true ∧ subpoenasOk 3 6 = false ∧ subpoenasOk 2 1 = false := by decide

/-- Three days' notice of a step meeting needs the grievant's agreement. -/
example : stepNoticeOk 3 false = false ∧ stepNoticeOk 3 true = true := by decide

/-- Age 40 is protected, 39 is not. -/
example : ageProtected 40 = true ∧ ageProtected 39 = false := by decide

/-- A city appeal 31 days after the commission's order is late. -/
example : cityAppealTimely 100 130 = true ∧ cityAppealTimely 100 131 = false := by decide

/-- A demotion for political reasons must be reversed with pay, classified or not. -/
example : mustReinstate .demotion true false false = true := by decide

/-- A transfer or term suspension found inconsistent with the rules, with no
forbidden reason, is outside (h); a demotion is within it. -/
example : mustReinstate .transfer false true true = false ∧
    mustReinstate .suspension false true true = false ∧
    mustReinstate .demotion false true true = true := by decide

/-- A coworker who is neither supervisor nor grievant is outside § 14-55.3; a
supervisor acting against a grievant is within it. -/
example : retaliation ⟨false, false, true, true, true, true⟩ = false ∧
    retaliation ⟨true, false, true, true, true, true⟩ = true ∧
    retaliation ⟨false, true, false, true, true, true⟩ = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def grievanceClockStart : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 14-52: do the 30 days to grieve run from the occurrence or \
    from when the grievant knew or should have known of it, whichever is later?"
  assumed := "The later of the two (`filingDeadline`); the earlier is modelled as \
    `filingDeadlineEarlier`."

def referralSuspendsFiling : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 14-52, 14-54(2): does a request for a grievability \
    determination made before the grievance is received suspend the 30-day filing period?"
  assumed := "No: the suspension reaches 'subsequent time frames in the grievance step \
    process', and the filing period is 'mandatory and jurisdictional' (`filingDeadline`); \
    the other reading is `filingDeadlineIfSuspended`."

def markingNeedsWillfulness : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 14-11: does the opening 'willfully or corruptly' govern \
    'or corruptly or falsely mark, grade, estimate or report', so that a false mark made \
    neither willfully nor corruptly is not forbidden?"
  assumed := "No: the marking clause states its own 'corruptly or falsely' (`examOffense`); \
    the other reading is `examOffenseMarkingGated`. The § 14-16(a) penalty needs \
    willfulness either way."

def directorOver21 : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 14-2(a): is a director who has turned 21 'over 21 years of age'?"
  assumed := "Yes, from the day after the 21st birthday (`directorAgeOk`)."

theorem grievanceClockStart_settled : Settled grievanceClockStart := sorry
theorem referralSuspendsFiling_settled : Settled referralSuspendsFiling := sorry
theorem markingNeedsWillfulness_settled : Settled markingNeedsWillfulness := sorry
theorem directorOver21_settled : Settled directorOver21 := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch14CivilServiceGeneral
