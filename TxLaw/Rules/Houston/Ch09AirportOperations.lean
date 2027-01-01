import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 9, Articles I–III: airport operations

Written from the printed code (Supplement No. 92; Chapter 9, Articles I to III
as amended through Ord. No. 2021-431), in three passes:

1. **Types** – airports, wingspan, minutes, money in cents.
2. **The text, clause by clause** – Article I: the director's trespass notice
   and six-month occupancy licenses (§ 9-4), animals (§ 9-7), lost articles
   (§ 9-8), litter and its fine (§ 9-9); Article II landside: commercial activity
   (§ 9-22), parking and passenger loading (§§ 9-33, 9-34), the parking-fee caps,
   grace period and valet floor (§ 9-35), solicitation permits and the thirteen
   prohibitions (§§ 9-71 to 9-73); Article III airside: badges and their fine
   (§§ 9-91, 9-112, 9-113), animals and bicycles, intoxication, ground handling,
   insurance (§§ 9-92 to 9-95), motorized equipment and speed limits
   (§§ 9-121 to 9-124), aircraft parking charges (§ 9-142), council authorization
   (§ 9-161), landing fees and the fixed base operator's share (§§ 9-162 to 9-164),
   unleased and common-use space (§§ 9-165, 9-166), air cargo charges (§ 9-167),
   passenger loading (§ 9-168), and aircraft fuel (§§ 9-181 to 9-187); the § 1-6
   general penalty where the article states none.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The 25 percent never applies.** § 9-163 lets a fixed base operator keep "25
  percent [of each landing fee] or the sum of $5.00, whichever is less"; since
  § 9-162(1)d. sets a $25 minimum landing fee, 25 percent is always at least
  $6.25, so the operator always keeps exactly $5 (`fbo_always_keeps_five`).
* **Two speed limits on one road?** § 9-123 sets 15 m.p.h. on "the air
  operations area and the secured area" and 25 m.p.h. on "airside service
  roads", a term § 9-1 does not define. If a service road lies inside the air
  operations area (which "includes ... any adjacent areas ... that are not
  separately secured"), both limits apply literally and 15 governs
  (`service_road_in_aoa_is_fifteen`); read as the specific rule for service
  roads, (b) sets 25 there, and otherwise (b) would do nothing on any road
  inside the area. Recorded as an open question; both readings are modelled
  (`speedingSpecific`).
* **Smaller aircraft could pay more.** The § 9-142 ranges overlap: the director
  may set a Group I–II charge up to $175 a day and a Group III one as low as
  $100 (`parking_ranges_overlap`); the same for cargo (§ 9-167). Only the
  ranges allow it; the effective rates are in the fee schedule. The wingspan
  bands themselves meet without gap or overlap (`wingspan_bands_partition`).
* **The litter fine is above the general cap.** § 9-9 sets $100 to $4,000.
  Local Government Code § 54.001(b) caps a city fine at $500, except $2,000 for
  public health and sanitation and $4,000 for "the dumping of refuse". The fine
  stands only if leaving "paper or any other type of waste" is "dumping of
  refuse" (`litter_fine_needs_dumping_reading`); recorded as an open question.
  The section itself sends conduct that also breaks the Litter Abatement Act
  (Health and Safety Code ch. 365) to the Act's penalties, which narrows what the
  $4,000 ceiling can reach. Above $500, § 1-6(b) also makes knowledge an element.
* **Hourly can cost more than daily.** § 9-35 caps hourly parking at $27.72 per
  24 hours and daily parking at $23.09 (`hourly_cap_above_daily`); not a
  contradiction, but a full day in the hourly lot may cost more.

Choices, each marked "**A choice:**" where made: a period "or any part thereof"
is rounded up; a hearing "afforded on three days' written request" (§ 9-113) is
one offered within three days of the request; an aircraft operating under no
FAR certificate part (`0`) is treated like § 9-162(2)b.'s exempt nonscheduled
aircraft; the § 1-6 general penalty ($500, each day a separate offense)
applies where an Article I–III section states none.

Not modelled: the department's duties and the director's office (§§ 9-2, 9-3,
9-6, 9-31), the zoning savings clause (§ 9-5), sterile areas and environmental
rules, which only point to state and federal law (§§ 9-10, 9-21), the traffic
engineer's designations (§ 9-32), badge issuance procedures (§ 9-111), and
removal of disabled aircraft (§ 9-141). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch09AirportOperations

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Articles I–III cite: Penal Code § 49.01 ("intoxicated",
§ 9-1, § 9-93), § 30.05 (criminal trespass, § 9-4(a)(3)), § 2.03 (defenses,
§ 9-121), Transportation Code § 521.001 et seq. (§ 9-121), and Local Government
Code § 54.001 (the cap on municipal fines). -/
def cites : List (Code × String) :=
  [(.PE, "49.01"), (.PE, "30.05"), (.PE, "2.03"), (.TN, "521.001"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["9-4", "9-7", "9-8", "9-9", "9-22", "9-33", "9-34", "9-35", "9-72", "9-73",
   "9-91", "9-92", "9-93", "9-94", "9-95", "9-112", "9-113", "9-121", "9-122", "9-123",
   "9-124", "9-142", "9-161", "9-162", "9-163", "9-164", "9-165", "9-166", "9-167",
   "9-168", "9-181", "9-182", "9-183", "9-184", "9-185", "9-186", "9-187"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

inductive Airport where
  | IAH | HOU | EFD
  deriving DecidableEq, Repr

/-- `n` units of `size`, "or any part thereof": rounded up. -/
def periods (amount size : Nat) : Nat := (amount + size - 1) / size

/-! ## 2. The text -/

/-! ### § 1-6: the general penalty where none is stated

§ 1-6(a)'s $500 fine, each day a separate offense, is Common's `generalMaxFine`. -/

/-! ### Article I -/

/-- § 9-4(a)(3): a person told by the director to depart who "fails to depart
from the city property or building shall be subject to prosecution under
§ 30.05 of the Texas Penal Code". -/
def trespassExposure (notifiedToDepart departed : Bool) : Bool := notifiedToDepart && !departed

/-- § 9-4(b)(11): "terminable written occupancy license agreements not exceeding
six months". Months. -/
def occupancyLicenseOk (months : Nat) : Bool := months ≤ 6

/-- § 9-7: "No person shall enter any city airport terminal building or airside
area with an animal in his possession", with three defenses: (1) a service
animal in actual service to a person with disabilities; (2) "securely contained
within a cage or carrier that is approved for airline use"; (3) the director's
authorization. -/
def animalOffense (withAnimal serviceAnimal carrier authorized : Bool) : Bool :=
  withAnimal && !(serviceAnimal || carrier || authorized)

/-- § 9-8: one who finds lost articles "shall deposit them with persons
authorized" by the director. -/
def lostArticleViolation (found deposited : Bool) : Bool := found && !deposited

/-- § 9-9: no waste "except in approved receptacles"; "a fine of not less than
$100.00 nor more than $4,000.00", unless the conduct is also a Litter Abatement
Act violation, which is then "prosecuted under and punishable as provided under
the Act". `none`: the Act's penalty governs instead. -/
def litterFineRange (alsoLitterAct : Bool) : Option (Cents × Cents) :=
  if alsoLitterAct then none else some (dollars 100, dollars 4_000)

/- Local Government Code § 54.001(b)'s caps on a city fine are Common's
`PenaltySubject` and `stateCap`. -/

/-! ### Article II, landside -/

/-- § 9-22(a): "no commercial activity shall take place at a city airport
without the person ... possessing either a direct contract with the city, an
airport use permit, or authority under this chapter." -/
def commercialActivityOffense (commercial contract permit chapterAuthority : Bool) : Bool :=
  commercial && !(contract || permit || chapterAuthority)

/-- §§ 9-33(a), 9-34, 9-124(a): store, park or repair a vehicle or motorized
equipment, or load or discharge passengers, only where marked or designated. -/
def placeViolation (acted designatedPlace : Bool) : Bool := acted && !designatedPlace

/-- § 9-35(a): the most the director may set, per 24-hour period, in cents. -/
inductive Lot where
  | economyUncovered | economyCovered | hourly | daily | preferred | surfaceHouEfd
  deriving DecidableEq, Repr

/-- § 9-35(a)(1)–(7): "$9.24", "$11.09", "$27.72", "$23.09", "$27.72"
(preferred), "$13.86" (surface parking at HOU and Ellington). -/
def lotCap : Lot → Cents
  | .economyUncovered => 9_24 | .economyCovered => 11_09 | .hourly => 27_72
  | .daily => 23_09 | .preferred => 27_72 | .surfaceHouEfd => 13_86

/-- § 9-35(a)(8): the rates "shall apply during each 24-hour parking period if a
vehicle remains parked ... for more than 24 hours"; (3), (6) charge "for each
24-hour period or portion". The highest charge before tax for a stay in minutes.
**A choice:** every lot counts a portion of a period as a period. -/
def maxParkingCharge (lot : Lot) (minutes : Nat) : Cents := lotCap lot * periods minutes 1440

/-- § 9-35(b): "a grace period not to exceed 30 minutes". -/
def graceOk (minutes : Nat) : Bool := minutes ≤ 30

/-- § 9-35(c): valet "to be not less than the current hourly parking rate for
garage parking". -/
def valetOk (valetFee hourlyRate : Cents) : Bool := hourlyRate ≤ valetFee

/-- § 9-35(a)(3), (6): preferred parking membership "up to $200.00" and "a
refundable deposit of $50.00 per access card". -/
def preferredOk (membership : Cents) : Bool := membership ≤ 200_00
def preferredDeposit (cards : Nat) : Cents := 50_00 * cards

/-- § 9-72(c): a solicitation permit is good "for a period of not more than
seven consecutive days. A new application must be completed ... prior to each
seven-day period or portion thereof". Permits needed for a campaign of `days`. -/
def solicitationPermitsNeeded (days : Nat) : Nat := periods days 7

/-- The thirteen prohibitions of § 9-73, as facts about one solicitor. -/
structure Solicitor where
  /-- (1) intentional offensive contact -/
  offensiveContact : Bool
  /-- (2) obstruct, delay, interfere, annoy, coerce, disturb -/
  obstructs : Bool
  /-- (3) outside a booth or designated area -/
  outsideBooth : Bool
  /-- (4) without a permit -/
  noPermit : Bool
  /-- (5) misrepresent whether printed matter is free -/
  misrepresentsCost : Bool
  /-- (6) loud or raucous noise interfering with the public -/
  loud : Bool
  /-- (7) drape or attach materials -/
  drapes : Bool
  /-- (8) alter a permit -/
  altersPermit : Bool
  /-- (9) display another's permit -/
  othersPermit : Bool
  /-- (10) after the permit expires -/
  expired : Bool
  /-- (11) for a purpose other than the application's -/
  otherPurpose : Bool
  /-- (12) misrepresent identity, purposes or affiliations -/
  misrepresentsSelf : Bool
  /-- (13) claim the permit is the city's endorsement -/
  claimsEndorsement : Bool
  deriving DecidableEq, Repr

/-- § 9-73: "It shall be unlawful for any person who is engaging in solicitation
or distributing literature ... to" do any of (1)–(13). Whether conduct is
"offensive", "annoy[s]", or "loud or raucous" is an input. -/
def Solicitor.violates (s : Solicitor) : Bool :=
  s.offensiveContact || s.obstructs || s.outsideBooth || s.noPermit || s.misrepresentsCost ||
  s.loud || s.drapes || s.altersPermit || s.othersPermit || s.expired || s.otherPurpose ||
  s.misrepresentsSelf || s.claimsEndorsement

/-! ### Article III, airside -/

/-- Where a person is, for § 9-91. -/
inductive Area where
  /-- (a) a security identification display area: the badge must be displayed -/
  | sida
  /-- (b) any other airside area: the badge must be possessed -/
  | otherAirside
  | landside
  deriving DecidableEq, Repr

/-- § 9-91(a)–(b), (d): the badge rules and the three defenses: an enplaning or
deplaning passenger, an escorted person, a uniformed flight crew member. A badge
is "properly displayed only if is worn photograph side up, on the front of the
outermost garment between the waist and neck", and (e) valid only in the area
it is meant for. -/
def badgeOffense (a : Area) (possessed displayedProperly validHere : Bool)
    (passenger escorted crew : Bool) : Bool :=
  let breach := match a with
    | .sida => !(displayedProperly && validHere)
    | .otherAirside => !(possessed && validHere)
    | .landside => false
  breach && !(passenger || escorted || crew)

/-- § 9-91(c): "unlawful for any person to counterfeit or imitate or attempt to
counterfeit or imitate an identification badge ... nor shall any person use or
exhibit, or attempt to use or exhibit, any identification badge unless he is the
actual authorized holder thereof"; (d)'s three defenses are to a prosecution
"under this section", so they reach (c) too. -/
def badgeMisuseOffense (counterfeitsOrAttempts usesOrExhibitsOrAttempts actualHolder
    passenger escorted crew : Bool) : Bool :=
  (counterfeitsOrAttempts || (usesOrExhibitsOrAttempts && !actualHolder)) &&
    !(passenger || escorted || crew)

/-- § 9-91(d): "fined not less than $50.00 nor more than $500.00". -/
def badgeFineRange : Cents × Cents := (dollars 50, dollars 500)

/-- § 9-112: "Upon lawful request, any person holding a security identification
badge shall immediately surrender the badge". -/
def surrenderViolation (lawfulRequest surrendered : Bool) : Bool := lawfulRequest && !surrendered

/-- § 9-113(a)(3): "a hearing to be afforded on three days' written request" to
one made to surrender a badge. **A choice:** the hearing is offered within three
days of the written request. Days from the request to the hearing offered. -/
def badgeHearingTimely (daysAfterRequest : Nat) : Bool := daysAfterRequest ≤ 3

/-- § 9-92: no bicycle or animal on the air operations area "except in
compliance with rules and regulations promulgated by the director". -/
def bicycleAnimalOffense (present compliesWithRules : Bool) : Bool := present && !compliesWithRules

/-- § 9-93: "It shall be unlawful to be intoxicated on city airport property";
if also a state offense (e.g. Penal Code ch. 49), "punishable as provided by
state law". Returns whether the city offense applies and whether state law sets
the punishment. -/
def intoxication (intoxicated alsoStateOffense : Bool) : Bool × Bool :=
  (intoxicated, intoxicated && alsoStateOffense)

/-- § 9-94: "No person shall provide ground handling services on any city
airport without first obtaining a ground handling permit". -/
def groundHandlingOffense (provides permitted : Bool) : Bool := provides && !permitted

/-- § 9-95: for those without a written city contract who access the airside:
"$1,000,000.00 per occurrence/aggregate" general liability, "$1,000,000.00"
combined single limit auto, workers' compensation "in statutory amounts", and
"(4) Such other insurance as the director may require" (`otherRequiredHeld`:
every such insurance is held, true when none is required). -/
def airsideInsuranceOk (underContract : Bool) (cgl auto : Cents) (workersComp : Bool)
    (otherRequiredHeld : Bool := true) : Bool :=
  underContract ||
    (1_000_000_00 ≤ cgl && 1_000_000_00 ≤ auto && workersComp && otherRequiredHeld)

/-- The three stated coverages do not do if the director requires a fourth. -/
example : airsideInsuranceOk false 1_000_000_00 1_000_000_00 true = true ∧
    airsideInsuranceOk false 1_000_000_00 1_000_000_00 true false = false := by decide

/-- § 9-121: a valid driver's license in possession to operate motorized
equipment airside; the Transportation Code ch. 521 exemptions are defenses
under Penal Code § 2.03. -/
def licenseOffense (operates hasLicense ch521Exempt : Bool) : Bool :=
  operates && !hasLicense && !ch521Exempt

/-- Motorized equipment on the airside, for § 9-122. -/
structure Equipment where
  followsSigns : Bool
  permitted : Bool
  /-- (b) operator complies with § 9-91 -/
  operatorBadged : Bool
  /-- (c) "between a terminal building and an aircraft from which passengers are
  enplaning or deplaning at the hardstands" -/
  betweenTerminalAndAircraft : Bool
  /-- (d) in the movement area -/
  inMovementArea : Bool
  radioContact : Bool
  /-- (e) in a hangar -/
  inHangar : Bool
  sparkScreens : Bool
  /-- (f) yielded to aircraft towed or maneuvered -/
  yielded : Bool
  /-- (g) passed a moving aircraft without tower clearance -/
  passedWithoutClearance : Bool
  /-- (h) between sunset and sunrise -/
  night : Bool
  lightsOn : Bool
  reflectors : Nat
  /-- (d) "operates in compliance with the radio instructions or other signals
  given by the tower" -/
  followsTower : Bool := true
  /-- (h) has working headlights, bright enough "to assure safety while
  operating at night" -/
  headlights : Bool := true
  /-- (h) the same for taillights -/
  taillights : Bool := true
  deriving DecidableEq, Repr

/-- § 9-122(a)–(h). (d): "unless the person maintains constant two-way radio
contact with the tower and operates in compliance with the radio instructions".
(h): no operation "without operating headlights and taillights", at any hour;
they "shall be kept lighted between sunset and sunrise"; "not less than one
reflector mounted on each corner", four in all.
**A choice:** the equipment has four corners. -/
def Equipment.violations (e : Equipment) : List String :=
  (if !e.followsSigns then ["(a)"] else []) ++
  (if !(e.permitted && e.operatorBadged) then ["(b)"] else []) ++
  (if e.betweenTerminalAndAircraft then ["(c)"] else []) ++
  (if e.inMovementArea && !(e.radioContact && e.followsTower) then ["(d)"] else []) ++
  (if e.inHangar && !e.sparkScreens then ["(e)"] else []) ++
  (if !e.yielded then ["(f)"] else []) ++
  (if e.passedWithoutClearance then ["(g)"] else []) ++
  (if !(e.headlights && e.taillights) || (e.night && !e.lightsOn) || e.reflectors < 4
   then ["(h)"] else [])

/-- Where the equipment is, for § 9-123; a place may be more than one. -/
structure Place where
  aoaOrSecured : Bool
  serviceRoad : Bool
  tugTunnel : Bool
  deriving DecidableEq, Repr

/-- § 9-123: "in excess of 15 miles per hour" on the air operations area and the
secured area; 25 on airside service roads; 10 in the tug tunnels at IAH or HOU.
Every limit that applies, in m.p.h. -/
def speedLimits (p : Place) : List Nat :=
  (if p.aoaOrSecured then [15] else []) ++ (if p.serviceRoad then [25] else []) ++
  (if p.tugTunnel then [10] else [])

/-- § 9-123 is broken if any applicable limit is exceeded (the literal reading). -/
def speeding (p : Place) (mph : Nat) : Bool := (speedLimits p).any (· < mph)

/-- § 9-123 with (b) read as the specific rule for service roads: on a service
road the limit is 25 (10 in a tug tunnel), whether or not the road lies in the
air operations area. -/
def speedingSpecific (p : Place) (mph : Nat) : Bool :=
  if p.tugTunnel then 10 < mph else if p.serviceRoad then 25 < mph else speeding p mph

/-! ### Aircraft parking and cargo charges -/

/-- FAA design groups by wingspan in feet, as § 9-142 states them: "up to but not
including 79 feet" (I–II), 79 to 118 (III), 118 to 171 (IV), 171 to 214 (V),
"214 feet or greater" (VI). Group I–II is `2`. -/
def group (wingspan : Nat) : Nat :=
  if wingspan < 79 then 2 else if wingspan < 118 then 3 else if wingspan < 171 then 4
  else if wingspan < 214 then 5 else 6

/-- § 9-142(a): the range per "24-hour period, or any part thereof". -/
def parkingRange : Nat → Cents × Cents
  | 2 => (dollars 70, dollars 175) | 3 => (dollars 100, dollars 200)
  | 4 => (dollars 150, dollars 250) | 5 => (dollars 200, dollars 350)
  | _ => (dollars 300, dollars 500)

/-- § 9-142(a): the highest charge for `minutes` parked. -/
def maxAircraftParking (wingspan minutes : Nat) : Cents :=
  (parkingRange (group wingspan)).2 * periods minutes 1440

/-- § 9-167(a): the range per cargo operation; Groups V and VI together. -/
def cargoRange : Nat → Cents × Cents
  | 2 => (dollars 125, dollars 250) | 3 => (dollars 225, dollars 350)
  | 4 => (dollars 325, dollars 450) | _ => (dollars 450, dollars 650)

/-- § 9-167(a): "each three-hour cargo operation ... or any part thereof not
involving livestock, or for each four-hour period or any part thereof ...
involving livestock". Charge periods for `minutes`. -/
def cargoPeriods (minutes : Nat) (livestock : Bool) : Nat :=
  periods minutes (if livestock then 240 else 180)

/-! ### Landing fees -/

/-- § 9-162(1)b.: EFD "between a minimum of $0.50 and a maximum of $1.50 per
thousand pounds of FAA maximum certified gross landing weight"; (1)d. "the
minimum landing fee for any aircraft landing at any city airport shall be
$25.00 per landing". Rate in cents per thousand pounds, weight in thousands of
pounds. -/
def efdLandingFee (rateCents weightK : Nat) : Cents := max 25_00 (rateCents * weightK)

def efdRateOk (rateCents : Nat) : Bool := 50 ≤ rateCents && rateCents ≤ 150

/-- § 9-162(1)a.: at IAH or HOU, the signatory rate "plus an administrative fee
not to exceed 25 percent", with the $25 minimum. -/
def iahHouLandingFeeMax (signatoryFee : Cents) : Cents :=
  max 25_00 (signatoryFee + signatoryFee * 25 / 100)

/-- § 9-162(2): the landing fee does not apply to (a) scheduled carriers under a
city agreement obliged to pay landing fees by it, or (b) "Nonscheduled aircraft
operating under certificates issued by the FAA pursuant to authority other than
Federal Aviation Regulation Parts 121, 125, 129 or 135", nor (1) to operators with
a written contract with the city. FAR part, `0` for none. -/
def landingFeeApplies (writtenContract scheduledUnderAgreement : Bool) (farPart : Nat) : Bool :=
  !writtenContract && !scheduledUnderAgreement && [121, 125, 129, 135].contains farPart

/-- § 9-163: the fixed base operator "may retain from each landing fee collected a
sum equal to 25 percent thereof or the sum of $5.00, whichever is less." -/
def fboShare (fee : Cents) : Cents := min (fee * 25 / 100) 5_00

/-- § 9-164(a): unlawful "to remove or attempt to remove ... any aircraft for
which a landing fee has been incurred without first paying the charges". -/
def removalOffense (feeIncurred paid removed : Bool) : Bool := feeIncurred && !paid && removed

/-- The space §§ 9-165 and 9-166 charge for. -/
inductive Space where
  /-- unleased terminal and apron space at HOU -/
  | hou
  /-- the same at Terminal A at IAH -/
  | iahTerminalA
  /-- unleased space elsewhere at IAH, which § 9-165(a) opens without (b)'s fee -/
  | iahElsewhere
  /-- § 9-166: common use areas at Terminal D and the FIS, by non-signatory airlines -/
  | iahTerminalDOrFis
  deriving DecidableEq, Repr

/-- § 9-165(b): "an administrative fee of up to 25 percent" of the consideration
for unleased space "at HOU and Terminal A at IAH"; § 9-166(c): the same "at
Terminal D and the FIS". The most payable, consideration included. -/
def spaceChargeMax (consideration : Cents) : Space → Cents
  | .iahElsewhere => consideration
  | .hou | .iahTerminalA | .iahTerminalDOrFis => consideration + consideration * 25 / 100

/-- §§ 9-165(c), 9-166(d): § 9-142 parking charges "shall only apply after the
maximum gate occupancy time allocations have expired". Minutes. -/
def gateParkingApplies (minutesAtGate allocation : Nat) : Bool := allocation < minutesAtGate

/-- § 9-161: commercial use of an airport requires authorization by city council;
§ 9-52(i) deems ground transportation in compliance with Division 3 so authorized. -/
def councilAuthorized (councilAct groundTransportCompliant : Bool) : Bool :=
  councilAct || groundTransportCompliant

/-- What an airline does with passengers, for § 9-168. -/
inductive PassengerOp where
  | load | discharge
  deriving DecidableEq, Repr

/-- § 9-168: an airline loads or discharges passengers only at terminal parking
positions, designated hardstands, or fixed base operator aprons; "In the case of
an emergency, a scheduled or non-scheduled airline may discharge passengers
elsewhere ... as directed by the aviation official". No such exception to load. -/
def passengerLoadingOk (op : PassengerOp) (listedPosition emergency asDirected : Bool) : Bool :=
  listedPosition || (op == .discharge && emergency && asDirected)

/-- In an emergency, as directed: passengers may be let off elsewhere, not taken on. -/
example : passengerLoadingOk .discharge false true true = true ∧
    passengerLoadingOk .load false true true = false ∧
    passengerLoadingOk .discharge false true false = false := by decide

/-! ### Aircraft fuel -/

/-- § 9-181: delivering aircraft fuel "without written permission from the
aviation official" is unlawful, unless under "a written agreement with the city";
§ 9-182: the endorsed application is "continuing permission ... until canceled". -/
def fuelDeliveryOffense (delivers permission writtenAgreement : Bool) : Bool :=
  delivers && !permission && !writtenAgreement

/-- § 9-183: the per-gallon fee does not apply to (1) scheduled airlines obliged
to pay a landing fee, using the fuel in scheduled service, or (2) nonscheduled
aircraft under Parts 121 and 129 obliged to pay a landing fee. Nor to a delivery
under "a written agreement with the city": § 9-181, "the provisions of this
division shall not apply" to it. -/
def fuelFeeApplies (scheduledInService : Bool) (farPart : Nat) (landingFeeObligated : Bool)
    (writtenAgreement : Bool := false) : Bool :=
  !writtenAgreement &&
  !(landingFeeObligated && (scheduledInService || farPart == 121 || farPart == 129))

/-- §§ 9-184, 9-185: payment and the receiver's statement "on or before the
tenth day" of the following month. -/
def fuelReportTimely (dayOfNextMonth : Nat) : Bool := dayOfNextMonth ≤ 10

/-- § 9-184: the payment equals "the charge per gallon ... multiplied by the
number of gallons ... delivered ... during the preceding month". -/
def fuelCharge (perGallon : Cents) (gallons : Nat) : Cents := perGallon * gallons

/-- § 9-186: both supplier and receiver "shall keep accurate records" and make
them available on request; not for deliveries under a written agreement with the
city (§ 9-181's proviso). -/
def recordsViolation (kept availableOnRequest : Bool) (writtenAgreement : Bool := false) : Bool :=
  !writtenAgreement && !(kept && availableOnRequest)

/-- Under a written agreement, neither the fee nor the records duty applies. -/
example : fuelFeeApplies false 0 false = true ∧ fuelFeeApplies false 0 false true = false ∧
    recordsViolation false false = true ∧ recordsViolation false false true = false := by decide

/-- § 9-187(c)–(d): a permittee pays gallons uplifted times the prior month's
highest capital-and-ground-rent rate per gallon, plus gallons times the highest
maintenance-and-operation rate, each the highest "paid by any licensee".
Rates in hundredths of a cent per gallon. -/
def fuelSystemFee (gallons : Nat) (capitalRates moRates : List Nat) : Nat :=
  gallons * capitalRates.foldl max 0 + gallons * moRates.foldl max 0

/-! ## 3. Statements and proofs -/

/-- Every landing fee is at least $25, so 25 percent is at least $6.25 and the
fixed base operator always keeps exactly $5. -/
theorem fbo_always_keeps_five (rate w : Nat) : fboShare (efdLandingFee rate w) = 5_00 := by
  simp only [fboShare, efdLandingFee]
  unfold Cents at *
  omega

/-- The same at IAH and HOU. -/
theorem fbo_keeps_five_everywhere (s : Cents) : fboShare (iahHouLandingFeeMax s) = 5_00 := by
  simp only [fboShare, iahHouLandingFeeMax]
  unfold Cents at *
  omega

/-- At the top EFD rate a 16,000-pound aircraft pays the $25 minimum; a 17,000-pound
one pays $25.50. -/
example : efdLandingFee 150 16 = 25_00 ∧ efdLandingFee 150 17 = 25_50 := by decide

/-- A service road in the air operations area is under both 15 and 25 m.p.h.;
20 m.p.h. there breaks § 9-123. -/
theorem service_road_in_aoa_is_fifteen :
    speedLimits ⟨true, true, false⟩ = [15, 25] ∧ speeding ⟨true, true, false⟩ 20 = true ∧
    speeding ⟨false, true, false⟩ 20 = false := by decide

/-- Under the specific-rule reading, 20 m.p.h. on that road is lawful. -/
example : speedingSpecific ⟨true, true, false⟩ 20 = false ∧
    speedingSpecific ⟨true, true, false⟩ 26 = true := by decide

/-- The wingspan bands meet: every wingspan falls in exactly one group from 2 to 6. -/
theorem wingspan_bands_partition (w : Nat) : 2 ≤ group w ∧ group w ≤ 6 := by
  simp only [group]; split <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- The boundaries: 78 feet is Group I–II, 79 is III, 213 is V, 214 is VI. -/
example : group 78 = 2 ∧ group 79 = 3 ∧ group 117 = 3 ∧ group 118 = 4 ∧ group 170 = 4 ∧
    group 171 = 5 ∧ group 213 = 5 ∧ group 214 = 6 := by decide

/-- Each range's floor and ceiling rise with the group. -/
theorem parking_ranges_rise :
    [2, 3, 4, 5].all (fun g => (parkingRange g).1 < (parkingRange (g + 1)).1 &&
      (parkingRange g).2 < (parkingRange (g + 1)).2) = true := by decide

/-- The ranges overlap: a Group I–II aircraft may be charged $175 a day, more
than the $100 floor for Group III; likewise for cargo. -/
theorem parking_ranges_overlap :
    (parkingRange 3).1 < (parkingRange 2).2 ∧ (cargoRange 3).1 < (cargoRange 2).2 := by decide

/-- A 25-hour stay is two parking periods: for a Group VI aircraft up to $1,000. -/
example : maxAircraftParking 230 (25 * 60) = dollars 1_000 := by decide

/-- A 3 h 10 min cargo operation is two periods without livestock and one with. -/
example : cargoPeriods 190 false = 2 ∧ cargoPeriods 190 true = 1 := by decide

/-- § 9-9's $4,000 ceiling is within Local Government Code § 54.001(b) only if
littering is "the dumping of refuse"; read as public health and sanitation it is
twice the $2,000 cap, and otherwise eight times the $500 cap. -/
theorem litter_fine_needs_dumping_reading :
    (litterFineRange false).map Prod.snd = some (dollars 4_000) ∧
    stateCap .dumpingRefuse = dollars 4_000 ∧ stateCap .publicHealthSanitation < dollars 4_000 ∧
    stateCap .ordinary < dollars 4_000 := by decide

/-- Above $500 with no mental state stated, § 1-6(b) makes knowledge an element
of the § 9-9 offense. -/
example : knowledgeRequired (dollars 4_000) false = true := by decide

/-- Hourly parking may cost more over a full day than daily parking. -/
theorem hourly_cap_above_daily : lotCap .daily < lotCap .hourly := by decide

/-- 25 hours in the daily lot: two periods, up to $46.18 before tax. -/
example : maxParkingCharge .daily (25 * 60) = 46_18 := by decide

/-- A 30-minute grace period is allowed; 31 is not. -/
example : graceOk 30 = true ∧ graceOk 31 = false := by decide

/-- A ten-day solicitation campaign needs two permits; seven days, one. -/
example : solicitationPermitsNeeded 10 = 2 ∧ solicitationPermitsNeeded 7 = 1 := by decide

/-- A passenger has a defense to being in the SIDA without a badge; a contractor
without one does not. -/
example : badgeOffense .sida false false false true false false = false := by decide
example : badgeOffense .sida true false true false false false = true := by decide
/-- A badge in a pocket satisfies (b) in other airside areas but not (a) in the SIDA. -/
example : badgeOffense .otherAirside true false true false false false = false := by decide

/-- § 9-91(c): wearing a co-worker's valid badge is an offense; wearing one's own
is not; a counterfeit is. -/
example : badgeMisuseOffense false true false false false false = true ∧
    badgeMisuseOffense false true true false false false = false ∧
    badgeMisuseOffense true false false false false false = true := by decide

/-- An animal in an airline-approved carrier is a defense under § 9-7. -/
example : animalOffense true false true false = false ∧ animalOffense true false false false = true :=
  by decide

/-- Driving at night without lights, with three reflectors, breaks § 9-122(h). -/
example : Equipment.violations ⟨true, true, true, false, false, false, false, false, true, false,
    true, false, 3, true, true, true⟩ = ["(h)"] := by decide

/-- § 9-122(d): in radio contact but disobeying the tower still breaks (d). -/
example : Equipment.violations
    { followsSigns := true, permitted := true, operatorBadged := true,
      betweenTerminalAndAircraft := false, inMovementArea := true, radioContact := true,
      inHangar := false, sparkScreens := false, yielded := true, passedWithoutClearance := false,
      night := false, lightsOn := false, reflectors := 4, followsTower := false } = ["(d)"] := by
  decide

/-- § 9-122(h): no working headlights breaks it even by day; (c) covers an
aircraft that is only deplaning. -/
example : Equipment.violations
    { followsSigns := true, permitted := true, operatorBadged := true,
      betweenTerminalAndAircraft := true, inMovementArea := false, radioContact := false,
      inHangar := false, sparkScreens := false, yielded := true, passedWithoutClearance := false,
      night := false, lightsOn := false, reflectors := 4, headlights := false } = ["(c)", "(h)"] := by
  decide

/-- A Part 91 private flight pays no § 9-162 landing fee; a Part 135 charter does. -/
example : landingFeeApplies false false 91 = false ∧ landingFeeApplies false false 135 = true := by
  decide

/-- A Part 135 charter obliged to pay a landing fee still pays the fuel fee;
a Part 121 charter does not. -/
example : fuelFeeApplies false 135 true = true ∧ fuelFeeApplies false 121 true = false := by decide

/-- § 9-187: 10,000 gallons at the highest capital rate (3 units) and M&O rate (2). -/
example : fuelSystemFee 10_000 [1, 3, 2] [2, 1] = 50_000 := by decide

/-- Without its own penalty, a three-day violation of § 9-94 carries up to
$1,500 under § 1-6. -/
example : generalMaxFine 3 = dollars 1_500 := by decide

/-- $1,000 of space: up to $1,250 at HOU or Terminal A; $1,000 elsewhere at IAH. -/
example : spaceChargeMax 1_000_00 .hou = 1_250_00 ∧ spaceChargeMax 1_000_00 .iahTerminalA = 1_250_00 ∧
    spaceChargeMax 1_000_00 .iahElsewhere = 1_000_00 := by decide

/-- Every one of § 9-73's thirteen prohibitions, alone, is a violation. -/
example : Solicitor.violates ⟨false, false, false, false, false, false, false, false, false,
    false, false, false, true⟩ = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def litterIsDumping : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 9-9: is depositing or leaving debris, paper or other waste at \
    an airport 'the dumping of refuse' under Local Government Code § 54.001(b)(2), so that \
    the $4,000 maximum fine is within the city's power?"
  assumed := "Not decided; the cap under each reading is stated in \
    `litter_fine_needs_dumping_reading`."

def overlappingSpeedLimits : OpenQuestion where
  sections := [(.PE, "2.03")]
  question := "Houston Code § 9-123: on an airside service road that is also within the air \
    operations area, is the limit 15 or 25 miles per hour?"
  assumed := "Not decided; the literal reading (15 governs, `service_road_in_aoa_is_fifteen`) \
    and the specific-rule reading (25, `speedingSpecific`) are both modelled."

theorem litterIsDumping_settled : Settled litterIsDumping := sorry
theorem overlappingSpeedLimits_settled : Settled overlappingSpeedLimits := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch09AirportOperations
