import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 26, Article VII: valet parking services

Written from the printed code (Supplement No. 92), §§ 26-371 to 26-452: the
operator's permit (division 2), how a permitted service must operate
(division 3) and valet zones on the roadway (division 4).

1. **Types** – a valet operation's facts, an attendant's record, a zone request.
2. **The text** – definitions with numbers in them (§ 26-371), the offenses and
   their defenses (§ 26-372), permit denial, term and revocation
   (§§ 26-392, 26-394, 26-418), insurance and indemnity limits (§§ 26-391(b),
   26-411), operating rules (§§ 26-412, 26-414 to 26-417), zone size, notice,
   term, signage, transfer, temporary zones, special events, suspension and
   revocation (§§ 26-442 to 26-452).
3. **Statements and proofs.**

Findings, each stated as a theorem:

* **Two rules on how big a valet zone may be.** § 26-442(b): "not more than three
  parallel parking spaces, unless, under certain conditions, the traffic engineer
  approves the use of more spaces; provided, however, for a major event venue, a
  valet zone may include up to nine parallel parking spaces per blockface".
  § 26-444(b): the spaces "shall not exceed the equivalent of three ... or for a
  valet zone serving a major event venue, the equivalent of nine ...; provided
  that the traffic engineer may authorize the use of additional spaces by a
  hotel". Read alone, a restaurant zone of four approved spaces passes § 26-442
  and fails § 26-444 (`zone_size_rules_disagree`); without an approval of extra
  spaces the two agree (`zone_size_rules_agree_without_approval`). The two can
  be harmonized: § 26-442's "under certain conditions" is most naturally filled
  in by § 26-444(b)'s hotel condition, so this is an ambiguity rather than a
  contradiction. § 26-442 counts nine "per blockface", § 26-444 nine per zone,
  and § 26-444(c) allows several zones on a blockface; two venue zones of nine
  would put 18 on one blockface (`venue_cap_units_differ`). Both caps apply, so
  the per-blockface nine of § 26-442 is the binding one.
* **The attendant's driving record is read per twelve-month window.** § 26-415(3)
  allows "no more than two convictions for offenses that occurred within any
  12-month period during the preceding three years". Three convictions spread a
  year apart pass; three in one year do not (`spread_out_convictions_pass`).
* **A stand on a narrow sidewalk.** § 26-416(a)(1) limits the stand to "four
  feet by four feet or one-half the width of the sidewalk if the sidewalk is
  less than eight feet wide"; read as the smaller of the two, the limits meet at
  eight feet (`stand_limit_continuous_at_eight_feet`).
* **Short suspensions have no hearing.** § 26-451(b) gives a hearing only for a
  permanent suspension or "the temporary suspension of a valet zone of more than
  seven days" (`seven_day_suspension_no_hearing`). The threshold looks
  deliberate; it is recorded as a boundary, not a defect.

Not modelled: the contents of applications and notices, the valet parking plan,
nondiscrimination (§ 26-412(13)), what "unreasonably interfere" and
"hazard" mean (Bool inputs where used). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch26Valet

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Article VII cites no state law; the authority for enforcing it is the state
law on enforcement of municipal ordinances. -/
def cites : List (Code × String) := [(.LG, "54.001"), (.LG, "51.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["26-371", "26-372", "26-391", "26-392", "26-394", "26-411", "26-412", "26-413", "26-414",
   "26-415", "26-416", "26-417", "26-418", "26-419", "26-441", "26-442", "26-443", "26-444",
   "26-445", "26-446", "26-447", "26-448", "26-449", "26-450", "26-451", "26-452"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types and definitions -/

/-- § 26-371 "Major event venue means a venue with seating capacity for at least
2,000 patrons." -/
def majorVenue (seats : Nat) : Bool := 2000 ≤ seats

/-- § 26-371 "Principal" includes, for a corporation, "each other person who
holds ten percent or more of the outstanding shares". Shares in basis points. -/
def isPrincipalShareholder (basisPoints : Nat) : Bool := 1000 ≤ basisPoints

/-- § 26-371 "Special event means an event occurring at a specific location
outside the central business district not more than twelve times in a 12-month
period and for not more than three consecutive 24 hour periods per event". -/
def specialEvent (inCBD : Bool) (timesIn12Months hours : Nat) : Bool :=
  !inCBD && decide (timesIn12Months ≤ 12) && decide (hours ≤ 3 * 24)

/-- § 26-371 "Temporary valet zone means a valet zone that operates ... for not
more than a 14-day period"; § 26-449(b) "up to a 14-day period". -/
def temporaryZoneLength (days : Nat) : Bool := days ≤ 14

/-! ## 2. The text -/

/-! ### § 26-372: offenses -/

/-- The facts of a valet operation. -/
structure Op where
  hasPermit : Bool
  /-- pick-up point and storage both on private property, roadway used only to
  drive between them (§ 26-372(a) defense) -/
  privateOnly : Bool
  violatesTerms : Bool
  displaysPermit : Bool
  inCBD : Bool
  /-- vehicles parked at the curb or elsewhere on the roadway -/
  parksOnRoadway : Bool
  pickupOutsideZone : Bool
  noticedSpecialEvent : Bool
  disabilityAccommodation : Bool
  hangTag : Bool
  deriving DecidableEq, Repr

/-- § 26-372(a)–(f), with the defenses of (a) and (e). -/
def offenses26_372 (o : Op) : List String :=
  (if !o.hasPermit && !o.privateOnly then ["(a)"] else []) ++
  (if o.hasPermit && o.violatesTerms then ["(b)"] else []) ++
  (if o.hasPermit && !o.displaysPermit then ["(c)"] else []) ++
  (if o.hasPermit && o.inCBD && o.parksOnRoadway then ["(d)"] else []) ++
  (if o.hasPermit && o.pickupOutsideZone && !o.noticedSpecialEvent && !o.disabilityAccommodation
    then ["(e)"] else []) ++
  (if o.hasPermit && !o.hangTag then ["(f)"] else [])

/-- § 26-372(d): "a fine of not less than $150.00 nor more than $500.00 for each
violation. Each act of parking a vehicle in violation of this subsection shall
constitute and be punishable as a separate offense." -/
def cbdParkingFine (acts : Nat) : Cents × Cents :=
  (dollars 150 * acts, dollars 500 * acts)

/-! ### Division 2: the permit -/

/-- § 26-392(a): a complete application is approved unless "(1) ... materially
false or incorrect or the applicant has failed in any material way to comply with
this article; (2) The applicant ... has had a valet parking service permit revoked
during the preceding one year period; (3) ... insurance ... does not meet ...
section 26-411 ...; (4) ... unresolved parking citations ...; or (5) ... not in
compliance with the criminal history provisions of section 1-10". The year of
(2) is a calendar year (§ 1-2); `revoked` is the day of the last revocation. -/
def permitIssues (complete paid falseInfo failedToComply insuranceOk unresolved criminalOk : Bool)
    (revoked : Option Day) (today : Day) : Bool :=
  complete && paid && !falseInfo && !failedToComply && insuranceOk && !unresolved && criminalOk &&
    match revoked with
    | none => true
    | some d => plusYears d 1 ≤ today

#guard !permitIssues true true false true true false true none (date 2027 1 1)
/- The year from 1 March 2027 takes in 29 February 2028. -/
#guard !permitIssues true true false false true false true (some (date 2027 3 1)) (date 2028 2 29)

/-- § 26-394 (and § 26-446 for zones): valid "for one year"; renewal "at least 30
days prior to the expiration". Days before expiry the renewal was filed. -/
def renewalTimely (daysBefore : Nat) : Bool := 30 ≤ daysBefore

/-- § 26-391(b): "THE PERMITTEE'S INDEMNIFICATION IS LIMITED TO $500,000.00 PER
OCCURRENCE", for the term and "FOR TWO YEARS AFTER THE PERMIT EXPIRES". -/
def indemnity (loss : Cents) : Cents := min loss (dollars 500_000)

/-- The last day of those two years, calendar years (§ 1-2), for a permit that
expires on `expires` (28 February for a 29 February expiry, as `plusYears`
counts). -/
def indemnityTailEnds (expires : Day) : Day := plusYears expires 2

/- The two years from 1 March 2027 are 731 days. -/
#guard indemnityTailEnds (date 2027 3 1) == date 2029 3 1

/-- § 26-411: general liability "$500,000.00 Each Occurrence and $500,000.00
Annual Aggregate"; automobile or garage liability "$500,000.00 Combined Single
Limit per Accident", either one "Endorsed to Include Garage Keepers Legal
Liability Including Comprehensive and Collision Coverage for Vehicle Storage and
Coverage for Vehicle Driven by or at Direction of Permittee"; "The city shall be
named as an additional insured on the commercial general liability and garage
liability policies" (`cityNamed`: on each of those carried); cancellation only on
"30 days' advance written notice";
"A permit shall be automatically suspended ... for any period of time that any of
the insurance required ... is not in effect." -/
def insuranceOk (glOccurrence glAggregate autoOrGarage : Cents) (noticeDays : Nat)
    (garageKeepersEndorsed cityNamed : Bool) : Bool :=
  decide (dollars 500_000 ≤ glOccurrence) && decide (dollars 500_000 ≤ glAggregate) &&
    decide (dollars 500_000 ≤ autoOrGarage) && decide (30 ≤ noticeDays) &&
    garageKeepersEndorsed && cityNamed

#guard insuranceOk 50000000 50000000 50000000 30 true true
#guard !insuranceOk 50000000 50000000 50000000 30 false true
#guard !insuranceOk 50000000 50000000 50000000 30 true false

def permitInForce (issued revoked insuranceInEffect : Bool) : Bool :=
  issued && !revoked && insuranceInEffect

/-- § 26-418(c) (and § 26-452(c)): a hearing request "must be made in writing
... within twenty days of the date of the director's notice of revocation". -/
def revocationHearingTimely (days : Nat) : Bool := days ≤ 20

/-! ### Division 3: operations -/

/-- § 26-412(4): no vehicle may stand at the pick-up and drop-off point "for more
than five minutes, inclusive of loading and unloading passengers". -/
def standingOk (minutes : Nat) : Bool := minutes ≤ 5

/-- § 26-412(1), (3), (10)–(11): one stand per location, no parking at the
pick-up point, a hang tag on every car, keys not stored in the car. -/
def operationsOk (stands : Nat) (parksAtPickup hangTag keysInCar : Bool) : Bool :=
  decide (stands = 1) && !parksAtPickup && hangTag && !keysInCar

/-- § 26-414: in the central business district, no "standing of vehicles in any
moving lane of traffic approaching the pick-up and drop-off point". -/
def cbdQueueOk (inCBD standingInMovingLane : Bool) : Bool := !(inCBD && standingInMovingLane)

/-- § 26-417: "All vehicles parked by an attendant shall be legally parked". -/
def parkedLegally (legal : Bool) : Bool := legal

/-- § 26-413: an operator "not required to be permitted" keeps proof of insurance
at each location and shows it on request. -/
def unpermittedDutyMet (needsPermit proofOnSite : Bool) : Bool := needsPermit || proofOnSite

/-- § 26-415(3): a licence "with no more than two convictions for offenses that
occurred within any 12-month period during the preceding three years". The days
of the offenses that led to convictions. § 1-2: calendar months and years. **A
choice:** read as: among offenses whose third anniversary is after `today`, no
twelve months starting on one of them hold more than two
(`CaseLaw.drivingRecord`). -/
def recordOk (offenses : List Day) (today : Day) : Bool :=
  let recent := offenses.filter fun d => today < plusYears d 3
  recent.all fun d => decide ((recent.filter fun e => d ≤ e && e < plusMonths d 12).length ≤ 2)

/-- § 26-415: an attendant must "(1) Be 18 years of age or older", have a valid
class A, B or C licence with the record above, and wear a name tag; records kept
"for a period of three years". -/
def attendantOk (age : Nat) (licensed nameTag : Bool) (offenses : List Day) (today : Day) : Bool :=
  decide (18 ≤ age) && licensed && nameTag && recordOk offenses today

/-- § 26-416(a)(1): a stand on public right-of-way may occupy "no greater than
four feet by four feet or one-half the width of the sidewalk if the sidewalk is
less than eight feet wide". **A choice:** on a narrow sidewalk the side may not
exceed the smaller of four feet and half the width. Inches. -/
def standSideLimit (sidewalkIn : Nat) : Nat :=
  if sidewalkIn < 8 * 12 then min (4 * 12) (sidewalkIn / 2) else 4 * 12

/-- § 26-416(a)(5): a sign "not larger than four feet high by four feet wide with
an area no smaller than 12 inches by 18 inches". Inches. -/
def standSignOk (h w : Nat) : Bool := decide (h ≤ 48 ∧ w ≤ 48 ∧ 12 * 18 ≤ h * w)

/-- § 26-419: "All valet operations are subject to temporary suspension when a
police officer determines that the continued operation ... constitutes a hazard"
(a judgment, a Bool input). -/
def mayOperate (permitInForce policeSuspends : Bool) : Bool := permitInForce && !policeSuspends

/-! ### Division 4: valet zones -/

/-- § 26-441(a): "The owner or tenant of one or more commercial establishments
located on a blockface may apply ... for designation of a valet zone." -/
def mayApplyForZone (commercialOwnerOrTenantOnBlockface : Bool) : Bool :=
  commercialOwnerOrTenantOnBlockface

/-- §§ 26-444(e)–(f), 26-445: the parking official approves "Based upon the
traffic engineer's determination" that the zone and plan "are feasible and
consistent with sound traffic engineering" (a judgment, a Bool input), within
the size rules. -/
def zoneApproved (engineerFinds sizeOk : Bool) : Bool := engineerFinds && sizeOk

/-- § 26-442(b): "not more than three parallel parking spaces, unless, under
certain conditions, the traffic engineer approves the use of more spaces;
provided, however, for a major event venue, a valet zone may include up to nine
parallel parking spaces per blockface". -/
def sizeOk26_442 (spaces : Nat) (venue engineerApprovesMore : Bool) : Bool :=
  decide (spaces ≤ 3) || engineerApprovesMore || (venue && decide (spaces ≤ 9))

/-- § 26-444(b): "shall not exceed the equivalent of three parallel parking
spaces, or for a valet zone serving a major event venue, the equivalent of nine
...; provided that the traffic engineer may authorize the use of additional
spaces by a hotel". -/
def sizeOk26_444 (spaces : Nat) (venue hotel engineerApprovesMore : Bool) : Bool :=
  decide (spaces ≤ 3) || (venue && decide (spaces ≤ 9)) || (hotel && engineerApprovesMore)

/-- § 26-442(b) counts a venue's nine spaces per blockface; § 26-444(b) per valet
zone, and § 26-444(c) allows more than one zone on a blockface. Spaces on one
blockface with `zones` zones of nine each. -/
def venueSpacesPerBlockface (zones : Nat) : Nat := 9 * zones

/-- § 26-443(c): notice to owners "within 200 feet"; input "received ... within
ten business days after the date of the notice will be considered". -/
def zoneNoticeReach (feet : Nat) : Bool := feet ≤ 200
def zoneInputCounted (businessDays : Nat) : Bool := businessDays ≤ 10

/-- § 26-447(b): flip signs showing a valet zone "not more than two hours prior to
a scheduled event and while the zone is in operation". Minutes before the event
the sign was flipped. -/
def flipSignOk (minutesBefore : Nat) : Bool := minutesBefore ≤ 120

/-- What became of an appeal from a denied transfer. -/
inductive Appeal where
  | notTaken
  | pending
  /-- decided on `day`, leaving the transfer denied -/
  | upheld (day : Nat)
  /-- the denial was set aside -/
  | reversed
  deriving DecidableEq, Repr

/-- § 26-448(a): after a transfer is denied the zone "shall terminate on the 30th
day following notice of denial and any appeal therefrom, unless the applicant
comes into compliance with this article"; (b) changes need notice "not less than
ten days prior". The day the zone ends; `none` while no end date is fixed (an
appeal is pending), or if the denial was reversed or the applicant has come into
compliance. **A choice:** when an appeal upholds the denial, the thirty days run
from its decision. -/
def transferZoneEnds (noticeDay : Nat) (appeal : Appeal) (complies : Bool) : Option Nat :=
  if complies then none
  else match appeal with
    | .notTaken => some (noticeDay + 30)
    | .pending => none
    | .upheld d => some (d + 30)
    | .reversed => none

#guard transferZoneEnds 0 .notTaken false == some 30 && transferZoneEnds 0 (.upheld 45) false == some 75
#guard transferZoneEnds 0 .pending false == none && transferZoneEnds 0 .notTaken true == none
#guard transferZoneEnds 0 .reversed false == none
def changeNoticeOk (daysBefore : Nat) : Bool := 10 ≤ daysBefore

/-- § 26-449: a temporary zone needs an application "not later than seven business
days prior", lasts "up to a 14-day period", and may be had "up to six times in a
12-month period, provided that for a major event venue ... up to 20 times". -/
def temporaryZoneOk (businessDaysAhead days priorIn12Months : Nat) (venue : Bool) : Bool :=
  decide (7 ≤ businessDaysAhead) && temporaryZoneLength days &&
    decide (priorIn12Months < (if venue then 20 else 6))

/-- § 26-450: notice of a special event "not later than 48 hours before". -/
def specialEventNoticeOk (hoursBefore : Nat) : Bool := 48 ≤ hoursBefore

/-- § 26-451(b): a hearing, on request "within ten days of receipt of the notice",
for "the permanent suspension of a valet zone or the temporary suspension of a
valet zone of more than seven days". `none` is permanent. -/
def suspensionHearing (days : Option Nat) (requestDay : Nat) : Bool :=
  decide (requestDay ≤ 10) &&
    match days with
    | none => true
    | some d => decide (7 < d)

/-- § 26-452(a): grounds to revoke a zone designation, any one suffices. -/
def zoneRevocable (conditionBreach notServing wrongHours notRenewed offPlan opsBreach : Bool) : Bool :=
  conditionBreach || notServing || wrongHours || notRenewed || offPlan || opsBreach

/-! ## 3. Statements and proofs -/

/-- A restaurant zone of four spaces the traffic engineer approves: allowed by
§ 26-442, not by § 26-444. A hotel zone of twelve approved spaces: allowed by
both. -/
theorem zone_size_rules_disagree :
    sizeOk26_442 4 false true = true ∧ sizeOk26_444 4 false false true = false ∧
    sizeOk26_442 12 false true = true ∧ sizeOk26_444 12 false true true = true := by decide

/-- The rules agree whenever no approval of extra spaces is in play. -/
theorem zone_size_rules_agree_without_approval (n : Nat) (venue hotel : Bool) :
    sizeOk26_442 n venue false = sizeOk26_444 n venue hotel false := by
  cases venue <;> cases hotel <;> simp [sizeOk26_442, sizeOk26_444]

/-- Two venue zones on one blockface give 18 spaces, twice § 26-442's per-
blockface nine. -/
theorem venue_cap_units_differ : 9 < venueSpacesPerBlockface 2 := by decide

/-- Three convictions a year apart pass § 26-415(3); three within a year fail; a
conviction more than three years back is not counted. -/
theorem spread_out_convictions_pass :
    recordOk [date 2029 12 1, date 2028 11 1, date 2027 10 1] (date 2030 1 1) = true ∧
    recordOk [date 2029 12 1, date 2029 9 1, date 2029 6 1] (date 2030 1 1) = false ∧
    recordOk [date 2029 12 1, date 2029 9 1, date 2026 9 1] (date 2030 1 1) = true := by decide

/-- 1 March 2027 to 29 February 2028 is one twelve-month period, 366 days; the
three years from 1 March 2027 are not over on 28 February 2030. -/
example :
    recordOk [date 2027 3 1, date 2027 6 1, date 2028 2 29] (date 2028 6 1) = false ∧
    recordOk [date 2027 3 1, date 2027 6 1, date 2028 3 1] (date 2028 6 1) = true ∧
    recordOk [date 2027 3 1, date 2027 4 1, date 2027 5 1] (date 2030 2 28) = false ∧
    recordOk [date 2027 3 1, date 2027 4 1, date 2027 5 1] (date 2030 3 1) = true := by decide

/-- A 17-year-old cannot be an attendant. -/
example : attendantOk 17 true true [] (date 2030 1 1) = false ∧
    attendantOk 18 true true [] (date 2030 1 1) = true := by decide

/-- The stand limit meets itself at eight feet: half of eight feet is four. -/
theorem stand_limit_continuous_at_eight_feet :
    standSideLimit (8 * 12 - 1) = 47 ∧ standSideLimit (8 * 12) = 48 := by decide

/-- On a six-foot sidewalk the stand may be three feet a side. -/
example : standSideLimit 72 = 36 := by decide

/-- The sign rules leave room: 12 by 18 inches up to 4 by 4 feet. -/
example : standSignOk 12 18 = true ∧ standSignOk 10 18 = false ∧ standSignOk 48 49 = false := by decide

/-- Standing six minutes at the pick-up point is too long. -/
example : standingOk 5 = true ∧ standingOk 6 = false := by decide

/-- Parking two cars on a downtown curb: two offenses, $300 to $1,000. -/
example : cbdParkingFine 2 = (dollars 300, dollars 1_000) := by decide

/-- An unpermitted valet working entirely on private property commits nothing;
the same valet taking cars at the curb commits (a). -/
example : offenses26_372 ⟨false, true, false, false, false, false, false, false, false, true⟩ = [] ∧
    offenses26_372 ⟨false, false, false, false, false, false, false, false, false, true⟩ = ["(a)"] := by
  decide

/-- A permitted valet downtown parking at the curb, using a non-zone pick-up for
an un-noticed event: (d) and (e). -/
example : offenses26_372 ⟨true, false, false, true, true, true, true, false, false, true⟩ = ["(d)", "(e)"] := by
  decide

/-- A noticed special event is a defense to (e). -/
example : offenses26_372 ⟨true, false, false, true, false, false, true, true, false, true⟩ = [] := by decide

/-- A special event must be outside downtown, at most 12 times a year and three
days at a time. -/
example : specialEvent false 12 72 = true ∧ specialEvent false 13 24 = false ∧
    specialEvent true 1 1 = false ∧ specialEvent false 1 73 = false := by decide

/-- A revocation bars a new permit until a calendar year has run. -/
example : permitIssues true true false false true false true (some (date 2026 1 10)) (date 2027 1 9) = false ∧
    permitIssues true true false false true false true (some (date 2026 1 10)) (date 2027 1 10) = true := by
  decide

/-- A police suspension stops even a permitted operation. -/
example : mayOperate true true = false := by decide

/-- A $2 million loss: the permittee indemnifies $500,000. -/
example : indemnity (dollars 2_000_000) = dollars 500_000 := by decide

/-- A lapse in insurance suspends the permit by itself. -/
example : permitInForce true false false = false := by decide

/-- A seven-day temporary suspension gets no hearing; eight days does. -/
theorem seven_day_suspension_no_hearing :
    suspensionHearing (some 7) 1 = false ∧ suspensionHearing (some 8) 1 = true ∧
    suspensionHearing none 11 = false := by decide

/-- A restaurant's seventh temporary zone in a year is refused; a stadium's
seventh is not. -/
example : temporaryZoneOk 7 14 6 false = false ∧ temporaryZoneOk 7 14 6 true = true ∧
    temporaryZoneOk 6 3 0 false = false := by decide

/-- Flip signs two hours ahead are on time; two hours and a minute are not. -/
example : flipSignOk 120 = true ∧ flipSignOk 121 = false := by decide

/-- Renewal 29 days before expiry is late. -/
example : renewalTimely 29 = false := by decide

/-- A shareholder of 10 percent is a principal; 9.99 percent is not. -/
example : isPrincipalShareholder 1000 = true ∧ isPrincipalShareholder 999 = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def zoneSize : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 26-442(b), 26-444(b): may the traffic engineer approve more \
    than three spaces for a valet zone that serves neither a hotel nor a major event \
    venue, and is a venue's nine counted per blockface or per zone?"
  assumed := "Both sections modelled (`sizeOk26_442`, `sizeOk26_444`); the likelier reading \
    takes § 26-442's 'certain conditions' from § 26-444(b) (hotels only) and applies both \
    caps, so a venue gets nine per blockface in all."

def drivingRecord : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-415(3): does 'no more than two convictions for offenses that \
    occurred within any 12-month period during the preceding three years' bar three \
    convictions spread over three years?"
  assumed := "No: the count is per window of twelve calendar months, among offenses whose \
    third anniversary (28 February for a 29 February offense) has not arrived (`recordOk`)."

def transferAppeal : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-448(a): when a denied transfer is appealed, is 'the 30th day \
    following notice of denial and any appeal therefrom' counted from the decision of the appeal?"
  assumed := "Yes (`transferZoneEnds`)."

theorem transferAppeal_settled : Settled transferAppeal := sorry
theorem zoneSize_settled : Settled zoneSize := sorry
theorem drivingRecord_settled : Settled drivingRecord := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch26Valet
