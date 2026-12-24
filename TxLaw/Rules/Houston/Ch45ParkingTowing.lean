import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 45, Articles VI, VIII and IX: medians, parking, towing, funeral processions

Written from the printed code (Supplement No. 92), in three passes:

1. **Types** – days (day 0 a Sunday), minutes of the day, a parked vehicle,
   a taxicab, a procession.
2. **The text, clause by clause** – standing on medians (§ 45-111); curb
   cuts and angle parking (§§ 45-114, 45-115); narrow-street no-parking zones
   (§ 45-117); disabled parking (§ 45-128); bus lanes, taxi zones, buses and
   taxicabs (§§ 45-129 to 45-132); when police may and must tow (§§ 45-202,
   45-203); notice, fees, release, fines at the compound (§§ 45-204 to
   45-207); the auction and its proceeds (§§ 45-209, 45-210, 45-212); funeral
   processions (§§ 45-251 to 45-256, 45-258).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The median exception, read broadly, would swallow the rule.** § 45-111(b)(4)
  exempts a person who "has prior authorization from the city or is otherwise in
  compliance with applicable laws and regulations". Read as "breaks no other
  law", everyone who breaks no other law is exempt and the offense reaches only
  people already breaking another law (`compliance_exception_swallows`,
  `offense_needs_other_violation`, with the input read that way). The likelier
  reading pairs it with (a)'s opening "Except as otherwise permitted by law" and
  with "prior authorization" before it: the person's presence is authorized by
  some other law or regulation. On that reading the input means "otherwise
  permitted to be there" and nothing is swallowed. An ambiguity, recorded as an
  open question.
* **The compound fee cap points to a section that is not there.** § 45-206(a)
  limits compound fees to what a private storage lot may charge "under section
  8-193 of this Code"; there is no § 8-193 in the code
  (`fee_cap_reference_missing`). The evident target is § 8-183, "Fees" for
  nonconsent storage lots (`fee_section_is_8_183`), which caps daily storage at
  Occupations Code § 2303.155(b)(3) and other fees at the Vehicle Storage
  Facility Act. Read so, the cap exists; the reference is stale, not empty.
* **Two penalty scales for parking-lane rules.** A car in a bus-only lane is
  "fined as provided in section 1-6" (§ 45-129(b)), up to $500.00; the chapter's
  own penalty (§ 45-22) stops at $200.00 (`bus_lane_above_chapter_cap`).
  Not a contradiction: § 45-22 yields where "another penalty is ... specifically
  provided".

Checked and found consistent: the earliest auction of an unclaimed car is day
90 after it is stored (60 days, then 30 days' notice) (`earliest_auction_day`);
the funeral-procession ban and the holiday permission never meet on a weekend
(`procession_ban_weekdays_only`).

Choices, each marked "**A choice:**" where made: "between the hours of A and B"
includes both ends; a day count "for a period of N days" is reached on day N; a
meter overpark not past five times is not swept into § 45-203(a)(3); §
45-202(a)(7)'s "of the city and of the laws of the state" is read as either.

Not modelled: the traffic engineer's designations (§§ 45-113, 45-118, 45-119,
45-125, 45-136; administrative); the speed feedback sign program (§§ 45-161 to
45-168; administrative and procedural); state parking offenses adopted by
reference (§ 45-138); records and reports (§§ 45-208, 45-211, 45-213).
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch45ParkingTowing

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 45-128(a) designates disabled parking "pursuant to ... Chapter 681 of the
Texas Transportation Code"; § 681.011 states the offenses. -/
def cites : List (Code × String) := [(.TN, "681.011")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["45-111", "45-114", "45-115", "45-117", "45-128", "45-129", "45-130", "45-131", "45-132",
   "45-202", "45-203", "45-204", "45-205", "45-206", "45-207", "45-209", "45-210", "45-212",
   "45-251", "45-252", "45-253", "45-254", "45-255", "45-256", "45-258"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-! Days are Core's `Day`; times of day are minutes, `Common.hm`. -/

/-! ## 2. The text -/

/-! ### § 45-111: medians -/

/-- § 45-111(b): the exceptions. -/
structure MedianExcuse where
  /-- (1) "crossing a divided roadway in the most direct route possible" -/
  crossingDirectly : Bool
  /-- (2) an emergency, or following a peace officer's directions -/
  emergencyOrOfficer : Bool
  /-- (3) permitted work in the right-of-way -/
  permittedWork : Bool
  /-- (4) "prior authorization from the city" -/
  cityAuthorized : Bool
  /-- (4) "or is otherwise in compliance with applicable laws and regulations":
  read broadly, breaks no other law; read narrowly (likelier), some other law or
  regulation permits the person to be there. An input either way. -/
  compliantWithOtherLaws : Bool
  deriving DecidableEq, Repr

def MedianExcuse.any (e : MedianExcuse) : Bool :=
  e.crossingDirectly || e.emergencyOrOfficer || e.permittedWork || e.cityAuthorized ||
    e.compliantWithOtherLaws

/-- § 45-111(a): an offense to sit, stand or walk "on a median strip that
measures six feet or less in width or in areas between divided roadways where
no median strip exists". `none`: no median strip. -/
def medianOffense (medianWidthFeet : Option Nat) (e : MedianExcuse) : Bool :=
  (match medianWidthFeet with | some w => decide (w ≤ 6) | none => true) && !e.any

/-! ### §§ 45-114, 45-115, 45-117 -/

/-- §§ 45-114(b), 45-115(c): council members are told in writing of a curb-cut or
angle-parking request "within 14 days of application". -/
def councilNoticeDeadline (applied : Day) : Day := applied.plus 14

/-- § 45-114(a): no cutting back a curb for parking "without the consent of the director". -/
def curbCutOffense (cutForParking directorConsent : Bool) : Bool := cutForParking && !directorConsent

/-- § 45-117: a no-parking zone may cover a whole street whose roadway "does not
exceed 20 feet", or one side of a street whose roadway "does not exceed 30 feet".
How many sides may be closed. -/
def noParkingSidesAllowed (roadwayFeet : Nat) : Nat :=
  if roadwayFeet ≤ 20 then 2 else if roadwayFeet ≤ 30 then 1 else 0

/-! ### § 45-128: disabled parking -/

/-- § 45-128(b): a vehicle in a street disabled space marked as a tow-away zone
"that does not display a placard or plate with the international symbol of
access" (Texas, or another state's if not registered in Texas) may be towed. -/
def disabledSpaceTowable (towAwayMarked displaysPlacardOrPlate : Bool) : Bool :=
  towAwayMarked && !displaysPlacardOrPlate

/-! ### §§ 45-129 to 45-132: buses and taxis -/

/-- § 45-129(b): driving a motor vehicle, motorcycle or bicycle in a bus-only lane
"during prohibited times, other than crossing said lanes at intersections". -/
def busLaneOffense (isBus inProhibitedTime crossingAtIntersection : Bool) : Bool :=
  !isBus && inProhibitedTime && !crossingAtIntersection

/-- § 45-129(b): "fined as provided in section 1-6": at most $500, `generalFineCap`. -/
example : generalFineCap = dollars 500 := rfl

/-- § 45-22(a): the chapter's own fine where no other is provided: at most $200. -/
def chapterMaxFine : Cents := dollars 200

/-- § 45-130(c): a taxi zone not prescribed by ordinance or approved by the traffic
engineer: both "any person establishing" it and "any person driving a taxicab who
uses" it commit a misdemeanor. -/
def taxiZoneOffense (zoneLawful establishedIt usedItAsCabDriver : Bool) : Bool :=
  !zoneLawful && (establishedIt || usedItAsCabDriver)

/-- § 45-131: (a) a bus may not "stand or park" anywhere but a bus stop or zone
(no emergency exception); (b) may not stop to load or unload elsewhere "except in
case of an emergency"; (c) when stopped at a stop to load or unload, "the right
front wheel" must be "not further than 18 inches from the curb, with the bus
approximately parallel to the curb". -/
def busStopOffense (atBusStop standingOrParked loading emergency : Bool)
    (wheelInchesFromCurb : Nat) (approximatelyParallel : Bool) : Bool :=
  (!atBusStop && standingOrParked) || (!atBusStop && loading && !emergency) ||
    (atBusStop && loading && (18 < wheelInchesFromCurb || !approximatelyParallel))

/-- § 45-132(e): out of service when a sign "taxi is out-of-service" is on the
visor, visible from outside, in letters "at least one-and-a half inches high"
(here in eighths of an inch: 12). -/
def outOfService (signOnVisor visible : Bool) (letterEighths : Nat) : Bool :=
  signOnVisor && visible && 12 ≤ letterEighths

/-- § 45-132(a)–(d) for one taxicab at one moment. -/
structure CabFacts where
  outOfService : Bool
  /-- standing or parked (not briefly loading) -/
  parked : Bool
  inTaxiZone : Bool
  driverLeftCab : Bool
  loadingPassengers : Bool
  cabsInZone : Nat
  zoneSignLimit : Nat
  deriving DecidableEq, Repr

def cabOffense (c : CabFacts) : Bool :=
  -- (a) in service: park only in a taxi zone, and never leave the cab there
  (!c.outOfService && c.parked && !c.inTaxiZone) ||
  (!c.outOfService && c.parked && c.inTaxiZone && c.driverLeftCab) ||
  -- (b) out of service: never park at a taxi zone
  (c.outOfService && c.parked && c.inTaxiZone) ||
  -- (c) no loading while out of service
  (c.outOfService && c.loadingPassengers) ||
  -- (d) no more cabs than the sign allows
  (c.inTaxiZone && c.zoneSignLimit < c.cabsInZone)

/-! ### §§ 45-202, 45-203: removal of vehicles -/

/-- § 45-202(a)(8), § 45-203(a)(2): overparked at a meter "in excess of five times
the minimum time limit which may be purchased". -/
def meterTowable (minPurchaseMinutes overparkedMinutes : Nat) : Bool :=
  5 * minPurchaseMinutes < overparkedMinutes

/-- § 45-203(b): "abandoned" if left on a public way "for 48 or more continuous hours". -/
def abandoned (continuousHours : Nat) : Bool := 48 ≤ continuousHours

/-- § 45-203(a): the police "shall remove" (1) an abandoned vehicle, (2) a meter
overpark past five times the minimum, and (3) every other vehicle illegally
parked in violation of an ordinance or state law "not otherwise provided for".
`otherwiseIllegal`: illegally parked for a reason other than time at a meter,
which counts at a meter too. **A choice:** (2) provides for every meter
overpark, so one not past five times is not swept into (3)
(`CaseLaw.shortMeterOverpark`). -/
def removalRequired (hoursLeft : Nat) (atMeter : Bool) (minPurchase overparked : Nat)
    (otherwiseIllegal : Bool) : Bool :=
  abandoned hoursLeft || (atMeter && meterTowable minPurchase overparked) || otherwiseIllegal

/-- The facts § 45-202(a) and (c) turn on. -/
structure TowFacts where
  /-- (a)(1) left unattended on a bridge, viaduct, causeway, tube or tunnel -/
  unattendedOnBridgeOrTunnel : Bool := false
  obstructsTraffic : Bool := false
  /-- (a)(2) illegally parked so as to block a private driveway -/
  illegallyBlocksDriveway : Bool := false
  impracticableToMoveAlongStreet : Bool := false
  /-- (a)(3), (a)(5): found upon a street -/
  onStreet : Bool := false
  reportedStolen : Bool := false
  /-- complaint filed and warrant issued charging embezzlement -/
  embezzlementWarrant : Bool := false
  /-- (a)(4) -/
  reasonableGroundsAbandoned : Bool := false
  /-- (a)(5) normal operation impossible or impractical -/
  disabled : Bool := false
  /-- unable to provide for its removal or custody -/
  personInChargeIncapacitated : Bool := false
  personInChargeNotNearby : Bool := false
  /-- (a)(6) -/
  driverArrested : Bool := false
  mustGoBeforeMagistrate : Bool := false
  /-- (a)(7) illegally parked for a reason not provided for in the section -/
  violatesOrdinance : Bool := false
  violatesStateLaw : Bool := false
  /-- (a)(8), in minutes -/
  meterMinPurchase : Nat := 0
  meterOverparked : Nat := 0
  /-- (c) "on any portion of a street or highway" -/
  onStreetOrHighway : Bool := false
  officerFindsHazard : Bool := false
  interferesWithGovernment : Bool := false
  imperiledByEmergency : Bool := false

/-- § 45-202(a)(1)–(8), (c): when a police officer "is hereby authorized" to
remove a vehicle. ((b) is `prisonersLotEarliestTow`, (d) `immediateRemoval`.)
**A choice:** (a)(7)'s "any ordinance of the city and of the laws of the state"
is read as a violation of either (`CaseLaw.towOrdinanceAndStateLaw`). -/
def removalAuthorized (f : TowFacts) : Bool :=
  (f.unattendedOnBridgeOrTunnel && f.obstructsTraffic) ||
  (f.illegallyBlocksDriveway && f.impracticableToMoveAlongStreet) ||
  (f.onStreet && (f.reportedStolen || f.embezzlementWarrant)) ||
  f.reasonableGroundsAbandoned ||
  (f.onStreet && f.disabled && (f.personInChargeIncapacitated || f.personInChargeNotNearby)) ||
  (f.driverArrested && f.mustGoBeforeMagistrate) ||
  (f.violatesOrdinance || f.violatesStateLaw) ||
  meterTowable f.meterMinPurchase f.meterOverparked ||
  (f.onStreetOrHighway &&
    (f.officerFindsHazard || f.interferesWithGovernment || f.imperiledByEmergency))

/-- § 45-202(b): a vehicle left on the prisoners' parking lot "for a period of
five days" draws a written notice; if not removed "within five days from the
date of notice" it may be towed. The earliest tow day, counting from the day it
was left. **A choice:** a period of N days is reached on day N. -/
def prisonersLotEarliestTow (left : Day) : Day := left.plus (5 + 5 + 1)

/-- Where on or off a highway the vehicle is. -/
inductive HighwayPart where
  | roadwayLane | ramp | shoulder | unimprovedArea | frontageOrServiceRoad | notAFreeway
  deriving DecidableEq, Repr

/-- § 45-202(d): "freeway" is "the entire public right-of-way of a
limited-access or controlled-access highway, including ... lanes, ramps,
shoulders and unimproved areas, but excluding frontage or service roads". -/
def onFreeway : HighwayPart → Bool
  | .roadwayLane | .ramp | .shoulder | .unimprovedArea => true
  | .frontageOrServiceRoad | .notAFreeway => false

/-- § 45-202(d): on a freeway, or a restricted access lane during restricted
hours, removal may be immediate. -/
def immediateRemoval (part : HighwayPart) (inRestrictedLaneDuringHours : Bool) : Bool :=
  onFreeway part || inRestrictedLaneDuringHours

/-! ### §§ 45-204 to 45-207: notice, fees, release -/

/-- § 45-204(b): if the officer does not know and cannot ascertain the owner's
name, "or for any other reason is unable to give the notice"
(`unableToNotify`), and the vehicle is "not returned to the owner within a
period of three days", the officer reports to the state. -/
def stateReportDue (unableToNotify : Bool) (removed : Day) (returned : Option Day)
    (today : Day) : Bool :=
  unableToNotify &&
  match returned with
  | some r => removed.plus 3 < r && removed.plus 3 < today
  | none => removed.plus 3 < today

/-- § 45-205 and § 45-206(c): release only on proof of ownership, security for
the tow and storage charges, an appearance bond "for the parking violation, if
any, for which the motor vehicle was towed", and bonds for any other
outstanding citations the attendant has told the owner of. -/
def releasable (provesOwnership securityPosted towedForParkingViolation bondPosted : Bool)
    (outstandingNotified bondsForOutstanding : Nat) : Bool :=
  provesOwnership && securityPosted && (!towedForParkingViolation || bondPosted) &&
    outstandingNotified ≤ bondsForOutstanding

/-- § 45-206(d): on acquittal or dismissal "the security ... shall be refunded"
and "the city shall assume the obligation to pay the towing fee". What the
owner finally pays toward the tow and storage. -/
def ownerFinallyPays (towAndStorage : Cents) (guiltyOrPleaOrForfeitOrFta : Bool) : Cents :=
  if guiltyOrPleaOrForfeitOrFta then towAndStorage else 0

/-- § 45-207: the owner may pay "the minimum fine" at the compound, or demand a
hearing in municipal court. -/
inductive FineChoice where
  | payMinimumAtCompound | demandHearing
  deriving DecidableEq, Repr

/-! ### §§ 45-209, 45-210, 45-212: auction -/

/-- § 45-209(a): a vehicle stored "for a period of 60 days" unclaimed "shall be
sold"; (c) "30 days' notice of the time and the place of the sale". The
earliest sale day after storage. -/
def earliestAuction (stored : Day) : Day := stored.plus (60 + 30)

/-- § 45-212(b): a demand "within two years from the date of the sale": calendar
years (§ 1-2), the second anniversary included. `demand`: the day the true owner
demanded the excess, if he has. -/
def demandTimely (sale : Day) (demand : Option Day) : Bool :=
  demand.any fun d => decide (d ≤ plusYears sale 2)

/-- § 45-212(b): proceeds first to the city's lien; the excess to the true owner
on demand. (Purchaser pays title fees: § 45-210.) -/
def ownerShare (proceeds lien : Cents) (sale : Day) (demand : Option Day) : Cents :=
  if demandTimely sale demand then proceeds - lien else 0

/-- The excess waiting in the controller's "separate fund": no demand yet, and
the two years have not run. -/
def heldShare (proceeds lien : Cents) (sale : Day) (demand : Option Day) (today : Day) : Cents :=
  if !demandTimely sale demand && decide (today ≤ plusYears sale 2) then proceeds - lien else 0

/-- The city's: its lien, and the excess only once two years pass with no demand. -/
def cityShare (proceeds lien : Cents) (sale : Day) (demand : Option Day) (today : Day) : Cents :=
  proceeds - ownerShare proceeds lien sale demand - heldShare proceeds lien sale demand today

/-- § 45-210: the highest bidder pays the bid, and "All fees, transfer taxes and
other charges for securing a certificate of title shall be paid by the
purchaser". What the purchaser pays in all. -/
def purchaserPays (bid titleCharges : Cents) : Cents := bid + titleCharges

/-! ### §§ 45-251 to 45-258: funeral processions -/

/-- § 45-252: no funeral procession "between the hours of 7:00 a.m. and 9:00 a.m.
and between the hours of 4:00 p.m. and 6:00 p.m., Monday through Friday,
inclusive"; on "a legal holiday" processions may use the streets "at any hour".
**A choice:** the hours include both ends. -/
def processionBanned (holiday : Holidays) (d : Day) (minute : Nat) : Bool :=
  isBusinessDay holiday d &&
  (inWindow (hm 7 0) (hm 9 0) minute || inWindow (hm 16 0) (hm 18 0) minute)

/-- § 45-253: "not less than one police motorcycle escort when the vehicles ...
do not exceed ten and ... not less than two ... when such vehicles exceed ten". -/
def escortsRequired (vehicles : Nat) : Nat := if vehicles ≤ 10 then 1 else 2

/-- § 45-255: drivers obey the speed limit; where the escort directs "a speed
less than the minimum speed limit" or a complete stop, "such direction shall be
obeyed". `directed`: the top speed the escort directed (`some 0`: stop). -/
def processionSpeedOk (limit speed : Nat) (directed : Option Nat) (minimum : Nat) : Bool :=
  let ordinary := minimum ≤ speed && speed ≤ limit
  match directed with
  | some v => if v = 0 || v < minimum then speed ≤ v && speed ≤ limit else ordinary
  | none => ordinary

/-- § 45-256: the leader must obey the signal; once the procession "has started
through an intersection, the whole procession may continue", if the vehicles are
"conspicuously designated" (§ 45-251: a pennant or other insignia on each vehicle). -/
def processionMayRunSignal (isLeader leaderEnteredLawfully designated : Bool) : Bool :=
  !isLeader && leaderEnteredLawfully && designated

/-- § 45-258: no driving between vehicles of a procession "while they are in
motion and when such vehicles are conspicuously designated". -/
def cuttingInOffense (inMotion designated : Bool) : Bool := inMotion && designated

/-- § 45-254: drive "as near to the right-hand edge ... as practical" and follow
"as close as is practical and safe" (judgments, inputs). -/
def processionDrivingOk (nearRightEdgeAsPractical closeAsPracticalAndSafe : Bool) : Bool :=
  nearRightEdgeAsPractical && closeAsPracticalAndSafe

/-! ## 3. Statements and proofs -/

def noExcuse : MedianExcuse := ⟨false, false, false, false, false⟩

/-- A 6-foot median is covered, a 7-foot one is not. -/
example : medianOffense (some 6) noExcuse = true ∧ medianOffense (some 7) noExcuse = false ∧
    medianOffense none noExcuse = true := by decide

/-- Whoever is "otherwise in compliance with applicable laws" is never guilty,
whatever the median. -/
theorem compliance_exception_swallows (w : Option Nat) (e : MedianExcuse)
    (h : e.compliantWithOtherLaws = true) : medianOffense w e = false := by
  simp [medianOffense, MedianExcuse.any, h]

/-- So the offense reaches only someone with no other excuse who is also out of
compliance with some other law. -/
theorem offense_needs_other_violation (w : Option Nat) (e : MedianExcuse)
    (h : medianOffense w e = true) : e.compliantWithOtherLaws = false := by
  cases hc : e.compliantWithOtherLaws
  · rfl
  · simp [medianOffense, MedianExcuse.any, hc] at h

/-- § 45-117: 20 feet, both sides; 25 feet, one side; 31 feet, none. -/
example : noParkingSidesAllowed 20 = 2 ∧ noParkingSidesAllowed 25 = 1 ∧
    noParkingSidesAllowed 31 = 0 := by decide

/-- A bus-only lane carries a higher top fine than the chapter's own penalty. -/
theorem bus_lane_above_chapter_cap : chapterMaxFine < generalFineCap := by decide

/-- § 45-131: 18 inches from the curb is lawful; 19 is not; an emergency excuses
loading off a stop but not parking there. -/
example : busStopOffense true false true false 18 true = false ∧
    busStopOffense true false true false 19 true = true ∧
    busStopOffense true false true false 10 false = true ∧
    busStopOffense false false true true 100 true = false ∧
    busStopOffense false true false true 100 true = true := by decide

/-- A sign in letters of 1⅜ inches does not take a cab out of service; so the cab,
parked off a taxi zone, is an in-service cab parked unlawfully. -/
example : outOfService true true 11 = false ∧
    cabOffense ⟨outOfService true true 11, true, false, false, false, 0, 0⟩ = true := by decide

/-- An out-of-service cab may park off a zone but not at one. -/
example : cabOffense ⟨true, true, false, false, false, 0, 0⟩ = false ∧
    cabOffense ⟨true, true, true, false, false, 1, 3⟩ = true := by decide

/-- A cab driver who uses an unapproved taxi zone is guilty along with whoever set it up. -/
example : taxiZoneOffense false false true = true ∧ taxiZoneOffense true false true = false := by
  decide

/-- A one-hour minimum purchase: towable after five hours overparked, not at five. -/
example : meterTowable 60 300 = false ∧ meterTowable 60 301 = true := by decide

/-- 48 hours makes a vehicle abandoned; 47 does not. -/
example : abandoned 48 = true ∧ abandoned 47 = false := by decide

/-- A meter overpark under the five-times mark is not a required removal, even
though it is illegal parking: § 45-203(a)(2) provides for meters "otherwise". -/
theorem short_meter_overpark_not_required :
    removalRequired 2 true 60 120 false = false := by decide

/-- A car at a meter, within its time, parked illegally for another reason,
must be removed. -/
example : removalRequired 2 true 60 0 true = true := by decide

/-- Blocking a driveway with nowhere to move the car allows removal; so does a
stolen car on a street; a lawfully parked car gives no ground. -/
example : removalAuthorized
      { illegallyBlocksDriveway := true, impracticableToMoveAlongStreet := true } = true ∧
    removalAuthorized { onStreet := true, reportedStolen := true } = true ∧
    removalAuthorized {} = false := by decide

/-- A car on a freeway shoulder may be removed at once; on a service road, not
under (d)(1). -/
example : immediateRemoval .shoulder false = true ∧
    immediateRemoval .frontageOrServiceRoad false = false := by decide

/-- Left on the prisoners' lot on day 0: towable from day 11 at the earliest. -/
example : prisonersLotEarliestTow ⟨0⟩ = ⟨11⟩ := by decide

/-- Removed day 0 with no owner found: the state report is due after day 3. -/
example : stateReportDue true ⟨0⟩ none ⟨3⟩ = false ∧ stateReportDue true ⟨0⟩ none ⟨4⟩ = true ∧
    stateReportDue true ⟨0⟩ (some ⟨2⟩) ⟨10⟩ = false ∧
    stateReportDue false ⟨0⟩ none ⟨4⟩ = false := by decide

/-- One outstanding citation the attendant told the owner of, and no bond for it:
no release. -/
example : releasable true true true true 1 0 = false ∧
    releasable true true true true 1 1 = true := by decide

/-- Towed for no parking violation: there is no bond to post for one. -/
example : releasable true true false false 0 0 = true ∧
    releasable true true true false 0 0 = false := by decide

/-- Acquitted: the owner pays nothing toward the tow. -/
example : ownerFinallyPays (dollars 250) false = 0 ∧
    ownerFinallyPays (dollars 250) true = dollars 250 := by decide

/-- The earliest auction is day 90 after storage. -/
theorem earliest_auction_day (d : Day) : earliestAuction d = d.plus 90 := rfl

/- Proceeds of $1,000 on a $300 lien, sold 1 January 2027. A demand on the
second anniversary (731 days) is in time; a day later is not. Until the two
years run with no demand, $700 is held and is not the city's. -/
#guard ownerShare (dollars 1000) (dollars 300) (date 2027 1 1) (some (date 2029 1 1)) == dollars 700
#guard ownerShare (dollars 1000) (dollars 300) (date 2027 1 1) (some (date 2029 1 2)) == 0
#guard cityShare (dollars 1000) (dollars 300) (date 2027 1 1) none (date 2027 1 11) == dollars 300
#guard heldShare (dollars 1000) (dollars 300) (date 2027 1 1) none (date 2027 1 11) == dollars 700
#guard cityShare (dollars 1000) (dollars 300) (date 2027 1 1) none (date 2029 1 2) == dollars 1000

/-- Owner's, held and city's shares always add up to the proceeds. -/
theorem shares_add_up (p l : Cents) (sale today : Day) (demand : Option Day) :
    ownerShare p l sale demand + heldShare p l sale demand today
      + cityShare p l sale demand today = p := by
  unfold cityShare heldShare ownerShare
  cases demandTimely sale demand <;> cases decide (today ≤ plusYears sale 2) <;>
    simp <;> cents_omega

/-- The fee cap's reference: there is no § 8-193 in the parsed code. -/
def sectionExists (label : String) : Bool :=
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == label

def fee_cap_reference_missing : Bool := !sectionExists "8-193"

#guard fee_cap_reference_missing

/-- The heading of a section in the parsed code. -/
def headingOf (label : String) : Option String :=
  (TxLaw.Houston.Gen.code.findSome? fun ch =>
    ch.sections.find? fun s => s.label == label).map (·.heading)

/-- § 8-183 is the storage-lot "Fees" section the reference evidently means. -/
def fee_section_is_8_183 : Bool := headingOf "8-183" == some "Fees"

#guard fee_section_is_8_183

/-- Monday, March 2, 2026, 8 a.m.: no procession; Saturday, March 7, 8 a.m.:
allowed; that Monday if it is a holiday: allowed; Monday noon: allowed. -/
example : processionBanned noHolidays (date 2026 3 2) (hm 8 0) = true ∧
    processionBanned noHolidays (date 2026 3 7) (hm 8 0) = false ∧
    processionBanned (· == date 2026 3 2) (date 2026 3 2) (hm 8 0) = false ∧
    processionBanned noHolidays (date 2026 3 2) (hm 12 0) = false := by decide

/-- The ban never falls on a Saturday or Sunday. -/
theorem procession_ban_weekdays_only (hol : Holidays) (d : Day) (m : Nat)
    (h : processionBanned hol d m = true) : isWeekend d = false := by
  simp only [processionBanned, isBusinessDay, Bool.and_eq_true, Bool.not_eq_true'] at h
  exact h.1.1

/-- Ten vehicles need one escort; eleven need two. -/
example : escortsRequired 10 = 1 ∧ escortsRequired 11 = 2 := by decide

/-- Only followers, behind a leader who entered lawfully, in a designated
procession, may go through the light. -/
example : processionMayRunSignal false true true = true ∧
    processionMayRunSignal true true true = false ∧
    processionMayRunSignal false true false = false := by decide

/-- Cutting into an undesignated procession is not this offense. -/
example : cuttingInOffense true false = false ∧ cuttingInOffense true true = true := by decide

/-- A procession told by its escort to slow below the minimum is lawful at 10;
one told to stop may not keep going. -/
example : processionSpeedOk 30 10 (some 10) 20 = true ∧ processionSpeedOk 30 10 none 20 = false ∧
    processionSpeedOk 30 30 (some 0) 20 = false ∧ processionSpeedOk 30 0 (some 0) 20 = true := by
  decide

/-- An unplacarded car in a tow-away disabled space may be towed. -/
example : disabledSpaceTowable true false = true ∧ disabledSpaceTowable true true = false := by
  decide

/-- A car crossing a bus lane at an intersection commits no offense. -/
example : busLaneOffense false true true = false ∧ busLaneOffense false true false = true := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def medianCompliance : OpenQuestion where
  sections := [(.TN, "681.011")]
  question := "Houston Code § 45-111(b)(4): what does 'otherwise in compliance with \
    applicable laws and regulations' exempt? If any person breaking no other law, the \
    offense reaches only those already breaking another law; if a person whom some \
    other law permits to be there, nothing is swallowed."
  assumed := "A Bool input; the narrow reading is taken as likelier \
    (`compliance_exception_swallows` shows the broad one)."

def missingFeeCap : OpenQuestion where
  sections := [(.TN, "681.011")]
  question := "Houston Code § 45-206(a): with no § 8-193 in the code, is the cap on the \
    city compound's storage, preservation and notice fees the one in § 8-183?"
  assumed := "No cap is modelled; § 8-183 is the evident target (`fee_section_is_8_183`)."

def shortMeterOverpark : OpenQuestion where
  sections := [(.TN, "681.011")]
  question := "Houston Code § 45-203(a): is a vehicle overparked at a meter by no more than \
    five times the minimum purchase 'otherwise provided for' by (a)(2), or one of the 'other \
    motor vehicles which are illegally parked' that (a)(3) says the police shall remove?"
  assumed := "Provided for by (a)(2); no required removal (`short_meter_overpark_not_required`)."

def towOrdinanceAndStateLaw : OpenQuestion where
  sections := [(.TN, "681.011")]
  question := "Houston Code § 45-202(a)(7) allows removal of a vehicle 'illegally parked in \
    violation of any ordinance of the city and of the laws of the state'. Must it break both, \
    or is either enough, as in § 45-203(a)(3)'s 'or'?"
  assumed := "Either is enough (`removalAuthorized`)."

theorem medianCompliance_settled : Settled medianCompliance := sorry
theorem missingFeeCap_settled : Settled missingFeeCap := sorry
theorem shortMeterOverpark_settled : Settled shortMeterOverpark := sorry
theorem towOrdinanceAndStateLaw_settled : Settled towOrdinanceAndStateLaw := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch45ParkingTowing
