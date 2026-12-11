import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42: the Houston sign code text, Secs 4601–4603

Chapter 42 reproduces the City of Houston sign code (Chapter 46, the code
Subchapter 42D adopts for location, height, size and anchoring). This file
covers its first three sections: application (Sec 4601), definitions (Sec
4602) and the classification of signs (Sec 4603). Later sections are in
`SignsHouston2` and its siblings. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – places, roads, uses, a sign's physical facts, a display's
   changing behaviour.
2. **The text, clause by clause** – each definition that states a test.
3. **Statements and proofs**.

**Units.** Calendar dates are `yyyymmdd` numbers; distances and footage in
feet; sign areas in square feet; projections in inches; display intervals in
seconds; land in acres and square miles.

**Parameters.** Table No. 5-D of the Houston Building Code ("Rated", "Non
Rated") is not in the data and is a parameter (`rated`); so are the
annexation notice dates the "effective date" definition refers to.

Findings stated as theorems rather than settled silently:
* "Sign Code Application Area" drops the Houston ETJ in Harris County for
  on-premise signs only, the area Subchapter 42D takes over
  (`onPremise_left_to_county`).
* An area in Houston's ETJ on May 31, 1985 and annexed later fits two
  "effective date" clauses with different dates (`effective_date_overlap`).
* "Major thoroughfare" joins its three clauses "(1) ..., or (2) ..., and (3)";
  the "and" and "or" readings disagree (`major_thoroughfare_readings`).
* Sec 4603 says a sign "shall be first classified as either" on-premise or
  off-premise, but a sign advertising what is sold on premises not used for
  business purposes is neither, and one that also directs people elsewhere is
  both (`premises_classification_gaps`).
* Signs are classified "into one of the following types", yet a projecting
  sign affixed to a wall is also a wall sign (`projecting_is_also_wall`).
* ROOF SIGN is defined twice ("or portion of a sign ... above the roofline"
  vs "above the roof"), and so is SPECTACULAR SIGN (changes "more often than
  every five minutes", time and weather excepted, vs changes more than "once
  every four hours"); each pair disagrees (`roof_defs_disagree`,
  `spectacular_defs_disagree`).
* Between "THE FOLLOWING TEXT WAS MOVED" markers, the head of a definition is
  lost: only "cardboard, wallboard or other light material, not to exceed 6
  square feet ... a portable sign shall not be considered a temporary sign"
  remains (`orphanTemporary`, taken to be the temporary sign definition).
* South Freeway II's description puts its west corner "60 feet west" of SH 288
  but its west line "660 feet west" (`southFreewayII_60_vs_660`).
* "Special Employment District" repeats one sentence and says the area is
  circumscribed "by motor vehicle" (garbled); the other numbers are encoded.
* "SIGN STRUCTURE ... any sign structure may be a single pole" is missing a
  full stop; read as two sentences.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.SignsHouston1

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Where a sign stands, for the Sec 4602 application area. -/
structure Place where
  inHoustonLimits : Bool := false
  inHoustonETJ : Bool := false
  inHarrisCounty : Bool := true
  deriving DecidableEq, Repr

/-- A road, for "freeway", "highway", "local street", "major thoroughfare". -/
structure Road where
  /-- "any State Highway or Federal Highway or County Highway" -/
  highwayOfficial : Bool := false
  /-- access "denied or controlled, in whole or in part" -/
  accessControlled : Bool := false
  /-- within the sign code application area -/
  inArea : Bool := true
  /-- designated on the most recent Major Thoroughfare and Freeway Plan -/
  onThoroughfarePlan : Bool := false
  /-- designated an express street under § 45-39 -/
  expressStreet : Bool := false
  /-- shown on the "Express Street Map" -/
  onExpressStreetMap : Bool := false
  /-- listed by the Traffic Engineer as a collection street -/
  listedCollection : Bool := false
  deriving DecidableEq, Repr

/-- A property's use, for "residential purposes". -/
inductive UseKind where
  | house | duplex | condominium | townhouse | patioHome | apartment
  | hotel | motel | boardingHouse | commercial | industrial
  deriving DecidableEq, Repr

/-- A sign's physical facts for Sec 4603. -/
structure Phys where
  /-- cloth, canvas, light fabric or other light material -/
  lightMaterial : Bool := false
  areaSqFt : Nat := 0
  /-- supported by uprights or braces in or upon the ground -/
  uprights : Bool := false
  portable : Bool := false
  flag : Bool := false
  lightStandardDecoration : Bool := false
  awning : Bool := false
  /-- affixed to or painted upon the wall of a building -/
  onBuildingWall : Bool := false
  /-- how far it extends beyond the wall, inches -/
  projectionIn : Nat := 0
  /-- attached to or hung from a canopy projecting from a building -/
  fromCanopy : Bool := false
  /-- some portion is above the roofline -/
  portionAboveRoof : Bool := false
  /-- the whole sign is above the roof -/
  wholeAboveRoof : Bool := false
  onFence : Bool := false
  deriving DecidableEq, Repr

/-- How a display changes, for the two SPECTACULAR SIGN definitions. -/
structure Display where
  /-- seconds between automatic changes of the message, if it changes -/
  changeEverySec : Option Nat := none
  /-- the changes are only date, time, temperature, weather or stock market information -/
  infoOnly : Bool := false
  /-- blinking, rotating, moving, chasing, flashing, glaring, strobe,
  scintillating or spotlights, or similar devices -/
  lightingDevices : Bool := false
  /-- lights or colored elements with a continuously moving, shimmering or prismatic effect -/
  shimmering : Bool := false
  /-- rotating or moving parts -/
  movingParts : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Sec 4601 -/

/-- Sec 4602 SIGN: an outdoor representation used for advertising, including
the sign structure. -/
def isSign (outdoor usedForAdvertising : Bool) : Bool := outdoor && usedForAdvertising

/-- Sec 4602 SIGN CODE APPLICATION AREA: the Houston city limits and its ETJ
(Loc. Gov't Code § 42.021); "For purposes of the regulation of on-premise
signs only", not the Houston ETJ in Harris County. -/
def inApplicationArea (p : Place) (onPremise : Bool) : Bool :=
  p.inHoustonLimits || (p.inHoustonETJ && !(onPremise && p.inHarrisCounty))

/-- Sec 4601 ¶1: Chapter 46 applies to all signs in the application area. -/
def chapterApplies (sign : Bool) (p : Place) (onPremise : Bool) : Bool :=
  sign && inApplicationArea p onPremise

/-- Sec 4601 ¶2: a sign visible from the main-travelled way of a toll road in
Harris County is "subject to additional regulations" of the county. -/
def countyTollRoadRulesApply (visibleFromTollRoad : Bool) : Bool := visibleFromTollRoad

/-- Sec 4601 ¶2: "Approval of plans, issuance of a permit or approval of work
by the city does not constitute the approval of Harris County": county
approval is the county's own act, whatever the city did. -/
def countyApproved (_cityApproved countyActed : Bool) : Bool := countyActed

/-! ### Sec 4602 definitions -/

/-- BUSINESS PURPOSES: primary purpose a legitimate commercial enterprise "in
compliance with all ordinances and regulations of the City of Houston", and
not property erected or used "for the primary purpose of securing a permit to
erect a sign". -/
def businessPurposes (primaryCommercial compliesHouston primarilyForSignPermit : Bool) : Bool :=
  primaryCommercial && compliesHouston && !primarilyForSignPermit

/-- The Subchapter 42D definition, for comparison: "in compliance with all
applicable law", with no sign-permit exclusion. -/
def businessPurposes42D (primaryCommercial compliesApplicableLaw : Bool) : Bool :=
  primaryCommercial && compliesApplicableLaw

/-- BUILDING CODE: the five Houston codes it names. -/
def buildingCode : List String :=
  ["Building Code", "Plumbing Code", "Mechanical Code", "Electrical Code", "Sign Code"]

/-- What COMMERCIAL OR INDUSTRIAL ACTIVITY asks about property. -/
structure Activity where
  commercialOrIndustrialUse : Bool
  residentialUse : Bool := false
  isSign : Bool := false
  agricultural : Bool := false
  inPermanentBuilding : Bool := true
  visibleFromMainTraveledWay : Bool := true
  inResidenceBuilding : Bool := false
  railroadROW : Bool := false
  deriving DecidableEq, Repr

/-- COMMERCIAL OR INDUSTRIAL ACTIVITY: commercial or industrial and not
residential use, excluding (1) signs, (2) agricultural and related activities,
(3) activities not in a permanent building, (4) activities not visible from
the main-traveled way, (5) activities in a building primarily used as a
residence, (6) railroad right-of-way. -/
def commercialOrIndustrial (a : Activity) : Bool :=
  a.commercialOrIndustrialUse && !a.residentialUse && !a.isSign && !a.agricultural &&
    a.inPermanentBuilding && a.visibleFromMainTraveledWay && !a.inResidenceBuilding &&
    !a.railroadROW

/-- The facts the EFFECTIVE DATE definition asks about an area. -/
structure AreaHistory where
  /-- within the Houston corporate limits as they existed on May 8, 1980 -/
  inLimits1980 : Bool := false
  /-- date annexed into Houston, if ever (`yyyymmdd`) -/
  annexed : Option Nat := none
  /-- date of first publication of notice of the annexation hearing -/
  noticeDate : Nat := 0
  /-- within Houston's ETJ as it existed on May 31, 1985 -/
  inETJ1985 : Bool := false
  /-- in an ETJ extension resulting from an annexation after May 31, 1985 -/
  etjFromLaterAnnexation : Bool := false
  deriving DecidableEq, Repr

/-- EFFECTIVE DATE: every clause that fits, with the date it gives.
(1) city limits on May 8, 1980: May 8, 1980; (2) annexed "between May 8,
1980, and May 31, 1985": the first notice date; (3) ETJ as of May 31, 1985:
May 31, 1985; (4) annexed after May 31, 1985, or ETJ added by such an
annexation: the first notice date. "Between" is read as exclusive. -/
def effectiveDates (a : AreaHistory) : List Nat :=
  (if a.inLimits1980 then [19800508] else []) ++
  (match a.annexed with
   | some d => if 19800508 < d && d < 19850531 then [a.noticeDate] else []
   | none => []) ++
  (if a.inETJ1985 then [19850531] else []) ++
  ((match a.annexed with
    | some d => if 19850531 < d then [a.noticeDate] else []
    | none => []) ++ (if a.etjFromLaterAnnexation then [a.noticeDate] else []))

/-- FEDERAL PRIMARY SYSTEM: the Interstate and Freeway Primary System and the
Nonfreeway Primary System. -/
def federalPrimary (interstateFreeway nonfreewayPrimary : Bool) : Bool :=
  interstateFreeway || nonfreewayPrimary

/-- FREEWAY: a state, federal or county highway in the area with access denied
or controlled. -/
def freeway (r : Road) : Bool := r.highwayOfficial && r.inArea && r.accessControlled

/-- HIGHWAY: a state, federal or county highway "that does not constitute a freeway". -/
def highway (r : Road) : Bool := r.highwayOfficial && !freeway r

/-- MAJOR THOROUGHFARE as joined by "and" before (3): (1) or ((2) and (3)). -/
def majorThoroughfareAnd (r : Road) : Bool :=
  r.onThoroughfarePlan || ((r.expressStreet && r.onExpressStreetMap) && r.listedCollection)

/-- MAJOR THOROUGHFARE read as a list of alternatives: (1), (2) or (3). -/
def majorThoroughfareOr (r : Road) : Bool :=
  r.onThoroughfarePlan || (r.expressStreet && r.onExpressStreetMap) || r.listedCollection

/-- LOCAL STREET: "any public street not designated as a major thoroughfare,
freeway, or highway" (the "or" reading of major thoroughfare is used). -/
def localStreet (r : Road) : Bool :=
  !majorThoroughfareOr r && !freeway r && !highway r

/-- FRONTAGE: the portion of a tract abutting a public street right-of-way,
in feet. -/
def frontage (abuttingFeet : Nat) : Nat := abuttingFeet

/-- TOTAL FRONT FOOTAGE: property fronting on both sides of a public street. -/
def totalFrontFootage (sideA sideB : Nat) : Nat := sideA + sideB

/-- PREDOMINANTLY RESIDENTIAL RIGHT-OF-WAY: between two intersecting streets,
"a majority of the total front footage is used for residential purposes". -/
def predominantlyResidential (residentialFeet total : Nat) : Bool := residentialFeet * 2 > total

/-- RESIDENTIAL PURPOSES: single- or multifamily residence, including houses,
duplexes, condominiums, townhouses, patio homes and apartments; not hotels,
motels and boarding houses; property in both residential and nonresidential
use counts as residential. -/
def residentialUseKind : UseKind → Bool
  | .house | .duplex | .condominium | .townhouse | .patioHome | .apartment => true
  | _ => false

def residentialPurposes (uses : List UseKind) : Bool := uses.any residentialUseKind

/-- GENERAL RIGHT-OF-WAY: not predominantly residential, not scenic or
historical, and "owned, leased or otherwise legally controlled by the person
placing a sign thereon". -/
def generalROW (predResidential scenic controlledByPlacer : Bool) : Bool :=
  !predResidential && !scenic && controlledByPlacer

/-- LIGHTER OR HEAVIER-THAN-AIR CRAFT: (1) supported by buoyancy or by the
dynamic action of air, (2) carrying one or more natural persons, (3) not in
contact with or tethered to the ground. -/
def aircraft (supported carriesPerson grounded : Bool) : Bool :=
  supported && carriesPerson && !grounded

/-- LIGHT STANDARD DECORATION: a decorative outdoor display on a private
security or parking lot light pole wholly on private business premises, not
maintained by an electric utility, with no message, logo or other
representation identifying or advertising what is sold there. -/
def lightStandardDecoration (decorative privatePole whollyOnBusinessPremises
    utilityMaintained identifiesBusiness : Bool) : Bool :=
  decorative && privatePole && whollyOnBusinessPremises && !utilityMaintained && !identifiesBusiness

/-- RATED / NON RATED: fire rated or not "as established in Table No. 5-D of
the Houston Building Code" (not in the data; a parameter). -/
def rated {Construction : Type} (table5D : Construction → Bool) (c : Construction) : Bool := table5D c

def nonRated {Construction : Type} (table5D : Construction → Bool) (c : Construction) : Bool :=
  !table5D c

/-- PUBLIC STREET: not privately owned or controlled, some part open to
vehicles, maintained by the city or a similar agency, under city jurisdiction. -/
def publicStreet (privatelyControlled openToVehicles publiclyMaintained cityJurisdiction : Bool) : Bool :=
  !privatelyControlled && openToVehicles && publiclyMaintained && cityJurisdiction

/-- PUBLIC RIGHT-OF-WAY: not privately owned or controlled, and the
responsibility of the city or similar agency to maintain. -/
def publicROW (privatelyControlled publiclyMaintained : Bool) : Bool :=
  !privatelyControlled && publiclyMaintained

/-- SPECIAL EMPLOYMENT DISTRICT facts. -/
structure SED where
  acres : Nat
  /-- area of the circumscribed contiguous area, in hundredths of a square mile -/
  areaSqMi100 : Nat
  tracts : Nat
  tractsRestrictedMedicalEducational : Nat
  employees : Nat
  servedPerYear : Nat
  servedArrivingByVehicle : Nat
  deriving DecidableEq, Repr

/-- SPECIAL EMPLOYMENT DISTRICT: 50 acres or more; (1) a contiguous area
"less than ten square miles"; (2) a majority of tracts restricted to
nonprofit or noncommercial medical or educational purposes; (3) entities that
employ "not less than 25,000 persons" and serve "more than 500,000"; (4) "A
majority of the 500,000 persons" arrive by motor vehicle (read as a majority
of those served). -/
def specialEmploymentDistrict (s : SED) : Bool :=
  50 ≤ s.acres && s.areaSqMi100 < 10_00 &&
    s.tractsRestrictedMedicalEducational * 2 > s.tracts &&
    25_000 ≤ s.employees && s.servedPerYear > 500_000 &&
    s.servedArrivingByVehicle * 2 > s.servedPerYear

/-- A SCENIC OR HISTORICAL RIGHT-OF-WAY OR DISTRICT entry: name, designating
act and effective date (`yyyymmdd`). -/
structure Scenic where
  name : String
  act : String
  effective : Nat
  deriving Repr

/-- The nineteen areas listed (the last item is "Any other areas
designated under the provisions of Section 4610"). -/
def scenicAreas : List Scenic :=
  [ ⟨"T.C. Jester (11th to 43rd Street)", "Ordinance 80-351", 19800508⟩,
    ⟨"Memorial Drive", "Ordinance 80-351", 19800508⟩,
    ⟨"Woodway (Memorial Drive to Voss Road)", "Ordinance 80-351", 19800508⟩,
    ⟨"Allen Parkway", "Ordinance 80-351", 19800508⟩,
    ⟨"North Braeswood", "Ordinance 80-351", 19800508⟩,
    ⟨"South Braeswood (Gessner to Main)", "Ordinance 80-351", 19800508⟩,
    ⟨"North MacGregor (Almeda to Calhoun)", "Ordinance 80-351", 19800508⟩,
    ⟨"South MacGregor (Almeda to Calhoun)", "Ordinance 80-351", 19800508⟩,
    ⟨"South Freeway SH 288 (Highway 59 to Loop 610)", "Ordinance 80-351", 19800508⟩,
    ⟨"Post Oak Scenic District", "City Council Motion 83-3403", 19831226⟩,
    ⟨"Hardy Toll Road (Loop 610 to Halls Bayou)", "Ordinance 85-710", 19850515⟩,
    ⟨"Richmond/Weslayan Scenic District", "Ordinance 85-1079", 19850626⟩,
    ⟨"Heights Boulevard Scenic District", "Ordinance 86-284", 19860225⟩,
    -- "as designated by Ordinance No. 86-693, May 20, 1986" (no "effective").
    ⟨"Tanglewood Area Scenic District", "Ordinance 86-693", 19860520⟩,
    ⟨"South Freeway II Scenic District", "Ordinance 86-1282", 19860729⟩,
    ⟨"Richmond Avenue Scenic District", "Ordinance 86-1283", 19860729⟩,
    ⟨"Dairy-Ashford Scenic District", "Ordinance 86-1283", 19860729⟩,
    ⟨"Lindale Park Area Scenic District", "Ordinance 86-1715", 19860930⟩,
    ⟨"Beltway 8 Scenic District", "Ordinance 86-2193", 19861216⟩ ]

/-- Heights Boulevard: "A corridor 450 feet in width, extending 225 on both
sided of the center line". -/
def heightsWidth : Nat := 450
def heightsHalf : Nat := 225

/-- South Freeway II: east line 660 ft east of SH 288; the west corner "60
feet west of the west right-of-way line", the west line "660 feet west". -/
def southFreewayII_eastOffset : Nat := 660
def southFreewayII_westCorner : Nat := 60
def southFreewayII_westLine : Nat := 660

/-- Beltway 8: "all that real property situated within 660 feet as measured
in any direction from any point situated upon the right-of-way", within
Houston's limits or ETJ. -/
def inBeltway8District (feetFromROW : Nat) (inHoustonLimitsOrETJ inExisting : Bool) : Bool :=
  feetFromROW ≤ 660 && inHoustonLimitsOrETJ && !inExisting

/-- Richmond Avenue and Dairy-Ashford districts: 300 ft either side of the
right-of-way line (beyond the right-of-way itself). -/
def in300FootCorridor (feetBeyondROW : Nat) : Bool := feetBeyondROW ≤ 300

/-! ### Sec 4603 classification -/

/-- What Sec 4603 asks about what a sign advertises. -/
structure Message where
  /-- identifies or advertises what is primarily sold or offered on the premises -/
  premisesGoods : Bool
  /-- the premises are used for business purposes -/
  businessUse : Bool
  /-- advertises something "not usually located on the premises" -/
  elsewhereGoods : Bool
  /-- "directs persons to any location not on the premises" -/
  directsElsewhere : Bool
  deriving DecidableEq, Repr

/-- ON-PREMISE SIGN. -/
def onPremise (m : Message) : Bool := m.premisesGoods && m.businessUse

/-- OFF-PREMISE SIGN. -/
def offPremise (m : Message) : Bool := m.elsewhereGoods || m.directsElsewhere

/-- BANNER SIGN: cloth, canvas, light fabric or other light material, "not to
exceed 40 square feet"; portable, flag, light standard decorations and awning
signs are not banners. -/
def banner (p : Phys) : Bool :=
  p.lightMaterial && p.areaSqFt ≤ 40 && !p.portable && !p.flag &&
    !p.lightStandardDecoration && !p.awning

/-- The orphaned fragment between the "TEXT WAS MOVED" markers: a sign of
"cardboard, wallboard or other light material, not to exceed 6 square feet",
not portable. Its head is lost; taken to define a temporary sign. -/
def orphanTemporary (lightMaterial : Bool) (areaSqFt : Nat) (portable : Bool) : Bool :=
  lightMaterial && areaSqFt ≤ 6 && !portable

/-- GROUND SIGN: supported by uprights or braces in or upon the ground,
"including portable signs". FENCE SIGN: "shall be classified as a ground sign". -/
def ground (p : Phys) : Bool := p.uprights || p.portable || p.onFence

/-- MARQUEE SIGN: a projecting sign hung from a canopy projecting from a building. -/
def marquee (p : Phys) : Bool := p.fromCanopy

/-- PROJECTING SIGN: affixed to a building wall or structure and extending
beyond it "more than 12 inches". -/
def projecting (p : Phys) : Bool := (p.onBuildingWall || p.fromCanopy) && p.projectionIn > 12

/-- ROOF SIGN, first definition: "any sign or portion of a sign erected ...
above the roofline". -/
def roof1 (p : Phys) : Bool := p.portionAboveRoof || p.wholeAboveRoof

/-- ROOF SIGN, second definition: "any sign erected ... above the roof" (read
as the sign as a whole). -/
def roof2 (p : Phys) : Bool := p.wholeAboveRoof

/-- WALL SIGN: affixed to or painted upon a building wall. AWNING SIGN:
"Such signs shall be classified as wall signs." -/
def wall (p : Phys) : Bool := p.onBuildingWall || p.awning

/-- FENCE SIGN: a ground sign that "shall not be required to comply with the
structural requirements of Section 4609". -/
def structuralRulesApply (p : Phys) : Bool := !p.onFence

/-- ELECTRICAL SIGN: contains wiring or uses current, "but not including
signs illuminated by an exterior light source" (only). -/
def electrical (internalWiring : Bool) : Bool := internalWiring

/-- FLAG SIGN: a flag used for advertising with a message, logo or the like
identifying what is sold on the premises, other than flags of the United
States, Texas or any governmental entity. -/
def flagSign (advertisingContent governmentFlag : Bool) : Bool :=
  advertisingContent && !governmentFlag

/-- MESSAGE BOARD SIGN: a sign face allowing individual letters, words or
symbols to be removed or replaced to change the message. -/
def messageBoard (changeableLetters : Bool) : Bool := changeableLetters

/-- MULTI-TENANT SIGN: an on-premise sign advertising "two or more distinct
commercial businesses" on a single structure. -/
def multiTenant (onPrem : Bool) (businesses : Nat) : Bool := onPrem && 2 ≤ businesses

/-- PORTABLE SIGN: designed to be easily moved, including trailer, bench and
wheeled carriers; one with its wheels removed is still portable. -/
def portableSign (easilyMoved onTrailerOrBench wheelsRemoved : Bool) : Bool :=
  easilyMoved || onTrailerOrBench || wheelsRemoved

/-- PROVISIONAL SIGN: light-weight, used until permanent signage is erected. -/
def provisional (lightWeight untilPermanent : Bool) : Bool := lightWeight && untilPermanent

/-- SPECTACULAR SIGN, first definition: automatic changes "more often than
every five minutes" (date, time, temperature, weather and stock information
excepted), lighting devices, shimmering effects, or moving parts. -/
def spectacular1 (d : Display) : Bool :=
  (match d.changeEverySec with
   | some s => s < 5 * 60 && !d.infoOnly
   | none => false) ||
  d.lightingDevices || d.shimmering || d.movingParts

/-- SPECTACULAR SIGN, second definition: automatically changing advertising,
glaring or rotating strobe or spotlights, or "any moving message whatsoever";
a message that does not change "more than once every four hours" is not
automatically changing. No time-and-weather exception. -/
def spectacular2 (d : Display) : Bool :=
  (match d.changeEverySec with
   | some s => s < 4 * 60 * 60
   | none => false) ||
  d.lightingDevices || d.movingParts

/-! ## 3. Statements and proofs -/

/-- **On-premise signs in Harris County's part of the Houston ETJ are left to
the county.** The same spot is in the Chapter 46 area for an off-premise
sign but not for an on-premise one; inside the city limits both are covered. -/
theorem onPremise_left_to_county :
    chapterApplies true { inHoustonETJ := true } true = false ∧
    chapterApplies true { inHoustonETJ := true } false = true ∧
    chapterApplies true { inHoustonETJ := true, inHarrisCounty := false } true = true ∧
    chapterApplies true { inHoustonLimits := true } true = true := by decide

/-- City approval never stands in for the county's. -/
theorem city_approval_not_county : countyApproved true false = false := rfl

/-- The two "business purposes" tests disagree both ways: a property set up
mainly to secure a sign permit (with no Houston-ordinance issue) passes the
42D test if it is also run commercially, never the Chapter 46 test. -/
theorem business_purposes_differ :
    businessPurposes true true true = false ∧ businessPurposes42D true true = true ∧
    businessPurposes true false false = false := by decide

/-- A building that is primarily a residence never hosts commercial or
industrial activity, nor does railroad right-of-way. -/
theorem residence_not_commercial (a : Activity) (h : a.inResidenceBuilding = true ∨ a.railroadROW = true) :
    commercialOrIndustrial a = false := by
  rcases h with h | h <;> simp [commercialOrIndustrial, h]

/-- **Two effective dates for one area.** An area in Houston's ETJ on May 31,
1985 and annexed in 1990 (notice published January 15, 1990) fits clauses
(3) and (4), which give different dates. -/
theorem effective_date_overlap :
    effectiveDates { inETJ1985 := true, annexed := some 19900301, noticeDate := 19900115 } =
      [19850531, 19900115] := by decide

/-- An area annexed exactly on May 31, 1985 fits no clause on the exclusive
reading of "between". -/
theorem effective_date_may31 :
    effectiveDates { annexed := some 19850531, noticeDate := 19850401 } = [] := by decide

/-- Freeways and highways never overlap. -/
theorem freeway_highway_disjoint (r : Road) : (freeway r && highway r) = false := by
  simp only [highway]; cases freeway r <;> simp

/-- A local street is never a freeway, highway or major thoroughfare. -/
theorem local_excludes (r : Road) (h : localStreet r = true) :
    freeway r = false ∧ highway r = false ∧ majorThoroughfareOr r = false := by
  simp only [localStreet, Bool.and_eq_true, Bool.not_eq_true'] at h
  exact ⟨h.1.2, h.2, h.1.1⟩

/-- **"Or ... and (3)".** A collection street listed by the Traffic Engineer
but not on the plan or the express street map is a major thoroughfare on one
reading and not the other; the "and" reading is never wider. -/
theorem major_thoroughfare_readings :
    majorThoroughfareOr { listedCollection := true } = true ∧
    majorThoroughfareAnd { listedCollection := true } = false := by decide

theorem and_reading_narrower (r : Road) (h : majorThoroughfareAnd r = true) :
    majorThoroughfareOr r = true := by
  simp [majorThoroughfareAnd, majorThoroughfareOr] at *
  rcases h with h | h
  · simp [h]
  · simp [h]

/-- Exactly half the front footage is not a majority. -/
theorem half_not_predominant : predominantlyResidential 500 1000 = false ∧
    predominantlyResidential 501 1000 = true := by decide

/-- Mixed use counts as residential; a hotel or motel alone does not. -/
theorem mixed_use_residential : residentialPurposes [.commercial, .apartment] = true ∧
    residentialPurposes [.hotel, .motel] = false := by decide

/-- A tethered balloon carrying a person is not "lighter-than-air craft". -/
theorem tethered_not_aircraft : aircraft true true true = false := rfl

/-- A pole decoration carrying the store's logo is not a light standard
decoration. -/
theorem logo_not_decoration : lightStandardDecoration true true true false true = false := rfl

/-- Rated and non rated are complementary for any Table 5-D. -/
theorem rated_complement {C : Type} (t : C → Bool) (c : C) : nonRated t c = !rated t c := rfl

/-- Special employment district edges: exactly 25,000 employees qualifies,
exactly 500,000 served does not, exactly ten square miles does not. -/
theorem sed_edges :
    specialEmploymentDistrict ⟨50, 9_99, 3, 2, 25_000, 500_001, 300_000⟩ = true ∧
    specialEmploymentDistrict ⟨50, 9_99, 3, 2, 25_000, 500_000, 300_000⟩ = false ∧
    specialEmploymentDistrict ⟨50, 10_00, 3, 2, 25_000, 500_001, 300_000⟩ = false ∧
    specialEmploymentDistrict ⟨49, 9_99, 3, 2, 25_000, 500_001, 300_000⟩ = false := by decide

/-- The Houston scenic areas are listed in order of designation; there are
nineteen named entries. -/
theorem scenic_chronological :
    scenicAreas.length = 19 ∧ (scenicAreas.map (·.effective)).Pairwise (· ≤ ·) := by decide

/-- Heights Boulevard's 450 ft corridor is 225 ft on each side: consistent. -/
theorem heights_consistent : heightsWidth = 2 * heightsHalf := rfl

/-- **South Freeway II: 60 or 660 feet.** The corner is 60 ft west of SH 288,
but the west line runs 660 ft west of it; the east side is 660 ft throughout. -/
theorem southFreewayII_60_vs_660 :
    southFreewayII_westCorner ≠ southFreewayII_westLine ∧
    southFreewayII_westLine = southFreewayII_eastOffset := by decide

/-- 660 ft from the Beltway 8 right-of-way is in; 661 ft is out. -/
theorem beltway8_edge : inBeltway8District 660 true false = true ∧
    inBeltway8District 661 true false = false := by decide

/-- **Neither and both.** A sign advertising what is sold on premises not
used for business purposes is neither on- nor off-premise; one advertising
the premises' goods and pointing to another location is both. -/
theorem premises_classification_gaps :
    (onPremise ⟨true, false, false, false⟩ = false ∧ offPremise ⟨true, false, false, false⟩ = false) ∧
    (onPremise ⟨true, true, false, true⟩ = true ∧ offPremise ⟨true, true, false, true⟩ = true) := by
  decide

/-- 40 square feet of cloth is a banner; 41 is not. -/
theorem banner_edge : banner { lightMaterial := true, areaSqFt := 40 } = true ∧
    banner { lightMaterial := true, areaSqFt := 41 } = false := by decide

/-- A portable sign is a ground sign but never a banner or (by the orphaned
fragment) a temporary sign. -/
theorem portable_classes (p : Phys) (h : p.portable = true) :
    ground p = true ∧ banner p = false ∧ orphanTemporary true 1 p.portable = false := by
  simp [ground, banner, orphanTemporary, h]

/-- **Types overlap.** "One of the following types", yet a sign on a wall
sticking out more than 12 inches is both projecting and wall; the same sign
above the roofline is a roof sign too. -/
theorem projecting_is_also_wall :
    let p : Phys := { onBuildingWall := true, projectionIn := 18, portionAboveRoof := true }
    projecting p = true ∧ wall p = true ∧ roof1 p = true := by decide

theorem projecting_on_wall_is_wall (p : Phys) (h : p.onBuildingWall = true) : wall p = true := by
  simp [wall, h]

/-- 12 inches out is not projecting; 13 is. -/
theorem projecting_edge : projecting { onBuildingWall := true, projectionIn := 12 } = false ∧
    projecting { onBuildingWall := true, projectionIn := 13 } = true := by decide

/-- **Two roof sign definitions.** A sign partly above the roofline is a roof
sign under the first and not the second; every second-definition roof sign is
a first-definition one. -/
theorem roof_defs_disagree : roof1 { portionAboveRoof := true } = true ∧
    roof2 { portionAboveRoof := true } = false := by decide

theorem roof2_imp_roof1 (p : Phys) (h : roof2 p = true) : roof1 p = true := by
  simp [roof1, roof2] at *; simp [h]

/-- **Two spectacular sign definitions.** A message changing hourly is
spectacular under the second definition only; so is a clock changing every
minute; a shimmering display only under the first. -/
theorem spectacular_defs_disagree :
    (spectacular1 { changeEverySec := some 3600 } = false ∧
      spectacular2 { changeEverySec := some 3600 } = true) ∧
    (spectacular1 { changeEverySec := some 60, infoOnly := true } = false ∧
      spectacular2 { changeEverySec := some 60, infoOnly := true } = true) ∧
    (spectacular1 { shimmering := true } = true ∧ spectacular2 { shimmering := true } = false) := by
  decide

/-- Changing exactly every four hours is outside both definitions. -/
theorem four_hours_ok : spectacular1 { changeEverySec := some 14400 } = false ∧
    spectacular2 { changeEverySec := some 14400 } = false := by decide

/-- Fence signs are ground signs but escape Sec 4609's structural rules;
awning signs are wall signs. -/
theorem fence_and_awning : ground { onFence := true } = true ∧
    structuralRulesApply { onFence := true } = false ∧ wall { awning := true } = true := by decide

/-- A sign for one business is not multi-tenant; two make it one. -/
theorem multi_tenant_edge : multiTenant true 1 = false ∧ multiTenant true 2 = true := by decide

/-- The Texas flag with a store's slogan is still not a flag sign. -/
theorem government_flag : flagSign true true = false := rfl

/-! ## Citations -/

/-- County provisions encoded here. -/
def countyCites : List (Nat × String) :=
  [(42, "Sec_4601"), (42, "Sec_4602"), (42, "Sec_4603")]

#guard countyCitesExist countyCites

/-- State sections the definitions name: Loc. Gov't Code §§ 42.021 (ETJ) and
43.052 (annexation notice). -/
def cites : List (Code × String) := [(.LG, "42.021"), (.LG, "43.052")]

#guard citesExist cites

end TxLaw.Harris.Rules.SignsHouston1
