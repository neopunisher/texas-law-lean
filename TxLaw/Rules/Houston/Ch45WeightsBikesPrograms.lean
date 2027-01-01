import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 45, Articles X to XX: weights, accidents, bicycles, lanes, micromobility, traffic calming, traffic direction, minimotorbikes

Written from the printed code (Supplement No. 92), in three passes:

1. **Types** – axle groups, a collision scene, a rider, minutes of the day,
   days.
2. **The text, clause by clause** – weight limits and the unload order
   (§§ 45-271, 45-272); accident reports and loitering (§§ 45-286 to 45-288);
   bicycles on roadways and sidewalks (§§ 45-301, 45-302); bicycle helmets
   (§§ 45-325 to 45-328); restricted access lanes (§§ 45-336, 45-337); the
   micromobility and off-highway curfew, its penalty and impoundment (§§ 45-341
   to 45-343); the neighborhood traffic management program's thresholds and
   deadlines (§§ 45-361, 45-364, 45-365, 45-371, 45-373 to 45-377, 45-392 to
   45-396); traffic direction by off-duty officers (§§ 45-451, 45-452, 45-464,
   45-465); minimotorbikes (§§ 45-501, 45-502).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **An impounded scooter can become the city's before its hearing.**
  § 45-343(c): a device held "30 calendar days following notice of impoundment"
  becomes city property; (f) the owner may ask for a hearing up to "the 14th day"
  after it was secured, and (h) the hearing may be "within 21 days after" the
  request: day 35. A court that then finds no probable cause must order release
  ((k)) of what is by then city property (`hearing_can_follow_forfeiture`).
* **Which five percent?** § 45-271(b) lets an officer order a load rearranged
  when "the gross weight ... or an axle load exceeds the maximum permitted by law
  plus a tolerance allowance of five percent of the gross weight authorized by
  law". For an axle, five percent of the gross weight (80,000 lb: 4,000 lb) is
  four times five percent of the axle limit (1,000 lb); a 23,000-lb axle can be
  ordered off the road on one reading and not the other (`axle_tolerance_two_readings`).
  (The gross weight is taken as the 80,000-lb cap; where the bridge formula
  authorizes less, the gap narrows.) Separately, since (a)(1)'s limits already
  include "all enforcement tolerances", a 20,500-lb axle is an offense though no
  unload order can issue (`offense_without_unload_order`); that is consistent,
  since the tolerance governs only the officer's unload order, not the offense.
* **Two tandems may outweigh the bridge formula.** § 45-271(a)(1)'s exception
  lets two consecutive tandems carry 34,000 lb each (68,000) at 36 feet, where the
  formula gives 66,000 (`tandem_exception_exceeds_formula`). The text says
  "Notwithstanding", so the exception is meant; stated so the numbers are seen.
* **The ADA defense reaches rental stands.** § 45-341(e) is "a defense to
  prosecution under this section" for "a qualified individual with a disability",
  so it covers (c), erecting a scooter-rental structure, and (d), renting at
  night, not only riding (`ada_defense_covers_rental`).
* **Parents of 14- to 17-year-olds.** § 45-326(b) reaches a parent only of "a
  child under 14", while (a) makes every "child" (under 18) liable: for ages 14
  to 17 only the child answers (`teen_alone_liable`).
* **The traffic-direction definition is limited to peace officers.** § 45-451
  defines "Traffic direction" as "any activity by which a peace officer directs"
  traffic, with no "unless the context ... indicates" escape, yet § 45-452(a)(1)
  makes it unlawful "For any person other than a peace officer to conduct or
  engage in traffic direction". Read word for word, a civilian cannot engage in
  "traffic direction", so (a)(1) reaches no one
  (`civilian_clause_vacuous_literally`). The evident purpose (and the context)
  points to reading the definition as the activity, whoever does it; the model
  `directionOffense` takes that reading.
* **Stale state references.** § 45-271(f) requires compliance with "article
  6701d-11, section 5(a), of the Revised Civil Statutes", and § 45-328(b) points
  to "article 45.54 of the Texas Code of Criminal Procedure"; neither is in the
  current codes (`stale_ccp_article`); the Revised Civil Statutes article was
  recodified into the Transportation Code in 1995.

Checked and found consistent: on high-pressure tires the (a)(2) axle limit of
16,000 lb is the one that binds, below (a)(1)'s 20,000 (`high_pressure_axle_binds`);
the bridge formula reproduces the 34,000-lb tandem limit at four feet
(`formula_matches_tandem`); the temporary-device test (at least 90 days) and the
third meeting (90 to 210 days after placement) fit together (`third_meeting_window`).

Choices, each marked "**A choice:**" where made: "between the hours of A and
B" includes both ends; the three-year resubmission bar runs through the third
anniversary of the denial; a collision report that an incapable driver cannot
make, with no capable occupant, falls on no one; the funding-availability exception (§§ 45-376(d),
45-395(b)) reaches the director's disapprovals only; the "two or
more other vehicles" words of § 45-288(a) excuse an involved driver from the
25-foot parking rule in a pedestrian collision too; a person who hires cannot
use the § 45-452(b) defenses (1)–(3) of the person hired.

Not modelled: whether a weight permit is "reasonably necessary" (§ 45-271(c));
the program's application forms and reviews (§§ 45-362, 45-363, 45-366 to
45-369, 45-372, 45-391; administrative or procedural); the helmet fund
(§ 45-329); fees in the city fee schedule (§§ 45-343(b), 45-453).
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch45WeightsBikesPrograms

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections § 45-501 borrows its exclusions from. -/
def cites : List (Code × String) := [(.TN, "541.201"), (.TN, "551.201"), (.TN, "551.301")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["45-271", "45-272", "45-286", "45-287", "45-288", "45-301", "45-302", "45-325", "45-326",
   "45-327", "45-328", "45-336", "45-337", "45-341", "45-342", "45-343", "45-361", "45-364",
   "45-365", "45-371", "45-373", "45-374", "45-375", "45-376", "45-377", "45-392", "45-393",
   "45-394", "45-395", "45-396", "45-451", "45-452", "45-464", "45-465", "45-501", "45-502"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-! Days are Core's `Day`; times of day are minutes, `Common.hm`. -/

/-! ## 2. The text -/

/-! ### §§ 45-271, 45-272: weight -/

/-- § 45-271(a)(1): "20,000 pounds carried on any one axle"; "a tandem axle
weight in excess of 34,000 pounds"; overall "may not exceed 80,000 pounds",
all "including all enforcement tolerances". -/
def axleLimit : Nat := 20_000
def tandemLimit : Nat := 34_000
def grossLimit : Nat := 80_000

/-- § 45-271(a)(1): the bridge formula, W = 500 (LN/(N−1) + 12N + 36), "to the
nearest 500 pounds", for a group of N ≥ 2 axles whose extremes are L feet apart.
(The printed formula is garbled — "LN + 12N ÷ 36 W = 500 N-1" — and is read as
the federal bridge formula it reproduces.) Halves round up. -/
def bridgeFormula (l n : Nat) : Nat :=
  let num := l * n + (12 * n + 36) * (n - 1)
  let den := n - 1
  500 * ((2 * num + den) / (2 * den))

/-- § 45-271(a)(1): "two consecutive sets of tandem axles may carry a gross load
of 34,000 pounds each providing the overall distance between the first and last
axles ... is 36 feet or more". -/
def twoTandemsAllowed (overallFeet : Nat) : Option Nat :=
  if 36 ≤ overallFeet then some (2 * tandemLimit) else none

/-- Tires, for § 45-271(a)(2). -/
inductive Tire where
  | high | low
  deriving DecidableEq, Repr

/-- § 45-271(a)(2): no axle over "16,000 pounds on high pressure tires, and 20,000
pounds on low-pressure tires"; no wheel over 8,000 / 10,000; per inch of tire
width, 600 / 650. -/
def axleLimitTires : Tire → Nat
  | .high => 16_000 | .low => 20_000
def wheelLimit : Tire → Nat
  | .high => 8_000 | .low => 10_000
def perInchLimit : Tire → Nat
  | .high => 600 | .low => 650

/-- The axle limit that binds: the lower of (a)(1) and (a)(2). -/
def effectiveAxleLimit (t : Tire) : Nat := min axleLimit (axleLimitTires t)

/-- What takes a vehicle out of § 45-271's weight limitation: (d) "road rollers
or other road making or road repairing machinery being moved or used on a street
by the United States, the state, the city, or any contractor" performing or
preparing to perform a contract with one of them; (a)(4) a vehicle "that could be
lawfully operated upon the highways and roads within the corporate limits of the
city on December 16, 1974"; (c) a "special permit" to operate "in excess of the
load limit" (`withinSpecialPermit`: the permit covers the load carried). -/
structure WeightExemption where
  roadMachinery : Bool := false
  byGovernmentOrContractor : Bool := false
  lawfulIn1974 : Bool := false
  withinSpecialPermit : Bool := false
  deriving DecidableEq, Repr

/-- § 45-271(a)(4), (c), (d). -/
def weightLimitApplies (x : WeightExemption) : Bool :=
  !(x.roadMachinery && x.byGovernmentOrContractor) && !x.lawfulIn1974 && !x.withinSpecialPermit

/-- § 45-271(a): an axle over weight. -/
def axleOverweight (t : Tire) (axleLb : Nat) (x : WeightExemption := {}) : Bool :=
  weightLimitApplies x && effectiveAxleLimit t < axleLb

/-- § 45-271(d): exempt road machinery over the limit that is "moved over the
streets or bridges" needs the city engineer's permit first, and may be moved "not
elsewhere than over such designated routes". -/
def roadMachineryMoveOffense (x : WeightExemption)
    (overLimit movedOverStreets permit onDesignatedRoute : Bool) : Bool :=
  x.roadMachinery && x.byGovernmentOrContractor && overLimit && movedOverStreets &&
    !(permit && onDesignatedRoute)

/-- § 45-271(b): "If the load of a motor vehicle consists of livestock, the
operator shall be permitted to proceed to destination without unloading providing
the destination is within the state." -/
structure Load where
  livestock : Bool := false
  destinationInState : Bool := false
  deriving DecidableEq, Repr

def mayProceedLoaded (l : Load) : Bool := l.livestock && l.destinationInState

/-- § 45-271(b): an officer may order unloading when "the gross weight of a motor
vehicle ... exceeds the maximum permitted by law plus a tolerance allowance of
five percent of the gross weight authorized by law". `authorizedLb` is that
maximum for this vehicle (at most `grossLimit`). -/
def unloadGrossWeight (authorizedLb grossLb : Nat) (x : WeightExemption := {})
    (l : Load := {}) : Bool :=
  weightLimitApplies x && !mayProceedLoaded l && authorizedLb + authorizedLb * 5 / 100 < grossLb

/-- § 45-271(b), reading 1: the unload order needs the axle to exceed its limit
plus "five percent of the gross weight authorized by law" (80,000 lb: 4,000 lb). -/
def unloadAxleGrossReading (t : Tire) (axleLb : Nat) (x : WeightExemption := {})
    (l : Load := {}) : Bool :=
  weightLimitApplies x && !mayProceedLoaded l &&
    effectiveAxleLimit t + grossLimit * 5 / 100 < axleLb

/-- § 45-271(b), reading 2: five percent of the axle's own limit. -/
def unloadAxleOwnReading (t : Tire) (axleLb : Nat) (x : WeightExemption := {})
    (l : Load := {}) : Bool :=
  weightLimitApplies x && !mayProceedLoaded l &&
    effectiveAxleLimit t + effectiveAxleLimit t * 5 / 100 < axleLb

/-- § 45-271(g): "a fine of not less than $100.00 and not more than $200.00";
(h) "it shall not be a defense ... that they were acting without a culpable
mental state". -/
def weightFineOk (fine : Cents) : Bool := dollars 100 ≤ fine && fine ≤ dollars 200

/-- § 45-272(a): "When signs are erected giving notice thereof, no person shall
operate any vehicle with a gross weight in excess of the amounts specified on
such signs"; "signs limiting the number of axles on through vehicles shall be
official". `weightSignLb` and `axleSign` are what the signs say, if any. -/
def signedWeightOffense (weightSignLb axleSign : Option Nat) (grossLb axles : Nat)
    (throughVehicle : Bool) : Bool :=
  (match weightSignLb with | some w => decide (w < grossLb) | none => false) ||
  (match axleSign with | some a => throughVehicle && decide (a < axles) | none => false)

/-- § 45-272(b): under a "No Through Trucks" sign, no commercial vehicle "exceeding
3,000 pounds gross weight", except to deliver, pick up or store, "entering such
street at the intersection nearest the destination ... and proceeding ... no
farther than the nearest intersection thereafter". `commercial` is § 45-2's
"Truck or commercial vehicle": a motor vehicle "designed, used, or maintained
primarily for the transportation of property". -/
def noThroughTrucksOffense (signed commercial : Bool) (grossLb : Nat) (delivering enteredNearest
    leftAtNextIntersection : Bool) : Bool :=
  signed && commercial && 3_000 < grossLb &&
    !(delivering && enteredNearest && leftAtNextIntersection)

/-! ### §§ 45-286 to 45-288: accidents -/

/-- § 45-286(a): damage "in excess of $1,000.00" must be reported "within 24 hours". -/
def accidentReportRequired (damage : Cents) : Bool := dollars 1_000 < damage

def accidentReportLate (damage : Cents) (hoursToReport : Nat) : Bool :=
  accidentReportRequired damage && 24 < hoursToReport

inductive Reporter where
  | driver | occupant
  deriving DecidableEq, Repr

/-- § 45-286(a), (b): the driver reports; "Whenever the driver of a vehicle is
physically incapable of making a required accident report and there was another
occupant in the vehicle at the time of the accident capable of making a report,
such occupant or representative shall make or cause to be made such report."
`none`: nothing to report, or no one who must. **A choice:** (a) still names the
driver when there is no capable occupant, but (b) treats the incapable driver as
unable to make the report, so no one is answered. -/
def mustReportAccident (damage : Cents) (driverCapable capableOccupant : Bool) : Option Reporter :=
  if !accidentReportRequired damage then none
  else if driverCapable then some .driver
  else if capableOccupant then some .occupant
  else none

/-- § 45-287: a garage reports a vehicle showing accident or bullet damage
"within 24 hours after such vehicle is received and before any repairs". -/
def garageReportOk (hoursToReport : Nat) (repairedBeforeReport : Bool) : Bool :=
  hoursToReport ≤ 24 && !repairedBeforeReport

/-- § 45-288(a): no "driver of any motor vehicle" may park "within 25 feet" of a
collision "between two or more other vehicles or one or more vehicles and a
pedestrian"; no person may "loiter in the vicinity" (no distance is given) "or
... stand in the street within 200 feet", until the vehicles and injured are
removed; (b) exempts officials, press, ambulance drivers, passengers, witnesses
asked to stay, and authorized wreckers. `vehicleInCollision`: the parked vehicle
was one of those that collided. **A choice:** "other" is carried to the
pedestrian branch, so no involved driver is within the parking rule. Word for
word, "one or more vehicles and a pedestrian" has no "other"; but the driver who
struck a pedestrian must stop at the scene or close to it and remain
(Transportation Code § 550.021(a)). -/
def collisionScene (parkedFeet standingInStreetFeet : Option Nat) (sceneCleared exempt : Bool)
    (loitering : Bool := false) (vehicleInCollision : Bool := false) : Bool :=
  !sceneCleared && !exempt &&
  ((!vehicleInCollision &&
      (match parkedFeet with | some f => decide (f ≤ 25) | none => false)) ||
   (match standingInStreetFeet with | some f => decide (f ≤ 200) | none => false) ||
   loitering)

/-! ### §§ 45-301, 45-302: bicycles -/

/-- § 45-301: riding against a sign prohibiting bicycles on a roadway. -/
def bikeRoadwaySignOffense (signed riding : Bool) : Bool := signed && riding

/-- § 45-302: no riding on a sidewalk "within the central business district", or
where signs prohibit it; on a sidewalk, "yield the right-of-way to any pedestrian
and ... give audible signal before overtaking". -/
def sidewalkBikeOffense (inCBD signed yielded signalledBeforePassing passing : Bool) : Bool :=
  inCBD || signed || !yielded || (passing && !signalledBeforePassing)

/-! ### §§ 45-325 to 45-328: helmets -/

/-- § 45-325 "Child means any person under 18 years of age." -/
def isChild (age : Nat) : Bool := age < 18

/-- § 45-326. -/
structure HelmetFacts where
  age : Nat
  wearingHelmet : Bool
  /-- (c) "not being operated upon a public way" -/
  onPublicWay : Bool
  /-- (d) first offense, owns a helmet and promises to use it -/
  firstOffenseCured : Bool
  /-- (e) a pedicab under Chapter 46, Article III -/
  pedicab : Bool
  deriving DecidableEq, Repr

/-- § 45-326(a), with the defenses in (c)–(e): the child's offense. -/
def childHelmetOffense (f : HelmetFacts) : Bool :=
  isChild f.age && !f.wearingHelmet && f.onPublicWay && !f.firstOffenseCured && !f.pedicab

/-- § 45-326(b): the parent's offense, for "a child under 14 years of age". -/
def parentHelmetOffense (f : HelmetFacts) (parentPermitted : Bool) : Bool :=
  f.age < 14 && parentPermitted && !f.wearingHelmet && f.onPublicWay && !f.firstOffenseCured &&
    !f.pedicab

/-- What a dealer sells, for § 45-327(a). -/
inductive DealerGoods where
  | bicycle | sideCar | trailer | childCarrier | other
  deriving DecidableEq, Repr

/-- § 45-327(a): unlawful "for any dealer to sell a bicycle, bicycle side car,
trailer or child carrier without providing a written statement to the purchaser
advising of the terms of this division. The statement shall be in a form
promulgated by the chief of police." -/
def dealerSaleOffense (item : DealerGoods) (statementProvided onChiefsForm : Bool) : Bool :=
  item != .other && !(statementProvided && onChiefsForm)

/-- § 45-327(b): a dealer leasing a bicycle must provide a helmet for each child
rider or determine that each has one. -/
def dealerLeaseOffense (childRiders helmetsProvidedOrConfirmed : Nat) : Bool :=
  helmetsProvidedOrConfirmed < childRiders

/-- § 45-328(a): "not exceeding $50.00 upon first conviction and ... not exceeding
$100.00 upon the second and each subsequent conviction". -/
def helmetMaxFine (priorConvictions : Nat) : Cents :=
  if priorConvictions = 0 then dollars 50 else dollars 100

/-! ### §§ 45-336, 45-337: restricted access lanes -/

/-- § 45-337: unlawful for anyone "other than a driver or passenger within an
authorized vehicle" to use a restricted access lane during restricted hours. -/
def restrictedLaneOffense (authorizedVehicle duringRestrictedHours : Bool) : Bool :=
  !authorizedVehicle && duringRestrictedHours

/-! ### §§ 45-341 to 45-343: micromobility and off-highway vehicles -/

/-- § 45-341: "between the hours of 8:00 p.m. and 4:00 a.m. the following day".
**A choice:** both ends included. -/
def curfew (minute : Nat) : Bool := inWindow (hm 20 0) (hm 4 0) minute

inductive Device where
  | micromobility | offHighway
  deriving DecidableEq, Repr

/-- What a person did, for § 45-341. -/
inductive Act where
  /-- (a) operate on a public roadway, street, alley, sidewalk, trail or city park -/
  | operate (d : Device)
  /-- (b) as parent, allow a minor to operate a micromobility device -/
  | parentAllowsMinor (minorAge : Nat)
  /-- (c) place or keep a temporary structure for renting micromobility devices -/
  | rentalStructure
  /-- (d) rent or offer to rent -/
  | rent (d : Device)
  deriving DecidableEq, Repr

/-- § 45-341(g): affirmative defenses, available only for "Operating a
micromobility device": commuting to school or work, an emergency, official
duties, a permitted special event. -/
structure Excuses where
  adaQualified : Bool
  commuteOrEmergencyOrDutyOrEvent : Bool
  authorizedByStateLaw : Bool
  deriving DecidableEq, Repr

/-- § 45-341(a)–(e), (g). -/
def curfewOffense (a : Act) (minute : Nat) (x : Excuses) : Bool :=
  !x.adaQualified && match a with
  | .operate .micromobility => curfew minute && !x.authorizedByStateLaw &&
      !x.commuteOrEmergencyOrDutyOrEvent
  | .operate .offHighway => curfew minute && !x.authorizedByStateLaw
  | .parentAllowsMinor age => curfew minute && decide (age < 17)
  | .rentalStructure => true
  | .rent _ => curfew minute

/-- § 45-342: punished "as provided in section 1-6" (at most $500), "Each
violation ... a separate offense": the § 1-6(a) general fine, counted per violation. -/
example (violations : Nat) : generalMaxFine violations = perDay (dollars 500) violations := rfl

/-- § 45-343(c): impounded "30 calendar days following notice of impoundment", the
device "shall become and remain the property of the city". -/
def becomesCityProperty (noticeDay : Day) : Day := noticeDay.plus 30

/-- § 45-343(f): a hearing request "not later than the 14th day after the date
the micromobility device was placed in a secured facility". -/
def hearingRequestTimely (secured requested : Day) : Bool := requested ≤ secured.plus 14

/-- § 45-343(h): hearings "shall be held within 21 days after the date the
hearing request was received". The latest hearing day. -/
def latestHearing (requested : Day) : Day := requested.plus 21

/-- § 45-343(j), (k): with probable cause the owner pays removal and storage;
without it, release with no costs and full reimbursement. -/
def ownerPaysCosts (probableCause : Bool) (costs : Cents) : Cents := if probableCause then costs else 0

/-! ### Article XV: neighborhood traffic management -/

/-- § 45-361: "Designated streets may include ... local or minor collector streets,
but may not include any portion of a major collector street or a major
thoroughfare". -/
inductive StreetClass where
  | local | minorCollector | majorCollector | majorThoroughfare
  deriving DecidableEq, Repr

def mayBeDesignated : StreetClass → Bool
  | .local | .minorCollector => true
  | _ => false

/-- § 45-361: a neighborhood traffic committee of "not more than five members". -/
def committeeSizeOk (members : Nat) : Bool := members ≤ 5

/-- § 45-364(a): any device may be removed, but "If, and only if, the device to be
removed is a gate, then the removal must first be authorized by the city council". -/
def removalNeedsCouncil (isGate : Bool) : Bool := isGate

/-- § 45-365: a project that closes a street "shall require a public hearing by
city council and approval by a majority vote". -/
def closureApproved (hearingHeld : Bool) (votesFor membersVoting : Nat) : Bool :=
  hearingHeld && membersVoting < 2 * votesFor

/-- § 45-371(a): the applicant names a meeting place "Not later than 180 days
following" notice of preliminary approval, or the request is closed. -/
def requestClosed (approvedNotice : Day) (placeNamed : Option Day) (today : Day) : Bool :=
  match placeNamed with
  | some d => approvedNotice.plus 180 < d
  | none => approvedNotice.plus 180 < today

/-- §§ 45-371(d), 45-375(b), 45-376(d): written comments count only if received
"within 14 days after the meeting". -/
def commentCounts (meeting received : Day) : Bool := received ≤ meeting.plus 14

/-- §§ 45-371(b), 45-376(c), 45-394(a): notice to "all property owners and
residents within one-half mile" (2,640 feet); §§ 45-371(c), 45-394(b) "effective
when deposited in the U.S. mail". -/
def withinNoticeRadius (feet : Nat) : Bool := feet ≤ 2_640

/-- § 45-373: what the director "shall consider" for a volume control project.
Percentages in whole percent. -/
structure VolumeStudy where
  cutThroughPct : Nat
  dailyVolume : Nat
  /-- percent of observed speeds at or above the limit plus 3 m.p.h. -/
  speedersPct : Nat
  /-- percent of daily volume in trucks with more than two axles -/
  bigTruckPct : Nat
  specialConditions : Bool
  deriving DecidableEq, Repr

/-- § 45-373(1)–(4): the factors met. (The director considers them; the text sets
no rule that any one suffices.) -/
def volumeFactors (s : VolumeStudy) : List Nat :=
  (if 20 ≤ s.cutThroughPct || 750 ≤ s.dailyVolume then [1] else []) ++
  (if 15 ≤ s.speedersPct then [2] else []) ++
  (if 8 ≤ s.bigTruckPct then [3] else []) ++
  (if s.specialConditions then [4] else [])

/-- §§ 45-373(2), 45-392(b)(1): the speed that counts as speeding: "the posted speed
limit plus three miles per hour or, where there is no posted speed limit, the
authorized speed limit pursuant to section 45-91(a)(1) ... plus three" (30 + 3). -/
def speedingThreshold (posted : Option Nat) : Nat := posted.getD 30 + 3

/-- § 45-392(b)(1), (2): the factors met on a minor collector. (The director
"shall consider" them; the text sets no threshold that must be met.) -/
def speedFactors (speedersPct : Nat) (special : Bool) : List Nat :=
  (if 15 ≤ speedersPct then [1] else []) ++ (if special then [2] else [])

/-- § 45-392(a): a speed control project on a local street "shall be eligible";
(b) on a minor collector "The director shall determine, based upon all available
information", whether it is eligible. -/
def speedControlEligible (c : StreetClass) (directorFinds : Bool) : Bool :=
  match c with
  | .local => true
  | .minorCollector => directorFinds
  | _ => false

/-- § 45-374: the interdepartmental review committee shall not approve a plan that
would deny or materially impede pedestrian access, unreasonably hurt mobility,
not be the least restrictive device, leave a property with no direct access to
an abutting street, or significantly delay emergency vehicles (all judgments). -/
def irCommitteeMayApprove (impedesPedestrians hurtsMobility notLeastRestrictive
    cutsOffProperty delaysEmergency : Bool) : Bool :=
  !(impedesPedestrians || hurtsMobility || notLeastRestrictive || cutsOffProperty ||
    delaysEmergency)

/-- § 45-376(b), § 45-395(b): a temporary device stays "not less than 90 days"
(unless it threatens public safety); § 45-376(c)(3): the third meeting "At least
90 but no more than 210 days following the placement". -/
def testLongEnough (placed removedOrDecided : Day) (threat : Bool) : Bool :=
  threat || placed.plus 90 ≤ removedOrDecided

def thirdMeetingTimely (placed meeting : Day) : Bool :=
  placed.plus 90 ≤ meeting && meeting ≤ placed.plus 210

/-- Who turned the project down, which decides what lifts the three-year bar. -/
inductive Denial where
  /-- §§ 45-373, 45-392(b): the director finds it ineligible -/
  | ineligible
  /-- § 45-374: the interdepartmental review committee or city attorney denies -/
  | committeeOrAttorney
  /-- §§ 45-376(a), (d), 45-395(a), (b): the director disapproves the concept plan -/
  | director
  /-- §§ 45-377(c), 45-396(c): the city council denies the request -/
  | council
  deriving DecidableEq, Repr

/-- After a denial, "the same or a similar project" may not come back "for a
period of three years". All but the council's bar (§§ 45-377(c), 45-396(c), which
state no exception) give way to "a significant change" in traffic that in the
director's judgment prompts an earlier review. §§ 45-376(d), 45-395(b):
"Notwithstanding anything to the contrary herein", the bar "shall not apply" to a
plan the director "modified, approved ... or disapproved solely due to funding
availability". **A choice:** that reaches the director's disapprovals under
(a) as well, not the other denials. **A choice:** the day of the denial is not
counted and the bar runs through the third anniversary. (§ 1-2 says "year" means
"a calendar year", which could be read to count January-to-December years
instead.) -/
def mayResubmit (who : Denial) (denied filed : Day) (significantChange fundingOnly : Bool) :
    Bool :=
  (match who with
    | .ineligible | .committeeOrAttorney => significantChange
    | .director => significantChange || fundingOnly
    | .council => false) ||
  decide (plusYears denied 3 < filed)

/-- § 45-393: the director may materially modify a speed control plan before it goes
to council only if the fire department approves, residents within a half mile are
told in time for council to hear them, and the modified plan is tested. -/
def modificationAllowed (fireApproves residentsNotified tested : Bool) : Bool :=
  fireApproves && residentsNotified && tested

/-! ### Article XVIII: traffic direction -/

/-- § 45-452(a): the rule runs "between 6:00 a.m. and 7:00 p.m. on any Monday,
Tuesday, Wednesday, Thursday, or Friday, other than a holiday observed by the
closure of city offices". **A choice:** both ends included. -/
def directionHours (holiday : Holidays) (d : Day) (minute : Nat) : Bool :=
  isBusinessDay holiday d && inWindow (hm 6 0) (hm 19 0) minute

/-- Where the direction takes place (§ 45-451). -/
inductive DirectionPlace where
  | street
  /-- other property so close to a street that the activity affects the flow on it -/
  | propertyAffectingStreet
  | elsewhere
  deriving DecidableEq, Repr

/-- What is being done, for the § 45-451 definition. -/
structure DirectionActivity where
  place : DirectionPlace := .street
  /-- "for the purpose of facilitating ingress or egress to a street in the city
  from another street, a private street, parking lot, parking garage or other
  private property" -/
  forIngressOrEgress : Bool := true
  /-- "in connection with any construction occurring within or upon a street by
  personnel employed for that purpose, as authorized by chapter 472" -/
  constructionPersonnel : Bool := false
  deriving DecidableEq, Repr

/-- § 45-451 "Traffic direction", apart from who does it; "The term shall not
include" the construction case. -/
def isTrafficDirection (a : DirectionActivity) : Bool :=
  a.place != .elsewhere && a.forIngressOrEgress && !a.constructionPersonnel

/-- Who is directing traffic. -/
inductive Director where
  | civilian
  | onDutyOtherJurisdictionInTerritory
  | offDutyOfficer
  | officerInEmergencyUnpaid
  /-- § 45-452(b)(3): a guard has the defense only "acting pursuant to chapter
  541", "for the protection of children going to or leaving school" and "within a
  school crossing zone" -/
  | schoolCrossingGuard (underCh541 forSchoolChildren inSchoolCrossingZone : Bool)
  | authorizedByLaw
  deriving DecidableEq, Repr

/-- § 45-452(b)(1)–(4): the affirmative defenses "to prosecution under this
section" that "The actor" has. -/
def actorDefense : Director → Bool
  | .onDutyOtherJurisdictionInTerritory | .officerInEmergencyUnpaid | .authorizedByLaw => true
  | .schoolCrossingGuard ch541 children zone => ch541 && children && zone
  | .civilian | .offDutyOfficer => false

/-- § 45-452(a)(1), (2) with the (b) defenses: unlawful traffic direction.
`permit`: a traffic control permit "for that activity has been issued". -/
def directionOffense (holiday : Holidays) (d : Day) (minute : Nat) (who : Director)
    (permit : Bool) (act : DirectionActivity := {}) : Bool :=
  isTrafficDirection act && directionHours holiday d minute && !actorDefense who &&
    match who with
    | .offDutyOfficer => !permit
    | _ => true

/-- § 45-452(a)(3): unlawful "to hire, employ or otherwise cause, suffer or
permit any person to conduct or engage in traffic direction for or on behalf of
such person, unless a traffic control permit has been issued".
`causesAnotherToDirect`: the other person directs "for or on behalf of" the one
charged. The (b) defenses are for "The actor", the person prosecuted. (1)–(3)
require that he himself be directing; (4) asks only that he be "expressly
authorized by law to conduct or engage in traffic direction"
(`hirerAuthorizedByLaw`). **A choice:** the hirer cannot use a defense that the
person hired would have. -/
def directionHirerOffense (holiday : Holidays) (d : Day) (minute : Nat)
    (causesAnotherToDirect permit : Bool) (act : DirectionActivity := {})
    (hirerAuthorizedByLaw : Bool := false) : Bool :=
  isTrafficDirection act && directionHours holiday d minute && causesAnotherToDirect && !permit &&
    !hirerAuthorizedByLaw

/-- § 45-451, word for word: "Traffic direction means any activity by which a
peace officer directs vehicular or pedestrian traffic". Whether what the actor
does is "traffic direction" on that literal reading (a civilian, or a crossing
guard who is not a peace officer, cannot do it). -/
def isTrafficDirectionLiteral : Director → Bool
  | .civilian | .schoolCrossingGuard .. => false
  | _ => true

/-- § 45-452(a) on the literal § 45-451 definition. -/
def directionOffenseLiteral (holiday : Holidays) (d : Day) (minute : Nat)
    (who : Director) (permit : Bool) (act : DirectionActivity := {}) : Bool :=
  isTrafficDirectionLiteral who && directionOffense holiday d minute who permit act

/-- § 45-464(c): a permit may be terminated for noncompliance "upon ten days' prior
written notice"; (b) no direction until "the permit holder has prepaid". -/
def terminationEffective (notice : Day) : Day := notice.plus 10

/-- § 45-465(a): services "limited to traffic direction at the times and places
described in the permit". -/
def withinPermit (atPermittedTimeAndPlace prepaid suspended : Bool) : Bool :=
  atPermittedTimeAndPlace && prepaid && !suspended

/-- How the person charged broke a permit's terms, for § 45-452(a)(4). -/
inductive PermitViolator where
  | conducts (who : Director)
  /-- "hire, employ or otherwise cause, suffer or permit another";
  `authorizedByLaw` is the (b)(4) defense of the person charged -/
  | causesAnother (authorizedByLaw : Bool)
  deriving DecidableEq, Repr

/-- § 45-452(a)(4): unlawful "to conduct or engage in, or hire, employ or
otherwise cause, suffer or permit another to conduct or engage in, traffic
direction in violation of the terms of a traffic control permit", in the (a)
hours. The terms include §§ 45-464(b) and 45-465; `otherTermBroken` is any other
term of the permit. One who conducts has the (b) defenses (`actorDefense`); one
who causes another to has (b)(4) if it is his own (**a choice**, as under (a)(3):
not the defenses of the person conducting). -/
def permitTermsOffense (holiday : Holidays) (d : Day) (minute : Nat)
    (violator : PermitViolator) (atPermittedTimeAndPlace prepaid suspended otherTermBroken : Bool)
    (act : DirectionActivity := {}) : Bool :=
  isTrafficDirection act && directionHours holiday d minute &&
    (match violator with | .conducts who => !actorDefense who | .causesAnother own => !own) &&
    (!withinPermit atPermittedTimeAndPlace prepaid suspended || otherTermBroken)

/-! ### Article XX: minimotorbikes -/

/-- § 45-501: a minimotorbike has an electric motor or an engine "having a piston
displacement of less than 50 cubic centimeters", "not more than two wheels" on the
ground, a seat, is "not designed for use on a highway", and cannot be titled; it is
not a golf cart, moped, motorcycle, tractor, electric bicycle, motor-driven cycle,
motorized mobility device, assistive device, neighborhood electric vehicle or
motor assisted scooter. -/
def isMinimotorbike (electric : Bool) (cc wheels : Nat) (seat notForHighway untitleable
    excludedKind : Bool) : Bool :=
  (electric || cc < 50) && wheels ≤ 2 && seat && notForHighway && untitleable && !excludedKind

/-- What the person charged did, for § 45-502(a). -/
inductive MinimotorbikeRole where
  | ridesOrOperates
  /-- "as the parent or guardian of a child ... permits the child to ride or operate" -/
  | parentPermits (childAge : Nat)
  | neither
  deriving DecidableEq, Repr

/-- § 45-502(a): an offense to ride one, or as a parent to permit "a child younger
than 18 years of age" to ride one, on any roadway, street, alley, sidewalk or park
within the city (`onPublicWay`); (b) "a fine of not more than $500.00".
`minimotorbike` is § 45-501's term (`isMinimotorbike`). -/
def minimotorbikeOffense (minimotorbike : Bool) (role : MinimotorbikeRole)
    (onPublicWay : Bool) : Bool :=
  minimotorbike && onPublicWay && match role with
  | .ridesOrOperates => true
  | .parentPermits age => decide (age < 18)
  | .neither => false

def minimotorbikeFineOk (fine : Cents) : Bool := fine ≤ dollars 500

/-! ## 3. Statements and proofs -/

/-- On high-pressure tires the 16,000-lb axle limit of (a)(2) binds; on low
pressure, the two agree at 20,000. -/
theorem high_pressure_axle_binds :
    effectiveAxleLimit .high = 16_000 ∧ effectiveAxleLimit .low = 20_000 := by decide

/-- The bridge formula for two axles four feet apart gives the tandem limit. -/
theorem formula_matches_tandem : bridgeFormula 4 2 = tandemLimit := by decide

/-- Two tandems 36 feet apart: the exception allows 68,000 lb; the formula 66,000. -/
theorem tandem_exception_exceeds_formula :
    twoTandemsAllowed 36 = some 68_000 ∧ bridgeFormula 36 4 = 66_000 := by decide

/-- A five-axle group over 51 feet reaches the 80,000-lb gross cap. -/
example : bridgeFormula 51 5 = 80_000 := by decide

/-- A 23,000-lb axle on low-pressure tires: no unload order on the gross-weight
reading (20,000 + 4,000 = 24,000), an unload order on the own-limit reading
(20,000 + 1,000 = 21,000). -/
theorem axle_tolerance_two_readings :
    unloadAxleGrossReading .low 23_000 = false ∧ unloadAxleOwnReading .low 23_000 = true := by
  decide

/-- A 20,500-lb axle: an offense (the limit is "including all enforcement tolerances"),
yet no unload order on either reading. -/
theorem offense_without_unload_order :
    axleOverweight .low 20_500 = true ∧ unloadAxleGrossReading .low 20_500 = false ∧
    unloadAxleOwnReading .low 20_500 = false := by decide

/-- The own-limit reading always orders unloading at least as soon as the gross reading. -/
theorem own_reading_stricter (t : Tire) (w : Nat) (x : WeightExemption) (l : Load)
    (h : unloadAxleGrossReading t w x l = true) : unloadAxleOwnReading t w x l = true := by
  cases t <;> simp_all [unloadAxleGrossReading, unloadAxleOwnReading, effectiveAxleLimit,
    axleLimit, axleLimitTires, grossLimit] <;> omega

/-- A city road roller with 25,000 lb on an axle is not over weight, nor is a load
under a special permit; moving the roller over the streets without the engineer's
permit is the (d) offense. -/
example : axleOverweight .low 25_000 ⟨true, true, false, false⟩ = false ∧
    unloadAxleOwnReading .low 25_000 ⟨true, true, false, false⟩ = false ∧
    axleOverweight .low 25_000 ⟨false, false, true, false⟩ = false ∧
    axleOverweight .low 25_000 { withinSpecialPermit := true } = false ∧
    axleOverweight .low 25_000 = true ∧
    roadMachineryMoveOffense ⟨true, true, false, false⟩ true true false false = true ∧
    roadMachineryMoveOffense ⟨true, true, false, false⟩ true true true true = false := by decide

/-- A Texas-bound livestock load goes on; a 90,000-lb truck with legal axles may be
ordered to unload. -/
example : unloadAxleGrossReading .low 30_000 {} ⟨true, true⟩ = false ∧
    unloadAxleOwnReading .low 30_000 {} ⟨true, true⟩ = false ∧
    unloadAxleGrossReading .low 30_000 {} ⟨true, false⟩ = true ∧
    unloadGrossWeight grossLimit 90_000 = true ∧ unloadGrossWeight grossLimit 84_000 = false ∧
    unloadGrossWeight grossLimit 90_000 {} ⟨true, true⟩ = false := by decide

/-- A 20,000-lb vehicle on a street signed 10,000 lb; a three-axle through vehicle
under a two-axle sign. -/
example : signedWeightOffense (some 10_000) none 20_000 2 false = true ∧
    signedWeightOffense none (some 2) 20_000 3 true = true ∧
    signedWeightOffense none (some 2) 20_000 3 false = false := by decide

/-- § 45-272(b): a 5,000-lb truck making a delivery the short way is lawful; driving
through is not; a 3,000-lb van is never caught, nor a 5,000-lb passenger SUV. -/
example : noThroughTrucksOffense true true 5_000 true true true = false ∧
    noThroughTrucksOffense true true 5_000 false false false = true ∧
    noThroughTrucksOffense true true 3_000 false false false = false ∧
    noThroughTrucksOffense true false 5_000 false false false = false := by decide

/-- $1,000 of damage needs no report; $1,001 does, within 24 hours. -/
example : accidentReportRequired (dollars 1_000) = false ∧
    accidentReportLate (dollars 1_001) 25 = true ∧
    accidentReportLate (dollars 1_001) 24 = false := by decide

/-- An unconscious driver's capable passenger must report $5,000 of damage. -/
example : mustReportAccident (dollars 5_000) false true = some .occupant ∧
    mustReportAccident (dollars 5_000) true true = some .driver ∧
    mustReportAccident (dollars 500) false true = none := by decide

/-- Loitering beside an uncleared collision is an offense with no distance; a
driver's own collided car 0 feet away is not "parked" under (a). -/
example : collisionScene none none false false (loitering := true) = true ∧
    collisionScene (some 0) none false false (vehicleInCollision := true) = false := by decide

/-- Parked 20 feet from an uncleared collision: an offense; 30 feet: not; a
reporter: exempt. -/
example : collisionScene (some 20) none false false = true ∧
    collisionScene (some 30) none false false = false ∧
    collisionScene (some 20) none false true = false ∧
    collisionScene none (some 150) false false = true := by decide

/-- A 15-year-old riding bare-headed on a street: the child's offense, not the parent's. -/
theorem teen_alone_liable (age : Nat) (h1 : 14 ≤ age) (h2 : age < 18) :
    childHelmetOffense ⟨age, false, true, false, false⟩ = true ∧
    parentHelmetOffense ⟨age, false, true, false, false⟩ true = false := by
  simp only [childHelmetOffense, parentHelmetOffense, isChild]
  constructor
  · simp; omega
  · simp; omega

/-- A 10-year-old: both the child and a permitting parent. -/
example : childHelmetOffense ⟨10, false, true, false, false⟩ = true ∧
    parentHelmetOffense ⟨10, false, true, false, false⟩ true = true := by decide

/-- Riding in a private driveway, or a first offender who has bought a helmet: no offense. -/
example : childHelmetOffense ⟨10, false, false, false, false⟩ = false ∧
    childHelmetOffense ⟨10, false, true, true, false⟩ = false := by decide

/-- $50 first, $100 after. -/
example : helmetMaxFine 0 = dollars 50 ∧ helmetMaxFine 3 = dollars 100 := by decide

/-- Selling a child carrier with no written statement. -/
example : dealerSaleOffense .childCarrier false false = true ∧
    dealerSaleOffense .childCarrier true true = false := by decide

/-- A dealer leasing to a family with three children who has one helmet to give. -/
example : dealerLeaseOffense 3 1 = true ∧ dealerLeaseOffense 3 3 = false := by decide

def none' : Excuses := ⟨false, false, false⟩

/-- 8 p.m. and 4 a.m. are curfew; 4:01 a.m. and 7:59 p.m. are not. -/
example : curfew (hm 20 0) = true ∧ curfew (hm 4 0) = true ∧ curfew (hm 4 1) = false ∧
    curfew (hm 19 59) = false := by decide

/-- Riding a scooter home from work at 11 p.m. is excused; an off-highway vehicle
on the same trip is not. -/
example : curfewOffense (.operate .micromobility) (hm 23 0) ⟨false, true, false⟩ = false ∧
    curfewOffense (.operate .offHighway) (hm 23 0) ⟨false, true, false⟩ = true := by decide

/-- The ADA defense excuses a rental stand and renting at night. -/
theorem ada_defense_covers_rental (m : Nat) :
    curfewOffense .rentalStructure m ⟨true, false, false⟩ = false ∧
    curfewOffense (.rent .micromobility) m ⟨true, false, false⟩ = false := by
  simp [curfewOffense]

/-- A rental stand is unlawful at any hour without that defense. -/
example : curfewOffense .rentalStructure (hm 12 0) none' = true := by decide

/-- A parent of a 16-year-old riding at 9 p.m.: an offense; of a 17-year-old: not. -/
example : curfewOffense (.parentAllowsMinor 16) (hm 21 0) none' = true ∧
    curfewOffense (.parentAllowsMinor 17) (hm 21 0) none' = false := by decide

/-- Notice and storage on day 0, a request on day 14, a hearing on day 35: the
device became city property on day 30. -/
theorem hearing_can_follow_forfeiture :
    hearingRequestTimely ⟨0⟩ ⟨14⟩ = true ∧ latestHearing ⟨14⟩ = ⟨35⟩ ∧
    becomesCityProperty ⟨0⟩ = ⟨30⟩ ∧ becomesCityProperty ⟨0⟩ < latestHearing ⟨14⟩ := by decide

/-- Whenever the request comes more than 9 days after the notice, the latest lawful
hearing is after the forfeiture day. -/
theorem late_request_outruns_forfeiture (notice r : Day) (h : notice.plus 9 < r) :
    becomesCityProperty notice < latestHearing r := by
  have h' : notice.n + 9 < r.n := h
  show notice.n + 30 < r.n + 21; omega

/-- A gate needs council to come out; a speed cushion does not. -/
example : removalNeedsCouncil true = true ∧ removalNeedsCouncil false = false := by decide

/-- Nine of 17 voting is a majority; 8 is not. -/
example : closureApproved true 9 17 = true ∧ closureApproved true 8 17 = false := by decide

/-- 180 days to name a place: day 180 is in time, 181 is not. -/
example : requestClosed ⟨0⟩ (some ⟨180⟩) ⟨200⟩ = false ∧
    requestClosed ⟨0⟩ (some ⟨181⟩) ⟨200⟩ = true ∧ requestClosed ⟨0⟩ none ⟨181⟩ = true := by decide

/-- A comment on day 14 after the meeting counts; day 15 does not. -/
example : commentCounts ⟨0⟩ ⟨14⟩ = true ∧ commentCounts ⟨0⟩ ⟨15⟩ = false := by decide

/-- § 45-373: a street with 800 vehicles a day, 20% speeders, 5% big trucks meets
factors (1) and (2). -/
example : volumeFactors ⟨10, 800, 20, 5, false⟩ = [1, 2] := by decide

/-- An unposted street: 33 m.p.h. counts as speeding for the study. -/
example : speedingThreshold none = 33 ∧ speedingThreshold (some 25) = 28 := by decide

/-- Local streets are eligible for speed control without a study; major collectors never. -/
example : speedControlEligible .local false = true ∧
    speedControlEligible .majorCollector true = false := by decide

/-- A minor collector with 10% speeders and no special condition is eligible if
the director so determines. -/
example : speedFactors 10 false = [] ∧ speedControlEligible .minorCollector true = true := by
  decide

/-- A temporary device decided on at day 89 was not tested long enough; the third
meeting at day 90 or 210 is in time, 211 is not. -/
example : testLongEnough ⟨0⟩ ⟨89⟩ false = false ∧ testLongEnough ⟨0⟩ ⟨90⟩ false = true ∧
    thirdMeetingTimely ⟨0⟩ ⟨90⟩ = true ∧ thirdMeetingTimely ⟨0⟩ ⟨210⟩ = true ∧
    thirdMeetingTimely ⟨0⟩ ⟨211⟩ = false := by decide

/-- The 90-day test and the third-meeting window fit: every timely third meeting
comes after the test period. -/
theorem third_meeting_window (p m : Day) (h : thirdMeetingTimely p m = true) :
    testLongEnough p m false = true := by
  simp only [thirdMeetingTimely, testLongEnough, Bool.and_eq_true, decide_eq_true_eq,
    Bool.false_or] at *
  exact h.1

/-- Denied 31 December 2023: still barred on 1 January 2026 and on the third
anniversary, free the next day. A council denial gives way to nothing else; a
director's gives way to a change in traffic or a want of money. -/
example : mayResubmit .director (date 2023 12 31) (date 2026 1 1) false false = false ∧
    mayResubmit .director (date 2023 12 31) (date 2026 12 31) false false = false ∧
    mayResubmit .director (date 2023 12 31) (date 2027 1 1) false false = true ∧
    mayResubmit .council (date 2025 3 1) (date 2026 3 1) true true = false ∧
    mayResubmit .ineligible (date 2025 3 1) (date 2026 3 1) true false = true ∧
    mayResubmit .ineligible (date 2025 3 1) (date 2026 3 1) false true = false ∧
    mayResubmit .director (date 2025 3 1) (date 2025 3 2) false true = true := by decide

/-- A civilian directing traffic out of a church lot at 8 a.m. on Monday, March 2,
2026: an offense; Saturday, March 7: not; an off-duty officer with a permit: not. -/
example : directionOffense noHolidays (date 2026 3 2) (hm 8 0) .civilian false = true ∧
    directionOffense noHolidays (date 2026 3 7) (hm 8 0) .civilian false = false ∧
    directionOffense noHolidays (date 2026 3 2) (hm 8 0) .offDutyOfficer true = false ∧
    directionOffense noHolidays (date 2026 3 2) (hm 19 1) .civilian false = false := by decide

/-- Monday, March 2, 2026, 8 a.m.: waving cars round a fallen tree, not into or out
of anything, or flagging for construction, is not "traffic direction"; a crossing
guard outside a school zone has no defense. -/
example :
    directionOffense noHolidays (date 2026 3 2) (hm 8 0) .civilian false
      { forIngressOrEgress := false } = false ∧
    directionOffense noHolidays (date 2026 3 2) (hm 8 0) .civilian false
      { constructionPersonnel := true } = false ∧
    directionOffense noHolidays (date 2026 3 2) (hm 8 0)
      (.schoolCrossingGuard true false false) false = true ∧
    directionOffense noHolidays (date 2026 3 2) (hm 8 0)
      (.schoolCrossingGuard true true true) false = false := by decide

/-- Hiring a director with no permit; directing under a permit without prepaying;
an unpaid officer away from the permitted place in an emergency has the (b)(2)
defense. -/
example : directionHirerOffense noHolidays (date 2026 3 2) (hm 8 0) true false = true ∧
    directionHirerOffense noHolidays (date 2026 3 2) (hm 8 0) true true = false ∧
    permitTermsOffense noHolidays (date 2026 3 2) (hm 8 0) (.conducts .offDutyOfficer)
      true false false false = true ∧
    permitTermsOffense noHolidays (date 2026 3 2) (hm 8 0) (.conducts .offDutyOfficer)
      true true false false = false ∧
    permitTermsOffense noHolidays (date 2026 3 2) (hm 8 0) (.conducts .officerInEmergencyUnpaid)
      false true false false = false := by
  decide

/-- A hirer who is himself authorized by law to direct traffic has (b)(4). -/
example : directionHirerOffense noHolidays (date 2026 3 2) (hm 8 0) true false {} true = false ∧
    permitTermsOffense noHolidays (date 2026 3 2) (hm 8 0) (.causesAnother false)
      false true false false = true ∧
    permitTermsOffense noHolidays (date 2026 3 2) (hm 8 0) (.causesAnother true)
      false true false false = false := by decide

/-- On the literal definition, the (a)(1) offense for "any person other than a
peace officer" never applies to a civilian. -/
theorem civilian_clause_vacuous_literally (hol : Holidays) (d : Day) (m : Nat) (p : Bool) :
    directionOffenseLiteral hol d m .civilian p = false := by
  simp [directionOffenseLiteral, isTrafficDirectionLiteral]

/-- A 49 cc gas pocket bike is a minimotorbike; a 50 cc one is not. -/
example : isMinimotorbike false 49 2 true true true false = true ∧
    isMinimotorbike false 50 2 true true true false = false := by decide

/-- A parent may permit an 18-year-old; a 17-year-old, no. -/
example : minimotorbikeOffense true (.parentPermits 18) true = false ∧
    minimotorbikeOffense true (.parentPermits 17) true = true ∧
    minimotorbikeOffense true .neither true = false ∧
    minimotorbikeOffense (isMinimotorbike false 49 2 true true true false) .ridesOrOperates true
      = true := by decide

/-- The stale Code of Criminal Procedure reference: article 45.54 is not in the
corpus. -/
def stale_ccp_article : Bool := !citesExist [(.CR, "45.54")]

#guard stale_ccp_article

/-! ### Questions for case law -/

namespace CaseLaw

def axleTolerance : OpenQuestion where
  sections := [(.TN, "541.201")]
  question := "Houston Code § 45-271(b): is the five percent tolerance for an axle load \
    five percent of the gross weight authorized or of the axle's own limit?"
  assumed := "Both readings are modelled (`unloadAxleGrossReading`, `unloadAxleOwnReading`)."

def forfeitureBeforeHearing : OpenQuestion where
  sections := [(.TN, "551.301")]
  question := "Houston Code § 45-343(c), (f), (h), (k): does a pending probable-cause \
    hearing stop an impounded device from becoming city property 30 days after notice?"
  assumed := "As written it does not (`hearing_can_follow_forfeiture`)."

def resubmissionFunding : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 45-376(d), 45-395(b): does the funding-availability exception, \
    'Notwithstanding anything to the contrary herein', reach the three-year bars of \
    §§ 45-376(a) and 45-395(a), or a bar following a denial by someone other than the director?"
  assumed := "It reaches the director's disapprovals, under (a) too, and no other denial \
    (`mayResubmit`)."

def resubmissionLastDay : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 45-373 to 45-396: may a project denied three years ago be \
    refiled on the third anniversary of the denial, or only after it, given that § 1-2 \
    says 'year' means 'a calendar year'?"
  assumed := "Only after the third anniversary (`mayResubmit`)."

def involvedDriverParking : OpenQuestion where
  sections := [(.TN, "550.021")]
  question := "Houston Code § 45-288(a): does the 25-foot parking rule reach the driver of a \
    vehicle that was itself in a collision with a pedestrian?"
  assumed := "No: 'other' is carried to the pedestrian branch (`collisionScene`)."

def hirerDefenses : OpenQuestion where
  sections := [(.LG, "54.001"), (.PE, "1.07")]
  question := "Houston Code § 45-452(a)(3), (4), (b): may a person who hires another to direct \
    traffic rely on a defense that the person hired would have, though (b) speaks of 'The \
    actor' (Penal Code § 1.07(a)(2): the person prosecuted)?"
  assumed := "No: only (b)(4), when the hirer is himself authorized by law \
    (`directionHirerOffense`, `permitTermsOffense`)."

def incapableDriverReport : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 45-286(a), (b): when the driver is physically incapable of \
    reporting and no other occupant can, does the duty stay on the driver?"
  assumed := "No one is answered as bound to report (`mustReportAccident`)."

theorem axleTolerance_settled : Settled axleTolerance := sorry
theorem resubmissionFunding_settled : Settled resubmissionFunding := sorry
theorem resubmissionLastDay_settled : Settled resubmissionLastDay := sorry
theorem involvedDriverParking_settled : Settled involvedDriverParking := sorry
theorem hirerDefenses_settled : Settled hirerDefenses := sorry
theorem incapableDriverReport_settled : Settled incapableDriverReport := sorry
theorem forfeitureBeforeHearing_settled : Settled forfeitureBeforeHearing := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch45WeightsBikesPrograms
