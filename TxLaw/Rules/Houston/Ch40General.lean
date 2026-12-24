import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 40, Article I: streets and sidewalks in general

Written from the printed code (Supplement No. 92), §§ 40-2 to 40-32. Written out:
the depths, heights, distances and windows of Article I (§§ 40-4, 40-5, 40-12,
40-14, 40-23, 40-31, 40-32); the street-vending offense of § 40-8 and its
defenses; the frozen-dessert truck sign and its fine (§ 40-9); the sidewalk
café licence (§ 40-10.1): its clearance way, insurance, notices, suspension and
three-strike revocation; the subdivision marker rules (§ 40-7); the curb-number
permit (§ 40-16); the banner districts and special event banners (§§ 40-30, 40-31);
the obstruction offenses of § 40-27, with the warning a police officer must give;
and the plain prohibitions of §§ 40-13, 40-15, 40-17 to 40-26, under the general
penalty of § 1-6 (a fine of not more than $500, each day a separate offense).

What the text leaves open, each stated as a theorem:

* **A rectangle that is a triangle.** § 40-32(b) calls the pedestrian safety and
  visibility buffer a "rectangular area" and, one sentence later, "this
  triangular area", with legs of 14 and 6 feet. The two readings differ by half:
  84 or 42 square feet (`buffer_shape_halves_area`), and a point can be inside
  one and not the other (`buffer_readings_differ`). **A choice:** `inBuffer` is
  the rectangle, which Exhibits 40-32-1 and 40-32-2 (drawings, printed
  p. 2716.1) both draw, 14 by 6.
* **Ten days from mailing is seven from delivery.** A rejected café applicant
  has "ten days of the date of the mailing" to ask for a hearing (§ 40-10.1(d)(2)),
  but every notice under the section "shall be deemed delivered three days after
  deposit" in the mail ((d)(7)). Read together, the applicant has seven days
  after the notice is deemed delivered (`cafe_hearing_window_after_delivery`).
* **At least 2,000, but more than 10,000.** § 40-31's convention is one with "at
  least 2,000 peak room nights or in excess of 10,000 room nights": the first
  limit includes its edge, the second does not (`convention_edges`). The two
  limits measure different things (peak nights against total nights), so this
  is a boundary case to note, not an inconsistency.
* **"Not less than 200 feet to one inch".** § 40-4(a) wants the first map at a
  scale of 200 feet to one inch and the yearly map at "not less than" that.
  Read literally as feet per inch, a scale of 400 feet to the inch is "not less"
  yet shows less detail (`map_scale_reading`).
* **Sidewalk doors open at night only.** § 40-12(b)'s window, 10 p.m. to 6 a.m.,
  crosses midnight and is 8 hours long (`sidewalk_door_window_hours`).

Choices, each marked "**A choice:**" where made: "between A and B" and "from A
to B" include both ends; a day count "within N days" includes day N, and a
distance "within N feet" includes N. A "year" is a calendar year (§ 1-2).

Not modelled: the city engineer's duties (§ 40-2), the street light fee's amount
(§ 40-3, set by Houston Public Works), the café application's contents (§ 40-10.1(d)(1)),
kiosk placement approval (§ 40-11), the Infrastructure Design Manual. Judgment
standards ("unreasonably interfere", "traffic hazard", "public necessity",
"wet and muddy", "public nuisance") are Bool inputs. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch40General

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 40-27(f) defers to Transportation Code § 552.0071(a); the general penalty
rests on the city's power to enforce its ordinances (Local Government Code § 54.001). -/
def cites : List (Code × String) := [(.TN, "552.0071"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["40-3", "40-4", "40-5", "40-6", "40-7", "40-8", "40-9", "40-9.1", "40-10.1",
   "40-11", "40-12", "40-13", "40-14", "40-15", "40-16", "40-17", "40-18", "40-19",
   "40-20", "40-21", "40-22", "40-23", "40-24", "40-25", "40-26", "40-27", "40-29",
   "40-30", "40-31", "40-32"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. The general penalty (§ 1-6), which Article I uses throughout -/

/-! § 1-6(a): "a fine of not exceeding $500.00" where no other penalty is
provided, and "Each day any violation ... shall continue shall constitute a
separate offense." The highest total fine for a violation lasting `days` days
is Common's `generalMaxFine days`, in cents. -/

/-! ## 2. Street lights (§ 40-3); pipes, depth, maps (§§ 40-4 to 40-6) -/

/-- § 40-3(a)–(b): a developer pays "an amount ... to represent the operating
cost of the street lights for one year"; § 40-3(c): no fee where the
installation and a year or more of operating cost come from Community
Development Block Grant funds. Monthly operating cost in cents. -/
def streetLightFee (monthlyCost : Cents) (cdbgFunded : Bool) : Cents :=
  if cdbgFunded then 0 else 12 * monthlyCost

/-- § 40-3(b): a fee "not received within six months from the date of issuance"
of the notice "shall be subject to increase". § 1-2: calendar months. `issued`
is the day of the notice, `received` the day the fee came in (today, while it
has not). -/
def streetLightFeeMayIncrease (issued received : Day) : Bool :=
  decide (plusMonths issued 6 < received)

/- Six months from 31 August 2027 end on 29 February 2028. -/
example : streetLightFeeMayIncrease (date 2027 8 31) (date 2028 2 29) = false ∧
    streetLightFeeMayIncrease (date 2027 8 31) (date 2028 3 1) = true := by decide


/-- § 40-5: no pipe, conduit, duct or tunnel "at a depth of less than two feet
below the established grade of the gutter", "except manholes, culverts and
catch-basins". Depth in inches. -/
def depthViolation (exceptedStructure : Bool) (depthInches : Nat) : Bool :=
  !exceptedStructure && depthInches < 24

/-- § 40-4(a): the yearly corrected map is due "within 15 days after the first
day of January". **A choice:** 16 January (15 days after 1 January)
is the last day. -/
def annualMapTimely (year : Nat) (filed : Day) : Bool := filed ≤ (date year 1 1).plus 15

/-- § 40-4(b): a statement of abandonment is due "within 30 days after such
abandonment". -/
def abandonmentTimely (daysAfter : Nat) : Bool := daysAfter ≤ 30

/-- § 40-4(a): the first map at "a scale of 200 feet to one inch"; the yearly
map at "a scale of not less than 200 feet to one inch". Scale in feet per inch. -/
def firstMapScaleOk (feetPerInch : Nat) : Bool := feetPerInch == 200
def annualMapScaleLiteral (feetPerInch : Nat) : Bool := 200 ≤ feetPerInch
/-- The reading that keeps the detail: "not less" detail than 200 feet to the inch. -/
def annualMapScaleDetail (feetPerInch : Nat) : Bool := feetPerInch ≤ 200

/-- § 40-4(a): sheets "15 1/2 inches by 23 inches or even multiple thereof, or as
may be required by the city engineer". In half inches: 31 by 46; `required` is
the size the city engineer requires, if any. -/
def sheetOk (wHalfIn hHalfIn k : Nat) (required : Option (Nat × Nat) := none) : Bool :=
  (k ≥ 1 && wHalfIn == 31 * k && hHalfIn == 46 * k) || required == some (wHalfIn, hHalfIn)

/-- § 40-6: pipes "shall all be made and laid prior to the paving". Laid after
paving is a violation. -/
def laidAfterPaving (layDay pavingDay : Nat) : Bool := pavingDay ≤ layDay

/-! ## 3. Subdivision identification markers: § 40-7 -/

/-- § 40-7(a): a marker identifies "a residential community or residential
development with 50 or more platted single-family residential lots"; fewer
lots need the city engineer's variance. -/
def markerQualifies (lots : Nat) (variance : Bool) : Bool := 50 ≤ lots || variance

/-- § 40-7(b): a marker installed after 31 December 2008 in a median or excess
right-of-way "must have an encroachment permit"; § 40-7(g): one there on that
date "must be registered", without fee. -/
inductive MarkerStatus where
  | needsPermit | needsRegistration
  deriving DecidableEq, Repr

def markerStatus (installedAfter2008 : Bool) : MarkerStatus :=
  if installedAfter2008 then .needsPermit else .needsRegistration

/-- § 40-7(c): "The city engineer must approve each request for more than two
subdivision identification markers". -/
def markerCountNeedsApproval (n : Nat) : Bool := 2 < n

/-- § 40-7(c): a marker "must contain the name of the recorded subdivision", with
no unrelated advertising and no "moving, electronic, LED or other changeable
message". -/
def markerContentOk (hasRecordedName unrelatedAdvertising changeableMessage : Bool) : Bool :=
  hasRecordedName && !unrelatedAdvertising && !changeableMessage

/-- § 40-7(h): the city may act "After expiration of the 30-day notice", except
for its own right-of-way work, when no notice is needed. -/
def cityMayActOnMarker (daysSinceNotice : Nat) (cityInfrastructureWork : Bool) : Bool :=
  cityInfrastructureWork || 30 < daysSinceNotice

/-! ## 4. Selling on streets and sidewalks: §§ 40-8, 40-9, 40-9.1 -/

/-- What may excuse a sale on public property under § 40-8(b)–(c). -/
structure SaleFacts where
  /-- (b) newspapers sold "in full compliance with article XX" -/
  newspapersUnderArtXX : Bool := false
  /-- (b) a sidewalk café under a § 40-10.1 permit -/
  sidewalkCafe : Bool := false
  /-- (b) "in compliance with a franchise granted by the city" -/
  franchise : Bool := false
  /-- (b) a transaction to which the city is a party -/
  cityTransaction : Bool := false
  /-- (b) in the theater/entertainment district under an article XI permit -/
  theaterDistrictPermit : Bool := false
  /-- (c) frozen desserts from a sanitary vehicle in full compliance -/
  frozenDessertVehicle : Bool := false
  /-- (c) the sale is within a posted school crossing zone while it applies -/
  inSchoolCrossingZone : Bool := false
  deriving Repr

/-- § 40-8(b): the affirmative defenses. -/
def affirmativeDefense (f : SaleFacts) : Bool :=
  f.newspapersUnderArtXX || f.sidewalkCafe || f.franchise || f.cityTransaction ||
    f.theaterDistrictPermit

/-- § 40-8(c): "Except within a 'school crossing zone', it is a defense ... that
the person is selling frozen desserts from a sanitary vehicle". -/
def frozenDessertDefense (f : SaleFacts) : Bool :=
  f.frozenDessertVehicle && !f.inSchoolCrossingZone

/-- § 40-8(a): selling on "any sidewalk, street, parkway, esplanade or any other
public property" is unlawful; convicted only if no defense applies. -/
def saleOffense (onPublicProperty : Bool) (f : SaleFacts) : Bool :=
  onPublicProperty && !affirmativeDefense f && !frozenDessertDefense f

/-- § 40-8(d): unlawful "to cause or aid a minor in conduct prohibited by this
section or to provide foodstuffs, liquids or any other goods to a minor with
knowledge that the minor intends to sell or offer for sale such goods in
contravention of this section". -/
def minorSupplierOffense (toMinor causedOrAidedProhibitedSale providedGoods
    knewMinorIntendsProhibitedSale : Bool) : Bool :=
  toMinor && (causedOrAidedProhibitedSale || (providedGoods && knewMinorIntendsProhibitedSale))

/-- § 40-9(b): a sign "mounted on the top of the truck and bearing the warning
'CAUTION—CHILDREN'", clearly visible front and rear; block letters "not less
than six inches high and one-half inch wide", black on yellow; flashers at each
end "displaying yellow to the front and red to the rear and which operate
continuously while the truck is stopped". Sizes in eighths of an inch. -/
structure TruckSign where
  letterHeightEighths : Nat
  letterWidthEighths : Nat
  blackOnYellow : Bool
  visibleFrontAndRear : Bool
  flashersBothEnds : Bool
  mountedOnTop : Bool
  bearsCautionChildren : Bool
  flashersYellowFrontRedRear : Bool
  flashContinuouslyWhileStopped : Bool
  deriving Repr

def signOk (s : TruckSign) : Bool :=
  48 ≤ s.letterHeightEighths && 4 ≤ s.letterWidthEighths && s.blackOnYellow &&
    s.visibleFrontAndRear && s.flashersBothEnds && s.mountedOnTop && s.bearsCautionChildren &&
    s.flashersYellowFrontRedRear && s.flashContinuouslyWhileStopped

/-- § 40-9(b): "a fine of not less than $100.00 nor more than $500.00 and each
day's violation shall be a separate offense." Fine range over `days`. -/
def truckSignFineRange (days : Nat) : Cents × Cents := (perDay (dollars 100) days, perDay (dollars 500) days)

/-- § 40-9.1 with § 40-8(e): a push cart may sell frozen desserts on a sidewalk
with a § 20-37 medallion, plus a food dealer's permit when not a restricted
operation, but never in a school crossing zone; in a park or the
theater/entertainment district it also needs that area's own permits. -/
def pushCartMay (medallion restrictedOps dealerPermit inSchoolZone
    inParkOrTheater areaPermits : Bool) : Bool :=
  medallion && (restrictedOps || dealerPermit) && !inSchoolZone &&
    (!inParkOrTheater || areaPermits)

/-! ## 5. Sidewalk cafés: § 40-10.1 -/

/-- § 40-10.1(b)(7): the public clearance way is "not less than four and
one-half feet and not more than 12 feet high". Height in inches. -/
def clearanceHeightOk (inches : Nat) : Bool := 54 ≤ inches && inches ≤ 144

/-- § 40-10.1(d)(3): a licence "shall be valid for a period of one year from the
date of its issuance", to be renewed "prior to that anniversary date". A year is
a calendar year (§ 1-2; Common's `anniversary`). -/
def cafeLicenseValid (issued today : Day) : Bool := issued ≤ today && today < anniversary issued 1

/-- § 40-10.1(d)(4): insurance of "$1,000,000.00 combined single limit ... each
occurrence, and $2,000,000.00 annual aggregate". -/
def cafeInsuranceOk (perOccurrence aggregate : Cents) : Bool :=
  dollars 1_000_000 ≤ perOccurrence && dollars 2_000_000 ≤ aggregate

/-- § 40-10.1(d)(4): the insurer notifies the city "ten days prior to the
cancellation"; the licensee "shall then have five days to replace that coverage
or the licensee's license shall be deemed revoked". Days after the insurer's notice. -/
def cafeRevokedForInsurance (daysAfterNotice : Nat) (replaced : Bool) : Bool :=
  !replaced && 5 < daysAfterNotice

/-- Conditions on a café licence, § 40-10.1(d)(5) a.–t. (d. only says what the
licence does not convey). Lengths in inches, light in hundredths of a
footcandle. -/
structure CafeFacts where
  /-- g. temporary barrier height above the sidewalk -/
  barrierHeight : Nat := 0
  /-- r. distance of the nearest structure or appurtenance from the curbline -/
  distanceFromCurb : Nat := 1000
  /-- j. illumination beyond the property boundary -/
  spillLight : Nat := 0
  /-- i. anything in the public clearance way -/
  inClearanceWay : Bool := false
  /-- b. a permanent improvement in or on the sidewalk, or an appurtenance not
  removable -/
  permanentImprovement : Bool := false
  /-- o. food or drink served to a patron who is not seated at a table -/
  servesStanding : Bool := false
  /-- q. outdoor storage, preparation or waiters' stations -/
  outdoorPrep : Bool := false
  /-- t. operated other than on the abutting property -/
  offAbutting : Bool := false
  /-- a. standing water, disrepair or a hazardous defect in the sidewalk -/
  sidewalkDefective : Bool := false
  /-- c. the licence assigned, sold or otherwise transferred -/
  transferred : Bool := false
  /-- e. a requested inspection not allowed -/
  refusedInspection : Bool := false
  /-- f. another state or city rule, such as a food or health ordinance, broken -/
  otherRuleBroken : Bool := false
  /-- f. the licence is "subject to the availability of utilities": none available -/
  utilitiesUnavailable : Bool := false
  /-- g. enclosed other than by a temporary barrier, or the barrier not easily
  removed, or affixed other than by approved removable clips or devices -/
  improperEnclosure : Bool := false
  /-- h. ingress or egress to another building or business obstructed -/
  obstructsNeighbors : Bool := false
  /-- h. clearance from utility lines short of the building code -/
  utilityClearanceShort : Bool := false
  /-- j. lighting inadequate, its source seen from a residence, obtrusive, too
  bright on the street, or like a traffic signal -/
  otherLightingFault : Bool := false
  /-- k. access to a hydrant, street light, telephone, mailbox, transit stop or
  other public facility obstructed -/
  obstructsPublicFacility : Bool := false
  /-- l. no permanent markers at the corners of the clearance way -/
  cornerMarkersMissing : Bool := false
  /-- m. a sign the Sign Code does not permit -/
  unpermittedSign : Bool := false
  /-- n. conduct of patrons and employees not supervised -/
  unsupervised : Bool := false
  /-- p. application information no longer true and correct -/
  applicationUntrue : Bool := false
  /-- s. no certificate of occupancy in force -/
  noOccupancyCertificate : Bool := false
  deriving Repr

/-- § 40-10.1(d)(5): every condition observed. "within two feet of the curbline"
includes exactly two feet. -/
def cafeConditionsMet (c : CafeFacts) : Bool :=
  c.barrierHeight ≤ 36 &&              -- g. "three feet or less in height"
  24 < c.distanceFromCurb &&           -- r. "within two feet of the curbline"
  c.spillLight ≤ 50 &&                 -- j. "in excess of five-tenths footcandle"
  !c.inClearanceWay && !c.permanentImprovement && !c.servesStanding &&
  !c.outdoorPrep && !c.offAbutting && !c.sidewalkDefective && !c.transferred &&
  !c.refusedInspection && !c.otherRuleBroken && !c.utilitiesUnavailable && !c.improperEnclosure &&
  !c.obstructsNeighbors && !c.utilityClearanceShort && !c.otherLightingFault &&
  !c.obstructsPublicFacility && !c.cornerMarkersMissing && !c.unpermittedSign &&
  !c.unsupervised && !c.applicationUntrue && !c.noOccupancyCertificate

/-- § 40-10.1(d)(6): "Failure to observe any of the above conditions shall
result in up to a one-year suspension". A suspension from `start` to `stop`; a
calendar year (§ 1-2). -/
def cafeSuspensionOk (start stop : Day) : Bool := stop ≤ anniversary start 1

/-- § 40-10.1(d)(7): notices "shall be deemed delivered three days after deposit". -/
def deemedDelivered (mailDay : Nat) : Nat := mailDay + 3

/-- § 40-10.1(d)(6): the suspension takes effect "upon the expiration of the
ten-day notice period" unless a hearing is asked for "prior to the expiration".
Day 10 is still within the period. -/
def suspensionEffective (noticeDay today : Nat) (hearingRequested : Bool) : Bool :=
  !hearingRequested && noticeDay + 10 < today

#guard !suspensionEffective 0 10 false
#guard suspensionEffective 0 11 false

/-- § 40-10.1(d)(2): a rejected applicant may ask for a hearing "within ten
days of the date of the mailing of the notice of rejection". -/
def rejectionHearingTimely (mailDay requestDay : Nat) : Bool :=
  mailDay ≤ requestDay && requestDay ≤ mailDay + 10

/-- § 40-10.1(e)(2): "three such notices ... within a one-year period" call for
a revocation hearing. Days of the notices; a calendar year (§ 1-2) from the
first counted notice, short of its anniversary. -/
def revocationHearingDue (notices : List Day) : Bool :=
  notices.any fun a => (notices.filter fun b => a ≤ b && b < anniversary a 1).length ≥ 3

/-- § 40-10.1(f)(2): a licensee licensed on or before 1 June 1985 "shall have
60 days to provide a bond", or the licence terminates. -/
def oldCafeTerminated (daysSince : Nat) (bondDelivered : Bool) : Bool :=
  60 < daysSince && !bondDelivered

/-- The paragraphs § 40-10.1(d) prints (pp. 2705-2710): (5) the conditions,
(6) suspension, (7) notices, the "(d)(7)" that (d)(4) and (e)(4) except. -/
def cafeDParagraphs : List Nat := [1, 2, 3, 4, 5, 6, 7]

/-! ## 6. Doors, mailboxes, trees, banners, house numbers: §§ 40-11 to 40-16 -/

/-- § 40-11(b): a kiosk area may encroach into the standard minimum sidewalk
width only "upon coordination with the planning official and the MOD official". -/
def kioskAreaOk (encroachesMinWidth coordinated : Bool) : Bool :=
  !encroachesMinWidth || coordinated

/-- § 40-12(b): a sidewalk door "shall be opened only between the hours of
10:00 p.m. and 6:00 a.m." Minute of the day. **A choice:** both ends included. -/
def doorMayBeOpen (minute : Nat) : Bool := inWindow (hm 22 0) (hm 6 0) minute

/-- § 40-12(a): a sidewalk access door without lifts or chutes needs a written permit. -/
def doorUnlawful (liftsOrChutes permit : Bool) : Bool := !liftsOrChutes && !permit

/-- § 40-13: a cluster box unit may be in the right-of-way only if it obstructs
none of (1) paved improvements, (2) visibility at intersections, (3) access to
utilities, hydrants or other lawful objects. -/
def clusterBoxOk (paved visibility access : Bool) : Bool := !paved && !visibility && !access

/-- § 40-14: limbs over a sidewalk "at least eight feet above the ground". Inches. -/
def limbClearanceOk (inches : Nat) : Bool := 96 ≤ inches

/-- § 40-15: a banner over a street is unlawful "except as provided in sections
40-30 and 40-31". -/
def bannerOverStreetUnlawful (inBannerDistrictOnStandard specialEvent : Bool) : Bool :=
  !inBannerDistrictOnStandard && !specialEvent

/-- § 40-16(a): no one "except the abutting property owner" paints a house
number on a curb without a permit and the owner's prior approval. -/
def curbNumberUnlawful (isOwner permit ownerApproval : Bool) : Bool :=
  !isOwner && !(permit && ownerApproval)

/-- § 40-16(d): the director "shall issue a permit without charge" unless the
addresses are missing or the leaflets lack the (c) disclaimer. -/
def curbPermitMustIssue (addressesGiven leafletsDisclaim : Bool) : Bool :=
  addressesGiven && leafletsDisclaim

/-- § 40-16(e): the permit lasts "one year from the date of issuance". -/
def curbPermitValid (issued today : Day) : Bool := issued ≤ today && today < anniversary issued 1

/-! ## 7. Prohibitions: §§ 40-17 to 40-27 -/

/-- The plain prohibitions of §§ 40-17 to 40-26, as one kind of act each. -/
inductive StreetAct where
  /-- § 40-17 tearing up a paved street, § 40-18 a sidewalk, "wilfully or maliciously" -/
  | damagePavement (wilful : Bool)
  /-- § 40-19 removing a line mark or street name sign -/
  | removeMarkOrSign
  /-- § 40-20 removing street materials, unless the mayor gave written permission -/
  | removeMaterials (mayorPermission : Bool)
  /-- § 40-21 mixing mortar or cement on a street -/
  | mixMortar
  /-- § 40-22 moving a vehicle that drops mud, clay or earth -/
  | muddyVehicle
  /-- § 40-23 a welding flare within `feet` of a street, shielded or not -/
  | welding (feet : Nat) (shielded : Bool)
  /-- § 40-24 water running onto a street so as to make it "wet and muddy" or a nuisance -/
  | water (wetOrNuisance : Bool)
  /-- § 40-25 throwing an article from a roof or upper story -/
  | throwFromRoof
  /-- § 40-26 a window cleaner's tool not tied or fastened -/
  | untiedTool (fastened : Bool)
  deriving DecidableEq, Repr

def streetActUnlawful : StreetAct → Bool
  | .damagePavement w => w
  | .removeMarkOrSign => true
  | .removeMaterials p => !p
  | .mixMortar => true
  | .muddyVehicle => true
  | .welding ft sh => ft ≤ 20 && !sh    -- "within 20 feet ... unless ... shielded"
  | .water w => w
  | .throwFromRoof => true
  | .untiedTool f => !f

/-- § 40-27(b)–(d): the three offenses. -/
inductive ImpedeKind where
  | impedeRoadway | blockSidewalk | blockEntrance
  deriving DecidableEq, Repr

/-- § 40-27(a) "Block", for a sidewalk: "to place, plant, leave, or erect any
object or thing" that would "prevent or restrict public use of or access to any
part of the sidewalk, or that would render the use of the sidewalk unreasonably
dangerous or difficult". -/
def sidewalkBlockConduct (placedObject preventsOrRestricts dangerousOrDifficult : Bool) : Bool :=
  placedObject && (preventsOrRestricts || dangerousOrDifficult)

#guard !sidewalkBlockConduct false true true
#guard sidewalkBlockConduct true true false

/-- § 40-27: facts for an alleged impeding or blocking. -/
structure ImpedeFacts where
  kind : ImpedeKind
  /-- the (a) definition is met: a roadway's use made "unreasonably difficult or
  dangerous" (impede); an entrance or exit made "impassable"; or, for a
  sidewalk, `sidewalkBlockConduct` (block) -/
  conduct : Bool
  /-- (a) "Block shall not mean any activity authorized ... or any expressive activity" -/
  authorizedOrExpressive : Bool := false
  /-- (e) the officer first asked the person to stop -/
  warned : Bool
  /-- (e) and the person did not -/
  failedToComply : Bool
  /-- (f) authorization under Transportation Code § 552.0071(a) -/
  tn552Authorization : Bool := false
  /-- (g) the property owner's permission -/
  ownerPermission : Bool := false
  deriving Repr

/-- § 40-27: the conduct is an offense, net of the definitional carve-out. -/
def impedeOffense (f : ImpedeFacts) : Bool :=
  match f.kind with
  | .impedeRoadway => f.conduct && !f.tn552Authorization
  | .blockSidewalk => f.conduct && !f.authorizedOrExpressive
  | .blockEntrance => f.conduct && !f.authorizedOrExpressive && !f.ownerPermission

/-- § 40-27(e): "No police officer shall issue a citation ... unless the officer
first requests or orders the person to refrain ... and the person fails to comply." -/
def mayEnforce (f : ImpedeFacts) : Bool := impedeOffense f && f.warned && f.failedToComply

/-! ## 8. Street closings and banners: §§ 40-29 to 40-31 -/

/-- § 40-29: notice to police and fire "at least 24 hours before the closing". Hours. -/
def closingNoticeOk (hoursBefore : Nat) : Bool := 24 ≤ hoursBefore

/-- § 40-30(c)(4): the three criteria for a banner district; a. asks for "paved
public streets with rights-of-way not less than 60 feet wide". -/
def bannerDistrictCriteria (paved : Bool) (rowFeet : Nat) (primarilyNonresidential noDanger : Bool) :
    Bool :=
  paved && 60 ≤ rowFeet && primarilyNonresidential && noDanger

/-- § 40-30(c)(2): council hears the request "within 45 days of the date of filing". -/
def bannerHearingTimely (daysAfterFiling : Nat) : Bool := daysAfterFiling ≤ 45

/-- § 40-30(c)(6): after a failed request, no new one for the area "until one
year has elapsed from the date of the filing of the prior request". -/
def bannerRefilingAllowed (priorFiling today : Day) : Bool := anniversary priorFiling 1 ≤ today

/-- § 40-30(e): a written notice follows an oral removal order "within five days". -/
def writtenRemovalTimely (daysAfterOral : Nat) : Bool := daysAfterOral ≤ 5

/-- § 40-31(a): a convention is an event "scheduled to be conducted at the George
R. Brown Convention Center" anticipated to generate "at least 2,000 peak room
nights or in excess of 10,000 room nights". -/
def isConvention (atGeorgeRBrown : Bool) (peakRoomNights roomNights : Nat) : Bool :=
  atGeorgeRBrown && (2_000 ≤ peakRoomNights || 10_000 < roomNights)

/-- § 40-31(c): display from "ten days before the opening date" to "not more than
five days after the closing date". Days, relative to a common origin. -/
def specialBannerWindow (opening closing day : Nat) : Bool :=
  opening ≤ day + 10 && day ≤ closing + 5

/-- § 40-31(a): the five things a special event banner may say. -/
inductive BannerWord where
  | welcome | name | date | location | logo | other
  deriving DecidableEq, Repr

def specialBannerContentOk (ws : List BannerWord) : Bool := ws.all (· != .other)

/-- § 40-31(d): the six street segments, or anywhere else. -/
inductive BannerSegment where
  | americasPolkToTexas | laBranchRuskToDallas | lamarCrawfordToAmericas
  | dallasBagbyToCrawford | mcKinneyCrawfordToAmericas | walkerAmericasToMain
  | elsewhere
  deriving DecidableEq, Repr

/-- § 40-31(b): "unlawful to display any special event banner without written
confirmation by the director ... that a convention is scheduled". -/
def specialBannerOffense (displayed writtenConfirmation : Bool) : Bool :=
  displayed && !writtenConfirmation

/-- § 40-31(b)–(d) with (a): displayed only for a convention, confirmed in
writing, "only on the following specific street segments", in the window, with
the allowed words. -/
def specialBannerDisplayAllowed (convention writtenConfirmation : Bool) (at_ : BannerSegment)
    (opening closing day : Nat) (ws : List BannerWord) : Bool :=
  convention && !specialBannerOffense true writtenConfirmation && at_ != .elsewhere &&
    specialBannerWindow opening closing day && specialBannerContentOk ws

#guard specialBannerDisplayAllowed true true .laBranchRuskToDallas 100 103 101 [.welcome]
#guard !specialBannerDisplayAllowed true false .laBranchRuskToDallas 100 103 101 [.welcome]
#guard !specialBannerDisplayAllowed true true .elsewhere 100 103 101 [.welcome]

/-- § 40-31(f): the report is due "On July 1 in each odd year beginning in 2007". -/
def reportYear (y : Nat) : Bool := 2007 ≤ y && y % 2 == 1

/-! ## 9. The visibility buffer: § 40-32 -/

/-- § 40-32(a): "Objects or improvements below 24 inches or above eight feet ...
shall not be considered a visual obstruction." Bottom and top in inches. **A
choice:** an object obstructs if any part of it lies between 24 and 96 inches. -/
def visualObstruction (bottom top : Nat) : Bool := bottom ≤ 96 && 24 ≤ top

/-- § 40-32(b) as "rectangular": 14 feet along the sidewalk by 6 feet along the
driveway. Coordinates in feet from the corner. -/
def inBufferRect (x y : Nat) : Bool := x ≤ 14 && y ≤ 6

/-- § 40-32(b) as "triangular": the triangle on the same two legs
(x/14 + y/6 ≤ 1, i.e. 6x + 14y ≤ 84). -/
def inBufferTriangle (x y : Nat) : Bool := 6 * x + 14 * y ≤ 84

/-- § 40-32(b): the buffer. **A choice:** the rectangle, which the first sentence
names and Exhibits 40-32-1 and 40-32-2 draw (hatched, 14 by 6, corner marked). -/
def inBuffer (x y : Nat) : Bool := inBufferRect x y

#guard inBuffer 14 6

/-- § 40-32(d): an object permitted and in place before 1 October 2020 is not a violation. -/
def bufferViolation (obstructs approved grandfathered : Bool) : Bool :=
  obstructs && !approved && !grandfathered

/-! ## 10. Statements and proofs -/

/-- A violation of §§ 40-17 to 40-27 for three days: at most $1,500 under § 1-6. -/
example : generalMaxFine 3 = dollars 1_500 := by decide

/-- The truck-sign fine of § 40-9 lies within § 1-6's ceiling day by day. -/
theorem truck_sign_within_general (days : Nat) :
    (truckSignFineRange days).2 = generalMaxFine days ∧
    (truckSignFineRange days).1 ≤ (truckSignFineRange days).2 := by
  refine ⟨rfl, ?_⟩
  show 100 * 100 * days ≤ 500 * 100 * days
  omega

/-- Six-inch letters half an inch wide are just enough; flashers that stop with
the truck, or a sign not on top, are not. -/
def compliantSign : TruckSign := ⟨48, 4, true, true, true, true, true, true, true⟩

example : signOk compliantSign = true := by decide
example : signOk { compliantSign with letterHeightEighths := 47 } = false := by decide
#guard !signOk { compliantSign with mountedOnTop := false }
#guard !signOk { compliantSign with bearsCautionChildren := false }
#guard !signOk { compliantSign with flashersYellowFrontRedRear := false }
#guard !signOk { compliantSign with flashContinuouslyWhileStopped := false }

/-- § 40-8(d): a wholesaler who knows the child will vend on a sidewalk. -/
example : minorSupplierOffense true false true true = true ∧
    minorSupplierOffense true false true false = false := by decide

/-- § 40-4(a): 24 by 36 inch sheets pass only if the city engineer requires them. -/
example : sheetOk 48 72 1 (some (48, 72)) = true ∧ sheetOk 48 72 1 = false := by decide

/-- § 40-7(c): a marker without the subdivision's name fails. -/
example : markerContentOk false false false = false ∧ markerContentOk true false false = true := by
  decide

/-- § 40-3: $150 a month of operating cost is a $1,800 fee, none under the grant. -/
example : streetLightFee 150_00 false = 1_800_00 ∧ streetLightFee 150_00 true = 0 := by decide

/-- § 40-5: a conduit at 23 inches violates; a manhole at any depth does not. -/
example : depthViolation false 23 = true ∧ depthViolation false 24 = false ∧
    depthViolation true 0 = false := by decide

/-- § 40-4(a): read literally, 400 feet to the inch satisfies "not less than 200
feet to one inch" while showing half the detail of the required first map;
read as "not less detail", it fails. -/
theorem map_scale_reading :
    annualMapScaleLiteral 400 = true ∧ annualMapScaleDetail 400 = false ∧
    firstMapScaleOk 400 = false := by decide

/-- The sheet: 15½ by 23 inches, or 31 by 46 inches doubled. -/
example : sheetOk 31 46 1 = true ∧ sheetOk 62 92 2 = true ∧ sheetOk 31 92 2 = false := by decide

/-- § 40-8: a frozen dessert truck's defense vanishes in a school crossing zone,
but an affirmative defense under (b) does not. -/
theorem school_zone_only_strikes_frozen_desserts :
    saleOffense true { frozenDessertVehicle := true, inSchoolCrossingZone := true } = true ∧
    saleOffense true { frozenDessertVehicle := true } = false ∧
    saleOffense true { franchise := true, inSchoolCrossingZone := true } = false := by decide

/-- The defenses do not swallow § 40-8: with none of them, a sale is an offense. -/
theorem sale_rule_has_bite : saleOffense true {} = true := by decide

/-- § 40-8(e) and § 40-9.1: a push cart with every permit may still not sell in
a school crossing zone. -/
example : pushCartMay true true false true false false = false := by decide
example : pushCartMay true false true false true true = true := by decide

/-- § 40-10.1(d)(4): five days to replace insurance fits inside the insurer's
ten-day warning: coverage can be replaced before it lapses. -/
theorem insurance_replacement_fits : 5 < 10 ∧
    cafeRevokedForInsurance 5 false = false ∧ cafeRevokedForInsurance 6 false = true := by
  decide

/-- The clearance way's height: 4½ to 12 feet. -/
example : clearanceHeightOk 54 = true ∧ clearanceHeightOk 53 = false ∧
    clearanceHeightOk 144 = true ∧ clearanceHeightOk 145 = false := by decide

/-- A barrier of 36 inches and a table 25 inches from the curb pass; 37 inches, or
a table two feet from the curb, fail. -/
example : cafeConditionsMet { barrierHeight := 36, distanceFromCurb := 25 } = true := by decide
example : cafeConditionsMet { distanceFromCurb := 24 } = false := by decide
example : cafeConditionsMet { obstructsPublicFacility := true } = false := by decide
example : cafeConditionsMet { barrierHeight := 37 } = false := by decide
example : cafeConditionsMet { distanceFromCurb := 23 } = false := by decide
example : cafeConditionsMet { spillLight := 51 } = false := by decide

/-- § 40-10.1(d)(2) with (d)(7): ten days from mailing is seven days from the
day the notice is deemed delivered. -/
theorem cafe_hearing_window_after_delivery (mail : Nat) :
    rejectionHearingTimely mail (deemedDelivered mail + 7) = true ∧
    rejectionHearingTimely mail (deemedDelivered mail + 8) = false := by
  unfold rejectionHearingTimely deemedDelivered
  constructor
  · rw [Bool.and_eq_true, decide_eq_true_iff, decide_eq_true_iff]; omega
  · rw [Bool.and_eq_false_iff, decide_eq_false_iff_not, decide_eq_false_iff_not]; omega

/-- The (d)(7) that (d)(4) and (e)(4) cite is printed. -/
theorem cafe_d7_present : 7 ∈ cafeDParagraphs ∧ cafeDParagraphs.length = 7 := by decide

/-! Three notices within a year call for a revocation hearing; three spread over
more than a year do not. -/
#guard revocationHearingDue [date 2027 1 10, date 2027 4 10, date 2027 10 27]
#guard !revocationHearingDue [date 2027 1 10, date 2027 7 19, date 2028 2 4]
#guard !revocationHearingDue [date 2027 1 10, date 2027 7 19]

/-- A year across 29 February has 366 days: day 365 is still within it. -/
example : (date 2027 3 1).plus 365 = date 2028 2 29 := by decide
#guard cafeLicenseValid (date 2027 3 1) (date 2028 2 29)
#guard !cafeLicenseValid (date 2027 3 1) (date 2028 3 1)
#guard !cafeLicenseValid (date 2027 3 1) (date 2027 2 28)
#guard !curbPermitValid (date 2027 3 1) (date 2027 2 28)
#guard curbPermitValid (date 2027 3 1) (date 2028 2 29)
#guard revocationHearingDue [date 2027 3 1, date 2027 8 1, date 2028 2 29]
#guard !bannerRefilingAllowed (date 2027 3 1) (date 2028 2 29)
#guard bannerRefilingAllowed (date 2027 3 1) (date 2028 3 1)
#guard cafeSuspensionOk (date 2027 3 1) (date 2028 3 1)
#guard !cafeSuspensionOk (date 2027 3 1) (date 2028 3 2)

/-- § 40-12(b): the door window is 10 p.m. to 6 a.m., 8 hours across midnight;
at noon the door must be shut. -/
theorem sidewalk_door_window_hours :
    (minutesPerDay - hm 22 0) + hm 6 0 = hm 8 0 ∧ doorMayBeOpen 0 = true ∧
    doorMayBeOpen (hm 12 0) = false ∧ doorMayBeOpen (hm 22 0) = true := by decide

/-- § 40-14: 8 feet clears, 7 feet 11 inches does not. -/
example : limbClearanceOk 96 = true ∧ limbClearanceOk 95 = false := by decide

/-- § 40-23: a flare 20 feet away must be shielded; at 21 feet it need not be. -/
example : streetActUnlawful (.welding 20 false) = true ∧
    streetActUnlawful (.welding 21 false) = false ∧
    streetActUnlawful (.welding 5 true) = false := by decide

/-- § 40-27(e): even a proved obstruction cannot be cited without a prior warning. -/
theorem no_citation_without_warning (f : ImpedeFacts) (h : f.warned = false) :
    mayEnforce f = false := by
  simp [mayEnforce, h]

/-- § 40-27(g): the owner's permission excuses blocking an entrance, not blocking
a sidewalk. -/
example : impedeOffense ⟨.blockEntrance, true, false, true, true, false, true⟩ = false := by decide
example : impedeOffense ⟨.blockSidewalk, true, false, true, true, false, true⟩ = true := by decide

/-- § 40-30: a right-of-way of 60 feet qualifies, 59 does not. -/
example : bannerDistrictCriteria true 60 true true = true ∧
    bannerDistrictCriteria true 59 true true = false ∧
    bannerDistrictCriteria false 60 true true = false := by decide

/-- § 40-31(a): the two limits treat their edges differently. Exactly 2,000 peak
room nights qualifies; exactly 10,000 total room nights does not. They count
different things, so neither edge contradicts the other. -/
theorem convention_edges :
    isConvention true 2_000 0 = true ∧ isConvention true 1_999 10_000 = false ∧
    isConvention true 0 10_001 = true := by decide

/-- Room nights alone do not make a convention of an event held elsewhere. -/
example : isConvention false 3_000 9_000 = false := by decide

/-- § 40-31(c): a convention open days 100 to 103 may show banners from day 90
to day 108: 19 days. -/
theorem special_banner_span :
    specialBannerWindow 100 103 90 = true ∧ specialBannerWindow 100 103 89 = false ∧
    specialBannerWindow 100 103 108 = true ∧ specialBannerWindow 100 103 109 = false ∧
    ((List.range 200).filter (specialBannerWindow 100 103)).length = 19 := by decide

/-- § 40-31(f): 2007, 2009, 2011, ...; never an even year. -/
example : reportYear 2007 = true ∧ reportYear 2025 = true ∧ reportYear 2026 = false ∧
    reportYear 2005 = false := by decide

/-- § 40-32(b): the rectangle has 84 square feet, the triangle on the same legs
42. Counted on the 1-foot grid: the rectangle's corner (14, 6) is inside it and
outside the triangle. -/
theorem buffer_shape_halves_area : 14 * 6 = 84 ∧ 14 * 6 / 2 = 42 := by decide

theorem buffer_readings_differ :
    inBufferRect 14 6 = true ∧ inBufferTriangle 14 6 = false ∧
    inBufferRect 7 3 = true ∧ inBufferTriangle 7 3 = true := by decide

/-- The triangle lies inside the rectangle: the triangular reading only ever
narrows the buffer. -/
theorem triangle_inside_rect (x y : Nat) (h : inBufferTriangle x y = true) :
    inBufferRect x y = true := by
  simp [inBufferTriangle, inBufferRect] at *; omega

/-- § 40-32(a): a hedge 30 inches tall obstructs; a 20-inch curb and a sign
whose bottom is above 8 feet do not. -/
example : visualObstruction 0 30 = true ∧ visualObstruction 0 20 = false ∧
    visualObstruction 100 140 = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def bufferShape : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 40-32(b): is the pedestrian safety and visibility buffer \
    the 'rectangular area' 14 by 6 feet, or 'this triangular area' on those legs?"
  assumed := "The rectangle (`inBuffer`), as the section's first sentence says and \
    Exhibits 40-32-1 and 40-32-2 draw it; `inBufferTriangle` is the other reading."

theorem bufferShape_settled : Settled bufferShape := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch40General
