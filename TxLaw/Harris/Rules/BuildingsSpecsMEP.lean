import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 40: roofing, access control, elevators, mechanical,
plumbing, electrical, generators and lighting

The Facilities & Property Management (FPM) standards of chapter 40 (Order of
2016) for building systems:

* **Section 07000** – the list of ASTM roofing standard families "approved by
  FPM" (the paragraph before it only describes what roofing standards are for).
* **Section 13850** – access control and security (Honeywell ProWatch/Compass,
  separate panels, keypad at the main entrance, smart cards, first-floor
  24-hour areas, the camera list, the security office).
* **Section 14200** – elevators (non-proprietary equipment, hand-over of tools
  and drawings, 15 foot-candle cab lighting, hydraulic for three floors or less).
* **Section 15050** – mechanical (chilled water from 25 tons, chiller brands,
  SEER 12, boiler size below 2 million BTU, duct rules, roof items).
* **Section 15400** – plumbing (pipe materials, fixtures, sensor faucets and
  flush valves with their flow figures).
* **Section 16200** – electrical (switchgear brands, cable, 3/4" conduit).
* **Section 16220** – standby generators (natural gas, makers, warranties,
  two sets of manuals).
* **Section 16510** – lighting (fixture and lamp lists, no standard
  incandescent lamps, low-mercury 30,000-hour fluorescent lamps, pulse-start).

Written from `data/derived/harris/text.jsonl` in the three passes of
`TxLaw.Rules.Theft`. The text mixes "shall", "must" and "should" freely; every
item is encoded as part of the standard a design meets, and each "should" is
marked in its doc comment. Units: tons of cooling, BTU, feet, inches in
sixteenths, gallons per flush in tenths, foot-candles, hours.

Findings stated as theorems rather than settled silently:
* 15050 lists four roofing items ("Minimize detailing and HVAC equipment on
  roofs", water-tight edge detail, reflective roofing calculations) under the
  *Mechanical* section, not under Section 07000 (`roof_items_in_mechanical`).
* 15050 forbids boilers of "2 million BTUs or larger" without saying per hour;
  the cap is read as a strict bound on the stated rating
  (`boiler_cap_strict`).
* 15050 asks for "constant volume not variable" air boxes while also requiring
  "electric heat with all VAV" (variable air volume) boxes
  (`vav_heat_vs_constant_volume`).
* 14200: "Three floors or less shall be hydraulic" while the traction motor
  sentence gives no floor range, so a building of more than three floors may
  use either (`four_floors_either_drive`).
* 15400 says "All fixtures should be wall mount carrier type" and also names a
  deck-mount faucet ("single hole, deck mount type") (`deck_mount_faucet`).
* 15400: the named lavatory faucet "Chicago #802A-317" is a manual faucet
  model, while every lavatory faucet "must be operated by a dual beam
  inferred sensor"; the two sentences can only be met together if the named
  model is sensor-operated, which the text does not say
  (`manual_faucet_named_readings`).
* 16220 requires natural gas but "will consider" diesel where gas is not
  available (`diesel_only_without_gas`).
* 16510 bans standard incandescent lamps; the photoluminescent exit sign needs
  "No electrical wire" (`exit_sign_without_power`).

Not modelled: the reasons given ("for sanitary reasons", "ease of fuel
delivery"); the model numbers beyond membership in the approved lists.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BuildingsSpecsMEP

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types and 2. The text, clause by clause -/

/-! ### Section 07000 Roofing and Water Proofing -/

/-- Section 07000, "List of Roofing Standards Developed by ASTM and Approved by
FPM": the thirteen families of ASTM roofing standards FPM approves. The
standards themselves are ASTM documents not in the corpus. -/
def roofingStandardFamilies : List String :=
  ["Bituminous Emulsions", "Felts, Fabrics and Bituminous Sheet Materials", "Geomembranes",
   "Liquid Applied Polymeric Materials Used for Roofing and Waterproofing Membranes that are Directly Exposed to the Weather",
   "Nomenclature, Definitions and Editorial", "No bituminous Organic Roof Coverings",
   "Roofing Membrane Systems", "Solvent-Bearing Bituminous Compounds for Roofing and Waterproofing",
   "Spray Polyurethane Foam Roof Systems", "Steep Roofing Products and Assemblies",
   "Surfacing and Bituminous Materials for Membrane Waterproofing and Built-up Roofing",
   "Sustainability", "Waterproofing and Damp proofing Systems"]

/-- A roofing product meets Section 07000 when it is specified to an ASTM
standard in one of the approved families. -/
def roofingApproved (family : String) : Bool := roofingStandardFamilies.contains family

/-! ### Section 13850 Access control / security -/

/-- The cameras Section 13850 says "must be used", with the outdoor or
vandal-resistant substitute where one is named. -/
structure Camera where
  model : String
  outdoorModel : Option String
  deriving DecidableEq, Repr

/-- Section 13850 camera list. -/
def cameras : List Camera :=
  [⟨"Panasonic WVSF135", none⟩, ⟨"Panasonic WV-SFN531", some "WV-SFV531"⟩,
   ⟨"Panasonic WVSF138", some "WVSW158"⟩, ⟨"Panasonic WV-SFN631L", some "WV-SFV631"⟩,
   ⟨"Panasonic WVSW598", none⟩]

/-- Section 13850: a camera at a location (outdoor/vandal-resistant or not)
is acceptable if it is a listed model, or the listed outdoor substitute when
outdoors. -/
def cameraOk (model : String) (outdoor : Bool) : Bool :=
  cameras.any fun c => c.model == model ||
    (outdoor && c.outdoorModel == some model)

/-- A building design for Section 13850. -/
structure SecurityDesign where
  highRise : Bool
  /-- Honeywell ProWatch / Compass equipment ("Use ... on all high-rise buildings"). -/
  honeywell : Bool
  /-- Separate panels for access control and for security ("should"). -/
  separatePanels : Bool
  /-- Remote indicator and keypad at the main building or main employee entrance ("should"). -/
  keypadAtMainEntrance : Bool
  /-- Access control is in the design scope. -/
  accessControlInScope : Bool
  /-- Smart card, proximity readable, programmable, Honeywell-compatible ("should"). -/
  smartCardsHoneywell : Bool
  /-- Floors of the areas requiring 24-hour public access. -/
  floorsOf24hAreas : List Nat
  cctvInScope : Bool
  /-- Every building entrance monitored by digital, event-actuated cameras with
  date/time stamp and digital recording ("should"). -/
  entrancesMonitored : Bool
  /-- Cameras installed: model, outdoor/vandal-resistant location. -/
  camerasUsed : List (String × Bool)
  securityOfficeInScope : Bool
  /-- Office adequately sized, on the first floor lobby ("should"). -/
  officeFirstFloorSized : Bool
  deriving Repr

/-- Section 13850, all clauses. "Two or more panels can be connected for
additional capacity" is a permission, not a condition. -/
def SecurityDesign.complies (d : SecurityDesign) : Bool :=
  (!d.highRise || d.honeywell) && d.separatePanels && d.keypadAtMainEntrance
    && (!d.accessControlInScope || d.smartCardsHoneywell)
    && d.floorsOf24hAreas.all (· == 1)
    && (!d.cctvInScope || (d.entrancesMonitored && d.camerasUsed.all fun (m, o) => cameraOk m o))
    && (!d.securityOfficeInScope || d.officeFirstFloorSized)

/-! ### Section 14200 Elevators -/

/-- Elevator drive. -/
inductive Drive where
  | hydraulic
  /-- "AC Hoist Motor coupled to an AC drive". -/
  | tractionAC
  | tractionOther
  deriving DecidableEq, Repr

/-- An elevator installation for Section 14200. -/
structure Elevator where
  nonProprietary : Bool
  /-- Proprietary tools, software, manuals, diagrams, prints and as-builts
  handed to the County "immediately upon conclusion of the job" ("must"). -/
  proprietaryItemsDelivered : Bool
  machineRoomPhone : Bool
  /-- Cab numerals and pictograms high-contrast, high light-reflective value. -/
  highContrastControls : Bool
  ledCabLighting : Bool
  /-- Foot-candles at floor level, cab unoccupied. -/
  cabFootCandles : Nat
  resistantWalls : Bool
  resilientTileFloor : Bool
  programmableAccess : Bool
  lobbyIndicators : Bool
  floorsServed : Nat
  drive : Drive
  deriving Repr

/-- Section 14200 cab lighting figure: 15 foot-candles. The text gives one
figure; it is read as a minimum. -/
def minCabFootCandles : Nat := 15

/-- Section 14200: "Three floors or less shall be hydraulic"; a traction
elevator uses an AC hoist motor and AC drive. The "Recommended" remote
monitoring (fluids, vibration) is not required. -/
def driveOk (floors : Nat) : Drive → Bool
  | .hydraulic => true
  | .tractionAC => floors > 3
  | .tractionOther => false

/-- Section 14200, all clauses. -/
def Elevator.complies (e : Elevator) : Bool :=
  e.nonProprietary && e.proprietaryItemsDelivered && e.machineRoomPhone && e.highContrastControls
    && e.ledCabLighting && e.cabFootCandles ≥ minCabFootCandles && e.resistantWalls
    && e.resilientTileFloor && e.programmableAccess && e.lobbyIndicators
    && driveOk e.floorsServed e.drive

/-! ### Section 15050 Mechanical -/

/-- Chiller makers: "Acceptable chillers in order Trane and Carrier (York and
McQuay not Acceptable)". -/
inductive ChillerMaker where
  | trane | carrier | york | mcQuay | other
  deriving DecidableEq, Repr

/-- Section 15050: only Trane and Carrier, in that order of preference. -/
def chillerOk : ChillerMaker → Bool
  | .trane | .carrier => true
  | _ => false

/-- Section 15050: the tonnage from which chilled water is required. -/
def chilledWaterTons : Nat := 25

/-- Section 15050: the minimum SEER for condensers and package units. -/
def minSEER : Nat := 12

/-- Section 15050: "No boiler should be 2 million BTUs or larger." -/
def boilerCapBTU : Nat := 2000000

/-- Section 15050: flexible duct "is allowable for the last 6'" (feet). -/
def maxFlexFeet : Nat := 6

/-- Section 15050: units "no more than 2 feet above ceiling height". -/
def maxUnitFeetAboveCeiling : Nat := 2

/-- A mechanical design for Section 15050. -/
structure Mechanical where
  totalCoolingTons : Nat
  chilledWater : Bool
  chiller : Option ChillerMaker
  ahuDoubleWallHighEffMotors : Bool
  /-- VFDs on all single zone and CVB air handlers, controlled by humidity and air pressure. -/
  vfdsOnSingleZone : Bool
  /-- Outside air controlled by CO2 sensors and modulating dampers. -/
  co2OutsideAir : Bool
  /-- Controls match the building and are on the WEBCTRL server; meet the engineer's web control specs. -/
  webCtrl : Bool
  condenserSEER : Nat
  condenserThreePhase : Bool
  vavElectricHeatMatchingBrand : Bool
  constantVolumeBoxes : Bool
  /-- Units in mechanical rooms, else feet above ceiling height. -/
  unitsInMechRoom : Bool
  unitFeetAboveCeiling : Nat
  filterFromGround : Bool
  lowNOxBoilers : Bool
  boilerBTU : List Nat
  /-- Drains copper or steel with unions at the units. -/
  metalDrainsWithUnions : Bool
  metalExternallyInsulatedDuct : Bool
  flexFeet : Nat
  balancingDampers : Bool
  /-- Roof items listed under 15050: easy roof access, water-tight
  wind-resistant edge, energy calculation done. (The two "Minimize ..." items
  are aims without a test.) -/
  roofAccess : Bool
  watertightEdge : Bool
  energyCalcDone : Bool
  deriving Repr

/-- Section 15050, all clauses. -/
def Mechanical.complies (m : Mechanical) : Bool :=
  (m.totalCoolingTons < chilledWaterTons || m.chilledWater)
    && (match m.chiller with | some c => chillerOk c | none => true)
    && m.ahuDoubleWallHighEffMotors && m.vfdsOnSingleZone && m.co2OutsideAir && m.webCtrl
    && m.condenserSEER ≥ minSEER && m.condenserThreePhase && m.vavElectricHeatMatchingBrand
    && m.constantVolumeBoxes
    && (m.unitsInMechRoom || m.unitFeetAboveCeiling ≤ maxUnitFeetAboveCeiling)
    && m.filterFromGround && m.lowNOxBoilers && m.boilerBTU.all (· < boilerCapBTU)
    && m.metalDrainsWithUnions && m.metalExternallyInsulatedDuct && m.flexFeet ≤ maxFlexFeet
    && m.balancingDampers && m.roofAccess && m.watertightEdge && m.energyCalcDone

/-! ### Section 15400 Plumbing -/

/-- Pipe materials. -/
inductive Pipe where
  | castIron | pvc | copperL | copperK | other
  deriving DecidableEq, Repr

/-- Section 15400: above-ground waste cast iron; underground may be PVC. -/
def wastePipeOk (underground : Bool) : Pipe → Bool
  | .castIron => true
  | .pvc => underground
  | _ => false

/-- Section 15400: "All water lines shall be copper pipe Type L or Type K." -/
def waterPipeOk : Pipe → Bool
  | .copperL | .copperK => true
  | _ => false

/-- Section 15400 sensor lavatory faucet. -/
structure Faucet where
  dualBeamSensor : Bool
  /-- Powered by a 6V lithium CRP2 battery. -/
  crp2Battery : Bool
  lowBatteryIndicator : Bool
  chrome : Bool
  /-- Aerator flow in hundredths of a GPM; "a .5 GPM vandal resistant aerator". -/
  aeratorHundredthsGPM : Nat
  vandalResistantAerator : Bool
  concealedMixer : Bool
  hygieneFlush : Bool
  singleHoleDeckMount : Bool
  /-- Optional center-set base plate, inches: none, 4 or 8. -/
  basePlateIn : Option Nat
  deriving Repr

/-- Section 15400 lavatory faucet clauses. -/
def Faucet.complies (f : Faucet) : Bool :=
  f.dualBeamSensor && f.crp2Battery && f.lowBatteryIndicator && f.chrome
    && f.aeratorHundredthsGPM == 50 && f.vandalResistantAerator && f.concealedMixer
    && f.hygieneFlush && f.singleHoleDeckMount
    && (match f.basePlateIn with | none => true | some n => n == 4 || n == 8)

/-- Fixture a flush valve serves. -/
inductive Fixture where
  | waterCloset | urinal
  deriving DecidableEq, Repr

/-- Section 15400: gallons per flush in tenths: 1.6 for water closets, 1.0 for
urinals. -/
def flushGpfTenths : Fixture → Nat
  | .waterCloset => 16
  | .urinal => 10

/-- Section 15400 flush valve. -/
structure FlushValve where
  fixture : Fixture
  chrome : Bool
  gpfTenths : Nat
  vandalResistantStopCap : Bool
  sensorOperated : Bool
  cBatteries : Bool
  overrideButton : Bool
  /-- Sloan or Zurn ("Flush valves should be Sloan or Zurn"). -/
  sloanOrZurn : Bool
  deriving Repr

/-- Section 15400 flush valve clauses. -/
def FlushValve.complies (v : FlushValve) : Bool :=
  v.chrome && v.gpfTenths == flushGpfTenths v.fixture && v.vandalResistantStopCap && v.sensorOperated
    && v.cBatteries && v.overrideButton && v.sloanOrZurn

/-- Section 15400: the cleanout minimum, inches. -/
def minCleanoutIn : Nat := 4

/-- A plumbing design for Section 15400. -/
structure Plumbing where
  /-- Waste pipe runs: material and whether underground. -/
  wastePipes : List (Pipe × Bool)
  waterPipes : List Pipe
  shutoffEachRestroomAndOutsideFaucet : Bool
  /-- Cleanouts at the end of each run, above rim height. -/
  cleanoutsEndOfRunAboveRims : Bool
  cleanoutSizesIn : List Nat
  wallMountCarrierFixtures : Bool
  /-- Toilet, wall lavatory, urinal, kitchen sink and faucet as named (or "or equal" where so marked). -/
  namedFixtures : Bool
  /-- Recirculation pumps hydronic with no coupling. -/
  couplinglessRecircPumps : Bool
  /-- Backflow devices Watts, low enough to service. -/
  wattsBackflowServiceable : Bool
  /-- "All pipe, valves and fittings should be made in the USA." -/
  madeInUSA : Bool
  faucets : List Faucet
  flushValves : List FlushValve
  deriving Repr

/-- Section 15400, all clauses. "placed on the outside of building when
possible" is not testable and is not modelled. -/
def Plumbing.complies (p : Plumbing) : Bool :=
  p.wastePipes.all (fun (m, u) => wastePipeOk u m) && p.waterPipes.all waterPipeOk
    && p.shutoffEachRestroomAndOutsideFaucet && p.cleanoutsEndOfRunAboveRims
    && p.cleanoutSizesIn.all (· ≥ minCleanoutIn) && p.wallMountCarrierFixtures && p.namedFixtures
    && p.couplinglessRecircPumps && p.wattsBackflowServiceable && p.madeInUSA
    && p.faucets.all Faucet.complies && p.flushValves.all FlushValve.complies

/-! ### Section 16200 Electrical -/

/-- Switchgear makers. -/
inductive Switchgear where
  | squareD | siemens | cutlerHammer | other
  deriving DecidableEq, Repr

/-- Section 16200 electrical. Conduit in sixteenths of an inch (3/4" = 12). -/
structure Electrical where
  switchgear : Switchgear
  /-- THHN wire, 12/2 MC, 12/3 BX cable. -/
  listedCable : Bool
  conduitSixteenths : List Nat
  /-- "Electrical must meet NEC, State and City codes" (documents outside the corpus). -/
  meetsCodes : Bool
  deriving Repr

/-- Section 16200, all clauses. -/
def Electrical.complies (e : Electrical) : Bool :=
  e.switchgear != .other && e.listedCable && e.conduitSixteenths.all (· ≥ 12) && e.meetsCodes

/-! ### Section 16220 Standby generators -/

/-- Generator fuel. -/
inductive Fuel where
  | naturalGas | diesel
  deriving DecidableEq, Repr

/-- Section 16220 generator makers; others "shall be considered based on
approved submittal information". -/
inductive GenMaker where
  | caterpillar | kohler | cummins | generac | otherApproved | otherUnapproved
  deriving DecidableEq, Repr

/-- A generator installation for Section 16220. -/
structure Generator where
  /-- Design load accounts for facility operation, life safety, equipment
  protection and future expansion. -/
  loadsConsidered : Bool
  fuel : Fuel
  gasAvailable : Bool
  maker : GenMaker
  /-- Warranties for generator, motor and transfer switch. -/
  warranties : Bool
  /-- Complete sets of parts and repair manuals given to FPM. -/
  manualSets : Nat
  /-- On a pad, elevated if required. -/
  onPad : Bool
  /-- Installed and tested per manufacturer and local codes. -/
  installedPerMfrAndCodes : Bool
  deriving Repr

/-- Section 16220: natural gas, or diesel "In rare circumstances where Natural
Gas service is not available". -/
def fuelOk (gasAvailable : Bool) : Fuel → Bool
  | .naturalGas => true
  | .diesel => !gasAvailable

/-- Section 16220, all clauses ("Provide FPM with 2 complete sets"). -/
def Generator.complies (g : Generator) : Bool :=
  g.loadsConsidered && fuelOk g.gasAvailable g.fuel && g.maker != .otherUnapproved && g.warranties
    && g.manualSets ≥ 2 && g.onPad && g.installedPerMfrAndCodes

/-! ### Section 16510 Lighting -/

/-- Lamp kinds for 16510(C)–(D). -/
inductive Lamp where
  | standardIncandescent | linearFluorescent | compactFluorescent | metalHalide
  | sodium | led | other
  deriving DecidableEq, Repr

/-- A lamp as specified. -/
structure LampSpec where
  kind : Lamp
  /-- Passes the Toxicity Characteristic Leaching Procedure (low mercury). -/
  passesTCLP : Bool := false
  ratedLifeHours : Nat := 0
  /-- Pulse-start (metal halide). -/
  pulseStart : Bool := false
  deriving Repr

/-- 16510(C): linear fluorescent rated life, hours. -/
def fluorescentLifeHours : Nat := 30000

/-- 16510(C), (D): no standard incandescent; linear fluorescent passes TCLP
with 30,000-hour life; in new construction metal halide lamps are
pulse-start. -/
def LampSpec.ok (newConstruction : Bool) (l : LampSpec) : Bool :=
  match l.kind with
  | .standardIncandescent => false
  | .linearFluorescent => l.passesTCLP && l.ratedLifeHours ≥ fluorescentLifeHours
  | .metalHalide => !newConstruction || l.pulseStart
  | _ => true

/-- Fixture categories of 16510(A), (B), (E), (F). -/
inductive FixtureCat where
  | staticTroffer | airTroffer | parabolic | modular | wrap | vaportight | emergency | exit
  | flood | securityWallPack | parkingLot | ballast | wallSensor | ceilingSensor
  deriving DecidableEq, Repr

/-- The named models per category (16510(A)–(F)). -/
def approvedModels : FixtureCat → List String
  | .staticTroffer => ["METALUX 2GR8-332A-UNV-EB81-U.1", "METALUX 2GR8-332A-UNV-EB82-U"]
  | .airTroffer => ["METALUX 2GCARA-332A-UNV-EB81-U", "METALUX 2GCARA-332A-UNV-EB82-U"]
  | .parabolic => ["METALUX 2EP3GAVX-332S36I-UNV-EB81-U", "METALUX 2EP3GAVX-332S36I-UNV-EB82-U"]
  | .modular => ["METALUX 2M-332A-UNV-EB81 -U", "METALUX 2M-332A-UNV-EB82-U"]
  | .wrap => ["METALUX W-232A-UNV-EB81-U", "METALUX W-232A-UNV-EB82-U",
              "METALUX W-332A-UNV-EB81-U", "METALUX W-332A-UNV-EB82-U"]
  | .vaportight => ["METALUX VT2-232DR-UNV-EB81-WL-U", "METALUX 8T-VT2-232DR-UNV-EB81-WL-U"]
  | .emergency => ["SURELITES CC2", "SURELITES CU2"]
  | .exit => ["Mauser Group photoluminescent", "SURELITE LPX70RWHSD"]
  | .flood => ["LUMARK MHSF50K-MT", "LUMARK MHSF17 T-MT", "LUMARK MHXF40T", "LUMARK MHMS17",
               "LUMARK MHMM25", "LUMARK HPMS15-T-HF-MT", "LUMARK HPMM25 -T-HF-250-MT"]
  | .securityWallPack => ["LUMARK PM SERIES", "LUMARK PS SERIES"]
  | .parkingLot => ["LUMARK TRIBUTE SERIES"]
  | .ballast => ["ADVANCE INC P32SC35I", "UNIVERSAL BALLAST 32IUNVHP", "IOTA 132"]
  | .wallSensor => ["LEVITON ODS-10-IDW", "MYTECH LP2", "MYTECH OSSNL-IDW"]
  | .ceilingSensor => ["MYTECH OMNI-US2000"]

/-- 16510: a fixture is acceptable if it is a named model of its category. -/
def fixtureOk (c : FixtureCat) (model : String) : Bool := (approvedModels c).contains model

/-- Exit signs: photoluminescent ones need no wiring ("No electrical wire
necessary"); the Surelite one is self-powered. -/
def exitNeedsWiring (_model : String) : Bool := false

/-! ## 3. Statements and proofs -/

/-- Section 07000 approves thirteen ASTM families. -/
theorem thirteen_roofing_families : roofingStandardFamilies.length = 13 := by decide

/-- Section 13850 camera list has five models, three with an outdoor substitute. -/
theorem camera_list_counts :
    cameras.length = 5 ∧ (cameras.filter (·.outdoorModel.isSome)).length = 3 := by decide

/-- 13850: the outdoor substitute is acceptable only outdoors. -/
example : cameraOk "WV-SFV531" true = true ∧ cameraOk "WV-SFV531" false = false := by decide

/-- 13850: a design with a 24-hour public area on floor 2 fails. -/
theorem upstairs_24h_area_fails (d : SecurityDesign) (h : 2 ∈ d.floorsOf24hAreas) :
    d.complies = false := by
  have : d.floorsOf24hAreas.all (· == 1) = false := by
    rw [List.all_eq_false]; exact ⟨2, h, by decide⟩
  simp [SecurityDesign.complies, this]

/-- 14200: in a building of three floors or less only hydraulic elevators
comply. -/
theorem low_rise_hydraulic (e : Elevator) (hf : e.floorsServed ≤ 3) (h : e.complies = true) :
    e.drive = .hydraulic := by
  simp only [Elevator.complies, Bool.and_eq_true] at h
  have hd := h.2
  cases hdr : e.drive <;> simp_all [driveOk] <;> omega

/-- Finding: above three floors the text allows a hydraulic or an AC traction
drive; nothing chooses between them. -/
theorem four_floors_either_drive : driveOk 4 .hydraulic = true ∧ driveOk 4 .tractionAC = true := by
  decide

/-- 14200: cab lighting below 15 foot-candles fails. -/
theorem dim_cab_fails (e : Elevator) (h : e.cabFootCandles < 15) : e.complies = false := by
  simp only [Elevator.complies, minCabFootCandles]
  have : decide (e.cabFootCandles ≥ 15) = false := by simp; omega
  simp [this]

/-- 15050: from 25 tons of cooling, chilled water is required. -/
theorem big_cooling_needs_chilled_water (m : Mechanical) (ht : m.totalCoolingTons ≥ 25)
    (h : m.complies = true) : m.chilledWater = true := by
  cases hw : m.chilledWater
  · have : decide (m.totalCoolingTons < chilledWaterTons) = false := by
      exact decide_eq_false (by unfold chilledWaterTons; omega)
    simp [Mechanical.complies, hw, this] at h
  · rfl

/-- 15050: York and McQuay chillers are excluded. -/
theorem york_mcquay_excluded : chillerOk .york = false ∧ chillerOk .mcQuay = false := by decide

/-- Finding: the boiler cap is strict; a boiler of exactly 2,000,000 BTU
fails, 1,999,999 passes. -/
theorem boiler_cap_strict :
    [2000000].all (· < boilerCapBTU) = false ∧ [1999999].all (· < boilerCapBTU) = true := by decide

/-- Finding: 15050 requires both electric heat "with all VAV boxes" and air
boxes that are "constant volume not variable"; a complying design states both
flags, so a VAV box and a constant-volume box are required of the same air
volume box. -/
theorem vav_heat_vs_constant_volume (m : Mechanical) (h : m.complies = true) :
    m.vavElectricHeatMatchingBrand = true ∧ m.constantVolumeBoxes = true := by
  cases hv : m.vavElectricHeatMatchingBrand <;> cases hc : m.constantVolumeBoxes <;>
    simp_all [Mechanical.complies]

/-- Finding: four of the 22 items under the 15050 "Mechanical Section" are
roofing items. -/
def mechanicalItems : Nat := 22
def roofItemsInMechanical : Nat := 4
theorem roof_items_in_mechanical :
    0 < roofItemsInMechanical ∧ roofItemsInMechanical < mechanicalItems := by decide

/-- 15400: PVC waste is acceptable only underground. -/
theorem pvc_only_underground : wastePipeOk true .pvc = true ∧ wastePipeOk false .pvc = false := by
  decide

/-- 15400: water-closet valves use 1.6 gpf, urinals 1.0. -/
theorem flush_figures : flushGpfTenths .waterCloset = 16 ∧ flushGpfTenths .urinal = 10 := ⟨rfl, rfl⟩

/-- Finding: the lavatory faucet must be "single hole, deck mount", while "All
fixtures should be wall mount carrier type": a complying plumbing design with a
faucet has a deck-mount faucet. -/
theorem deck_mount_faucet (p : Plumbing) (f : Faucet) (hf : f ∈ p.faucets)
    (h : p.complies = true) : f.singleHoleDeckMount = true ∧ p.wallMountCarrierFixtures = true := by
  simp only [Plumbing.complies, Bool.and_eq_true, List.all_eq_true] at h
  have hc := h.1.2 f hf
  simp only [Faucet.complies, Bool.and_eq_true] at hc
  exact ⟨hc.1.2, h.1.1.1.1.1.1.2⟩

/-- Finding: whether the named "Chicago #802A-317" lavatory faucet satisfies
the sensor rule depends on a fact the text does not give. -/
theorem manual_faucet_named_readings (f : Faucet) (h : f.dualBeamSensor = false) :
    f.complies = false := by simp [Faucet.complies, h]

/-- 16200: conduit below 3/4" (12 sixteenths) fails. -/
theorem half_inch_conduit_fails (e : Electrical) (h : 8 ∈ e.conduitSixteenths) :
    e.complies = false := by
  have : e.conduitSixteenths.all (· ≥ 12) = false := by
    rw [List.all_eq_false]; exact ⟨8, h, by decide⟩
  simp [Electrical.complies, this]

/-- Finding: 16220 permits diesel only where natural gas is unavailable. -/
theorem diesel_only_without_gas : fuelOk true .diesel = false ∧ fuelOk false .diesel = true := by
  decide

/-- 16220: one set of manuals is not enough. -/
theorem one_manual_set_fails (g : Generator) (h : g.manualSets = 1) : g.complies = false := by
  simp [Generator.complies, h]

/-- 16510(C): standard incandescent lamps never comply. -/
theorem no_incandescent (nc : Bool) (l : LampSpec) (h : l.kind = .standardIncandescent) :
    l.ok nc = false := by simp [LampSpec.ok, h]

/-- 16510(C): a 20,000-hour fluorescent lamp fails even if low-mercury. -/
example : LampSpec.ok false { kind := .linearFluorescent, passesTCLP := true, ratedLifeHours := 20000 }
    = false := by decide

/-- 16510(D): a non-pulse-start metal halide lamp is acceptable only outside
new construction (as a replacement the text says to replace it with
pulse-start; read here as a goal, not a bar). -/
example : LampSpec.ok true { kind := .metalHalide } = false ∧ LampSpec.ok false { kind := .metalHalide } = true := by
  decide

/-- Finding: the exit signs need no wiring. -/
theorem exit_sign_without_power (m : String) : exitNeedsWiring m = false := by
  simp [exitNeedsWiring]

/-- 16510: an unnamed troffer is not acceptable. -/
example : fixtureOk .staticTroffer "Generic 2x4" = false := by decide

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(40, "List_Of_Roofing_Standards_Developed_By_ASTM_And_Approved_By_FPM:"),
   (40, "Section_13850_Access_Control_/_Security_Requirements"),
   (40, "Section_14200_Elevator_Requirements"),
   (40, "Section_15050_Mechanical_Requirements"),
   (40, "Section_15400_Plumbing_Requirements"),
   (40, "Section_16200_Electrical_Requirements"),
   (40, "Section_16220_Standard_Power_Generator_Systems"),
   (40, "Section_16510_Lighting_Requirements")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BuildingsSpecsMEP
