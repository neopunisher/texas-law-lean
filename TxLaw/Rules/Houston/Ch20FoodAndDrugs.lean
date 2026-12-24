import TxLaw.Rules.Core
import TxLaw.Rules.Houston.Common
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 20: food and drugs

Written from the printed code (Supplement No. 92; Chapter 20 as amended through
Ord. No. 2025-743), in three passes:

1. **Types** – temperatures in whole degrees Fahrenheit, times in minutes,
   hours or days, money in cents, a few records of facts.
2. **The text, clause by clause** – Article I: the hold-and-hearing on
   condemned food (§ 20-2(5)) and the home-kitchen sale without a permit
   (§ 20-4); Article II: the penalty (§ 20-19), inspection frequency and
   reinspection (§ 20-20), plan review fees (§ 20-25), the FOG notice (§ 20-26),
   the food dealer's permit and the temporary permit (§§ 20-36, 20-38(b)(1a),
   20-40), the mobile unit medallion (§§ 20-37, 20-38(b)(2)), the late-renewal
   fee and the park fee waiver (§ 20-38(b)(4), (c), (d)), suspension, hearing
   and reinspection (§ 20-41), food handler training and certificates
   (§§ 20-54, 20-55, 20-58); Article III: certified farmers markets (§§ 20-187,
   20-189 to 20-192, 20-194 to 20-196); Article IV: vending machines (temperatures,
   loading, sanitizing, screens, clearances, check valves, lettering, notices,
   exemptions and penalty: §§ 20-200, 20-201, 20-203, 20-204, 20-206 to 20-209,
   20-211 to 20-216, 20-219); Article V: charitable food service events
   (§§ 20-251, 20-252, 20-254).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Five references to repealed or missing text.** Ord. No. 2025-743
  repealed §§ 20-21 to 20-24 and 20-52, 20-53 were already reserved, yet
  § 20-37(a) issues a medallion "only after an inspection reveals satisfactory
  compliance with the provisions of section 20-22"; § 20-41(a) makes "operation
  ... in violation of any provision of section 20-53" a ground for suspension;
  § 20-190(2) refers to shell eggs "as described in section 20-21.1(b)(3)";
  § 20-190(4) requires the food service manager's course "in accordance with
  sections 20-52 and 20-53"; and § 20-36(a) opens "Except as permitted in
  subsection (e) of this section", but § 20-36 ends at (d)
  (`references_to_missing_text`). (§ 20-38(b)(4)'s
  "complete application ... at least seven days prior ... as specified in section
  20-36(b)" is not one of them: § 20-36(b) specifies what a complete temporary
  application contains, and the seven days are § 20-38(b)(4)'s own.) Read
  literally, the
  § 20-37 inspection has no content and the § 20-41 ground can never be met
  (`section_20_53_ground_vacuous`).
* **No food handler fee is "set forth in this division".** § 20-54(c) requires
  "the appropriate fees as set forth in this division"; the fee section
  (§ 20-57) was repealed, and nothing else in Division 3 states a fee
  (`no_division_3_fee`).
* **Renewal on time, and a day's grace on the fee.** § 20-40 requires renewal
  "on or before the expiration date"; the § 20-38(b)(4) investigative fee
  applies only if the renewal is not received "on or before the business day
  after" it. A renewal on that next business day is late but owes no
  investigative fee (`one_day_grace`). The grace is for the fee only: the permit
  has expired, so operating that day is still operating without a valid permit
  (§§ 20-36(a), 20-19(c)). A farmers market license must be renewed "before" the
  expiration date (§ 20-192(d)), a day earlier than a food dealer's permit.
* **A vacuous qualifier.** § 20-214(a) exempts from the health department's
  telephone number "those machines described in section 20-216 ... which do not
  dispense any [TCS] foods"; every § 20-216 machine dispenses only non-TCS food,
  so the qualifier excludes nothing (`section_20_216_machines_all_non_tcs`).
* **Penalties differ.** Article II's fine of $50 to $2,000 counts "Each day"
  separately (§ 20-19(c)); Article IV's (§ 20-219(d)) does not say so, but
  § 1-6(a)'s "Each day any violation ... shall constitute a separate offense"
  supplies it. Both give way to the state penalty where the conduct is also a
  state offense (§§ 20-19(c), 20-219(d)). Article V sets no penalty, so
  § 1-6(a)'s $500 applies to a food service event without the owner's consent
  (`charitable_penalty_general`).
* **Restricted-operations units and the medallion.** § 20-37(a) requires a
  medallion for each unit "other than restricted operations mobile food units";
  § 20-37(b) forbids operating "any mobile food unit" without one
  (`CaseLaw.restrictedMedallion`).

Checked and found consistent: TCS food may leave the safe range only during
necessary preparation and packaging or for loading (§ 20-204(g)), and the
loading exception (ten minutes plus thirty of recovery) ends
(`loading_window_bounded`); the farmers market sampling temperatures agree with
the vending "safe temperatures" except for shell eggs at 45°F
(`egg_exception_only`).

Choices, each marked "**A choice:**" where made: a restricted-operations mobile
unit needs no medallion; "N days" counts the triggering day as day 0.

Not modelled: the FDA Model Food Code and TFER, adopted by reference
(§ 20-17); judgment standards (sound condition, good hygiene, adequate
protection), which are inputs; inspection reports and service of notices
(§§ 20-43, 20-217, 20-218). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch20FoodAndDrugs

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 20-58 accepts food handler training "accredited by the State of Texas
pursuant to subchapter D of chapter 438 of the Health and Safety Code" (§ 438.046
is the accreditation section of that subchapter). § 438.018 is the state penalty
used to illustrate the state-offense provisos of §§ 20-19(c) and 20-219(d). -/
def cites : List (Code × String) := [(.HS, "438.046"), (.HS, "438.018"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["20-2", "20-4", "20-19", "20-20", "20-25", "20-26", "20-36", "20-37", "20-38", "20-40",
   "20-41", "20-54", "20-55", "20-58", "20-187", "20-189", "20-190", "20-191", "20-192",
   "20-193", "20-194", "20-195", "20-196", "20-200", "20-201", "20-203", "20-204", "20-206", "20-207",
   "20-208", "20-209", "20-211", "20-212", "20-213", "20-214", "20-215", "20-216", "20-219",
   "20-251", "20-252", "20-254"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Article I -/

/-- § 20-2(5): a tagged product's owner must be "afforded the right of a public
hearing thereon within 24 hours, exclusive of Saturdays, Sundays and holidays
observed by the closure of city offices". The exclusion is of whole days, so
every hour of a weekday counts, night or day. `countableHours`: hours since
tagging, not counting those on an excluded day. -/
def holdHearingTimely (countableHours : Nat) : Bool := countableHours ≤ 24

/-- § 20-2(5): the countable hours from tagging to the hearing (days, and whole
hours after midnight). -/
def countableHours (holiday : Holidays) (tagged : Day) (taggedHour : Nat)
    (heard : Day) (heardHour : Nat) : Nat :=
  let start := tagged.n * 24 + taggedHour
  ((List.range (heard.n * 24 + heardHour - start)).filter fun i =>
    isBusinessDay holiday ⟨(start + i) / 24⟩).length

/-- Tagged Monday 9 a.m., heard Wednesday 9 a.m.: 48 hours, late. Friday 9 a.m.
to Monday 9 a.m.: 24, the weekend not counted. -/
example : countableHours noHolidays (date 2026 12 14) 9 (date 2026 12 16) 9 = 48 ∧
    holdHearingTimely (countableHours noHolidays (date 2026 12 14) 9 (date 2026 12 16) 9) = false ∧
    countableHours noHolidays (date 2026 12 11) 9 (date 2026 12 14) 9 = 24 := by decide

/-- § 20-4: food from an unlicensed home kitchen may be sold without a permit if
(1) not TCS food, (2) not sold in a food establishment, and (3) labeled with the
operation's name and address, the product name, major allergens and the
home-kitchen statement. -/
def homeSaleOk (tcs inFoodEstablishment labelComplete : Bool) : Bool :=
  !tcs && !inFoodEstablishment && labelComplete

/-! ## 2. Article II: food establishments -/

/-- § 20-19(c): "a fine of not less than $50.00 nor more than $2,000.00. Each day
a violation ... continues shall constitute a separate offense." Lowest and highest over
`days`. "Provided, however, if a person is convicted of an offense under this
article that also constitutes a violation of any other criminal provision of
the laws of the State of Texas, the person shall be subject to the criminal
penalties set out in the laws of Texas for the offense": `statePenalty` is the
fine range state law sets for the offense, when there is one (its own day
count included; jail is not modelled). -/
def fineRange20_19 (days : Nat) (statePenalty : Option (Cents × Cents) := none) : Cents × Cents :=
  statePenalty.getD (perDay (dollars 50) days, perDay (dollars 2_000) days)

/-- § 20-20(a): inspection "at least once every 12 months", "except that risk
category 1 food establishments shall be inspected at least once every 24
months". § 1-2: calendar months, so it is overdue once the day that many months
after the `last` inspection has passed. -/
def inspectionOverdue (riskCategory1 : Bool) (last today : Day) : Bool :=
  decide (plusMonths last (if riskCategory1 then 24 else 12) < today)

/- The twelve months from 1 March 2027 are 366 days. -/
example : inspectionOverdue false (date 2027 3 1) (date 2028 3 1) = false ∧
    inspectionOverdue false (date 2027 3 1) (date 2028 3 2) = true := by decide

/-- § 20-20(c), (d): a closed establishment may not resume until a reinspection
clears it; permits are not renewed while reinspection fees are owed. -/
def mayResume (reinspectionCleared : Bool) : Bool := reinspectionCleared

def mayRenewAfterReinspection (reinspectionFeesOwed : Cents) : Bool := reinspectionFeesOwed == 0

/-- § 20-25(e): "In the event that construction, remodeling, or alteration began
prior to approval of plans and specifications, the fees ... shall be doubled";
the technology fee is added either way. -/
def planReviewFee (scheduleFee techFee : Cents) (startedEarly : Bool) : Cents :=
  (if startedEarly then 2 * scheduleFee else scheduleFee) + techFee

/-- § 20-26: an establishment "registered under section 20-38(d)" must post the
FOG notice; § 20-38(d) registers "All food service establishments, except mobile
food units and temporary food establishments", paying "for each interceptor", so
only one with a grease interceptor is registered. -/
def fogNoticeRequired (foodService mobile temporary hasInterceptor : Bool) : Bool :=
  foodService && !mobile && !temporary && hasInterceptor

/-- § 20-36(a): "Permits for temporary food service establishments shall be
issued for a period of time not to exceed 14 consecutive days in conjunction
with a single event"; § 20-38(b)(1a) charges the base fee "for up to 14
consecutive days". -/
def temporaryPermitOk (days : Nat) (singleEvent : Bool) : Bool := singleEvent && days ≤ 14

/-- § 20-36(a)(1)–(3): no temporary permit is needed if the operator holds a
food dealer's permit, the operation is within its scope, and "All food is
prepared inside of the permitted establishment ... and then served outdoors on
the same premises". -/
def temporaryPermitNeeded (holdsPermit withinScope preparedInsideSamePremises : Bool) : Bool :=
  !(holdsPermit && withinScope && preparedInsideSamePremises)

/-- § 20-36(a): a permit is "only ... valid for the location specified" and
"shall become void upon the closing of any sale of the establishment". -/
def permitValid (sameLocation saleClosed : Bool) : Bool := sameLocation && !saleClosed

/-- § 20-37(a): "an individual medallion for each operating mobile food unit",
for units "other than restricted operations mobile food units" (`restricted`
of the `units`). **A choice:** that exception is given effect, although (b)
says "any mobile food unit" (`CaseLaw.restrictedMedallion`). -/
def medallionsNeeded (units : Nat) (restricted : Nat := 0) : Nat := units - restricted

/-- § 20-38(b)(2): medallions "are not transferable from one person to another nor
from one mobile food unit to another". -/
def medallionTransferable (_toAnotherPersonOrUnit : Bool) : Bool := false

/-- § 20-40: permit and medallion "valid for one year from the date of issuance
and shall be renewed on or before the expiration date". Days after expiration
at which the renewal arrives (0: the expiration date). -/
def renewalOnTime (daysAfterExpiration : Nat) (before : Bool) : Bool :=
  before || daysAfterExpiration == 0

/-- § 20-38(b)(4): the special investigative fee is due if the renewal is not
received "on or before the business day after the date of expiration".
`businessDaysAfter`: business days after the expiration date when received. -/
def investigativeFeeDue (before : Bool) (businessDaysAfter : Nat) : Bool :=
  !before && 1 < businessDaysAfter

/-- § 20-38(b)(4): for a temporary permit, the fee is due if the complete
application is not received "at least seven days prior to beginning". § 20-38(c):
"The fees otherwise required by this section shall not be imposed" where the
park criteria are met (`parkWaiver`, the result of `parkFeeWaived`). -/
def temporaryLateFee (daysBefore : Nat) (parkWaiver : Bool := false) : Bool :=
  !parkWaiver && daysBefore < 7

/-- § 20-38(c): no § 20-38 fee for a temporary permit in a city park if (1) a community
organization at a permitted gathering whose user fees were waived, (2) all
volunteers unpaid, and (3) all proceeds kept for the organization or donated. -/
def parkFeeWaived (communityOrgWaivedGathering allVolunteers proceedsKept : Bool) : Bool :=
  communityOrgWaivedGathering && allVolunteers && proceedsKept

/-- § 20-41(b): the hearing "shall be held not later than ten days after the date
the permit or medallion is suspended"; (h) the reinspection "in no event no later
than three regular working days after the receipt of the request". -/
def suspensionHearingTimely (days : Nat) : Bool := days ≤ 10

def reinspectionTimely (workingDays : Nat) : Bool := workingDays ≤ 3

/-- § 20-41(a): grounds for suspension: the holder "does not comply with the
requirements of this article or section 21-244 or section 21-247(b) of this
Code" (the smoking signs and ashtrays, and the duty to ask a smoker to stop),
or a "substantial hazard to public health". Also named is "operation ... in
violation of any provision of section 20-53", a reserved section with no
provisions. -/
def provisionsOf20_53 : List String := []

def suspensionGround (noncompliant hazard : Bool) (violated20_53 : List String)
    (violates21_244 : Bool := false) (violates21_247b : Bool := false) : Bool :=
  noncompliant || violates21_244 || violates21_247b || hazard ||
    violated20_53.any (provisionsOf20_53.contains ·)

/-- § 20-37(e): "Any suspension or revocation of the food dealer's permit for a
food service establishment will be cause for suspension or revocation of the
medallion of any mobile food unit that is supplied or serviced by the
establishment." `ownGround`: a § 20-41(a) ground of the unit's own. -/
def medallionSuspensionGround (ownGround supplierSuspendedOrRevoked : Bool) : Bool :=
  ownGround || supplierSuspendedOrRevoked

/-- § 20-55(b): "A food handler training course may not exceed two hours."
Minutes. -/
def courseLengthOk (minutes : Nat) : Bool := minutes ≤ 120

/-- § 20-58: a food handler's certificate is "valid for a period of two years from
the date of issuance"; outside training is accepted if completed "within the
immediately preceding period of two years". § 1-2: "year" is a calendar year,
so the span is counted on the calendar, not in days. -/
def certificateValid (issued d : Day) : Bool :=
  decide (issued ≤ d) && decide (d < anniversary issued 2)

def outsideTrainingAccepted (completed applied : Day) (stateAccreditedOrCFP : Bool) : Bool :=
  stateAccreditedOrCFP && decide (minusYears applied 2 ≤ completed) && decide (completed ≤ applied)

/-- § 20-54(d): the health officer "may deny" an application with a knowingly
false statement. (c): fees "as set forth in this division": the Division 3
fee amounts in the current text. -/
def division3Fees : List Nat := []

def mayDenyHandler (knowinglyFalse : Bool) : Bool := knowinglyFalse

/-! ## 3. Article III: certified farmers markets -/

/-- § 20-187: unlawful to operate a market without a license; for a vendor to sell
any food "other than farm produce"; to prepare food "other than that involved in
sampling". -/
def marketUnlawful (licensed sellsNonProduce preparesBeyondSampling : Bool) : Bool :=
  !licensed || sellsNonProduce || preparesBeyondSampling

/-- § 20-196: the director "may authorize alternatives to particular
requirements" or "may waive any requirement of this division", and an approval
"shall be valid only if issued in writing and shall be limited in scope as
provided therein". The other definitions for this Article state the
requirements as they stand without an approval. `coveredByWrittenApproval`: an
approval in writing whose scope reaches this departure. -/
def marketViolation (meetsRequirement coveredByWrittenApproval : Bool) : Bool :=
  !meetsRequirement && !coveredByWrittenApproval

/-- § 20-189(1): dry ice or cold packs instead of mechanical refrigeration "only
if used for six hours or less during a single day". (9): no live animals
"within 20 feet" of food (20 feet is within 20 feet), except patrol dogs and
service animals. -/
def coldPacksOk (hoursToday : Nat) : Bool := hoursToday ≤ 6

def animalOk (feet : Nat) (patrolOrService : Bool) : Bool := patrolOrService || 20 < feet

/-- § 20-190(2): sampled TCS food "at the internal temperature of 41°F (5°C) or
below or 135°F (57°C) or above", shell eggs "at 45°F (7°C) or below". (3):
samples disposed of "within four hours after beginning of the operation". -/
def samplingTempOk (shellEggs : Bool) (f : Nat) : Bool :=
  if shellEggs then f ≤ 45 else f ≤ 41 || 135 ≤ f

def sampleDisposalOk (minutesSinceStart : Nat) (stillOut : Bool) : Bool :=
  !stillOut || minutesSinceStart ≤ 240

/-- § 20-191(a): each establishment inspected "at least once every 12 months";
(c) violations corrected at inspection unless extended, and "No extension shall
be granted where any significant risk of food borne illness is posed"; if not
corrected in time, "the health officer shall immediately suspend the license". -/
def extensionAllowed (significantRisk : Bool) : Bool := !significantRisk

def marketSuspended (correctedInTime : Bool) : Bool := !correctedInTime

/-- § 20-192(c), (d): a one-year license; renewal "received ... before the
expiration date" (strictly before). -/
def marketRenewalOnTime (daysBeforeExpiration : Nat) : Bool := 0 < daysBeforeExpiration

/-- § 20-194(b): when the license lapses or is suspended or revoked, "all
operations within the certified farmers market shall be suspended". -/
def marketMayOperate (licenseValid : Bool) : Bool := licenseValid

/-- § 20-195: appeal of a denial "within ten days". -/
def marketAppealTimely (days : Nat) : Bool := days ≤ 10

/-! ## 4. Article IV: vending machines -/

/-- § 20-200 "Safe temperatures ... means temperatures of 41°F (5°C) or below or
135°F (57°C) or above"; § 20-203 requires them "at all times, except as
otherwise provided in subsection 20-204(g)". -/
def safeTemp (f : Nat) : Bool := f ≤ 41 || 135 ≤ f

/-- § 20-204(g)(2): out of the safe range only "During the actual time required
to load or otherwise service the machine not to exceed ten minutes and for a
maximum machine ambient temperature recovery period of 30 minutes following".
Minutes since loading began; `loadMinutes` the loading time. -/
def inLoadingException (loadMinutes minutesSinceStart : Nat) : Bool :=
  loadMinutes ≤ 10 && minutesSinceStart ≤ loadMinutes + 30

/-- § 20-203 with § 20-204(g): is a TCS food temperature lawful at this minute?
(g)(1) excepts "necessary periods of preparation and packaging"
(`preparingOrPackaging`); (g)(2) the loading window. -/
def vendingTempLawful (f loadMinutes minutesSinceStart : Nat) (loading : Bool)
    (preparingOrPackaging : Bool := false) : Bool :=
  safeTemp f || preparingOrPackaging || (loading && inLoadingException loadMinutes minutesSinceStart)

/-- § 20-204(h): thermometers accurate "to an accuracy of ±3 degrees Fahrenheit". -/
def thermometerOk (reading actual : Nat) : Bool := reading ≤ actual + 3 && actual ≤ reading + 3

/-- § 20-207(f): sanitizing by "water of at least 180° Fahrenheit ... for 30
seconds" or "for one minute in a chemical sanitizing solution containing at least
50 parts per million ... of available chlorine, or 12.5 p.p.m. of available
iodine, or 200 p.p.m. of quaternary ammonium". Iodine in tenths of a p.p.m. -/
inductive Sanitizer where
  | hotWater (f seconds : Nat)
  | chlorine (ppm seconds : Nat)
  | iodineTenths (tenthsPpm seconds : Nat)
  | quat (ppm seconds : Nat)
  deriving DecidableEq, Repr

def sanitizeOk : Sanitizer → Bool
  | .hotWater f s => 180 ≤ f && 30 ≤ s
  | .chlorine p s => 50 ≤ p && 60 ≤ s
  | .iodineTenths p s => 125 ≤ p && 60 ≤ s
  | .quat p s => 200 ≤ p && 60 ≤ s

/-- § 20-208(c): screening "not less than 16 mesh to the inch" for food spaces,
"not less than 8 mesh" for separated condensers; § 20-212(e): "not less than 100
mesh" upstream of check valves; § 20-190(11) walls: "at least 16-mesh". -/
def meshOk (forFoodSpace : Bool) (mesh : Nat) : Bool := if forFoodSpace then 16 ≤ mesh else 8 ≤ mesh

/-- § 20-208(e)(2), (f)(2): clearance "of at least six (6) inches" under a
freestanding machine on legs; "4-inch (10.16 cm) legs" for counter machines;
(g): connection openings no larger than 1/32 inch. Sixty-fourths of an inch. -/
def freestandingOk (light : Bool) (elevatedInches : Nat) (rollers sealed : Bool) : Bool :=
  light || 6 ≤ elevatedInches || rollers || sealed

def connectionOpeningOk (sixtyFourths : Nat) : Bool := sixtyFourths ≤ 2

/-- § 20-209(e): an outdoor food vending machine needs overhead protection,
"except that machines vending canned beverages need not". -/
def overheadNeeded (outdoor cannedBeveragesOnly : Bool) : Bool := outdoor && !cannedBeveragesOnly

/-- § 20-211(b): microwave cavities and door edges "cleaned at least once a day".
Hours since last cleaning. -/
def microwaveOk (hoursSince : Nat) : Bool := hoursSince ≤ 24

/-- § 20-212(c), (d): post-mix soft drink machines "manufactured after January 1,
1975" with an air gap may have no copper tubing downstream of the gap; (d), for
machines of any date "indirectly connected to the external water supply
system": "No copper tubing or other potentially toxic tubing or contact
surfaces shall be permitted in or downstream from the check valves or backflow
devices." Check valves are inspected "not less than once every 12 months". -/
def copperBarred (manufactured : Day) (airGap : Bool) (indirectlyConnected : Bool := false) : Bool :=
  (airGap && decide (date 1975 1 1 < manufactured)) || indirectlyConnected

/-- § 20-212(d): "not less than once every 12 months", calendar months (§ 1-2),
from the `last` inspection. -/
def checkValveOverdue (last today : Day) : Bool := decide (plusMonths last 12 < today)

/- The twelve months from 1 March 2027 are 366 days. -/
example : checkValveOverdue (date 2027 3 1) (date 2028 3 1) = false ∧
    checkValveOverdue (date 2027 3 1) (date 2028 3 2) = true := by decide

/-- § 20-213(c): a controlled-location machine connected to water with no
internal waste container needs "at least 2 independently operated controls". -/
def flowControlsOk (controlledLocation connected hasWasteContainer : Bool) (controls : Nat) : Bool :=
  !(controlledLocation && connected && !hasWasteContainer) || 2 ≤ controls

/-- A vending machine, for §§ 20-214 to 20-216. -/
structure Vending where
  controlledLocation : Bool
  /-- dispenses only bottled or canned soft drinks, packaged ice, water, candy,
  cookies, crackers or similar prepackaged non-TCS snacks, ball gum, nuts,
  panned candies -/
  listedNonTcsOnly : Bool
  dispensesTcs : Bool
  deriving DecidableEq, Repr

/-- § 20-200 "Controlled location vending machine ... (1) Dispenses only
non-time/temperature controlled for safety (non-TCS) packaged food". So a
well-formed controlled-location or listed machine dispenses no TCS food. -/
def wellFormed (v : Vending) : Bool := !(v.controlledLocation || v.listedNonTcsOnly) || !v.dispensesTcs

/-- § 20-216: exempt from §§ 20-214(b) and 20-215. -/
def exempt20_216 (v : Vending) : Bool := v.controlledLocation || v.listedNonTcsOnly

/-- § 20-214(a): the health department's number is required on every machine
"other than those machines described in section 20-216 ... which do not dispense
any [TCS] foods". -/
def healthNumberRequired (v : Vending) : Bool := !(exempt20_216 v && !v.dispensesTcs)

/-- § 20-215(a): a food dealer's permit is needed unless exempt. -/
def permitRequired (v : Vending) : Bool := !exempt20_216 v

/-- § 20-214(a): lettering "at least one-fourth inch in height"; (b)(2), (3):
notice "within 30 calendar days". Sixteenths of an inch; days. -/
def letteringOk (sixteenths : Nat) : Bool := 4 ≤ sixteenths

def locationNoticeTimely (days : Nat) : Bool := days ≤ 30

/-- § 20-201(b): food from a commissary outside the city is barred if the
commissary refuses a needed inspection. -/
def outsideCommissaryBarred (inspectionNeeded refused : Bool) : Bool := inspectionNeeded && refused

/-- § 20-206(a): no one with a food-transmissible disease, "or who is a carrier
of organisms that cause such a disease", or with a boil, an infected wound or
an acute respiratory infection may work in a commissary or vending operation. -/
def mayWork (disease boilOrWound respiratory : Bool) (carrier : Bool := false) : Bool :=
  !disease && !carrier && !boilOrWound && !respiratory

/-- § 20-219(d): "a fine of not less than $50.00 nor more than $2,000.00", with
§ 1-6(a)'s daily count; "provided however, if such person is convicted of an
offense under this article which offense is also a violation of the penal laws
of the state, such person shall be subject to the penalties set out in the
penal laws of Texas for the offense" (`statePenalty`, as in `fineRange20_19`). -/
def fineRange20_219 (days : Nat) (statePenalty : Option (Cents × Cents) := none) : Cents × Cents :=
  statePenalty.getD (perDay (dollars 50) days, perDay (dollars 2_000) days)

/-- An unprotected toothpick is also an offense under Health and Safety Code
§ 438.017(b), and § 438.018, the penalty for that subchapter, sets $5 to $100. -/
example : fineRange20_219 1 (some (dollars 5, dollars 100)) = (dollars 5, dollars 100) ∧
    fineRange20_19 1 (some (dollars 5, dollars 100)) = (dollars 5, dollars 100) ∧
    fineRange20_219 1 = (dollars 50, dollars 2_000) := by decide

/-! ## 5. Article V: charitable food services -/

/-- § 20-251 "Food service event means each instance in which charitable food
services are provided to more than five individuals." -/
def foodServiceEvent (charitable : Bool) (served : Nat) : Bool := charitable && 5 < served

/-- § 20-252: unlawful to "sponsor or conduct a food service event on public or
private property without the advance written consent" of the owner or person in
control; § 20-254: not participating in the program is no violation. -/
def charitableUnlawful (charitable : Bool) (served : Nat) (writtenConsent : Bool) : Bool :=
  foodServiceEvent charitable served && !writtenConsent

/-! Article V states no penalty: § 1-6(a), up to $500 a day (`Common.generalFineCap`,
`Common.generalMaxFine`). -/

/-- § 20-254(2)b.: the charitable food service certification "shall be valid for a
period of five years"; recognition is renewable annually. Years. -/
def charitableCertValid (yearsSince : Nat) : Bool := yearsSince < 5

/-! ### Cross-references -/

/-- References to text that is not there: (citing place, cited, what is there). -/
def missingRefs : List (String × String × String) :=
  [ ("20-37(a) medallion inspection", "20-22", "repealed by Ord. No. 2025-743"),
    ("20-41(a) suspension ground", "20-53", "reserved"),
    ("20-190(2) shell eggs", "20-21.1(b)(3)", "no such section"),
    ("20-190(4) manager's course", "20-52, 20-53", "reserved"),
    ("20-36(a) exception to the permit requirement", "20-36(e)", "no such subsection") ]

/-! ## 6. Statements and proofs -/

/-- Every listed reference points to text that is not in the current chapter. -/
theorem references_to_missing_text : missingRefs.length = 5 ∧
    missingRefs.all (fun r => r.2.2 != "") = true := by decide

/-- The § 20-53 ground can never be met: § 20-53 has no provisions to violate. -/
theorem section_20_53_ground_vacuous (n h s t : Bool) (vs : List String) :
    suspensionGround n h vs s t = (n || s || t || h) := by
  simp [suspensionGround, provisionsOf20_53]

/-- Missing smoking signs alone are a ground; so is the supplier's suspension,
for a medallion. -/
example : suspensionGround false false [] true = true ∧
    suspensionGround false false [] false true = true ∧
    medallionSuspensionGround false true = true := by decide

/-- Division 3 sets out no fee. -/
theorem no_division_3_fee : division3Fees.sum = 0 := rfl

/-- A renewal received the first business day after expiration is late under
§ 20-40 but owes no investigative fee; the second business day, both. -/
theorem one_day_grace :
    renewalOnTime 1 false = false ∧ investigativeFeeDue false 1 = false ∧
    investigativeFeeDue false 2 = true := by decide

/-- A farmers market renewal on the expiration date is late; a food dealer's is not. -/
example : marketRenewalOnTime 0 = false ∧ renewalOnTime 0 false = true := by decide

/-- For every well-formed § 20-216 machine, the "which do not dispense any ... (TCS)
foods" qualifier is met: it excludes nothing. -/
theorem section_20_216_machines_all_non_tcs (v : Vending) (hw : wellFormed v = true)
    (he : exempt20_216 v = true) : healthNumberRequired v = false := by
  cases v with
  | mk c l t => cases c <;> cases l <;> cases t <;> simp_all [wellFormed, exempt20_216, healthNumberRequired]

/-- Serving six people without consent is unlawful, with up to $500 a day under
§ 1-6; serving five is not a food service event. -/
theorem charitable_penalty_general :
    charitableUnlawful true 6 false = true ∧ charitableUnlawful true 5 false = false ∧
    generalFineCap = dollars 500 := by decide

/-- Outside preparation and packaging, after the loading window (ten minutes and
thirty of recovery), an out-of-range temperature is unlawful. -/
theorem loading_window_bounded (f l t : Nat) (hf : safeTemp f = false) (ht : l + 30 < t) :
    vendingTempLawful f l t true = false := by
  simp only [vendingTempLawful, hf, inLoadingException, Bool.false_or, Bool.true_and,
    Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- Food at 60°F: lawful 25 minutes into an 8-minute loading, unlawful at 39. -/
example : vendingTempLawful 60 8 25 true = true ∧ vendingTempLawful 60 8 39 true = false ∧
    vendingTempLawful 60 12 5 true = false := by decide

/-- Food at 60°F during a necessary period of preparation or packaging is lawful. -/
example : vendingTempLawful 60 0 0 false true = true ∧ vendingTempLawful 60 0 0 false = false := by
  decide

/-- Sampling and vending temperatures agree except for shell eggs: an egg at
44°F is fine in sampling, out of range by the vending definition. -/
theorem egg_exception_only (f : Nat) : samplingTempOk false f = safeTemp f := rfl

example : samplingTempOk true 44 = true ∧ safeTemp 44 = false := by decide

/-- Day 10 after suspension the hearing is on time; day 11, late. -/
example : suspensionHearingTimely 10 = true ∧ suspensionHearingTimely 11 = false := by decide

/-- Three days of violations: a fine of $150 to $6,000. -/
example : fineRange20_19 3 = (dollars 150, dollars 6_000) := by decide

/-- Beginning construction before plan approval doubles the plan review fee. -/
example : planReviewFee (dollars 400) (dollars 25) true = dollars 825 ∧
    planReviewFee (dollars 400) (dollars 25) false = dollars 425 := by decide

/-- A risk category 1 establishment 18 months after inspection is not overdue;
another is. -/
example : inspectionOverdue true (date 2027 1 1) (date 2028 7 1) = false ∧
    inspectionOverdue false (date 2027 1 1) (date 2028 7 1) = true := by decide

/-- A 15-day festival needs two temporary permits; 14 days, one. -/
example : temporaryPermitOk 15 true = false ∧ temporaryPermitOk 14 true = true := by decide

/-- A restaurant serving its own kitchen's food on its patio needs no temporary permit. -/
example : temporaryPermitNeeded true true true = false := by decide

/-- Selling the business voids the permit. -/
example : permitValid true true = false := by decide

/-- A temporary application six days out owes the investigative fee. -/
example : temporaryLateFee 6 = true ∧ temporaryLateFee 7 = false := by decide

/-- A qualifying community event in a park owes no late fee either. -/
example : temporaryLateFee 3 (parkFeeWaived true true true) = false := by decide

/-- A home baker selling cookies at a church is exempt; selling custard pies (TCS), not. -/
example : homeSaleOk false false true = true ∧ homeSaleOk true false true = false := by decide

/-- A hearing 30 countable hours after tagging is late. -/
example : holdHearingTimely 24 = true ∧ holdHearingTimely 30 = false := by decide

/-- A two-and-a-half-hour food handler course is too long. -/
example : courseLengthOk 150 = false := by decide

/-- A certificate is valid for two calendar years: issued 1 March 2027, it is
still valid on 28 February 2029, the 730th day after, and not on 1 March. -/
example : certificateValid (date 2027 3 1) (date 2029 2 28) = true ∧
    certificateValid (date 2027 3 1) (date 2029 3 1) = false ∧
    outsideTrainingAccepted (date 2027 3 1) (date 2029 3 1) true = true ∧
    outsideTrainingAccepted (date 2027 3 1) (date 2029 3 2) true = false := by decide

/-- Selling bread made off the farm is unlawful at a certified farmers market. -/
example : marketUnlawful true true false = true := by decide

/-- Cold packs for seven hours are too long; a dog 15 feet away is too close
unless a service animal. -/
example : coldPacksOk 7 = false ∧ animalOk 15 false = false ∧ animalOk 15 true = true := by decide

/-- At exactly 20 feet an animal is still within 20 feet. Seven hours of cold
packs is no violation under a written approval that covers it. -/
example : animalOk 20 false = false ∧ animalOk 21 false = true ∧
    marketViolation (coldPacksOk 7) true = false ∧ marketViolation (coldPacksOk 7) false = true := by
  decide

/-- Samples left out five hours must be gone. -/
example : sampleDisposalOk 300 true = false := by decide

/-- Hot water at 170°F fails; 50 p.p.m. chlorine for a minute passes; iodine at 12 p.p.m. fails. -/
example : sanitizeOk (.hotWater 170 30) = false ∧ sanitizeOk (.chlorine 50 60) = true ∧
    sanitizeOk (.iodineTenths 120 60) = false := by decide

/-- 12-mesh screening is enough for a separated condenser, not for a food space. -/
example : meshOk false 12 = true ∧ meshOk true 12 = false := by decide

/-- A thermometer reading 44°F at an actual 41°F is within tolerance; 45°F is not. -/
example : thermometerOk 44 41 = true ∧ thermometerOk 45 41 = false := by decide

/-- An outdoor sandwich machine needs overhead protection; a soda can machine does not. -/
example : overheadNeeded true false = true ∧ overheadNeeded true true = false := by decide

/-- A full-service machine needs a permit and the health department's number; a
candy machine needs neither. -/
example : permitRequired ⟨false, false, true⟩ = true ∧ healthNumberRequired ⟨false, false, true⟩ = true ∧
    permitRequired ⟨false, true, false⟩ = false ∧ healthNumberRequired ⟨false, true, false⟩ = false := by
  decide

/-- A machine built in 1980 with an air gap may have no copper downstream. -/
example : copperBarred (date 1980 6 1) true = true ∧ copperBarred (date 1974 6 1) true = false := by
  decide

/-- An indirectly connected machine, whatever its date and with no air gap, may
have no copper in or after its check valves. -/
example : copperBarred (date 1974 6 1) false true = true := by decide

/-- A healthy carrier may not work. -/
example : mayWork false false false true = false ∧ mayWork false false false = true := by decide

/-- One control is not enough for a connected controlled-location machine without a waste container. -/
example : flowControlsOk true true false 1 = false ∧ flowControlsOk true true false 2 = true := by decide

/-- Lettering of 3/16 inch is too small. -/
example : letteringOk 3 = false ∧ letteringOk 4 = true := by decide

/-- A charitable certification from four years ago is valid; five, not. -/
example : charitableCertValid 4 = true ∧ charitableCertValid 5 = false := by decide

/-- Medallions: one per unit other than restricted-operations units, never
transferable. -/
example : medallionsNeeded 3 = 3 ∧ medallionsNeeded 3 2 = 1 ∧ medallionTransferable true = false := by
  decide

/-- A market appeal on day 11 is late. -/
example : marketAppealTimely 11 = false := by decide

/-- No extension where there is significant risk. -/
example : extensionAllowed true = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def repealedReferences : OpenQuestion where
  sections := [(.HS, "438.046")]
  question := "Houston Code §§ 20-37(a), 20-41(a), 20-190(2), (4): how are references to \
    §§ 20-22, 20-53, 20-21.1 and 20-52 read after those sections were repealed or never \
    enacted — as references to the matching TFER rules adopted by § 20-17, or as empty?"
  assumed := "Read literally as empty (`section_20_53_ground_vacuous`); § 20-17's \
    adoption of TFER would likely supply the content."

theorem repealedReferences_settled : Settled repealedReferences := sorry

def restrictedMedallion : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 20-37(a), (b): must a restricted operations mobile food unit \
    have a medallion? (a) excepts it from the duty to obtain one; (b) forbids operating 'any \
    mobile food unit' without one."
  assumed := "No: the exception in (a) is given effect (`medallionsNeeded`)."

theorem restrictedMedallion_settled : Settled restrictedMedallion := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch20FoodAndDrugs
