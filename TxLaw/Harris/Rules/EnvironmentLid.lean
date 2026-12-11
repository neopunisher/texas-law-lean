import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 36, Appendix C (Subchapter 36D), Parts I–II and §§ 3–4: LID criteria

*Low Impact Development & Green Infrastructure Design Criteria for Storm Water
Management* (order of 4-19-2011), which Part B § 2.02(e) makes binding on any
LID proposal: when the criteria apply, the planning steps, the pre-project
meeting, detention and hydrograph rules (Tables 3–4), water quality treatment
(Table 5), acceptable practices (Table 1), the design requirements of each
Integrated Management Practice (IMP) in § 3 (bioretention Table 6 and its
sizing formulas, permeable pavement, tree boxes, planters, green roofs,
rainwater harvesting, swales and filter strips) and the project-type rules of
§ 4 (roadway Tables 7–10, commercial and residential maintenance). Written
from the text in `data/derived/harris/text.jsonl`.

**Tables arrive flattened.** Table 1's two-mark rows ("Vegetated filter strip
X X") do not show which two of the three columns are marked; the reading
chosen is stated at `table1`. Table 10's run of digits is split into three
rows of three numbers at `table10`.

**Units.** Detention rates in *hundredths of an acre-foot per acre*; areas in
hundredths of an acre unless named; depths in inches or tenths of a foot as
named; times in hours; infiltration in inches per hour. The bioretention
sizing formula uses `Float` and is checked with `#guard`.

Findings stated as theorems:
* § 3.4.1 calls rainwater harvesting "acceptable for water quality and
  detention" and, two lines on, "not typically accepted for detention
  purposes" (`rainwater_detention_conflict`).
* § 3.5.2 prints k = (i × 24) / 24, which is just i (`k_formula_is_identity`);
  inches per hour to feet per day needs / 12.
* Table 6 wants a standpipe of "min. 6" PVC"; § 3.5.5 allows 4 to 6 inches
  (`standpipe_diameter_conflict`).
* § 3.2.1 limits the flow path to a filter strip over impervious cover to 75
  ft; Appendix A (Table 1.4) allows 150 ft across pavement (`flow_path_conflict`).
* § 2.4: a one-acre single-family project is both "one acre or larger" and
  "one acre or less" (`one_acre_both`).
* Table 3: HCFCD's reductions stop at 0.35 ac-ft/acre; HCPID-AED's have no
  stated floor (`hcpid_no_floor`).
* Table 4's three bands cover every size exactly once (`table4_partition`).
* Table 10 is consistent with Table 8 and its own note: 100-year depths at
  most 4 ft, 10-year at most 3 ft, deeper toward the curb (`table10_consistent`),
  but its 6:1 and 5:1 rows are flatter than Table 8's 4:1 maximum only if
  "maximum side slope 4:1" means steepest (`table10_slopes_flatter`).

This is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.EnvironmentLid

open TxLaw.Rules

/-! ## 1. Types -/

/-- The IMPs of Table 1 and § 3. -/
inductive IMP where
  /-- § 3.5: vegetated depressions with engineered soil media (cells, rain
  gardens; bioswales are the linear form). -/
  | bioretention
  /-- § 3.3: broad, shallow channels conveying and filtering runoff. -/
  | vegetatedSwale
  /-- § 3.2: a band of dense vegetation between a pollution source and a receiving water or conveyance. -/
  | filterStrip
  /-- § 3.6: load-bearing surfaces passing water to a reservoir sub-grade. -/
  | permeablePavement
  /-- § 3.7: bioretention in a concrete box fed by a storm drain inlet. -/
  | treeBox
  /-- § 3.8: flow-through planters, bioretention in concrete structures. -/
  | planter
  /-- § 3.9: a vegetated roofing system. -/
  | greenRoof
  /-- § 3.1: disconnection of roof runoff and impervious surfaces (encouraged). -/
  | disconnection
  | soilAmendment
  /-- § 3.4: cisterns, rain barrels and underground storage capturing roof runoff. -/
  | rainwaterHarvesting
  deriving DecidableEq, Repr

/-- The three credits of Table 1. -/
inductive Credit where
  | quality | detention | timeOfConcentration
  deriving DecidableEq, Repr

/-- Agencies. -/
inductive Agency where
  | HCFCD | HCPID_AED
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Part I: background and planning -/

/-- Background: the criteria apply to a project "choosing to incorporate LID
practices" to satisfy county or HCFCD requirements; conventional projects
need not follow them. -/
def criteriaApply (choosesLID : Bool) : Bool := choosesLID

/-- Background: an update issued in the interim period affects every
development that has not yet had its pre-project meeting. -/
def updateApplies (hadPreProjectMeeting : Bool) : Bool := !hadPreProjectMeeting

/-- Background: the criteria are interim "for at least three years after the
date of adoption" (April 19, 2011). Years. -/
def interimYears : Nat := 3

/-- Background: final approval of LID gives HCPID-AED, HCFCD or a precinct no
maintenance responsibility "unless specifically agreed to otherwise". -/
def countyMaintains (specificAgreement : Bool) : Bool := specificAgreement

/-- §§ 1.1, 1.1.1: the LID site planning steps, in order — integrating
hydrology begins by identifying sensitive areas and defining the development
envelope. -/
inductive PlanningStep where
  | identifySensitiveAreas | defineEnvelope | minimizeImpervious | disconnectImpervious
  | breakUpWithIMPs
  deriving DecidableEq, Repr

def planningSteps : List PlanningStep :=
  [.identifySensitiveAreas, .defineEnvelope, .minimizeImpervious, .disconnectImpervious, .breakUpWithIMPs]

/-! ### Part II: approval process -/

/-- § 2: the LID "detention" component — temporary storage draining within 72
hours, unless pre-existing conditions are shown to take longer. Hours. -/
def detentionDrainOk (hours : Nat) (preExistingLonger : Option Nat) : Bool :=
  decide (hours ≤ max 72 (preExistingLonger.getD 72))

/-- § 2: a retention feature has no outlet structure and relies on infiltration. -/
def isRetention (hasOutlet : Bool) : Bool := !hasOutlet

/-- § 2.1, Table 1 (rebuilt). Three-mark rows are marked in every column.
Two-mark rows are read as quality and time of concentration, except rainwater
harvesting, whose footnotes (2) and (3) tie its marks to quality and detention.
Permeable pavement's detention mark carries footnote (1): the voids of the
pavement itself do not count (§ 3.6.1). -/
def table1 : IMP → List Credit
  | .bioretention | .vegetatedSwale | .treeBox | .planter => [.quality, .detention, .timeOfConcentration]
  | .permeablePavement => [.quality, .detention, .timeOfConcentration]
  | .filterStrip | .greenRoof | .disconnection | .soilAmendment => [.quality, .timeOfConcentration]
  | .rainwaterHarvesting => [.quality, .detention]

/-- Table 1 note (2): rainwater harvesting earns the quality credit only if the
water is re-used for irrigation or other non-potable uses; note (3): detention
only on commercial sites and non-single-family structures in limited cases. -/
def credited (i : IMP) (c : Credit) (reusedNonPotable commercialOrNonSF : Bool) : Bool :=
  (table1 i).contains c &&
    match i, c with
    | .rainwaterHarvesting, .quality => reusedNonPotable
    | .rainwaterHarvesting, .detention => commercialOrNonSF
    | _, _ => true

/-- § 2.2, Table 2: a pre-project meeting with HCPID-AED and HCFCD is mandatory
for any project using LID IMPs; minutes describing the LID processes are
submitted for approval; approvals are valid two years and not transferable. -/
def preProjectApprovalValid (meetingHeld minutesApproved : Bool) (monthsSince : Nat) (sameHolder : Bool) :
    Bool :=
  meetingHeld && minutesApproved && decide (monthsSince ≤ 24) && sameHolder

/-- § 2.2: what consultants bring to the meeting. -/
inductive MeetingItem where
  | lidPracticesWithSchematics | topographicExhibits | designGuideReferences
  deriving DecidableEq, Repr

/-- § 2.2: once the conditions are defined at the meeting, later submittals
following them are not variances. -/
def isVariance (followsMeetingConditions : Bool) : Bool := !followsMeetingConditions

/-- § 2.3, Table 3: the minimum detention rate under HCFCD, hundredths of an
acre-foot per acre. 0.55 normally; with approved LID reductions, never below 0.35. -/
def hcfcdMinRate (approvedReduction : Option Nat) : Nat :=
  match approvedReduction with
  | none => 55
  | some r => max 35 r

/-- Where an HCPID-AED project outfalls. -/
inductive Outfall where
  | roadsideDitch | stormSewer
  deriving DecidableEq, Repr

/-- § 2.3, Table 3 (HCPID-AED): 0.55 into a county roadside ditch; 50% of the
Infrastructure Regulations § 6.03.2 rate into a county storm sewer (that rate is
a parameter); reductions by approved methodology, with no stated floor. -/
def hcpidMinRate (o : Outfall) (infraRate : Nat) (approvedReduction : Option Nat) : Nat :=
  match approvedReduction with
  | some r => r
  | none =>
    match o with
    | .roadsideDitch => 55
    | .stormSewer => infraRate / 2

/-- Table 3: the post-project peak may not exceed the pre-project peak. -/
def peakFlowOk (pre post : Nat) : Bool := decide (post ≤ pre)

/-- Table 3: engineered soil void-space calculations carry a safety factor of
1.25: the credited volume is the computed volume / 1.25. -/
def creditedVoidVolume (computed : Nat) : Nat := computed * 100 / 125

/-- Table 3: only the drainage area covered by a maintenance agreement is
eligible, and the practices must be pre-approved at the meeting. -/
def areaEligible (maintenanceAgreement preApproved : Bool) : Bool := maintenanceAgreement && preApproved

/-- Table 3: developments in a regulatory floodplain also follow the floodplain regulations. -/
def floodplainRulesApply (inFloodplain : Bool) : Bool := inFloodplain

/-- § 2.3.1, Table 4: the analysis band by site size, hundredths of an acre. -/
inductive Band where
  /-- Site ≤ 10 acres: Rational Method, TR-55 for tc, end-of-pipe comparison or 0.55 ac-ft/ac. -/
  | small
  /-- 10 < site < 640: PCPM hydrologic method, routing may be required, end-of-pipe. -/
  | medium
  /-- Site ≥ 640: detailed routing required, analysis at end-of-pipe and critical downstream points. -/
  | large
  deriving DecidableEq, Repr

def band (acres : Nat) : Band :=
  if acres ≤ 10_00 then .small else if acres < 640_00 then .medium else .large

/-- Table 4: detailed routing is required only for the large band. -/
def routingRequired : Band → Bool
  | .large => true
  | _ => false

/-- Table 4: all bands show no adverse impact for the 2-, 10- and 100-year events. -/
def eventsChecked (_ : Band) : List Nat := [2, 10, 100]

/-- § 2.3.1: pre- and post-project analyses must use identical methods. -/
def analysesConsistent (preMethod postMethod : String) : Bool := preMethod == postMethod

/-- § 2.4, Table 5: an LID project of one acre or more (or part of a larger
common plan exceeding one acre) needs a SWQ Permit and a SWQMP treating the
first inch of runoff; single-family projects of one acre or less are exempt. -/
def swqPermitRequired (acres : Nat) (largerPlanOverOneAcre singleFamily : Bool) : Bool :=
  (decide (acres ≥ 1_00) || largerPlanOverOneAcre) && !(singleFamily && decide (acres ≤ 1_00))

/-- § 2.4: the two tests separately. -/
def reachedBySize (acres : Nat) : Bool := decide (acres ≥ 1_00)
def sfExemption (acres : Nat) (singleFamily : Bool) : Bool := singleFamily && decide (acres ≤ 1_00)

/-- Table 5: the treatment depth, inches. -/
def treatmentDepthInches : Nat := 1

/-! ### § 3: IMP requirements -/

/-- § 3.2.1: the longest flow path to a filter strip without dissipaters or
spreaders — 75 ft over impervious, 150 ft over pervious cover. -/
def lidMaxFlowPath (impervious : Bool) : Nat := if impervious then 75 else 150

/-- Appendix A, Table 1.4 (for comparison): 150 ft across a paved area. -/
def appendixAMaxPavedPath : Nat := 150

/-- § 3.3.1: bottom and sides vegetated; ponding not over 24 hours unless a
longer time matches the existing hydrograph; safety evaluated. -/
def swaleOk (vegetated : Bool) (pondingHours : Nat) (existingLonger : Option Nat) (safetyEvaluated : Bool) :
    Bool :=
  vegetated && decide (pondingHours ≤ max 24 (existingLonger.getD 24)) && safetyEvaluated

/-- § 3.4.1, first line: "Acceptable for water quality and detention on the
commercial site or non-single family residential structures." -/
def rainwaterDetention_line1 (commercialOrNonSF : Bool) : Bool := commercialOrNonSF

/-- § 3.4.1, last line: "Not typically accepted for detention purposes." -/
def rainwaterDetention_line4 (_commercialOrNonSF : Bool) : Bool := false

/-- § 3.4.1: a water budget showing volume for detention, and storage sized for
multiple rain events. -/
def rainwaterDesignOk (waterBudget multipleEvents : Bool) : Bool := waterBudget && multipleEvents

/-- § 3.5.1, Table 6: components and whether each is required. -/
inductive Component where
  | geotextileFabric | engineeredSoil | vegetation | bridgingAggregate | aggregate | underdrain
  | standpipe | positiveOverflow | storageChamber | outfallStructure | surfacePonding
  deriving DecidableEq, Repr

/-- Table 6: required components. The underdrain is required "unless in situ
soils are proven viable for direct infiltration"; storage chambers are not required. -/
def componentRequired (c : Component) (insituViable : Bool) : Bool :=
  match c with
  | .storageChamber => false
  | .underdrain => !insituViable
  | _ => true

/-- Table 6: ponding at most 2 ft in the 2-year and 4 ft in the 100-year event
(tenths of a foot), for no more than 24 hours. -/
def pondingOk (depth2yr depth100yr hours : Nat) : Bool :=
  decide (depth2yr ≤ 20) && decide (depth100yr ≤ 40) && decide (hours ≤ 24)

/-- Table 6: standpipes at both ends, every bend, and at 50 ft intervals if the
run exceeds 100 ft. Count for a straight run of `len` feet with `bends`. -/
def standpipesRequired (len bends : Nat) : Nat :=
  2 + bends + (if len > 100 then (len - 1) / 50 else 0)

/-- Table 6: standpipe "min. 6" PVC" (inches). -/
def standpipeOk_table6 (diameter : Nat) : Bool := decide (diameter ≥ 6)

/-- § 3.5.5: "rigid, non-perforated PVC pipe, 4 -6 inches in diameter". -/
def standpipeOk_355 (diameter : Nat) : Bool := decide (4 ≤ diameter) && decide (diameter ≤ 6)

/-- § 3.5.5: the cleanout standpipe is at the upper end, capped above the
maximum ponding level with a screw or flange cover. -/
def standpipePlacementOk (upperEnd cappedAbovePonding screwOrFlange : Bool) : Bool :=
  upperEnd && cappedAbovePonding && screwOrFlange

/-- § 3.5.2: water quality volume, cubic feet: Vwq = (P / 12) × A with P = 1
inch and A in square feet. -/
def vwq (p a : Float) : Float := p / 12.0 * a

/-- § 3.5.2 as printed: k = (i × 24) / 24. -/
def kPrinted (i : Nat) : Nat := i * 24 / 24

/-- What a feet-per-day coefficient would be: i × 24 / 12, i in inches per hour. -/
def kFeetPerDay (i : Float) : Float := i * 24.0 / 12.0

/-- § 3.5.2: Af = Vwq × Df / [k (H + Df) Tf]. -/
def requiredArea (vwq df k h tf : Float) : Float := vwq * df / (k * (h + df) * tf)

/-- § 3.5.3: the design infiltration rate keeps a safety factor of 2 over the
rate needed to treat the first inch: tested ≥ 2 × required (inches per hour). -/
def infiltrationOk (required tested : Nat) : Bool := decide (tested ≥ 2 * required)

/-- § 3.5.3: supplier certificate on delivery and an in situ infiltrometer test
after placement (Appendix B); fabric separation between media and underdrain
aggregate is avoided in favour of a bridging layer. -/
def mediaQCOk (supplierCertificate insituTestPassed fabricSeparation : Bool) : Bool :=
  supplierCertificate && insituTestPassed && !fabricSeparation

/-- § 3.5.4: the underdrain's total opening area exceeds the expected flow
capacity of the underdrain; washed aggregate ½"–1½" (eighths of an inch);
holes at least ¼" (eighths). The orifice equation itself is missing from the
text (its variables are listed, two with "units??"); the comparison is in
whatever flow units the designer uses, with blockage factor 2. -/
def underdrainOk (openingCapacity pipeCapacity aggMin aggMax hole : Nat) : Bool :=
  decide (openingCapacity > 2 * pipeCapacity) && decide (4 ≤ aggMin) && decide (aggMax ≤ 12) &&
    decide (hole ≥ 2)

/-- § 3.5.6: the two positive overflow options. -/
inductive Overflow where
  | domedRiser | slopedGrateInlet
  deriving DecidableEq, Repr

/-- § 3.6.1: where permeable pavement may go. -/
inductive Location where
  | parking | drivewayApron | publicStreet | walkway | other
  deriving DecidableEq, Repr

/-- § 3.6.1: underdrain or subsurface system draining the surface within 24
hours; storage beneath requires a liner; not on driveway aprons or public
streets; the pavement's own voids are not detention. -/
def permeableOk (loc : Location) (drainHours : Nat) (storageBeneath liner countsVoids : Bool) : Bool :=
  loc != .drivewayApron && loc != .publicStreet && decide (drainHours ≤ 24) &&
    (!storageBeneath || liner) && !countsVoids

/-- §§ 3.7.1, 3.8.1: tree boxes and planters pond at most 24 inches and drain
within 24 hours, with an underdrain; tree boxes count at most 75% of void
space for detention; planters near buildings are waterproofed; pre-made
systems follow the manufacturer. -/
def treeBoxOk (pondingInches drainHours : Nat) (underdrain : Bool) (voidPctCounted : Nat) : Bool :=
  decide (pondingInches ≤ 24) && decide (drainHours ≤ 24) && underdrain && decide (voidPctCounted ≤ 75)

def planterOk (pondingInches drainHours : Nat) (underdrain nearBuilding waterproofed : Bool) : Bool :=
  decide (pondingInches ≤ 24) && decide (drainHours ≤ 24) && underdrain && (!nearBuilding || waterproofed)

/-- § 3.9.1: a green roof is acceptable water quality treatment on a commercial
site or non-single-family structure. -/
def greenRoofQuality (commercialOrNonSF : Bool) : Bool := commercialOrNonSF

/-! ### § 4: project types -/

/-- § 4.1.1, Table 7: a roadway LID design. -/
structure Roadway where
  perviousPavementRoadway : Bool
  /-- Inside the right of way (MTFP ROW 100 ft) or a dedicated easement. -/
  withinROWOrEasement : Bool
  offSiteMitigation : Bool
  beneathTravelLanes : Bool
  maintenanceIntensive : Bool
  safeConveyance100yr : Bool
  /-- Inches. -/
  culvert : Nat
  restrictor : Option Nat
  constructionManagementAddressed : Bool
  deriving DecidableEq, Repr

def roadwayOk (r : Roadway) : Bool :=
  !r.perviousPavementRoadway && r.withinROWOrEasement && !r.offSiteMitigation && !r.beneathTravelLanes &&
    !r.maintenanceIntensive && r.safeConveyance100yr && decide (r.culvert ≥ 18) &&
    r.restrictor.all (· ≥ 6) && r.constructionManagementAddressed

/-- § 4.1.2, Table 8: a roadway swale design. -/
structure RoadSwale where
  overflowForExtremeEvent : Bool
  /-- Crossover depression, inches; and whether at a major thoroughfare intersection. -/
  crossoverDepression : Nat
  atMajorIntersection : Bool
  /-- Inflow inlet drop into a bioswale, inches. -/
  inletDrop : Nat
  isBioswale : Bool
  /-- Side slope, horizontal per vertical, and County Engineer approval of steeper. -/
  sideSlope : Nat
  steeperApproved : Bool
  /-- Tenths of a foot. -/
  depth2yr : Nat
  depth100yr : Nat
  laneEachWayPassable : Bool
  pondingHours : Nat
  culvert : Nat
  restrictor : Option Nat
  deriving DecidableEq, Repr

/-- Table 8. "Maximum side slope at 4:1" is read as: no steeper than 4H:1V. -/
def roadSwaleOk (s : RoadSwale) : Bool :=
  s.overflowForExtremeEvent && (s.crossoverDepression == 0 || (decide (s.crossoverDepression ≤ 6) &&
    !s.atMajorIntersection)) && (!s.isBioswale || s.inletDrop ≥ 3) &&
    (decide (s.sideSlope ≥ 4) || s.steeperApproved) && decide (s.depth2yr ≤ 20) &&
    decide (s.depth100yr ≤ 40) && s.laneEachWayPassable && decide (s.pondingHours ≤ 24) &&
    decide (s.culvert ≥ 18) && s.restrictor.all (· ≥ 6)

/-- Table 8: a vegetated swale alone never meets the first-inch quality rule. -/
def swaleAloneMeetsQuality : Bool := false

/-- § 4.1.3, Table 9: the engineered soil's actual design capacity — 30"/hr
with a safety factor of 2. -/
def bioswaleSoilDesignRate : Nat := 30 * 2

/-- Table 9: failing the in situ test means removal and replacement of the media. -/
def mediaMustBeReplaced (insituRate : Nat) : Bool := decide (insituRate < 30)

/-- Table 9: mulch only aged, shredded hardwood bark, in limited biofiltration areas. -/
def mulchOk (agedShreddedHardwood limitedArea : Bool) : Bool := agedShreddedHardwood && limitedArea

/-- § 4.1.4, Table 10 (rebuilt from "6:12.52.22.05:13.02.72.54:13.73.43.0"):
side slope, maximum depth from top of curb, maximum 100-year depth, maximum
10-year depth — tenths of a foot, for a 30 ft median. -/
def table10 : List (Nat × Nat × Nat × Nat) :=
  [(6, 25, 22, 20), (5, 30, 27, 25), (4, 37, 34, 30)]

/-- Table 10 note: 100-year depth at most 4 ft with a lane passable; up to the
10-year, below the gutter line, at most 3 ft. -/
def table10RowOk (row : Nat × Nat × Nat × Nat) : Bool :=
  let (_, curb, d100, d10) := row
  decide (d100 ≤ 40) && decide (d10 ≤ 30) && decide (d10 ≤ d100) && decide (d100 ≤ curb)

/-- § 4.2.1: on a commercial site with no publicly owned facilities, the
owner maintains the LID practices as the SWQMP dictates. -/
def commercialMaintainer (publicFacilities : Bool) : String :=
  if publicFacilities then "per agreement" else "property owner"

/-- § 4.3.1: in residential subdivisions all LID IMPs are in a public ROW or
easement maintained by a governmental entity (e.g. a MUD). -/
def residentialLocationOk (inPublicROWOrEasement govMaintained : Bool) : Bool :=
  inPublicROWOrEasement && govMaintained

/-- § 4.3.2: the governmental entity files a Maintenance Declaration in the
real property records and the file number goes on the plat notes. -/
def declarationOk (filed fileNumberOnPlat : Bool) : Bool := filed && fileNumberOnPlat

/-- § 4.3.3: deviations from pavement width and geometry need discussion at the
pre-project meeting and HCPID approval. -/
def pavementDeviationOk (discussed approved : Bool) : Bool := discussed && approved

/-- § 4.3.4: detention in roadside ditches only if the ditch and adjacent
drainage are maintained by a governmental entity other than Harris County. -/
def ditchDetentionAllowed (maintainedByOtherGov : Bool) : Bool := maintainedByOtherGov

/-! ## 3. Statements and proofs -/

/-- Conventional projects are not bound by the criteria. -/
theorem conventional_not_bound : criteriaApply false = false := rfl

/-- Approval is no maintenance burden on the county without an agreement. -/
theorem no_county_maintenance : countyMaintains false = false := rfl

/-- § 2: 72 hours is the detention drain goal unless the site took longer before. -/
example : detentionDrainOk 72 none = true ∧ detentionDrainOk 80 none = false ∧
    detentionDrainOk 80 (some 96) = true := by decide

/-- Every IMP earns the quality credit in Table 1 (as rebuilt). -/
theorem all_quality (i : IMP) : (table1 i).contains .quality = true := by cases i <;> rfl

/-- Rainwater stored for potable use earns no quality credit (note 2). -/
example : credited .rainwaterHarvesting .quality false true = false := rfl

/-- § 2.2: approvals lapse after two years and do not pass to a buyer. -/
example : preProjectApprovalValid true true 25 true = false ∧ preProjectApprovalValid true true 12 false = false :=
  by decide

/-- HCFCD reductions never go below 0.35 ac-ft per acre. -/
theorem hcfcd_floor (r : Option Nat) : 35 ≤ hcfcdMinRate r := by
  cases r <;> simp [hcfcdMinRate, Nat.le_max_left]

/-- **No floor for HCPID-AED.** An approved reduction to 0.20 stands under
HCPID-AED; under HCFCD it is raised to 0.35. -/
theorem hcpid_no_floor : hcpidMinRate .roadsideDitch 0 (some 20) = 20 ∧ hcfcdMinRate (some 20) = 35 := by
  decide

/-- Into a storm sewer, HCPID-AED requires half the Infrastructure rate. -/
example : hcpidMinRate .stormSewer 70 none = 35 := rfl

/-- The 1.25 safety factor: 1,000 ft³ of computed voids credit 800. -/
example : creditedVoidVolume 1000 = 800 := rfl

/-- **Table 4 partitions every site.** -/
theorem table4_partition (a : Nat) :
    (band a = .small ↔ a ≤ 10_00) ∧ (band a = .medium ↔ 10_00 < a ∧ a < 640_00) ∧
      (band a = .large ↔ 640_00 ≤ a) := by
  unfold band
  split <;> (try split) <;> simp <;> omega

/-- Exactly 640 acres needs detailed routing; 639.99 does not. -/
example : routingRequired (band 640_00) = true ∧ routingRequired (band 639_99) = false := by decide

/-- **One acre, both rules.** A one-acre single-family project is "one acre or
larger" and also "one acre or less"; the exemption is applied. -/
theorem one_acre_both : reachedBySize 1_00 = true ∧ sfExemption 1_00 true = true ∧
    swqPermitRequired 1_00 false true = false ∧ swqPermitRequired 1_00 false false = true := by decide

/-- **75 or 150 feet across pavement.** -/
theorem flow_path_conflict : lidMaxFlowPath true = 75 ∧ appendixAMaxPavedPath = 150 := ⟨rfl, rfl⟩

/-- **Rainwater detention: yes and no.** On a commercial site line 1 of § 3.4.1
accepts it for detention; line 4 does not. -/
theorem rainwater_detention_conflict : rainwaterDetention_line1 true = true ∧ rainwaterDetention_line4 true = false :=
  ⟨rfl, rfl⟩

/-- **The printed k is just i.** -/
theorem k_formula_is_identity (i : Nat) : kPrinted i = i := by
  simp [kPrinted]

-- With the feet-per-day reading, 2 in/hr is 4 ft/day.
#guard kFeetPerDay 2.0 == 4.0

-- A 10,000 ft² drainage area gives 833 ft³ of water quality volume; with 2 ft
-- of media, 1 ft of ponding, k = 4 ft/day and a 1-day drawdown, 139 ft² of media.
#guard let v := vwq 1.0 10000.0; let a := requiredArea v 2.0 4.0 1.0 1.0; 833.0 < v && v < 834.0 && 138.0 < a && a < 140.0

/-- Table 6: the underdrain may be dropped only where in situ soils infiltrate. -/
example : componentRequired .underdrain true = false ∧ componentRequired .underdrain false = true := by decide

/-- **Standpipe diameter.** A 4-inch pipe meets § 3.5.5 and fails Table 6. -/
theorem standpipe_diameter_conflict : standpipeOk_355 4 = true ∧ standpipeOk_table6 4 = false := by decide

/-- A 200 ft straight cell needs 5 standpipes (ends plus 50, 100, 150 ft... the
end at 200 counted once); a 100 ft cell needs only the two ends. -/
example : standpipesRequired 200 0 = 5 ∧ standpipesRequired 100 0 = 2 := by decide

/-- Table 6: ponding 2.1 ft in the 2-year event fails. -/
example : pondingOk 21 30 10 = false ∧ pondingOk 20 40 24 = true := by decide

/-- § 3.5.3: a 60 in/hr test meets a 30 in/hr need; 59 does not. -/
example : infiltrationOk 30 60 = true ∧ infiltrationOk 30 59 = false := by decide

/-- § 3.6.1: never on a public street. -/
theorem no_permeable_street (h : Nat) (a b c : Bool) : permeableOk .publicStreet h a b c = false := by
  simp [permeableOk]

/-- § 3.7.1: counting 80% of tree box voids is too much. -/
example : treeBoxOk 24 24 true 80 = false ∧ treeBoxOk 24 24 true 75 = true := by decide

/-- Table 7: a 15-inch culvert fails. -/
example : roadwayOk { perviousPavementRoadway := false, withinROWOrEasement := true, offSiteMitigation := false, beneathTravelLanes := false, maintenanceIntensive := false, safeConveyance100yr := true, culvert := 15, restrictor := none, constructionManagementAddressed := true } = false := by decide

/-- Table 9: the 60 in/hr design rate. -/
theorem bioswale_rate : bioswaleSoilDesignRate = 60 := rfl

/-- **Table 10 is consistent** with its note and Table 8 depth limits. -/
theorem table10_consistent : table10.all table10RowOk = true := by decide

/-- Flatter slopes give shallower depths in Table 10. -/
theorem table10_monotone : table10.map (fun r => r.2.1) = [25, 30, 37] := rfl

/-- Table 10's slopes are all 4:1 or flatter, so they satisfy Table 8 under the
"no steeper than" reading. -/
theorem table10_slopes_flatter : table10.all (fun r => decide (r.1 ≥ 4)) = true := by decide

/-- § 4.3.4: no detention in a county-maintained roadside ditch. -/
theorem no_county_ditch_detention : ditchDetentionAllowed false = false := rfl

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(36, "Background_Low_Impact_Development_And_Green_Infrastructure"),
   (36, "1.1_LID_Site_Planning_Concepts"), (36, "1.1.1_Using_Hydrology_As_The_Integrating_Framework"),
   (36, "2_Approval_Process_And_LID-Based_Project_Criteria"), (36, "2.1_Acceptable_LID_Practices"),
   (36, "2.2_Pre-Project_Meeting_Requirements"), (36, "2.3_Detention_And_Hydrograph_Requirements"),
   (36, "2.3.1_Threshold_Acreages_And_Analysis_Methodologies_Requirements"),
   (36, "2.4_Storm_Water_Quality_Treatment"), (36, "3.1_Disconnection_Of_Roof_Runoff_And_Impervious_Surfaces"),
   (36, "3.2_Vegetated_Filter_Strip"), (36, "3.2.1_Requirements"), (36, "3.3_Vegetated_Swale"),
   (36, "3.3.1_Requirements"), (36, "3.4_Rainwater_Harvesting"), (36, "3.4.1_Requirements"),
   (36, "3.5_Bioretention_Systems"), (36, "3.5.1_Requirements"), (36, "3.5.2_Sizing_A_Bioretention_System"),
   (36, "3.5.3_Engineered_Soil_Media"), (36, "3.5.4_Underdrain"), (36, "3.5.5_Observation/Cleanout_Standpipe"),
   (36, "3.5.6_Positive_Overflow"), (36, "3.6_Permeable_Pavement"), (36, "3.6.1_Requirements"),
   (36, "3.7_Tree_Box_Filter"), (36, "3.7.1_Requirements"), (36, "3.8_Storm_Water_Planter_Box"),
   (36, "3.8.1_Requirements"), (36, "3.9_Green_Roof"), (36, "3.9.1_Requirements"),
   (36, "4.1.1_General_Roadway_Criteria_For_Public_Streets"), (36, "4.1.2_Criteria_For_Vegetated_Swales_In_Roadways"),
   (36, "4.1.3_Criteria_For_Bioswales_In_Roadways"), (36, "4.1.4_Swale_Slope-Depth_Ratios:_Based_On_A_30'_Median"),
   (36, "4.2.1_Location_And_Maintenance_Of_LID_IMPs"), (36, "4.3.1_Location_And_Maintenance_Of_LID_IMPs"),
   (36, "4.3.2_Maintenance_Declarations"), (36, "4.3.3_Pavement_Width"), (36, "4.3.4_Detention_In_Roadside_Ditches")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.EnvironmentLid
