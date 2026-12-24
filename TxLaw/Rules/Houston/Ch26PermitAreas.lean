import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 26, Articles VI, XI and XII: permit parking areas

Written from the printed code (Supplement No. 92): residential parking permit
areas (Article VI, §§ 26-291 to 26-347), parking benefit districts (Article
XI, §§ 26-701 to 26-756) and the community parking program (Article XII,
§§ 26-761 to 26-788). The three articles share a pattern: an area, permits for
the people in it, an offense for parking without one, defenses for utility,
government, emergency and delivery vehicles, and revocation after three
violations.

1. **Types** – a survey of curbside spaces, a building, a permit holder.
2. **The text** – eligibility of an area (§§ 26-291, 26-311 to 26-316), permit
   counts and terms (§§ 26-341 to 26-347, 26-721 to 26-726, 26-781 to 26-787),
   offenses and defenses, revocation, revenue splits (§§ 26-714, 26-752, 26-755),
   the advisory committees (§§ 26-742 to 26-745, 26-753, 26-756).
3. **Statements and proofs.**

Findings, each stated as a theorem:

* **Buildings over 125 units are in neither class.** Article XII's "residential"
  is eight or fewer dwelling units and "multi-family" is "between nine and 125",
  and "resident" is defined only through those two, so a tenant of a 200-unit
  tower in a community parking program area is not a "resident" and cannot get
  a resident permit (`tower_tenant_is_not_a_resident`).
* **Zone 1's delivery defense cannot apply.** § 26-764(4) excuses a delivery or
  service vehicle doing business "at a residence or business establishment in a
  parking benefit district"; Zone 1 of the community parking program (Montrose
  to Graustark, I-69 to Bissonnet) lies in none of the three parking benefit
  districts (Washington Avenue, Museum Park, Midtown), so that defense never
  applies there (`zone1_loses_delivery_defense`). The words were carried over
  from § 26-729. The utility defense, § 26-764(1), survives through its first
  limb ("in actual use in the construction, operation, removal or repair of
  utility property"); only its second limb ("authorized work in a parking
  benefit district") is lost.
* **§ 26-745 counts meetings over a period that no longer exists.** The
  Washington Avenue committee "shall meet not less than five times during the
  period provided in section 26-711", but § 26-711 as amended in 2019 states no
  period, only that council may modify or terminate the district
  (`section_26_711_states_no_period`).
* **Half a permit.** § 26-781(a) caps permits in an ordinary multi-family
  building at ".5 permits multiplied by the total number of dwelling units";
  for an odd count that is a fraction, and nothing says how to round
  (`odd_building_cap_is_fractional`). Article VIII's rounding rule (§ 26-491)
  governs parking spaces there, not permits.
* **Museum Park's $524,000 threshold** can be read as allocating everything once
  it is passed, or only the excess (`museum_park_threshold_readings`).
* **The survey thresholds compose:** more than 60 percent occupancy and at least
  25 percent commuters among the occupied together mean commuters fill more than
  15 percent of all spaces (`commuters_over_15_percent`).
* **The designation dates**: the Museum Park and Midtown periods end on
  17 June 2021 and 3 October 2023 (`museum_park_period_ends`,
  `midtown_period_ends`).

Not modelled: the descriptive criteria of § 26-314(3)–(11) (judgments), the
contents of notices and applications, the zone boundaries (as data, not as
geometry). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch26PermitAreas

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The towing authority § 26-298 invokes, and the state laws creating the
management districts of § 26-701. -/
def cites : List (Code × String) := [(.OC, "2308.354"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["26-291", "26-292", "26-293", "26-294", "26-295", "26-296", "26-298", "26-311", "26-312",
   "26-314", "26-315", "26-316", "26-318", "26-341", "26-342", "26-344", "26-346", "26-347",
   "26-701", "26-702", "26-705", "26-706", "26-711", "26-713", "26-714", "26-715", "26-721", "26-722",
   "26-723", "26-724", "26-726", "26-728", "26-729", "26-742", "26-743", "26-745", "26-751",
   "26-752", "26-753", "26-754", "26-755", "26-756", "26-761", "26-762", "26-763", "26-764",
   "26-765", "26-772", "26-781", "26-782", "26-783", "26-784", "26-785", "26-787"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- A § 26-313 parking survey. -/
structure Survey where
  /-- legal curbside spaces in the proposed area -/
  spaces : Nat
  /-- occupied by motor vehicles -/
  occupied : Nat
  /-- occupied by commuter vehicles in the peak hour -/
  commuters : Nat
  deriving DecidableEq, Repr

/-- The kinds of area that issue permits. -/
inductive Area where
  /-- a residential parking permit area; each has its own number -/
  | rpp (area : Nat)
  | washingtonAve | museumPark | midtown
  | zone1 | zone2 | zone3
  deriving DecidableEq, Repr

/-- The three parking benefit districts (§§ 26-711, 26-751, 26-754). -/
def Area.isBenefitDistrict : Area → Bool
  | .washingtonAve | .museumPark | .midtown => true
  | _ => false

/-! ## 2. The text -/

/-! ### Article VI: residential parking permit areas -/

/-- § 26-291 "Residential means ... single-family homes, duplexes, condominiums
and apartment complexes with eight or fewer units ... Hotels, suites hotels,
motels, apartment complexes with nine or more units, boardinghouses and day care
centers shall not be considered to be residential." -/
def residentialVI (units : Nat) (hotelEtc : Bool) : Bool := decide (units ≤ 8) && !hotelEtc

/-- § 26-291 "Residential area means a contiguous area ... abutted by
residential property occupying at least 75 percent of the front footage along
the blockface, exclusive of vacant property that is not restricted ... to
residential use." Feet of frontage. -/
def residentialArea (residentialFeet countedFeet : Nat) : Bool :=
  decide (75 * countedFeet ≤ 100 * residentialFeet)

/-- § 26-291: "the parking official can consider a street of 500 feet in length
or greater to be two blockfaces of approximately equal length for purposes of
this article if requested by the applicants". -/
def mayBeTwoBlockfaces (streetFeet : Nat) (applicantsRequested : Bool) : Bool :=
  decide (500 ≤ streetFeet) && applicantsRequested

#guard !mayBeTwoBlockfaces 600 false && mayBeTwoBlockfaces 500 true && !mayBeTwoBlockfaces 499 true

/-- § 26-291 "Curbside parking space means 20 linear feet of curb, excluding
those portions of the curb where the parking of any motor vehicle is not
permitted." Spaces on a curb of `feet` legal feet. -/
def curbsideSpaces (feet : Nat) : Nat := feet / 20

/-- § 26-311(a): a "chronic commuter parking problem ... shall not mean parking
for events which by their nature are expected to occur on a frequency of less
than once every two weeks". Days between events. -/
def eventsCount (daysBetween : Nat) : Bool := daysBetween ≤ 14

/-- § 26-311(c), § 26-715: areas "within 1,000 feet outside of the boundary of
the Washington Avenue Corridor" may be designated though not a residential area. -/
def nearWashingtonAve (feet : Nat) : Bool := feet ≤ 1000

/-- § 26-312(a): "the parking official shall not consider a request ... of the
same block or street more than once in any consecutive 12-month period". § 1-2:
"month" means a calendar month; `last` is the day of the request last
considered. -/
def requestConsidered (last : Option Day) (today : Day) : Bool :=
  match last with
  | none => true
  | some d => plusMonths d 12 ≤ today

/-- § 26-314(1)–(2): "The total number of curbside parking spaces occupied by
motor vehicles at the minimum must exceed 60 percent" of the spaces, and "The
total number ... occupied by commuter vehicles during any one-hour period must
equal or exceed 25 percent of the total number ... occupied by motor
vehicles". -/
def surveyEligible (s : Survey) : Bool :=
  decide (60 * s.spaces < 100 * s.occupied) && decide (25 * s.occupied ≤ 100 * s.commuters)

/-- § 26-315: for applications after or pending on 19 October 2005, regulations
"shall not prohibit commuter vehicle parking along the portion of the blockface
on which a nonresidential property faces". -/
def mayRestrictFrontage (residentialFrontage : Bool) : Bool := residentialFrontage

/-- § 26-316(b)–(c): notice by mail "no less than 15 days before" the hearing,
to occupants and owners "within, and within 200 feet of," the area; published
"at least 10 days prior". -/
def hearingNoticeOk (mailDaysBefore paperDaysBefore : Nat) : Bool :=
  15 ≤ mailDaysBefore && 10 ≤ paperDaysBefore

def withinNoticeRadius (feet : Nat) : Bool := feet ≤ 200

/-- § 26-318: "Designation ... shall be effective 60 days after passage of the
motion"; § 26-772(b) the same for a community parking program area. -/
def effectiveDay (passed : Nat) : Nat := passed + 60

/-- The permits of Article VI. -/
inductive PermitVI where
  | residential | visitor | serviceProvider | oneDay
  deriving DecidableEq, Repr

/-- § 26-344(a): "Residential Unit No limit for vehicles registered to RPP
address; Visitor 4; Service Provider 2; 100 One-Day (24-Hour) Visitor".
`none` is no limit. -/
def allowedAnnually : PermitVI → Option Nat
  | .residential => none
  | .visitor => some 4
  | .serviceProvider => some 2
  | .oneDay => some 100

/-- §§ 26-341(b), 26-342(a)–(b): residential, visitor and service provider
permits are valid "one year from ... issuance"; a one-day permit "for one 24-hour
period". The hours a permit issued on `issued` runs; the year is a calendar year
(§ 1-2). **A choice:** a year from 29 February ends on 28 February, as
`plusYears` counts. -/
def validHours (p : PermitVI) (issued : Day) : Nat :=
  match p with
  | .oneDay => 24
  | _ => daysBetween issued (plusYears issued 1) * 24

/- The year from 1 March 2027 takes in 29 February 2028 and is 366 days. -/
example : validHours .residential (date 2027 3 1) = 366 * 24 ∧
    validHours .visitor (date 2028 3 1) = 365 * 24 ∧
    validHours .oneDay (date 2027 3 1) = 24 := by decide

/-- § 26-291 "Resident means the owner or tenant of residential property in a
residential area or the tenant of an apartment complex with not more than eight
units". -/
def residentVI (ownerOrTenant : Bool) : Bool := ownerOrTenant

/-- § 26-341(a), (c): a resident gets one residential permit per vehicle if no
unresolved citations exist, but "No residential permit shall be issued for a
motor vehicle whose owner or principal operator does not reside within the
designated residential parking permit area." -/
def residentialPermitIssues (ownerOrTenant livesThere unresolved : Bool) : Bool :=
  residentVI ownerOrTenant && livesThere && !unresolved

/-- § 26-342: visitor and service provider permits go to "any resident", with no
residence requirement. -/
def visitorPermitIssues (ownerOrTenant : Bool) : Bool := residentVI ownerOrTenant

/-- Who may violate a permit area's restriction, and why they may be excused. -/
structure Exempt where
  /-- utility vehicle "in actual use in the construction, operation, removal or
  repair of utility property or facilities" -/
  utilityWorkHere : Bool
  /-- clearly identified government vehicle on official business -/
  government : Bool
  /-- not parked while the operator works at his customary office (§ 26-295(2)
  only) -/
  awayFromOffice : Bool
  emergency : Bool
  deliveryHere : Bool
  /-- utility vehicle "engaged in authorized work" (in the designated area,
  § 26-295(1); in a parking benefit district, §§ 26-729(1), 26-764(1)) -/
  authorizedWork : Bool := false
  deriving DecidableEq, Repr

/-- § 26-295: affirmative defenses to an Article VI violation. -/
def defense26_295 (e : Exempt) : Bool :=
  e.utilityWorkHere || e.authorizedWork || (e.government && e.awayFromOffice) || e.emergency ||
    e.deliveryHere

/-- § 26-293(a): parking without a permit "in a curbside parking space on any
day or during any hours for which commuter vehicle parking is prohibited by one
or more official signs", less the § 26-295 defenses. -/
def offense26_293 (restrictedNow displaysPermit : Bool) (e : Exempt) : Bool :=
  restrictedNow && !displaysPermit && !defense26_295 e

/-- § 26-294 (and §§ 26-724, 26-785): revoke after "three or more violations ...
within any one year period". Days of adjudicated violations; is there a period of
one calendar year (§ 1-2), starting on one of them, holding three? -/
def mustRevoke (days : List Day) : Bool :=
  days.any fun d => decide (3 ≤ (days.filter fun e => d ≤ e && e < plusYears d 1).length)

/- The year from 1 March 2027 is 366 days and ends on 29 February 2028. -/
#guard mustRevoke [date 2027 3 1, date 2027 6 1, date 2028 2 29]

/-- § 26-341(b): "no permit that has been revoked ... shall be reissued for a
period of two years from the date of such revocation" (so too §§ 26-723(a),
26-784(a)–(b)). § 1-2:
"year" means a calendar year, so the period is 731 days when it takes in a
29 February. -/
def reissuable (revoked today : Day) : Bool := plusYears revoked 2 ≤ today

#guard !reissuable (date 2027 3 1) (date 2029 2 28) && reissuable (date 2027 3 1) (date 2029 3 1)

/-- § 26-346: a residential permit must be "permanently adhered" (else "not ...
a valid permit"), a visitor or service permit hung from the mirror, unless the
official accepts a plate number on file. Article VI only; §§ 26-726 and 26-787
are `presumedNoPermit`. -/
def displayValid (p : PermitVI) (adhered hung plateOnFile : Bool) : Bool :=
  plateOnFile || match p with
    | .residential => adhered
    | _ => hung

/-- §§ 26-726, 26-787: a permit must be "conspicuously displayed", and "Any
failure to display a permit shall create a presumption that no permit exists".
Only § 26-787 (community parking program) lets the official "accept a valid
license plate number on file ... in lieu of affixing or hanging a permit";
§ 26-726 (benefit districts) has no such exception. Neither says how the permit
is fixed. -/
def presumedNoPermit (communityProgram displayed plateOnFile : Bool) : Bool :=
  !displayed && !(communityProgram && plateOnFile)

#guard presumedNoPermit false false true && !presumedNoPermit true false true

/-- §§ 26-292, 26-702, 26-762 (and §§ 26-347(a), 26-723(d), 26-784(e)): a permit
"does not excuse compliance with any other provisions of state law or this Code
relating to parking". §§ 26-292 and 26-702 list "parking meter payment, 'no
parking' signs and restricted parking for persons with disabilities"; § 26-762
lists "tow-away zone" signs in place of meter payment, and in a community parking
program a permit does excuse the meter fee (§ 26-763(a), `offense26_763`).
Parking on a permit is lawful only where the permit covers the place and time and
every other rule is met. -/
def permitParkingLawful (permitCovers otherRulesMet : Bool) : Bool := permitCovers && otherRulesMet

/- §§ 26-296, 26-705, 26-765: "To the extent of any inconsistency, the more
restrictive provision shall govern." Two time limits, in minutes: the shorter
governs (`Common.controllingCeiling`, as § 1-2 "Generally" also says). -/

/-- § 26-298: a parking compliance officer or police designee "may authorize the
towing of a vehicle parked in violation of this chapter". § 26-706 grants the
same officers that power for "a tow-away zone restricted to parking by permit
only in violation of this article" and takes nothing away: "The authority
granted by this article is cumulative of the powers granted by this chapter"
(§ 26-705). So any violation of chapter 26 will do, in a benefit district or
not. § 26-298 acts "Pursuant to Texas Occupations Code Section 2308.354(a)",
and § 2308.354(c) says that subsection "does not apply to a vehicle owned by an
electric, gas, water, or telecommunications utility while the vehicle is parked
for the purpose of conducting work on a facility of the utility that is located
below, above, or adjacent to the street". -/
def towable (chapterViolation : Bool) (utilityOwned atWorkOnFacility : Bool := false) : Bool :=
  chapterViolation && !(utilityOwned && atWorkOnFacility)

#guard !towable true true true && towable true true false && towable true false true

/-- §§ 26-722, 26-783: permit vehicles "may park in a designated area restricted
to permit parking ... during the days and times as established by the traffic
engineer"; § 26-347(d) (and §§ 26-723(g), 26-784(h)): "valid only in the ...
area for which it is issued". -/
def permitCovers (issuedFor parkedIn : Area) (designatedNow : Bool) : Bool :=
  decide (issuedFor = parkedIn) && designatedNow

#guard !permitCovers (.rpp 1) (.rpp 2) true && permitCovers (.rpp 1) (.rpp 1) true

/-! ### Article XI: parking benefit districts -/

/-- § 26-713(a): notice "Within ten days following the effective date of
designation" to owners and occupants within the district and "within 500 feet
outside of the boundary". -/
def benefitNoticeOk (daysAfter feetOutside : Nat) : Bool := daysAfter ≤ 10 && feetOutside ≤ 500

/-- § 26-714(b)–(d): revenue "shall be first expended to defray the total
administrative costs"; "Sixty percent of fees and revenues in excess of the
total administrative costs shall be applied to the projects ... The remaining
funds shall be deposited in the ParkHouston special revenue fund." -/
def toProjects (revenue admin : Cents) : Cents := (revenue - admin) * 60 / 100
def toParkHouston (revenue admin : Cents) : Cents := (revenue - admin) - toProjects revenue admin

/-- § 26-714(d): "The threshold amount of net revenue ... that must be generated
before a project may be initiated is $100,000.00." -/
def projectMayStart (revenue admin : Cents) : Bool := dollars 100_000 ≤ revenue - admin

/-- § 26-714(b): administrative costs are shared "in proportion to the total
combined fees and revenue generated by or deposited into each respectively for
the previous year". The district's share. -/
def districtAdminShare (admin districtRev fundRev : Cents) : Cents :=
  admin * districtRev / (districtRev + fundRev)

/-- § 26-752(a): Museum Park revenues "shall be allocated to the parking benefit
district after the threshold amount of gross revenue ... exceeds $524,000.00
annually". Read as all of it once the threshold is passed. -/
def museumAllocatedAll (gross : Cents) : Cents := if dollars 524_000 < gross then gross else 0

/-- The same, read as only the excess over the threshold. -/
def museumAllocatedExcess (gross : Cents) : Cents := gross - dollars 524_000

/-- § 26-755(a): Midtown meter revenue "between the hours of 6:00 p.m. and 2:00
a.m." goes to the district. Minute of the day. -/
def midtownHours (m : Nat) : Bool := inWindow (hm 18 0) (hm 2 0) m

/-- § 26-721: "no more than one parking benefit district permit for each
residential address or business establishment". -/
def benefitPermits (addresses : Nat) : Nat := addresses

/-- § 26-729: defenses to § 26-728(a); unlike § 26-295(2) the government
vehicle need not be away from the operator's office. -/
def defense26_729 (e : Exempt) : Bool :=
  e.utilityWorkHere || e.authorizedWork || e.government || e.emergency || e.deliveryHere

/-- § 26-728(a): parking "without a permit in a designated parking area in a
parking benefit district on any day or during any hours for which parking is
allowed only by permit". -/
def offense26_728 (permitOnlyNow displays : Bool) (e : Exempt) : Bool :=
  permitOnlyNow && !displays && !defense26_729 e

/-- § 26-742(a)–(b): the Washington Avenue committee has "no less than five and
no more than nine regular members and five nonvoting ex officio members";
regular members are at least 18 and "A majority of the regular members shall be
business owners." -/
def committeeOk (regular businessOwners : Nat) (allAdults : Bool) : Bool :=
  decide (5 ≤ regular ∧ regular ≤ 9) && decide (regular < 2 * businessOwners) && allAdults

/-- § 26-745(b): "A majority of the regular members ... shall constitute a
quorum ... in the event of a vacancy ..., a majority of the remaining regular
members". -/
def quorum (filledSeats present : Nat) : Bool := filledSeats < 2 * present

/-- § 26-745(c): "Three successive unexcused absences ... shall automatically
terminate membership". -/
def membershipEnds (successiveUnexcused : Nat) : Bool := 3 ≤ successiveUnexcused

/-- § 26-753(b): Museum Park: 5–9 regular members, "A majority ... shall be
representatives of the Museum Park Super Neighborhood, with at least one ...
from the executive committee", and "At least one ... from the Houston Museum
District Association"; regular members are "at least 18 years of age" (that each
is a Museum Park business owner or resident with an interest is assumed). **A
choice:** one member may represent both the Super Neighborhood and the
Association; the text does not say they are different people. -/
def museumCommitteeOk (regular superNbhd execCmte museumAssn : Nat) (allAdults : Bool) : Bool :=
  decide (5 ≤ regular ∧ regular ≤ 9) && decide (regular < 2 * superNbhd) &&
    decide (superNbhd ≤ regular) && decide (1 ≤ execCmte ∧ execCmte ≤ superNbhd) &&
    decide (1 ≤ museumAssn ∧ museumAssn ≤ regular) && allAdults

#guard museumCommitteeOk 5 5 1 1 true && !museumCommitteeOk 5 3 1 1 false

/-- § 26-756(b): Midtown: 5–9 regular members; "A majority ... shall be business
or commercial property owners in Midtown or their designees, with at least one
member being a representative from the executive committee of the Midtown Super
Neighborhood." The executive-committee member may or may not be one of the
majority; the text does not say. Regular members are "at least 18 years of
age". -/
def midtownCommitteeOk (regular owners execCmte : Nat) (allAdults : Bool) : Bool :=
  decide (5 ≤ regular ∧ regular ≤ 9) && decide (regular < 2 * owners) && decide (1 ≤ execCmte) &&
    decide (owners ≤ regular ∧ execCmte ≤ regular) && allAdults

#guard !midtownCommitteeOk 5 3 1 false

/-- § 26-743(a): after the first period, members are appointed "for a term of two
years", calendar years (§ 1-2). The anniversary the term of a member appointed
on `appointed` runs to (28 February for a 29 February appointment, as
`plusYears` counts). -/
def laterTermEnds (appointed : Day) : Day := plusYears appointed 2

/- The two years from 1 March 2027 are 731 days. -/
example : laterTermEnds (date 2027 3 1) = date 2029 3 1 := by decide

/-- §§ 26-751(a), 26-754(a): a district designated "for a period ending on the
180th day following the first anniversary of the effective date of its
designation". Unlike `Common.periodEnd` (n days from an event, with the § 1-2
Sunday extension), a fixed end date with no extension. -/
def districtPeriodEnd (y m d : Nat) : Day := (date (y + 1) m d).plus 180

/-- The period, if any, that § 26-711 (as amended by Ord. No. 2019-1015) states
for the Washington Avenue district: (a) designates it, (b) lets council modify
or terminate it. No period. -/
def section26_711Period : Option Nat := none

/-! ### Article XII: community parking program -/

/-- § 26-761 "Residential means ... apartment complexes with eight or fewer
dwelling units"; "Multi-family means ... an aggregate of between nine and 125
dwelling units". "Hotels, suites hotels, motels, boardinghouses and day care
centers shall not be considered to be residential." -/
def residentialXII (units : Nat) (hotelEtc : Bool := false) : Bool :=
  decide (units ≤ 8) && !hotelEtc
def multiFamily (units : Nat) : Bool := decide (9 ≤ units ∧ units ≤ 125)

/-- § 26-761 "Resident means the owner or tenant of residential property or a
dwelling unit in a multi-family property." -/
def residentXII (units : Nat) (hotelEtc : Bool := false) : Bool :=
  residentialXII units hotelEtc || multiFamily units

#guard !residentialXII 6 true && !residentXII 6 true && residentXII 6

/-- The kind of building for § 26-781(a). -/
inductive Building where
  | residential
  /-- multi-family built before 23 May 1989 with no off-street parking -/
  | oldNoParking
  | multiFamily
  /-- subject to transit-oriented development rules or a parking variance -/
  | todOrVariance
  deriving DecidableEq, Repr

/-- § 26-781(a): "Residential buildings 3 permits per address/dwelling unit";
pre-1989 multi-family with no off-street parking "2 permits per dwelling unit";
other multi-family "1 permit per dwelling unit but total permits issued to
residents in a given building cannot exceed .5 permits multiplied by the total
number of dwelling units"; TOD or variance buildings "are not eligible".
The building's cap, in half-permits (so ".5 × units" is exact). -/
def buildingCapHalves (b : Building) (units : Nat) : Nat :=
  match b with
  | .residential => 2 * 3 * units
  | .oldNoParking => 2 * 2 * units
  | .multiFamily => units
  | .todOrVariance => 0

/-- **A choice:** the cap in whole permits rounds down (a half permit cannot
be issued). -/
def buildingCap (b : Building) (units : Nat) : Nat := buildingCapHalves b units / 2

/-- § 26-782(a): business permits are only for businesses "located within a
community parking program area designated as Zone 1 or Zone 2". -/
def businessPermitZone : Area → Bool
  | .zone1 | .zone2 => true
  | _ => false

/-- § 26-784(a)–(b): a resident permit is valid "one year", a business permit
"30 days" from issuance. The days a permit issued on `issued` runs; the year is
a calendar year (§ 1-2). -/
def cppValidDays (business : Bool) (issued : Day) : Nat :=
  if business then 30 else daysBetween issued (plusYears issued 1)

/-- § 26-764: defenses to § 26-763(b) only. (1) a utility vehicle "in actual use
in the construction, operation, removal or repair of utility property or
facilities or engaged in authorized work in a parking benefit district"
(`utilityWorkHere` is the first limb, which needs no district; `authorizedWork`
is the second, which does); (2) government
business; (3) emergency vehicle; (4) delivery "to conduct business at a
residence or business establishment in a parking benefit district". The words
"in a parking benefit district" are read as written; `inDistrict` says whether
the place is in one (Zones 2 and 3 overlap the Museum Park and Midtown
districts; Zone 1 does not). -/
def defense26_764 (inDistrict : Bool) (e : Exempt) : Bool :=
  e.utilityWorkHere || (e.authorizedWork && inDistrict) || e.government || e.emergency ||
    (e.deliveryHere && inDistrict)

#guard defense26_764 true ⟨false, false, false, false, false, true⟩
#guard !defense26_764 false ⟨false, false, false, false, false, true⟩
#guard defense26_295 ⟨false, false, false, false, false, true⟩
#guard defense26_729 ⟨false, false, false, false, false, true⟩

/-- § 26-763(a)–(b): at a metered space during meter hours, a permit or the
meter fee; under a time-limit sign, a permit; with § 26-764's defenses for (b)
only. -/
def offense26_763 (inDistrict : Bool) (metered running paid overTime displays : Bool) (e : Exempt) :
    Bool :=
  (metered && running && !displays && !paid) ||
    (overTime && !displays && !defense26_764 inDistrict e)

/-! ## 3. Statements and proofs -/

/-- More than 60 percent occupancy and at least a quarter commuters among the
occupied: commuters fill more than 15 percent of all spaces. -/
theorem commuters_over_15_percent (s : Survey) (h : surveyEligible s = true) :
    15 * s.spaces < 100 * s.commuters := by
  simp only [surveyEligible, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- 100 spaces, 61 occupied, 16 by commuters: eligible; 60 occupied: not. -/
example : surveyEligible ⟨100, 61, 16⟩ = true ∧ surveyEligible ⟨100, 60, 60⟩ = false ∧
    surveyEligible ⟨100, 80, 19⟩ = false := by decide

/-- 75 percent residential frontage is enough; 74 is not. -/
example : residentialArea 75 100 = true ∧ residentialArea 74 100 = false := by decide

/-- 59 feet of legal curb make two curbside spaces. -/
example : curbsideSpaces 59 = 2 := by decide

/-- An owner of a home in the area who lives elsewhere is a "resident" and gets
visitor permits, but no residential permit for his own car. -/
theorem absentee_owner :
    visitorPermitIssues true = true ∧ residentialPermitIssues true false false = false := by decide

/-- Permit counts per unit per year. -/
example : allowedAnnually .visitor = some 4 ∧ allowedAnnually .oneDay = some 100 ∧
    allowedAnnually .residential = none := by decide

/-- Three violations within a year mean revocation; three spread over two years
do not. -/
example : mustRevoke [date 2027 1 1, date 2027 4 10, date 2027 12 31] = true ∧
    mustRevoke [date 2027 1 1, date 2027 7 19, date 2028 2 4] = false := by decide

/-- A revoked permit returns no sooner than two years later. -/
example : reissuable (date 2026 12 1) (date 2028 11 30) = false ∧
    reissuable (date 2026 12 1) (date 2028 12 1) = true := by decide

/-- A delivery truck serving a house in the area is excused under § 26-295; a
government car parked at its driver's own office is not. -/
example : offense26_293 true false ⟨false, false, false, false, true, false⟩ = false ∧
    offense26_293 true false ⟨false, true, false, false, false, false⟩ = true := by decide

/-- The same government car is excused in a parking benefit district, which
drops the office condition. -/
example : offense26_728 true false ⟨false, true, false, false, false, false⟩ = false := by decide

/-- A Washington Avenue permit is no good in Midtown, and no permit cures a
"no parking" sign. -/
example : permitCovers .washingtonAve .midtown true = false ∧
    permitParkingLawful (permitCovers (.rpp 1) (.rpp 1) true) false = false := by decide

/-- A two-hour sign and a one-hour sign: one hour governs. -/
example : controllingCeiling 120 60 = 60 := by decide

/-- Any violation of the chapter is towable under § 26-298, in a tow-away zone
or not (a utility's own vehicle at work excepted); lawful parking is not. -/
example : towable true = true ∧ towable false = false := by decide

/-- Washington Avenue: $500,000 of revenue, $200,000 of costs: $180,000 to
projects, $120,000 to ParkHouston, and a project may start. -/
example : toProjects 500_000_00 200_000_00 = 180_000_00 ∧ toParkHouston 500_000_00 200_000_00 = 120_000_00 ∧
    projectMayStart 500_000_00 200_000_00 = true := by decide

/-- The split adds up: projects plus ParkHouston is the whole net revenue. -/
theorem split_adds_up (r a : Cents) : toProjects r a + toParkHouston r a = r - a := by
  simp only [toParkHouston]
  have : toProjects r a ≤ r - a := by simp only [toProjects, Cents] at *; omega
  simp only [Cents] at *
  omega

/-- Net revenue of $99,999.99 cannot start a project. -/
example : projectMayStart 199_999_99 100_000_00 = false := by decide

/-- Museum Park at $600,000 gross: all $600,000 or only $76,000, by reading. -/
theorem museum_park_threshold_readings :
    museumAllocatedAll 600_000_00 = 600_000_00 ∧ museumAllocatedExcess 600_000_00 = 76_000_00 := by
  decide

/-- At exactly $524,000 neither reading allocates anything. -/
example : museumAllocatedAll 524_000_00 = 0 ∧ museumAllocatedExcess 524_000_00 = 0 := by decide

/-- Midtown keeps 6 p.m. to 2 a.m. meter money, not noon. -/
example : midtownHours (19 * 60) = true ∧ midtownHours 60 = true ∧ midtownHours (12 * 60) = false := by
  decide

/-- The Museum Park period ends 17 June 2021; Midtown's 3 October 2023. -/
theorem museum_park_period_ends : (districtPeriodEnd 2019 12 19).ymd = (2021, 6, 17) := by decide
theorem midtown_period_ends : (districtPeriodEnd 2022 4 6).ymd = (2023, 10, 3) := by decide

/-- § 26-711 states no period for § 26-745(a) to count meetings over. -/
theorem section_26_711_states_no_period : section26_711Period = none := rfl

/-- The smallest Museum Park committee works: five members, three from the
super neighborhood (one on its executive committee), one from the museum
district association. Two from the super neighborhood are no majority of
five. -/
example : museumCommitteeOk 5 3 1 1 true = true ∧ museumCommitteeOk 5 2 1 1 true = false := by
  decide

/-- A Midtown committee of five: three owners and one executive-committee
member is enough. -/
example : midtownCommitteeOk 5 3 1 true = true ∧ midtownCommitteeOk 5 2 1 true = false := by
  decide

/-- A Washington Avenue committee of nine needs five business owners. -/
example : committeeOk 9 5 true = true ∧ committeeOk 9 4 true = false := by decide

/-- With one of nine seats vacant, four of the eight remaining are not a
quorum; five are. -/
example : quorum 8 4 = false ∧ quorum 8 5 = true := by decide

/-- A 200-unit tower is neither residential nor multi-family, so its tenants
are not residents under § 26-761. -/
theorem tower_tenant_is_not_a_resident : residentXII 200 = false ∧ residentXII 125 = true := by decide

/-- Exactly the buildings over 125 units fall out. -/
theorem resident_gap (u : Nat) : residentXII u = false ↔ 125 < u := by
  simp only [residentXII, residentialXII, multiFamily, Bool.not_false, Bool.and_true,
    Bool.or_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- A 9-unit ordinary multi-family building: 4.5 permits by the text, 4 by the
rounding-down choice. -/
theorem odd_building_cap_is_fractional :
    buildingCapHalves .multiFamily 9 = 9 ∧ buildingCap .multiFamily 9 = 4 := by decide

/-- A duplex unit gets 3 permits; a TOD building none. -/
example : buildingCap .residential 1 = 3 ∧ buildingCap .todOrVariance 50 = 0 ∧
    buildingCap .oldNoParking 10 = 20 := by decide

/-- Zone 3 has no business permits. -/
example : businessPermitZone .zone3 = false ∧ businessPermitZone .zone1 = true := by decide

/-- Zone 1 lies in no parking benefit district, so a delivery van overstaying
a time limit there has no § 26-764 defense; at a place in a district it would.
A utility crew repairing a line has the defense anywhere; one on other
authorized work has it only in a district. -/
theorem zone1_loses_delivery_defense :
    let van : Exempt := ⟨false, false, false, false, true, false⟩
    let crew : Exempt := ⟨true, false, false, false, false, false⟩
    let other : Exempt := ⟨false, false, false, false, false, true⟩
    defense26_764 false van = false ∧ defense26_764 true van = true ∧
      defense26_764 false crew = true ∧ defense26_764 false other = false ∧
      defense26_764 true other = true := by decide

/-- § 26-764 defends only time-limit violations: an ambulance at an unpaid meter
in a program area has no Article XII defense. -/
example : offense26_763 false true true false false false ⟨false, false, false, true, false, false⟩ = true := by
  decide

/-- A business permit runs 30 days; a resident permit a calendar year, 366 days
when it takes in 29 February 2028. -/
example : cppValidDays true (date 2027 3 1) = 30 ∧ cppValidDays false (date 2027 3 1) = 366 := by
  decide

/-- Designation is effective 60 days after passage. -/
example : effectiveDay 0 = 60 := by decide

/-- A renewed request for the same block 365 days later, over 29 February 2028,
is still inside the twelve months. -/
example : requestConsidered (some (date 2027 3 1)) (date 2028 2 29) = false ∧
    requestConsidered (some (date 2027 3 1)) (date 2028 3 1) = true ∧
    requestConsidered none (date 2028 3 1) = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def halfPermit : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-781(a): when '.5 permits multiplied by the total number of \
    dwelling units' is a fraction, is the building cap rounded up or down?"
  assumed := "Rounded down (`buildingCap`); the text is silent."

def museumThreshold : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-752(a): once Museum Park's gross revenue exceeds $524,000 in \
    a year, is all revenue allocated to the district or only the excess?"
  assumed := "Both readings modelled (`museumAllocatedAll`, `museumAllocatedExcess`)."

def zone1Defenses : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-764(4): does 'in a parking benefit district' mean 'in a \
    community parking program area', so that delivery and service vehicles in Zone 1 are \
    excused?"
  assumed := "Read as written (`defense26_764`), Zone 1 has no delivery defense."

def museumDualMember : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-753(b): may one regular member of the Museum Park committee \
    count both as a Super Neighborhood representative and as the Museum District Association \
    representative?"
  assumed := "Yes (`museumCommitteeOk`); the text does not require different people."

def leapDayPermit : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-341(b): when does a permit 'valid for one year from its date \
    of issuance' on 29 February end?"
  assumed := "On 28 February of the next year, as `plusYears` counts (`validHours`)."

theorem leapDayPermit_settled : Settled leapDayPermit := sorry
theorem museumDualMember_settled : Settled museumDualMember := sorry
theorem halfPermit_settled : Settled halfPermit := sorry
theorem museumThreshold_settled : Settled museumThreshold := sorry
theorem zone1Defenses_settled : Settled zone1Defenses := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch26PermitAreas
