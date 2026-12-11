import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 36, Appendix C (Subchapter 36D), Appendices A–C: LID practice

The reference appendices of the LID criteria (order of 4-19-2011):
* **Appendix A** – the IMPs in detail (Table 11 of functions; disconnection,
  swales, filter strips, rainwater harvesting, bioretention, permeable pavement,
  tree boxes, planters, green roofs), landscaping, soil amendment, mulching,
  maintenance, and putting LID into practice (construction, sediment control,
  tree protection, sequencing, maintenance).
* **Appendix B** – the county's standard operating procedure for in situ
  testing of bioretention media (test points, infiltrometer, procedure and the
  pass/fail drawdown Table 1).
* **Appendix C** – the Maintenance Declaration form.

Written from the text in `data/derived/harris/text.jsonl`.

**Tables arrive flattened.** Table 11's marks ("XX / X") cannot be placed in
their six columns; only the count of marks per row is kept (`table11Marks`).
Appendix B's Table 1 alternates depth and time cleanly and is rebuilt in full.

**Units.** Lengths in inches unless named; areas in square feet or square
metres as named; times in seconds, minutes, hours or months as named.

Findings stated as theorems:
* Mulch: § 1.5.1 describes "a two to three inch layer"; §§ 1.5.3 and 2.2 require
  "a uniform thickness of three inches" (`mulch_conflict`).
* Permeable pavement: § 1.6 lists "residential street parking lanes" among its
  applications, which § 3.6.1 of the criteria (no permeable pavement on public
  streets) and Table 7 (no pervious roadway pavement) exclude
  (`street_parking_conflict`).
* Appendix B Table 1: drawdown times rise with depth, but the increments are
  not monotone — 9 in adds 108 s after 8 in added 102 s, and 34 in adds 54 s
  after 33 in added 48 s (`table1_increments_irregular`); the example in the
  text (18 in → 27:00) matches the table (`table1_example`).
* Appendix B: test points for under 50 m² and over 50 m² are given, not for
  exactly 50 m² (`fifty_m2_gap`); the metric conversions are right to the foot
  (`conversions_check`); the pipe length rule reproduces its example (`pipe_example`).
* § 2.1: "one inch compost spread over 1000 square feet = 3 cubic yards" is a
  round-down of 3.09 (`compost_estimate`).

This is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.EnvironmentLidPractice

open TxLaw.Rules

/-! ## 1. Types -/

/-- The IMPs of Appendix A. -/
inductive IMP where
  | disconnection | soilAmendment | filterStrip | vegetatedSwale | rainwaterHarvesting
  | bioretention | permeablePavement | treeBox | planter | greenRoof
  deriving DecidableEq, Repr

/-- § 1, Table 11: number of functions marked for each IMP (of slow runoff,
filtration, retention, detention, evaporation, water quality). Which columns
are marked could not be read from the flattened text. -/
def table11Marks : IMP → Nat
  | .disconnection => 3 | .soilAmendment => 2 | .filterStrip => 4 | .vegetatedSwale => 5
  | .rainwaterHarvesting => 3 | .bioretention => 5 | .permeablePavement => 5 | .treeBox => 3
  | .planter => 5 | .greenRoof => 3

/-! ## 2. The text, clause by clause -/

/-! ### Disconnection (§§ 1.1–1.1.2) -/

/-- § 1.1.1: a roof-runoff disconnection. -/
structure Disconnection where
  /-- Slope of the vegetated disconnection area, whole percent. -/
  slopePct : Nat
  /-- Distance from downspout or curb cut to the nearest connected impervious surface, feet. -/
  setback : Nat
  /-- Contributing impervious (or rooftop) area per discharge point, square feet. -/
  contributing : Nat
  /-- Pervious area receiving it, square feet. -/
  receiving : Nat
  deriving DecidableEq, Repr

/-- § 1.1.1: slope at most 5%; at least 10 ft from connected impervious
surface; at most 1,000 ft² per discharge point; receiving pervious area at
least twice the rooftop area. -/
def disconnectionOk (d : Disconnection) : Bool :=
  decide (d.slopePct ≤ 5) && decide (d.setback ≥ 10) && decide (d.contributing ≤ 1000) &&
    decide (d.receiving ≥ 2 * d.contributing)

/-- §§ 1.1, 1.1.1–1.1.2: the ways to disconnect. -/
inductive DisconnectMethod where
  | sheetFlowThroughVegetation | roofLeaderToBMP | toStabilizedVegetation | toDepressionStorage
  | toRainBarrelOrCistern | breakUpPavedFlow | swaleToVegetatedArea | amendSoils
  deriving DecidableEq, Repr

/-! ### Swales and filter strips (§§ 1.2–1.3.3) -/

/-- § 1.2: side vegetation taller than the maximum design depth. -/
def swaleVegetationOk (sideVegetationHeight maxDesignDepth : Nat) : Bool :=
  decide (sideVegetationHeight > maxDesignDepth)

/-- § 1.3.1: surface ponding in a vegetated swale at most 24 hours. -/
def swalePondingOk (hours : Nat) : Bool := decide (hours ≤ 24)

/-- § 1.3.2: a soil analysis is "highly recommended" and native plants preferred
(recommendations, recorded as advisory). -/
def swaleAdvisory (soilAnalysis native : Bool) : Bool := soilAnalysis && native

/-- § 1.3.3: inspections at least twice a year; sediment removed when deeper
than three inches; spill-contaminated soils removed and replaced. -/
def swaleMaintenanceOk (inspectionsPerYear sedimentInches : Nat) (spillSoilsRemaining : Bool) : Bool :=
  decide (inspectionsPerYear ≥ 2) && decide (sedimentInches ≤ 3) && !spillSoilsRemaining

/-! ### Rainwater harvesting (§ 1.4) -/

/-- § 1.4: a water budget "is required to demonstrate how rainwater harvesting
is used to reduce the storm water detention requirement". -/
def harvestDetentionCredit (waterBudget : Bool) : Bool := waterBudget

/-! ### Bioretention (§§ 1.5–1.5.7) -/

/-- § 1.5.1: a bioretention design. -/
structure Bioretention where
  /-- Excavation depth, inches (typically 12–36). -/
  excavation : Nat
  hasUnderdrain : Bool
  /-- Geotextile fabric or impermeable liner on sides and bottom. -/
  separation : Bool
  /-- Mulch thickness, inches. -/
  mulch : Nat
  /-- Ponding depth, inches (approximately 12–24) and duration, hours. -/
  ponding : Nat
  pondingHours : Nat
  /-- Media lift thickness, inches. -/
  lift : Nat
  heavyEquipmentInside : Bool
  /-- Hours of settling before final grading. -/
  settling : Nat
  /-- Mulch age, months; shredded hardwood bark. -/
  mulchAgeMonths : Nat
  hardwoodBark : Bool
  /-- Energy dissipation where concentrated flow enters. -/
  dissipation : Bool
  /-- Positive overflow provided. -/
  overflow : Bool
  deriving DecidableEq, Repr

/-- § 1.5.1's description of the mulch: "a two to three inch layer". -/
def mulch_151 (inches : Nat) : Bool := decide (2 ≤ inches) && decide (inches ≤ 3)

/-- §§ 1.5.3 and 2.2: "mulched to a uniform thickness of three inches". -/
def mulch_153 (inches : Nat) : Bool := inches == 3

/-- §§ 1.5.1–1.5.6 together. -/
def bioretentionOk (b : Bioretention) : Bool :=
  (!b.hasUnderdrain || b.separation) && mulch_153 b.mulch && decide (b.ponding ≤ 24) &&
    decide (b.pondingHours ≤ 24) && decide (b.lift ≤ 12) && !b.heavyEquipmentInside &&
    decide (b.settling ≥ 24) && decide (b.mulchAgeMonths ≥ 6) && b.hardwoodBark && b.dissipation &&
    b.overflow

/-- § 1.5.2: the media depth follows mature root depth, typically 18–24 inches. -/
def typicalMediaDepth (d : Nat) : Bool := decide (18 ≤ d) && decide (d ≤ 24)

/-- §§ 1.5.2, 1.5.5: the safety factor of two on infiltration and on underdrain perforations. -/
def safetyFactor : Nat := 2

/-- § 1.5.5: underdrain aggregate ½"–1½" (eighths of an inch), discharge to an
adequate conveyance, and a solid vertical section above the ponding surface. -/
def underdrainOk (aggMin aggMax : Nat) (adequateOutlet riser : Bool) : Bool :=
  decide (4 ≤ aggMin) && decide (aggMax ≤ 12) && adequateOutlet && riser

/-- § 1.5.5: a liner may be needed (brownfields, near structures or roadbeds,
outdoor chemical storage). -/
def linerAdvised (brownfield nearStructure chemicalStorage : Bool) : Bool :=
  brownfield || nearStructure || chemicalStorage

/-- § 1.5.7: required inspection interval in months: monthly in the first
year, semi-annual once proven. -/
def bioretentionInspectionMonths (firstYear proven : Bool) : Nat :=
  if firstYear then 1 else if proven then 6 else 1

/-- § 1.5.7: mulch replaced every year; ponding over 24 hours (especially June
through October) is investigated and mitigated. -/
def pondingInvestigation (hours : Nat) : Bool := decide (hours > 24)

/-! ### Permeable pavement (§§ 1.6–1.6.2) -/

/-- § 1.6: the types. -/
inductive PavementType where
  | openCelledBlock | openJointedBlock | porousAsphalt | porousConcrete | porousTurf | porousGravel
  | plasticGrid
  deriving DecidableEq, Repr

/-- Where pavement goes. -/
inductive Use where
  | residentialStreetParkingLane | commercialParkingStall | overflowParking | walkway | fireLane
  | stoppingLane | equipmentStorage | patio | residentialDriveway | majorThoroughfare | publicStreetTravel
  deriving DecidableEq, Repr

/-- § 1.6: "Permeable pavements may not currently be used on residential
driveways or major thoroughfares". -/
def allowed_16 (u : Use) : Bool := u != .residentialDriveway && u != .majorThoroughfare

/-- § 1.6: its listed example applications. -/
def examples_16 : List Use :=
  [.residentialStreetParkingLane, .commercialParkingStall, .overflowParking, .walkway, .fireLane,
   .stoppingLane, .equipmentStorage, .patio]

/-- Criteria § 3.6.1: not on driveway aprons "or public streets" — a
residential street's parking lane is part of a public street. -/
def onPublicStreet (u : Use) : Bool :=
  u == .residentialStreetParkingLane || u == .publicStreetTravel || u == .majorThoroughfare

/-- § 1.6.1: drain the surface within 24 hours; storage beneath lined with an
impermeable liner. -/
def pavementDrainOk (hours : Nat) (storage liner : Bool) : Bool := decide (hours ≤ 24) && (!storage || liner)

/-- § 1.6.2: after the first year, inspected at least yearly; vacuum cleaned at
least twice a year; never sealed or paved with non-porous materials. -/
def pavementMaintenanceOk (inspectionsPerYear vacuumsPerYear : Nat) (sealed : Bool) : Bool :=
  decide (inspectionsPerYear ≥ 1) && decide (vacuumsPerYear ≥ 2) && !sealed

/-! ### Tree boxes, planters, green roofs (§§ 1.7–1.9.1) -/

/-- § 1.7: tree boxes follow the bioretention criteria and media testing;
pretreatment is "not necessary" under normal conditions. -/
def treeBoxFollowsBioretention : Bool := true

/-- § 1.8: planters — underdrain, waterproofing near buildings, ponding "no
more than 12-24"" (the upper end, 24, used) and drained within 24 hours. -/
def planterOk (ponding hours : Nat) (underdrain nearBuilding waterproofed : Bool) : Bool :=
  decide (ponding ≤ 24) && decide (hours ≤ 24) && underdrain && (!nearBuilding || waterproofed)

/-- § 1.9: extensive green roofs have 4–8 inches of growth media. -/
inductive RoofType where
  | extensive | intensive
  deriving DecidableEq, Repr

def roofType (mediaInches : Nat) : Option RoofType :=
  if 4 ≤ mediaInches ∧ mediaInches ≤ 8 then some .extensive else if mediaInches > 8 then some .intensive else none

/-- § 1.9.1: inspection interval in months: monthly the first year (and after
each large storm), quarterly once established; soil levels semi-annually. -/
def roofInspectionMonths (firstYear : Bool) : Nat := if firstYear then 1 else 3

/-- § 1.9.1: irrigation in short bursts of three to five minutes. -/
def irrigationBurstOk (minutes : Nat) : Bool := decide (3 ≤ minutes) && decide (minutes ≤ 5)

/-! ### Landscaping (§§ 2–3) -/

/-- § 2: against invasive neighbours — a soil breach for rhizome spreaders and
annual removal of wind-borne seedlings. -/
def invasiveMeasures (rhizomeSpreaders soilBreach seedlingsRemovedYearly : Bool) : Bool :=
  (!rhizomeSpreaders || soilBreach) && seedlingsRemovedYearly

/-- § 2.1: a soil amendment. -/
structure Amendment where
  /-- Compost depth applied, inches; tilled depth, inches. -/
  compost : Nat
  tilled : Nat
  /-- Existing soils sampled first. -/
  sampled : Bool
  /-- Sand, silt, clay or rock, percent by dry weight. -/
  inertPct : Nat
  mature : Bool
  /-- Age of the lab analysis, months, by a Seal of Testing Assurance laboratory. -/
  labAgeMonths : Nat
  feedstockStated : Bool
  healthStatement : Bool
  timeTemperatureStatement : Bool
  deriving DecidableEq, Repr

/-- § 2.1: two inches of compost tilled to at least six; no more than 5% inert
matter; analysis less than four months old; the four documents. -/
def amendmentOk (a : Amendment) : Bool :=
  decide (a.compost ≥ 2) && decide (a.tilled ≥ 6) && a.sampled && decide (a.inertPct ≤ 5) && a.mature &&
    decide (a.labAgeMonths < 4) && a.feedstockStated && a.healthStatement && a.timeTemperatureStatement

/-- § 2.1's estimate: cubic yards of compost per inch over `sqft` square feet,
"one inch ... over 1000 square feet = 3 cubic yards". -/
def compostYards (inches sqft : Nat) : Nat := inches * sqft * 3 / 1000

/-- § 3: watering only when plant health requires; fertilizer and herbicide kept
to a minimum. -/
def wateringOk (plantNeeds : Bool) (watering : Bool) : Bool := !watering || plantNeeds

/-! ### Putting LID into practice (§ 4.2) -/

/-- § 4.2.3.1: the two sediment control methods. -/
inductive SedimentMethod where
  | divertAway
  | temporarySedimentStructure
  deriving DecidableEq, Repr

/-- § 4.2.3.1: when the bioretention area served as a sediment structure,
accumulated sediment is removed before the IMP and media are built. -/
def sedimentControlOk (m : SedimentMethod) (sedimentRemovedFirst : Bool) : Bool :=
  match m with
  | .divertAway => true
  | .temporarySedimentStructure => sedimentRemovedFirst

/-- §§ 4.2.3, 4.2.4: biofiltration and tree areas protected; no excavation or
equipment within the drip line; no more than an inch or two of fill over roots
(two inches used). -/
def treeProtectionOk (excavationInDripLine equipmentInDripLine : Bool) (fillInches : Nat) (plan : Bool) :
    Bool :=
  !excavationInDripLine && !equipmentInDripLine && decide (fillInches ≤ 2) && plan

/-- § 4.2.5: conservation areas identified before grading; filtration and
infiltration practices not activated until the contributing area is stabilized. -/
def sequencingOk (conservationMarkedBeforeGrading activated stabilized : Bool) : Bool :=
  conservationMarkedBeforeGrading && (!activated || stabilized)

/-- § 4.2.2: a pre-construction meeting and sequencing shown conspicuously on plans. -/
def communicationOk (preConstructionMeeting sequencingOnPlans : Bool) : Bool :=
  preConstructionMeeting && sequencingOnPlans

/-- § 4.2.6: annual inspections, more often the first year; a developer's
maintenance plan for owners; maintenance agreements that convey with the land. -/
def longTermMaintenanceOk (inspectionsPerYear : Nat) (plan agreementsConvey : Bool) : Bool :=
  decide (inspectionsPerYear ≥ 1) && plan && agreementsConvey

/-! ### Appendix B: in situ testing -/

/-- Objective: the county minimum infiltration rate, inches per hour. -/
def minRate : Nat := 30

/-- Example Site Test Layout: test points for a surface area in m² — three
below 50 m²; above 50 m², one more for each additional 100 m² (rounded up).
Exactly 50 m² is not addressed: `none`. -/
def testPoints (m2 : Nat) : Option Nat :=
  if m2 < 50 then some 3 else if m2 > 50 then some (3 + (m2 - 50 + 99) / 100) else none

/-- Equipment: the white PVC pipe length X = media depth + 2 in into the
underdrain + 3 in above the media. -/
def pipeLength (mediaDepth : Nat) : Nat := mediaDepth + 2 + 3

/-- Test Methodology: the timing facts of a valid test. -/
structure Test where
  /-- Media movement in the pipe during hammering, inches (not more than 1). -/
  movement : Nat
  /-- Pipe height above the media, inches (3). -/
  aboveMedia : Nat
  /-- Gallons used for initial wetting (3). -/
  wettingGallons : Nat
  /-- Minutes of drain-down before the timed run (25). -/
  drainDown : Nat
  deriving DecidableEq, Repr

def testValid (t : Test) : Bool :=
  decide (t.movement ≤ 1) && t.aboveMedia == 3 && t.wettingGallons == 3 && decide (t.drainDown ≥ 25)

/-- Table 1 (rebuilt): maximum drawdown time from the 5 ft to the 1 ft mark, in
seconds, for media depths 6 to 48 inches. -/
def table1 : List (Nat × Nat) :=
  [(6, 480), (7, 588), (8, 690), (9, 798), (10, 900), (11, 1002), (12, 1098), (13, 1194), (14, 1284),
   (15, 1374), (16, 1458), (17, 1542), (18, 1620), (19, 1698), (20, 1770), (21, 1842), (22, 1914),
   (23, 1980), (24, 2046), (25, 2112), (26, 2172), (27, 2232), (28, 2292), (29, 2346), (30, 2400),
   (31, 2454), (32, 2502), (33, 2550), (34, 2604), (35, 2646), (36, 2694), (37, 2736), (38, 2778),
   (39, 2820), (40, 2862), (41, 2904), (42, 2940), (43, 2976), (44, 3012), (45, 3048), (46, 3084),
   (47, 3120), (48, 3150)]

/-- The maximum time for a media depth, if listed. -/
def maxTime (depth : Nat) : Option Nat := (table1.find? (·.1 == depth)).map (·.2)

/-- Pass/fail: the measured drawdown time (seconds) may not exceed the table's. -/
def passes (depth seconds : Nat) : Option Bool := (maxTime depth).map (seconds ≤ ·)

/-- Successive increments of Table 1. -/
def increments : List Nat :=
  (table1.zip table1.tail).map fun (a, b) => b.2 - a.2

/-! ### Appendix C: the Maintenance Declaration -/

/-- The enhancements a declarant may check. -/
inductive Enhancement where
  | drainage | stormWaterQualityAndLID | waterAndSewer | crosswalks | pedestrianCrossings | conduit
  | recreation | landscaping | lighting | other (what : String)
  deriving DecidableEq, Repr

/-- The declaration. -/
structure Declaration where
  ownerHasAuthority : Bool
  propertyDescribed : Bool
  checked : List Enhancement
  deriving DecidableEq, Repr

/-- Appendix C: upon the county's acceptance of the plat *and* construction of
the enhancements, the owner is responsible for all maintenance of each checked
enhancement; Texas law governs. -/
def ownerMaintains (d : Declaration) (platAccepted constructed : Bool) (e : Enhancement) : Bool :=
  d.ownerHasAuthority && d.propertyDescribed && platAccepted && constructed && d.checked.contains e

/-- Lighting improvements exclude traffic signals. -/
def coversTrafficSignals : Bool := false

/-! ## 3. Statements and proofs -/

/-- Table 11: swales, bioretention, permeable pavement and planters have the
most functions (five of six). -/
theorem most_functions (i : IMP) : table11Marks i ≤ 5 := by cases i <;> decide

/-- § 1.1.1: 1,000 ft² of roof onto 1,999 ft² of lawn fails; onto 2,000 passes. -/
example : disconnectionOk ⟨5, 10, 1000, 1999⟩ = false ∧ disconnectionOk ⟨5, 10, 1000, 2000⟩ = true := by
  decide

/-- **Mulch: two inches or three.** Two inches fits § 1.5.1's description and
fails §§ 1.5.3/2.2. -/
theorem mulch_conflict : mulch_151 2 = true ∧ mulch_153 2 = false := by decide

/-- Three inches satisfies both. -/
theorem mulch_three_ok : mulch_151 3 = true ∧ mulch_153 3 = true := by decide

/-- A 13-inch lift fails § 1.5.2. -/
example : bioretentionOk { excavation := 24, hasUnderdrain := true, separation := true, mulch := 3, ponding := 18, pondingHours := 12, lift := 13, heavyEquipmentInside := false, settling := 24, mulchAgeMonths := 6, hardwoodBark := true, dissipation := true, overflow := true } = false := by decide

/-- **Street parking lanes.** § 1.6 permits and lists them; they lie on a
public street, which criteria § 3.6.1 forbids. -/
theorem street_parking_conflict :
    allowed_16 .residentialStreetParkingLane = true ∧ examples_16.contains .residentialStreetParkingLane = true ∧
      onPublicStreet .residentialStreetParkingLane = true := by decide

/-- No residential driveways (§ 1.6). -/
theorem no_driveways : allowed_16 .residentialDriveway = false := rfl

/-- § 1.6.2: one vacuuming a year is too few. -/
example : pavementMaintenanceOk 1 1 false = false ∧ pavementMaintenanceOk 1 2 false = true := by decide

/-- § 1.9: six inches of media is extensive, twelve intensive. -/
example : roofType 6 = some .extensive ∧ roofType 12 = some .intensive ∧ roofType 2 = none := by decide

/-- After the first year roofs are inspected every 3 months, bioretention
every 6 once proven. -/
example : roofInspectionMonths false = 3 ∧ bioretentionInspectionMonths false true = 6 := by decide

/-- § 2.1: a six-month-old lab analysis is stale. -/
example : amendmentOk { compost := 2, tilled := 6, sampled := true, inertPct := 5, mature := true, labAgeMonths := 6, feedstockStated := true, healthStatement := true, timeTemperatureStatement := true } =
    false := by decide

/-- **The compost estimate rounds down.** One inch over 1,000 ft² is 83⅓ ft³,
3.09 yd³ (hundredths); the text says 3. -/
theorem compost_estimate : 1000 * 100 / 12 * 100 / 2700 = 308 ∧ compostYards 1 1000 = 3 := by decide

/-- § 4.2.3.1: a sediment basin turned bioretention without removing the sediment fails. -/
example : sedimentControlOk .temporarySedimentStructure false = false := rfl

/-- § 4.2.5: activating an infiltration practice before stabilization fails. -/
example : sequencingOk true true false = false := rfl

/-- **Fifty square metres.** 49 m² needs 3 points, 51 m² needs 4, 50 m² is unaddressed. -/
theorem fifty_m2_gap : testPoints 49 = some 3 ∧ testPoints 51 = some 4 ∧ testPoints 50 = none ∧
    testPoints 150 = some 4 ∧ testPoints 151 = some 5 := by decide

/-- **The conversions check**: 50 m² ≈ 538 ft², 100 m² ≈ 1,076 ft² (1 m² = 10.7639 ft²). -/
theorem conversions_check : 50 * 107639 / 10000 = 538 ∧ 100 * 107639 / 10000 = 1076 := by decide

/-- **The pipe example**: 12 inches of media need a 17-inch pipe. -/
theorem pipe_example : pipeLength 12 = 17 := rfl

/-- A valid test needs the 25-minute drain-down. -/
example : testValid ⟨1, 3, 3, 24⟩ = false ∧ testValid ⟨1, 3, 3, 25⟩ = true := by decide

/-- **The text's example agrees with the table**: 18 inches, 27:00. -/
theorem table1_example : maxTime 18 = some (27 * 60) := by decide

/-- 18 inches in 27:01 fails. -/
example : passes 18 1621 = some false ∧ passes 18 1620 = some true := by decide

/-- Table 1 covers every depth from 6 to 48 once, in order. -/
theorem table1_depths : table1.map (·.1) = (List.range 43).map (· + 6) := by decide

/-- Times strictly increase with depth. -/
theorem table1_increasing : increments.all (· > 0) = true := by decide

/-- **Irregular increments.** The table's increments mostly shrink with depth,
but 8→9 in adds 108 s after 102 s, and 33→34 in adds 54 s after 48 s. -/
theorem table1_increments_irregular :
    increments.take 3 = [108, 102, 108] ∧ (increments.drop 26).take 2 = [48, 54] := by decide

/-- Appendix C: no maintenance duty before the plat is accepted. -/
theorem declaration_needs_plat (d : Declaration) (c : Bool) (e : Enhancement) :
    ownerMaintains d false c e = false := by
  simp [ownerMaintains]

/-- Only checked enhancements are covered. -/
example : ownerMaintains ⟨true, true, [.drainage]⟩ true true .lighting = false ∧
    ownerMaintains ⟨true, true, [.drainage]⟩ true true .drainage = true := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(36, "1_LID_Integrated_Management_Practices_(IMP)"), (36, "1.1_Disconnection"),
   (36, "1.1.1_Disconnecting_Roof_Runoff"), (36, "1.1.2_Disconnecting_Impervious_Surfaces"),
   (36, "1.2_Vegetated_Swale"), (36, "1.3_Vegetated_Filter_Strip"), (36, "1.3.1_Soil_Amendment"),
   (36, "1.3.2_Vegetation_Considerations"), (36, "1.3.3_Maintenance_Requirements"),
   (36, "1.4_Rainwater_Harvesting"), (36, "1.5_Bioretention_Systems_(Bioretention_Cell,_Rain_Garden,_Bioswale)"),
   (36, "1.5.1_Design_Considerations"), (36, "1.5.2_Engineered_Soil_Media"), (36, "1.5.3_Mulching"),
   (36, "1.5.4_Flow_Inlet"), (36, "1.5.5_Underdrain"), (36, "1.5.6_Positive_Overflow"),
   (36, "1.5.7_Required_Maintenance"), (36, "1.6_Permeable_Pavement_Systems"), (36, "1.6.1_Underdrain"),
   (36, "1.6.2_Required_Maintenance"), (36, "1.7_Tree_Box_Filter"), (36, "1.8_Storm_Water_Planter_Box"),
   (36, "1.9_Green_Roof"), (36, "1.9.1_Required_Maintenance"), (36, "2_LID_Landscaping_Design"),
   (36, "2.1_Soil_Amendment"), (36, "2.2_Mulching"), (36, "3_Landscape_Maintenance"),
   (36, "4.2.2_Communication"), (36, "4.2.3_Erosion_And_Sediment_Control"),
   (36, "4.2.3.1_Storm_Water_Pollution_Prevention_(SWPPP)_During_Construction"),
   (36, "4.2.4_Tree_Protection"), (36, "4.2.5_Construction_Sequencing"), (36, "4.2.6_Maintenance"),
   (36, "Objective"), (36, "Example_Site_Test_Layout_And_Design_Schematic"), (36, "Equipment_Description"),
   (36, "Test_Methodology"), (36, "Appendix_C_Maintenance_Declaration")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.EnvironmentLidPractice
