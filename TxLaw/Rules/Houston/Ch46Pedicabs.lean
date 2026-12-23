import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 46, Article III: pedicabs

Written from the printed code (Supplement No. 92; Chapter 46, Article III, as
amended through Ord. No. 2025-1050), in three passes:

1. **Types** – a pedicab's build, a ride, a roadway.
2. **The text, section by section** – the § 46-141 definitions (bicycle,
   tricycle, daytime and nighttime); the permit rules of Division 2
   (§§ 46-151 to 46-157); and the operating rules of Division 3 (§§ 46-161 to
   46-176): lights, width, trailers, seats, speed limits, insurance.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Unlike taxicab day and night, pedicab day and night meet.** § 46-141
  defines daytime as "the period between sunrise and sunset" and nighttime as
  "between sunset and sunrise"; read with both ends included, every moment is
  one or the other (`pedicab_day_night_cover`), and at sunrise and sunset both,
  where the stricter nighttime lamp governs (`at_sunset_night_lamp_governs`).
* **Toddlers do not count.** § 46-175(a)(2) caps riders at the seats, but "a
  passenger under five years of age shall not be considered a person"; a
  two-seat pedicab may carry two adults and any number of small children
  (`toddlers_uncounted`), though § 46-172 requires a belt for "each passenger".
* **"On or before" and "before" February 1.** The annual fee is due "on or
  before February 1" (§ 46-153(b)) but the inspection "before February 1"
  (§ 46-161(b)); a pedicab paid and inspected on February 1 is on time for the
  one and late for the other (`february_first_split`).
* **35 miles an hour is allowed.** § 46-175(b)–(c) forbid streets whose limit
  "exceeds 35 miles per hour"; a 35 mph street is open (`thirty_five_open`).

Not modelled: compliance with state traffic law (§ 46-167(a)); the
director's approval of decals, colors, signaling devices and records;
whether a condition is "good working order" (§ 46-168), each a Bool. A reading
aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch46Pedicabs

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 46-167(a) requires pedicabs to "comply with all traffic laws of the
state"; Transportation Code § 551.101 gives a bicycle rider the rights and
duties of a vehicle driver, and § 551.103 the ride-to-the-right rule that
§ 46-167(b) repeats. Article III is enforced as an ordinance (§ 46-12). -/
def cites : List (Code × String) := [(.TN, "551.101"), (.TN, "551.103"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["46-141", "46-143", "46-151", "46-152", "46-153", "46-155", "46-156", "46-157", "46-161",
   "46-162", "46-163", "46-164", "46-165", "46-166", "46-167", "46-168", "46-170", "46-171",
   "46-172", "46-173", "46-174", "46-175", "46-176"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions (§ 46-141) -/

/-- § 46-141 "Bicycle means a ... device propelled by human power ... that has
two tandem wheels, either of which is more than 14 inches in diameter";
"Tricycle ... has three wheels in contact with the ground, any of which is more
than 14 inches". Wheel diameters in inches. -/
def isBicycleOrTricycle (humanPowered : Bool) (wheels : List Nat) : Bool :=
  humanPowered && (wheels.length == 2 || wheels.length == 3) && wheels.any (14 < ·)

/-- § 46-141 "Daytime means the period between sunrise and sunset."
Seconds of the day; both ends included. -/
def Daytime (sunrise sunset s : Nat) : Bool := sunrise ≤ s && s ≤ sunset

/-- § 46-141 "Nighttime means the period between sunset and sunrise." The
part of `inWindow sunset sunrise` that wraps past midnight, written out so that
day and night still cover every second if a caller gives sunrise = sunset. -/
def Nighttime (sunrise sunset s : Nat) : Bool := sunset ≤ s || s ≤ sunrise

/-! ## 2. Permits and licenses (§§ 46-143, 46-151 to 46-157, 46-162) -/

/-- A pedicab permit applicant, § 46-151(b). -/
structure PermitApplicant where
  /-- (1) no conviction under § 1-10(c) -/
  clean : Bool
  /-- (4) a natural person? -/
  natural : Bool
  age : Nat
  /-- (4)b. "a current and valid driver's license issued by a state ..., the
  District of Columbia, or a territory" -/
  usLicense : Bool
  /-- (3) insurance; (5) a place of business in the metropolitan area -/
  insured : Bool
  placeOfBusiness : Bool
  deriving DecidableEq, Repr

/-- § 46-151(b): the applicant's qualifications; (4) applies only "If a natural person". -/
def permitQualified (a : PermitApplicant) : Bool :=
  a.clean && a.insured && a.placeOfBusiness && (!a.natural || (18 ≤ a.age && a.usLicense))

/-- § 46-143: no pedicab on an airport terminal complex without "an airport use permit". -/
def airportOk (atAirport airportPermit : Bool) : Bool := !atAirport || airportPermit

/-- § 46-153(b): the annual fee paid "on or before February 1". The fee for `year`,
paid on `paid`. -/
def feeOnTime (year : Nat) (paid : Day) : Bool := paid ≤ date year 2 1

/-- § 46-161(b): inspected "before February 1 of each year". -/
def inspectionOnTime (year : Nat) (inspected : Day) : Bool := inspected < date year 2 1

/-- § 46-161(a): "thoroughly cleaned and disinfected at least once in each
24-hour period"; hours since the last cleaning. -/
def cleanedInTime (hoursSince : Nat) : Bool := hoursSince ≤ 24

/-- § 46-155(c): appeal "within 15 business days" of mailing; decision "within
30 business days from the date of the filing". -/
def appealTimely (businessDays : Nat) : Bool := businessDays ≤ 15

/-- § 46-155(c): latest decision, in business days after mailing. -/
def latestDecision : Nat := 15 + 30

/-- § 46-156(a): a change of owners voids the permit "unless an application for
transfer is filed within ten days following the effective date of the change". -/
def permitSurvivesChange (daysToFile : Option Nat) : Bool :=
  match daysToFile with
  | some d => d ≤ 10
  | none => false

/-- § 46-157(a): "valid for five years from the date of issuance". -/
def permitYears : Nat := 5

/-- §§ 46-152, 46-162: a pedicab is driven only by a licensee who is the
permittee, an employee, or under a written agreement. -/
def operatorOk (licensed authorized : Bool) : Bool := licensed && authorized

/-! ## 3. Fares and passengers (§§ 46-163 to 46-166) -/

/-- § 46-163: no fare "not agreed upon with the passenger in advance", and none
at all after agreeing to ride "for a gratuity only". -/
def fareOffense (charged agreedInAdvance : Nat) (gratuityOnly : Bool) : Bool :=
  (gratuityOnly && 0 < charged) || agreedInAdvance < charged

/-- § 46-164: refusing a receipt on request after full payment. -/
def receiptOffense (paidInFull requested gave : Bool) : Bool := paidInFull && requested && !gave

/-- § 46-165(a): the holder shows a photograph, the name, the license, the
permittee's identity and the fares. -/
def postingOk (photo name license permitteeId fares complaintCard : Bool) : Bool :=
  photo && name && license && permitteeId && fares && complaintCard

/-- § 46-166: additional passengers need the first passenger's permission. -/
def extraPassengerOffense (extra permission : Bool) : Bool := extra && !permission

/-! ## 4. On the road (§§ 46-167, 46-175) -/

/-- Why a pedicab may leave the right edge, § 46-167(b)(1)–(4). -/
structure RightEdge where
  passing : Bool
  turningLeft : Bool
  hazard : Bool
  /-- (4) outside lane width in feet, and whether a bicycle lane adjoins it -/
  laneFeet : Nat
  bikeLane : Bool
  /-- (4)b. "Too narrow for a bicycle and a motor vehicle to safely travel side by side" (a judgment) -/
  tooNarrow : Bool
  /-- (c) a one-way road with two or more lanes, riding at the left -/
  oneWayMultiLaneLeft : Bool
  deriving DecidableEq, Repr

/-- § 46-167(b): a slower pedicab not near the right edge breaks the rule
unless an exception holds. -/
def rightEdgeOffense (slower nearRight : Bool) (e : RightEdge) : Bool :=
  slower && !nearRight &&
  !(e.passing || e.turningLeft || e.hazard || (decide (e.laneFeet < 14) && !e.bikeLane) ||
    e.tooNarrow || e.oneWayMultiLaneLeft)

/-- § 46-167(d): no more than two abreast, except on a part of the road "set
aside for the exclusive operation of bicycles". -/
def abreastOk (n : Nat) (bikeOnly : Bool) : Bool := n ≤ 2 || bikeOnly

/-- § 46-175(a)(2): riders may not exceed the seats; "a passenger under five
years of age shall not be considered a person". -/
def overCapacity (seats : Nat) (ages : List Nat) : Bool :=
  seats < (ages.filter (5 ≤ ·)).length

/-- § 46-175(b): no pedicab on a street whose "posted speed limit exceeds 35
miles per hour, except for the purpose of crossing". -/
def speedStreetOffense (limitMph : Nat) (crossing : Bool) : Bool := 35 < limitMph && !crossing

/-- § 46-175(c): no pick-up or drop-off on such a street. -/
def pickupOffense (limitMph : Nat) : Bool := 35 < limitMph

/-- § 46-175(e): stopped by a sidewalk obstructing traffic, beyond the time
"necessary to load or unload passengers". Seconds stopped and seconds needed. -/
def obstructOffense (stopped needed : Nat) : Bool := needed < stopped

/-! ## 5. Equipment (§§ 46-168, 46-170 to 46-174) -/

/-- § 46-168: any of six faults is "not in good working order". -/
def conditionOffense (rust ripped chips bareWood sharp dirt : Bool) : Bool :=
  rust || ripped || chips || bareWood || sharp || dirt

/-- A pedicab's lights, in feet of visibility. -/
structure Lights where
  frontDay : Nat
  frontNight : Nat
  /-- the rear reflector, visible from `reflNear` to `reflFar` feet -/
  reflNear : Nat
  reflFar : Nat
  rearRed : Nat
  deriving DecidableEq, Repr

/-- § 46-170(1)–(4): front white "at least 100 feet" by day and "at least 500
feet" by night; rear reflector "visible from 50 feet to 300 feet"; rear red
lamp "500 feet". -/
def lightsOk (l : Lights) : Bool :=
  100 ≤ l.frontDay && 500 ≤ l.frontNight && l.reflNear ≤ 50 && 300 ≤ l.reflFar && 500 ≤ l.rearRed

/-- § 46-170: the front lamp needed at second `s`, in feet. At a moment that
is both day and night, the larger. -/
def frontLampNeeded (sunrise sunset s : Nat) : Nat :=
  if Nighttime sunrise sunset s then 500 else if Daytime sunrise sunset s then 100 else 0

/-- § 46-172: a lap belt for each passenger, or one continuous belt across the seat. -/
def beltsOk (passengers belts : Nat) (continuous : Bool) : Bool := continuous || passengers ≤ belts

/-- § 46-173: "more than one attached trailer, sidecar, or similar device" is unlawful. -/
def trailerOk (n : Nat) : Bool := n ≤ 1

/-- § 46-174: "wider than 54 inches at its widest point" is unlawful. -/
def widthOk (inches : Nat) : Bool := inches ≤ 54

/-! ## 6. Insurance (§ 46-176) -/

/-- § 46-176(b): "not less than $1,000,000.00 12-month aggregate, and
$1,000,000.00 per occurrence", in cents, naming the city as additional insured. -/
def insuranceOk (aggregate perOccurrence : Cents) (cityInsured : Bool) : Bool :=
  dollars 1_000_000 ≤ aggregate && dollars 1_000_000 ≤ perOccurrence && cityInsured

/-- § 46-176(c): suspended at lapse; terminated if no replacement "on or
before the tenth business day". -/
def terminatedAfterLapse (businessDays : Nat) : Bool := 10 < businessDays

/-! ## 7. Statements and proofs -/

/-- With sunrise before sunset, every second is daytime or nighttime. -/
theorem pedicab_day_night_cover (r t s : Nat) :
    Daytime r t s = true ∨ Nighttime r t s = true := by
  simp only [Daytime, Nighttime, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]; omega

/-- They overlap exactly at sunrise and sunset. -/
theorem pedicab_overlap (r t s : Nat) (h : r < t) :
    (Daytime r t s = true ∧ Nighttime r t s = true) ↔ (s = r ∨ s = t) := by
  simp only [Daytime, Nighttime, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]; omega

/-- Night is Common's wrapping window from sunset to sunrise, whenever sunrise
comes first. -/
theorem nighttime_is_inWindow (r t s : Nat) (h : r < t) :
    Nighttime r t s = inWindow t r s := by
  have : ¬ t ≤ r := by omega
  simp [Nighttime, inWindow, this]

/-- At sunset the nighttime 500 feet governs. -/
theorem at_sunset_night_lamp_governs (r t : Nat) : frontLampNeeded r t t = 500 := by
  simp [frontLampNeeded, Nighttime]

/-- A lamp that meets the night rule meets the day rule. -/
theorem night_lamp_covers_day (l : Lights) (h : 500 ≤ l.frontNight) : 100 ≤ l.frontNight := by
  omega

/-- A two-seat pedicab with two adults and three children under five is not over capacity. -/
theorem toddlers_uncounted : overCapacity 2 [30, 31, 2, 3, 4] = false ∧
    overCapacity 2 [30, 31, 5] = true := by decide

/-- But § 46-172 still needs a belt for each of the five, or one continuous belt. -/
example : beltsOk 5 2 false = false ∧ beltsOk 5 2 true = true := by decide

/-- Paid and inspected on February 1 of any year: the fee is on time, the inspection late. -/
theorem february_first_split (y : Nat) : feeOnTime y (date y 2 1) = true ∧
    inspectionOnTime y (date y 2 1) = false := by
  simp only [feeOnTime, inspectionOnTime, decide_eq_true_eq, decide_eq_false_iff_not]
  exact ⟨Nat.le_refl _, Nat.lt_irrefl _⟩

/-- A 35 mph street is open to pedicabs; a 40 mph street only to cross. -/
theorem thirty_five_open :
    speedStreetOffense 35 false = false ∧ speedStreetOffense 40 false = true ∧
    speedStreetOffense 40 true = false ∧ pickupOffense 40 = true := by decide

/-- Crossing a fast street is allowed but stopping on it for a passenger is not. -/
theorem crossing_no_pickup (l : Nat) (h : 35 < l) :
    speedStreetOffense l true = false ∧ pickupOffense l = true := by
  simp [speedStreetOffense, pickupOffense, h]

/-- § 46-167(b)(4): a 13-foot outside lane without a bike lane frees the pedicab
from the right edge; a 14-foot lane does not. -/
example : rightEdgeOffense true false ⟨false, false, false, 13, false, false, false⟩ = false ∧
    rightEdgeOffense true false ⟨false, false, false, 14, false, false, false⟩ = true := by decide

/-- § 46-151(b)(4) binds natural persons only: a 17-year-old cannot hold a
permit, a corporation needs no age. -/
example : permitQualified ⟨true, true, 17, true, true, true⟩ = false ∧
    permitQualified ⟨true, false, 0, false, true, true⟩ = true := by decide

/-- § 46-174: 54 inches is lawful, 55 is not. § 46-173: one trailer, not two. -/
example : widthOk 54 = true ∧ widthOk 55 = false ∧ trailerOk 1 = true ∧ trailerOk 2 = false := by
  decide

/-- § 46-170: the minimum lights pass. -/
example : lightsOk ⟨100, 500, 50, 300, 500⟩ = true ∧ lightsOk ⟨100, 499, 50, 300, 500⟩ = false := by
  decide

/-- § 46-163: a fare above what was agreed, or any fare after "gratuity only". -/
example : fareOffense 20 20 false = false ∧ fareOffense 25 20 false = true ∧
    fareOffense 5 20 true = true := by decide

/-- § 46-155(c): a decision may come as late as 45 business days after mailing. -/
example : latestDecision = 45 := by decide

/-- § 46-141: a bicycle with a 20-inch wheel is a bicycle; a two-wheeler with
two 12-inch wheels is not. -/
example : isBicycleOrTricycle true [20, 12] = true ∧ isBicycleOrTricycle true [12, 12] = false := by
  decide

/-- § 46-176: $1,000,000 each way, city named. -/
example : insuranceOk (dollars 1_000_000) (dollars 1_000_000) true = true ∧
    insuranceOk (dollars 999_999) (dollars 1_000_000) true = false := by
  decide

end TxLaw.Rules.Houston.Ch46Pedicabs
