import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 40, Articles XI–XIII: sidewalk sales in the
# theater/entertainment district, monitoring wells and test borings, special
# racing events

Written from the printed code (Supplement No. 92), §§ 40-261 to 40-313. Written out:
the sidewalk vending permit in the theater/entertainment district: the offense
(§ 40-262), the day and night sites and the insurance (§ 40-263), the ten-day
clocks for decision, appeal and hearing, and the temporary permit
(§§ 40-265, 40-266), the site rules (§ 40-267), the food vendor rules
(§§ 40-269 to 40-271), and when a notice counts as given (§ 40-273); the
monitoring well and test boring permit: what is a facility (§ 40-281), the
offense and its fine (§ 40-282), location (§ 40-283), the notice periods for
work, removal, termination and inspection (§§ 40-286 to 40-290), insurance
(§ 40-293), the fee waiver (§ 40-294), approval (§ 40-295), term (§ 40-297),
revocation (§ 40-298) and appeal (§ 40-299); and the street obstruction and
closure limits for a special racing event (§ 40-313).

What the text leaves open, each stated as a theorem:

* **Day and night sites leave two minutes uncovered.** § 40-263(2) lets an
  applicant choose a day site "between 7:00 a.m. until 5:00 p.m." and a night
  site "between 5:01 p.m. until 6:59 a.m."; on whole minutes the two cover the
  clock, but from 5:00:01 to 5:00:59 p.m. and 6:59:01 to 6:59:59 a.m. neither
  does, 118 seconds a day (`vending_sites_gap`). Read by the minute, as the text
  is written, there is no gap (`vending_sites_cover_minutes`).
* **"A separate limit".** § 40-282(a) says "A separate limit is required for each
  facility"; read with (b), "limit" is "permit" (`separate_permit_per_facility`).
* **A $2,000 fine.** § 40-282(d) sets "not less than $250.00 nor more than
  $2,000.00 for each violation", each day separate. Local Government Code
  § 54.001(b) allows $2,000 only for an ordinance governing "fire safety, zoning,
  or public health and sanitation"; a monitoring-well rule plausibly governs
  public health, otherwise the ceiling is $500 (`wells_fine_needs_health_category`).
* **A long race cannot close streets throughout.** Closure may begin up to "five
  consecutive days preceding" the event and last "a reasonable period during and
  after", but "the total period involving street closure shall not exceed 15
  consecutive days" (§ 40-313(d)). With the full five days before, a race of more
  than ten days cannot keep its streets closed to the end
  (`long_race_outlasts_closure`); with no closure before, the limit is 15. This
  is a cap the council chose, not a gap: partial obstruction under (c) is still
  available.
* **Mail time comes out of the appeal window.** A city notice "shall be deemed
  given upon ... deposit in the United States mail" (§ 40-273(a)); a notice to
  the director only when received ((b)). The rule is clear, not ambiguous: the
  ten days to appeal a denial (§ 40-265(c)) run from deposit, so a denial mailed
  on day 0 and received on day 4 leaves the applicant six days, and the request
  must reach the director by day 10 (`vending_appeal_after_receipt`).

Choices, each marked "**A choice:**" where made: "within N days" includes day N;
"between A until B" includes both ends.

Not modelled: application contents (§§ 40-263(1), (3)–(10) beyond insurance,
40-294(a)), fees (§§ 40-264, 40-296), referrals and regulations (§§ 40-268,
40-272), design standards and other permits (§§ 40-284, 40-285), notices by
e-mail (§ 40-291), indemnity (§ 40-292), the council's purpose for racing events
(§ 40-311). Judgment standards ("undue ... congestion", "unsafe condition",
"no reasonable alternative site", "undue hazard") are Bool inputs. A reading aid,
not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch40VendingWellsRacing

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The articles cite no state section; the city enforces them under Local
Government Code § 54.001, which also bounds § 40-282(d)'s fine. -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["40-261", "40-262", "40-263", "40-265", "40-266", "40-267", "40-269", "40-270",
   "40-271", "40-273", "40-281", "40-282", "40-283", "40-286", "40-287", "40-288",
   "40-289", "40-290", "40-293", "40-294", "40-295", "40-297", "40-298", "40-299",
   "40-312", "40-313"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Article XI: sidewalk sales in the theater/entertainment district -/

/-- § 40-261: a vendor sells "food or nonfood merchandise on the sidewalk";
a merchandise vendor sells "artwork, souvenirs, or fresh flowers"; a food
vendor sells from a unit "propelled solely by human power". -/
inductive Goods where
  | artwork | souvenirs | flowers | food | other
  deriving DecidableEq, Repr

/-- § 40-262: "unlawful for any person who is not a permittee to sell merchandise
or food on the sidewalks in the theater/entertainment district" (punished under § 1-6). -/
def vendingOffense (inDistrict onSidewalk permittee : Bool) : Bool :=
  inDistrict && onSidewalk && !permittee

/-- § 40-261: a food vendor's unit is "propelled solely by human power". -/
def foodUnitQualifies (humanPowered onWheels : Bool) : Bool := humanPowered && onWheels

/-- § 40-263(2): a daytime site "between 7:00 a.m. until 5:00 p.m."; a night
site "between 5:01 p.m. until 6:59 a.m.". **A choice:** both ends included.
Seconds after midnight (`hms`); the night site wraps past midnight. -/
def daySite (s : Nat) : Bool := inWindow (hms 7 0 0) (hms 17 0 0) s
def nightSite (s : Nat) : Bool := inWindow (hms 17 1 0) (hms 6 59 0) s

/-- § 40-263(5): "not less than $100,000.00 for death of or injury to one person
and $300,000.00 for ... more than one person and $25,000.00 for property damage";
ten days' notice of cancellation. Cents. -/
def vendorInsuranceOk (onePerson manyPersons property : Cents) (noticeDays : Nat) : Bool :=
  dollars 100_000 ≤ onePerson && dollars 300_000 ≤ manyPersons && dollars 25_000 ≤ property &&
    10 ≤ noticeDays

/-- § 40-265(a): decision "Within ten days of receipt"; (c): appeal "within ten
days after he is given notice"; (d): hearing "within ten days after receipt of
the ... request", decision "within five days after the conclusion". -/
def decisionTimely (received decided : Nat) : Bool := decided ≤ received + 10
def denialAppealTimely (noticeGiven filed : Nat) : Bool := filed ≤ noticeGiven + 10
def hearingTimely (requestReceived held : Nat) (extensionAsked : Bool) : Bool :=
  extensionAsked || held ≤ requestReceived + 10
def hearingDecisionTimely (concluded noticed : Nat) : Bool := noticed ≤ concluded + 5

/-- § 40-265(e): a late decision entitles the applicant to a temporary permit,
"valid until the third day after" the notice finally given. -/
def temporaryPermitValid (finalNoticeDay day : Nat) : Bool := day ≤ finalNoticeDay + 3

/-- § 40-265(b): issue "on a first applied, first issued basis" unless one of five
grounds exists. -/
def mustIssue (complete truthful compliant reviewOk meetsCode : Bool) : Bool :=
  complete && truthful && compliant && reviewOk && meetsCode

/-- § 40-266(b): the revocation hearing is "not less than ten days after the
notice"; the order is "effective on the third day after notice". -/
def revocationHearingOk (noticeDay hearingDay : Nat) : Bool := noticeDay + 10 ≤ hearingDay
def revocationEffective (orderNoticeDay today : Nat) : Bool := orderNoticeDay + 3 ≤ today

/-- § 40-267: the site rules with distances: (b) within 100 feet of a park during
a park event, suspend; (d) sites "at least 20 feet apart". Feet. -/
def mustSuspendForParkEvent (feetFromPark : Nat) (parkEvent : Bool) : Bool :=
  parkEvent && feetFromPark ≤ 100

def siteSpacingOk (feetApart : Nat) : Bool := 20 ≤ feetApart

/-- § 40-267(i)–(j): sales "only to pedestrians", no hawking. -/
def saleConductOk (toVehicleOccupant hawking : Bool) : Bool := !toVehicleOccupant && !hawking

/-- § 40-269(j): keep "the area within 25 feet of the unit clean"; (k): "30 days'
advance written notice" of any structural alteration. -/
def litterZone (feetFromUnit : Nat) : Bool := feetFromUnit ≤ 25
def alterationNoticeOk (noticeDay alterationDay : Nat) : Bool := noticeDay + 30 ≤ alterationDay

/-- § 40-270: a hearing "within three business days after the issuance" of an
immediate suspension, on written petition. -/
def suspensionHearingTimely (businessDays : Nat) : Bool := businessDays ≤ 3

/-- § 40-271: the permit is automatically suspended while the food dealer's
permit, the medallion, or insurance is not in force. -/
def autoSuspended (dealerPermitOk medallionOk insuranceOk : Bool) : Bool :=
  !(dealerPermitOk && medallionOk && insuranceOk)

/-- § 40-273: a city notice by mail is given on deposit; a notice to the director
only on receipt. -/
def noticeGivenDay (byCity : Bool) (depositDay receiptDay : Nat) : Nat :=
  if byCity then depositDay else receiptDay

/-! ## 2. Article XII: monitoring wells and environmental test borings -/

/-- § 40-281 "Facility": a monitoring well in a public street, or a device to
obtain "a sample soil core boring from a depth of greater than one foot". Inches. -/
def isFacility (monitoringWell : Bool) (boringDepthInches : Nat) : Bool :=
  monitoringWell || 12 < boringDepthInches

/-- § 40-282(a)–(b): "A separate limit [permit] is required for each facility";
installing or keeping a facility without one is unlawful. -/
def permitsRequired (facilities : Nat) : Nat := facilities

def wellOffense (facility permit : Bool) : Bool := facility && !permit

/-- § 40-282(c): the city may remove a facility "after the passage of ten days
following the date of noncompliance"; unpaid penalties bar a new permit. -/
def cityMayRemoveWell (noncomplianceDay today : Nat) : Bool := noncomplianceDay + 10 < today

def newWellPermitBarred (unpaidPenalties : Bool) : Bool := unpaidPenalties

/-- § 40-282(d): "not less than $250.00 nor more than $2,000.00 for each
violation. Each day ... a separate offense." Cents. -/
def wellFineRange (days : Nat) : Cents × Cents := (perDay (dollars 250) days, perDay (dollars 2_000) days)

/-- § 40-283(b): not on a roadway or sidewalk unless no reasonable alternative,
and then "entirely below the surface". -/
def wellLocationOk (onRoadwayOrSidewalk noAlternative belowSurface : Bool) : Bool :=
  !onRoadwayOrSidewalk || (noAlternative && belowSurface)

/-- § 40-287: termination "by giving 30 days' written notice", removing the
facility and restoring the site; assignment only with the director's written consent. -/
def terminationEffective (noticeDay today : Nat) (removed restored : Bool) : Bool :=
  noticeDay + 30 ≤ today && removed && restored

/-- § 40-288(a): temporary removal "upon five days' prior written notice";
(b) at once in an emergency. -/
def mustHaveRemoved (noticeDay today : Nat) (emergency : Bool) : Bool :=
  emergency || noticeDay + 5 ≤ today

/-- § 40-289(b): "Upon at least one hour's notice given during regular hours
(8:00 a.m. to 5:00 p.m., Monday through Friday, holidays excepted)". Weekday
0 = Monday; minute of the day. -/
def regularHours (weekday minute : Nat) (holiday : Bool) : Bool :=
  weekday < 5 && !holiday && inWindow (hm 8 0) (hm 17 0) minute

def sampleDemandValid (weekday noticeMinute openMinute : Nat) (holiday : Bool) : Bool :=
  regularHours weekday noticeMinute holiday && noticeMinute + 60 ≤ openMinute

/-- § 40-290(a): "no less than 48 hours before commencing work". -/
def workNoticeOk (hoursBefore : Nat) : Bool := 48 ≤ hoursBefore

/-- § 40-290(b): "deemed abandoned" if not removed "by the tenth day next
following the revocation or expiration". -/
def deemedAbandoned (endDay today : Nat) (removed : Bool) : Bool := !removed && endDay + 10 < today

/-- § 40-293(a): liability insurance, cents. -/
def wellInsuranceOk (cglOccurrence cglAggregate professional auto : Cents) : Bool :=
  dollars 500_000 ≤ cglOccurrence && dollars 10_000_000 ≤ cglAggregate &&
    dollars 1_000_000 ≤ professional && dollars 1_000_000 ≤ auto

/-- § 40-294(e): the application fee may be waived for the city, Harris County,
the state, or for "substantial financial hardship"; "but not other costs". -/
def feeWaivable (governmental hardship : Bool) : Bool := governmental || hardship

/-- § 40-295: approve unless incomplete, materially false, or noncompliant,
after the city engineer and utility official find no interference and the parks
official finds reasonable precautions for trees. -/
def wellPermitApproved (complete truthful compliant noInterference treesProtected : Bool) : Bool :=
  complete && truthful && compliant && noInterference && treesProtected

/-- § 40-297: "one year from the date of its issuance". -/
def wellPermitValid (issueDay day : Nat) : Bool := issueDay ≤ day && day < issueDay + 365

/-- § 40-298(a)(4): revocable if "not ... installed ... within 90 days after its
issuance", unless extended. -/
def revocableForNoInstall (issueDay today : Nat) (installed extended : Bool) : Bool :=
  !installed && !extended && issueDay + 90 < today

/-- § 40-298(e): without a hearing, on "ten days' notice" for street work, or
"after five days' written notice" for lapsed insurance or bond. -/
inductive SummaryGround where
  | streetWork | lapsedCover
  deriving DecidableEq, Repr

def summaryNoticeDays : SummaryGround → Nat
  | .streetWork => 10
  | .lapsedCover => 5

/-- § 40-299: appeal "within ten days after the permittee receives notice". -/
def wellAppealTimely (receivedDay filedDay : Nat) : Bool := filedDay ≤ receivedDay + 10

/-! ## 3. Article XIII: special racing events, § 40-313 -/

/-- § 40-313(c): partial obstruction for "a period not to exceed 60 consecutive
days preceding the special racing event and for no more than 15 days after". -/
def obstructionOk (daysBefore daysAfter : Nat) : Bool := daysBefore ≤ 60 && daysAfter ≤ 15

/-- § 40-313(d): closure for "a period not to exceed five consecutive days
preceding", during, and after, with "the total period ... not [to] exceed 15
consecutive days". -/
def closureOk (daysBefore eventDays daysAfter : Nat) : Bool :=
  daysBefore ≤ 5 && daysBefore + eventDays + daysAfter ≤ 15

/-- § 40-313(b): fuel, electrical and temporary structures are inspected by both
the building official and the fire marshal, and "otherwise shall not be subject
to the city's ordinances". -/
def raceStructureCleared (buildingOfficial fireMarshal : Bool) : Bool := buildingOfficial && fireMarshal

/-! ## 4. Statements and proofs -/

/-- § 40-263(2): on whole minutes the day and night sites cover the clock. -/
theorem vending_sites_cover_minutes (m : Nat) (h : m < 1440) :
    daySite (60 * m) = true ∨ nightSite (60 * m) = true := by
  unfold daySite nightSite inWindow hms
  simp only [show 7 * 3600 + 0 * 60 + 0 ≤ 17 * 3600 + 0 * 60 + 0 from by decide,
    show ¬ (17 * 3600 + 1 * 60 + 0 ≤ 6 * 3600 + 59 * 60 + 0) from by decide, ite_true, ite_false]
  rw [Bool.and_eq_true, Bool.or_eq_true]
  repeat rw [decide_eq_true_iff]
  omega

/-- To the second, they leave 5:00:01–5:00:59 p.m. and 6:59:01–6:59:59 a.m. uncovered. -/
theorem vending_sites_gap :
    daySite (hms 17 0 30) = false ∧ nightSite (hms 17 0 30) = false ∧
    daySite (hms 6 59 30) = false ∧ nightSite (hms 6 59 30) = false := by decide

/-- § 40-263(5): the per-person limit and the many-person limit. -/
example : vendorInsuranceOk (dollars 100_000) (dollars 300_000) (dollars 25_000) 10 = true ∧
    vendorInsuranceOk (dollars 100_000) (dollars 299_999) (dollars 25_000) 10 = false := by decide

/-- § 40-265, § 40-273: a denial mailed day 0 is given day 0; received day 4,
the applicant has days 4 to 10, six days, to ask for a hearing. -/
theorem vending_appeal_after_receipt :
    noticeGivenDay true 0 4 = 0 ∧ denialAppealTimely 0 10 = true ∧
    denialAppealTimely 0 11 = false ∧ 10 - 4 = 6 := by decide

/-- § 40-265(e): a hearing decision noticed day 20 ends a temporary permit after day 23. -/
example : temporaryPermitValid 20 23 = true ∧ temporaryPermitValid 20 24 = false := by decide

/-- § 40-266(b): the hearing cannot be sooner than ten days after notice. -/
example : revocationHearingOk 0 9 = false ∧ revocationHearingOk 0 10 = true := by decide

/-- § 40-267: 100 feet from a park during its event, suspend; 101 feet, not. -/
example : mustSuspendForParkEvent 100 true = true ∧ mustSuspendForParkEvent 101 true = false := by
  decide

/-- § 40-271: losing the medallion suspends the permit with nothing more. -/
example : autoSuspended true false true = true ∧ autoSuspended true true true = false := by decide

/-- § 40-281: a 12-inch boring is not a facility; 13 inches is. -/
example : isFacility false 12 = false ∧ isFacility false 13 = true := by decide

/-- § 40-282(a): one permit for each facility. -/
theorem separate_permit_per_facility (n : Nat) : permitsRequired n = n := rfl

/-- § 40-282(d) against Local Government Code § 54.001(b): $2,000 exceeds the
$500 general ceiling and equals the public-health ceiling. -/
theorem wells_fine_needs_health_category :
    stateCap .ordinary < (wellFineRange 1).2 ∧
      (wellFineRange 1).2 = stateCap .publicHealthSanitation := by decide

/-- Three days of an unpermitted well: $750 to $6,000. -/
example : wellFineRange 3 = (dollars 750, dollars 6_000) := by decide

/-- § 40-289(b): a notice at 4:30 p.m. Friday makes the well open at 5:30 p.m.;
a notice on Saturday is not one in regular hours. -/
example : sampleDemandValid 4 (hm 16 30) (hm 17 30) false = true ∧
    sampleDemandValid 5 (hm 10 0) (hm 11 0) false = false := by decide

/-- § 40-290(b) and § 40-282(c): both give ten days before the city removes. -/
theorem removal_clocks_agree (d t : Nat) :
    deemedAbandoned d t false = cityMayRemoveWell d t := by
  simp [deemedAbandoned, cityMayRemoveWell]

/-- § 40-298(a)(4): not installed by day 91, revocable. -/
example : revocableForNoInstall 0 90 false false = false ∧
    revocableForNoInstall 0 91 false false = true := by decide

/-- § 40-313(d): five days before, a three-day race and seven days after fill the
fifteen; a twelve-day race with five days before does not fit. -/
example : closureOk 5 3 7 = true ∧ closureOk 5 12 0 = false := by decide

/-- With five days of closure before, the race itself may be closed at most ten days. -/
theorem long_race_outlasts_closure (e after : Nat) (h : closureOk 5 e after = true) : e ≤ 10 := by
  simp only [closureOk, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- § 40-313(c): partial obstruction may start up to 60 days ahead, twelve times
as long as closure. -/
example : obstructionOk 60 15 = true ∧ obstructionOk 61 0 = false ∧ closureOk 6 0 0 = false := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def wellsFineCategory : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 40-282(d): does the monitoring-well article govern 'public \
    health and sanitation' under Local Government Code § 54.001(b)(1), so that a fine of \
    up to $2,000 a day is within the state ceiling?"
  assumed := "Not decided; the fine is written out as the ordinance states it."

theorem wellsFineCategory_settled : Settled wellsFineCategory := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch40VendingWellsRacing
