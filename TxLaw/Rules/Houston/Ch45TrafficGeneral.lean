import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 45, Articles I to V: traffic, general rules and speed

Written from the printed code (Supplement No. 92), in three passes:

1. **Types** – vehicles, roads, a passing manoeuvre, a hazardous cargo.
2. **The text, clause by clause** – the § 45-2 definitions the rules use;
   the chapter penalty (§ 45-22) and the § 45-3 compliance rule; temporary
   regulations (§ 45-6); obeying officers (§ 45-11); highways closed to
   pedestrians and bicycles (§ 45-13); riding, boarding, coasters (§§ 45-14
   to 45-16); minors on neighborhood electric and off-highway vehicles
   (§ 45-18); spilled material (§ 45-21); turns, one-way streets, fresh
   pavement and blocking the box (§§ 45-36 to 45-38, 45-41 to 45-43);
   vulnerable road users (§ 45-44); hazardous materials (§§ 45-56 to 45-58);
   unauthorized signs (§ 45-76); speed limits (§§ 45-91 to 45-93).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Two unposted limits on the same road.** § 45-91(a)(1) sets 30 m.p.h.
  "Where no other speed limit has been posted" on "any street or highway ...
  within the city limits"; (a)(2) sets 70 by day for a passenger car on a
  numbered highway "outside any urban district", which is also a street in the
  city with nothing posted. If the lower limit always controlled, the limit
  would be 30 and (a)(2), (a)(3) and (b) would never bind
  (`strict_unposted_at_most_30`); read as the specific rule for roads outside
  urban districts it is 70 (`unposted_rural_highway_30_or_70`). The specific
  reading is the likelier: (b) opens "The above limitations notwithstanding",
  which only makes sense if the rural limits operate, and § 1-2's
  greater-restriction rule speaks of a provision stricter than "the general
  provisions", not of a general limit overriding a specific one. A drafting
  overlap, recorded as an open question. On an unposted alley (a)(1)'s 15 is
  taken as specific because it is the one limit that names alleys, although
  § 45-91(c)(5) makes an alley "a street" within the rural limits' words
  (`CaseLaw.ruralAlley`).
* **A 4,500-pound house trailer.** § 45-91(b)(1) covers house trailers
  "exceeding 4,500 pounds", (b)(2) those of "less than 4,500 pounds"; one of
  exactly 4,500 pounds is in neither clause, but (b)(2)'s "any vehicle towing
  any trailer" still reaches it, since a house trailer is a trailer (§ 45-2)
  (`exact_4500_caught_by_any_trailer`).
* **"In a business district"** in § 45-38(a) can qualify both halves (emerging
  onto, and turning in from, a two-way street) or only the second. A left turn
  out of a driveway onto a two-way residential street is unlawful on one reading
  and not the other (`left_out_of_driveway_two_readings`).
* **The § 45-44(d) defense is not tied to the harm.** It is "an affirmative
  defense ... that ... the vulnerable road user was acting in violation of any
  applicable traffic law"; read as written, it excuses knowingly throwing an
  object at a cyclist who was, say, riding without a required light
  (`any_violation_excuses_throwing`).
* **Different ages in one chapter.** "Minor" in § 45-18 is § 28-17's "human
  being under the age of 17 years"; § 45-502 reaches "a child younger than 18";
  § 45-325's "child" is under 18. A parent who lets a 17-year-old ride an
  off-highway vehicle on a street breaks no rule of § 45-18; letting the same
  child ride a minimotorbike there breaks § 45-502 (`seventeen_year_old_gap`).
* **Stale state references.** § 45-92 rests on "Article 6701d, Section 169, of
  Vernon's Annotated Civil Statutes", recodified in 1995 into the
  Transportation Code; the article is not in the corpus. Not a theorem: stated
  here for the record.
* **"All other vehicles" outrun cars at night.** § 45-91(a)(3) gives "all other
  vehicles" (a motorcycle, say) 60 m.p.h. outside urban districts with no night
  limit, while a passenger car is held to 55 at night on the same road
  (`other_vehicles_faster_at_night`; `heavy_never_faster_outside_urban` shows every
  other class is held to the car's limit or less).
* **"300 feet of frontage on one side"** in the § 45-2 definition of a
  business district adds nothing to "300 feet collectively on both sides"
  (`business_district_one_side_redundant`). Harmless.

Checked and found consistent: every § 45-91 limit that a heavier vehicle class
gets is no higher than a passenger car's in the same place
(`heavy_never_faster_outside_urban`); the § 45-13 fine range sits inside the
§ 45-22 range's top (`highway_fine_within_chapter_cap`).

Choices, each marked "**A choice:**" where made: "between" includes both ends;
an unposted alley outside any urban district keeps (a)(1)'s 15
(`limitSpecific`).

Not modelled: whether a speed is "reasonable and prudent" (§ 45-91(a), (d),
(e); a Bool input); the traffic engineer's powers to designate signs, lanes
and zones (§§ 45-5, 45-7, 45-39, 45-40, 45-71 to 45-75; administrative); the
named park drives of § 45-93 beyond their limits. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch45TrafficGeneral

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Articles I and II cite: § 45-2 borrows "animal",
"livestock" and "off-highway vehicle"; § 45-44 borrows "commercial vehicle",
"moped", "motor-driven cycle" and "motor-assisted scooter". -/
def cites : List (Code × String) :=
  [(.AG, "141.001"), (.AG, "1.003"), (.TN, "551A.001"), (.TN, "522.003"),
   (.TN, "541.201"), (.TN, "551.351")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["45-2", "45-3", "45-6", "45-11", "45-13", "45-14", "45-15", "45-16", "45-18", "45-21",
   "45-22", "45-36", "45-37", "45-38", "45-41", "45-42", "45-43", "45-44", "45-56",
   "45-57", "45-58", "45-76", "45-91", "45-92", "45-93"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types and § 45-2 definitions -/

/-- § 45-2 "Bicycle means every device propelled by human power upon which any
person may ride, having two tandem wheels either of which is 14 inches or over
in diameter." -/
def isBicycle (humanPowered twoTandemWheels : Bool) (largerWheelInches : Nat) : Bool :=
  humanPowered && twoTandemWheels && 14 ≤ largerWheelInches

/-- § 45-2 "Alley means any street ... of 20 feet or less in width having no
legal or official name other than 'alley'." Not the alley of the speed limits:
see `isSpeedAlley`. -/
def isAlley (widthFeet : Nat) (onlyNamedAlley : Bool) : Bool := widthFeet ≤ 20 && onlyNamedAlley

/-- § 45-91(c)(5), "For the purposes of this section": an alley is a street that
"(1) Is not used primarily for through traffic; and (2) Gives access to rear
entrances of buildings or lots along the street". -/
def isSpeedAlley (usedPrimarilyForThroughTraffic givesRearAccess : Bool) : Bool :=
  !usedPrimarilyForThroughTraffic && givesRearAccess

/-- § 45-2 "Business district": within 600 feet along a roadway, business
buildings "occupy 300 feet of frontage on one side or 300 feet collectively on
both sides". Frontage in feet on each side, within a 600-foot stretch. -/
def businessDistrict (sideA sideB : Nat) : Bool := 300 ≤ sideA || 300 ≤ sideB || 300 ≤ sideA + sideB

/-- § 45-2 "Intersection": "Where a street includes two roadways, 30 feet or
more apart, then every crossing of each roadway ... shall be regarded as a
separate intersection." The number of intersections where two streets cross. -/
def intersectionsAt (roadwaysA gapA roadwaysB gapB : Nat) : Nat :=
  (if roadwaysA = 2 ∧ 30 ≤ gapA then 2 else 1) * (if roadwaysB = 2 ∧ 30 ≤ gapB then 2 else 1)

/-- "Minor" in § 45-2 has "the meaning ascribed in section 28-17": "a human
being under the age of 17 years". -/
def isMinor (age : Nat) : Bool := age < 17

/-! ## 2. The text -/

/-! ### §§ 45-3, 45-22: the chapter penalty -/

/-- § 45-22(a): "a fine of not less than $1.00 nor more than $200.00" where no
other penalty is provided; (b) "each day that the violation shall continue
shall constitute a separate offense". -/
def chapterFineOk (fine : Cents) : Bool := dollars 1 ≤ fine && fine ≤ dollars 200

def chapterMaxForDays (days : Nat) : Cents := perDay (dollars 200) days

/-! ### § 45-6: temporary regulations -/

/-- § 45-6(b): "No such temporary or experimental regulations shall remain in
effect for more than 90 days", and the traffic engineer has "no authority to
eliminate established school zone speed limits without city council
authorization". -/
def temporaryRegulationValid (daysInEffect : Nat) (eliminatesSchoolZone councilAuthorized : Bool) :
    Bool :=
  daysInEffect ≤ 90 && (!eliminatesSchoolZone || councilAuthorized)

/-! ### § 45-11 -/

/-- § 45-11: "No person shall willfully fail or refuse to comply with any lawful
order, direction or signal" of a police or fire officer directing traffic. -/
def disobeysOfficer (willful lawfulOrder complied : Bool) : Bool :=
  willful && lawfulOrder && !complied

/-! ### § 45-13: limited-access highways -/

/-- Who is on the highway. -/
inductive User where
  | pedestrian | bicycle | nonMotorWheeled | motorVehicle
  deriving DecidableEq, Repr

/-- § 45-13(a)–(d): pedestrians, bicycles and wheeled vehicles "not
motor-propelled" may not be on a limited- or controlled-access highway "except
upon ... service roadways". -/
def highwayOffense (u : User) (onServiceRoadway : Bool) : Bool :=
  u != .motorVehicle && !onServiceRoadway

/-- § 45-13(e): "fined not less than $25.00 and not more than $200.00". -/
def highwayFineOk (fine : Cents) : Bool := dollars 25 ≤ fine && fine ≤ dollars 200

/-! ### §§ 45-14 to 45-16 -/

/-- § 45-14: no riding on a part of a vehicle "not designed or intended for the
use of passengers", except "an employee engaged in the necessary discharge of a
duty" or "persons riding within truck bodies in space intended for merchandise". -/
def ridingOffense (passengerSpace employeeOnDuty inTruckCargoSpace : Bool) : Bool :=
  !passengerSpace && !employeeOnDuty && !inTruckCargoSpace

/-- § 45-15: "No person shall board or alight from any vehicle while such vehicle
is in motion." -/
def boardingOffense (inMotion : Bool) : Bool := inMotion

/-- § 45-16: no coaster or toy vehicle on a roadway "except while crossing ... in
accordance with the pedestrian crossing regulations"; roller skates excepted. -/
def coasterOffense (onRoadway lawfullyCrossing rollerSkates : Bool) : Bool :=
  onRoadway && !lawfullyCrossing && !rollerSkates

/-! ### § 45-18: minors on neighborhood electric and off-highway vehicles -/

/-- § 45-18(a): a minor may not operate a neighborhood electric vehicle or
off-highway vehicle "on a public roadway, street, alley, sidewalk, trails, or city
park"; (c) it is a defense if the minor is "a qualified individual with a
disability" under the ADA. -/
def nevOffense (age : Nat) (onPublicWay adaQualified : Bool) : Bool :=
  isMinor age && onPublicWay && !adaQualified

/-- § 45-18(b): nor may the parent or guardian "allow or permit the minor" to,
with the same (c) defense. -/
def nevParentOffense (age : Nat) (onPublicWay adaQualified allowed : Bool) : Bool :=
  allowed && nevOffense age onPublicWay adaQualified

/-- § 45-502(a), for comparison: a parent or guardian who "permits" "a child
younger than 18 years of age" to ride or operate a minimotorbike on a roadway,
street, alley, sidewalk or park. -/
def minimotorbikeParentOffense (age : Nat) (onPublicWay permitted : Bool) : Bool :=
  permitted && age < 18 && onPublicWay

/-! ### § 45-21 -/

/-- § 45-21: whoever drops "destructive or injurious material" or material
"detrimental to the use or appearance" of a street "shall immediately remove the
same". (Whether removal was immediate is an input.) -/
def spillOffense (dropped detrimental removedImmediately : Bool) : Bool :=
  dropped && detrimental && !removedImmediately

/-! ### §§ 45-36 to 45-38, 45-41 to 45-43: turns and lanes -/

/-- § 45-36(b): "no driver of a vehicle shall disobey the directions of such
indications" (turning markers placed by the traffic engineer). -/
def markerOffense (markerPlaced disobeyed : Bool) : Bool := markerPlaced && disobeyed

/-- § 45-37(a): a turn barred by a sign, during the hours the sign states
("between certain hours of any day", which may run past midnight). A sign with
no hours bars the turn at all times. **A choice:** the hours include both
ends. -/
def turnBarred (signed : Bool) (hours : Option (Nat × Nat)) (minute : Nat) : Bool :=
  signed && (match hours with
    | none => true
    | some (a, b) => inWindow a b minute)

/-- § 45-37(b): a U-turn is lawful only if not prohibited by sign or marking,
"made in safety and without interfering with other traffic", and "only where a
roadway is crossed or makes intersection with another roadway, or on a divided
highway, where an official opening ... has been established". -/
def uTurnLawful (prohibited safe atIntersection officialOpening : Bool) : Bool :=
  !prohibited && safe && (atIntersection || officialOpening)

/-- Where a vehicle goes after leaving or before entering an alley or driveway. -/
inductive Move where
  | straight | right | left
  deriving DecidableEq, Repr

/-- § 45-38(a), first reading: "in a business district" qualifies both halves. -/
def alleyTurnOffenseNarrow (twoWay inBusinessDistrict : Bool) (m : Move) : Bool :=
  twoWay && inBusinessDistrict && m == .left

/-- § 45-38(a), second reading: emerging onto any two-way street, left is barred;
"in a business district" qualifies only turning in. -/
def alleyTurnOffenseWide (twoWay inBusinessDistrict emerging : Bool) (m : Move) : Bool :=
  twoWay && (emerging || inBusinessDistrict) && m == .left

/-- § 45-38(b): onto a one-way street, "straight ahead or turn only in the
direction of the designated flow". -/
def oneWayEntryOffense (turnsAgainstFlow : Bool) : Bool := turnsAgainstFlow

/-- § 45-41: driving against one-way signs "erected and maintained at every
intersection where movement in the opposite direction is prohibited". -/
def wrongWayOffense (signedAtEveryIntersection againstFlow : Bool) : Bool :=
  signedAtEveryIntersection && againstFlow

/-- § 45-41(b): reversible and temporary lane designations; operating "in
violation of such markings, signs, barriers, or other devices so placed". No
every-intersection condition. -/
def laneDesignationOffense (devicesPlaced violated : Bool) : Bool := devicesPlaced && violated

/-- § 45-42: no driving or riding on fresh pavement "unless all barriers or
signal lights have been lawfully removed". -/
def freshPavementOffense (fresh barriersRemoved : Bool) : Bool := fresh && !barriersRemoved

/-- § 45-43: no entering an intersection or marked crosswalk without "sufficient
space ... to pass through ... without obstructing", "notwithstanding any traffic
control signal indication to proceed". -/
def blockTheBoxOffense (entered sufficientSpace greenLight : Bool) : Bool :=
  let _ := greenLight
  entered && !sufficientSpace

/-! ### § 45-44: vulnerable road users -/

/-- The operator's vehicle, for the § 45-44(a) safe distance. -/
inductive Passer where
  /-- a passenger car or light truck: "not less than 3 feet" -/
  | carOrLightTruck
  /-- "a truck (other than a light truck) or a commercial vehicle": "not less than 6 feet" -/
  | truckOrCommercial
  deriving DecidableEq, Repr

def minPassingFeet : Passer → Nat
  | .carOrLightTruck => 3
  | .truckOrCommercial => 6

/-- § 45-44(a): a safe distance while passing is enough space and time "when all
road, traffic and weather conditions are considered" (a judgment, an input) "but,
in any event, not less than" the minimum. -/
def safeDistance (p : Passer) (feet : Nat) (enoughForConditions : Bool) : Bool :=
  enoughForConditions && minPassingFeet p ≤ feet

/-- § 45-44(b)(1): when passing, "a. Vacate the lane ... if the highway or street
has two or more marked lanes running in the same direction if such action can be
taken safely; or b. Pass ... at a safe distance". -/
def passLawful (p : Passer) (sameDirLanes : Nat) (vacated canVacateSafely : Bool)
    (feet : Nat) (enoughForConditions : Bool) : Bool :=
  (2 ≤ sameDirLanes && canVacateSafely && vacated) || safeDistance p feet enoughForConditions

/-- What the occupant did, under § 45-44(b), (c). -/
structure VruFacts where
  passedUnlawfully : Bool
  failedToYieldOnTurn : Bool
  /-- (c)(1) "Knowingly throw or project any object" -/
  threwObject : Bool
  /-- (c)(2) overtook and turned in front, not safely clear -/
  rightHook : Bool
  /-- (c)(3) manoeuvred to intimidate, harass or threaten -/
  intimidated : Bool
  /-- (d) the vulnerable road user was "acting in violation of any applicable traffic law" -/
  vruViolatingAnyLaw : Bool
  deriving DecidableEq, Repr

/-- § 45-44: an offense, less the (d) affirmative defense. -/
def vruOffense (f : VruFacts) : Bool :=
  (f.passedUnlawfully || f.failedToYieldOnTurn || f.threwObject || f.rightHook || f.intimidated)
    && !f.vruViolatingAnyLaw

/-- § 45-44(e): "a fine not to exceed $500.00". -/
def vruFineOk (fine : Cents) : Bool := fine ≤ dollars 500

/-! ### §§ 45-56 to 45-58: hazardous materials -/

/-- § 45-56: the classes of hazardous material. -/
inductive Hazmat where
  | corrosive | poisonA | poisonB | explosive | flammableGas | flammableLiquid
  | flammableSolid | nonflammableGas | oxidizer | radioactive
  deriving DecidableEq, Repr

/-- § 45-56(6): a flammable liquid gives off flammable vapors "at or below a
temperature of 140 degrees Fahrenheit"; "Pyroforic liquids that become
self-igniting when exposed to air are flammable liquids." -/
def flammableLiquid (flashPointF : Nat) (pyroforic : Bool) : Bool := flashPointF ≤ 140 || pyroforic

/-- § 45-56(2)f.: "diluted solutions of hydrocyanic acid of not exceeding five
percent strength are not class 'A' poisons" (strength in tenths of a percent). -/
def hydrocyanicIsClassA (tenthsPercent : Nat) : Bool := 50 < tenthsPercent

/-- § 45-57: on the elevated freeways in fire zones 1 and 2, no truck with "a
cargo of over 100 gallons or over 1,000 pounds of hazardous materials";
"explosives ... shall be strictly prohibited in any quantity"; fire department
fuel trucks going to a fire are excepted. -/
def elevatedFreewayOffense (h : Hazmat) (gallons pounds : Nat) (fireDeptFuelRun : Bool) : Bool :=
  !fireDeptFuelRun && (h == .explosive && (0 < gallons || 0 < pounds) ||
    100 < gallons || 1_000 < pounds)

/-- § 45-58(a): inside Loop 610 a hazmat truck must be going to or from a place
inside where it loads or unloads, its carrier's property inside, or a safe haven
inside where it is or was "parked for a period of not less than four hours"; it
may always use Loop 610 itself. -/
def loopOffense (insideLoop onLoopItself toLoadPoint toCarrierYard : Bool)
    (safeHavenHours : Nat) : Bool :=
  insideLoop && !onLoopItself && !(toLoadPoint || toCarrierYard || 4 ≤ safeHavenHours)

/-! ### § 45-76 -/

/-- § 45-76: only the traffic engineer may install a sign "purporting to direct
the use of streets"; a device in place is prima facie installed by him. -/
def unauthorizedSignOffense (installerIsTrafficEngineer purportsToDirect : Bool) : Bool :=
  purportsToDirect && !installerIsTrafficEngineer

/-! ### § 45-91 to 45-93: speed -/

/-- The vehicle classes § 45-91 distinguishes. -/
inductive VClass where
  /-- a passenger car, and by (a)(4) a bus, a Highway Post Office vehicle, a light truck -/
  | passengerLike
  /-- (b)(1): towing a house trailer over 4,500 lb or over 32 ft -/
  | heavyHouseTrailer
  /-- (b)(2): a truck other than a light truck, a truck tractor, trailer, semitrailer, or a
  vehicle towing a trailer, semitrailer or motor vehicle -/
  | truckOrTowing
  /-- (b)(2) as well: towing a house trailer under 4,500 lb and 32 ft or less -/
  | lightHouseTrailer
  /-- a house trailer of exactly 4,500 lb, 32 ft or less: named in neither (b)(1) nor
  (b)(2)'s house-trailer words, but a trailer -/
  | exact4500HouseTrailer
  /-- (b)(3) -/
  | schoolBus
  /-- any other vehicle, e.g. a motorcycle -/
  | other
  deriving DecidableEq, Repr

/-- A place and time. -/
structure Where where
  /-- an alley as § 45-91(c)(5) defines it (`isSpeedAlley`) -/
  alley : Bool
  urbanDistrict : Bool
  numberedHighway : Bool
  daytime : Bool
  posted : Option Nat
  deriving DecidableEq, Repr

/-- § 45-91(c)(4)-(b)(2): "any vehicle towing any trailer" — a house trailer is a
trailer (§ 45-2 "House trailer means a trailer or semitrailer ..."). -/
def towsTrailer : VClass → Bool
  | .heavyHouseTrailer | .truckOrTowing | .lightHouseTrailer | .exact4500HouseTrailer => true
  | _ => false

/-- § 45-91(a)(1): "Where no other speed limit has been posted ..., 30 miles per
hour on any street or highway other than an alley and 15 miles per hour on an
alley". -/
def unpostedLimit (w : Where) : Option Nat :=
  if w.posted.isNone then some (if w.alley then 15 else 30) else none

/-- § 45-91(a)(2)–(3), (b): the limits for streets "outside any urban district". -/
def ruralLimit (v : VClass) (w : Where) : Option Nat :=
  if w.urbanDistrict then none else
  match v with
  | .passengerLike =>                                       -- (a)(2), (a)(4)
    some (if w.numberedHighway then (if w.daytime then 70 else 65)
          else (if w.daytime then 60 else 55))
  | .heavyHouseTrailer => some 45                             -- (b)(1)
  | .schoolBus => some 50                                     -- (b)(3)
  | .other => some 60                                         -- (a)(3)
  | v => if towsTrailer v then some (if w.daytime then 60 else 55) else some 60  -- (b)(2)

/-- Reading 1: with nothing posted, every unposted prima facie limit that
applies counts and the lowest controls. A posted limit is one the council has
set under § 45-92, which may "alter the maximum speed limits established by
section 45-91", so it replaces them on both readings. -/
def limitStrict (v : VClass) (w : Where) : Option Nat :=
  match w.posted with
  | some p => some p
  | none =>
    let ls := [unpostedLimit w, ruralLimit v w].filterMap id
    ls.foldl (fun acc l => some (match acc with | some a => min a l | none => l)) none

/-- Reading 2: outside an urban district (a)(2), (a)(3) and (b) are the specific
rule and displace (a)(1); a posted limit displaces both. **A choice:** on an
alley (a)(1)'s 15 is taken as specific because it is the one limit that names
alleys, although (c)(5) makes an alley "a street" within the rural limits'
words. (b) applies "notwithstanding" (a), so the text also allows the rural
limit (`CaseLaw.ruralAlley`). -/
def limitSpecific (v : VClass) (w : Where) : Option Nat :=
  match w.posted with
  | some p => some p
  | none => if w.urbanDistrict || w.alley then unpostedLimit w else ruralLimit v w

/-- § 45-91(a): a speed over the limit is "prima facie evidence that the speed is
not reasonable or prudent"; under it, the speed is still unlawful if not
"reasonable and prudent" ((a), (d)). -/
def speedOffense (limit : Option Nat) (mph : Nat) (reasonableAndPrudent : Bool) : Bool :=
  !reasonableAndPrudent || (match limit with | some l => l < mph | none => false)

/-- § 45-91(c)(2): an urban district is built up "at intervals of less than 100
feet for a distance of one-fourth of a mile or more" (1,320 feet). -/
def urbanDistrict (maxGapFeet builtUpFeet : Nat) : Bool := maxGapFeet < 100 && 1_320 ≤ builtUpFeet

/-- § 45-93(a): 30 m.p.h. on the listed drives of Hermann, MacGregor and
Memorial Parks, 20 on Zoo Circle Drive; (b) effective "when appropriate signs
giving notice thereof shall have been erected". -/
inductive ParkDrive where
  | listedDrive | zooCircle
  deriving DecidableEq, Repr

def parkLimit (d : ParkDrive) (signed : Bool) : Option Nat :=
  if signed then some (match d with | .listedDrive => 30 | .zooCircle => 20) else none

/-! ## 3. Statements and proofs -/

/-- The one-side clause of "business district" adds nothing. -/
theorem business_district_one_side_redundant (a b : Nat) :
    businessDistrict a b = decide (300 ≤ a + b) := by
  unfold businessDistrict
  by_cases h : 300 ≤ a + b <;> simp [h] <;> omega

/-- A divided street (roadways 40 ft apart) crossing a divided street: four
intersections; crossing an undivided one: two. -/
example : intersectionsAt 2 40 2 40 = 4 ∧ intersectionsAt 2 40 1 0 = 2 ∧
    intersectionsAt 2 29 1 0 = 1 := by decide

/-- A bicycle needs a 14-inch wheel. -/
example : isBicycle true true 14 = true ∧ isBicycle true true 13 = false := by decide

/-- § 45-13's range is inside § 45-22's: every lawful § 45-13 fine is a lawful
chapter fine. -/
theorem highway_fine_within_chapter_cap (f : Cents) (h : highwayFineOk f = true) :
    chapterFineOk f = true := by
  simp only [highwayFineOk, chapterFineOk, Bool.and_eq_true] at *
  have h1 : (25 * 100 : Nat) ≤ f := of_decide_eq_true h.1
  have h2 : (f : Nat) ≤ 200 * 100 := of_decide_eq_true h.2
  exact ⟨decide_eq_true (show (1 * 100 : Nat) ≤ f by omega), decide_eq_true h2⟩

/-- Ninety-one days is too long for a temporary regulation. -/
example : temporaryRegulationValid 90 false false = true ∧
    temporaryRegulationValid 91 false false = false ∧
    temporaryRegulationValid 30 true false = false := by decide

/-- A pedestrian on a service roadway is lawful; on the main lanes, not. -/
example : highwayOffense .pedestrian true = false ∧ highwayOffense .pedestrian false = true ∧
    highwayOffense .motorVehicle false = false := by decide

/-- A parent who lets a 17-year-old ride an off-highway vehicle on a street breaks
no rule of § 45-18; letting the same child ride a minimotorbike breaks § 45-502. -/
theorem seventeen_year_old_gap :
    nevParentOffense 17 true false true = false ∧
    minimotorbikeParentOffense 17 true true = true := by decide

/-- A parent who did not permit it commits neither offense, though the
16-year-old does. -/
example : minimotorbikeParentOffense 17 true false = false ∧
    nevParentOffense 16 true false false = false ∧ nevOffense 16 true false = true := by decide

/-- Driving against a reversible-lane signal, with no one-way signs anywhere. -/
example : wrongWayOffense false true = false ∧ laneDesignationOffense true true = true := by decide

/-- An unposted alley outside any urban district: 15. A 30-foot rear-access lane
is not a § 45-2 alley but is a § 45-91 one. -/
example : limitSpecific .passengerLike ⟨true, false, false, true, none⟩ = some 15 ∧
    limitStrict .passengerLike ⟨true, false, false, true, none⟩ = some 15 ∧
    isAlley 30 true = false ∧ isSpeedAlley false true = true := by decide

/-- A 16-year-old is a minor for § 45-18; the ADA defense excuses. -/
example : nevOffense 16 true false = true ∧ nevOffense 16 true true = false := by decide

/-- A U-turn mid-block on an undivided road is unlawful even if safe. -/
example : uTurnLawful false true false false = false ∧ uTurnLawful false true true false = true :=
  by decide

/-- A no-left sign for 7:00–9:00 a.m. (minutes 420–540): barred at 8, not at 10. -/
example : turnBarred true (some (hm 7 0, hm 9 0)) (hm 8 0) = true ∧
    turnBarred true (some (hm 7 0, hm 9 0)) (hm 10 0) = false := by decide

/-- A 10 p.m. to 6 a.m. sign bars the turn at 11 p.m., not at noon. -/
example : turnBarred true (some (hm 22 0, hm 6 0)) (hm 23 0) = true ∧
    turnBarred true (some (hm 22 0, hm 6 0)) (hm 12 0) = false := by decide

/-- Turning left out of a driveway onto a two-way street outside a business
district: lawful on the narrow reading, unlawful on the wide one. -/
theorem left_out_of_driveway_two_readings :
    alleyTurnOffenseNarrow true false .left = false ∧
    alleyTurnOffenseWide true false true .left = true := by decide

/-- In a business district the readings agree. -/
theorem readings_agree_in_business_district (e : Bool) (m : Move) :
    alleyTurnOffenseNarrow true true m = alleyTurnOffenseWide true true e m := by
  cases e <;> simp [alleyTurnOffenseNarrow, alleyTurnOffenseWide]

/-- A green light does not excuse blocking the box. -/
example : blockTheBoxOffense true false true = true := by decide

/-- § 45-44: a car passing at 3 feet in good conditions is lawful; a truck needs 6. -/
example : passLawful .carOrLightTruck 1 false false 3 true = true ∧
    passLawful .truckOrCommercial 1 false false 5 true = false ∧
    passLawful .truckOrCommercial 2 true true 0 true = true := by decide

/-- The minimum distance never satisfies the rule by itself: conditions can
require more. -/
theorem minimum_not_sufficient (p : Passer) :
    safeDistance p (minPassingFeet p) false = false := by cases p <;> rfl

/-- Knowingly throwing an object at a road user who was violating some traffic
law is excused by § 45-44(d) as written. -/
theorem any_violation_excuses_throwing :
    vruOffense ⟨false, false, true, false, false, true⟩ = false ∧
    vruOffense ⟨false, false, true, false, false, false⟩ = true := by decide

/-- The defense excuses every § 45-44 offense alike. -/
theorem defense_excuses_all (f : VruFacts) (h : f.vruViolatingAnyLaw = true) :
    vruOffense f = false := by simp [vruOffense, h]

/-- § 45-57: 100 gallons of gasoline is allowed, 101 is not; a stick of
dynamite is not; the fire department's fuel run is. -/
example : elevatedFreewayOffense .flammableLiquid 100 0 false = false ∧
    elevatedFreewayOffense .flammableLiquid 101 0 false = true ∧
    elevatedFreewayOffense .explosive 0 1 false = true ∧
    elevatedFreewayOffense .flammableLiquid 500 0 true = false := by decide

/-- § 45-58: a safe-haven stop of 4 hours is enough, 3 is not; Loop 610 itself is open. -/
example : loopOffense true false false false 4 = false ∧
    loopOffense true false false false 3 = true ∧ loopOffense true true false false 0 = false :=
  by decide

/-- § 45-56: a 5% hydrocyanic solution is not class A; 5.1% is; gasoline (flash
point well under 140°F) is a flammable liquid. -/
example : hydrocyanicIsClassA 50 = false ∧ hydrocyanicIsClassA 51 = true ∧
    flammableLiquid 140 false = true ∧ flammableLiquid 141 false = false ∧
    flammableLiquid 200 true = true := by decide

/-- A numbered highway outside any urban district, nothing posted, by day, a
passenger car: 30 on the strict reading, 70 on the specific one. -/
theorem unposted_rural_highway_30_or_70 :
    let w : Where := ⟨false, false, true, true, none⟩
    limitStrict .passengerLike w = some 30 ∧ limitSpecific .passengerLike w = some 70 := by
  decide

/-- On the strict reading, with nothing posted, no limit is ever above 30. Every
rural limit of (a)(2), (a)(3) and (b) is 45 or more, so on that reading none of
them ever matters. -/
theorem strict_unposted_at_most_30 (v : VClass) (w : Where) (h : w.posted = none) :
    ∃ l, limitStrict v w = some l ∧ l ≤ 30 := by
  rcases w with ⟨al, ur, nh, dt, po⟩
  simp only at h; subst h
  cases v <;> cases al <;> cases ur <;> cases nh <;> cases dt <;> decide

/-- Inside an urban district, nothing posted, both readings give 30 (15 in an alley). -/
theorem urban_readings_agree (v : VClass) (al nh dt : Bool) :
    limitStrict v ⟨al, true, nh, dt, none⟩ = limitSpecific v ⟨al, true, nh, dt, none⟩ := by
  cases v <;> cases al <;> cases nh <;> cases dt <;> decide

/-- A 4,500-lb house trailer, named in neither house-trailer clause, gets (b)(2)'s
60/55 through "any vehicle towing any trailer". -/
theorem exact_4500_caught_by_any_trailer (nh : Bool) :
    limitSpecific .exact4500HouseTrailer ⟨false, false, nh, true, none⟩ = some 60 ∧
    limitSpecific .exact4500HouseTrailer ⟨false, false, nh, false, none⟩ = some 55 := by
  cases nh <;> decide

/-- Whether class `v` is held to no more than a passenger car at `w`. -/
def notFasterThanCar (v : VClass) (w : Where) : Bool :=
  match ruralLimit v w, ruralLimit .passengerLike w with
  | some a, some b => decide (a ≤ b)
  | _, _ => false

/-- Outside urban districts no class gets a higher limit than a passenger car in
the same place, except "all other vehicles" under (a)(3). -/
theorem heavy_never_faster_outside_urban (v : VClass) (al nh dt : Bool) (h : v ≠ .other) :
    notFasterThanCar v ⟨al, false, nh, dt, none⟩ = true := by
  cases v <;> cases al <;> cases nh <;> cases dt <;> first | decide | exact absurd rfl h

/-- A motorcycle ("other") may go 60 at night on a rural non-numbered road where
a passenger car is held to 55: (a)(3) sets 60 for "all other vehicles" with no
night limit. -/
theorem other_vehicles_faster_at_night : ruralLimit .other ⟨false, false, false, false, none⟩ = some 60 ∧
    ruralLimit .passengerLike ⟨false, false, false, false, none⟩ = some 55 := by decide

/-- A posted limit governs on both readings, in an urban district or out of one,
even above the unposted rural limit. -/
example : limitSpecific .passengerLike ⟨false, true, false, true, some 40⟩ = some 40 ∧
    limitStrict .passengerLike ⟨false, true, false, true, some 40⟩ = some 40 ∧
    limitStrict .passengerLike ⟨false, false, true, true, some 75⟩ = some 75 := by decide

/-- 35 in an unposted residential street: over the 30 prima facie limit. -/
example : speedOffense (limitSpecific .passengerLike ⟨false, true, false, true, none⟩) 35 true
    = true := by decide
/-- 25 there, but unreasonable for the conditions: still an offense under (d). -/
example : speedOffense (some 30) 25 false = true := by decide

/-- Structures 99 feet apart for a quarter mile make an urban district. -/
example : urbanDistrict 99 1_320 = true ∧ urbanDistrict 100 1_320 = false ∧
    urbanDistrict 50 1_319 = false := by decide

/-- § 45-93: Zoo Circle Drive is 20 once signed, and nothing before. -/
example : parkLimit .zooCircle true = some 20 ∧ parkLimit .zooCircle false = none := by decide

/-- Ten days of a continuing § 45-21 spill: up to $2,000. -/
example : chapterMaxForDays 10 = dollars 2_000 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def unpostedRural : OpenQuestion where
  sections := [(.TN, "541.201")]
  question := "Houston Code § 45-91(a): on an unposted street outside any urban district, \
    does the 30 m.p.h. limit of (a)(1) or the rural limits of (a)(2), (a)(3) and (b) govern?"
  assumed := "Both readings are modelled (`limitStrict`, `limitSpecific`); the specific \
    reading is likelier, given (b)'s 'The above limitations notwithstanding'."

def businessDistrictScope : OpenQuestion where
  sections := [(.TN, "541.201")]
  question := "Houston Code § 45-38(a): does 'in a business district' qualify a vehicle \
    emerging from an alley or driveway onto a two-way street, or only one turning in?"
  assumed := "Both readings are modelled (`alleyTurnOffenseNarrow`, `alleyTurnOffenseWide`)."

def vruDefenseScope : OpenQuestion where
  sections := [(.TN, "541.201"), (.TN, "551.351")]
  question := "Houston Code § 45-44(d): must the vulnerable road user's traffic violation \
    bear on the incident, or does any violation excuse every § 45-44 offense?"
  assumed := "As written: any violation excuses (`defense_excuses_all`)."

def ruralAlley : OpenQuestion where
  sections := [(.TN, "541.201")]
  question := "Houston Code § 45-91: on an unposted alley outside any urban district, does \
    (a)(1)'s 15 m.p.h. alley limit govern, or the rural limits of (a)(2), (a)(3) and (b), \
    declared for streets and highways (and, in (b), 'notwithstanding' the above)?"
  assumed := "The alley limit, on both readings (`limitStrict`, `limitSpecific`): (a)(1) is \
    the one limit that names alleys, although (c)(5) makes an alley 'a street' within the \
    rural limits' words."

theorem unpostedRural_settled : Settled unpostedRural := sorry
theorem ruralAlley_settled : Settled ruralAlley := sorry
theorem businessDistrictScope_settled : Settled businessDistrictScope := sorry
theorem vruDefenseScope_settled : Settled vruDefenseScope := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch45TrafficGeneral
