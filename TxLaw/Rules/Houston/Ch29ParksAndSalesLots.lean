import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 29, Articles III–VII: parks, subdivisions, sales lots

Written from the printed code (Supplement No. 92; Chapter 29 as amended through
Ord. No. 2021-1037). Articles I–II are in `Ch29ManufacturedHomes.lean`.

Written out:

* Article III, the manufactured home park: the development permit (§§ 29-71,
  29-72, 29-73, 29-75), the annual license and its fees, transfer, revocation and
  the 30-day notice to vacate (§§ 29-76 to 29-82), inspection hours (§ 29-84),
  residents' duty to allow repairs (§ 29-86), and the standards: two acres and
  ten stands (§ 29-87), nonresidential uses (§ 29-88), density (§ 29-90),
  recreation area (§ 29-91), setbacks (§ 29-92), streets (§ 29-93), walks
  (§ 29-94), sites (§ 29-95), water (§§ 29-96 to 29-100), sewer (§§ 29-101 to
  29-105), solid waste (§§ 29-106, 29-121), gas (§§ 29-111 to 29-114),
  telephone (§ 29-115), emergency sanitary facilities and their table
  (§ 29-116), service buildings (§ 29-117), where homes and vehicles may stand
  (§ 29-118), the register (§ 29-119), residents (§ 29-120), pests (§ 29-122),
  LP-gas (§ 29-123), fire protection (§ 29-124), license appeals (§ 29-126),
  and older parks (§ 29-127);
* Article IV, subdivisions: four acres and twenty lots (§ 29-135), no informal
  subdivision (§ 29-136);
* Article V, sales lots (§§ 29-145 to 29-152).

Findings, each stated as a theorem:

* **Broken cross-references.** § 29-80 sends license appeals to a procedure
  "hereinafter provided in this division", but Division 3 has none; it is
  § 29-126 in Division 7 (`appeal_procedure_not_in_division_3`); § 29-82(c)
  names § 29-126 for revocations, and § 29-126 covers denials too, so the
  procedure is found. § 29-93(d)(1) excepts "as provided in paragraph (c)",
  which defines internal (private) streets and states no width; the narrower
  public widths are in (d)(2) (`row_exception_is_in_d2`). (Read as excepting
  private internal streets from dedication, the reference is not broken, but
  then (d)(1) gives (d)(2) no room.) § 29-119(e) points to "any official of the
  city listed in subsection (c) above"; the officials are listed in (d)
  (`register_officials_in_d`), and § 29-85 separately lets the § 29-83 officials
  inspect the register. § 29-78(a) asks for "the information required in
  section 29-73(3)a through j"; the list is in 29-73(a)(3) and runs to k, so
  site drainage is left out (`license_plans_omit_drainage`), though the building
  official may still ask for it as "any other information".
* **The emergency sanitary table meets and is monotone.** § 29-116(b)'s rows
  cover 1 to 100 spaces without gap or overlap (`table_rows_partition`), and no
  fixture count falls as spaces rise (`table_monotone`). Above 100 spaces every
  other fixture is added "per each additional" so many spaces, but the
  fountain "for each 50 spaces", without "additional": counted on all spaces,
  a 101-space park needs five fountains, counted on the spaces over 100 only
  three (`fountains_readings_differ`); neither reading falls below the table
  (`fountains_additional_reading`, `fountains_total_reading_no_drop`).
* **The fire hose arithmetic adds up.** § 29-99(e): 500 feet is 200 plus 300, and
  hydrants 600 feet apart leave no point on the street more than 300 feet from
  one (`hose_arithmetic`, `hydrant_reach`).
* **The recreation floor matters only under an exemption.** § 29-91's
  5,000-square-foot floor is below eight percent of the two-acre minimum of
  § 29-87 (`recreation_floor_below_eight_percent`), so it binds only an
  exempted park of fewer than 50 lots.
* **§ 29-127(b)'s three tiers of work on an older park meet**, at 25 and 50
  percent, with no gap (`tiers_partition`).
* **District names differ.** § 29-15 bars homes from "Districts of Limitations
  One and Two" of the Fire Code; § 29-87(3) bars parks from "city Fire Zones One
  and Two". Read as the same districts (`CaseLaw.fireZonesSameAsDistricts`).
* **§ 29-70 does not empty RV parks.** Applying "all requirements of this
  article for manufactured homes" to recreational vehicles would carry
  § 29-118(a)'s ban on manufactured homes in RV parks to RVs, but § 29-118(a)
  says "This restriction does not apply to a recreational vehicle"
  (`rv_allowed_in_rv_park`).

Not modelled: what is "adequate", "safe", "suitable" or "reasonable" (Bool
inputs where a rule turns on them); the Construction, Plumbing and Fire Codes
the chapter adopts (§§ 29-74, 29-107, 29-109, 29-110, 29-125); the fee amounts,
which are in the city fee schedule (§ 29-160); the § 29-165 appeal, which
follows § 29-125. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch29ParksAndSalesLots

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state authority for enforcing a municipal ordinance, and the
Occupations Code chapter that replaced Article 5221f (manufactured housing
retailers, § 29-152). -/
def cites : List (Code × String) := [(.LG, "54.001"), (.OC, "1201.003")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["29-70", "29-71", "29-72", "29-73", "29-75", "29-76", "29-77", "29-78", "29-79",
   "29-80", "29-81", "29-82", "29-84", "29-86", "29-87", "29-88", "29-90", "29-91",
   "29-92", "29-93", "29-94", "29-95", "29-96", "29-97", "29-98", "29-99", "29-100",
   "29-101", "29-102", "29-103", "29-104", "29-105", "29-106", "29-111", "29-112",
   "29-113", "29-114", "29-115", "29-116", "29-117", "29-118", "29-119", "29-120",
   "29-121", "29-122", "29-123", "29-124", "29-126", "29-127", "29-135", "29-136",
   "29-145", "29-146", "29-147", "29-148", "29-149", "29-150", "29-151", "29-152"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## Development permit and license: §§ 29-70 to 29-82 -/

/-- What may stand in a park. § 29-70: "all requirements of this article for
manufactured homes are also applicable to recreational vehicles, and all
requirements for manufactured home parks are also applicable to recreational
vehicle parks", "Except as otherwise specifically provided". -/
inductive Occupant where
  | manufacturedHome | recreationalVehicle
  deriving DecidableEq, Repr

/-- § 29-75: a park is permitted either as a "Recreational Vehicle Park" or a "Manufactured Home Park". -/
inductive ParkType where
  | manufacturedHomePark | rvPark
  deriving DecidableEq, Repr

/-- § 29-118(a): "No manufactured home shall be located in any recreational
vehicle park. This restriction does not apply to a recreational vehicle." -/
def allowedInParkType (o : Occupant) (p : ParkType) : Bool :=
  match o, p with
  | .manufacturedHome, .rvPark => false
  | _, _ => true

/-- § 29-70 would carry the ban to RVs but for § 29-118(a)'s own exception. -/
theorem rv_allowed_in_rv_park : allowedInParkType .recreationalVehicle .rvPark = true := rfl

/-- § 29-71: no one may "construct, alter or extend any manufactured home park
... without first having obtained a permit". §§ 29-72, 29-75: parks go to the
planning commission, and "proposed manufactured home parks shall not be acted
upon by the building official until approval of the city planning commission is
first had and obtained". -/
def developmentLawful (works permit : Bool) : Bool := !works || permit

/-- § 29-75: the building official acts only after "approval of the city planning commission is first had and obtained". -/
def officialMayAct (planningApproved : Bool) : Bool := planningApproved

/-- § 29-75: the permit is marked "Recreational Vehicle Park" or "Manufactured
Home Park". -/
def permitMarking : ParkType → String
  | .rvPark => "Recreational Vehicle Park"
  | .manufacturedHomePark => "Manufactured Home Park"

/-- § 29-73(a)(3)c.: each lot's designated uses. "A lot may be designed for
more than one of the above uses, but the plans must indicate each use". -/
inductive LotUse where
  /-- 1. recreational vehicles (connected to the park's utilities) -/
  | rvConnected
  /-- 2. dependent recreational vehicles -/
  | dependentRV
  /-- 3. self-contained recreational vehicles not connected -/
  | selfContainedUnconnected
  /-- 4. manufactured homes, "specifically not including recreational vehicles" -/
  | manufacturedHome
  deriving DecidableEq, Repr

/-- § 29-73(a)(3): the items a.–k. the plans must show. -/
def planItems29_73 : List Char := ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k']

/-- § 29-78(a): a license application includes "the information required in
section 29-73(3)a through j". -/
def planItems29_78 : List Char := planItems29_73.take 10

/-- **Finding.** § 29-78 leaves out item k., "Site drainage and storm water"
(the building official may still require it as "any other information"). -/
theorem license_plans_omit_drainage :
    planItems29_78.length = 10 ∧ 'k' ∉ planItems29_78 ∧ 'k' ∈ planItems29_73 := by decide

/-- § 29-76: a license "issued annually (calendar-year basis)". A license
issued for a year is valid only in that year. -/
def licenseValidIn (licenseYear year : Nat) : Bool := licenseYear == year

/-- § 29-78(a): fees with an original application: "an original application fee
plus the annual calendar year license fee and the annual fees for each
manufactured home lot ... The annual license and fees shall not be prorated."
`f` is (original, annual, per lot), from the city fee schedule (§ 29-160). -/
def originalFees (f : Cents × Cents × Cents) (lots : Nat) : Cents := f.1 + f.2.1 + f.2.2 * lots

/-- § 29-78(b): renewal pays the license and the per-lot fees, not the original fee. -/
def renewalFees (f : Cents × Cents × Cents) (lots : Nat) : Cents := f.2.1 + f.2.2 * lots

/-- § 29-78(a): "The annual license and fees shall not be prorated."
`originalFees` takes no date, so it charges the whole annual fees whenever in the
year the application is made. This theorem says only that an original
application costs a renewal's fees plus the original fee; that a license is good
for its calendar year only is `licenseValidIn` (§ 29-76). -/
theorem no_proration (f : Cents × Cents × Cents) (lots : Nat) :
    originalFees f lots = renewalFees f lots + f.1 := by
  simp only [originalFees, renewalFees]; rw [Nat.add_assoc, Nat.add_comm]

/-- § 29-77: notice "within 24 hours after having sold, transferred ... any
interest in, or control of" the park; the transferee may operate "for a period
of 30 days" without applying for a license; on termination occupants get "a
thirty-day notice to remove their manufactured homes". Hours and days elapsed. -/
def transferNoticeTimely (hoursAfterTransfer : Nat) : Bool := hoursAfterTransfer ≤ 24

/-- § 29-77: "Such transferee shall be entitled to operate the manufactured
home park for a period of 30 days, but if he shall not have within said period
of time made application for a manufactured home park license, then his right
to operate such park shall terminate upon the expiration of the thirty-day
period." An application made after the 30 days does not revive the right. -/
def transfereeMayOperate (daysSinceTransfer : Nat) (appliedWithin30Days : Bool) : Bool :=
  appliedWithin30Days || daysSinceTransfer ≤ 30

/-- § 29-79: no license "unless application has been made ..., all applicable
fees have been paid, and the park is found to meet all requirements ... except
to the extent modifications have been granted pursuant to section 29-127." -/
def licenseMayIssue (applied feesPaid meetsOrModified : Bool) : Bool :=
  applied && feesPaid && meetsOrModified

/-- Where a procedure for an appeal of a license denial lives. -/
inductive Division where
  | div3License | div7Appeals
  deriving DecidableEq, Repr

/-- § 29-80 (in Division 3) says the appeal is "as hereinafter provided in this
division"; the only license-appeal procedure, § 29-126, is in Division 7.
§ 29-82(c) points to § 29-126 directly, and § 29-126 covers "license denial",
so the reference is read as § 29-126. -/
def appealProcedureDivision : Division := .div7Appeals

theorem appeal_procedure_not_in_division_3 : appealProcedureDivision ≠ .div3License := by decide

/-- § 29-81: the notice of violations gives "a reasonable period of time
specified in the notice"; the license is subject to revocation only after it
runs uncorrected. -/
def subjectToRevocationFor81 (noticeGiven : Bool) (daysElapsed specified : Nat) (corrected : Bool) :
    Bool :=
  noticeGiven && specified < daysElapsed && !corrected

/-- § 29-82(a): grounds: the licensee "interferes with lawful inspection" or
"there are uncorrected, repeated or serious violations". -/
def licenseRevocationGround (interferes uncorrected repeated serious : Bool) : Bool :=
  interferes || uncorrected || repeated || serious

/-- § 29-82(b): notice "mailed at least ten days prior to the date of the
hearing" (§ 1-2: the mailing day not counted, the hearing day counted); the
examiner may not be one "who participated in the active conduct of the
investigation". -/
def revocationHearingOk (mailedDay hearingDay : Nat) (examinerInvestigated : Bool) : Bool :=
  daysBefore 10 ⟨mailedDay⟩ ⟨hearingDay⟩ && !examinerInvestigated

/-- § 29-82(d): after expiry or revocation the city gives occupants notice "to
vacate the premises within a period of 30 days"; failing is a misdemeanor. -/
def occupantInViolation (daysSinceNotice : Nat) (stillThere : Bool) : Bool :=
  stillThere && 30 < daysSinceNotice

/-- § 29-126: the appeal "must be received ... by the city secretary within ten
calendar days from the date of the license denial or revocation." -/
def licenseAppealTimely (decisionDay receivedDay : Nat) : Bool :=
  decisionDay ≤ receivedDay && withinDaysStrict ⟨decisionDay⟩ ⟨receivedDay⟩ 10

/-! ## Inspection and residents: §§ 29-84, 29-86 -/

/-- § 29-84: "Upon presentation of proper identification to the licensee,
responsible agent or other persons in charge of any manufactured home park, and
to the affected occupants", entry "between the hours of 8:00 a.m. and 5:00 p.m.,
Mondays through Saturdays", or "in case of emergency where extreme hazards are
known to exist" (which may involve imminent injury, loss of life or severe
property damage)
"at any time upon presentation of proper identification". `identified`: that
presentation has been made. Weekday `0` is Monday; hour of day 0–23; minute 0–59.
**A choice:** "between" includes both ends. -/
-- unlike Common.inWindow on hm, takes hour and minute apart (minute 0–59 assumed, not checked).
def entryAllowed (weekday hour minute : Nat) (emergency identified : Bool) : Bool :=
  identified &&
  (emergency || (weekday < 6 && 8 ≤ hour && (hour < 17 || (hour = 17 && minute = 0))))

example : entryAllowed 5 16 59 false true = true ∧ entryAllowed 6 10 0 false true = false ∧
    entryAllowed 6 10 0 true true = true := by decide
/-- No identification, no entry, in hours or in an emergency. -/
example : entryAllowed 0 10 0 false false = false ∧ entryAllowed 0 10 0 true false = false := by
  decide

/-- § 29-86: "the failure or refusal of such occupant to permit such access
shall constitute a misdemeanor", for access "at reasonable times" (a Bool
input) to make required repairs. -/
def residentRefusalOffense (reasonableTime repairsRequired refused : Bool) : Bool :=
  reasonableTime && repairsRequired && refused

/-! ## Park standards: §§ 29-87 to 29-95 -/

/-- Square feet in an acre. -/
def acre : Nat := squareFeetPerAcre

/-- § 29-87: a park may be located if "(1) The site is a contiguous development
of land comprised of a minimum of two acres and not less than ten manufactured
home stands; (2) No ... deed restrictions ... prohibit ...; (3) The site is
located outside city Fire Zones One and Two; (4)" soil, water, drainage and
topography are not hazards; "(5)" no objectionable smoke, dust, noise or odors;
"(6)" no chapter 19 violation. (4)–(5) are Bool inputs. -/
structure ParkSite where
  areaSqFt : Nat
  stands : Nat
  contiguous : Bool
  deedBars : Bool
  inFireZone : Bool
  siteHazard : Bool
  adverseInfluences : Bool
  ch19Violation : Bool

/-- § 29-87(1)–(6): a park may be located on the site. -/
def parkSiteOk (p : ParkSite) : Bool :=
  p.contiguous && 2 * acre ≤ p.areaSqFt && 10 ≤ p.stands && !p.deedBars && !p.inFireZone &&
  !p.siteHazard && !p.adverseInfluences && !p.ch19Violation

/-- § 29-88: no nonresidential use "except such uses that are required for the
direct servicing and wellbeing of park residents and for the management and
maintenance of the park", but an owner may sell a home "located on the
manufactured home stand and connected to the permanent utilities". -/
def nonresidentialUseOk (servesResidentsOrManagement ownerSellingConnectedHome : Bool) : Bool :=
  servesResidentsOrManagement || ownerSellingConnectedHome

/-- § 29-90(b): no home "closer than ten feet from any other manufactured home or
building or temporary structure"; (c): stands not "in excess of 1 / 3 of the
respective site area", home and accessory structures not over "2 / 3 of the
respective lot area". Square feet. -/
def densityOk (nearestFt standSqFt occupiedSqFt lotSqFt : Nat) : Bool :=
  10 ≤ nearestFt && 3 * standSqFt ≤ lotSqFt && 3 * occupiedSqFt ≤ 2 * lotSqFt

example : densityOk 10 1_000 2_000 3_000 = true ∧ densityOk 10 1_001 2_000 3_000 = false := by
  decide

/-- § 29-91: "Not less than eight percent of the gross site area shall be
devoted to recreational facilities"; decentralized locations "at least 2 / 3 of
an acre" each; an exemption may cut this to "an absolute minimum of 100 square
feet per lot ..., provided that no recreation area shall contain less than 5,000
square feet." Square feet required. -/
def recreationRequired (grossSqFt lots : Nat) (exempt : Bool) : Nat :=
  if exempt then max (100 * lots) 5_000 else (8 * grossSqFt + 99) / 100

/-- § 29-91: a decentralized recreation location is "at least 2 / 3 of an acre". -/
def decentralizedLocationOk (sqFt : Nat) : Bool := 3 * sqFt ≥ 2 * acre

/-- Eight percent of two acres: 6,970 square feet, rounded up. -/
example : recreationRequired (2 * acre) 10 false = 6_970 := by decide
/-- Exempted, a 10-lot park needs 5,000; the floor binds below 50 lots. -/
example : recreationRequired (2 * acre) 10 true = 5_000 ∧ recreationRequired (2 * acre) 60 true = 6_000 := by
  decide

/-- The 5,000 floor is below eight percent of any park § 29-87 allows, so
without an exemption it never binds. -/
theorem recreation_floor_below_eight_percent (area lots : Nat) (h : 2 * acre ≤ area) :
    5_000 < recreationRequired area lots false := by
  simp only [recreationRequired, acre, squareFeetPerAcre] at *; simp; omega

/-- § 29-92(a): homes "at least 25 feet from any park property boundary line
abutting upon a public street or highway and at least five feet from other park
property boundary lines"; (b): "ten feet between the manufactured home stand and
the abutting manufactured home park street". -/
def parkSetbacksOk (publicLine otherLine parkStreet : Nat) : Bool :=
  25 ≤ publicLine && 5 ≤ otherLine && 10 ≤ parkStreet

/-- § 29-93(b): "No parking shall be permitted on any access street ... for 100
feet from its intersection with an adjacent public street." -/
def parkingAllowedOnAccess (feetFromIntersection : Nat) : Bool := 100 < feetFromIntersection

/-- The paragraphs of § 29-93. -/
inductive Para where
  | a | b | c | d1 | d2 | e
  deriving DecidableEq, Repr

/-- § 29-93(d)(2): an interior street with storm sewers that is a cul-de-sac "of
800 feet or less", a loop with "internal block length of less than 1,000 feet",
or a street "which is not an access or collector street" and serves only its own
frontage lots, has a right-of-way of "a minimum of 50
feet where the widths of the manufactured home lots ... are 40 feet or more ...
and ... 55 feet where ... less than 40 feet". -/
inductive InteriorShape where
  | culDeSac (lengthFt : Nat)
  | loop (blockFt : Nat)
  | servesOwnLotsOnly (accessOrCollector : Bool)
  deriving DecidableEq, Repr

/-- § 29-93(d)(2): the street "Includes in its design storm sewers" and has one of the three shapes. -/
def qualifiesD2 (stormSewers : Bool) (s : InteriorShape) : Bool :=
  stormSewers &&
  match s with
  | .culDeSac l => l ≤ 800
  | .loop b => b < 1_000
  | .servesOwnLotsOnly accessOrCollector => !accessOrCollector

/-- § 29-93(d)(1): local street right-of-way "at least 60 feet except as
provided in paragraph (c)"; the narrower widths are those of (d)(2). Feet. -/
def publicRowMin (interior : Option (Bool × InteriorShape)) (lotWidthFt : Nat) : Nat :=
  match interior with
  | some (sewers, shape) =>
    if qualifiesD2 sewers shape then (if 40 ≤ lotWidthFt then 50 else 55) else 60
  | none => 60

/-- The paragraph that actually holds the exception to (d)(1). -/
def exceptionTo_d1 : Para := .d2

/-- An access or collector street does not get the narrow width by serving only
its own lots. -/
example : publicRowMin (some (true, .servesOwnLotsOnly true)) 40 = 60 ∧
    publicRowMin (some (true, .servesOwnLotsOnly false)) 40 = 50 := by decide

/-- **Finding.** (d)(1) names paragraph (c), which defines internal (private)
streets and states no width; the narrower public widths are in (d)(2). Read
literally, (c) would only take private internal streets out of a dedication
rule they were never under ((d) is "Public street design"), and (d)(2) would
contradict (d)(1); read as (d)(2), the two fit. -/
theorem row_exception_is_in_d2 :
    exceptionTo_d1 ≠ .c ∧ publicRowMin (some (true, .culDeSac 800)) 40 = 50 ∧
    publicRowMin (some (true, .culDeSac 801)) 40 = 60 := by decide

/-- § 29-93(d)(3)–(4), (e)(2)–(6), (f), (h), (i): the numbers for streets.
Public: reverse-curve radius ≥ 300 ft, tangent ≥ 50, intersection angle ≥ 80°,
lined up or offset ≥ 125, cul-de-sac radius 50 (60 next to other than
single-family). Private: reverse-curve radius ≥ 65; "Reverse curves should be
separated by a tangent of not less than 25 feet"; intersections of private
streets "must line up centerline to centerline or be offset a minimum 65 feet";
width ≥ 28, and "If parallel parking is proposed ..., additional width shall be
required"; dead end ≤ 300 ft ending in a cul-de-sac of ≥ 50 ft paving radius "or
a T- or L-type turnaround"; grades "should not be more than eight percent. Short
runs with a maximum grade of 12 percent may be permitted, provided traffic safety
is assured"; lighting 0.1 footcandle; clearance 14 ft. (e)(6), meeting other
streets, is `privateJunctionOk`.

**A choice:** the "should" of the tangent and of the eight percent is read as a
limit (`CaseLaw.privateStreetShould`). -/
structure PrivateStreet where
  reverseCurveRadiusFt : Nat
  tangentFt : Nat
  /-- centerline offset at an intersection of private streets; `0` when they line up -/
  offsetFt : Nat
  widthFt : Nat
  /-- a dead end's length to the turnaround's center, the cul-de-sac's paving
  radius, and whether it ends instead in an approved T- or L-type turnaround -/
  deadEnd : Option (Nat × Nat × Bool)
  gradeTenthsPct : Nat
  shortRun : Bool
  clearanceFt : Nat
  trafficSafetyAssured : Bool
  parallelParking : Bool
  /-- the added width accommodates the parallel parking -/
  parkingAccommodated : Bool

/-- § 29-93(e)(2)–(5), (f), (i): a private street meets the numbers. -/
def privateStreetOk (s : PrivateStreet) : Bool :=
  65 ≤ s.reverseCurveRadiusFt && 25 ≤ s.tangentFt && (s.offsetFt = 0 || 65 ≤ s.offsetFt) &&
  28 ≤ s.widthFt && (!s.parallelParking || s.parkingAccommodated) &&
  (match s.deadEnd with
   | some (len, r, tOrL) => len ≤ 300 && (tOrL || 50 ≤ r)
   | none => true) &&
  s.gradeTenthsPct ≤ (if s.shortRun && s.trafficSafetyAssured then 120 else 80) &&
  14 ≤ s.clearanceFt

example : privateStreetOk
    ⟨65, 25, 65, 28, some (300, 50, false), 80, false, 14, true, false, false⟩ = true := by decide
/-- (e)(4): a T- or L-type turnaround needs no 50-foot radius. -/
example : privateStreetOk
    ⟨65, 25, 65, 28, some (300, 0, true), 80, false, 14, true, false, false⟩ = true := by decide
example : privateStreetOk ⟨65, 25, 65, 27, none, 80, false, 14, true, false, false⟩ = false := by
  decide
/-- (e)(2): streets that line up need no offset. -/
example : privateStreetOk ⟨65, 25, 0, 28, none, 80, false, 14, true, false, false⟩ = true := by
  decide
/-- (f): a 12 percent short run needs traffic safety assured. -/
example : privateStreetOk ⟨65, 25, 65, 28, none, 120, true, 14, true, false, false⟩ = true ∧
    privateStreetOk ⟨65, 25, 65, 28, none, 120, true, 14, false, false, false⟩ = false := by decide
/-- (e)(3): 28 feet is not enough once parallel parking is added. -/
example : privateStreetOk ⟨65, 25, 65, 28, none, 80, false, 14, true, true, false⟩ = false := by
  decide

/-- § 29-93(e)(6): where a private street meets other streets. -/
structure PrivateJunction where
  /-- a "direct (straight line)" projection of a public street -/
  directProjection : Bool
  /-- it intersects "a public street paved with dual roadways and esplanade" -/
  esplanadeStreet : Bool
  /-- there, at an esplanade opening or offset as far as Houston Public Works determines -/
  esplanadeSited : Bool
  /-- two separate roadways at the public street intersection: each one's width and
  the curb section between, in feet -/
  split : Option (Nat × Nat × Nat)
  /-- "a direct connection (straight line) between two public streets" -/
  connectsTwoPublicStreets : Bool
  /-- centerline to centerline from the nearest public street intersection, feet -/
  fromPublicIntersectionFt : Nat
  /-- the acute angle of the intersection, degrees; `90` is a right angle -/
  angleDeg : Nat
  commissionVariance : Bool
  cornerRadiusFt : Nat

/-- § 29-93(e)(6): meeting "a public street paved with dual roadways and
esplanade", a private street is "located at an esplanade opening or offset a
sufficient distance as determined by the Houston Public Works"; no projection of
a public street except (a) at an esplanade street or (b) as two 20-foot roadways
not connecting two public streets; else "offset a minimum distance of 125 feet
... from any public street intersection"; right angles with a "20-foot radius",
unless the planning commission grants a variance, an acute corner then having "a
25 foot radius".

**A choice:** "a 20-foot radius" and "a 25 foot radius" are read as minimums, so
a wider corner passes (`CaseLaw.privateCornerRadius`). -/
def privateJunctionOk (j : PrivateJunction) : Bool :=
  (!j.esplanadeStreet || j.esplanadeSited) &&
  (if j.directProjection then
     j.esplanadeStreet ||
     (match j.split with
      | some (one, other, curb) =>
        20 ≤ one && 20 ≤ other && 20 ≤ curb && !j.connectsTwoPublicStreets
      | none => false)
   else 125 ≤ j.fromPublicIntersectionFt) &&
  ((j.angleDeg = 90 && 20 ≤ j.cornerRadiusFt) ||
   (j.angleDeg < 90 && j.commissionVariance && 25 ≤ j.cornerRadiusFt))

/-- 70 feet from a public intersection is too near; 125 is enough. -/
example : privateJunctionOk ⟨false, false, false, none, false, 70, 90, false, 20⟩ = false ∧
    privateJunctionOk ⟨false, false, false, none, false, 125, 90, false, 20⟩ = true := by decide
/-- A projection needs one of the two exceptions. -/
example : privateJunctionOk ⟨true, false, false, none, false, 0, 90, false, 20⟩ = false ∧
    privateJunctionOk ⟨true, false, false, some (20, 20, 20), false, 0, 90, false, 20⟩ = true := by
  decide
/-- An acute angle needs a variance. -/
example : privateJunctionOk ⟨false, false, false, none, false, 125, 85, true, 25⟩ = true ∧
    privateJunctionOk ⟨false, false, false, none, false, 125, 85, false, 25⟩ = false := by decide

/-- § 29-93(d)(4): the cul-de-sac right-of-way radius. -/
def culDeSacRadius (otherThanSingleFamilyNext : Bool) : Nat :=
  if otherThanSingleFamilyNext then 60 else 50

/-- § 29-94(b)–(c): common walks "a minimum width of three and one-half feet";
individual walks "a minimum width of two feet". Inches. -/
def walkOk (common : Bool) (widthIn : Nat) : Bool := (if common then 42 else 24) ≤ widthIn

/-- § 29-95(c)–(d): driveways where provided "minimum width shall be nine feet";
"two parking spaces for each manufactured home park site". (f): accessory
structures "shall not be used as complete independent living units" and (4)
their circuits "independent of the circuit supplying the manufactured home". -/
def siteOk (driveway : Option Nat) (parkingSpaces : Nat) (accessoryLivingUnit sharedCircuit : Bool) :
    Bool :=
  (match driveway with
   | some w => 9 ≤ w
   | none => true) && 2 ≤ parkingSpaces && !accessoryLivingUnit && !sharedCircuit

/-! ## Water and sewer: §§ 29-96 to 29-105 -/

/-- § 29-96: where a satisfactory public supply "is available at the site or
within 300 feet of the boundary of the site, connection shall be made thereto
and its supply used exclusively". -/
def mustUsePublicWater (satisfactory : Bool) (feetFromBoundary : Nat) : Bool :=
  satisfactory && feetFromBoundary ≤ 300

/-- § 29-97(a): gallons a day per lot: "150 ... for manufactured homes ...; 100 ...
for recreational vehicles connected to the park's utilities; and 75 ... for
dependent recreational vehicles"; a lot for several uses is "based on the type
of vehicle requiring the greatest amount". Self-contained vehicles not connected
draw nothing from the park's lines. -/
def gallonsFor : LotUse → Nat
  | .manufacturedHome => 150
  | .rvConnected => 100
  | .dependentRV => 75
  | .selfContainedUnconnected => 0

/-- § 29-97(a): a lot designed for several uses needs "the greatest amount of water specified". -/
def lotGallons (uses : List LotUse) : Nat := uses.foldl (fun m u => max m (gallonsFor u)) 0

/-- § 29-97(a): the gallons a day the park's supply must be capable of. -/
def supplyGallons (lots : List (List LotUse)) : Nat := (lots.map lotGallons).foldl (· + ·) 0

example : lotGallons [.dependentRV, .rvConnected] = 100 := by decide
example : supplyGallons [[.manufacturedHome], [.rvConnected, .dependentRV], [.dependentRV]] = 325 := by
  decide

/-- § 29-98: reservoirs "covered, watertight and constructed of impervious
material"; overflows and vents "effectively screened"; manholes with
"overlapping covers"; overflow pipes discharge "through an acceptable air gap". -/
def reservoirOk (covered watertight impervious screened overlapping airGap : Bool) : Bool :=
  covered && watertight && impervious && screened && overlapping && airGap

/-- § 29-99(c): "a pressure of not less than 20 pounds and not more than 80
pounds per square inch ... at each manufactured home stand". -/
def pressureOk (psi : Nat) : Bool := 20 ≤ psi && psi ≤ 80

/-- § 29-99(c): the example demand loads: "50 manufactured homes with a demand
load of 100 gpm, 100 manufactured homes with 180 gpm, and 300 manufactured
homes with 370 gpm"; fire flow "at least 250 gallons of water per minute". -/
def demandTable : List (Nat × Nat) := [(50, 100), (100, 180), (300, 370)]

/-- Demand rises with homes, and the rate per home falls. -/
theorem demand_monotone_per_home_falls :
    demandTable.map Prod.snd = [100, 180, 370] ∧
    100 * 100 > 180 * 50 ∧ 180 * 300 > 370 * 100 := by decide

/-- § 29-99(e): "500 feet includes the 200 feet of hose from the fire-fighting
apparatus to the building ... and 300 feet of hose from the fire hydrant to the
apparatus ... Therefore, the distance between fire hydrants ... shall not exceed
600 feet". -/
def hoseFromApparatus : Nat := 200
/-- § 29-99(e): "300 feet of hose from the fire hydrant to the apparatus". -/
def hoseFromHydrant : Nat := 300
/-- § 29-99(e): "the distance between fire hydrants ... shall not exceed 600 feet". -/
def hydrantSpacing : Nat := 600

theorem hose_arithmetic :
    hoseFromApparatus + hoseFromHydrant = 500 ∧ 2 * hoseFromHydrant = hydrantSpacing := by decide

/-- With hydrants at `0` and `hydrantSpacing`, every point between is within
300 feet of one. -/
theorem hydrant_reach (x : Nat) (h : x ≤ hydrantSpacing) :
    x ≤ hoseFromHydrant ∨ hydrantSpacing - x ≤ hoseFromHydrant := by
  simp only [hydrantSpacing, hoseFromHydrant] at *; omega

/-- § 29-99(f): "Water mains, if installed parallel to sewer lines, shall be
separated by ten feet horizontally from any sanitary sewer, storm sewer or sewer
manhole, unless alternate methods of installation are approved." `parallel`: the
main runs parallel to sewer lines; a crossing is outside the rule. -/
def mainSeparationOk (parallel : Bool) (feet : Nat) (alternateApproved : Bool) : Bool :=
  !parallel || alternateApproved || 10 ≤ feet

example : mainSeparationOk false 1 false = true ∧ mainSeparationOk true 9 false = false ∧
    mainSeparationOk true 10 false = true := by decide

/-- § 29-100: riser "approximately 30 feet from the front" of the stand; "at
least four inches above ground"; diameter "at least 3/4 inch" (in sixteenths:
12); capped when vacant; (d) "A shutoff valve located at a sufficient depth to
prevent freezing or otherwise protected from freezing shall be provided"; no
underground stop and waste valves. -/
def waterRiserOk (aboveGroundIn diameterSixteenths : Nat)
    (cappedIfVacant stopAndWaste shutoffValve shutoffFreezeProtected : Bool) : Bool :=
  4 ≤ aboveGroundIn && 12 ≤ diameterSixteenths && cappedIfVacant && !stopAndWaste &&
  shutoffValve && shutoffFreezeProtected

example : waterRiserOk 4 12 true false true true = true ∧
    waterRiserOk 4 12 true false false false = false ∧
    waterRiserOk 4 12 true false true false = false := by decide

/-- § 29-101: "Wherever feasible, connections shall be made to a public system";
§ 29-105: where not connected, facilities "approved by the city prior to
construction". Feasibility is a Bool input. -/
def sewageOk (feasible publicConnected approvedBeforeConstruction : Bool) : Bool :=
  (!feasible || publicConnected) && (publicConnected || approvedBeforeConstruction)

/-- § 29-102: sewers at "a velocity of two feet per second when flowing full",
designed for "a minimum flow of 150 gallons per day per manufactured home site". -/
def sewerOk (fpsTenths gpdPerSite : Nat) : Bool := 20 ≤ fpsTenths && 150 ≤ gpdPerSite

/-- § 29-103: a sanitary station "in the ratio of one for every 50 lots which are
designed for use of recreational vehicles", and at least one in each park taking
self-contained vehicles. **A choice:** a partial 50 counts as one more. -/
def sanitaryStations (rvLots : Nat) (selfContainedAllowed : Bool) : Nat :=
  if selfContainedAllowed then max 1 ((rvLots + 49) / 50) else 0

example : sanitaryStations 50 true = 1 ∧ sanitaryStations 51 true = 2 ∧ sanitaryStations 10 true = 1 := by
  decide

/-- § 29-104: a "four-inch diameter sewer riser pipe ... approximately 40 feet
from the front"; connection of "nominal inside diameter of three inches", slope
"at least 1/4 inch per foot" (in sixteenths: 4), "one pipe line only, without any
branch fittings"; rim "at least four inches above ground". -/
def sewerConnectionOk (riserIn connIn slopeSixteenthsPerFt rimAboveIn : Nat) (branches : Bool) : Bool :=
  riserIn = 4 && connIn = 3 && 4 ≤ slopeSixteenthsPerFt && 4 ≤ rimAboveIn && !branches

/-- § 29-106(a): containers on stands that keep them from tipping; (b): "Solid
waste incinerators, if provided, shall be constructed in accordance with
engineering plans and specifications", reviewed and approved. § 29-121(b): "All
refuse and garbage shall be collected at least twice weekly", in covered
vehicles or containers. -/
def solidWasteOk (onStands incineratorProvided incineratorPerApprovedPlans : Bool)
    (collectionsPerWeek : Nat) (covered : Bool) : Bool :=
  onStands && (!incineratorProvided || incineratorPerApprovedPlans) && 2 ≤ collectionsPerWeek &&
  covered

/-- A park with no incinerator needs none approved. -/
example : solidWasteOk true false false 2 true = true ∧
    solidWasteOk true true false 2 true = false := by decide

/-! ## Gas, fuel, telephone: §§ 29-111 to 29-115, 29-123 -/

/-- § 29-111: buried gas piping with "a minimum earth cover of 18 inches", never
"under any manufactured home"; § 29-112(b): site shutoff "not less than four
inches above grade", not under the home; § 29-113(a): connector "3 / 4 inch ...
not more than six feet in length". Inches. -/
def gasOk (coverIn shutoffAboveIn connectorLenIn : Nat) (connectorSixteenths : Nat)
    (underHome : Bool) : Bool :=
  18 ≤ coverIn && 4 ≤ shutoffAboveIn && connectorLenIn ≤ 72 && connectorSixteenths = 12 && !underHome

/-- § 29-114: "Natural gas, L. P. gas and electricity only shall be used" for
cooking, heating or lighting; fuel oil is not permitted. -/
inductive Fuel where
  | naturalGas | lpGas | electricity | fuelOil | other
  deriving DecidableEq, Repr

/-- § 29-114: the fuel may be used for cooking, heating or lighting. -/
def fuelAllowed : Fuel → Bool
  | .naturalGas | .lpGas | .electricity => true
  | _ => false

/-- § 29-115(a): telephone distribution "shall be underground, unless
economically impractical" (a Bool input). -/
def telephoneOk (underground impractical : Bool) : Bool := underground || impractical

/-- § 29-123(a): LP containers "shall be securely, but not permanently, fastened"
and "not be less than five water gallon or more than 25 water gallon capacity";
(b): not inside or beneath any structure. -/
def lpContainerOk (gallons : Nat) (securelyFastened permanentlyFastened underStructure : Bool) :
    Bool :=
  5 ≤ gallons && gallons ≤ 25 && securelyFastened && !permanentlyFastened && !underStructure

example : lpContainerOk 10 true false false = true ∧ lpContainerOk 10 true true false = false := by
  decide

/-! ## Sanitary facilities: § 29-116 -/

/-- § 29-116(a): "For each 100 manufactured home lots, or fractional part
thereof, there shall be one flush toilet and one lavatory." -/
def emergencyFixtures (lots : Nat) : Nat := (lots + 99) / 100

example : emergencyFixtures 100 = 1 ∧ emergencyFixtures 101 = 2 := by decide

/-- A row of the § 29-116(b) table: men's toilets, women's toilets, men's
urinals, men's and women's lavatories, men's and women's showers, drinking
fountains. Read from the printed table (Supp. No. 92), whose columns are split
across the page. -/
structure Fix where
  toiletsM : Nat
  toiletsW : Nat
  urinalsM : Nat
  lavM : Nat
  lavW : Nat
  showersM : Nat
  showersW : Nat
  fountains : Nat
  deriving DecidableEq, Repr

/-- § 29-116(b): rows by the number of spaces designed for dependent vehicles,
with each row's first and last space count. -/
def table : List (Nat × Nat × Fix) :=
  [(1, 15, ⟨1, 2, 1, 1, 1, 1, 1, 1⟩),
   (16, 30, ⟨2, 3, 1, 2, 2, 2, 2, 1⟩),
   (31, 45, ⟨2, 3, 2, 3, 3, 2, 2, 1⟩),
   (46, 60, ⟨3, 4, 2, 3, 3, 3, 3, 2⟩),
   (61, 80, ⟨3, 5, 3, 4, 4, 4, 4, 2⟩),
   (81, 100, ⟨4, 5, 3, 4, 4, 4, 4, 3⟩)]

/-- The row for so many spaces, up to 100. -/
def tableRow (n : Nat) : Option Fix :=
  (table.find? fun (lo, hi, _) => lo ≤ n && n ≤ hi).map fun r => r.2.2

/-- Each space count from 1 to 100 is in exactly one row. -/
theorem table_rows_partition :
    (List.range 100).all (fun i =>
      (table.filter fun (lo, hi, _) => lo ≤ i + 1 && i + 1 ≤ hi).length == 1) = true := by
  decide

/-- No fixture count in `a` exceeds that in `b` (for § 29-116(b)'s table). -/
def Fix.le (a b : Fix) : Bool :=
  a.toiletsM ≤ b.toiletsM && a.toiletsW ≤ b.toiletsW && a.urinalsM ≤ b.urinalsM &&
  a.lavM ≤ b.lavM && a.lavW ≤ b.lavW && a.showersM ≤ b.showersM &&
  a.showersW ≤ b.showersW && a.fountains ≤ b.fountains

/-- No fixture count falls from one row to the next. -/
theorem table_monotone :
    (List.zip table table.tail).all (fun (r, s) => r.2.2.le s.2.2) = true := by decide

/-- § 29-116(b), above 100 spaces: "one additional toilet and lavatory for each
sex per each additional 20 spaces; one additional shower for each sex per each
additional 30 spaces; one additional men's urinal per each additional 100
spaces; and one additional drinking fountain for each 50 spaces." **A choice:**
only whole additional blocks count (no "fractional part" language here, unlike
(a)). -/
def above100 (n : Nat) : Fix :=
  let x := n - 100
  ⟨4 + x / 20, 5 + x / 20, 3 + x / 100, 4 + x / 20, 4 + x / 20, 4 + x / 30, 4 + x / 30,
   3 + x / 50⟩

/-- Fountains read as one additional "for each 50 spaces" of the whole park,
on top of the table's three at 100. -/
def fountainsTotalReading (n : Nat) : Nat := 3 + n / 50

/-- **Finding.** At 101 spaces the two readings give five fountains and three. -/
theorem fountains_readings_differ :
    fountainsTotalReading 101 = 5 ∧ (above100 101).fountains = 3 ∧
    (tableRow 100).map Fix.fountains = some 3 := by decide

/-- On the total reading, too, the count never falls below the table's. -/
theorem fountains_total_reading_no_drop (n : Nat) : 3 ≤ fountainsTotalReading n := by
  simp [fountainsTotalReading]

/-- Read as additional spaces, the count never falls below the table's. -/
theorem fountains_additional_reading (n : Nat) : 3 ≤ (above100 n).fountains := by
  simp [above100]

/-- The service sink: "1 service sink with a flushing rim for each 25
recreational vehicles or portion thereof". -/
def serviceSinks (n : Nat) : Nat := (n + 24) / 25

/-- § 29-116(b): "No lot designed for use of dependent recreational vehicles
shall be more than 150 feet from sanitary facilities ... measured ... along
pedestrian walkways." -/
def sanitaryDistanceOk (walkFt : Nat) : Bool := walkFt ≤ 150

/-- § 29-117(c)(2): windows "not less than ten percent of the floor area";
(5): illumination of "Five footcandles" for general tasks, 40 at laundry work
areas and at toilet-room mirrors. -/
def serviceRoomOk (windowSqFt floorSqFt generalFc laundryFc mirrorFc : Nat) : Bool :=
  floorSqFt ≤ 10 * windowSqFt && 5 ≤ generalFc && 40 ≤ laundryFc && 40 ≤ mirrorFc

/-! ## Where homes and vehicles stand; the register: §§ 29-118, 29-119 -/

/-- § 29-118(b)–(c): a home only on a lot designated for homes; an RV only on a
lot designated for its kind. § 29-118(a): no home in an RV park. -/
def placementOnLotOk (o : Occupant) (p : ParkType) (lotUses : List LotUse) (rvUse : LotUse) : Bool :=
  allowedInParkType o p &&
  match o with
  | .manufacturedHome => lotUses.contains .manufacturedHome
  | .recreationalVehicle => rvUse != .manufacturedHome && lotUses.contains rvUse

/-- The subsections of § 29-119. -/
inductive Sub119 where
  | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- § 29-119(d) names the officials who may inspect the register ("the building
official, any person designated by the director of administration and
regulatory affairs, and any person designated by the director of public
health"); (c) names none. -/
def listsOfficials : Sub119 → Bool
  | .d => true
  | _ => false

/-- **Finding.** § 29-119(e) speaks of "any official of the city listed in
subsection (c) above"; no official is listed in (c). Read as (d); § 29-85 in
any case lets the officials of § 29-83 inspect the register. -/
theorem register_officials_in_d : listsOfficials .c = false ∧ listsOfficials .d = true := by decide

/-- § 29-119(e): "A new register shall be initiated on January first of each
year, and the old register ... retained on the premises for at least three years
following the retirement." Years. -/
def mayDiscardRegister (registerYear currentYear : Nat) : Bool := registerYear + 1 + 3 ≤ currentYear

example : mayDiscardRegister 2020 2023 = false ∧ mayDiscardRegister 2020 2024 = true := by decide

/-- § 29-120(d): storage under a home only "if permitted by the management", and
then on "a base of impervious material", not interfering with inspection, and
"enclosed by skirting"; (e): containers "rodent-proof, insect-proof and
watertight". -/
def underHomeStorageOk (stores permitted impervious clearForInspection skirted : Bool) : Bool :=
  !stores || (permitted && impervious && clearForInspection && skirted)

/-- § 29-122(c): building material "stored at least one foot above the ground";
(f): no motor vehicle "incapable of being operated under its own power", except
a recreational vehicle. Inches. -/
def storageHeightOk (inches : Nat) : Bool := 12 ≤ inches

/-- § 29-122(f): an inoperable motor vehicle may remain only if it is a recreational vehicle. -/
def inoperableVehicleOk (inoperable isRV : Bool) : Bool := !inoperable || isRV

/-- § 29-124(b): extinguishers rated not less than "2A 10BC" (or approved
standpipes); (g): hydrants "within 500 feet of all manufactured home spaces,
measured along the driveways or streets", and "All repairs to fire hydrants will
be made within 24 hours unless specific permission is requested and granted in
writing". -/
def fireProtectionOk (ratingA ratingBC : Nat) (standpipeApproved : Bool) (hydrantFt : Nat) : Bool :=
  (standpipeApproved || (2 ≤ ratingA && 10 ≤ ratingBC)) && hydrantFt ≤ 500

/-- § 29-124(g): hydrant repairs "within 24 hours unless specific permission is requested and granted in writing". -/
def hydrantRepairTimely (hoursDown : Nat) (writtenPermission : Bool) : Bool :=
  writtenPermission || hoursDown ≤ 24

/-- § 29-99(e)'s 300 feet of hose from hydrant to apparatus is within
§ 29-124(g)'s 500 feet of every space. -/
example : fireProtectionOk 2 10 false hoseFromHydrant = true := by decide

/-! ## Older parks: § 29-127 -/

/-- § 29-127(b): work "within any 12-month period" on a park built before
April 10, 1985 (or before annexation), as a percent of the park's value: over
50 percent, the whole park "shall be made to conform"; over 25 "but not 50", the
work conforms but not the park; not over 25, the work conforms but may use the
park's existing materials when approved. -/
inductive Tier where
  | wholePark | workOnly | workOnlySameMaterials
  deriving DecidableEq, Repr

/-- § 29-127(b): the tier for work of `pct` percent of the park's value. -/
def tier (pct : Nat) : Tier :=
  if 50 < pct then .wholePark else if 25 < pct then .workOnly else .workOnlySameMaterials

/-- The tiers meet at 25 and 50 with no gap: every percent has exactly one tier,
the boundaries falling to the lower tier. -/
theorem tiers_partition (p : Nat) :
    (tier p = .wholePark ↔ 50 < p) ∧ (tier p = .workOnly ↔ 25 < p ∧ p ≤ 50) ∧
    (tier p = .workOnlySameMaterials ↔ p ≤ 25) := by
  by_cases h1 : 50 < p <;> by_cases h2 : 25 < p <;> simp [tier, h1, h2] <;> omega

/-- § 29-127(b)–(c): an older park may continue if it met the law when built
and has no threat to health and safety; it may not add stands unless "the
enlargement is constructed in full and current compliance". -/
def olderParkMayContinue (metLawWhenBuilt threat : Bool) : Bool := metLawWhenBuilt && !threat

/-- § 29-127(c): an older park "may not be enlarged so as to expand the number of stands" unless the enlargement fully complies. -/
def enlargementOk (addsStands fullCompliance : Bool) : Bool := !addsStands || fullCompliance

/-! ## Article IV: subdivisions -/

/-- § 29-135: "a minimum of four acres of land and not less than 20 lots" and a
deed restriction barring permanent-type dwellings. § 29-136: no subdivision by
"informal or 'red flag' means" that avoids plat approval. -/
def subdivisionPlatOk (areaSqFt lots : Nat) (restricted formallyPlatted : Bool) : Bool :=
  4 * acre ≤ areaSqFt && 20 ≤ lots && restricted && formallyPlatted

/-- A subdivision needs twice a park's land and lots. -/
theorem subdivision_twice_park : 4 * acre = 2 * (2 * acre) ∧ 20 = 2 * 10 := by decide

/-! ## Article V: sales lots -/

/-- § 29-145: no home "occupied for residential use on a sales lot, unless the
requirements for a manufactured home park are complied with and a license ...
has been issued". -/
def salesLotResidenceOk (occupied parkRequirementsMet licensed : Bool) : Bool :=
  !occupied || (parkRequirementsMet && licensed)

/-- §§ 29-146, 29-147, 29-149: on a sales lot a unit may be connected only to
electricity, only if "located on a sales lot for display purposes only", and if
"(1)" its lot is designated for it, "(2) The sales lot
has a valid authorization", "(3)" the connection complies, and "(4)" its wiring
meets a National Electrical Code edition in effect when made or later (or, for a
home, the law then); except the one office home of § 29-149, connected under a
placement permit. -/
structure DisplayUnit where
  isOfficeUnderPermit : Bool
  otherUtilities : Bool
  electricity : Bool
  lotDesignated : Bool
  authorizationValid : Bool
  connectionComplies : Bool
  wiringOk : Bool
  /-- "for display purposes only" -/
  displayOnly : Bool

/-- §§ 29-146, 29-147, 29-149: the unit's utility connections on a sales lot are lawful. -/
def salesLotConnectionOk (u : DisplayUnit) : Bool :=
  u.isOfficeUnderPermit ||
  (!u.otherUtilities &&
   (!u.electricity || (u.displayOnly && u.lotDesignated && u.authorizationValid &&
     u.connectionComplies && u.wiringOk)))

/-- A unit used as storage or a watchman's room may not be connected. -/
example : salesLotConnectionOk ⟨false, false, true, true, true, true, true, false⟩ = false := by
  decide

/-- § 29-149: "a placement permit for one manufactured home thereon to be
connected to utilities for use as an office". -/
def officeUnitsOk (officeUnits : Nat) : Bool := officeUnits ≤ 1

/-- § 29-148(c): each authorization "shall expire one year from the date of
issuance" (§ 1-2: "year" is a calendar year), renewable if applied for "prior to
the expiration". **A choice:** it expires on the anniversary (Common's
`anniversary`, which takes 29 February to 1 March) and is not in force that day
(`CaseLaw.authorizationYear`). -/
def authorizationValidOn (issued day : Day) : Bool :=
  issued.n ≤ day.n && day.n < (anniversary issued 1).n

/-- § 29-148(c): renewal applied for "prior to the expiration of the permit". -/
def renewalTimely (issued applied : Day) : Bool := applied.n < (anniversary issued 1).n

/-- Across a leap day the year from 1 March 2027 has 366 days. -/
example : authorizationValidOn (date 2027 3 1) (date 2028 2 29) = true ∧
    renewalTimely (date 2027 3 1) (date 2028 2 29) = true ∧
    authorizationValidOn (date 2027 3 1) (date 2028 3 1) = false := by decide

/-- § 29-150: a home on a sales lot "not connected to any utilities other than
electricity and ... not being used for any purpose other than display for
sale is exempt from" division 3 of article II (placement permits). -/
def displayExempt (otherUtilities displayOnly : Bool) : Bool := !otherUtilities && displayOnly

/-- A display home exempt under § 29-150 may still be connected to electricity
under § 29-147 when the conditions hold. -/
example : displayExempt false true = true ∧
    salesLotConnectionOk ⟨false, false, true, true, true, true, true, true⟩ = true := by decide

/-- § 29-151: each dealer furnishes "each purchaser and each lessee" written
information on permits, locations, time limits and tie-downs. -/
def dealerInformed (furnishedInWriting onApprovedForm : Bool) : Bool :=
  furnishedInWriting && onApprovedForm

/-- § 29-152(a)–(b): the holder of a retailer's certificate, or else the
operator, answers for the article; (c): "No person shall show the interior of
any manufactured home or recreational vehicle ... if such ... has been
connected to any utilities unless the requirements of this article have been
met." -/
def showingInteriorOk (connected articleMet : Bool) : Bool := !connected || articleMet

/-! ### Questions for case law -/

namespace CaseLaw

def fireZonesSameAsDistricts : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 29-15(a), 29-87(3): are 'city Fire Zones One and Two' the \
    'Districts of Limitations One and Two as those districts are established in the Fire Code'?"
  assumed := "Yes; both are read as the same Fire Code districts."

def fountainsEach50 : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 29-116(b): above 100 dependent spaces, is 'one additional \
    drinking fountain for each 50 spaces' counted on all spaces or on spaces over 100, and \
    do partial blocks of 20, 30, 50 or 100 spaces count?"
  assumed := "Spaces over 100, whole blocks only (`above100`); the total-spaces reading is \
    also modelled (`fountainsTotalReading`), and the two differ (`fountains_readings_differ`)."

def privateStreetShould : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 29-93(e)(2), (f): are 'Reverse curves should be separated by a \
    tangent of not less than 25 feet' and grades 'should not be more than eight percent' \
    binding limits or advice?"
  assumed := "Binding (`privateStreetOk`): § 1-2 does not define 'should', and (f)'s \
    permission for short runs of 12 percent presupposes that eight percent binds."

def authorizationYear : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 29-148(c): when does a sales-lot authorization issued on 29 \
    February expire, and is an authorization still in force on the anniversary of its issue?"
  assumed := "It expires on the anniversary, taken as 1 March for a 29 February issue, and \
    is not in force that day (`authorizationValidOn`)."

def privateCornerRadius : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 29-93(e)(6): are the corner radii ('a 20-foot radius' at right \
    angles, 'a 25 foot radius' at an acute corner) minimums, or the exact radius required?"
  assumed := "Minimums: a wider corner passes (`privateJunctionOk`)."

theorem privateCornerRadius_settled : Settled privateCornerRadius := sorry
theorem privateStreetShould_settled : Settled privateStreetShould := sorry
theorem authorizationYear_settled : Settled authorizationYear := sorry
theorem fireZonesSameAsDistricts_settled : Settled fireZonesSameAsDistricts := sorry
theorem fountainsEach50_settled : Settled fountainsEach50 := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch29ParksAndSalesLots
