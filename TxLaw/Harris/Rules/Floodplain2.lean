import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 19: floodplain management, Parts 1–3 (part 2)

The *Regulations of Harris County, Texas for Floodplain Management*: the
preliminary provisions (Part 1), the definitions of Part 2 that
`TxLaw.Harris.Rules.Floodplain` does not already read, and the general
provisions on maps and administration (Part 3).

Layout as in `TxLaw/Rules/Theft.lean`: 1. Types, 2. the text clause by clause,
3. statements and proofs.

**Units** as in `Floodplain`: elevations in hundredths of a foot; velocities in
hundredths of a foot per second; areas in square feet; land in hundredths of
an acre; distances in feet; periods in days.

**Values pointed to but not stated**, kept as parameters: the Flood Insurance
Study and FIRM adopted by § 1.08 (the elevations they give are the `bfe` and
`e500` fields of a site); the "Administratively Complete Checklist" on the
county website (§ 2.03) – `checklistMet`; the Infrastructure Regulations of
Aug. 11, 2009 tests named in §§ 2.10 and 2.36 – `meetsInfra2009`; the
review fee the Court "may set" for map change requests (§ 3.05) –
`mapReviewFee`.

Findings stated as theorems or comments:
* § 2.17 measures elevation above mean sea level on NAVD 88; § 2.34 defines
  mean sea level by the 1929 Coast and Geodetic Survey (the old NGVD 29
  datum). The two definitions name different datums (`datums_differ`).
* § 2.32 counts a recreational vehicle as a manufactured home after "greater
  than 180 consecutive days"; on day 180 it is not one (`rv_day_180`).
* §§ 2.10 and 2.36 are not complements: a subdivision with lots below the
  100-year elevation that meets the 2009 tests is neither conforming nor
  non-conforming (`subdivision_neither`).
* § 2.42 says "either" and then gives only one branch, followed by a second
  "Included within this definition" sentence; read as a single list.
* § 2.14 excludes residential accessory buildings under 150 sq ft "not located
  in A or V Zones"; a 149 sq ft shed in Zone AE is development
  (`shed_in_AE_is_development`).
* The history note of § 2.03 reads "Order of 7-9-20199".
* § 3.02: where the ground is below the 100-year elevation it governs "even if
  the map indicates" an unregulated zone (`ground_overrides_map`).
-/

namespace TxLaw.Harris.Rules.Floodplain2

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- FIRM zones (§ 2.50, as in `Floodplain`). -/
inductive Zone where
  | A | AE | AH | AO | A99 | V | VE | shadedX | unshadedX
  deriving DecidableEq, Repr

def Zone.isAorV : Zone → Bool
  | .shadedX | .unshadedX => false
  | _ => true

/-- A vertical datum (§§ 2.17, 2.34, 2.37). -/
inductive Datum where
  | navd88 | ngvd29 | other
  deriving DecidableEq, Repr

/-- Kinds of man-made change (§ 2.14). -/
inductive Change where
  | building | substantialImprovement | mining | dredging | filling | grading | paving
  | excavation | drilling | storage | fenceInFloodplain
  | routineMaintenance | accessoryBuilding | temporaryStorage | landscaping
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Part 1 -/

/-- § 1.01: amendment by a majority of Commissioners Court **and** approval of
the federal authorities. -/
def mayAmend (votesFor courtSize : Nat) (federalApproval : Bool) : Bool :=
  courtSize < 2 * votesFor && federalApproval

/-- § 1.02, § 2.48: the Regulations apply in the unincorporated county –
outside every city, town or village, and outside the Port of Houston Authority
Navigation District, the area within 2,500 ft of the thread of the Ship
Channel. -/
def unincorporated (inCity : Bool) (feetFromShipChannelThread : Nat) : Bool :=
  !inCity && 2500 < feetFromShipChannelThread

/-- § 1.04: construed liberally to accomplish the purpose. Of two readings the
more protective is taken (larger = more protective). -/
def liberalReading (a b : Nat) : Nat := max a b

/-- § 1.05: prior regulations govern construction under permits issued before
the effective date; otherwise these Regulations. Day numbers. -/
def priorRegulationsGovern (permitIssuedDay effectiveDay : Nat) : Bool :=
  permitIssuedDay < effectiveDay

/-- § 1.05: where requirements conflict, "whichever imposes the more stringent
restrictions shall prevail". -/
def prevailing (these other : Nat) : Nat := max these other

/-- § 1.06: no county liability for flood damage from reliance on the
Regulations or lawful decisions; a permit implies neither freedom from flooding
nor insurability. -/
def countyLiableForReliance : Bool := false
def permitImpliesInsurable : Bool := false

/-! ### Part 2: definitions -/

/-- § 2.01: an accessory building is subordinate and incidental to the
principal use on the same property. -/
def accessoryBuilding (subordinate incidental sameProperty : Bool) : Bool :=
  subordinate && incidental && sameProperty

/-- § 2.02: "Administrator" is the FEMA Director. § 2.12: "County Engineer" is
the statutory officer or a designated employee. -/
inductive Official where
  | femaDirector | countyEngineer | designatedEmployee
  deriving DecidableEq, Repr

def administrator : Official := .femaDirector

def actsAsCountyEngineer : Official → Bool
  | .countyEngineer | .designatedEmployee => true
  | .femaDirector => false

/-- § 2.03: administratively complete – completed application, all fees, and
every document on the checklist (the checklist is on the county website, a
parameter). Only then is it ready for technical review. -/
def administrativelyComplete (completed feesPaid checklistMet : Bool) : Bool :=
  completed && feesPaid && checklistMet

/-- § 2.04: the base flood has a 1 % or greater annual chance (here in
hundredths of a percent: `100` is 1 %). -/
def isBaseFloodOrWorse (annualChanceHundredthsPct : Nat) : Bool := 100 ≤ annualChanceHundredthsPct

/-- § 2.05: the base flood elevation is the level flood waters may reach in the
base flood; § 2.22, 2.23: shown on the FIRM and in the FIS, which also give the
0.2 % (500-year) elevation. -/
structure FloodElevations where
  bfe : Nat
  e500 : Nat
  deriving DecidableEq, Repr

/-- § 2.06: a breakaway wall is non-structural and designed to collapse under
lateral load without damaging the elevated building or its foundation. -/
def breakawayWall (structural collapsesUnderLoad damagesElevatedPart : Bool) : Bool :=
  !structural && collapsesUnderLoad && !damagesElevatedPart

/-- §§ 2.07, 2.08: certificates of compliance or non-compliance, dated, may be
filed in the Real Property Records (§ 8.01). A non-compliance certificate warns
of legal action and a request to FEMA to deny insurance. -/
inductive Certificate where
  | compliance | nonCompliance
  deriving DecidableEq, Repr

def certificateFor (compliant : Bool) : Certificate :=
  if compliant then .compliance else .nonCompliance

/-- § 2.09: a coastal area borders tidal waters subject to tidal, surge or storm
flooding; it is "not necessarily in a V Zone"; doubts are settled by the FIS. -/
def coastalArea (bordersTidalWater subjectToSurge : Bool) : Bool :=
  bordersTidalWater && subjectToSurge

/-- § 2.10: conforming subdivision – lots above the 100-year elevation **and**
infrastructure meeting the 2009 regulations (or earlier ones meeting the 2009
tests). § 2.36: non-conforming – fails the 2009 tests. -/
def conforming (lotsAboveBfe meetsInfra2009 : Bool) : Bool := lotsAboveBfe && meetsInfra2009

def nonConforming (meetsInfra2009 : Bool) : Bool := !meetsInfra2009

/-- § 2.11: conveyance – base-flood flow faster than 1 ft/s or deeper than 1 ft
(hundredths). -/
def conveyance (velocityHundredthsFps depthHundredthsFt : Nat) : Bool :=
  100 < velocityHundredthsFps || 100 < depthHundredthsFt

/-- § 2.13: critical facilities. -/
inductive Facility where
  | school | nursingHome | hospital | police | fire | emergencyResponse
  | criticalRecords | groupHHazardous | ordinary
  deriving DecidableEq, Repr

def critical : Facility → Bool
  | .ordinary => false
  | _ => true

/-- § 2.14: development, with its three exclusions. -/
def development (c : Change) (zone : Zone) (residential : Bool) (floorSqFt : Nat) : Bool :=
  match c with
  | .routineMaintenance => false
  | .accessoryBuilding => !(residential && !zone.isAorV && floorSqFt < 150)
  | .temporaryStorage => !(zone == .shadedX || zone == .unshadedX)
  | .landscaping => false
  | _ => true

/-- § 2.15: a DFIRM is the digital FIRM. § 2.16: drainage is runoff from
precipitation, including sheet flow and street flow. -/
def isDrainage (fromPrecipitation : Bool) : Bool := fromPrecipitation

/-- § 2.17: elevation is height above mean sea level on NAVD 88 (2001
adjusted), or a later re-leveling once a revised FIRM takes effect. -/
def elevationDatum : Datum := .navd88

/-- § 2.34: mean sea level "as was established by the United States Coastal and
Geodetic Survey in 1929". -/
def meanSeaLevelDatum : Datum := .ngvd29

/-- § 2.37: if a datum other than NAVD 88 is used, it must be the FIRM panel's
reference datum **and** a conversion must be on the Elevation Certificate. -/
def datumOk (d : Datum) (isPanelDatum conversionGiven : Bool) : Bool :=
  d == .navd88 || (isPanelDatum && conversionGiven)

/-- § 2.18: the Elevation Certificate is FEMA Form 81-31 (Feb 13, 2006) or later. -/
def elevationCertificateForm : String := "FEMA Form 81-31"

/-- § 2.19: an existing manufactured home park had its lot facilities
completed before September 16, 1976 (day numbers). -/
def existingPark (completedDay sept16_1976 : Nat) : Bool := completedDay < sept16_1976

/-- § 2.21: filling – natural sands, dirt, soil or rock above natural grade;
concrete, cement, soil cement or brick only as approved case by case. -/
inductive Material where
  | sand | dirt | soil | rock | concrete | cement | soilCement | brick | other
  deriving DecidableEq, Repr

def fillMaterialOk (m : Material) (approvedCaseByCase : Bool) : Bool :=
  match m with
  | .sand | .dirt | .soil | .rock => true
  | .concrete | .cement | .soilCement | .brick => approvedCaseByCase
  | .other => false

/-- § 2.24: floodplain mitigation – hydraulically equivalent storage offsetting
the lost 500-year storage or conveyance, outside a coastal area. Volumes in
cubic feet. -/
def mitigated (lostCuFt providedCuFt : Nat) (coastal : Bool) : Bool :=
  coastal || lostCuFt ≤ providedCuFt

/-- § 2.25 floodproofing; § 2.26 floodway; § 2.29 landscaping; § 2.30 levee;
§ 2.35 natural ground: descriptive definitions used by `Floodplain`. -/
def floodwayIncreaseAllowed (rise designatedHeight : Nat) : Bool := rise ≤ designatedHeight

/-- §§ 2.28, 2.31: highest adjacent grade is natural ground before
construction; lowest adjacent grade is finished grade. -/
structure AdjacentGrades where
  highestNatural : Nat
  lowestFinished : Nat
  deriving DecidableEq, Repr

/-- § 2.32: a manufactured home is built on a permanent chassis and
transportable; recreational vehicles and similar count once on site more than
180 consecutive days. -/
def manufacturedHome (onChassis : Bool) (isRV : Bool) (consecutiveDays : Nat) : Bool :=
  onChassis && (!isRV || 180 < consecutiveDays)

/-- § 2.33: a manufactured home park has two or more lots for homes. -/
def manufacturedHomePark (lots : Nat) : Bool := 2 ≤ lots

/-- § 2.41: recreational vehicle – single chassis, 400 sq ft or less, self-
propelled or towable, not a permanent dwelling. -/
def recreationalVehicle (singleChassis : Bool) (sqFt : Nat) (towableOrSelf permanentDwelling : Bool) :
    Bool :=
  singleChassis && sqFt ≤ 400 && towableOrSelf && !permanentDwelling

/-- § 2.39: "person" includes governments and their agencies. -/
inductive PersonKind where
  | individual | group | corporation | partnership | association | government | agency
  deriving DecidableEq, Repr

def isPerson (_ : PersonKind) : Bool := true

/-- § 2.40: a "plan" is any development, subdivision, site or general drawings
or specifications. Not modelled beyond this. -/
def planKinds : Nat := 8

/-- § 2.42: start of development – first permanent construction (slab, footings,
piles, placing a manufactured home) or grading, filling, streets, utilities;
"A permit is required prior to the start of any development". -/
def mayStart (permitHeld : Bool) : Bool := permitHeld

/-- § 2.44: a subdivision divides a tract into two or more parts; not a division
into parcels of ten acres or more with no new streets, alleys or access
easements. Acres in hundredths. -/
def subdivision (parts : Nat) (smallestParcelHundredthsAcre : Nat) (newStreetsOrEasements : Bool) :
    Bool :=
  2 ≤ parts && (smallestParcelHundredthsAcre < 10_00 || newStreetsOrEasements)

/-- § 2.46: substantial modification – a change that increases impervious cover
or runoff volume or peak, or otherwise affects them so as to harm off-site
property. -/
def substantialModification (imperviousUp volumeUp peakUp adverseOffsite : Bool) : Bool :=
  imperviousUp || volumeUp || peakUp || adverseOffsite

/-- § 2.49: vested rights freeze the regulations on filing an administratively
complete application (LGC ch. 245). -/
def vests (adminComplete : Bool) : Bool := adminComplete

/-! ### Part 3 -/

/-- § 3.01, § 3.07: the County Engineer administers, issues permits, enforces,
keeps records and makes all administrative decisions; may consult others but
need not follow them; decisions are appealable under § 7.01. -/
def engineerBoundByAdvice : Bool := false

/-- § 3.02: the regulatory elevation basis: the FIRM's 100-year elevation;
where the ground is lower, the ground governs even in an unregulated zone.
Returns whether the site is regulated as below the BFE. -/
def regulatedBelowBfe (ground bfe : Nat) (_mapZoneUnregulated : Bool) : Bool := ground < bfe

/-- § 3.03: FIRM copies are kept at the County Engineer's offices. -/
def firmCopiesAtEngineer : Bool := true

/-- § 3.04: before altering a watercourse, whoever alters or allows it notifies
adjacent communities whose base flood elevations are affected, with copies to
TCEQ and FEMA. Recipients of notice. -/
inductive Recipient where
  | adjacentCommunity | tceq | fema
  deriving DecidableEq, Repr

def mustNotify (affectsAdjacentBfe : Bool) : List Recipient :=
  if affectsAdjacentBfe then [.adjacentCommunity, .tceq, .fema] else []

/-- § 3.05: every LOMA, LOMR or CLOMR request is first reviewed by the County
Engineer, who may hold it until Flood Control District approval; the Court may
set a fee (`mapReviewFee`, not stated). -/
def mayForwardToFema (engineerReviewed hcfcdApprovedOrNotNeeded : Bool) : Bool :=
  engineerReviewed && hcfcdApprovedOrNotNeeded

def mapRequestCost (mapReviewFee : Nat) : Nat := mapReviewFee

/-- § 3.06: new elevations from pending works may be used only after a CLOMR
from FEMA, documentation that the works will be complete within two years of
the permits (days: 730), and a written statement to each buyer filed with each
building permit application. -/
def mayUsePendingElevations (clomr : Bool) (completionDays : Nat) (buyerStatementFiled : Bool) : Bool :=
  clomr && completionDays ≤ 2 * 365 && buyerStatementFiled

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. The editor's note, Preface,
purpose (§ 1.03), findings (§ 1.07), the FIS/FIRM adoption (§ 1.08) and
severability (Part 10) are in the coverage CSV. -/
def countyCites : List (Nat × String) :=
  [(19, "Sec_1.01_Authority"), (19, "Sec_1.02_Area_Covered_By_Regulations"),
   (19, "Sec_1.04_Construction_Of_Regulations"),
   (19, "Sec_1.05_Abrogation_And_Greater_Restrictions"),
   (19, "Sec_1.06_Warning_And_Disclaimer_Of_Liability"),
   (19, "Sec_2.01_Accessory_Building"), (19, "Sec_2.02_Administrator"),
   (19, "Sec_2.03_Administratively_Complete"), (19, "Sec_2.04_Base_Flood"),
   (19, "Sec_2.05_Base_Flood_Elevation"), (19, "Sec_2.06_Breakaway_Wall"),
   (19, "Sec_2.07_Certificate_Of_Compliance"), (19, "Sec_2.08_Certificate_Of_Non-Compliance"),
   (19, "Sec_2.09_Coastal_Areas"), (19, "Sec_2.10_Conforming_Subdision"),
   (19, "Sec_2.11_Conveyance"), (19, "Sec_2.12_County_Engineer"),
   (19, "Sec_2.13_Critical_Facilities"), (19, "Sec_2.14_Development"), (19, "Sec_2.15_DFIRM"),
   (19, "Sec_2.16_Drainage"), (19, "Sec_2.17_Elevation"), (19, "Sec_2.18_Elevation_Certificate"),
   (19, "Sec_2.19_Existing_Manufactured_Home_Park"), (19, "Sec_2.21_Filling"),
   (19, "Sec_2.22_Flood_Insurance_Rate_Map"), (19, "Sec_2.23_Flood_Insurance_Study"),
   (19, "Sec_2.24_Floodplain_Mitigation"), (19, "Sec_2.25_Floodproofing"),
   (19, "Sec_2.26_Floodway"), (19, "Sec_2.28_Highest_Adjacent_Grade"),
   (19, "Sec_2.29_Landscaping"), (19, "Sec_2.30_Levee"), (19, "Sec_2.31_Lowest_Adjacent_Grade"),
   (19, "Sec_2.32_Manufactured_Home"), (19, "Sec_2.33_Manufactured_Home_Park"),
   (19, "Sec_2.34_Mean_Sea_Level"), (19, "Sec_2.35_Natural_Ground"),
   (19, "Sec_2.36_Non-Conforming_Subdivision"),
   (19, "Sec_2.37_North_American_Vertical_Datum_(NAVD)"), (19, "Sec_2.39_Person"),
   (19, "Sec_2.40_Plan"), (19, "Sec_2.41_Recreational_Vehicle"),
   (19, "Sec_2.42_Start_Of_Development"), (19, "Sec_2.44_Subdivision"),
   (19, "Sec_2.46_Substantial_Modification"), (19, "Sec_2.48_Unincorporated_Area"),
   (19, "Sec_2.49_Vested_Rights"), (19, "Sec_3.01_Administration_By_The_County_Engineer"),
   (19, "Sec_3.02_Use_Of_Maps"), (19, "Sec_3.03_Maps_To_Be_Available"),
   (19, "Sec_3.04_Notification_Of_Adjacent_Communities_And_The_State_When_Altering_A_Water_Course"),
   (19, "Sec_3.05_Changes_In_Maps"),
   (19, "Sec_3.06_Use_Of_New_1_Percent_Or_100-Year_Flood_Elevations_On_The_Basis_Of_Conditional_Letter_Of_Map_Revision"),
   (19, "Sec_3.07_Responsibility_Of_Other_Officials")]

#guard countyCitesExist countyCites

/-- State sections relied on. -/
def cites : List (Code × String) := [(.LG, "240.901"), (.LG, "43.136")]

#guard citesExist cites

/-- **Two datums.** § 2.17 measures on NAVD 88; § 2.34 defines mean sea level
by the 1929 survey. -/
theorem datums_differ : elevationDatum ≠ meanSeaLevelDatum := by decide

/-- An RV on site exactly 180 days is not yet a manufactured home; on day 181 it is. -/
theorem rv_day_180 : manufacturedHome true true 180 = false ∧ manufacturedHome true true 181 = true := by
  decide

/-- **Neither conforming nor non-conforming**: lots below the BFE, 2009 tests met. -/
theorem subdivision_neither : conforming false true = false ∧ nonConforming true = false := by decide

/-- The two definitions never both hold. -/
theorem conforming_excludes_nonconforming (l m : Bool) :
    !(conforming l m && nonConforming m) = true := by cases l <;> cases m <;> rfl

/-- A 149 sq ft residential shed is not development in Zone X but is in AE. -/
theorem shed_in_AE_is_development :
    development .accessoryBuilding .unshadedX true 149 = false ∧
    development .accessoryBuilding .AE true 149 = true ∧
    development .accessoryBuilding .unshadedX true 150 = true := by decide

/-- Every listed kind of construction work is development wherever it is. -/
theorem filling_always_development (z : Zone) (r : Bool) (a : Nat) :
    development .filling z r a = true := rfl

/-- **The ground overrides the map** under § 3.02, whatever the zone says. -/
theorem ground_overrides_map (g b : Nat) (h : g < b) : regulatedBelowBfe g b true = true := by
  simp [regulatedBelowBfe, h]

/-- Exactly 1 ft/s and 1 ft deep is not conveyance; a hundredth more is. -/
theorem conveyance_threshold : conveyance 100 100 = false ∧ conveyance 101 0 = true := by decide

/-- Within 2,500 ft of the Ship Channel thread is outside the Regulations. -/
theorem ship_channel_excluded : unincorporated false 2500 = false ∧ unincorporated false 2501 = true := by
  decide

/-- Ten-acre parcels with no new streets are not a subdivision. -/
theorem ten_acre_split : subdivision 3 10_00 false = false ∧ subdivision 3 10_00 true = true := by decide

/-- The more stringent rule always prevails (§ 1.05), never a weaker one. -/
theorem stringent_prevails (a b : Nat) : a ≤ prevailing a b ∧ b ≤ prevailing a b := by
  simp [prevailing]; omega

/-- Amendment needs the federal authorities even with a unanimous Court. -/
theorem amend_needs_federal : mayAmend 5 5 false = false := rfl

/-- A non-NAVD datum always needs a conversion on the certificate. -/
theorem other_datum_needs_conversion (p : Bool) : datumOk .ngvd29 p false = false := by
  cases p <;> rfl

/-- Brick fill needs case-by-case approval; dirt never does. -/
theorem brick_fill : fillMaterialOk .brick false = false ∧ fillMaterialOk .dirt false = true := by
  decide

/-- § 3.06: completion promised in two years and a day is too late. -/
theorem clomr_two_years : mayUsePendingElevations true 730 true = true ∧
    mayUsePendingElevations true 731 true = false := by decide

/-- Altering a watercourse that affects a neighbour's BFE means three notices. -/
theorem three_notices : (mustNotify true).length = 3 := rfl

/-- An RV of 401 sq ft is not an RV under § 2.41. -/
theorem rv_size : recreationalVehicle true 400 true false = true ∧
    recreationalVehicle true 401 true false = false := by decide

/-- Mitigation must at least replace the storage lost (outside coastal areas). -/
theorem mitigation_replaces (l p : Nat) (h : mitigated l p false = true) : l ≤ p := by
  simpa [mitigated] using h

/-- For every review fee the Court may set, the requester bears exactly it. -/
theorem map_fee_parameter (f : Nat) : mapRequestCost f = f := rfl

end TxLaw.Harris.Rules.Floodplain2
