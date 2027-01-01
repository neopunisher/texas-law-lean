import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 25, Articles III to V: parades, nationally competitively bid events, outdoor music events

Written from the printed code (Supplement No. 92; Chapter 25 as amended through
Ord. No. 2022-958 and Ord. No. 2026-0228), in three passes:

1. **Types** – a parade (day, route, times in minutes, counts), a national bid
   event (days and minutes), an outdoor music event (attendance, area, times).
2. **The text, clause by clause** – parades: what is revenue-generating
   (§ 25-101), the permit and the city's free intersections (§ 25-102), the
   downtown and outside-downtown route and time limits (§§ 25-103, 25-104),
   filing, daily caps and conflicting start times (§ 25-105), the application,
   completeness, denial, revocation and appeal (§§ 25-106 to 25-108, 25-110,
   25-111), insurance (§ 25-112), the final permit (§ 25-113), the exempt parade
   (§ 25-114), freeway ramps (§ 25-115); national bid events: the event, the
   period and the safety zones (§§ 25-151 to 25-154), temporary taxi fares,
   licenses and airport permits (§§ 25-155, 25-156, 25-156.1), the signage appeal
   (§ 25-157); outdoor music events: the definition and attendance load
   (§ 25-161), the permit and its deadline (§§ 25-162, 25-163), the exit table
   (§ 25-164), denial and the conditional permit (§ 25-165), revocation
   (§ 25-166), appeal (§ 25-167), emergency cost recovery (§ 25-168), and the
   offenses of conducting an event and of the emergency contact, including the
   response windows (§ 25-169(a), (b)).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The exit table skips 3,000.** § 25-164(e) has rows "2,000 to 2,999" and
  "Over 3,000"; an attendance load of exactly 3,000 is in no row
  (`exit_table_skips_3000`). Read as "3,000 and over", it would need 7 exits.
* **Three broken cross-references.** § 25-101 borrows "civilian traffic
  controllers" from § 25-51, which is the permit requirement; the term is
  defined in § 25-50. § 25-105(c)(2) issues "a final permit as provided in
  section 25-163", the outdoor music event permit; the parade final permit is
  § 25-113. § 25-166(e)(1) revokes "pursuant to section 25-167(a)", the appeal
  section; revocation is § 25-166(a) (`cross_references_broken`).
* **§ 25-166(a)(6) names one responsible party.** It reaches "a responsible
  party as defined in section 25-168(a)(3)"; § 25-168(a) has no numbered
  subdivisions except the three kinds of responsible party, of which (3) is
  "the property owner of the event location". But "Responsible party" is also
  the third term § 25-168(a) defines, so "(a)(3)" may mean the whole
  definition. Read literally, an organizer's unpaid emergency costs are no ground
  to revoke; read as the whole definition, they are (`unpaid_costs_two_readings`).
* **At twelve hours out, two duties.** § 25-169(b)(2) runs "Between 72 hours
  and 12 hours before the start" (respond within 4 hours) and (b)(3) "Between 12
  hours prior to the start of the event and the event's beginning" (meet
  officers on site within one hour). Read as including their ends, both apply
  at exactly twelve hours (`twelve_hours_two_duties`); read as excluding them,
  neither does.
* **"Whichever is less".** § 25-104(b)(1): the route "may not exceed one and
  one-half miles in length and may not include more than 25 intersections,
  whichever is less". Miles and intersections cannot be compared; read as two
  limits, both bind (`whichever_is_less_read_as_both`).
* **"12 vehicles or animals".** § 25-114(a)(1) exempts a parade of "not ...
  more than 12 vehicles or animals": twelve in all, or twelve of each. Ten cars
  and ten horses are exempt on one reading and not the other
  (`twelve_vehicles_or_animals_two_readings`).
Checked and found consistent: a conditional music permit without a final
permit lapses 14 days out (§ 25-165(c), `conditional_permit_cutoff`, a rule, not
a defect); weekday downtown parades fit only in windows of
at most three hours, the same as the weekend cap (`weekday_windows_at_most_three_hours`);
the weekday start times outside downtown (10 a.m., 2 p.m., 7 p.m.) are never
"conflicting" under the four-hour rule (`weekday_starts_never_conflict`); the
§ 25-155 fare is the lesser of the two amounts, discounted (`fare_is_min`);
the exit widths always meet the 0.2-inch rule up to 4,200 (`exits_meet_width_rule`).

Choices, each marked "**A choice:**" where made: times in minutes; a parade
"occurs" in a forbidden window if it shares more than its end minute with it;
"N days prior" counts the event day as day 0; business days are counted by the
caller; a listed performer's history (§ 25-165(a)(11)) ends the duty to approve
without requiring denial; the § 25-163(b)(2) closure bar applies however early
the application is filed.

Not modelled: the safety-zone boundaries (§ 25-151, metes and bounds; inputs
here), the listed highways and downtown street limits (§§ 25-103(4), (5),
25-104(b)(5); inputs), the content of event control plans beyond the exits
(§ 25-164(d)), regulations (§§ 25-116, 25-158). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch25ParadesMusicEvents

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 25-161 excludes property owned by religious organizations "as defined in
Section 11.20 of the Texas Tax Code"; § 25-163(c)(12) requires preparations to
meet "Chapter 341, Health and Safety Code". -/
def cites : List (Code × String) := [(.TX, "11.20"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["25-101", "25-102", "25-103", "25-104", "25-105", "25-106", "25-107", "25-108",
   "25-110", "25-111", "25-112", "25-113", "25-114", "25-115",
   "25-151", "25-152", "25-153", "25-154", "25-155", "25-156", "25-156.1", "25-157",
   "25-161", "25-162", "25-163", "25-164", "25-165", "25-166", "25-167", "25-168",
   "25-169"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- A parade. -/
structure Parade where
  /-- Saturday, Sunday, holiday or special event holiday (§§ 25-101, 25-103) -/
  weekendOrHoliday : Bool
  downtown : Bool
  /-- some of the route is downtown and some is not -/
  straddlesDowntown : Bool
  /-- start and end, minutes of the day -/
  start : Nat
  finish : Nat
  intersections : Nat
  /-- route length in feet (a mile is 5,280 feet) -/
  lengthFt : Nat
  persons : Nat
  vehicles : Nat
  animals : Nat
  floats : Nat
  /-- uses a listed highway (§ 25-104(b)(5)) other than to cross it -/
  usesListedHighway : Bool
  /-- uses a major thoroughfare or major collector street -/
  usesMajorStreet : Bool
  /-- on an esplanade, median or traffic island (§ 25-102(b)) -/
  onMedian : Bool
  /-- how many of `vehicles` have no motor (bicycles, hand carts) -/
  nonMotorized : Nat := 0
  deriving DecidableEq, Repr

def Parade.minutes (p : Parade) : Nat := p.finish - p.start

/-! ## 2. The text -/

/-! ### § 25-101: definitions -/

/-- § 25-101 "Revenue-generating parade means any parade for which a
participation fee is charged or for which any cash is accepted or collected as
sponsorship or in support of the proposed parade"; "Non-revenue-generating" is
the rest. -/
def revenueGenerating (feeCharged cashAccepted : Bool) : Bool := feeCharged || cashAccepted

/-- Where a term or permit is, and where the text points for it. Pairs of
(section the text cites, section where the thing is). -/
def crossRefs : List (String × String × String) :=
  [ ("25-101 'civilian traffic controllers'", "25-51", "25-50"),
    ("25-105(c)(2) 'final permit'", "25-163", "25-113"),
    ("25-166(e)(1) 'revoke the permit'", "25-167(a)", "25-166(a)") ]

/-- What the cited sections are about, from their headings. -/
def headingOf : String → String
  | "25-50" => "Definitions"
  | "25-51" => "Permit required"
  | "25-113" => "Final permit"
  | "25-163" => "Outdoor music event permit"
  | "25-166(a)" => "Revocation and suspension of permit"
  | "25-167(a)" => "Appeal of permit denial or revocation"
  | _ => ""

/-! ### § 25-102: permit, services, free intersections -/

/-- § 25-102(a), (b): a parade on the streets needs a permit (unless exempt
under § 25-114); a parade on "any esplanade, median, median strip, or traffic
island" is unlawful outright; "No permit shall be required for the use of the
sidewalks". -/
def paradeUnlawful (p : Parade) (onStreets hasPermit exempt : Bool) : Bool :=
  p.onMedian || (onStreets && !hasPermit && !exempt)

/-- § 25-102(d): "In no event shall the city provide security control services
or traffic control services for more than two parades on the same calendar day." -/
def citySupportedMax : Nat := 2

/-- § 25-102(f): city services are "(1) At no cost for the first 12
intersections" and "(2) For each intersection thereafter ... the per
intersection fee". In cents. -/
def intersectionCharge (perIntersectionFee : Cents) (n : Nat) : Cents :=
  (n - 12) * perIntersectionFee

/-! ### §§ 25-103, 25-104: routes and times -/

/-- § 25-103(2): on a weekday, "No permit shall be granted for a parade to occur
between the hours of 10:00 p.m. and 9:00 a.m., 11:00 a.m. and 1:00 p.m., and
4:00 p.m. and 7:00 p.m." So a weekday downtown parade must lie within
9–11 a.m., 1–4 p.m. or 7–10 p.m. **A choice:** a parade may begin or end on
a window's edge. Unlike `Common.inWindow` (one instant in one window), the
whole parade, start to finish, must fit in one of three fixed windows. -/
def weekdayDowntownWindowOk (s f : Nat) : Bool :=
  decide (hm 9 0 ≤ s ∧ f ≤ hm 11 0) || decide (hm 13 0 ≤ s ∧ f ≤ hm 16 0) ||
  decide (hm 19 0 ≤ s ∧ f ≤ hm 22 0)

/-- § 25-103: a downtown parade. Weekend or holiday: "no more than 25 street
intersections" and "completed in no more than three hours". Weekday: "no more
than 10 street intersections" and the time windows. Route limits (3)–(5) are an
input. § 25-104(a): "No permit shall be issued for a parade that includes streets
located both inside and outside the downtown area." -/
def downtownOk (p : Parade) (routeLimitsMet : Bool) : Bool :=
  !p.straddlesDowntown && routeLimitsMet && decide (p.start ≤ p.finish) &&
  (if p.weekendOrHoliday then decide (p.intersections ≤ 25 ∧ p.minutes ≤ 180)
   else decide (p.intersections ≤ 10) && weekdayDowntownWindowOk p.start p.finish)

/-- § 25-104(b)(3): on a weekday a parade "must be completed in no more than one
hour, and must begin at 10:00 a.m., 2:00 p.m., or 7:00 p.m." -/
def weekdayStartOk (s : Nat) : Bool := s == hm 10 0 || s == hm 14 0 || s == hm 19 0

/-- § 25-104: a parade outside downtown. (a) not both inside and outside
downtown; (b)(1) "may not exceed one and one-half miles in length and may not
include more than 25 intersections" (read as both limits); (2) at most three
hours; (3) the weekday rule; (5) no listed highway. -/
def outsideOk (p : Parade) : Bool :=
  !p.straddlesDowntown && decide (p.start ≤ p.finish) &&
  decide (p.lengthFt ≤ 7_920 ∧ p.intersections ≤ 25 ∧ p.minutes ≤ 180) &&
  (p.weekendOrHoliday || (weekdayStartOk p.start && decide (p.minutes ≤ 60))) &&
  !p.usesListedHighway

/-- § 25-104(b)(4): "If more than one parade is to be held on the same calendar
day and time, the parade routes and staging and disbanding areas of each parade
may not be within five miles of one another." Distance in feet; exactly five
miles apart is still within five miles. -/
def sameTimeSpacingOk (sameDayAndTime : Bool) (distanceFt : Nat) : Bool :=
  !sameDayAndTime || 5 * 5_280 < distanceFt

#guard !sameTimeSpacingOk true 26_400
#guard sameTimeSpacingOk true 26_401

/-! ### § 25-105: filing, daily caps, conflicts -/

/-- § 25-105(b), (h): no earlier than "the 365th day prior" (moved to the next
business day if that is a weekend or holiday: `earliestShift` days later); a
freeway ramp or state controlled-access highway closure "not less that 90 days
prior". -/
def paradeFilingTimely (daysBefore earliestShift : Nat) (closesRamp : Bool) : Bool :=
  daysBefore + earliestShift ≤ 365 && (!closesRamp || 90 ≤ daysBefore)

/-- § 25-105(i)(3): "parades are considered to be conflicting if their starting
times are less than four hours apart", unless the two directors waive it. -/
def conflicting (s1 s2 : Nat) : Bool := s1 + 240 > s2 && s2 + 240 > s1

/-- § 25-105(i): may one more permit issue on a day that already has the given
permitted parades (downtown?, start)? (1) one downtown parade a day; (2) four in
the city a day; (3) no conflicting start times unless waived. -/
def mayIssue (issued : List (Bool × Nat)) (downtown : Bool) (start : Nat) (waived : Bool) : Bool :=
  !(downtown && issued.any (·.1)) && decide (issued.length < 4) &&
  (waived || !(issued.any fun q => conflicting q.2 start))

/-- § 25-105(f): for a non-revenue-generating parade, on a sworn affidavit, "the
fee shall be reduced to that amount the special event organizer is able to pay". -/
def applicationFee (scheduleFee ableToPay : Cents) (nonRevenue affidavit : Bool) : Cents :=
  if nonRevenue && affidavit then min scheduleFee ableToPay else scheduleFee

/-- § 25-105(g): applications are delivered "between the hours of 8:00 a.m. and
5:00 p.m. on any day that is not a Saturday, Sunday, or holiday". -/
def deliveredInHours (businessDay : Bool) (minute : Nat) : Bool :=
  businessDay && decide (hm 8 0 ≤ minute ∧ minute ≤ hm 17 0)

/-! ### §§ 25-106 to 25-113: application, completeness, denial, revocation, insurance -/

/-- § 25-106(13): a modified route is due "not more than two calendar days after
receipt of notice". § 25-106(12): the declaration on security and traffic
services "shall be final". -/
def modifiedRouteDays : Nat := 2

/-- § 25-112(a): insurance is needed for "a parade to include any number of
animals, floats, or motorized vehicles". A vehicle with no motor (`nonMotorized`)
does not count, though it counts for § 25-114. **A choice:** "any number" means
one or more. -/
def insuranceNeeded (p : Parade) : Bool :=
  0 < p.animals + p.floats + (p.vehicles - p.nonMotorized)

/-- Fifty walkers and five bicycles need no insurance; one motor vehicle among
the five does. -/
example :
    let p : Parade := ⟨true, false, false, 0, 60, 5, 1_000, 50, 5, 0, 0, false, false, false, 5⟩
    insuranceNeeded p = false ∧ insuranceNeeded { p with nonMotorized := 4 } = true := by decide

/-- § 25-112(c): limits, in cents: property damage $1,000,000 each occurrence,
bodily injury or death $1,000,000 each occurrence, automobile $1,000,000
combined single limit. -/
structure ParadePolicy where
  propertyPerOcc : Cents
  bodilyPerOcc : Cents
  autoCSL : Cents
  deriving DecidableEq, Repr

def paradePolicyOk (q : ParadePolicy) : Bool :=
  dollars 1_000_000 ≤ q.propertyPerOcc && dollars 1_000_000 ≤ q.bodilyPerOcc &&
    dollars 1_000_000 ≤ q.autoCSL

/-- § 25-112(a), (b): proof "not less than ten business days before"; else no
final permit, and the conditional permit "shall be revoked by operation of law".
§ 25-112(d): for motor vehicles under the state safety responsibility laws, proof
of that compliance may serve instead. -/
def insuranceSatisfied (p : Parade) (proofBDBefore : Nat) (q : ParadePolicy)
    (stateResponsibilityProof : Bool) : Bool :=
  !insuranceNeeded p ||
    (decide (10 ≤ proofBDBefore) &&
      (paradePolicyOk q || (stateResponsibilityProof && p.animals == 0 && p.floats == 0)))

/-- § 25-107: complete when all § 25-106 information, "including proof of
insurance" and any additional information, is provided and fees and
reimbursements "due to the city pursuant to this or any previous permit" are
paid. -/
def complete (infoGiven insuranceOk feesPaid : Bool) : Bool := infoGiven && insuranceOk && feesPaid

/-- § 25-105(c)(2): the director shall "Issue a final permit ... if the special
event organizer has satisfied all requirements of this article for the proposed
parade". § 25-113: "only when" the information, including proof of insurance, is
provided, which is needed but is not enough. § 25-105(d) names among the other
requirements "the payment of costs for security control services and traffic
control services, or any other requirement". `feesPaid` includes those costs. -/
def finalPermit (infoGiven insuranceOk feesPaid otherRequirementsMet : Bool) : Bool :=
  complete infoGiven insuranceOk feesPaid && otherRequirementsMet

/-- Information and insurance given but traffic-control costs unpaid: no final permit. -/
example : finalPermit true true false true = false ∧ finalPermit true true true true = true := by
  decide

/-- § 25-108(b)(3): untimely "in accordance with subsections (b) and (h) of
section 25-105" is a ground on which the director "may deny". -/
def mayDenyParade (defective unwilling unwillingApp untimelyFiling servicesAffected
    refusedToModify : Bool) : Bool :=
  defective || unwilling || unwillingApp || untimelyFiling || servicesAffected || refusedToModify

/-- § 25-110(a)(5): a parade that "has changed from a parade that does not
require insurance to a parade that requires insurance" may be revoked. -/
def becameInsurable (before after : Parade) : Bool :=
  !insuranceNeeded before && insuranceNeeded after

/-- § 25-110(a): "A permit may be revoked if the MOSE director determines that":
(1) "A violation of any condition of the permit exists", including failure to get
approval for or implement a required plan; (2) "an immediate threat to health or
safety"; (3) another required permit was not obtained; (4) "issued in error or
contrary to law"; (5) the parade came to require insurance; (6) "an inability or
unwillingness to conduct a parade" on the application's terms. -/
def mayRevokeParade (conditionViolated immediateThreat otherPermitMissing issuedInError : Bool)
    (before after : Parade) (unableOrUnwilling : Bool) : Bool :=
  conditionViolated || immediateThreat || otherPermitMissing || issuedInError ||
  becameInsurable before after || unableOrUnwilling

/-- An immediate threat alone is a ground; with no ground, no revocation. -/
example :
    let p : Parade := ⟨true, false, false, 0, 60, 5, 1_000, 200, 0, 0, 0, false, false, false, 0⟩
    mayRevokeParade false true false false p p false = true ∧
    mayRevokeParade false false false false p p false = false := by decide

/-- § 25-111: "All appeals ... shall be conducted in the same manner provided in
section 25-11": ten business days to ask, ten to the hearing, five to decide,
five to go to council. -/
def paradeAppealBD : List Nat := [10, 10, 5, 5]

/-! ### § 25-114: the exempt parade -/

/-- § 25-114(a)(1), reading 1: "not ... more than 12 vehicles or animals" in all. -/
def countOkTotal (p : Parade) : Bool := p.vehicles + p.animals ≤ 12

/-- Reading 2: not more than 12 vehicles and not more than 12 animals. -/
def countOkEach (p : Parade) : Bool := p.vehicles ≤ 12 && p.animals ≤ 12

/-- § 25-114(a), (b): no permit is required if (1) at most 250 persons and the
vehicle/animal count; (2) all licensed for the streets (input); (3) at most one
mile, no major thoroughfare or collector, nothing downtown; (4) the § 25-104(b)(3)
time rule and no more than one hour; (5) the sponsors provide traffic control;
and notice reaches MOSE "not less than ten business days before". -/
def exempt (countOk : Parade → Bool) (p : Parade) (licensed sponsorsTraffic : Bool)
    (noticeBDBefore : Nat) : Bool :=
  decide (p.persons ≤ 250) && countOk p && licensed &&
  decide (p.lengthFt ≤ 5_280) && !p.usesMajorStreet && !p.downtown && !p.straddlesDowntown &&
  decide (p.start ≤ p.finish ∧ p.minutes ≤ 60) &&
  (p.weekendOrHoliday || weekdayStartOk p.start) &&
  sponsorsTraffic && decide (10 ≤ noticeBDBefore)

/-- § 25-115: closing a freeway ramp needs "a signed and sealed traffic control
plan and proof of compliance with all insurance requirements at least 90 days
prior". -/
def rampPapersTimely (daysBefore : Nat) : Bool := 90 ≤ daysBefore

/-! ### Article IV: nationally competitively bid events -/

/-- § 25-151 "Nationally competitively bid event": approved by council, awarded
"through a competitive bid process that requires the provision of city services
and is expected to draw 75,000 or more persons to simultaneously congregate in an
area of one square mile or less at or near a convention and/or sporting venue
within the city". Area in acres (a square mile is 640). -/
def nationalBidEvent (councilApproved awarded : Bool) (expected areaAcres : Nat)
    (requiresCityServices nearConventionOrSportingVenue : Bool) : Bool :=
  councilApproved && awarded && requiresCityServices && nearConventionOrSportingVenue &&
  decide (75_000 ≤ expected ∧ areaAcres ≤ 640)

/-- A moment: a day number and a minute of the day. -/
structure Moment where
  day : Nat
  minute : Nat
  deriving DecidableEq, Repr

def Moment.abs (t : Moment) : Nat := t.day * minutesPerDay + t.minute

/-- § 25-151 "National bid event period means the period commencing at 12:01
a.m. on the fourteenth day prior to commencement of and ending at 11:59 p.m. on
the third day after the end of" the event. § 25-152: Article IV applies only
then. Days `firstDay` and `lastDay` of the event (`14 ≤ firstDay`). -/
def inPeriod (firstDay lastDay : Nat) (t : Moment) : Bool :=
  decide ((firstDay - 14) * minutesPerDay + 1 ≤ t.abs ∧
    t.abs ≤ (lastDay + 3) * minutesPerDay + hm 23 59)

/-- § 25-153: "it shall be unlawful for any person to erect ... or to use ...
any tent within the safety zones other than those sanctioned and authorized by
the city and the event producing entity", during the period. No penalty is
stated in § 25-153; § 1-6(a) gives up to $500 a day (`Common.generalFineCap`,
`Common.generalMaxFine`). -/
def tentUnlawful (inPeriodNow inActiveZone sanctioned : Bool) : Bool :=
  inPeriodNow && inActiveZone && !sanctioned

/-- § 25-155(b): rates "established not more than six months prior to the
beginning of the national bid event period and not less than one month before".
Given as whole months and leftover days before the period begins. -/
def ratesTimely (months days : Nat) : Bool :=
  decide (1 ≤ months ∧ (months < 6 ∨ (months = 6 ∧ days = 0)))

/-- § 25-155(d): "the fare shall be the lesser of the meter amount, less any
applicable discounts, or the amount specified in this section, less any
applicable discounts". In cents. -/
def zoneFare (meter zone discount : Cents) : Cents := min (meter - discount) (zone - discount)

/-- § 25-156: the director "may waive licensing requirements ..., with the
exception of those related to fingerprinting, which shall remain mandatory";
the license is valid "only during the national bid event period". § 25-156.1:
the joint airport permit likewise "valid only during the national bid event
period". -/
def mayWaiveRequirement (fingerprinting noSignificantThreat : Bool) : Bool :=
  !fingerprinting && noSignificantThreat

/-- § 25-156.1: the joint airport permit's validity. -/
def temporaryValid (inPeriodNow : Bool) : Bool := inPeriodNow

/-- § 25-156: the temporary driver license is "valid only for taxicab and
limousine vehicles operated in compliance with the applicable provisions of
chapter 46 of this Code and only during the national bid event period". -/
def temporaryLicenseValid (inPeriodNow vehicleOperatedPerCh46 : Bool) : Bool :=
  inPeriodNow && vehicleOperatedPerCh46

#guard !temporaryLicenseValid true false
#guard temporaryLicenseValid true true

/-- § 25-157(f): an appeal of a denied signage plan is by written notice to the
city secretary "within five business days of the date of such decision". -/
def signageAppealBD : Nat := 5

/-! ### Article V: outdoor music events on private property -/

/-- The facts of a musical performance, for § 25-161. -/
structure Music where
  liveMusic : Bool
  /-- a special event as defined in § 25-2 -/
  specialEvent : Bool
  /-- "More than 500 people attend or are expected to attend any performance" -/
  expectedAttendance : Nat
  /-- "Any performer or audience member is not within a permanent structure" -/
  someoneOutside : Bool
  publicOrTicketed : Bool
  /-- owned by a non-governmental entity -/
  nonGovernmentalOwner : Bool
  /-- owned by a religious organization (Tax Code § 11.20) or a college -/
  religiousOrHigherEd : Bool
  /-- "a permanent outdoor stage area located on a property with an A-1
  Certificate of Occupancy" -/
  a1PermanentStage : Bool
  deriving DecidableEq, Repr

/-- § 25-161 "Private property means property owned by non-governmental
entities", not including religious organizations or institutions of higher
education. -/
def privateProperty (m : Music) : Bool := m.nonGovernmentalOwner && !m.religiousOrHigherEd

/-- § 25-161 "Outdoor music event" (1)–(5). -/
def outdoorMusicEvent (m : Music) : Bool :=
  m.liveMusic && !m.specialEvent && decide (500 < m.expectedAttendance) && m.someoneOutside &&
  m.publicOrTicketed && privateProperty m && !m.a1PermanentStage

/-- § 25-161 "Attendance load calculation ... dividing the available standing
room area of the outdoor music event space by seven square feet per person". -/
def attendanceLoad (standingSqFt : Nat) : Nat := standingSqFt / 7

/-- § 25-163(a): the application is due "no later than the 30th day before";
earlier than that only with the director's extension, and then (b)(1) the
expedited fee; (b)(2) "The application will not be approved if the event
requires an expedited ramp and/or Texas Department of Transportation state
right-of-way closure." **A choice:** (b)(2)'s sentence states no 30-day
condition, so it bars the application however early it is filed. Read with
(b)(1), its neighbor on applications "submitted fewer than 30 days prior", and
its word "expedited", it could reach only those late applications. -/
def musicFilingOk (daysBefore : Nat) (extension expeditedRampClosure : Bool) : Bool :=
  (decide (30 ≤ daysBefore) || extension) && !expeditedRampClosure

#guard !musicFilingOk 40 false true

def musicExpeditedFee (daysBefore : Nat) : Bool := daysBefore < 30

/-- § 25-163(c)(10): the most persons allowed, "not to exceed the attendance load". -/
def capOk (maxPersons standingSqFt : Nat) : Bool := maxPersons ≤ attendanceLoad standingSqFt

/-- § 25-164(e): minimum number of exits and minimum width of each (inches), by
attendance load. `none`: the table has no row. -/
def exitRow (load : Nat) : Option (Nat × Nat) :=
  if 500 ≤ load ∧ load ≤ 999 then some (4, 96)
  else if 1_000 ≤ load ∧ load ≤ 1_999 then some (5, 120)
  else if 2_000 ≤ load ∧ load ≤ 2_999 then some (6, 120)
  else if 3_000 < load then some (7, 120)
  else none

/-- § 25-164(e)*: "When the attendance load exceeds 3,000, the total width of
exit space in inches shall not be less than the total attendance load multiplied
by 0.2 inches per person", i.e. load / 5, rounded up. -/
def minTotalWidth (load : Nat) : Nat := if 3_000 < load then (load + 4) / 5 else 0

/-- Exits (each width in inches) meet § 25-164(e). -/
def exitsOk (load : Nat) (exits : List Nat) : Bool :=
  match exitRow load with
  | none => true
  | some (n, w) =>
    decide (n ≤ exits.length) && exits.all (w ≤ ·) && decide (minTotalWidth load ≤ exits.sum)

/-- § 25-165(a): "the MOSE director shall approve an application unless" one of
these. -/
inductive DenialGround where
  /-- (1) "failed to tender payment of any applicable fee" -/
  | feeNotTendered
  /-- (2) "not timely filed" or "fails to contain information required" -/
  | untimelyOrIncomplete
  /-- (3) no event control plan or approval of it, or of a first aid, sanitary,
  cleanup or parking plan "as required" -/
  | planMissingOrUnapproved
  /-- (4) space "inadequate", traffic or emergency equipment substantially
  interrupted, or use of the adjacent area adversely affected -/
  | inadequateOrDisruptive
  /-- (5) "a material falsehood or misrepresentation" -/
  | materialFalsehood
  /-- (6) "failed to timely tender any required insurance documentation" -/
  | insuranceNotTimely
  /-- (7) fees due, or city costs for a previously permitted event, unpaid -/
  | feesOrCostsUnpaid
  /-- (8) insufficient or unsafe safety, health and sanitation provision -/
  | unsafeOrInsufficient
  /-- (9) "failed to conform to the requirements of any applicable law" -/
  | violatesLaw
  /-- (10) another public agency's approval not obtained -/
  | agencyApprovalMissing
  /-- (11) a listed performer's history, which "may be taken into consideration
  when considering the totality of the application" -/
  | performerHistory
  deriving DecidableEq, Repr

/-- Whether § 25-165(a) requires approval, given the items (1)–(11) present. The
sentence says when the director must approve; it does not say the director must
deny. **A choice:** (11) is one of the "unless" items, so with it approval is no
longer required and the director may weigh it; read otherwise, considering it
could change nothing. An expedited closure is not one of the items:
§ 25-163(b)(2) says separately that such an application "will not be approved"
(`musicFilingOk`), whatever this returns. -/
def mustApprove (grounds : List DenialGround) : Bool := grounds.isEmpty

example : mustApprove [] = true ∧ mustApprove [.materialFalsehood] = false ∧
    mustApprove [.feeNotTendered] = false ∧ mustApprove [.performerHistory] = false := by decide

/-- § 25-165(c): "A conditional permit shall be automatically revoked 14 days
prior to the event if the organizer has not ... obtained a final permit by that
date." Alive at `daysBefore` days out. -/
def conditionalAlive (daysBefore : Nat) (finalObtained : Bool) : Bool :=
  finalObtained || 14 < daysBefore

/-- Who is a responsible party (§ 25-168(a)). -/
inductive Party where
  | organizer | venueOperator | propertyOwner
  deriving DecidableEq, Repr

/-- § 25-166(a)(6), literally: "A responsible party as defined in section
25-168(a)(3)" — the third kind, the property owner. -/
def unpaidGroundLiteral (who : Party) (balance : Cents) : Bool :=
  who == .propertyOwner && 0 < balance

/-- Read as the whole § 25-168(a) definition. -/
def unpaidGroundWhole (_who : Party) (balance : Cents) : Bool := 0 < balance

/-- § 25-166(a): grounds to revoke or suspend, (1)–(6). (1) includes exceeding
"the maximum attendance listed in the approved permit application"; (5) "two or
more violations of section 25-169(b)". -/
def mayRevokeMusic (condition attendance maxListed : Nat) (threat otherPermit error : Bool)
    (contactViolations : Nat) (unpaid : Bool) : Bool :=
  decide (0 < condition) || decide (maxListed < attendance) || threat || otherPermit || error ||
  decide (2 ≤ contactViolations) || unpaid

/-- § 25-166(c): a verbal revocation "shall be followed by a written notification
... within 24 hours". In minutes. -/
def writtenFollowUpOk (minutesAfter : Nat) : Bool := minutesAfter ≤ 24 * 60

/-- § 25-167: ten business days to ask, a hearing within ten, a decision within
five; the hearing officer's decision "shall be final". -/
def musicAppealBD : List Nat := [10, 10, 5]

/-- § 25-168(c): a responsible party who "fails to reimburse the city within 30
days of receiving written notice ... shall be considered in default". -/
def inDefault (daysSinceNotice : Nat) (paid : Bool) : Bool := !paid && 30 < daysSinceNotice

/-- § 25-168(b): costs may be recovered for "an unpermitted outdoor music event
or a permitted outdoor music event that violated an approved event control plan". -/
def costsRecoverable (permitted violatedPlan : Bool) : Bool := !permitted || violatedPlan

/-- What § 25-169(b) asks of the emergency contact. -/
inductive Duty where
  /-- respond within this many minutes -/
  | respondWithin (minutes : Nat)
  /-- meet officers on site within this many minutes -/
  | meetOnSiteWithin (minutes : Nat)
  /-- be physically present -/
  | bePresent
  deriving DecidableEq, Repr

/-- § 25-169(b)(1)–(3), by minutes before the start: "(1) Earlier than 72 hours
... within 24 hours"; "(2) Between 72 hours and 12 hours ... within 4 hours";
"(3) Between 12 hours prior to the start of the event and the event's beginning
... within one hour". **A choice:** "between" includes both ends; every duty
that applies is listed. -/
def dutiesBefore (minutesBefore : Nat) : List Duty :=
  (if 72 * 60 < minutesBefore then [.respondWithin (24 * 60)] else []) ++
  (if 12 * 60 ≤ minutesBefore ∧ minutesBefore ≤ 72 * 60 then [.respondWithin (4 * 60)] else []) ++
  (if minutesBefore ≤ 12 * 60 then [.meetOnSiteWithin 60] else [])

/-- The same, with "between" excluding both ends. -/
def dutiesBeforeExclusive (minutesBefore : Nat) : List Duty :=
  (if 72 * 60 < minutesBefore then [.respondWithin (24 * 60)] else []) ++
  (if 12 * 60 < minutesBefore ∧ minutesBefore < 72 * 60 then [.respondWithin (4 * 60)] else []) ++
  (if 0 < minutesBefore ∧ minutesBefore < 12 * 60 then [.meetOnSiteWithin 60] else [])

/-- § 25-169(c): "a fine not to exceed $2,000.00". -/
def maxFine25_169 : Cents := dollars 2_000

/-- § 25-169(a): conducting an outdoor music event "(1) Without an approved ...
permit; (2) After the ... permit is suspended or revoked; or (3) In violation of
an approved event control plan". No mental state is prescribed and the fine
exceeds $500, so § 1-6(b) requires that "he acted with knowledge with respect to
the nature of his conduct or to circumstances surrounding his conduct":
`knowledge` is that finding. -/
def offense25_169a (hasPermit suspendedOrRevoked violatesPlan knowledge : Bool) : Bool :=
  (!hasPermit || suspendedOrRevoked || violatesPlan) &&
  (!knowledgeRequired maxFine25_169 false || knowledge)

/-- § 25-169(b)(4): "During the event, an emergency contact fails to be physically
present at the outdoor music event to be able to immediately communicate with
police officers or code enforcement officers on scene." -/
def dutiesDuring : List Duty := [.bePresent]

/-- Whether the emergency contact failed a duty. (1)–(3) run from "being
contacted by the representative of the city in person, by telephone, or by
email", so without `contacted` none of them is failed; (4) needs no contact.
`minutesTaken`: from that contact to responding, or to meeting officers at the
site; `none`: never. -/
def dutyFailed (d : Duty) (contacted : Bool) (minutesTaken : Option Nat) (present : Bool) : Bool :=
  match d with
  | .respondWithin m | .meetOnSiteWithin m => contacted && minutesTaken.all (m < ·)
  | .bePresent => !present

/-- § 25-169(b): "A person commits an offense if they are the responsible party or
the individual named as the emergency contact person in section
25-164(d)(1)(k) ..., and an emergency contact" fails a duty of (1)–(4).
Knowledge under § 1-6(b), as in (a). -/
def offense25_169b (responsibleParty namedContact : Bool) (d : Duty) (contacted : Bool)
    (minutesTaken : Option Nat) (present knowledge : Bool) : Bool :=
  (responsibleParty || namedContact) && dutyFailed d contacted minutesTaken present &&
  (!knowledgeRequired maxFine25_169 false || knowledge)

/-- A contact absent during the event: an offense by the responsible party or the
named contact, not by anyone else. -/
example : dutiesDuring.all (fun d => offense25_169b true false d false none false true) = true ∧
    offense25_169b false true .bePresent false none false true = true ∧
    offense25_169b false false .bePresent false none false true = false ∧
    offense25_169b false true .bePresent false none true true = false := by decide

/-- A four-hour duty met in 240 minutes is no offense; in 241, or never, an
offense. With no contact from the city there is nothing to respond to. -/
example : offense25_169b false true (.respondWithin 240) true (some 240) false true = false ∧
    offense25_169b false true (.respondWithin 240) true (some 241) false true = true ∧
    offense25_169b false true (.respondWithin 240) true none false true = true ∧
    offense25_169b false true (.respondWithin 240) false none false true = false := by decide

/-! ## 3. Statements and proofs -/

/-- Each of the three cross-references points to a section whose heading is not
the thing it names. -/
theorem cross_references_broken :
    crossRefs.all (fun r => r.2.1 != r.2.2) = true ∧
    headingOf "25-51" = "Permit required" ∧
    headingOf "25-163" = "Outdoor music event permit" ∧
    headingOf "25-167(a)" = "Appeal of permit denial or revocation" := by decide

/-- A parade of 20 intersections pays for 8; one of 12, nothing. -/
example : intersectionCharge 100_00 20 = 800_00 ∧ intersectionCharge 100_00 12 = 0 := by decide

/-- A weekday downtown parade that satisfies the time windows lasts at most
three hours, the weekend limit. -/
theorem weekday_windows_at_most_three_hours (s f : Nat) (h : weekdayDowntownWindowOk s f = true) :
    f - s ≤ 180 := by
  simp only [weekdayDowntownWindowOk, Bool.or_eq_true, decide_eq_true_eq] at h
  simp only [hm] at h
  omega

/-- 9:00 to 11:00 on a weekday downtown is allowed; 10:30 to 11:30 is not. -/
example : weekdayDowntownWindowOk (hm 9 0) (hm 11 0) = true ∧
    weekdayDowntownWindowOk (hm 10 30) (hm 11 30) = false := by decide

/-- The three weekday start times outside downtown are never conflicting. -/
theorem weekday_starts_never_conflict (a b : Nat)
    (ha : weekdayStartOk a = true) (hb : weekdayStartOk b = true) (hne : a ≠ b) :
    conflicting a b = false := by
  simp only [weekdayStartOk, hm, Bool.or_eq_true, beq_iff_eq] at ha hb
  simp only [conflicting, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- "Whichever is less" read as two limits: a 1-mile route of 30 intersections
fails, and a 2-mile route of 10 intersections fails. -/
theorem whichever_is_less_read_as_both :
    let base : Parade := ⟨true, false, false, hm 10 0, hm 11 0, 30, 5_280, 100, 0, 0, 0,
      false, false, false, 0⟩
    outsideOk base = false ∧ outsideOk { base with intersections := 10, lengthFt := 10_560 } = false ∧
    outsideOk { base with intersections := 10 } = true := by decide

/-- A weekday parade outside downtown starting at 11 a.m. is refused; at 10, allowed. -/
example :
    let p : Parade := ⟨false, false, false, hm 10 0, hm 11 0, 10, 5_000, 100, 0, 0, 0,
      false, false, false, 0⟩
    outsideOk p = true ∧ outsideOk { p with start := hm 11 0, finish := hm 12 0 } = false := by
  decide

/-- With one downtown parade already issued, a second downtown parade cannot
issue; with four parades issued anywhere, no fifth. -/
example : mayIssue [(true, hm 10 0)] true (hm 18 0) false = false ∧
    mayIssue [(false, hm 8 0), (false, hm 12 0), (false, hm 16 0), (false, hm 20 0)] false (hm 23 0)
      true = false := by decide

/-- Start times three hours apart conflict unless waived; four hours apart do not. -/
example : mayIssue [(false, hm 10 0)] false (hm 13 0) false = false ∧
    mayIssue [(false, hm 10 0)] false (hm 13 0) true = true ∧
    mayIssue [(false, hm 10 0)] false (hm 14 0) false = true := by decide

/-- The affidavit fee is never more than the schedule fee. -/
theorem affidavit_fee_le (f a : Cents) (n d : Bool) : applicationFee f a n d ≤ f := by
  unfold applicationFee; split
  · exact Nat.min_le_left _ _
  · exact Nat.le_refl _

/-- Under the "one or more" reading, a parade of walkers alone needs no insurance. -/
example : insuranceNeeded ⟨true, false, false, 0, 60, 5, 1_000, 200, 0, 0, 0, false, false, false, 0⟩ =
    false := by decide

/-- Ten cars and ten horses: exempt if counted separately, not if counted together. -/
theorem twelve_vehicles_or_animals_two_readings :
    let p : Parade := ⟨true, false, false, hm 10 0, hm 11 0, 5, 5_000, 100, 10, 10, 0,
      false, false, false, 0⟩
    exempt countOkEach p true true 10 = true ∧ exempt countOkTotal p true true 10 = false := by
  decide

/-- An exempt parade has at most 250 persons and lasts at most an hour. -/
theorem exempt_bounds (c : Parade → Bool) (p : Parade) (l s : Bool) (n : Nat)
    (h : exempt c p l s n = true) : p.persons ≤ 250 ∧ p.minutes ≤ 60 := by
  simp only [exempt, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- A parade adding a float after approval becomes one that needs insurance. -/
example :
    let p : Parade := ⟨true, false, false, 0, 60, 5, 1_000, 200, 0, 0, 0, false, false, false, 0⟩
    becameInsurable p { p with floats := 1 } = true := by decide

/-- Proof of insurance nine business days out is too late for a parade with floats. -/
example :
    let p : Parade := ⟨true, false, false, 0, 60, 5, 1_000, 200, 0, 0, 1, false, false, false, 0⟩
    insuranceSatisfied p 9 ⟨dollars 1_000_000, dollars 1_000_000, dollars 1_000_000⟩ false = false ∧
    insuranceSatisfied p 10 ⟨dollars 1_000_000, dollars 1_000_000, dollars 1_000_000⟩ false = true := by decide

/-- A freeway-ramp parade: application and ramp papers both at least 90 days out. -/
example : paradeFilingTimely 89 0 true = false ∧ rampPapersTimely 90 = true := by decide

/-- A median parade is unlawful even with a permit. -/
example : paradeUnlawful ⟨true, false, false, 0, 60, 5, 1_000, 200, 0, 0, 0, false, false, true, 0⟩
    true true false = true := by decide

/-- The national bid period begins one minute after midnight 14 days before the
event and ends one minute before midnight 3 days after it. -/
example : inPeriod 100 102 ⟨86, 0⟩ = false ∧ inPeriod 100 102 ⟨86, 1⟩ = true ∧
    inPeriod 100 102 ⟨105, hm 23 59⟩ = true ∧ inPeriod 100 102 ⟨106, 0⟩ = false := by decide

/-- 74,999 expected persons is not a nationally competitively bid event; nor is
one needing no city services, or away from any convention or sporting venue. -/
example : nationalBidEvent true true 74_999 100 true true = false ∧
    nationalBidEvent true true 75_000 640 true true = true ∧
    nationalBidEvent true true 80_000 600 false true = false ∧
    nationalBidEvent true true 80_000 600 true false = false := by decide

/-- The § 25-155 fare is the lesser amount, less the discount. -/
theorem fare_is_min (m z d : Cents) : zoneFare m z d = min m z - d := by
  show @min Nat _ (m - d) (z - d) = @min Nat _ m z - d; omega

/-- Rates set five months out are timely; three weeks out, not; six months and a day, not. -/
example : ratesTimely 5 0 = true ∧ ratesTimely 0 21 = false ∧ ratesTimely 6 1 = false := by decide

/-- Fingerprinting can never be waived. -/
theorem fingerprinting_never_waived (t : Bool) : mayWaiveRequirement true t = false := rfl

/-- An outside tent unsanctioned in an active zone during the period is unlawful; after it, not. -/
example : tentUnlawful true true false = true ∧ tentUnlawful false true false = false := by decide

/-- 500 expected is not an outdoor music event; 501 is. -/
example :
    let m : Music := ⟨true, false, 500, true, true, true, false, false⟩
    outdoorMusicEvent m = false ∧ outdoorMusicEvent { m with expectedAttendance := 501 } = true := by
  decide

/-- A church lot is not private property under § 25-161. -/
example : outdoorMusicEvent ⟨true, false, 2_000, true, true, true, true, false⟩ = false := by decide

/-- 7,000 square feet of standing room: an attendance load of 1,000. -/
example : attendanceLoad 7_000 = 1_000 ∧ capOk 1_000 7_000 = true ∧ capOk 1_001 7_000 = false := by
  decide

/-- An attendance load of exactly 3,000 is in no row of the exit table; 2,999
and 3,001 are. -/
theorem exit_table_skips_3000 :
    exitRow 3_000 = none ∧ exitRow 2_999 = some (6, 120) ∧ exitRow 3_001 = some (7, 120) := by
  decide

/-- Every attendance load over 500 except 3,000 has a row. The 500 of § 25-161(2)
counts people who "attend or are expected to attend", not the space-based load,
so an outdoor music event can have a load under 500, which no row covers. -/
theorem exit_rows_cover (load : Nat) (h1 : 500 < load) (h2 : load ≠ 3_000) :
    (exitRow load).isSome := by
  unfold exitRow
  split
  · rfl
  · split
    · rfl
    · split
      · rfl
      · split
        · rfl
        · omega

/-- 600 expected on 2,800 square feet: an outdoor music event with an attendance
load of 400, for which the table has no row. -/
example : outdoorMusicEvent ⟨true, false, 600, true, true, true, false, false⟩ = true ∧
    attendanceLoad 2_800 = 400 ∧ exitRow 400 = none := by decide

/-- A weekend downtown parade that also runs outside downtown gets no permit. -/
example : downtownOk ⟨true, true, true, hm 10 0, hm 12 0, 20, 5_000, 100, 0, 0, 0,
    false, false, false, 0⟩ true = false := by decide

/-- From 3,001 to 4,200, seven exits of 120 inches already meet the 0.2-inch rule. -/
theorem exits_meet_width_rule (load : Nat) (h1 : 3_000 < load) (h2 : load ≤ 4_200) :
    minTotalWidth load ≤ 7 * 120 := by
  simp only [minTotalWidth, h1, ↓reduceIte]; omega

/-- At 5,000, seven 120-inch exits (840 inches) fall short of 1,000 inches. -/
example : exitsOk 5_000 (List.replicate 7 120) = false ∧
    exitsOk 5_000 (List.replicate 8 125) = true := by decide

/-- A conditional permit without a final permit lapses at 14 days out. -/
theorem conditional_permit_cutoff :
    conditionalAlive 15 false = true ∧ conditionalAlive 14 false = false ∧
    conditionalAlive 3 true = true := by decide

/-- An organizer's unpaid emergency costs from a prior event: no ground on the
literal reading of § 25-166(a)(6), a ground on the whole-definition reading. -/
theorem unpaid_costs_two_readings :
    unpaidGroundLiteral .organizer 10_000 = false ∧ unpaidGroundWhole .organizer 10_000 = true ∧
    unpaidGroundLiteral .propertyOwner 10_000 = true := by decide

/-- Two contact violations are a ground to revoke; one is not. -/
example : mayRevokeMusic 0 100 200 false false false 2 false = true ∧
    mayRevokeMusic 0 100 200 false false false 1 false = false := by decide

/-- Attendance over the listed maximum is a ground. -/
example : mayRevokeMusic 0 201 200 false false false 0 false = true := by decide

/-- Exactly twelve hours out, both the four-hour and the one-hour duty apply
(inclusive reading); neither does on the exclusive reading. -/
theorem twelve_hours_two_duties :
    dutiesBefore (12 * 60) = [.respondWithin 240, .meetOnSiteWithin 60] ∧
    dutiesBeforeExclusive (12 * 60) = [] := by decide

/-- Exactly 72 hours out: the four-hour duty on the inclusive reading, none on
the exclusive one. -/
example : dutiesBefore (72 * 60) = [.respondWithin 240] ∧ dutiesBeforeExclusive (72 * 60) = [] := by
  decide

/-- Five days out, the 24-hour duty. -/
example : dutiesBefore (5 * 24 * 60) = [.respondWithin 1440] := by decide

/-- Elsewhere the inclusive reading gives exactly one duty. -/
theorem one_duty_off_the_boundaries (t : Nat) (h1 : t ≠ 12 * 60) :
    (dutiesBefore t).length = 1 := by
  unfold dutiesBefore
  split <;> split <;> split <;> simp <;> omega

/-- A default arises on day 31 after notice, not day 30. -/
example : inDefault 30 false = false ∧ inDefault 31 false = true := by decide

/-- Knowingly holding the event after suspension is an offense; up to $2,000.
Without the § 1-6(b) finding of knowledge, it is not. -/
example : offense25_169a true true false true = true ∧ offense25_169a true true false false = false ∧
    maxFine25_169 = dollars 2_000 := by decide

/-- A written follow-up 25 hours after a verbal revocation is late. -/
example : writtenFollowUpOk (24 * 60) = true ∧ writtenFollowUpOk (25 * 60) = false := by decide

/-- The music appeal runs at most 25 business days, five fewer than Article I's. -/
example : musicAppealBD.sum = 25 ∧ paradeAppealBD.sum = 30 := by decide

/-- Filed 20 days out without an extension: refused; with one, allowed with the
expedited fee unless a ramp closure is needed. -/
example : musicFilingOk 20 false false = false ∧ musicFilingOk 20 true false = true ∧
    musicFilingOk 20 true true = false ∧ musicExpeditedFee 20 = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def exitTable3000 : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 25-164(e): how many exits does an attendance load of \
    exactly 3,000 need, when the table runs '2,000 to 2,999' and 'Over 3,000'?"
  assumed := "No row applies (`exitRow 3000 = none`); a court would likely read the last \
    row as '3,000 and over'."

def responsiblePartyReference : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 25-166(a)(6): does 'a responsible party as defined in \
    section 25-168(a)(3)' mean only the property owner, or any responsible party?"
  assumed := "Both readings are modelled (`unpaidGroundLiteral`, `unpaidGroundWhole`)."

def twelveOrEach : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 25-114(a)(1): is the limit of '12 vehicles or animals' a \
    total or a limit on each?"
  assumed := "Both readings are modelled (`countOkTotal`, `countOkEach`)."

def performerHistoryGround : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 25-165(a)(11): when a listed performer has the history \
    described, is the MOSE director still required to approve, or may the director deny on it?"
  assumed := "Approval is no longer required (`mustApprove [.performerHistory] = false`)."

def closureBarTiming : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 25-163(b)(2): is an application that needs an expedited ramp \
    or state right-of-way closure barred whenever it is filed, or only when it is filed fewer \
    than 30 days before the event?"
  assumed := "Whenever it is filed (`musicFilingOk 40 false true = false`)."

def betweenEnds : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 25-169(b): at exactly 72 and 12 hours before the start, \
    which response duty applies?"
  assumed := "Both readings are modelled (`dutiesBefore`, `dutiesBeforeExclusive`)."

theorem exitTable3000_settled : Settled exitTable3000 := sorry
theorem responsiblePartyReference_settled : Settled responsiblePartyReference := sorry
theorem twelveOrEach_settled : Settled twelveOrEach := sorry
theorem performerHistoryGround_settled : Settled performerHistoryGround := sorry
theorem closureBarTiming_settled : Settled closureBarTiming := sorry
theorem betweenEnds_settled : Settled betweenEnds := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch25ParadesMusicEvents
