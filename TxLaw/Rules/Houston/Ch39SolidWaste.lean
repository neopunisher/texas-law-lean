import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 39: solid waste and litter control

Written from the printed code (Supplement No. 92; Chapter 39 as restated by
Ord. No. 2026-0516, Exh. C, 6-10-2026), in three passes:

1. **Types** – weekdays and seconds of the day, sizes in sixteenths of an
   inch, weights in pounds, money in cents, calendar days.
2. **The text, section by section** – the § 39-1 definitions the rules use;
   the offenses of §§ 39-2, 39-3 and the penalties of §§ 39-4, 39-118, 39-155;
   the Clean City Commission's size and terms (§§ 39-32, 39-33, 39-37);
   eligibility and limits of city collection (§§ 39-48 to 39-82); hauler and
   bulk-container markings (§§ 39-96, 39-97); downtown placement (§ 39-99);
   screening of bulk containers (§§ 39-101 to 39-103); the commercial
   franchise and its 4 % fee (§§ 39-111 to 39-118); tires (§§ 39-151 to 39-186).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Junk may go out a week early, garbage only the evening before.**
  "Basic garbage collection service" includes junk collection (§ 39-1), and
  § 39-65(e) bars placing materials "for basic garbage collection service"
  before 6 p.m. of the day preceding; § 39-77(d) allows junk from 6 p.m. of
  "the Friday next preceding" the junk day. For a Wednesday junk day,
  material put out on Sunday breaks one and keeps the other
  (`junk_window_conflict`). Read as the specific rule controlling the general,
  § 39-77(d) governs junk. Its own window runs from 6 hours (Saturday) to
  150 hours (Friday) before the collection day (`junk_window_hours`).
* **Downtown, the early-morning collection hours cannot be used.** § 39-99(3)
  permits collection "at all hours except between 7:00 a.m. and 2:00 p.m.";
  but (4)a. bars placing out "earlier than 2:00 p.m. on the day of collection".
  Read by the calendar day, every lawful collection is at or after 2 p.m.
  (`cbd_collection_after_two`), so the hours from midnight to 7 a.m. are never
  usable, and (4)b.'s "no later than 7:00 a.m." is implied by the four-hour
  limit (`cbd_seven_am_redundant`). Read as the operating night, both work
  (`CaseLaw.cbdDayOfCollection`).
* **No time to bring the cart back.** § 39-65(e) makes it unlawful to "allow to
  remain any materials at the curbline" after the crew passes; if an emptied
  container is "materials", every customer at work is in violation the moment
  the truck passes (`CaseLaw.emptyContainerIsMaterial`).
* **The 50-pound limit and the 90-gallon cart.** § 39-61(a)(5) bars any
  container whose combined weight "exceeds 50 pounds", and the city's own
  automated container holds up to 90 gallons (§ 39-1); filled with anything
  weighing a pound a gallon or more, it breaks the limit whatever it weighs
  empty (`full_cart_overweight`). Read as written for hand-lifted containers,
  it would not reach the carts (`CaseLaw.fiftyPoundsAndCarts`).
* **A three-inch limb** is not "tree waste" (more than three inches) and cannot
  be bundled (less than three inches), §§ 39-1, 39-76; it can still be bagged
  (`three_inch_limb`).
* **Two containers for persons with disabilities, three for others.** A
  residential customer may have one container plus two extra (§ 39-62(a)(1a)),
  but on the § 39-80 service no more than two are collected
  (`disability_service_leaves_one`).
* **"Over the age of 65"** leaves out a customer who is exactly 65
  (§ 39-62(a)(3)) (`sixty_five_not_over`).
* **The seat count leaves no room for the officials.** § 39-32: at most 50
  members; 11 district, 5 at-large and "Up to 34" numbered seats make exactly
  50, so with the three ex officio members either they sit in numbered seats or
  no more than 31 numbered seats can ever be filled (`commission_count`). The
  "up to" keeps this from breaking the cap. If they sit in numbered seats,
  § 39-33(1)–(2) (expiry on February 1 of even or odd years) and (6) (tenure in
  office) both govern their terms; (6), the specific rule, controls.
* **Numbered terms have no length.** § 39-33(1)–(2) say only that the terms
  expire "on February first of even-numbered years" (odd), not which one; a
  member appointed in March 2025 to an even seat could serve 11 months or
  nearly three years (`numbered_term_length_open`).
* **One truck or none in the permit fee.** § 39-156 charges a fee "for each
  permit (includes one truck) ... and for each additional truck"; § 39-176(c)
  requires "a fee for each truck described in an application". Three trucks
  cost two truck fees or three (`truck_fee_readings_differ`).
* **Registrations have no issuance standard.** § 39-177(a) says when the officer
  "shall issue a permit"; nothing says when a tire-facility registration is
  issued or refused, though § 39-177(c) gives both a one-year life
  (`registration_has_no_refusal_ground`).
* **Strict liability above $500.** § 39-77(f) says it is no defense that a
  person acted "without a culpable mental state", but § 39-4 fines reach
  $2,000; Penal Code § 6.02(f) forbids a municipal ordinance to dispense with a
  culpable mental state for an offense punishable by a fine above the Class C
  maximum (§ 12.23, $500) (`strict_liability_over_class_c`). Houston's own
  § 1-6(b) points the way out: a Code offense fined above $500 that prescribes
  no mental state requires that the person "acted with knowledge"; read with
  § 6.02(f), § 39-77(f) gives way to that, or the fine is held to $500.
* **The central business district runs "northeasterly"** from US 59 along
  I-45 in § 39-1, where §§ 26-2, 40-351, 42-1 and 46-1 say "northwesterly"
  (`cbd_bearing_differs`). The boundary follows the named centerline of
  I-45 either way, and a named monument controls a stated course, so the
  area is very likely the same; the word is still different.
* **The $2,000 fines fit state caps** only under one of the exceptions to the
  $500 cap in Local Government Code § 54.001(b): $2,000 for fire safety, zoning,
  or public health and sanitation other than the dumping of refuse, $4,000 for
  the dumping of refuse (`chapter_fines_fit_health_cap`).

Choices, each marked "**A choice:**" where made.

Not modelled: the purposes and offices (§§ 39-16 to 39-18, 39-30, 39-34 to
39-36, 39-38, 39-39), the rules the chief solid waste officer promulgates
(§ 39-50(a)–(b)), the accounting of fees (§ 39-67), state-law enforcement
(§§ 39-95(a), 39-154; of § 39-95(b) only the council authorization), the revocation hearing (§§ 39-182 to 39-184), and
judgment standards, which are Bool inputs: "not unduly prohibitive",
"suitable", "reasonable basis". A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch39SolidWaste

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- State law the chapter cites or rests on: the downtown management district
(§ 39-1), the Litter Abatement Act (§ 39-95), industrial solid waste and
municipal solid waste (§§ 39-111, 39-172), records offenses (§ 39-180), the
state cap on ordinance fines, and the culpable-mental-state rule for ordinances. -/
def cites : List (Code × String) :=
  [(.LG, "376.001"), (.HS, "365.011"), (.HS, "361.003"), (.PE, "37.10"),
   (.LG, "54.001"), (.PE, "6.02"), (.PE, "12.23")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["39-1", "39-2", "39-3", "39-4", "39-5", "39-32", "39-33", "39-37", "39-48", "39-49",
   "39-50", "39-61", "39-62", "39-63", "39-64", "39-65", "39-66", "39-76", "39-77",
   "39-78", "39-80", "39-81", "39-82", "39-95", "39-96", "39-97", "39-98", "39-99",
   "39-101", "39-102", "39-103", "39-111", "39-112", "39-113", "39-116", "39-117",
   "39-118", "39-151", "39-152", "39-153", "39-155", "39-156", "39-171", "39-172",
   "39-173", "39-174", "39-175", "39-176", "39-177", "39-178", "39-179", "39-180",
   "39-181", "39-185", "39-186"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-! Seconds since midnight are Common's `hms` (`hms 18 0 0` is 6 p.m.);
seconds in a day, Common's `secondsPerDay`. -/

/-- Days back from `d` to "the Friday next preceding" it (§ 39-77(d)).
"Preceding" excludes the day itself, so from a Friday it is a week. -/
def Weekday.backToFriday : Weekday → Nat
  | .saturday => 1 | .sunday => 2 | .monday => 3 | .tuesday => 4
  | .wednesday => 5 | .thursday => 6 | .friday => 7

/-- Lengths in sixteenths of an inch, so 3/8 inch is `6`. -/
abbrev Sixteenths := Nat

/-- `inches n` in sixteenths. -/
def inches (n : Nat) : Sixteenths := 16 * n

/-! ## 2. The text -/

/-! ### § 39-1 definitions the rules use -/

/-- § 39-1 "Automated service container means a city-issued rolling, molded
plastic container ... capable of holding not more than 90 gallons". -/
def cartMaxGallons : Nat := 90

/-- § 39-1 "One-way container" and "Biodegradable bag": "a capacity of not
more than 35 gallons". -/
def bagMaxGallons : Nat := 35

/-- § 39-1 "Personal reusable container ... not exceeding 50 pounds total
weight when full." -/
def personalContainerOk (poundsFull : Nat) (sharpEdges : Bool) : Bool :=
  poundsFull ≤ 50 && !sharpEdges

/-- § 39-1 "Residential unit means any occupied structure within the city limits
of the city devoted to single-family residential use", including "each
apartment in an apartment project or community containing eight or fewer
individual units"; not a hotel, motel or boarding-house unit. The structure
kinds it names must still be occupied, in the city and so devoted. -/
inductive Structure where
  | house | duplex | condo | townhouse | manufactured
  | apartmentProject (units : Nat)
  | hotelOrBoarding
  deriving DecidableEq, Repr

def residentialUnit (s : Structure) (occupied : Bool := true) (withinCity : Bool := true)
    (singleFamilyUse : Bool := true) : Bool :=
  occupied && withinCity && singleFamilyUse &&
    match s with
    | .apartmentProject n => n ≤ 8
    | .hotelOrBoarding => false
    | _ => true

/-- § 39-1 "Tree waste means tree limbs, branches, and trunks greater than
three inches in diameter." -/
def treeWaste (diameter : Sixteenths) : Bool := inches 3 < diameter

/-- § 39-1 "Curbline ... shall include the area three feet beyond said
imaginary line on the residence side". Distance in feet from the pavement edge,
toward the residence. -/
def atCurbline (feetFromPavementEdge : Nat) : Bool := feetFromPavementEdge ≤ 3

/-- § 39-1 "Rubbish or trash": noncombustible materials are those that "will
not burn at ordinary incinerator temperatures (1,600 degrees Fahrenheit to
1,800 degrees Fahrenheit)". -/
def incineratorRangeF : Nat × Nat := (1_600, 1_800)

/-- The first bearing of the central business district boundary, from the
intersection of US 59 and I-45 along I-45. -/
inductive Bearing where
  | northeasterly | northwesterly
  deriving DecidableEq, Repr

/-- § 39-1 "thence in a northeasterly and northerly direction along the
centerline of I.H. 45"; §§ 26-2, 40-351, 42-1 and 46-1 "thence in a
northwesterly and northerly direction". -/
def cbdFirstBearing : String → Bearing
  | "39-1" => .northeasterly
  | _ => .northwesterly

/-! ### Offenses and penalties: §§ 39-2 to 39-5 -/

/-- § 39-2(a): to "intentionally, knowingly or recklessly handle, scavenge
from, disturb, or remove any contents" of a container placed for collection;
not "trash receptacles that are clearly intended for the general public's use"
in parks or rights-of-way. (b) defense: the accused placed it, or is a city
agent or employee. -/
structure Scavenging where
  culpable : Bool
  placedForCollection : Bool
  publicReceptacle : Bool
  accusedPlacedIt : Bool
  cityAgent : Bool

def scavengingOffense (f : Scavenging) : Bool :=
  f.culpable && f.placedForCollection && !f.publicReceptacle &&
    !(f.accusedPlacedIt || f.cityAgent)

/-- § 39-3: "Any deposit which does not conform in all respects with the
provisions set forth in this chapter shall constitute an unlawful deposit of
litter". **A choice:** "any deposit" reaches private property too, as § 39-1
"Litter" does ("on public or private property"); the section's first sentence
speaks only of public places (`CaseLaw.litterOnPrivateProperty`). -/
def unlawfulLitter (conformsInAllRespects : Bool) : Bool :=
  !conformsInAllRespects

/-- § 39-4(a): "upon first conviction by a fine of not less than $50.00 nor
more than $2,000.00 and upon each subsequent conviction by a fine of not less
than $250.00 nor more than $2,000.00". -/
def generalFineRange (priorConvictions : Nat) : Cents × Cents :=
  if priorConvictions = 0 then (dollars 50, dollars 2_000) else (dollars 250, dollars 2_000)

/-- § 39-4(a): "Each day that any violation continues shall be punishable as a
separate offense." Highest total for a violation lasting `days` days. -/
def generalMaxTotal (days : Nat) : Cents := perDay (dollars 2_000) days

/-- § 39-118(b): franchise article, "not less than $150.00 nor more than
$500.00 for each violation". -/
def franchiseFineRange : Cents × Cents := (dollars 150, dollars 500)

/-- § 39-155: tire article, "not less than $250.00 nor more than $2,000.00, and
each day that any violation continues shall constitute a separate offense". -/
def tireFineRange : Cents × Cents := (dollars 250, dollars 2_000)

/-- § 39-4(a): "To the extent that any conduct in violation of this chapter also
constitutes a violation of state penal laws, then it shall be punishable as
provided in the applicable state law." `none`: the state law, not this chapter,
sets the punishment. -/
def generalPenalty (priorConvictions : Nat) (alsoStateOffense : Bool) : Option (Cents × Cents) :=
  if alsoStateOffense then none else some (generalFineRange priorConvictions)

/-- § 39-155: "provided, however, that an offense provided in this article which
also constitutes an offense under state law shall be punishable as provided in
the applicable state law." `none` as above. -/
def tirePenalty (alsoStateOffense : Bool) : Option (Cents × Cents) :=
  if alsoStateOffense then none else some tireFineRange

/-- § 39-118(b)'s franchise fine, under the same § 39-4(a) proviso, which reaches
"any conduct in violation of this chapter". `none` as above. -/
def franchisePenalty (alsoStateOffense : Bool) : Option (Cents × Cents) :=
  if alsoStateOffense then none else some franchiseFineRange

/-! Houston § 1-6(a)'s general $500 penalty is Common's `generalFineCap`. -/

/-- Two of the three tiers of Local Government Code § 54.001(b): $2,000 for rules
on "fire safety, zoning, or public health and sanitation, other than the dumping
of refuse", otherwise $500. Not the whole subsection: a rule that "governs the
dumping of refuse" may go to $4,000, the tier Common's `stateCap` has and this
leaves out. -/
def stateCapHealthOrOther (healthOrSanitation : Bool) : Cents :=
  if healthOrSanitation then dollars 2_000 else dollars 500

/-!

§ 39-5: "To the extent of inconsistency between the provisions of this
chapter and any other ordinance of the city, the more restrictive shall apply."
For two numeric ceilings, the lower: Common's `controllingCeiling`, the § 1-2
rule § 39-5 repeats. -/

/-- Penal Code § 6.02(f): an ordinance may not dispense with a culpable mental
state for an offense whose fine exceeds the § 12.23 maximum. -/
-- Not Common's `knowledgeRequired` (§ 1-6(b)): Penal Code § 6.02(f), `≤` the Class C cap, no mental-state input.
def mayDispenseWithMentalState (maxFineAmount : Cents) : Bool :=
  maxFineAmount ≤ dollars (maxFine .classC)

/-! ### The Clean City Commission: §§ 39-32, 39-33, 39-37 -/

/-- § 39-32: "not more than 50 members"; "Eleven members shall be designated as
district members"; "Five members ... at-large"; "Up to 34 members ... for
positions numbered 1 through 34"; and one each the chief solid waste officer,
the director of public health and the director of Houston Public Works. -/
def commissionCap : Nat := 50
def districtSeats : Nat := 11
def atLargeSeats : Nat := 5
def numberedSeatsMax : Nat := 34
def exOfficio : Nat := 3
/-- § 39-32: "up to 11 persons who do not reside within the city". -/
def nonresidentsMax : Nat := 11

/-- § 39-33(3)–(4): district and at-large terms "expire on February first of
the second year following the year of their appointment". The expiry year. -/
def districtExpiryYear (appointedYear : Nat) : Nat := appointedYear + 2

/-- § 39-33(1)–(2), read as the *first* February 1 of the right parity after
appointment. Months 1–12; appointment on (year, month). An appointment in
January, before the 1st has passed, is not modelled. -/
def numberedExpiryFirst (even : Bool) (year _month : Nat) : Nat :=
  let y := year + 1
  if (y % 2 == 0) == even then y else y + 1

/-- The same, read as a two-year term: the second such February 1. -/
def numberedExpirySecond (even : Bool) (year month : Nat) : Nat :=
  numberedExpiryFirst even year month + 2

/-- § 39-37: a report "each quarter, during the months of January, April,
July and October". -/
def reportMonths : List Nat := [1, 4, 7, 10]

/-! ### Who the city serves: §§ 39-48, 39-49, 39-63 -/

/-- § 39-48: "Except as otherwise provided in this article", service "only to
eligible residential units"; "only within the city limits"; save
council-approved contracts. The article otherwise provides, in § 39-49, for a
nonresidential unit granted service under § 39-49(b) (automated and extra
capacity service only). -/
def cityServes (residentialEligible withinCity councilContract : Bool)
    (nonresidentialGranted : Bool := false) : Bool :=
  ((residentialEligible || nonresidentialGranted) && withinCity) || councilContract

/-- § 39-49(b): a nonresidential unit gets service only if the officer finds
"all of the following": (1) cost "not unduly prohibitive", (2) "immediately
adjacent to existing established residential routes", (3) capacity, (4) public
convenience, (5) written permission to inspect, (6) "not a medically-related
facility". The judgment findings are Bool inputs. -/
structure NonresidentialApp where
  costNotProhibitive : Bool
  adjacentToRoute : Bool
  cityHasCapacity : Bool
  publicConvenience : Bool
  inspectionPermission : Bool
  medicalFacility : Bool

def nonresidentialQualifies (a : NonresidentialApp) : Bool :=
  a.costNotProhibitive && a.adjacentToRoute && a.cityHasCapacity &&
    a.publicConvenience && a.inspectionPermission && !a.medicalFacility

/-- § 39-49(d): "not more than three automated service containers" per
collection day for a nonresidential unit. -/
def nonresidentialContainerMax : Nat := 3

/-- § 39-49(e): appeal "within 30 days of receipt" of the written denial. -/
def nonresidentialAppealDays : Nat := 30

/-- § 39-63: eligibility for basic garbage collection service. -/
structure Development where
  abutsPublicStreet : Bool
  /-- private streets, permanent access easements or shared driveways -/
  privateAccess : Bool
  units : Nat
  /-- at least one unit abuts a public street with direct access -/
  oneUnitOnPublicStreet : Bool
  /-- feet of frontage on a public street, not counting the driveway -/
  frontageFeet : Nat
  /-- distinct 5 ft by 5 ft container areas meeting § 39-63(2)b.[2]–[5] -/
  containerSquares : Nat
  squaresConform : Bool

/-- § 39-63(2): "25 residential units or less", one unit on a public street,
and either a. "at least ten feet of frontage on a public street ... for each
residential unit", or b. "two distinct five-foot by five-foot square areas for
each residential unit", conforming. -/
def privateDevelopmentEligible (d : Development) : Bool :=
  d.privateAccess && d.units ≤ 25 && d.oneUnitOnPublicStreet &&
    (10 * d.units ≤ d.frontageFeet || (2 * d.units ≤ d.containerSquares && d.squaresConform))

/-- § 39-63(1)–(2) together. -/
def eligible (d : Development) : Bool :=
  if d.privateAccess then privateDevelopmentEligible d else d.abutsPublicStreet

/-! ### What is collected and how: §§ 39-50, 39-61, 39-62 -/

/-- § 39-50(c): collectors "shall not accept any materials that are not
authorized", and for a mixed lot "may refuse the entire lot". -/
def mayRefuseLot (anyUnauthorized : Bool) : Bool := anyUnauthorized

/-- § 39-50(e): the division takes construction or tree debris only if
"generated by work performed by the residents", not by contractors. -/
def bulkyDebrisCollected (byResidents : Bool) : Bool := byResidents

/-- § 39-61(a): a container that may not be placed for collection. -/
structure Container where
  closesEffectively : Bool
  lidFits : Bool
  deteriorated : Bool
  yardBagUnbound : Bool
  /-- combined weight of contents and container, pounds -/
  pounds : Nat
  /-- pet feces not "wrapped separately and securely to avoid spillage" -/
  unwrappedPetFeces : Bool
  /-- pet feces placed so that the odor is offensive to collection crews or the
  public -/
  offensivePetOdor : Bool := false

/-- § 39-61(a)(6): pet feces are excused only if "wrapped separately and
securely ..., and placed so that its odor is not offensive". -/
def nonconforming (c : Container) : Bool :=
  !c.closesEffectively || !c.lidFits || c.deteriorated || c.yardBagUnbound ||
    50 < c.pounds || c.unwrappedPetFeces || c.offensivePetOdor

/-- § 39-62(a)(1a): "up to two additional automated service containers", each
"for a minimum service period of 12 months"; with the one supplied under
(a)(1)a., at most three. -/
def residentialCartsMax : Nat := 1 + 2
def extraCapacityMinMonths : Nat := 12

/-- § 39-62(a)(2): free replacement if damaged by collectors or lost in a
declared disaster or a flood the mayor has waived fees for. -/
def freeReplacement (damagedByCity declaredDisaster waivedFlood : Bool) : Bool :=
  damagedByCity || declaredDisaster || waivedFlood

/-- § 39-62(a)(3): routine-wear replacement "not more frequently than once every
ten years", and "a second replacement within the same time period at a reduced
cost only" for "a senior citizen over the age of 65" or a § 39-80 enrollee.
Years since the last free replacement, and the reduced-cost replacements had
since it. `none`: no free or reduced-cost replacement under (a)(3). -/
def wearReplacement (yearsSinceLast age : Nat) (disabilityEnrolled : Bool)
    (reducedSinceFree : Nat := 0) : Option String :=
  if 10 ≤ yearsSinceLast then some "free"
  else if (65 < age || disabilityEnrolled) && reducedSinceFree = 0 then some "delivery fee only"
  else none

/-- § 39-62(g): equipment must be stored where it is not visible from the
adjacent public street, "except while placed for collection"; defense: no
such location exists. -/
def storageOffense (visibleFromStreet placedForCollection noHiddenPlace : Bool) : Bool :=
  visibleFromStreet && !placedForCollection && !noHiddenPlace

/-! ### Sponsorship agreements: § 39-64 -/

/-- § 39-64(b): the officer approves, but council must approve an agreement
requiring city payment in a year above the Charter Art. II § 19a amount. -/
def councilMustApprove (annualPayment charterLimit : Nat) : Bool := charterLimit < annualPayment

/-- § 39-64(e): agreements end June 30 and expire unless notice to extend is
received "at least sixty days prior to the termination date". With Houston
§ 1-2's computation of time (the day of notice not counted, the last day
counted), the last good day is 60 days before June 30. -/
def extensionNoticeTimely (year : Nat) (received : Day) : Bool :=
  received.n + 60 ≤ (date year 6 30).n

/-! ### Placement: §§ 39-65, 39-77 -/

/-- § 39-65(e): materials for basic collection may go out no earlier than
"6:00 p.m. of the day preceding" the collection day. Seconds before midnight
starting the collection day that placement is allowed: 6 hours. -/
def basicWindowSeconds : Nat := secondsPerDay - hms 18 0 0

/-- § 39-65(e): collection "shall commence at 7:00 a.m.". -/
def collectionStarts : Nat := hms 7 0 0

/-- § 39-77(d): junk and tree waste no earlier than "6:00 p.m. of the Friday
next preceding" the scheduled day. Seconds before midnight of the collection day. -/
def junkWindowSeconds (d : Weekday) : Nat :=
  (Weekday.backToFriday d - 1) * secondsPerDay + (secondsPerDay - hms 18 0 0)

/-- § 39-65(e) applied to junk (junk is "basic garbage collection service" by
§ 39-1): placing `secondsBefore` seconds before the collection day's midnight
is too early. -/
def tooEarlyBasic (secondsBefore : Nat) : Bool := basicWindowSeconds < secondsBefore

/-- § 39-77(d): too early for junk. -/
def tooEarlyJunk (d : Weekday) (secondsBefore : Nat) : Bool :=
  junkWindowSeconds d < secondsBefore

/-- § 39-77(e): a property found in violation of (d) "shall be prima facie
evidence that the current record owner or occupant of the property committed
such offense". Evidence, not guilt. -/
def junkPrimaFacie (foundInViolation recordOwnerOrOccupant : Bool) : Bool :=
  foundInViolation && recordOwnerOrOccupant

/-- § 39-77(e): "It is a defense to prosecution under subsection (d) ... that the
property owner or occupant can name and identify the person who committed the
offense." -/
def junkDefense (ownerOrOccupant canIdentifyOffender : Bool) : Bool :=
  ownerOrOccupant && canIdentifyOffender

/-- § 39-65(f): alley collection needs a majority of abutting residents and an
alley with "a paved surface at least 16 feet in width", no overhang "lower than
a height of 13 feet six inches", a "minimum turning radius of 35 feet", and no
obstruction. Lengths in inches. -/
structure Alley where
  favoring : Nat
  abutting : Nat
  widthIn : Nat
  clearanceIn : Nat
  turningRadiusIn : Nat
  obstructed : Bool
  /-- the surface measured by `widthIn` is paved -/
  paved : Bool := true

def alleyQualifies (a : Alley) : Bool :=
  a.abutting < 2 * a.favoring && 16 * 12 ≤ a.widthIn && 13 * 12 + 6 ≤ a.clearanceIn &&
    35 * 12 ≤ a.turningRadiusIn && !a.obstructed && a.paved

/-- § 39-66: extra capacity for persons not water customers is billed in advance. -/
def billedInAdvance (waterCustomer : Bool) : Bool := !waterCustomer

/-! ### Yard waste, junk, dead animals: §§ 39-76 to 39-82 -/

/-- § 39-76: "bundles not heavier than 50 pounds and not more than four feet
in length nor 18 inches in diameter", of trimmings "having a diameter of less
than three inches"; "No person shall place more than four bundles". -/
structure Bundle where
  pounds : Nat
  lengthIn : Nat
  bundleDiameterIn : Nat
  largestLimb : Sixteenths

def bundleOk (b : Bundle) : Bool :=
  b.pounds ≤ 50 && b.lengthIn ≤ 48 && b.bundleDiameterIn ≤ 18 && b.largestLimb < inches 3

def bundlesPerDayMax : Nat := 4

/-- § 39-77(b): "no more than eight cubic yards (216 cubic feet)". -/
def junkMaxCuYd : Nat := 8
def junkMaxCuFt : Nat := 216

/-- § 39-78(a)–(b): requests "between 8:00 a.m. and 5:00 p.m."; free for a
small animal, the fee schedule's fee for a large one, but none for "animals of
unknown ownership". **A choice:** "between" includes both ends. -/
def deadAnimalRequestOk (s : Nat) : Bool := hms 8 0 0 ≤ s && s ≤ hms 17 0 0

def deadAnimalFeeCharged (large ownerKnown : Bool) : Bool := large && ownerKnown

/-- § 39-80: on-property collection for a person with a disability: written
request, a disability preventing curbside placement, physician's documentation,
sole resident (or all residents qualify), and "No more than two automated
service containers ... on any collection day". -/
def disabilityContainersMax : Nat := 2

def disabilityServiceEligible (written preventsCurbside physicianDoc allResidentsQualify : Bool) :
    Bool :=
  written && preventsCurbside && physicianDoc && allResidentsQualify

/-- § 39-81: a written request "not less than 21 days prior to the anticipated
cleanup date", by a non-profit or civic organization; containers delivered
Friday and collected Monday. -/
def adoptRequestTimely (received cleanup : Day) : Bool := received.n + 21 ≤ cleanup.n

/-- § 39-82: "No person may utilize depository sites more than four times per month." -/
def depositoryUsesOk (usesThisMonth : Nat) : Bool := usesThisMonth ≤ 4

/-! ### Enforcement and markings: §§ 39-95 to 39-98 -/

/-- § 39-95(b): "Prior to the institution of suit, the legal department shall
refer the health officer's request to the city council for authorization". -/
def maySueUnderStateAct (councilAuthorized : Bool) : Bool := councilAuthorized

/-- § 39-96(a)–(c): a solid-waste vehicle on a public street without the
hauler's name and number; defenses: (b)(1) "two cubic yards of solid waste or
less", (b)(2) through-traffic, (c)(1) a political subdivision's vehicle that "is
marked in compliance with the law applicable to" its vehicles, (c)(2) a vehicle
that state or federal law requires to be marked or posted differently and that
"is marked or posted in compliance therewith". -/
structure HaulerVehicle where
  marked : Bool
  /-- cargo in cubic feet -/
  cargoCuFt : Nat
  throughTraffic : Bool
  /-- marked as (c)(1) or (c)(2) describes; public ownership alone is not enough -/
  markedUnderOtherLaw : Bool

def haulerOffense (v : HaulerVehicle) : Bool :=
  !v.marked && !(v.cargoCuFt ≤ 2 * 27 || v.throughTraffic || v.markedUnderOtherLaw)

/-- § 39-96(d): letters "not less than three inches in height having a brush
stroke not less than three-eighths inch"; § 39-97(b): on bulk containers, "not
less than two and one-fourth inches", same stroke. -/
def letteringOk (onVehicle : Bool) (height stroke : Sixteenths) : Bool :=
  (if onVehicle then inches 3 ≤ height else 36 ≤ height) && 6 ≤ stroke

/-- § 39-98: collection "at least one time per week or more frequently if
required to prevent ... any hazard to public health or public nuisance"
(a Bool input). Days between collections. -/
def ownerScheduleOk (daysBetween : Nat) (moreNeeded : Bool) : Bool :=
  daysBetween ≤ 7 && !moreNeeded

/-! ### Downtown placement: § 39-99

Time runs in seconds from midnight starting the day *before* the collection
day, so the collection day is `[secondsPerDay, 2 * secondsPerDay)`. -/

/-- A downtown collection: when the receptacle went out, was collected, and
was taken back in, and whether that was "immediately after collection" (the
text does not define "immediately"). -/
structure CbdPickup where
  placed : Nat
  collected : Nat
  removed : Nat
  removedImmediately : Bool

/-- § 39-99(3)–(4), the calendar-day reading. -/
def cbdLawful (p : CbdPickup) : Bool :=
  -- the collection is on the collection day
  secondsPerDay ≤ p.collected && p.collected < 2 * secondsPerDay &&
  -- (3) "at all hours except between 7:00 a.m. and 2:00 p.m."
  !(hms 7 0 0 < p.collected % secondsPerDay && p.collected % secondsPerDay < hms 14 0 0) &&
  -- (4)a. "not ... earlier than 2:00 p.m. on the day of collection"
  secondsPerDay + hms 14 0 0 ≤ p.placed &&
  p.placed ≤ p.collected && p.collected ≤ p.removed &&
  -- (4)b. "for more than four hours"
  p.removed - p.placed ≤ hms 4 0 0 &&
  -- (4)b. removed "no later than 7:00 a.m." (the next morning)
  p.removed ≤ 2 * secondsPerDay + hms 7 0 0 &&
  -- (4)a. "the receptacles shall be removed immediately after collection"
  p.removedImmediately

/-- § 39-99(1)b.: plastic bags of "a minimum film thickness of two mils";
(2) cardboard "tied in bundles not exceeding four feet"; (4)c. placed "at the
curbline of a public street in front of or adjacent to the premises", leaving "a
five foot minimum width corridor"; (4)d. not "adjacent to or in a parking meter
zone or a commercial vehicle loading zone or within five feet of any
crosswalk", so exactly five feet is too close. Whole feet. -/
def cbdReceptacleOk (bagMils bundleFeet corridorFeet feetFromCrosswalk : Nat)
    (atCurblineByPremises atMeterOrLoadingZone : Bool) : Bool :=
  2 ≤ bagMils && bundleFeet ≤ 4 && 5 ≤ corridorFeet && 5 < feetFromCrosswalk &&
    atCurblineByPremises && !atMeterOrLoadingZone

/-! ### Screening of bulk containers: §§ 39-101 to 39-103 -/

/-- § 39-101: "new developments ... for which plans are submitted after
February 25, 2023, other than single-family residences, are located within the
city, and are not serviced by the division". -/
def newDevelopment (plansSubmitted : Day) (singleFamily servicedByCity : Bool)
    (withinCity : Bool := true) : Bool :=
  date 2023 2 25 < plansSubmitted && !singleFamily && withinCity && !servicedByCity

/-- § 39-101(d)–(e): an eight-foot solid fence between a service area and
abutting residential property; six feet between a building and a public street
(none if inside the building). Feet. -/
def requiredFenceFeet (besideResidential betweenBuildingAndStreet insideBuilding : Bool) : Nat :=
  if insideBuilding then 0
  else max (if besideResidential then 8 else 0) (if betweenBuildingAndStreet then 6 else 0)

/-- § 39-101 scope ("This article shall apply to all new developments"),
its duties, the § 39-102 offenses and (b) defenses, and § 39-103 schools. -/
structure ScreeningFacts where
  /-- a new development under § 39-101 (`newDevelopment`) -/
  newDev : Bool
  /-- visible under § 39-101(a)–(b): a service drive or a service area behind or
  beside a building is not -/
  visibleFromStreet : Bool
  construction : Bool
  cityCleanup : Bool
  recyclablesOnly : Bool
  noSpace : Bool
  wouldBreakOtherCode : Bool
  schoolProperty : Bool
  /-- in a service area between a building and an abutting residential property -/
  besideResidential : Bool := false
  /-- between a building and a public street -/
  betweenBuildingAndStreet : Bool := false
  insideBuilding : Bool := false
  /-- height of the solid fence or screen between the property line and the
  container, feet -/
  residentialFenceFeet : Nat := 0
  /-- height of the solid fence screening it from the public street, feet -/
  streetFenceFeet : Nat := 0
  /-- the service area or container, with screening, is on the required site plan -/
  onSitePlan : Bool := true
  onPrivateProperty : Bool := true
  /-- permission of "the owner or person in charge of the property", first obtained -/
  ownerPermission : Bool := true

/-- § 39-101: (a) not visible; (d) an eight-foot fence beside residential
property, visible or not; (e) a six-foot fence toward the street; and the site
plan. Failing one is failing "to comply with section 39-101" (§ 39-102(a)(1))
or to "maintain screening" ((a)(3)). -/
def fails39101 (f : ScreeningFacts) : Bool :=
  f.visibleFromStreet ||
    f.residentialFenceFeet < requiredFenceFeet f.besideResidential false f.insideBuilding ||
    f.streetFenceFeet < requiredFenceFeet false f.betweenBuildingAndStreet f.insideBuilding ||
    !f.onSitePlan

/-- § 39-102(a)(1)–(3), with the (b) defenses and § 39-103. (a)(2) is placing a
container "on private property without first obtaining the permission of the
owner or person in charge". **A choice:** § 39-101's "This article shall apply
to all new developments" limits (a)(2) too
(`CaseLaw.screeningPermissionScope`). -/
def screeningOffense (f : ScreeningFacts) : Bool :=
  f.newDev && !f.schoolProperty &&
    (fails39101 f || (f.onPrivateProperty && !f.ownerPermission)) &&
    !(f.construction || f.cityCleanup || f.recyclablesOnly || f.noSpace || f.wouldBreakOtherCode)

/-! ### Commercial solid waste franchise: §§ 39-111 to 39-118 -/

/-- §§ 39-111 to 39-113: a "commercial solid waste operator", one who collects,
hauls, or transports "for a fee", needs a franchise to haul from commercial
properties in the city, unless municipally owned or under city contract. -/
def franchiseOffense (commercialProperty franchised cityOwnedOrContract : Bool)
    (forFee : Bool := true) : Bool :=
  forFee && commercialProperty && !franchised && !cityOwnedOrContract

/-- § 39-116: "an annual franchise fee equal to four percent of the operator's
gross revenues". Cents. -/
def franchiseFee (grossCents : Cents) : Cents := grossCents * 4 / 100

/-- § 39-116: "payable quarterly, within 45 days of the close of the calendar
quarter". The last day to pay. -/
def franchiseDue (quarterEnd : Day) : Day := ⟨quarterEnd.n + 45⟩

/-- § 39-117(a): "a decal at least five inches by six inches". -/
def decalOk (a b : Nat) : Bool := (5 ≤ a && 6 ≤ b) || (6 ≤ a && 5 ≤ b)

/-- § 39-118(c): a decal citation "shall be dismissed upon proof that the
required decals were affixed ... within five business days". -/
def decalCitationDismissed (businessDaysToAffix : Nat) : Bool := businessDaysToAffix ≤ 5

/-! ### Tires: §§ 39-151 to 39-186 -/

/-- § 39-151 "Scrap tire": "a tire that a tire generator has rendered unusable";
or one unusable because of tread "less than one-sixteenth inch deep",
separation, or exposed cords; not pieces "one quarter or less the size of the
whole tire" (`shreddedExcluded`). Tread in 1/32 inch. -/
def scrapTire (treadThirtySeconds : Nat) (separation exposedCords : Bool)
    (renderedUnusableByGenerator : Bool := false) : Bool :=
  renderedUnusableByGenerator || treadThirtySeconds < 2 || separation || exposedCords

def shreddedExcluded (pieceNum pieceDen : Nat) : Bool := 4 * pieceNum ≤ pieceDen

/-- § 39-151 "Tire facility": "100 or more tires per year", not governmental. -/
def tireFacility (tiresPerYear : Nat) (governmental : Bool) : Bool :=
  100 ≤ tiresPerYear && !governmental

/-- § 39-152: to "store any tire" so that it "is exposed to the elements of
nature". By § 39-151, "Store" reaches only tires "not for sale or resale as
tires", and a tire mounted and "in service upon or carried as a component spare
part of a vehicle" is not a "Tire". -/
def openStorageOffense (exposed : Bool) (forSaleAsTires : Bool := false)
    (inServiceOrSpare : Bool := false) : Bool :=
  exposed && !forSaleAsTires && !inServiceOrSpare

/-- § 39-153(a), second sentence: tires not "stored in a building or enclosed
container that is capable of being secured" are monitored "at least once every
two weeks" and secured by a steel bar or chain "not less than three-eighths of
one inch" passed through the center and by "locking the bar or chain to a
fixture" (`lockedToFixture`), unless an alternate method is permitted; (d)
defense: an alternate use such as a swing. -/
def outdoorTiresOk (daysBetweenChecks : Nat) (chain : Sixteenths) (alternateMethod : Bool)
    (lockedToFixture : Bool := true) : Bool :=
  daysBetweenChecks ≤ 14 && ((6 ≤ chain && lockedToFixture) || alternateMethod)

/-- § 39-153(a). The first sentence binds "All persons having any tires": "keep
tires secure at all times that" the possessor, agents and employees "are not
physically present" (`present`, `keptSecure`). Outside a securable building or
container the second sentence applies as well, present or not
(`outdoorTiresOk`). (d) defends both. -/
def storageViolation (securableStorage : Bool) (daysBetweenChecks : Nat) (chain : Sixteenths)
    (alternateMethod alternateUse : Bool) (present : Bool := false)
    (keptSecure : Bool := true) (lockedToFixture : Bool := true) : Bool :=
  !alternateUse &&
    ((!present && !keptSecure) ||
      (!securableStorage &&
        !outdoorTiresOk daysBetweenChecks chain alternateMethod lockedToFixture))

/-- § 39-153(c): each theft reported "within five days after the theft or its
discovery". -/
def theftReportTimely (daysAfterDiscovery : Nat) : Bool := daysAfterDiscovery ≤ 5

/-- § 39-156: a fee "for each permit (includes one truck) ... and for each
additional truck". Fee counts for `trucks` trucks, in truck fees. -/
def truckFeesIncluded (trucks : Nat) : Nat := trucks - 1

/-- § 39-176(c): "a fee for each truck described in an application". -/
def truckFeesEach (trucks : Nat) : Nat := trucks

/-- § 39-171: owning or operating a tire facility where tires are stored
without an annual registration. -/
def registrationOffense (facility storesTires registered : Bool) : Bool :=
  facility && storesTires && !registered

/-- § 39-172: transporting tires on a public street without an annual permit;
defenses: "five or fewer tires"; "five percent or less tires by volume" in a
municipal-solid-waste load; through-traffic. -/
def transportOffense (permitted : Bool) (tires : Nat) (tirePercent : Nat) (mswLoad through : Bool) :
    Bool :=
  !permitted && !(tires ≤ 5 || (tirePercent ≤ 5 && mswLoad) || through)

/-- § 39-173: a generator may let tires travel only with a permittee;
§ 39-174: a registrant or permittee may dispose only through a tire disposer. -/
def generatorOffense (carrierIsPermittee : Bool) : Bool := !carrierIsPermittee
def disposalOffense (deliveredToDisposer : Bool) : Bool := !deliveredToDisposer

/-- § 39-175: records "retained for three years from their creation". -/
def recordsMayBeDiscarded (yearsOld : Nat) : Bool := 3 ≤ yearsOld

/-- § 39-177(a): the permit issues unless there is "a reasonable basis to
believe" (1) a statement was incomplete or false, (2) a tire offense "within
the immediately preceding period of three years", (3) a revoked permit in the
same period. Years since; `none` if never. -/
def permitIssues (statementBad : Bool) (yearsSinceOffense yearsSinceRevocation : Option Nat) :
    Bool :=
  !statementBad &&
    (match yearsSinceOffense with | some y => 3 ≤ y | none => true) &&
    (match yearsSinceRevocation with | some y => 3 ≤ y | none => true)

/-- § 39-177(a): nothing in the text refuses a *registration*; modelled as
always issuing. -/
def registrationIssues (_statementBad : Bool) (_yearsSinceOffense _yearsSinceRevocation : Option Nat) :
    Bool := true

/-- § 39-177(c): "valid for one year from the date of issuance unless sooner
revoked". § 1-2: a "year" is a calendar year, so the last day is the
anniversary. **A choice:** from 29 February it is 28 February (`plusYears`, the
month-end count of Gov't Code § 311.014(c)), not 1 March
(`CaseLaw.permitYearFromLeapDay`). -/
def validThrough (issued : Day) : Day := plusYears issued 1

/-- § 39-178(b): changes reported "within ten business days". -/
def changeReportTimely (businessDays : Nat) : Bool := businessDays ≤ 10

/-- § 39-179: a permittee's tires go only in trucks the permit designates, and
"each truck bears the identification plates, stickers or decals"; failure to
"properly display" one is a violation (§ 39-177(b)). -/
def truckOffense (designated : Bool) (platesDisplayed : Bool := true) : Bool :=
  !designated || !platesDisplayed

/-- § 39-180: grounds for revocation, each a "reasonable basis to believe". -/
def revocable (violatedArticle tireLaw penalCh37 truckUsed knownFalse : Bool) : Bool :=
  violatedArticle || tireLaw || penalCh37 || truckUsed || knownFalse

/-- § 39-181: notice "by personal service, by facsimile, or by certified mail,
return receipt requested". No period before the hearing is stated. -/
inductive NoticeBy where
  | personal | fax | certifiedMail | regularMail | email
  deriving DecidableEq, Repr

def noticeMethodOk : NoticeBy → Bool
  | .personal | .fax | .certifiedMail => true
  | _ => false

/-- § 39-185: if a registration or permit "is revoked, suspended or revised by
the hearing officer", no refund "of any part of the registration or permit fee".
`none`: the section says nothing about a refund otherwise. -/
def refundCents (_feePaid : Cents) (revokedSuspendedOrRevised : Bool) : Option Cents :=
  if revokedSuspendedOrRevised then some 0 else none

/-- § 39-186: the permit and plates, stickers or decals are returned on
revocation or suspension. -/
def mustSurrender (revokedOrSuspended : Bool) : Bool := revokedOrSuspended

/-! ## 3. Statements and proofs -/

/-! ### The definitions -/

/-- An apartment in a project of eight units is a residential unit; of nine, not. -/
example : residentialUnit (.apartmentProject 8) = true := by decide
example : residentialUnit (.apartmentProject 9) = false := by decide
/-- A vacant house, a house used as an office, or one outside the city is not. -/
example : residentialUnit .house (occupied := false) = false ∧
    residentialUnit .house (singleFamilyUse := false) = false ∧
    residentialUnit .house (withinCity := false) = false ∧ residentialUnit .house = true := by decide

/-- Loose garbage on a private lot is an unlawful deposit: nothing turns on the
place. -/
example : unlawfulLitter false = true ∧ unlawfulLitter true = false := by decide

/-- Conduct that is also a state offense takes the state penalty. -/
example : generalPenalty 0 true = none ∧ tirePenalty true = none ∧ franchisePenalty true = none ∧
    generalPenalty 0 false = some (dollars 50, dollars 2_000) := by decide

/-- A nonresidential unit granted service under § 39-49 is served, in the city. -/
example : cityServes false true false (nonresidentialGranted := true) = true ∧
    cityServes false false false (nonresidentialGranted := true) = false := by decide

/-- A one-way bag is smaller than an automated cart. -/
example : bagMaxGallons < cartMaxGallons := by decide

/-- § 39-1's central business district runs "northeasterly" along I-45 where
the four other definitions say "northwesterly". -/
theorem cbd_bearing_differs :
    cbdFirstBearing "39-1" = .northeasterly ∧
    (["26-2", "40-351", "42-1", "46-1"].all fun l => cbdFirstBearing l == .northwesterly) = true ∧
    cbdFirstBearing "39-1" ≠ cbdFirstBearing "26-2" := by decide

/-! ### Penalties -/

/-- The first-conviction minimum is the lowest; a later conviction never has a
lower floor, and both share the $2,000 ceiling. -/
theorem general_fine_floors (n : Nat) :
    (generalFineRange 0).1 ≤ (generalFineRange n).1 ∧ (generalFineRange n).2 = dollars 2_000 := by
  cases n <;> simp [generalFineRange, dollars]

/-- Every range in the chapter is a range: its floor is below its ceiling. -/
theorem ranges_consistent (n : Nat) :
    (generalFineRange n).1 ≤ (generalFineRange n).2 ∧
    franchiseFineRange.1 ≤ franchiseFineRange.2 ∧ tireFineRange.1 ≤ tireFineRange.2 := by
  unfold generalFineRange; split <;> decide

/-- A violation continuing three days: up to $6,000. -/
example : generalMaxTotal 3 = dollars 6_000 := by decide

/-- The chapter's $2,000 ceilings fit Local Government Code § 54.001(b) under
its $2,000 tier (public health and sanitation here); under the general $500 cap
they would not, and they exceed Houston's own general penalty. The franchise
fine fits either way. A dumping-of-refuse rule has the $4,000 tier, which
`stateCapHealthOrOther` leaves out (next example). -/
theorem chapter_fines_fit_health_cap :
    (generalFineRange 0).2 ≤ stateCapHealthOrOther true ∧
    ¬ (generalFineRange 0).2 ≤ stateCapHealthOrOther false ∧
    tireFineRange.2 ≤ stateCapHealthOrOther true ∧ generalFineCap < (generalFineRange 0).2 ∧
    franchiseFineRange.2 ≤ stateCapHealthOrOther false := by decide

example : withinStateCap .dumpingRefuse (generalFineRange 0).2 = true ∧
    withinStateCap .zoning (generalFineRange 0).2 = true ∧
    withinStateCap .ordinary (generalFineRange 0).2 = false := by decide

/-- § 39-77(f) dispenses with a culpable mental state, yet § 39-4 fines reach
$2,000; Penal Code § 6.02(f) allows that only up to the Class C $500. -/
theorem strict_liability_over_class_c :
    mayDispenseWithMentalState (generalFineRange 0).2 = false ∧
    mayDispenseWithMentalState (dollars 500) = true := by decide

/-- § 39-5 takes the lower of two ceilings, which is never above either. -/
theorem more_restrictive_le (a b : Nat) :
    controllingCeiling a b ≤ a ∧ controllingCeiling a b ≤ b :=
  ⟨Nat.min_le_left a b, Nat.min_le_right a b⟩

/-- § 39-2: the person who put the bag out commits no offense; a scavenger does. -/
example : scavengingOffense ⟨true, true, false, true, false⟩ = false := by decide
example : scavengingOffense ⟨true, true, false, false, false⟩ = true := by decide
/-- A park trash can is outside § 39-2. -/
example : scavengingOffense ⟨true, true, true, false, false⟩ = false := by decide

/-! ### The commission -/

/-- The named seats fill the cap exactly; with the three officials outside
them, at most 31 numbered seats can be filled. -/
theorem commission_count :
    districtSeats + atLargeSeats + numberedSeatsMax = commissionCap ∧
    commissionCap < districtSeats + atLargeSeats + numberedSeatsMax + exOfficio ∧
    commissionCap - districtSeats - atLargeSeats - exOfficio = 31 := by decide

/-- District and at-large members appointed in 2025 serve to February 1, 2027. -/
example : districtExpiryYear 2025 = 2027 := by decide

/-- § 39-33(1): a member appointed in March 2025 to an even-numbered seat
leaves on February 1, 2026 on one reading and 2028 on another: about 11 months
or nearly three years. -/
theorem numbered_term_length_open :
    numberedExpiryFirst true 2025 3 = 2026 ∧ numberedExpirySecond true 2025 3 = 2028 := by
  decide

/-- The four report months are three months apart. -/
theorem reports_quarterly :
    reportMonths.length = 4 ∧ (reportMonths.zip reportMonths.tail).all (fun (a, b) => b - a == 3) := by
  decide

/-! ### Eligibility -/

/-- A private-street development of 25 units needs 250 feet of frontage or 50
container squares; of 26 units, it is ineligible whatever it has. -/
example : privateDevelopmentEligible ⟨false, true, 25, true, 250, 0, false⟩ = true := by decide
example : privateDevelopmentEligible ⟨false, true, 25, true, 249, 49, true⟩ = false := by decide
example : privateDevelopmentEligible ⟨false, true, 26, true, 10_000, 100, true⟩ = false := by decide

/-- Above 25 units no frontage helps. -/
theorem twenty_five_cap (d : Development) (h : 25 < d.units) :
    privateDevelopmentEligible d = false := by
  simp [privateDevelopmentEligible]; omega

/-- A medical facility never qualifies under § 39-49(b), whatever the findings. -/
theorem medical_never_qualifies (a : NonresidentialApp) (h : a.medicalFacility = true) :
    nonresidentialQualifies a = false := by
  simp [nonresidentialQualifies, h]

/-- Nonresidential and residential customers both top out at three containers. -/
theorem three_containers_each : nonresidentialContainerMax = residentialCartsMax := by decide

/-! ### Containers -/

/-- § 39-61(a)(5): a 90-gallon cart filled with anything weighing at least a
pound a gallon weighs more than 50 pounds, whatever the cart weighs. -/
theorem full_cart_overweight (cartPounds lbPerGallon : Nat) (h : 1 ≤ lbPerGallon)
    (c : Container) (hc : c.pounds = cartPounds + cartMaxGallons * lbPerGallon) :
    nonconforming c = true := by
  have : 50 < c.pounds := by simp [cartMaxGallons] at hc; omega
  simp [nonconforming, this]

/-- Exactly 50 pounds is allowed; 51 is not. -/
example : nonconforming ⟨true, true, false, false, 50, false, false⟩ = false := by decide
example : nonconforming ⟨true, true, false, false, 51, false, false⟩ = true := by decide
/-- Wrapped pet feces whose odor offends the crew still do not conform. -/
example : nonconforming ⟨true, true, false, false, 10, false, true⟩ = true := by decide

/-- § 39-62(a)(3): a 65-year-old customer is not "over the age of 65". -/
theorem sixty_five_not_over :
    wearReplacement 3 65 false = none ∧ wearReplacement 3 66 false = some "delivery fee only" ∧
    wearReplacement 10 30 false = some "free" := by decide

/-- Only a second reduced-cost replacement: a third within the period is not
offered. -/
example : wearReplacement 4 70 false (reducedSinceFree := 1) = none := by decide

/-- § 39-62(g): a cart at the curb for collection is not stored in view. -/
example : storageOffense true true false = false := by decide
example : storageOffense true false false = true := by decide

/-! ### Sponsorship -/

/-- The last day to ask to extend a sponsorship agreement is May 1 (sixty days
before June 30); May 2 is late. -/
theorem sponsorship_notice_may_first :
    extensionNoticeTimely 2026 (date 2026 5 1) = true ∧
    extensionNoticeTimely 2026 (date 2026 5 2) = false := by decide

/-! ### Placement windows -/

/-- Garbage may go out six hours before the collection day begins. -/
example : basicWindowSeconds = hms 6 0 0 := by decide

/-- § 39-77(d)'s window runs from 6 hours (a Saturday junk day) to 150 hours
(a Friday junk day, "next preceding" being a week before). -/
theorem junk_window_hours :
    junkWindowSeconds .saturday = hms 6 0 0 ∧ junkWindowSeconds .friday = hms 150 0 0 ∧
    (∀ d : Weekday, hms 6 0 0 ≤ junkWindowSeconds d ∧ junkWindowSeconds d ≤ hms 150 0 0) := by
  refine ⟨by decide, by decide, ?_⟩
  intro d; cases d <;> decide

/-- For a Saturday junk day the two rules agree; for every other day the junk
window is longer. -/
theorem junk_window_vs_basic (d : Weekday) :
    basicWindowSeconds ≤ junkWindowSeconds d ∧
    (basicWindowSeconds = junkWindowSeconds d ↔ d = .saturday) := by
  cases d <;> decide

/-- Junk for a Wednesday collection put out at noon Sunday (60 hours before
Wednesday): too early under § 39-65(e), in time under § 39-77(d). -/
theorem junk_window_conflict :
    tooEarlyBasic (hms 60 0 0) = true ∧ tooEarlyJunk .wednesday (hms 60 0 0) = false := by
  decide

/-- Collection begins 13 hours after the earliest lawful placement. -/
example : basicWindowSeconds + collectionStarts = hms 13 0 0 := by decide

/-- An alley 16 feet wide, 13 feet 6 inches clear, 35-foot radius, with 6 of
10 abutting residents in favor, qualifies; 5 of 10 is not a majority. -/
example : alleyQualifies ⟨6, 10, 192, 162, 420, false, true⟩ = true := by decide
example : alleyQualifies ⟨5, 10, 192, 162, 420, false, true⟩ = false := by decide
/-- An unpaved alley of the same size does not. -/
example : alleyQualifies ⟨6, 10, 192, 162, 420, false, false⟩ = false := by decide

/-! ### Yard waste and junk -/

/-- An owner who can name who put the junk out early has a defense, although
the violation is prima facie evidence against the owner. -/
example : junkPrimaFacie true true = true ∧ junkDefense true true = true ∧
    junkDefense true false = false := by decide

/-- Eight cubic yards is 216 cubic feet, as § 39-77(b) says. -/
theorem junk_cubic_feet : junkMaxCuYd * 27 = junkMaxCuFt := by decide

/-- A limb exactly three inches thick is not tree waste and cannot go in a
bundle; a bag or personal container is its only route. -/
theorem three_inch_limb :
    treeWaste (inches 3) = false ∧ bundleOk ⟨10, 48, 18, inches 3⟩ = false ∧
    bundleOk ⟨10, 48, 18, inches 3 - 1⟩ = true := by decide

/-- Every limb is tree waste or bundleable except exactly three inches. -/
theorem only_three_inches_falls_between (dia : Nat) :
    (treeWaste dia = false ∧ ¬ dia < inches 3) ↔ dia = inches 3 := by
  unfold treeWaste inches
  constructor
  · intro ⟨h1, h2⟩; simp at h1; omega
  · intro h; subst h; exact ⟨by decide, by decide⟩

/-- § 39-80 against § 39-62(a)(1a): a customer with the most containers
allowed gets one fewer collected on the disability service. -/
theorem disability_service_leaves_one : residentialCartsMax - disabilityContainersMax = 1 := by
  decide

/-- A dead-animal call at 5 p.m. is in time; at 5:01 p.m. not. A stray
horse costs nothing. -/
example : deadAnimalRequestOk (hms 17 0 0) = true ∧ deadAnimalRequestOk (hms 17 1 0) = false := by
  decide
example : deadAnimalFeeCharged true false = false := by decide

/-- An adopt-a-container request 21 days ahead is in time; 20 days is not. -/
example : adoptRequestTimely (date 2026 6 1) (date 2026 6 22) = true ∧
    adoptRequestTimely (date 2026 6 2) (date 2026 6 22) = false := by decide

/-! ### Haulers and markings -/

/-- Two cubic yards (54 cubic feet) of waste in an unmarked truck is a
defense; 55 cubic feet is not. -/
example : haulerOffense ⟨false, 54, false, false⟩ = false := by decide
example : haulerOffense ⟨false, 55, false, false⟩ = true := by decide

/-- Letters 2¼ inches tall do for a bulk container but not for a truck. -/
example : letteringOk false 36 6 = true ∧ letteringOk true 36 6 = false := by decide

/-! ### Downtown -/

/-- Read by the calendar day, every lawful downtown pickup happens at or after
2 p.m., so the hours from midnight to 7 a.m. that § 39-99(3) opens are never
usable. -/
theorem cbd_collection_after_two (p : CbdPickup) (h : cbdLawful p = true) :
    hms 14 0 0 ≤ p.collected % secondsPerDay := by
  simp only [cbdLawful, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [hms, secondsPerDay] at *
  omega

/-- The 7 a.m. removal limit is implied by the others: placement no earlier
than 2 p.m. on the collection day and four hours out always end before 4 a.m.
the next morning. -/
theorem cbd_seven_am_redundant (p : CbdPickup)
    (h1 : p.placed < 2 * secondsPerDay) (h2 : p.removed - p.placed ≤ hms 4 0 0) :
    p.removed ≤ 2 * secondsPerDay + hms 7 0 0 := by
  simp only [hms, secondsPerDay] at *; omega

/-- A pickup out at 9 p.m. and collected at 10 p.m. is lawful; one meant for
3 a.m. is not, under this reading. -/
example : cbdLawful ⟨secondsPerDay + hms 21 0 0, secondsPerDay + hms 22 0 0, secondsPerDay + hms 22 5 0,
    true⟩ = true := by decide
example : cbdLawful ⟨secondsPerDay + hms 0 0 0, secondsPerDay + hms 3 0 0, secondsPerDay + hms 3 5 0,
    true⟩ = false := by decide
/-- Collected at 2 p.m. and left until 6 p.m.: within four hours, but not
removed immediately. -/
example : cbdLawful ⟨secondsPerDay + hms 14 0 0, secondsPerDay + hms 14 0 0, secondsPerDay + hms 18 0 0,
    false⟩ = false := by decide

/-- Six feet from a crosswalk will do; five feet is "within five feet". A
parking meter zone is out. -/
example : cbdReceptacleOk 2 4 5 6 true false = true ∧ cbdReceptacleOk 2 4 5 5 true false = false ∧
    cbdReceptacleOk 2 4 5 10 true true = false := by decide

/-! ### Screening -/

/-- Plans submitted on February 25, 2023 are not new development; the next day they are. -/
example : newDevelopment (date 2023 2 25) false false = false ∧
    newDevelopment (date 2023 2 26) false false = true := by decide

/-- A container beside homes and also facing the street needs the eight-foot fence. -/
example : requiredFenceFeet true true false = 8 := by decide

/-- Unfenced in a service area beside homes, not visible from any street: still
an offense (§ 39-101(d)); with the eight-foot fence, none. Placing one without
the owner's permission is its own offense. -/
example :
    let f : ScreeningFacts :=
      ⟨true, false, false, false, false, false, false, false, false, false, false, 0, 0, true, true, true⟩
    screeningOffense { f with besideResidential := true } = true ∧
    screeningOffense { f with besideResidential := true, residentialFenceFeet := 8 } = false ∧
    screeningOffense { f with ownerPermission := false } = true ∧
    screeningOffense f = false := by decide

/-- A development outside the city is not a "new development". -/
example : newDevelopment (date 2024 1 1) false false (withinCity := false) = false := by decide

/-- On school property the screening article never applies. -/
theorem school_exempt (f : ScreeningFacts) (h : f.schoolProperty = true) :
    screeningOffense f = false := by simp [screeningOffense, h]

/-- Nor to a development whose plans were submitted on or before February 25,
2023: the article reaches only new developments. -/
theorem old_development_outside (f : ScreeningFacts) (h : f.newDev = false) :
    screeningOffense f = false := by simp [screeningOffense, h]

/-! ### The franchise -/

/-- 4 % of $1,000,000 is $40,000. -/
example : franchiseFee 1_000_000_00 = 40_000_00 := by decide

/-- First-quarter fees are due May 15; fourth-quarter, February 14. -/
theorem franchise_due_dates :
    franchiseDue (date 2026 3 31) = date 2026 5 15 ∧
    franchiseDue (date 2026 12 31) = date 2027 2 14 := by decide

/-- A city contractor needs no franchise; nor does one hauling its own waste for
no fee. -/
example : franchiseOffense true false true = false := by decide
example : franchiseOffense true false false (forFee := false) = false := by decide

/-! ### Tires -/

/-- 99 tires a year is not a tire facility; 100 is. -/
example : tireFacility 99 false = false ∧ tireFacility 100 false = true := by decide

/-- Tread of 1/16 inch is not scrap on that ground; 1/32 is. -/
example : scrapTire 2 false false = false ∧ scrapTire 1 false false = true := by decide
/-- A tire a generator rendered unusable is scrap whatever its tread. -/
example : scrapTire 8 false false (renderedUnusableByGenerator := true) = true := by decide

/-- A dealer's tires for resale are not "stored"; other exposed tires are. -/
example : openStorageOffense true (forSaleAsTires := true) = false ∧ openStorageOffense true = true := by
  decide

/-- A designated truck without its decal is a violation. -/
example : truckOffense true (platesDisplayed := false) = true ∧ truckOffense true = false := by decide

/-- A pickup with five tires needs no permit; six does. -/
example : transportOffense false 5 100 false false = false ∧
    transportOffense false 6 100 false false = true := by decide

/-- Three trucks: two truck fees under § 39-156, three under § 39-176(c). -/
theorem truck_fee_readings_differ (n : Nat) (h : 1 ≤ n) :
    truckFeesIncluded n + 1 = truckFeesEach n ∧
    truckFeesIncluded 3 = 2 ∧ truckFeesEach 3 = 3 := by
  simp [truckFeesIncluded, truckFeesEach]; omega

/-- A tire offense two years ago bars a permit, but nothing bars a registration. -/
theorem registration_has_no_refusal_ground :
    permitIssues false (some 2) none = false ∧ registrationIssues false (some 2) none = true ∧
    permitIssues false (some 3) none = true := by decide

/-- A permit issued June 10, 2026 runs to June 10, 2027; a year spanning 29
February still ends on the anniversary. -/
example : validThrough (date 2026 6 10) = date 2027 6 10 := by decide
example : validThrough (date 2027 6 10) = date 2028 6 10 := by decide
example : validThrough (date 2028 2 29) = date 2029 2 28 := by decide

/-- Outdoor tires checked every 14 days on a 3/8-inch chain are lawful; every
15 days are not, unless used as a swing. -/
example : storageViolation false 14 6 false false = false := by decide
example : storageViolation false 15 6 false false = true := by decide
example : storageViolation false 15 6 false true = false := by decide
/-- A securable building left unlocked with no one there violates (a); with the
owner present it does not. -/
example : storageViolation true 14 0 false false (keptSecure := false) = true ∧
    storageViolation true 14 0 false false (present := true) (keptSecure := false) = false := by decide
/-- Outdoors the chain must be locked to a fixture whether or not anyone is
there. -/
example : storageViolation false 14 6 false false (present := true) (lockedToFixture := false) =
    true := by decide

/-- Regular mail is not a § 39-181 method of notice. -/
example : noticeMethodOk .regularMail = false := by decide

/-- No refund after revocation, whatever was paid. -/
theorem no_refund (fee : Cents) : refundCents fee true = some 0 := rfl
example : refundCents 100_00 false = none := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def cbdDayOfCollection : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 39-99(4)a.: is 'the day of collection' the calendar day, \
    so that receptacles may not go out before 2 p.m. of the day the collection happens \
    (making the midnight to 7 a.m. collection hours of (3) unusable), or the operating \
    night that begins at 2 p.m.?"
  assumed := "The calendar day (`cbdLawful`); `cbd_collection_after_two` shows the \
    consequence."

def emptyContainerIsMaterial : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 39-65(e): is an emptied automated container 'materials' \
    that may not 'remain' at the curbline after the crew passes, or does § 39-62(g)'s \
    'except while placed for collection' cover it until it is retrieved?"
  assumed := "Not modelled as an offense; the question is recorded."

def fiftyPoundsAndCarts : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 39-61(a)(5): does the 50-pound combined-weight limit apply \
    to the city's own 90-gallon automated service containers?"
  assumed := "As written, it applies to 'any garbage or rubbish container' \
    (`full_cart_overweight`)."

def junkWindowControls : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 39-65(e), 39-77(d): junk collection is 'basic garbage \
    collection service' by § 39-1; does § 39-77(d)'s Friday window or § 39-65(e)'s \
    evening-before window govern junk placed at the curb?"
  assumed := "§ 39-77(d), as the specific rule; both are modelled."

def strictLiabilityJunk : OpenQuestion where
  sections := [(.PE, "6.02"), (.PE, "12.23")]
  question := "Houston Code § 39-77(f): may the ordinance dispense with a culpable mental \
    state for an offense fined up to $2,000 under § 39-4, given Penal Code § 6.02(f)?"
  assumed := "Not as to a fine above $500 (`strict_liability_over_class_c`); Houston \
    § 1-6(b) would then require knowledge."

def litterOnPrivateProperty : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 39-3: is a nonconforming deposit on private property an \
    'unlawful deposit of litter', or does the sentence reach only the public places the \
    section's first sentence names?"
  assumed := "Private property too: 'any deposit', and § 39-1 'Litter' (`unlawfulLitter`)."

def screeningPermissionScope : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 39-102(a)(2): does the ban on placing a bulk container on \
    private property without permission reach only the new developments to which § 39-101 \
    says the article applies?"
  assumed := "Only new developments (`screeningOffense`)."

def permitYearFromLeapDay : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 1-2, 39-177(c): does a one-year permit issued on 29 February \
    run to 28 February or to 1 March?"
  assumed := "To 28 February (`validThrough`)."

theorem litterOnPrivateProperty_settled : Settled litterOnPrivateProperty := sorry
theorem screeningPermissionScope_settled : Settled screeningPermissionScope := sorry
theorem permitYearFromLeapDay_settled : Settled permitYearFromLeapDay := sorry
theorem cbdDayOfCollection_settled : Settled cbdDayOfCollection := sorry
theorem emptyContainerIsMaterial_settled : Settled emptyContainerIsMaterial := sorry
theorem fiftyPoundsAndCarts_settled : Settled fiftyPoundsAndCarts := sorry
theorem junkWindowControls_settled : Settled junkWindowControls := sorry
theorem strictLiabilityJunk_settled : Settled strictLiabilityJunk := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch39SolidWaste
