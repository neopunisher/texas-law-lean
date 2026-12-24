import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 26, Articles I and II: penalties and street parking

Written from the printed code (Supplement No. 92). Chapter 26 is the Parking
Ordinance (§ 26-1). This file writes out Article I's penalty section (§ 26-10)
and its enforcement powers (§ 26-6), and the street rules of Article II
(§§ 26-81 to 26-102). The other articles are in the other `Ch26*` files.

1. **Types** – a vehicle's size, a span of time in minutes (`hm 24 0` is a day), the part of the
   chapter a section belongs to.
2. **The text, clause by clause.**
3. **Statements and proofs.**

What the text leaves open or gets wrong, each stated as a theorem:

* **The 72-hour moving defense outlives the 24-hour rule.** § 26-94 lets a
  trailer or large vehicle "temporarily leased or borrowed for purposes of
  short-term moving" stay up to 72 hours, but § 26-93 makes it unlawful to
  leave any vehicle on a public street more than 24 hours, and has no such
  defense (`moving_defense_outlives_24h_rule`). The two offenses stand side by
  side and a defense to one is no defense to the other, so for a trailer
  knowingly left there the 72 hours are in practice 24.
* **An authorized trailer area is still barred in a residential district.**
  § 26-94(4) excuses parking "in area where the city has expressly authorized
  on-street parking for trailers or large vehicles", but § 26-96 bans large
  vehicles in a residential district with no such defense
  (`authorized_area_still_barred_in_residential`).
* **§ 26-95's defense is the exception again.** The section excepts "the act of
  loading or unloading" and then makes the same thing a defense; the defense
  never changes the outcome (`section_26_95_defense_is_redundant`).
* **"Parked legally and has been unattended for more than 48 hours"** (§ 26-6(c)(2))
  cannot describe a vehicle on a city street that its owner knowingly left
  there, because after 24 hours § 26-93 makes it illegal, unless state law lets it
  stay (a qualifying vehicle in a disabled space, Transportation Code
  §§ 681.006(a), 681.008(a)) (`legal_48_hours_needs_unknowing_owner_or_disabled_space`).
  The clause also reaches a vehicle left without the owner's knowledge (stolen,
  say).
* **§ 26-88 and § 26-10(b) set different penalties.** § 26-88(a) says misuse of
  a disability space is punished "as provided by chapter 681 of the Texas
  Transportation Code", a criminal fine that rises with prior convictions
  (Transportation Code § 681.011(g)–(k)) and is far lower for a vehicle with
  veteran or military plates and no placard (§ 681.011(m)–(n)); § 26-10(b) lists
  § 26-88 as a civil offense with a flat $500–$750. For a second offense the state
  range goes to $800 (`disability_repeat_exceeds_table`); for a first offense on
  veteran plates it is $25–$200 (`veteran_plate_below_table`). § 26-10(b) yields
  to "another fine ... specifically provided ... by state law", so read together
  the table agrees with state law only for a first offense of the ordinary kind.
* **The coupled-length rule makes two small units one large vehicle**
  (`two_small_units_make_a_large_vehicle`), as the text intends; worked out.

Choices, each marked "**A choice:**" where made.

Not modelled: § 26-82(c)–(d) beyond the hearing notice period, what
"primary purpose of advertising" (§ 26-97) or "principal purpose" (§ 26-98)
means (Bool inputs), § 26-99's licence agreements, the duties of officials
(§§ 26-4, 26-7). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch26General

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Article II invokes: veterans' meter exemption
(§ 26-83), disability parking (§ 26-88), the vehicle removal authority
(§ 26-6(c)), "electric bicycle" (§ 26-100), "motor-assisted scooter" (§ 26-2). -/
def cites : List (Code × String) :=
  [(.TN, "681.008"), (.TN, "681.006"), (.TN, "681.011"), (.OC, "2308.354"),
   (.TN, "664.001"), (.TN, "551.351")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["26-2", "26-6", "26-9", "26-10", "26-81", "26-82", "26-83", "26-84", "26-85",
   "26-86", "26-87", "26-88", "26-89", "26-90", "26-91", "26-92", "26-93", "26-94",
   "26-95", "26-96", "26-97", "26-98", "26-99", "26-100", "26-101", "26-102"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- The part of Chapter 26 a provision belongs to, as § 26-10 sorts them. -/
inductive Part where
  | artI
  | artII
  /-- § 26-88, parking areas for persons with disabilities -/
  | s26_88
  /-- § 26-102, motor assisted scooters -/
  | s26_102
  | artIIIdiv1 | artIIIdiv2
  | artIV | artV | artVI | artVII | artVIII | artIX | artX | artXI | artXII
  deriving DecidableEq, Repr

/-- Which part a section number of Chapter 26 falls in (by the printed
ranges of the articles and divisions). `none` for a number outside them. -/
def partOf (n : Nat) : Option Part :=
  if n = 88 then some .s26_88
  else if n = 102 then some .s26_102
  else if 1 ≤ n ∧ n ≤ 80 then some .artI
  else if 81 ≤ n ∧ n ≤ 150 then some .artII
  else if 151 ≤ n ∧ n ≤ 180 then some .artIIIdiv1
  else if 181 ≤ n ∧ n ≤ 220 then some .artIIIdiv2
  else if 221 ≤ n ∧ n ≤ 260 then some .artIV
  else if 261 ≤ n ∧ n ≤ 290 then some .artV
  else if 291 ≤ n ∧ n ≤ 370 then some .artVI
  else if 371 ≤ n ∧ n ≤ 470 then some .artVII
  else if 471 ≤ n ∧ n ≤ 600 then some .artVIII
  else if 601 ≤ n ∧ n ≤ 640 then some .artIX
  else if 641 ≤ n ∧ n ≤ 700 then some .artX
  else if 701 ≤ n ∧ n ≤ 760 then some .artXI
  else if 761 ≤ n ∧ n ≤ 788 then some .artXII
  else none

/-! ## 2. The text -/

/-! ### § 26-10: penalties -/

inductive Kind where
  | criminal | civil
  deriving DecidableEq, Repr

/-- § 26-10(a)–(b). (a) "It is a criminal offense for any person to violate any
of the provisions of this chapter other than the provisions of articles II
(except for section 26-102), IV, VI, XI, or XII of this chapter or of division
1 of article III"; (b) "It is a civil offense for any person to violate any of
the provisions of Article II ... except for section 26-102 ..., Division 1 of
Article III ..., Article IV ..., Article VI ..., Article XI ..., or Article XII". -/
def kind : Part → Kind
  | .artII | .s26_88 | .artIIIdiv1 | .artIV | .artVI | .artXI | .artXII => .civil
  | _ => .criminal

/-- § 26-10's fine range, in cents, where no other penalty is specifically
provided. (a) "a fine of not less than $1.00 nor more than $200.00; provided
that the penalty for violation of any provision of section 26-102 ... or
Article X ... shall be a fine of not less than $300.00 nor more than $500.00";
(b) the civil table: $1–$200 for Articles II, III div. 1, VI, XI, XII;
"Article II, Section 26-88 $500.00—$750.00"; "Article IV $200.00—$500.00". -/
def fineRange : Part → Cents × Cents
  | .s26_102 | .artX => (dollars 300, dollars 500)
  | .s26_88 => (dollars 500, dollars 750)
  | .artIV => (dollars 200, dollars 500)
  | _ => (dollars 1, dollars 200)

/-- Provisions of Chapter 26 that carry their own penalty, which § 26-10 yields
to ("for which another penalty is not specifically provided"):
§ 26-186(d), "Violation of this division ... punishable as provided in section
1-6" (a fine "not exceeding $500.00"), so all of Article III, division 2
(§§ 26-181 to 26-220);
§ 26-267(d) ("not less than $200.00 nor more than $500.00"; where the conduct
also violates state law, state law's punishment, see `Ch26Delinquent`);
§ 26-476(a), "Any person violating any provision of this article ... not less
than $100.00 and not more than $500.00", so all of Article VIII
(§§ 26-471 to 26-600). -/
def ownPenalty (n : Nat) : Option (Cents × Cents) :=
  if 181 ≤ n ∧ n ≤ 220 then some (0, generalFineCap)
  else if n = 267 then some (dollars 200, dollars 500)
  else if 471 ≤ n ∧ n ≤ 600 then some (dollars 100, dollars 500)
  else none

/-- § 26-372(d): "Any person who violates any provision of this subsection ...
shall be punished by a fine of not less than $150.00 nor more than $500.00 for
each violation." Only subsection (d), curbside parking in the central business
district, so it is not in `ownPenalty`, which goes by section: the rest of
§ 26-372 falls under § 26-10(a). -/
def fine26_372d : Cents × Cents := (dollars 150, dollars 500)

/-- The fine range for a violation of section `26-n` (for § 26-372(d), see
`fine26_372d`). -/
def fineFor (n : Nat) : Option (Cents × Cents) :=
  match ownPenalty n with
  | some r => some r
  | none => (partOf n).map fineRange

/-- § 26-10(c): "each day that the violation shall continue shall constitute a
separate offense." The highest total fine for a continuing violation of `days`
days. -/
def maxTotalFine (n days : Nat) : Cents :=
  match fineFor n with
  | some (_, hi) => perDay hi days
  | none => 0

/-- Transportation Code § 681.011(g)–(k), as § 26-88(a) invokes it, by prior
convictions of an offense under the section: none, $500–$750 (g); one, up to
$800 (h); two, $550–$800 (i); three, $800–$1,100 (j); four, $1,250 (k). The
corpus prints two versions of (h), with lower bounds $550 and $500. **A choice:**
the lower (see `disabilityPenalty`). Community service is not modelled. -/
def stateDisabilityFine (priors : Nat) : Cents × Cents :=
  match priors with
  | 0 => (dollars 500, dollars 750)
  | 1 => (dollars 500, dollars 800)
  | 2 => (dollars 550, dollars 800)
  | 3 => (dollars 800, dollars 1_100)
  | _ => (dollars 1_250, dollars 1_250)

/-- § 681.011(m)–(n): the no-placard offense by a vehicle with veteran or military
plates under § 504.202 or § 504.2025 (other than the (b-1) and (d) disability
plates), "Notwithstanding Subsections (g)-(k)". `priorConvictions` counts earlier
convictions of this kind of offense; `priorDismissal`, an earlier dismissal under
(o). Fines only: each tier has community service as an alternative. -/
def stateVeteranPlateFine (priorConvictions : Nat) (priorDismissal : Bool) : Cents × Cents :=
  if 2 ≤ priorConvictions || (priorDismissal && priorConvictions == 1) then (dollars 400, dollars 750)
  else if priorConvictions == 1 || priorDismissal then (dollars 200, dollars 400)
  else (dollars 25, dollars 200)

/-- § 681.011(o): "The court shall dismiss a charge for an offense described by
Subsection (m) if the person: (1) has not been previously convicted ...; (2) has
not previously received a dismissal ...; and (3) submits an application for a
specialty license plate that includes the symbol ... within six months after the
date the person was charged". -/
def dismissal681_011o (priorConvictions : Nat) (priorDismissal : Bool) (charged : Day)
    (applied : Option Day) : Bool :=
  priorConvictions == 0 && !priorDismissal &&
    applied.any fun a => decide (charged.n ≤ a.n) && decide (a.n ≤ (plusMonths charged 6).n)

/-! ### § 26-2: large vehicle -/

/-- A vehicle's dimensions, in inches, and the length of anything coupled to it. -/
structure Dims where
  heightIn : Nat
  lengthIn : Nat
  /-- length of a trailer coupled to it, `0` if none -/
  coupledIn : Nat
  deriving DecidableEq, Repr

/-- § 26-2 "Large vehicle means a 'motor vehicle' or a 'trailer' ... that is in
excess of eight feet in height ... or in excess of 22 feet in length. To the
extent that any motor vehicle is coupled or otherwise attached to a trailer,
then the motor vehicle and trailer shall together be deemed as constituting a
single large vehicle if the combined length ... exceeds 30 feet." -/
def isLarge (d : Dims) : Bool :=
  decide (8 * 12 < d.heightIn) || decide (22 * 12 < d.lengthIn) ||
  decide (30 * 12 < d.lengthIn + d.coupledIn)

/-! ### §§ 26-84 to 26-86: position on the roadway -/

/-- § 26-84: "No person shall park any vehicle upon a street or alley in such a
manner ... as to leave available less than ten feet of the width of the
roadway for free movement of vehicular traffic." Width left, in inches. -/
def blocksRoadway (widthLeftIn : Nat) : Bool := widthLeftIn < 10 * 12

/-- §§ 26-85, 26-86, 26-156: wheels "not more than 18 inches from the ...
curb or edge of the roadway". -/
def tooFarFromCurb (inches : Nat) : Bool := 18 < inches

/-! ### §§ 26-93 to 26-96: time limits and large vehicles -/

/-- Transportation Code §§ 681.006(a), 681.008(a): "a vehicle may be parked for an
unlimited period in a parking space or area that is designated specifically for
persons with physical disabilities" if it is operated by or for the person and
displays the plates or placard, or carries another state's disabled-veteran
plates (§ 681.008(a)(2)). -/
def unlimitedStay (designatedSpace operatedByOrFor platesOrPlacard otherStateVeteranPlates : Bool) :
    Bool :=
  designatedSpace && ((operatedByOrFor && platesOrPlacard) || otherStateVeteranPlates)

/-- § 26-93: "unlawful for any person to knowingly leave parked or standing in
any public street ... any vehicle for a longer continuous period of time than
24 hours." **A choice:** where state law lets the vehicle stay "for an unlimited
period" (`unlimitedStay`), the state permission prevails over the ordinance.
Against it, §§ 681.006(d) and 681.008(c) do not permit parking "at a time when or
a place where parking is prohibited", which could take in a duration limit
(`unlimitedSpaceAnd24Hours`). -/
def over24 (knowingly : Bool) (minutes : Nat) (unlimited : Bool := false) : Bool :=
  knowingly && !unlimited && decide (hm 24 0 < minutes)

/-- The facts the §§ 26-94 and 26-96 defenses turn on. -/
structure LargeFacts where
  loading : Bool
  serviceVisit : Bool
  /-- "temporarily leased or borrowed for purposes of short-term moving" -/
  moving : Bool
  /-- "in area where the city has expressly authorized on-street parking for
  trailers or large vehicles" -/
  authorizedArea : Bool
  deriving DecidableEq, Repr

/-- § 26-94 defenses: "(1) Actually in the process of being loaded or unloaded;
(2) Parked while the driver or operator is performing a service visit; (3)
Temporarily leased or borrowed for purposes of short-term moving and parked
for a period of not more than 72 hours; or (4) Parked in area where the city
has expressly authorized on-street parking". -/
def defense26_94 (f : LargeFacts) (minutes : Nat) : Bool :=
  f.loading || f.serviceVisit || (f.moving && decide (minutes ≤ hm 72 0)) || f.authorizedArea

/-- § 26-94: a trailer, semi-trailer, large vehicle, pole trailer or house
trailer on a public street "for a period of time in excess of two hours",
unless a defense applies. -/
def offense26_94 (f : LargeFacts) (minutes : Nat) : Bool :=
  decide (hm 2 0 < minutes) && !defense26_94 f minutes

/-- § 26-96: "No person shall park ... any large vehicle upon any street or
highway in any residential district", with defenses (1)–(3) of § 26-94 but
not (4). -/
def offense26_96 (f : LargeFacts) (minutes : Nat) : Bool :=
  !(f.loading || f.serviceVisit || (f.moving && decide (minutes ≤ hm 72 0)))

/-- § 26-95: a commercial or large vehicle on the street "between the hours of
2:00 a.m. and 6:00 a.m. except during the act of loading or unloading". `m` is
the minute of the day. **A choice:** "between" includes both ends. -/
def inBan26_95 (m : Nat) : Bool := inWindow (hm 2 0) (hm 6 0) m

/-- § 26-95 as the prohibition reads, with its own "except" clause. -/
def prohibited26_95 (loading : Bool) (m : Nat) : Bool := inBan26_95 m && !loading

/-- § 26-95 with its defense: "It is a defense to prosecution under this section
that the commercial or large vehicle is actually in the process of being loaded
or unloaded." -/
def offense26_95 (loading : Bool) (m : Nat) : Bool := prohibited26_95 loading m && !loading

/-! ### § 26-6(c): removal -/

/-- § 26-6(c): employees may request removal of a vehicle on a city-regulated
street that is "(1) Parked illegally; or (2) Parked legally and has been
unattended for more than 48 hours and the employee has reasonable grounds to
believe is abandoned". `abandonedBelief` is the judgment, a Bool input. The
authority is "Pursuant to Texas Occupations Code section 2308.354", whose (c)
withholds it for "a vehicle owned by an electric, gas, water, or
telecommunications utility while the vehicle is parked for the purpose of
conducting work on a facility of the utility that is located below, above, or
adjacent to the street". -/
def removable (illegal abandonedBelief : Bool) (minutes : Nat) (utilityOwned : Bool := false)
    (forWorkOnFacility : Bool := false) : Bool :=
  !(utilityOwned && forWorkOnFacility) &&
    (illegal || (!illegal && decide (hm 48 0 < minutes) && abandonedBelief))

/-! ### § 26-83: veterans at airport garages -/

/-- § 26-83(a): at Houston Airport System facilities "the time limit is set at
five consecutive 24-hour periods (days) in the parking garages, and 60 days in
the ecopark lots. Parking past the time limit requires payment at the posted
daily parking rates for each 24-hour period (day)." Limit in hours. -/
def airportLimitHours (garage : Bool) : Nat := if garage then 5 * 24 else 60 * 24

/-- The kinds of Airport System parking § 26-83(a) tells apart. -/
inductive AirportParking where
  | general | reservation | designatedValet | shortTermHourly
  deriving DecidableEq, Repr

/-- Days charged at the daily rate for a veteran's stay of `h` hours. `none`: the
exemption "shall not ... extend to parking reservations and designated valet and
short-term hourly parking", so the ordinary fee is owed for the whole stay.
**A choice:** a part of a 24-hour period past the limit is charged as a period
("for each 24-hour period"). -/
def airportDaysCharged (garage : Bool) (h : Nat) (kind : AirportParking := .general) : Option Nat :=
  match kind with
  | .general => some ((h - airportLimitHours garage + 23) / 24)
  | _ => none

/-! ### § 26-82: rental vehicles -/

/-- § 26-82(a): notice to the registered owner "within 20 days after the
issuance of the parking citation". Days after issuance. -/
def ownerNoticeTimely (day : Nat) : Bool := day ≤ 20

/-- § 26-82(b): the lessee has 30 days from issuance to appear; then the lessor
"shall, within 30 days following the date of mailing of a written default
notice ... pay". The day (counted from issuance) the lessor's payment falls
due, if the default notice is mailed on day `mailed`. Under § 1-2 the day of
the act is not counted. -/
def lessorDue (mailed : Nat) : Nat := mailed + 30

/-- The default notice can only follow the lessee's 30 days: the earliest
mailing day. -/
def earliestDefaultNotice : Nat := 31

/-- § 26-82(d): the lessor "shall be entitled to at least 20 days' prior written
notice of the hearing". -/
def hearingNoticeOk (daysBefore : Nat) : Bool := 20 ≤ daysBefore

/-! ### §§ 26-81, 26-87 to 26-92, 26-97 to 26-102 -/

/-- § 26-9: the chapter applies to drivers of federal, state, county and city
vehicles, "except as otherwise permitted in this chapter or by state statute". -/
def chapterApplies (_government permittedOtherwise : Bool) : Bool := !permittedOtherwise

/-- § 26-81: unlawful for a person "having registered in his name or owning or
operating or having in charge any vehicle, knowingly to allow or suffer or
permit the same to stop, stand or be parked ... in violation of" the parking
ordinances. -/
def liable26_81 (connected knowingly parkedInViolation : Bool) : Bool :=
  connected && knowingly && parkedInViolation

/-- § 26-87(a)–(c): no parking where signs prohibit it, nor stopping against
posted restrictions, "except when it is necessary to stop a vehicle to avoid
conflict with other traffic or in compliance with the directions of a police
officer or traffic-control device". -/
def offense26_87 (againstSign avoidConflict directed : Bool) : Bool :=
  againstSign && !avoidConflict && !directed

/-- § 26-88(b): a vehicle transporting persons with disabilities "is exempt from
payment of parking meter fees ... provided, the vehicle may not remain in the
metered zone beyond the maximum legal parking limit". (§ 26-83 gives veterans
the same at city garages and lots, again not "past the time limit".) -/
def exemptOk (minutes maxMinutes : Nat) : Bool := minutes ≤ maxMinutes


/-- § 26-89: "No person shall stop, stand or park a vehicle other than a bus in
a bus zone, or other than a taxicab in a taxi zone, ... except that the driver
of a passenger vehicle may temporarily stop therein for the purpose of and
while actually engaged in loading or unloading passengers when such stopping
does not interfere with any bus or taxicab". -/
def offense26_89 (passengerVehicle rightKind loadingPassengers interferes : Bool) : Bool :=
  !rightKind && !(passengerVehicle && loadingPassengers && !interferes)

/-- § 26-90(a), (c): no vehicle on an esplanade, median strip or traffic island;
"shall not apply to any city employee, city contractor ... or any person whose
duty it is to maintain" it. -/
def offense26_90 (onMedian maintainer : Bool) : Bool := onMedian && !maintainer

/-- § 26-91(a): parking on restricted city property "without first obtaining
permission in writing". -/
def offense26_91 (restricted writtenPermission : Bool) : Bool := restricted && !writtenPermission

/-- § 26-92: a lot operator may not permit a vehicle "to protrude over the
property line ... or to obstruct in any manner any public street or sidewalk". -/
def offense26_92 (protrudes obstructs : Bool) : Bool := protrudes || obstructs

/-- § 26-97: no vehicle "for the primary purpose of advertising, except where ...
specifically permitted". `primaryAdvertising` is a judgment, a Bool input. -/
def offense26_97 (primaryAdvertising permitted : Bool) : Bool := primaryAdvertising && !permitted

/-- § 26-98: no parking on a roadway for the principal purpose of "(1)
Displaying such vehicle for sale or rental. (2) Washing, greasing, or repairing
such vehicle, except repairs necessitated by an emergency." -/
def offense26_98 (forSale washing repairing emergency : Bool) : Bool :=
  forSale || washing || (repairing && !emergency)

/-- § 26-99(d): the traffic engineer may designate "up to 20 on-street parking
spaces" for car-share vehicles; "City council may increase the maximum". -/
def carShareCap (councilIncrease : Nat) : Nat := 20 + councilIncrease

/-- § 26-99(e)(2): notice to owners "within 200 feet"; input "received ...
within ten business days after the date of the notice will be considered". -/
def carShareNoticeReach (feet : Nat) : Bool := feet ≤ 200
def carShareInputCounted (businessDays : Nat) : Bool := businessDays ≤ 10

/-- § 26-99(g): "unlawful for any person to park a motor vehicle in a designated
car-share parking space unless the motor vehicle has a valid permit displayed". -/
def offense26_99 (inCarShareSpace permitDisplayed : Bool) : Bool :=
  inCarShareSpace && !permitDisplayed

/-- § 26-100(b): "No person shall stop, stand, or park any vehicle upon a
bicycle lane", which "shall not apply to on-street bikeways where travel lanes
are shared ... and where the city permits on-street parking". -/
def offense26_100 (inBikeLane sharedWithParking : Bool) : Bool :=
  inBikeLane && !sharedWithParking

/-- § 26-100(c): the training-class route. A first-time violator "may appear
for an instanter hearing ... within 30 days of the date of the offense", must
take the class "within 90 days of the request being granted and shall return
proof of completion within that time period", and "Upon receiving acceptable
proof" gets "a finding of not liable". Days counted from the offense (the
hearing) and from the grant (the class, and the day acceptable proof came back,
if it did). -/
def classRouteNotLiable (priorCitation : Bool) (hearingDay classDay : Nat)
    (acceptableProofDay : Option Nat) : Bool :=
  !priorCitation && decide (hearingDay ≤ 30) && decide (classDay ≤ 90) &&
    acceptableProofDay.any fun p => decide (p ≤ 90)

/-- § 26-101(a): no vehicle or scooter on public property "for the purpose of
exhibiting, placing, displaying or offering to rent any goods or services",
except (1) a division 2 article III permittee displaying the permit and renting
at a chapter 25 special event, (2) a director's agreement; and (b) not in a
commercial vehicle loading zone. -/
def offense26_101 (forRent permitAtEvent agreement loadingZone : Bool) : Bool :=
  forRent && !permitAtEvent && !agreement && !loadingZone

/-- § 26-102(b): an item with an identifiable owner is stored "for up to 30
calendar days"; "After 30 days from the date the city notified the owner or
following a reasonable, but unsuccessful attempt to locate the owner of such
item, the city may dispose of such item." **A choice:** the 30 days run only from
the notice, so a failed search allows disposal without that wait; "After 30 days
from ... or following" can also be read to ask for 30 days after the search
(`disposalAfterFailedSearch`). -/
def mayDispose (daysSinceNotice : Nat) (reasonableSearchFailed : Bool := false) : Bool :=
  decide (30 < daysSinceNotice) || reasonableSearchFailed

/-! ## 3. Statements and proofs -/

/-- § 26-102 is in Article II but criminal; Article III, division 2 is criminal;
division 1 is civil. -/
theorem kinds_of_parts :
    kind .s26_102 = .criminal ∧ kind .artII = .civil ∧ kind .artIIIdiv2 = .criminal ∧
    kind .artIIIdiv1 = .civil ∧ kind .artX = .criminal ∧ kind .artVIII = .criminal := by decide

/-- Every section number of the chapter, 1 to 788, falls in a part, so § 26-10
sorts every provision as civil or criminal. -/
theorem every_section_has_a_part (n : Nat) (h1 : 1 ≤ n) (h2 : n ≤ 788) :
    (partOf n).isSome = true := by
  unfold partOf
  simp only [apply_ite Option.isSome, Option.isSome_some, Option.isSome_none]
  by_cases a1 : n = 88; · simp [a1]
  by_cases a2 : n = 102; · simp [a2]
  simp only [a1, a2, ite_false]
  by_cases b : n ≤ 80; · simp [b, h1]
  by_cases c : n ≤ 150; · simp [b, c]; omega
  by_cases d : n ≤ 220; · simp [b, c, d]; omega
  by_cases e : n ≤ 290; · simp [b, c, d, e]; omega
  by_cases f : n ≤ 470; · simp [b, c, d, e, f]; omega
  by_cases g : n ≤ 640; · simp [b, c, d, e, f, g]; omega
  by_cases i : n ≤ 760; · simp [b, c, d, e, f, g, i]; omega
  simp [b, c, d, e, f, g, i]; omega

/-- Every § 26-10 range is a real range: the low end is below the high end. -/
theorem ranges_are_ranges (p : Part) : (fineRange p).1 < (fineRange p).2 := by
  cases p <;> decide

/-- No § 26-10 range or section penalty exceeds the § 1-6 general cap except
the § 26-88 civil fine. -/
theorem only_26_88_above_500 (p : Part) :
    generalFineCap < (fineRange p).2 ↔ p = .s26_88 := by
  cases p <;> decide

/-- A first offense on veteran plates without a placard is punished less under
state law than the § 26-10(b) table's minimum. -/
theorem veteran_plate_below_table : (stateVeteranPlateFine 0 false).2 < (fineRange .s26_88).1 := by
  decide

/-- The higher and lower state tiers. -/
example : stateDisabilityFine 2 = (dollars 550, dollars 800) ∧
    stateDisabilityFine 3 = (dollars 800, dollars 1_100) ∧
    stateDisabilityFine 4 = (dollars 1_250, dollars 1_250) := by decide
example : stateVeteranPlateFine 0 true = (dollars 200, dollars 400) ∧
    stateVeteranPlateFine 1 true = (dollars 400, dollars 750) := by decide
/-- Charged 1 January 2026, an application on 1 July still gets the dismissal. -/
example : dismissal681_011o 0 false (date 2026 1 1) (some (date 2026 7 1)) = true ∧
    dismissal681_011o 0 false (date 2026 1 1) (some (date 2026 7 2)) = false := by decide

/-- Valet service without a permit is under the general penalty; only curbside
parking in the central business district carries § 26-372(d)'s. -/
example : fineFor 372 = some (dollars 1, dollars 200) ∧ fine26_372d = (dollars 150, dollars 500) := by
  decide

/-- Worked examples: a meter overstay is $1–$200; a disability-space misuse
$500–$750; booting without a permit (Article X) $300–$500; tampering with a
city boot (§ 26-267) $200–$500, per day. -/
example : fineFor 157 = some (dollars 1, dollars 200) := by decide
example : fineFor 88 = some (dollars 500, dollars 750) := by decide
example : fineFor 644 = some (dollars 300, dollars 500) := by decide
example : fineFor 267 = some (dollars 200, dollars 500) := by decide
example : maxTotalFine 267 3 = dollars 1_500 := by decide
/-- Article VIII's own penalty covers every section of it, not only § 26-476;
Article III, division 2's § 1-6 penalty every section of that division. -/
example : fineFor 492 = some (dollars 100, dollars 500) ∧ fineFor 183 = some (0, dollars 500) := by
  decide

/-- § 26-88 against the state law it invokes: on a first offense the § 26-10(b)
row and Transportation Code § 681.011(g) agree; with one prior conviction the
state maximum is $800, above the table's $750. -/
theorem disability_repeat_exceeds_table :
    stateDisabilityFine 0 = fineRange .s26_88 ∧
    (fineRange .s26_88).2 < (stateDisabilityFine 1).2 := by decide

/-- Two 16-foot units, each small, are one large vehicle when coupled. -/
theorem two_small_units_make_a_large_vehicle :
    isLarge ⟨7 * 12, 16 * 12, 0⟩ = false ∧ isLarge ⟨7 * 12, 16 * 12, 16 * 12⟩ = true := by decide

/-- A 23-foot motor home is large on its own, whatever it tows. -/
theorem long_vehicle_is_large (h c : Nat) : isLarge ⟨h, 23 * 12, c⟩ = true := by
  simp [isLarge]

/-- § 26-94 lets a moving trailer stay 72 hours; at 48 hours it commits no
§ 26-94 offense, yet if knowingly left it is already past § 26-93's 24 hours. -/
theorem moving_defense_outlives_24h_rule :
    let f : LargeFacts := ⟨false, false, true, false⟩
    offense26_94 f (hm 48 0) = false ∧ over24 true (hm 48 0) = true := by decide

/-- For every stay from 24 hours to 72 hours the moving defense excuses § 26-94
but § 26-93 is broken. -/
theorem moving_window_is_dead (m : Nat) (h1 : hm 24 0 < m) (h2 : m ≤ hm 72 0) :
    offense26_94 ⟨false, false, true, false⟩ m = false ∧ over24 true m = true := by
  simp only [offense26_94, defense26_94, over24, hm] at *
  simp [h2, h1]

/-- An expressly authorized trailer area excuses § 26-94 but not § 26-96. -/
theorem authorized_area_still_barred_in_residential (m : Nat) :
    let f : LargeFacts := ⟨false, false, false, true⟩
    offense26_94 f m = false ∧ offense26_96 f m = true := by
  simp [offense26_94, defense26_94, offense26_96]

/-- § 26-95's defense never changes the outcome: the prohibition already
excepts loading. -/
theorem section_26_95_defense_is_redundant (loading : Bool) (m : Nat) :
    offense26_95 loading m = prohibited26_95 loading m := by
  cases loading <;> simp [offense26_95, prohibited26_95]

/-- A vehicle its owner knowingly left on the street more than 48 hours is illegal
under § 26-93 unless state law lets it stay without limit. So § 26-6(c)(2)
("parked legally ... more than 48 hours") can reach it only in that case. -/
theorem legal_48_hours_needs_unknowing_owner_or_disabled_space (m : Nat) (h : hm 48 0 < m)
    (unlimited : Bool) : over24 true m unlimited = !unlimited := by
  unfold hm at h
  have h24 : hm 24 0 < m := by unfold hm; omega
  cases unlimited <;> simp [over24, h24]

/-- A placard vehicle left 50 hours in a designated disabled space is parked
legally; if believed abandoned it is removable under § 26-6(c)(2). -/
example : over24 true (hm 50 0) (unlimitedStay true true true false) = false := by decide

/-- A water utility's truck parked against a sign for work on a main is not
removable on an employee's request. -/
example : removable true false 60 true true = false ∧ removable true false 60 true false = true := by
  decide

/-- A vehicle left without the owner's knowledge for 50 hours, believed
abandoned, is removable under § 26-6(c)(2). -/
example : over24 false (hm 50 0) = false ∧ removable false true (hm 50 0) = true := by decide

/-- A curb gap of 18 inches is lawful, 19 is not; 10 feet of roadway left is
enough, 9 feet 11 inches is not. -/
example : tooFarFromCurb 18 = false ∧ tooFarFromCurb 19 = true := by decide
example : blocksRoadway 120 = false ∧ blocksRoadway 119 = true := by decide

/-- § 26-95 at 1:59 a.m., 2 a.m. and 6 a.m. -/
example : inBan26_95 (hm 1 59) = false ∧ inBan26_95 (hm 2 0) = true ∧
    inBan26_95 (hm 6 0) = true := by decide

/-- A veteran in an airport garage for 121 hours pays one daily rate; in an
ecopark lot for 59 days, none; in short-term hourly parking the exemption does
not apply at all. -/
example : airportDaysCharged true 121 = some 1 ∧ airportDaysCharged false (59 * 24) = some 0 ∧
    airportDaysCharged true 5 .shortTermHourly = none := by decide

/-- The lessor of a rental vehicle owes nothing before day 61 after the
citation: the default notice cannot go out before day 31. -/
theorem lessor_never_due_before_61 (mailed : Nat) (h : earliestDefaultNotice ≤ mailed) :
    61 ≤ lessorDue mailed := by
  simp only [earliestDefaultNotice, lessorDue] at *; omega

/-- The bicycle-lane class route: a first offender who appears on day 30 and
finishes the class on day 90 is not liable; a repeat offender cannot use it. -/
example : classRouteNotLiable false 30 90 (some 90) = true ∧
    classRouteNotLiable true 1 1 (some 1) = false ∧
    classRouteNotLiable false 31 10 (some 10) = false ∧
    classRouteNotLiable false 30 90 (some 100) = false ∧
    classRouteNotLiable false 30 90 none = false := by decide

/-- A shared bikeway where parking is allowed is outside § 26-100(b). -/
example : offense26_100 true true = false ∧ offense26_100 true false = true := by decide

/-- Bus zones: a car stopping to drop a passenger without holding up a bus is
excused; the same stop while a bus waits is not. -/
example : offense26_89 true false true false = false ∧ offense26_89 true false true true = true := by
  decide
/-- The exception is for passenger vehicles: a box truck letting riders out is in
breach. -/
example : offense26_89 false false true false = true := by decide

/-- A disability-plate vehicle owes no meter fee for two hours in a two-hour
zone, but the third hour is overtime all the same. -/
example : exemptOk 120 120 = true ∧ exemptOk 121 120 = false := by decide

/-- Stopping against a sign on a police officer's direction is excused. -/
example : offense26_87 true false true = false ∧ offense26_87 true false false = true := by decide

/-- The owner who did not know is not liable under § 26-81. -/
example : liable26_81 true false true = false := by decide

/-- Car-share spaces: 20 unless council raises the cap. -/
example : carShareCap 0 = 20 := by decide

/-- The scooter storage period: the city may dispose of an item on day 31
after notice, not on day 30. -/
example : mayDispose 30 = false ∧ mayDispose 31 = true := by decide
/-- A reasonable but unsuccessful attempt to locate the owner is the other route. -/
example : mayDispose 0 true = true := by decide

/-- Renting from a car parked at a special event under a meter permit is
excused; without one it is not; a loading zone is outside § 26-101. -/
example : offense26_101 true true false false = false ∧
    offense26_101 true false false false = true ∧
    offense26_101 true false false true = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def movingDefenseAnd24Hours : OpenQuestion where
  sections := [(.TN, "681.008")]
  question := "Houston Code §§ 26-93, 26-94: does the 72-hour short-term-moving defense of \
    § 26-94(3) also excuse the 24-hour limit of § 26-93 for a moving trailer?"
  assumed := "No: § 26-93 has no such defense and § 1-2 gives the greater restriction \
    control (`moving_window_is_dead`)."

def disabilityPenalty : OpenQuestion where
  sections := [(.TN, "681.011")]
  question := "Houston Code §§ 26-88(a), 26-10(b): is misuse of a disability space a civil \
    offense with a flat $500–$750 fine, or punished as Transportation Code § 681.011 \
    provides, including the higher ranges for repeat offenses?"
  assumed := "The state ranges govern where they differ, since § 26-10(b) yields to a fine \
    'specifically provided ... by state law' (`disability_repeat_exceeds_table`); with one \
    prior conviction the lower of the two printed minimums ($500) applies."

def unlimitedSpaceAnd24Hours : OpenQuestion where
  sections := [(.TN, "681.006"), (.TN, "681.008")]
  question := "Houston Code § 26-93: does the 24-hour limit reach a qualifying vehicle in a \
    designated disabled space on a public street, where Transportation Code §§ 681.006(a) and \
    681.008(a) say it may be parked for an unlimited period, while §§ 681.006(d) and \
    681.008(c) do not permit parking 'at a time when or a place where parking is prohibited'?"
  assumed := "No: the state permission prevails (`over24` with `unlimitedStay`); a duration \
    limit is not read as a time or place where parking is prohibited."

def disposalAfterFailedSearch : OpenQuestion where
  sections := [(.TN, "551.351")]
  question := "Houston Code § 26-102(b): after a reasonable but unsuccessful attempt to \
    locate the owner, may the city dispose of the item at once, or only 30 days after \
    that attempt?"
  assumed := "At once: the 30 days are counted only from the notice (`mayDispose`)."

theorem disposalAfterFailedSearch_settled : Settled disposalAfterFailedSearch := sorry
theorem movingDefenseAnd24Hours_settled : Settled movingDefenseAnd24Hours := sorry
theorem disabilityPenalty_settled : Settled disabilityPenalty := sorry
theorem unlimitedSpaceAnd24Hours_settled : Settled unlimitedSpaceAnd24Hours := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch26General
