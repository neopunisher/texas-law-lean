import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 36, Appendix A: minimum design criteria for five BMPs

*Minimum Design Criteria for Implementation of Certain Best Management
Practices for Storm Water Runoff Treatment Options* (2001 edition), which Part
B § 2.02(a) makes part of every SWQMP that uses one of its BMPs: grass swales
(HC01.10), vegetated filter strips (HC01.20), wet ponds (HC01.30), dry
detention basins (HC01.40) and storm water treatment wetlands (HC01.50), with
sizing tables 1.1–1.7, sample calculations, maintenance, and the four design
check lists. Written from the text in `data/derived/harris/text.jsonl`.

**Tables arrive flattened.** Each table has been rebuilt row by row; the
reconstruction is written next to it. Where cells ran together ("PlugJuncus
torreyi", "<602060 to 8025…", "612 months", "0.240.40") the split chosen is
stated. The orifice equation of the wet-pond sample and of the underdrain is
missing from the text ("Using the following equation from Guidance Manual Page
4-38:" is followed by nothing) and is not modelled.

**Units.** Slopes in *hundredths of a percent* (0.1% = `10`, 2% = `200`);
velocities in *hundredths of a foot per second* (1.5 ft/s = `150`); depths of
flow and grass heights in *tenths of an inch*; pond depths and widths in
*tenths of a foot*; lengths in feet; drainage areas in *hundredths of an acre*;
volumes in cubic feet; times in seconds, hours or days as named; side slopes as
the horizontal run per unit rise (3H:1V = `3`). Manning's equation, with
fractional powers, is computed in `Float` and checked with `#guard`.

Findings stated as theorems:
* A swale draining exactly 10 acres is allowed by the application text ("10
  acres or less") and not by Table 1.1 ("less than 10") (`swale_ten_acre_conflict`);
  a 2% slope likewise (`swale_two_percent_conflict`).
* The swale check list allows Manning's n of 0.24 to 0.40; the text says "shall
  be 0.24" (`manning_range_conflict`); the check lists' 12-week self-inspection
  is looser than the "at least monthly" of the maintenance text (`twelve_weeks_vs_monthly`).
* Filter strip width at a flow path of exactly 60 ft: 20 ft by Table 1.4, 25 ft
  by Table 1.3's "60 to 80" row (`filter_strip_60ft_conflict`); Table 1.3's rows
  overlap at 80, 100, 120 and 140 ft (`table13_rows_overlap`).
* The wet pond check list's main pool depth (4–6 ft) and Table 1.5 (3–6 ft)
  disagree (`wet_pond_depth_conflict`); the wet-pond sample's main pool of 0.66
  acre-ft is the rounded 0.83 × 0.8, not the 0.67 of the exact volume
  (`main_pool_rounding`); the stated 0.021 cfs per acre release rate checks out
  (`release_rate_checks`).
* The wetland depth distribution sums to 100% but leaves depths between 2 and
  3 ft unassigned and overlaps above 3 ft (`wetland_depth_gap_and_overlap`); the
  wetland section cites "Table 1.5" for its own criteria, which are Table 1.7
  (`wetland_table_cross_reference`); the dry detention check list's footnote 1
  speaks of filter strips (the `#guard` after `treatment_not_mitigation`).

This is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.EnvironmentBmpDesign

open TxLaw.Rules

/-! ## 1. Types -/

/-- Appendix A, "Organization": the five BMPs and their identifier codes. -/
inductive Bmp where
  /-- HC01.10: grass-lined earthen channels with low slopes, velocities and depths. -/
  | grassSwale
  /-- HC01.20: a vegetative structural control treating sheet flow. -/
  | filterStrip
  /-- HC01.30: a constructed facility retaining a permanent pool. -/
  | wetPond
  /-- HC01.40: temporarily detains runoff and releases it slowly; dry between storms. -/
  | dryDetention
  /-- HC01.50: constructed shallow ponds modelled on natural wetlands, needing active management. -/
  | wetland
  deriving DecidableEq, Repr

def Bmp.code : Bmp → String
  | .grassSwale => "HC01.10" | .filterStrip => "HC01.20" | .wetPond => "HC01.30"
  | .dryDetention => "HC01.40" | .wetland => "HC01.50"

def allBmps : List Bmp := [.grassSwale, .filterStrip, .wetPond, .dryDetention, .wetland]

/-- Organization: other BMPs "may be acceptable on a case-by-case basis". -/
def acceptable (b : Option Bmp) (caseByCaseApproved : Bool) : Bool :=
  b.isSome || caseByCaseApproved

/-- Footnote 1 of Tables 1.1, 1.4, 1.5, 1.6 and 1.7: the easement or restricted
reserve dedication references the permit number and the public entity holding
the plan, and the plan includes the maintenance schedule and frequency. -/
def dedicationOk (referencesPermitNumber namesEntity planHasSchedule : Bool) : Bool :=
  referencesPermitNumber && namesEntity && planHasSchedule

/-! ## 2. The text, clause by clause -/

/-! ### HC01.10 Grass swales -/

/-- Design Criteria: the design intensity, "0.27-inch per hour", in hundredths. -/
def designIntensity : Nat := 27

/-- Design Criteria / Sizing Procedure: the rational formula Q = CIA. `c` in
hundredths, `i` in hundredths of an inch per hour, `a` in whole acres; the
result in ten-thousandths of a cubic foot per second (1 acre-inch/hour ≈ 1 cfs). -/
def rationalQ (c i a : Nat) : Nat := c * i * a

/-- Application and Limitations: stand-alone for areas "10 acres or less";
larger areas only in combination with other BMPs. Area in hundredths of an acre. -/
def swaleStandAlone_text (area : Nat) : Bool := decide (area ≤ 10_00)

/-- Table 1.1: contributing drainage area "Less than 10 acres". -/
def swaleArea_table (area : Nat) : Bool := decide (area < 10_00)

/-- Design Criteria: slope "shall not exceed two percent and the minimum slope
shall be 0.1 percent". Hundredths of a percent. -/
def swaleSlope_text (s : Nat) : Bool := decide (10 ≤ s) && decide (s ≤ 200)

/-- Table 1.1: "Less than 2% with a minimum of 0.1%". -/
def swaleSlope_table (s : Nat) : Bool := decide (10 ≤ s) && decide (s < 200)

/-- Design Criteria and Table 1.1: depth of flow "three inches or half the
height of the grass, which ever is less". Tenths of an inch. -/
def swaleMaxDepth (grassHeight : Nat) : Nat := min 30 (grassHeight / 2)

/-- Maintenance: a maximum grass height of 6 inches (tenths). -/
def maxGrassHeight : Nat := 60

/-- Sizing Procedure: L = V × t with t = 300 s; the minimum length is 50 ft.
`v` in hundredths of a ft/s; result in feet (rounded up). -/
def swaleMinLength (v : Nat) : Nat := max 50 ((v * 300 + 99) / 100)

/-- A swale design (Design Criteria, Sizing Procedure, Table 1.1). -/
structure Swale where
  /-- Hundredths of an acre. -/
  area : Nat
  /-- Hundredths of a percent. -/
  slope : Nat
  /-- Check dams used to reach the slope where the site would not allow it. -/
  checkDams : Bool := false
  /-- Hundredths of a ft/s. -/
  velocity : Nat
  /-- Tenths of an inch. -/
  depth : Nat
  grassHeight : Nat
  /-- Feet. -/
  length : Nat
  /-- Horizontal per vertical. -/
  sideSlope : Nat
  /-- Manning's n in hundredths. -/
  manningN : Nat := 24
  /-- Sheet flow achieved, or a flow spreader installed (Figure 1-A). -/
  sheetFlowOrSpreader : Bool := true
  /-- Erosion prevention at the discharge. -/
  outletProtected : Bool := true
  /-- Table 1.1 note 1: a swale for water quality "CANNOT be used for drainage
  conveyance". -/
  usedForConveyance : Bool := false
  deriving DecidableEq, Repr

/-- Grass swale criteria as written in the Design Criteria text (area per
Application and Limitations). -/
def swaleOk_text (s : Swale) : Bool :=
  swaleStandAlone_text s.area && swaleSlope_text s.slope && decide (s.velocity ≤ 150) &&
    decide (s.depth ≤ swaleMaxDepth s.grassHeight) && decide (s.grassHeight ≤ maxGrassHeight) &&
    decide (s.length ≥ swaleMinLength s.velocity) && decide (s.sideSlope ≥ 3) &&
    s.manningN == 24 && s.sheetFlowOrSpreader && s.outletProtected && !s.usedForConveyance

/-- Manning's equation, Q = (1.49/n) A R^(2/3) S^(1/2) (Sizing Procedure). -/
def manningQ (n area hydraulicRadius slope : Float) : Float :=
  1.49 / n * area * Float.pow hydraulicRadius (2.0 / 3.0) * Float.sqrt slope

/-- Sizing Procedure: the approximate bottom width of a trapezoid,
b ≈ Qn / (1.49 d^1.67 S^0.5) − zd (feet, ft³/s, dimensionless). -/
def bottomWidthApprox (q n d s z : Float) : Float :=
  q * n / (1.49 * Float.pow d 1.67 * Float.sqrt s) - z * d

/-- Table 1.2 (rebuilt): scientific name, common name, expected growth height,
method of planting. Two cells ran together in the source: "PlugJuncus torreyi"
is the planting method of *Juncus interior* followed by the next name, and
"SeedBuchloe dactyloides" that of *Sisyrinchium*; footnote 2 ("Tolerate shady
areas") is attached to Cherokee sedge. Heights are text. -/
structure Plant where
  scientific : String
  common : String
  height : String
  planting : String
  deriving DecidableEq, Repr

def table12 : List Plant :=
  [⟨"Carex cherokeensis", "Cherokee sedge", "4 to 6 inches", "Plug"⟩,
   ⟨"Eleocharis macrostachys", "Spikerush", "2 to 4 inches", "Rhizome/plug"⟩,
   ⟨"Eleocharis montevidensis", "Sand spikerush", "2 to 4 inches", "Rhizome/plug"⟩,
   ⟨"Juncus effusus", "Soft rush", "18 inches to 4 feet", "Rhizome/plug"⟩,
   ⟨"Juncus nodatus", "Stout rush", "2 to 4 inches", "Rhizome/plug"⟩,
   ⟨"Juncus interior", "Inland rush", "1 to 3 feet", "Plug"⟩,
   ⟨"Juncus torreyi", "Torrey's rush", "1 to 3 feet", "Plug"⟩,
   ⟨"Sisyrinchium (sp.)", "Blue-eye grass", "Up to 4 inches", "Seed"⟩,
   ⟨"Buchloe dactyloides", "Buffalograss", "2 to 4 inches", "Seed"⟩]

/-- Maintenance: until grass is established, inspect within 24 hours after
each storm of 0.5 inch or more (rain in hundredths of an inch), or daily during
prolonged rain. -/
def swaleInspectionDue (established : Bool) (rain : Nat) : Bool := !established && decide (rain ≥ 50)

/-- Maintenance: once established, checked "at least monthly" — the longest
interval, days (a month read as 31 days). -/
def swaleEstablishedMaxIntervalDays : Nat := 31

/-- Maintenance: sediment removed if growth is inhibited in more than 10% of
the swale area, or sediment blocks distribution and entry. -/
def sedimentRemovalDue (inhibitedPct : Nat) (blocking : Bool) : Bool :=
  decide (inhibitedPct > 10) || blocking

/-! ### HC01.20 Vegetated filter strips -/

/-- Design Criteria: the required width, by the text — 20 ft, plus 5 ft for
each additional 20 ft of flow path, "or fraction thereof", beyond 60 ft. -/
def stripWidth_text (path : Nat) : Nat :=
  if path ≤ 60 then 20 else 20 + 5 * ((path - 60 + 19) / 20)

/-- Design Criteria: the maximum flow path across the paved surface is 150 ft. -/
def maxFlowPath : Nat := 150

/-- Table 1.3 (rebuilt from "<602060 to 802580 to 10030100 to 12035120 to
14040140 to 15045"): `(low, high, width)` with the first row "<60". The rows
share their end points as printed. -/
def table13 : List (Nat × Nat × Nat) :=
  [(0, 59, 20), (60, 80, 25), (80, 100, 30), (100, 120, 35), (120, 140, 40), (140, 150, 45)]

/-- Every width Table 1.3 assigns to a flow path. -/
def table13Widths (path : Nat) : List Nat :=
  table13.filterMap fun (lo, hi, w) => if lo ≤ path && path ≤ hi then some w else none

/-- Table 1.4: "20 feet filter strip width for flow path up to 60 feet". -/
def table14Width (path : Nat) : Nat := stripWidth_text path

/-- A filter strip design (Application, Design Criteria, Table 1.4). -/
structure FilterStrip where
  /-- Hundredths of an acre. -/
  area : Nat
  /-- Hundredths of a percent. -/
  slope : Nat
  /-- Hundredths of a ft/s. -/
  velocity : Nat
  /-- Tenths of an inch. -/
  depth : Nat
  /-- Feet. -/
  flowPath : Nat
  width : Nat
  sheetFlowOrLevelSpreader : Bool
  denseVegetation : Bool
  alongEntireLength : Bool
  deriving DecidableEq, Repr

/-- Table 1.4: slope 0.1% to under 10%, velocity at most 1.0 ft/s, depth at
most 1 inch, flow path at most 150 ft, area under 10 acres; width by the rule;
dense growth along the entire contributing length. -/
def filterStripOk (f : FilterStrip) : Bool :=
  decide (f.area < 10_00) && decide (10 ≤ f.slope) && decide (f.slope < 10_00) &&
    decide (f.velocity ≤ 100) && decide (f.depth ≤ 10) && decide (f.flowPath ≤ maxFlowPath) &&
    decide (f.width ≥ stripWidth_text f.flowPath) && f.sheetFlowOrLevelSpreader &&
    f.denseVegetation && f.alongEntireLength

/-- Maintenance – Filter Strips: "similar to grass swales"; the swale rules are used. -/
def stripInspectionDue (established : Bool) (rain : Nat) : Bool := swaleInspectionDue established rain

/-! ### HC01.30 Wet ponds -/

/-- Permanent Pool Volume, Table 1.5: 0.5 inch of runoff from the drainage
area, cubic feet; area in hundredths of an acre (0.5 in × 43,560 ft² = 1,815 ft³ per acre). -/
def halfInchVolume (area : Nat) : Nat := area * 1815 / 100

/-- Design Criteria Factors: for a basic wet pond the permanent pool is at
least the runoff volume of the water quality design storm. -/
def poolVolumeOk (pool area : Nat) : Bool := decide (pool ≥ halfInchVolume area)

/-- Sediment Forebay: 20% of the permanent pool; main pool the rest. -/
def forebayVolume (pool : Nat) : Nat := pool * 20 / 100

/-- A wet pond design. -/
structure WetPond where
  /-- Hundredths of an acre. -/
  area : Nat
  /-- Cubic feet. -/
  pool : Nat
  forebay : Nat
  /-- Length to width ratio, tenths (3:1 = `30`). -/
  lengthToWidth : Nat
  /-- Permanent pool depth of the open water, tenths of a foot. -/
  depth : Nat
  /-- Forebay depth, tenths of a foot. -/
  forebayDepth : Nat
  allInletsToForebay : Bool
  maintenanceAccess : Bool
  /-- Side slope, horizontal per vertical; concrete ponds have no minimum. -/
  sideSlope : Nat
  concrete : Bool := false
  /-- Bench design: safety bench width, vegetative bench width, feet. -/
  safetyBench : Nat
  vegBench : Nat
  /-- Safety bench slope, hundredths of a percent. -/
  safetyBenchSlope : Nat
  /-- Vegetated shelf area as percent of the pool surface. -/
  vegShelfPct : Nat
  /-- Maximum vegetative bench depth, tenths of a foot. -/
  vegBenchDepth : Nat
  floatablesControl : Bool
  deriving DecidableEq, Repr

/-- Safety Bench / Vegetative Bench: with no vegetative bench, a 10 ft safety
bench at 1–2%; with a combined bench, at least 6 ft safety plus the rest
vegetative; a vegetative bench alone is at least 10 ft wide. -/
def benchOk (p : WetPond) : Bool :=
  if p.vegBench = 0 then decide (p.safetyBench ≥ 10) && decide (100 ≤ p.safetyBenchSlope) &&
    decide (p.safetyBenchSlope ≤ 200)
  else if p.safetyBench = 0 then decide (p.vegBench ≥ 10)
  else decide (p.safetyBench ≥ 6) && decide (p.safetyBench + p.vegBench ≥ 10)

/-- Table 1.5 and the sections behind it. -/
def wetPondOk (p : WetPond) : Bool :=
  poolVolumeOk p.pool p.area && decide (p.forebay * 100 ≥ p.pool * 20) &&
    decide (p.lengthToWidth ≥ 30) && decide (30 ≤ p.depth) && decide (p.depth ≤ 60) &&
    decide (40 ≤ p.forebayDepth) && decide (p.forebayDepth ≤ 60) && p.allInletsToForebay &&
    p.maintenanceAccess && (p.concrete || decide (p.sideSlope ≥ 3)) && benchOk p &&
    decide (20 ≤ p.vegShelfPct) && decide (p.vegShelfPct ≤ 30) && decide (p.vegBenchDepth < 30) &&
    p.floatablesControl

/-- Permanent Pool Depth: depths over 8 ft "are not recommended"; under 2 ft
without vegetation are prone to re-suspension. Tenths of a foot. -/
def depthAdvisory (depth : Nat) (vegetated : Bool) : Bool :=
  decide (depth ≤ 80) && (vegetated || decide (depth ≥ 20))

/-- Permanent Pool Surface Area: recommended at least 1 to 1.5 percent of the
drainage area. Both in the same unit; the lower bound of the range is used. -/
def surfaceAreaRecommended (poolArea drainageArea : Nat) : Bool := decide (poolArea * 100 ≥ drainageArea)

/-- Hydraulic Residence Time: "nationally, a time of two weeks" has been shown
sufficient, days. -/
def nationalHRTDays : Nat := 14

/-- Wet Pond Sizing Procedure: the average release rate assumes the water
quality volume drains in 24 hours — 0.021 cfs per drained acre. In
thousandths of a cfs, per acre: 1,815 ft³ / 86,400 s. -/
def releaseRatePerAcre : Nat := 1815 * 1000 / 86400

/-- Wet Pond Maintenance (and Dry Detention, Wetland Maintenance): the
maintenance plan's minimum contents. -/
inductive MaintItem where
  | inspectionAndDebris | forebaySediment | outletStructures | sedimentDisposal
  | aquaticVegetation | invasivesAndMowing | vegetationAndMowing
  deriving DecidableEq, Repr

def maintenancePlanItems : Bmp → List MaintItem
  | .wetPond => [.inspectionAndDebris, .forebaySediment, .aquaticVegetation, .invasivesAndMowing]
  | .dryDetention => [.inspectionAndDebris, .outletStructures, .sedimentDisposal, .vegetationAndMowing]
  | .wetland => [.inspectionAndDebris, .outletStructures, .sedimentDisposal, .aquaticVegetation]
  | _ => []

/-- Wet Pond Maintenance: the plan "shall be prepared", should be in the SWQMP,
and covers at least its items. -/
def maintenancePlanOk (b : Bmp) (items : List MaintItem) : Bool :=
  (maintenancePlanItems b).all items.contains

/-- Wet Pond Application and Limitations: lining with low-permeability material
where soils are highly permeable; a supplemental water source where runoff is
insufficient. -/
def wetPondSiteOk (highPermeability lined insufficientRunoff supplementalWater : Bool) : Bool :=
  (!highPermeability || lined) && (!insufficientRunoff || supplementalWater)

/-- Basin Configuration: multi-use outlets (emergency spillway, quantity control)
follow the applicable agency's drainage criteria. -/
def multiUseOutletOk (multiStage meetsAgencyCriteria : Bool) : Bool := !multiStage || meetsAgencyCriteria

/-! ### HC01.40 Dry detention basins -/

/-- Design Criteria and Table 1.6 note 3: average detention 24 hours, achieved
by a full drain time of at least 48 hours with no more than 50% of the water
quality volume draining in the first 24. -/
def dryDrawdownOk (fullDrainHours pctFirst24 : Nat) : Bool :=
  decide (fullDrainHours ≥ 48) && decide (pctFirst24 ≤ 50)

/-- A dry detention basin design (Design Criteria, Sizing Procedure, Table 1.6). -/
structure DryBasin where
  area : Nat
  /-- Cubic feet. -/
  volume : Nat
  lengthToWidth : Nat
  sideSlope : Nat
  concrete : Bool := false
  /-- Inlet height above the bottom, tenths of a foot. -/
  inletHeight : Nat
  fullDrainHours : Nat
  pctFirst24 : Nat
  overflowDevice : Bool
  floatablesControl : Bool
  deriving DecidableEq, Repr

/-- Table 1.6: inlet "1 foot above the bottom of the basin" (read as exactly). -/
def dryBasinOk (b : DryBasin) : Bool :=
  decide (b.volume ≥ halfInchVolume b.area) && decide (b.lengthToWidth ≥ 30) &&
    (b.concrete || decide (b.sideSlope ≥ 3)) && b.inletHeight == 10 &&
    dryDrawdownOk b.fullDrainHours b.pctFirst24 && b.overflowDevice && b.floatablesControl

/-! ### HC01.50 Storm water treatment wetlands -/

/-- Purpose and Definition: a constructed wetland exempted from "waters of the
U.S." as a treatment facility (40 CFR 122.2) cannot serve as mitigation for
wetlands lost to construction. -/
def mayServeAsMitigation (exemptAsTreatment : Bool) : Bool := !exemptAsTreatment

/-- Purpose and Definition: modifying an existing wetland for treatment is
"potentially subject to 404 permitting", evaluated case by case. -/
def section404Evaluation (modifiesExistingWetland : Bool) : Bool := modifiesExistingWetland

/-- Application and Limitations: a water budget analysis is needed to show
enough water for plant growth. -/
def waterBudgetNeeded : Bool := true

/-- Design Criteria and Table 1.7: the depth distribution, `(percent, minDepth,
maxDepth)` in tenths of a foot; "greater than 3 feet ... maximum of 6" is
written (31, 60). -/
def wetlandBands : List (Nat × Nat × Nat) :=
  [(50, 5, 5), (15, 5, 20), (15, 30, 40), (20, 31, 60)]

/-- The bands a depth falls in. -/
def bandsAt (d : Nat) : Nat :=
  (wetlandBands.filter fun (_, lo, hi) => lo ≤ d && d ≤ hi).length

/-- Wetland Design Criteria says "Table 1.5 summarizes the criteria for the
design parameters for storm water treatment wetlands". -/
def wetlandTable_named : String := "Table 1.5"

/-- The wetland table is Table 1.7. -/
def wetlandTable_actual : String := "Table 1.7"

/-- Table 1.7 and Design Criteria. -/
structure Wetland where
  area : Nat
  pool : Nat
  forebay : Nat
  forebayDepth : Nat
  lengthToWidth : Nat
  sideSlope : Nat
  /-- A diverse mix of floating, emergent and submergent plants. -/
  diversePlants : Bool
  /-- Soil infiltration low enough to keep a permanent pool (soil study done). -/
  soilStudy : Bool
  deriving DecidableEq, Repr

def wetlandOk (w : Wetland) : Bool :=
  decide (w.pool ≥ halfInchVolume w.area) && decide (w.forebay * 100 ≥ w.pool * 20) &&
    decide (40 ≤ w.forebayDepth) && decide (w.forebayDepth ≤ 60) && decide (w.lengthToWidth ≥ 30) &&
    decide (w.sideSlope ≥ 3) && w.diversePlants && w.soilStudy

/-! ### Design check lists (rebuilt) -/

/-- A check-list row: minimum and maximum, either possibly blank. -/
structure Row where
  name : String
  min : Option Nat
  max : Option Nat
  deriving DecidableEq, Repr

/-- Vegetated Filter Strips Design Check List. Rebuilt: drainage area max 10
acres (the "101" is 10 with footnote 1); buffer width min 20, max 45 ft
("2045"); overland travel max 150 ft; velocity max 1 ft/s; slope 0.1%–10%
(hundredths of a percent); self-inspection every 12 weeks; permit renewal 6 to
12 months ("612"). The per-half-inch-rain inspection frequency is blank. -/
def checklistFilterStrip : List Row :=
  [⟨"drainage area (acres)", none, some 10⟩, ⟨"buffer width (ft)", some 20, some 45⟩,
   ⟨"overland travel (ft)", none, some 150⟩, ⟨"flow velocity (ft/s)", none, some 1⟩,
   ⟨"slope (0.01%)", some 10, some 10_00⟩, ⟨"self-inspection (weeks)", none, some 12⟩,
   ⟨"permit renewal (months)", some 6, some 12⟩]

/-- Grass Swales Design Check List. Rebuilt: land area max 10 acres; travel
length min 50 ft; velocity max 1.5 ft/s (hundredths: 150); roughness 0.24 to
0.40 ("0.240.40", hundredths); slope 0.1%–2% ("0.12", hundredths of a percent);
side slope 3H:1V; self-inspection every 12 weeks; renewal 6 to 12 months. -/
def checklistSwale : List Row :=
  [⟨"land area (acres)", none, some 10⟩, ⟨"travel length (ft)", some 50, none⟩,
   ⟨"flow velocity (0.01 ft/s)", none, some 150⟩, ⟨"roughness (0.01)", some 24, some 40⟩,
   ⟨"slope (0.01%)", some 10, some 200⟩, ⟨"side slope (H per V)", some 3, none⟩,
   ⟨"self-inspection (weeks)", none, some 12⟩, ⟨"permit renewal (months)", some 6, some 12⟩]

/-- Dry Detention Basins Design Check List. Rebuilt: design volume 0.5 inch per
acre (tenths of an inch: 5); earthen side slope 3H:1V, concrete n/a; bottom
slope 0.1% min; average detention 24 hours; forebay clean-out at 50% volume
lost; self-inspection 12 weeks; renewal 6–12 months. Footnote 1 of this list
speaks of *filter strips* (carried over from the filter strip list). -/
def checklistDry : List Row :=
  [⟨"design volume (0.1 in/acre)", some 5, none⟩, ⟨"side slope earthen (H per V)", some 3, none⟩,
   ⟨"bottom slope (0.01%)", some 10, none⟩, ⟨"average detention (hours)", some 24, none⟩,
   ⟨"clean-out (% forebay lost)", none, some 50⟩, ⟨"self-inspection (weeks)", none, some 12⟩,
   ⟨"permit renewal (months)", some 6, some 12⟩]

/-- The dry detention check list's footnote 1, as printed. -/
def dryChecklistFootnote1 : String :=
  "In developments draining more than 10 acres, filter strips could be used as a supplement with other best management practices."

/-- Wet Ponds Design Criteria Check List. Rebuilt: main pool depth at deepest
point 4–6 ft ("46"); side slope 3; L:W 3; forebay 20%; design volume 0.5 in per
acre; vegetated shelf 20%; clean-out 50%; self-inspection 12 weeks; renewal
6–12 months. -/
def checklistWetPond : List Row :=
  [⟨"main pool depth (ft)", some 4, some 6⟩, ⟨"side slope (H per V)", some 3, none⟩,
   ⟨"length to width", some 3, none⟩, ⟨"forebay volume (%)", some 20, none⟩,
   ⟨"design volume (0.1 in/acre)", some 5, none⟩, ⟨"vegetated shelf (%)", some 20, none⟩,
   ⟨"clean-out (% forebay lost)", none, some 50⟩, ⟨"self-inspection (weeks)", none, some 12⟩,
   ⟨"permit renewal (months)", some 6, some 12⟩]

/-- Does a value pass a row? -/
def Row.passes (r : Row) (v : Nat) : Bool :=
  (r.min.all (· ≤ v)) && (r.max.all (v ≤ ·))

/-- Look a row up by name. -/
def lookup (rows : List Row) (name : String) : Option Row := rows.find? (·.name == name)

/-! ## 3. Statements and proofs -/

/-- Five BMPs, five distinct codes. -/
theorem five_codes : (allBmps.map Bmp.code) = ["HC01.10", "HC01.20", "HC01.30", "HC01.40", "HC01.50"] :=
  rfl

/-- **Ten acres: the text yes, the table no.** -/
theorem swale_ten_acre_conflict : swaleStandAlone_text 10_00 = true ∧ swaleArea_table 10_00 = false := by
  decide

/-- **Two percent: the text yes, the table no.** -/
theorem swale_two_percent_conflict : swaleSlope_text 200 = true ∧ swaleSlope_table 200 = false := by
  decide

/-- The two slope rules agree everywhere else. -/
theorem swale_slopes_agree_off_two (s : Nat) (h : s ≠ 200) : swaleSlope_text s = swaleSlope_table s := by
  have e : (s ≤ 200) = (s < 200) := propext (by omega)
  simp [swaleSlope_text, swaleSlope_table, e]

/-- With the 6-inch maximum grass the depth limit is 3 inches; with 4-inch grass, 2. -/
example : swaleMaxDepth 60 = 30 ∧ swaleMaxDepth 40 = 20 := by decide

/-- The depth limit never exceeds 3 inches. -/
theorem depth_at_most_three (h : Nat) : swaleMaxDepth h ≤ 30 := Nat.min_le_left _ _

/-- At the 1.5 ft/s limit the swale must be 450 ft; slow swales still need 50 ft. -/
example : swaleMinLength 150 = 450 ∧ swaleMinLength 10 = 50 := by decide

/-- The swale sample: 5 acres, C = 0.45, I = 0.27 → Q = 0.6075 cfs. -/
theorem swale_sample_flow : rationalQ 45 designIntensity 5 = 6075 := rfl

-- The sample's bottom width (Q = 0.6075, n = 0.24, d = 0.25 ft, S = 0.01, 4H:1V)
-- comes out near 8.9 ft. The text stops before giving it.
#guard let b := bottomWidthApprox 0.6075 0.24 0.25 0.01 4.0; 8.5 < b && b < 9.5

-- Manning's equation with that width carries about the design flow.
#guard let b := 8.9; let d := 0.25; let a := b * d + 4.0 * d * d;
  let p := b + 2.0 * d * Float.sqrt 17.0; let q := manningQ 0.24 a (a / p) 0.01; 0.5 < q && q < 0.75

/-- A sample-like swale passes the text rules; used for conveyance it fails. -/
example : swaleOk_text { area := 5_00, slope := 100, velocity := 30, depth := 30, grassHeight := 60, length := 90, sideSlope := 4 } = true ∧
  swaleOk_text { area := 5_00, slope := 100, velocity := 30, depth := 30, grassHeight := 60, length := 90, sideSlope := 4, usedForConveyance := true } = false := by decide

/-- **Manning's n: a range or a value.** The check list's 0.24–0.40 admits 0.30;
the Sizing Procedure says n "shall be 0.24". -/
theorem manning_range_conflict :
    (lookup checklistSwale "roughness (0.01)").map (·.passes 30) = some true ∧
    swaleOk_text { area := 5_00, slope := 100, velocity := 30, depth := 30, grassHeight := 60, length := 90, sideSlope := 4, manningN := 30 } = false := by decide

/-- **Twelve weeks against a month.** The check lists allow 12 weeks (84 days)
between self-inspections; the swale maintenance text wants "at least monthly". -/
theorem twelve_weeks_vs_monthly :
    (lookup checklistSwale "self-inspection (weeks)").bind (·.max) = some 12 ∧
      12 * 7 > swaleEstablishedMaxIntervalDays := by decide

/-- The check lists put permit renewal at 6 to 12 months; Part B § 1.08 renews
annually, so only the 12-month end matches. -/
theorem renewal_range : (lookup checklistSwale "permit renewal (months)").map (·.passes 6) = some true := by
  decide

/-- Swale inspections: a 0.5-inch storm on new grass triggers one; 0.49 does not. -/
example : swaleInspectionDue false 50 = true ∧ swaleInspectionDue false 49 = false ∧
    swaleInspectionDue true 300 = false := by decide

/-- 11% inhibited growth triggers sediment removal; 10% does not. -/
example : sedimentRemovalDue 11 false = true ∧ sedimentRemovalDue 10 false = false := by decide

/-- The filter strip rule: 61 ft of path needs 25 ft of strip ("or fraction
thereof"), 150 ft needs 45 (the sample). -/
theorem strip_widths :
    stripWidth_text 59 = 20 ∧ stripWidth_text 61 = 25 ∧ stripWidth_text 80 = 25 ∧
      stripWidth_text 81 = 30 ∧ stripWidth_text 150 = 45 := by decide

/-- **Sixty feet: 20 or 25.** Table 1.4 gives 20 ft "up to 60 feet"; Table
1.3's "60 to 80" row gives 25. (The Design Criteria text speaks of paths "less
than 60" and "greater than 60" and says nothing of 60 itself.) -/
theorem filter_strip_60ft_conflict : table14Width 60 = 20 ∧ table13Widths 60 = [25] := by decide

/-- **Table 1.3's rows overlap** at 80, 100, 120 and 140 ft. -/
theorem table13_rows_overlap :
    table13Widths 80 = [25, 30] ∧ table13Widths 100 = [30, 35] ∧ table13Widths 120 = [35, 40] ∧
      table13Widths 140 = [40, 45] := by decide

/-- Off the end points, Table 1.3 and the text agree on every path from 61 to 150. -/
theorem table13_agrees_inside :
    (List.range 90).all (fun k => let p := 61 + k;
      p % 20 == 0 || table13Widths p == [stripWidth_text p]) = true := by decide

/-- The strip is never wider than 45 ft within the 150 ft limit. -/
theorem strip_width_max (p : Nat) (h : p ≤ maxFlowPath) : stripWidth_text p ≤ 45 := by
  simp only [stripWidth_text, maxFlowPath] at *
  split <;> omega

/-- A 160 ft path fails Table 1.4 whatever the width. -/
example : filterStripOk { area := 2_00, slope := 200, velocity := 50, depth := 5, flowPath := 160, width := 100, sheetFlowOrLevelSpreader := true, denseVegetation := true, alongEntireLength := true } = false := by decide

/-- The wet pond sample: 20 acres give 36,300 ft³ = 0.83 acre-ft (hundredths). -/
theorem wet_pond_sample_volume : halfInchVolume 20_00 = 36_300 ∧ 36_300 * 100 / 43_560 = 83 := by decide

/-- **The main pool was rounded twice.** Exactly, 80% of the volume is 0.67
acre-ft (to the hundredth); the sample's 0.66 is 0.80 × the rounded 0.83. -/
theorem main_pool_rounding :
    (36_300 * 80 / 100 * 1000 / 43_560 + 5) / 10 = 67 ∧ 83 * 80 / 100 = 66 := by decide

/-- The forebay: 7,260 ft³, 0.17 acre-ft. -/
example : forebayVolume 36_300 = 7_260 ∧ (7_260 * 1000 / 43_560 + 5) / 10 = 17 := by decide

/-- **The release rate checks.** Half an inch per acre over 24 hours is 0.021 cfs. -/
theorem release_rate_checks : releaseRatePerAcre = 21 := rfl

/-- **Wet pond depth: 3 ft or 4 ft minimum?** A 3.5 ft pool meets Table 1.5
and fails the check list. -/
theorem wet_pond_depth_conflict :
    (decide (30 ≤ 35) && decide (35 ≤ 60)) = true ∧
      (lookup checklistWetPond "main pool depth (ft)").map (·.passes 3) = some false := by decide

/-- Bench rules: 10 ft safety alone at 1.5%; 6 + 4 combined; 5 + 5 fails. -/
example :
    benchOk { area := 0, pool := 0, forebay := 0, lengthToWidth := 0, depth := 0, forebayDepth := 0, allInletsToForebay := true, maintenanceAccess := true, sideSlope := 3, safetyBench := 10, vegBench := 0, safetyBenchSlope := 150, vegShelfPct := 20, vegBenchDepth := 20, floatablesControl := true } = true ∧
    benchOk { area := 0, pool := 0, forebay := 0, lengthToWidth := 0, depth := 0, forebayDepth := 0, allInletsToForebay := true, maintenanceAccess := true, sideSlope := 3, safetyBench := 5, vegBench := 5, safetyBenchSlope := 150, vegShelfPct := 20, vegBenchDepth := 20, floatablesControl := true } = false := by
  decide

/-- A pond sized like the sample passes Table 1.5. -/
example : wetPondOk { area := 20_00, pool := 36_300, forebay := 7_260, lengthToWidth := 30, depth := 60, forebayDepth := 50, allInletsToForebay := true, maintenanceAccess := true, sideSlope := 3, safetyBench := 6, vegBench := 4, safetyBenchSlope := 150, vegShelfPct := 20, vegBenchDepth := 25, floatablesControl := true } = true := by decide

/-- Dry detention: draining in 40 hours fails; 48 hours with 50% in the first day passes. -/
example : dryDrawdownOk 40 30 = false ∧ dryDrawdownOk 48 50 = true ∧ dryDrawdownOk 72 51 = false := by
  decide

/-- **Wetland depths: a gap and an overlap.** The shares sum to 100%, but a
depth of 2.5 ft falls in no band and 3.5 ft in two. -/
theorem wetland_depth_gap_and_overlap :
    (wetlandBands.map (·.1)).foldl (· + ·) 0 = 100 ∧ bandsAt 25 = 0 ∧ bandsAt 35 = 2 := by decide

/-- **Wrong table.** The wetland section names Table 1.5 (wet ponds) for its own criteria. -/
theorem wetland_table_cross_reference : wetlandTable_named ≠ wetlandTable_actual := by decide

/-- An exempt treatment wetland cannot be mitigation. -/
theorem treatment_not_mitigation : mayServeAsMitigation true = false := rfl

-- **A footnote about filter strips in the dry basin list** (the `#guard` after `treatment_not_mitigation`).
#guard (dryChecklistFootnote1.splitOn "filter strips").length == 2

/-- Each maintenance plan has four required items, and one missing fails it. -/
example : maintenancePlanOk .wetPond [.inspectionAndDebris, .forebaySediment, .aquaticVegetation] = false ∧
    maintenancePlanOk .wetPond [.inspectionAndDebris, .forebaySediment, .aquaticVegetation,
      .invasivesAndMowing] = true := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(36, "Organization_-_Appendix_A"), (36, "Purpose_And_Definition"),
   (36, "Application_And_Limitations"), (36, "Design_Criteria"), (36, "Sizing_Procedure"),
   (36, "Maintenance"), (36, "Table_1.1:_Sizing_Criteria_For_Grass_Swales"),
   (36, "Table_1.2:_Recommended_Plants_For_Grass_Swales"),
   (36, "Purpose_And_Definition_-_Filter_Strips"), (36, "Application_And_Limitations_-_Filter_Strips"),
   (36, "Design_Criteria_-_Filter_Strips"), (36, "Maintenance_-_Filter_Strips"),
   (36, "Table_1.4:_Sizing_Criteria_For_Filter_Strips"),
   (36, "Figure_2_Vegetated_Filter_Strip_Design_Layout"),
   (36, "Wet_Pond_Purpose_And_Definition"), (36, "Wet_Pond_Application_And_Limitations"),
   (36, "Design_Criteria_Factors"), (36, "Permanent_Pool_Volume"), (36, "Hydraulic_Residence_Time"),
   (36, "Pond_Geometry"), (36, "Permanent_Pool_Depth"), (36, "Permanent_Pool_Surface_Area"),
   (36, "Sediment_Forebay"), (36, "Basin_Configuration"), (36, "Safety_Bench"), (36, "Vegetative_Bench"),
   (36, "Wet_Pond_Sizing_Procedure"), (36, "Wet_Pond_Maintenance"),
   (36, "Table_1.5:_Sizing_Criteria_For_Wet_Ponds"),
   (36, "Dry_Detention_Basins_Purpose_And_Definition"),
   (36, "Dry_Detention_Basins_Application_And_Limitations"),
   (36, "Dry_Detention_Basins_Design_Criteria"), (36, "Sizing_Procedure_Dry_Detention_Basins"),
   (36, "Dry_Detention_Basins_Maintenance"), (36, "Table_1.6:_Sizing_Criteria_For_Dry_Detention_Basins"),
   (36, "Constructed_Wetlands_Purpose_And_Definition"),
   (36, "Constructed_Wetlands_Application_And_Limitations"),
   (36, "Constructed_Wetlands_Design_Criteria"), (36, "Constructed_Wetlands_Maintenance"),
   (36, "Table_1.7:_Sizing_Criteria_For_Storm_Water_Treatment_Wetlands"),
   (36, "Vegetated_Filter_Strips_Design_Check_List"), (36, "Grass_Swales_Design_Check_List"),
   (36, "Dry_Detention_Basins_Design_Check_List"), (36, "Wet_Ponds_Design_Criteria_Check_List")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.EnvironmentBmpDesign
