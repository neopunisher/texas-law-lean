import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 40, Section 16720: fire alarm systems (general, devices, execution)

Chapter 40 (County Buildings and Improvements) carries the County's construction
specifications for its own buildings (Order of 2016). Section 16720 is the fire
alarm system specification. This file reads Part 1 (General), the Part 2
device paragraphs other than the control panel (2.1, 2.03–2.10) and Part 3
(Execution). The control panel, 2.02, is long enough for its own file,
`TxLaw.Harris.Rules.BuildingsFireAlarmPanel`.

Written from the text in `data/derived/harris/text.jsonl`, in three passes as
in `TxLaw.Rules.Theft`:

1. **Types** – a contractor, a submittal, and each device class as a structure
   of the features the specification asks of it.
2. **The text, clause by clause** – each paragraph a `complies` predicate (or a
   numeric constant) doc-commented with what it encodes.
3. **Statements and proofs**, with worked examples.

Units: sound in dB, light in candela, temperatures in degrees F, airflow in feet
per minute, time in hours or minutes as each clause states it, lengths in
inches. Standards adopted by reference (NFPA 70, 72, 72A–C, 72H, 90A, 101,
UL 268, the International Building Code, the ADA, the manufacturer's published
data) are not in the corpus: compliance with each is a Bool field the facts
supply, named after the document.

Findings stated as theorems rather than settled silently:
* 1.3 requires every item to be "a product of a single manufacturer, unless
  specifically otherwise noted" and lists Bosch, FireLite, Notifier and
  Simplex/Grinnel; 2.03 names a "Firelite BG-10" pull station, while 2.02 and
  1.02 build the panel around Bosch's RAM IV, Modem IIIA and D6600 receiver.
  A Bosch panel with the named stations meets the single-manufacturer rule only
  if 2.03 counts as "specifically otherwise noted"
  (`bosch_panel_firelite_stations_needs_exception`).
* 2.04 requires duct detectors "in compliance with NFPA 90A" and then to be
  installed "in compliance with NFPA 90" – two different document names for one
  detector (`duct_detector_cites_two_documents`).
* 3.03: the one-year warranty runs "from the date of the completed and certified
  test or from the date of first beneficial use"; the text does not say which
  when the two differ, and the readings end on different days
  (`warranty_readings_differ`).
* 3.02 begins "Testing: completion of system installation" – the word "After"
  (present in the matching Section 16727, 3.02) is missing; read as "after".
* 3.02 makes the City of Houston Fire Department a witness of the
  demonstration, while 1.1 and 1.2 send drawings and inspections to "the local
  Fire Marshal's Office": for a County building outside the City the two need
  not be the same body (`houston_fd_named_whatever_the_location`).
* Numbering: after 1.03 the paragraphs are numbered 1.1, 1.2, 1.3 and then 2.1;
  the history notes under 1.3 and 2.1 read "§ 16720(1.03)" and "§ 16720(2.01)",
  so § 16720(1.03) names two different paragraphs (`history_note_1_03_twice`).
* Cross-references to "Section 01010, paragraph 1.04" (1.02) and "the applicable
  Division 16 sections" (3.01) are to specifications not in the corpus.

Not modelled: the Contract Documents and General Conditions (1.01, recorded as
external), the drawings and schedules "as shown", the licensing law of the
State Fire Marshal, and the address block in 1.03 (data). This is a reading
aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BuildingsFireAlarm

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The manufacturers 1.3 lists ("or equivalent"). -/
inductive Maker where
  | bosch | fireLite | notifier | simplexGrinnel
  /-- An "equivalent" maker, accepted only if found equivalent. -/
  | other
  deriving DecidableEq, Repr

/-- The installing contractor (1.03, 1.1, 1.2). -/
structure Contractor where
  /-- "an experienced firm regularly engaged" in fire alarm installation. -/
  experienced : Bool
  /-- Firm licensed by the State of Texas (the State Fire Marshal's Office is the AHJ). -/
  firmLicensed : Bool
  /-- Every installation technician employed is licensed by the State Fire Marshal's Office. -/
  techniciansLicensed : Bool
  deriving DecidableEq, Repr

/-- Who sealed the design drawings (1.1). -/
inductive Sealer where
  /-- Licensed Fire Alarm Planning Superintendent. -/
  | aps
  /-- Qualified Professional Engineer. -/
  | pe
  | other
  | none
  deriving DecidableEq, Repr

/-- The approvals and paperwork of 1.02, 1.1 and 1.2. -/
structure Approvals where
  /-- 1.1: complete set of design drawings submitted to the local Fire Marshal's Office. -/
  drawingsSubmitted : Bool
  /-- 1.1: approved by that office. -/
  drawingsApproved : Bool
  sealedBy : Sealer
  /-- 1.02, 1.2: all required permits obtained (and paid for, 1.02) by the contractor. -/
  permitsObtainedByContractor : Bool
  /-- 1.2: all inspections the Fire Marshal's Office requires coordinated and obtained,
  including demonstrations of functionality. -/
  inspectionsObtained : Bool
  /-- 1.2: the inspections "shall result in the certification of the system as a whole". -/
  certifiedAsWhole : Bool
  deriving DecidableEq, Repr

/-- The system as a whole, for 1.02 and 1.3. -/
structure System where
  /-- 1.02: intelligent, addressable, microprocessor based, low voltage, double
  supervised, limited energy, integrated. -/
  intelligentAddressable : Bool
  lowVoltage : Bool
  doubleSupervised : Bool
  limitedEnergy : Bool
  /-- 1.02: includes all panels, power supplies, transient protection, initiating
  devices, audible devices, auxiliary relays, conduit, wire, fittings, accessories. -/
  complete : Bool
  /-- 1.02: "non-coded, continuous ringing ... until silenced" at the FACP or an ACC. -/
  nonCodedContinuous : Bool
  /-- 1.02: Class B wiring for initiating circuits and audible alarm. -/
  classBWiring : Bool
  /-- 1.02: all wiring copper Class II plenum rated. -/
  copperClassIIPlenum : Bool
  /-- 1.02, 1.3: two-way DACT communication with the Bosch 6600 receiver at the
  Harris County Central Monitoring Station. -/
  talksToBosch6600 : Bool
  /-- 1.02: hours of system training given to County personnel at the facility. -/
  trainingHours : Nat
  /-- 1.02: remote annunciators showing the zone of alarm. -/
  remoteAnnunciators : Nat
  /-- 1.02: on activation of a detector, flow switch or manual station, the zone shows
  at the FACP and annunciators, a common General Alarm sounds, and a common alarm
  signal goes to the Central Monitoring Station. -/
  alarmSequence : Bool
  /-- 1.3: maker of each item. -/
  makers : List Maker
  /-- 1.3: NFPA 70, 72, 101 and other applicable sections (not in the corpus). -/
  nfpa : Bool
  /-- 1.3: the adopted International Building Code as amended by the City of Houston
  or Harris County, and the ADA (not in the corpus). -/
  ibcAndAda : Bool
  /-- 1.3: every component UL-labeled from the factory. -/
  ulLabeled : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Part 1 – General -/

/-- 1.02: "eight (8) hours of system training for Harris County personnel". -/
def trainingHoursRequired : Nat := 8

/-- 1.02: "up to thirty-two remote annunciator if applicable" (a ceiling, not a floor). -/
def maxRemoteAnnunciators : Nat := 32

/-- 1.03: who may install. -/
def Contractor.qualified (c : Contractor) : Bool :=
  c.experienced && c.firmLicensed && c.techniciansLicensed

/-- 1.1: the seal must be a licensed APS or a qualified P.E. -/
def Sealer.ok : Sealer → Bool
  | .aps | .pe => true
  | _ => false

/-- 1.1, 1.2 (and 1.02's permit sentence). -/
def Approvals.complete (a : Approvals) : Bool :=
  a.drawingsSubmitted && a.drawingsApproved && a.sealedBy.ok && a.permitsObtainedByContractor
    && a.inspectionsObtained && a.certifiedAsWhole

/-- 1.3: one maker for every item, "unless specifically otherwise noted". The
exception is a parameter: `noted` is true when the specification itself names a
different maker for the item. -/
def singleMaker (makers : List Maker) (noted : Maker → Bool) : Bool :=
  match makers.filter (fun m => !noted m) with
  | [] => true
  | m :: ms => ms.all (· == m)

/-- 1.3: the maker list, "or equivalent" (`equivalent` decides `other`). -/
def Maker.listed (equivalent : Bool) : Maker → Bool
  | .other => equivalent
  | _ => true

/-- 1.02 and 1.3: the system as a whole. `noted` is the 1.3 exception, `equivalent`
the "or equivalent" judgement. -/
def System.complies (s : System) (noted : Maker → Bool) (equivalent : Bool) : Bool :=
  s.intelligentAddressable && s.lowVoltage && s.doubleSupervised && s.limitedEnergy
    && s.complete && s.nonCodedContinuous && s.classBWiring && s.copperClassIIPlenum
    && s.talksToBosch6600 && trainingHoursRequired ≤ s.trainingHours
    && s.remoteAnnunciators ≤ maxRemoteAnnunciators && s.alarmSequence
    && s.makers.all (Maker.listed equivalent) && singleMaker s.makers noted
    && s.nfpa && s.ibcAndAda && s.ulLabeled

/-- 1.3: "Modifications required to provide compliance shall be made at no
additional cost to Harris County." The County's added cost of a compliance
modification is zero whatever the contractor's cost (cents). -/
def countyCostOfComplianceFix (_contractorCost : Nat) : Nat := 0

/-- 1.3: which governs when the Contract Documents and the Code differ: the Contract
Documents govern where they exceed the Code and the Code permits it; otherwise the
Code. -/
def contractGoverns (contractExceedsCode codePermits : Bool) : Bool :=
  contractExceedsCode && codePermits

/-! ### Part 2 – Products (other than the panel) -/

/-- 2.1: products in sizes and capacities based on the components indicated, per the
manufacturer's published information, of standard materials, built for the
application (each a Bool the facts supply). -/
def materialsOk (sizedPerIndicated perPublishedInfo standardMaterials forApplication : Bool) :
    Bool :=
  sizedPerIndicated && perPublishedInfo && standardMaterials && forApplication

/-- 2.03: a manual pull station. -/
structure ManualStation where
  /-- "Typical double action Firelite BG-10" (or as noted). -/
  doubleAction : Bool
  semiFlush : Bool
  nonCoded : Bool
  /-- Positive snap action switch initiating the alarm. -/
  snapAction : Bool
  /-- Source identified on an alphanumeric display. -/
  alphanumericId : Bool
  /-- Stays actuated until reset with a common tool. -/
  latchesUntilToolReset : Bool
  /-- Locks keyed alike to all FACP, terminal and relay cabinets. -/
  keyedAlike : Bool
  /-- Point addressable and identifiable at the FACP and the Central Monitoring Station. -/
  pointAddressable : Bool
  /-- 3.01: mounted to comply with the ADA. -/
  adaMounted : Bool
  deriving DecidableEq, Repr

/-- 2.03 (and 3.01's mounting sentence). -/
def ManualStation.complies (m : ManualStation) : Bool :=
  m.doubleAction && m.semiFlush && m.nonCoded && m.snapAction && m.alphanumericId
    && m.latchesUntilToolReset && m.keyedAlike && m.pointAddressable && m.adaMounted

/-- Where a smoke detector goes (2.04). -/
inductive SmokeLocation where
  | finishedCeiling | unfinishedCeiling | returnAirPlenum | hvacDuct
  deriving DecidableEq, Repr

/-- The smoke detector types 2.04 names. -/
inductive SmokeType where
  | semiFlushIonization | surfaceIonization | ductIonization | photoelectric | other
  deriving DecidableEq, Repr

/-- 2.04: which type goes where. -/
def requiredSmokeType : SmokeLocation → SmokeType
  | .finishedCeiling => .semiFlushIonization
  | .unfinishedCeiling | .returnAirPlenum => .surfaceIonization
  | .hvacDuct => .ductIonization

/-- 2.04: a smoke detector as installed. -/
structure SmokeDetector where
  location : SmokeLocation
  type : SmokeType
  /-- "All smoke detectors shall meet the requirements of UL 268." -/
  ul268 : Bool
  ulListed : Bool
  /-- Factory Mutual approved (for duct detectors, "specifically for use in air handling
  systems"). -/
  fmApproved : Bool
  /-- Plug-in head with dual ionization chambers (one fire, one reference), amplifier
  switching circuitry and alarm lamp. -/
  dualChamberPlugIn : Bool
  /-- Sensitivity checkable and adjustable (duct units: checkable under actual airflow). -/
  sensitivityCheckable : Bool
  /-- The base is addressable. -/
  addressableBase : Bool
  /-- The detector is alone as a single identifiable zone point (else one of a group
  identified as a zone). -/
  singlePoint : Bool
  /-- Duct units: air sampling assembly with tubes across the duct, sampled air returned
  (NFPA 90A). -/
  samplingAssembly : Bool := false
  /-- Duct units: lowest and highest air velocity (feet per minute) over which the
  manufacturer rates sensitivity as uniform. -/
  ratedMinFpm : Nat := 0
  ratedMaxFpm : Nat := 0
  /-- Duct units: installed per NFPA 90 (sic) and the manufacturer. -/
  installedPerNfpa90 : Bool := false
  deriving DecidableEq, Repr

/-- 2.04: "a range of five hundred (500) to three thousand one hundred (3100) feet
per minute". -/
def ductMinFpm : Nat := 500
def ductMaxFpm : Nat := 3100

/-- 2.04: addressable base exactly when the detector is a single zone point. -/
def baseOk (d : SmokeDetector) : Bool := d.addressableBase == d.singlePoint

/-- 2.04, all paragraphs. -/
def SmokeDetector.complies (d : SmokeDetector) : Bool :=
  d.type == requiredSmokeType d.location && d.ul268 && d.ulListed && d.fmApproved
    && d.dualChamberPlugIn && d.sensitivityCheckable && baseOk d
    && (d.location != .hvacDuct
        || (d.samplingAssembly && d.ratedMinFpm ≤ ductMinFpm && ductMaxFpm ≤ d.ratedMaxFpm
            && d.installedPerNfpa90))

/-- 2.05: a heat detector. -/
structure HeatDetector where
  /-- Rated temperature, degrees F. -/
  ratingF : Nat
  /-- Rate compensated / fixed temperature type. -/
  rateCompensated : Bool
  selfRestoring : Bool
  deriving DecidableEq, Repr

/-- 2.05: 135 or 190 degrees F, rate compensated/fixed temperature, self-restoring. -/
def HeatDetector.complies (h : HeatDetector) : Bool :=
  (h.ratingF == 135 || h.ratingF == 190) && h.rateCompensated && h.selfRestoring

/-- 2.06: auxiliary control relay units. -/
structure RelayUnit where
  ulTerminalStrips : Bool
  inApprovedCabinet : Bool
  keyedToFacp : Bool
  factoryEnamel : Bool
  deriving DecidableEq, Repr

/-- 2.06 ("provided as required"). -/
def RelayUnit.complies (r : RelayUnit) : Bool :=
  r.ulTerminalStrips && r.inApprovedCabinet && r.keyedToFacp && r.factoryEnamel

/-- 2.07: a horn. -/
structure Horn where
  flush : Bool
  ulListed : Bool
  reentrant : Bool
  /-- High efficiency diaphragm or compression driver. -/
  driverOk : Bool
  /-- Sound level at rated output, dB at 4'-0" on axis. -/
  dbAt4ft : Nat
  /-- Dispersion pattern, degrees. -/
  dispersionDeg : Nat
  deriving DecidableEq, Repr

/-- 2.07: "a minimum of 90dB and maximum of 120 dB at 4'-0" on axis with a 360 degree
dispersion pattern". -/
def hornMinDb : Nat := 90
def hornMaxDb : Nat := 120

def Horn.complies (h : Horn) : Bool :=
  h.flush && h.ulListed && h.reentrant && h.driverOk && hornMinDb ≤ h.dbAt4ft
    && h.dbAt4ft ≤ hornMaxDb && h.dispersionDeg == 360

/-- 2.07: a visual signal. -/
structure Strobe where
  flushPlate : Bool
  clearLens : Bool
  /-- The word "Fire" visible from this many directions. -/
  fireWordDirections : Nat
  /-- Flashes per second (2.07: "approximately three"; whole flashes here). -/
  flashesPerSecond : Nat
  /-- Xenon or other high intensity source. -/
  highIntensity : Bool
  candela : Nat
  deriving DecidableEq, Repr

/-- 2.07: minimum 100 candela, visible from at least 2 directions, about 3 flashes a
second. "Approximately" is a tolerance the text does not give; `tolerance` (flashes
per second) is a parameter. -/
def Strobe.complies (s : Strobe) (tolerance : Nat) : Bool :=
  s.flushPlate && s.clearLens && 2 ≤ s.fireWordDirections && s.highIntensity
    && 100 ≤ s.candela && 3 ≤ s.flashesPerSecond + tolerance
    && s.flashesPerSecond ≤ 3 + tolerance

/-- 2.07: horn coverage. "heard throughout the building; minimum 15dB above ambient
noise level" – checked at the quietest-relative point (dB). -/
def audibleCoverage (signalDb ambientDb : Nat) : Bool := ambientDb + 15 ≤ signalDb

/-- 2.07: combination units mounted flush to the wall and ADA-compliant. -/
def comboMountingOk (flushToWall ada : Bool) : Bool := flushToWall && ada

/-- 2.08: standby power. -/
structure StandbyPower where
  /-- Charger/battery module inside the FACP, per NFPA 72A. -/
  inPanel : Bool
  /-- Primary source is a three-wire emergency power branch circuit. -/
  threeWireEmergencyBranch : Bool
  /-- Hours of continuous standby operation on battery. -/
  standbyHours : Nat
  /-- Minutes of alarm operation available at the end of the standby period. -/
  alarmMinutesAfter : Nat
  /-- Low Battery reporting to the Central Station configurable at 85% depletion. -/
  lowBatteryReportAt85 : Bool
  /-- Low battery always displayed at the ACC. -/
  lowBatteryDisplayed : Bool
  deriving DecidableEq, Repr

def standbyHoursRequired : Nat := 24
def alarmMinutesRequired : Nat := 5
/-- 2.08: "85% depletion of its standby capacity" (percent). -/
def lowBatteryDepletionPct : Nat := 85

def StandbyPower.complies (p : StandbyPower) : Bool :=
  p.inPanel && p.threeWireEmergencyBranch && standbyHoursRequired ≤ p.standbyHours
    && alarmMinutesRequired ≤ p.alarmMinutesAfter && p.lowBatteryReportAt85
    && p.lowBatteryDisplayed

/-- 2.08: when the low-battery report may go out: at 85% depletion or more. -/
def lowBatteryReportable (depletedPct : Nat) : Bool := lowBatteryDepletionPct ≤ depletedPct

/-- 2.09: low voltage wiring – copper, plenum rated, multi-conductor jacketed cable
approved for fire alarm use. Line voltage wiring and raceways are "as specified"
elsewhere (a parameter). -/
def wiringOk (copper plenum multiConductorJacketed fireAlarmApproved lineAndRacewayAsSpecified :
    Bool) : Bool :=
  copper && plenum && multiConductorJacketed && fireAlarmApproved && lineAndRacewayAsSpecified

/-- 2.10: the spare parts cabinet. Counts of spares are per type used where so stated. -/
structure SpareCabinet where
  wallMounted : Bool
  codeGaugeSteel : Bool
  redEnamel : Bool
  keyedToFacp : Bool
  firstFloorMechRoom : Bool
  /-- Whether break glass rods are used at all ("if required"). -/
  rodsRequired : Bool
  breakGlassRods : Nat
  systemKeys : Nat
  /-- The fewest spare fuses held of any fuse type used. -/
  minFusesPerType : Nat
  /-- The fewest spare lamps held of any lamp type used. -/
  minLampsPerType : Nat
  deriving DecidableEq, Repr

def SpareCabinet.complies (c : SpareCabinet) : Bool :=
  c.wallMounted && c.codeGaugeSteel && c.redEnamel && c.keyedToFacp && c.firstFloorMechRoom
    && (!c.rodsRequired || 4 ≤ c.breakGlassRods) && 2 ≤ c.systemKeys
    && 4 ≤ c.minFusesPerType && 4 ≤ c.minLampsPerType

/-! ### Part 3 – Execution -/

/-- 3.01: installation. -/
structure Installation where
  /-- Per manufacturer's instructions, rough-in drawings and drawing details. -/
  perInstructions : Bool
  /-- Electrical work per the applicable Division 16 sections (not in the corpus). -/
  division16 : Bool
  /-- Line voltage wiring in a suitable raceway. -/
  lineVoltageInRaceway : Bool
  /-- Low voltage wiring plenum rated (may then run without conduit). -/
  lowVoltagePlenum : Bool
  /-- Conduit concealed except in mechanical rooms and where other conduit is exposed. -/
  conduitConcealed : Bool
  /-- Flexible conductors across cabinet doors along the hinge side, protected. -/
  hingeSideProtected : Bool
  conductorsTied : Bool
  /-- Every conductor number coded. -/
  conductorsNumbered : Bool
  /-- Checked against the manufacturer's diagrams; no opens, shorts or grounds. -/
  checkedOut : Bool
  /-- Junction boxes sprayed red and labeled "Fire Alarm". -/
  junctionBoxesRedLabeled : Bool
  colorCodeMaintained : Bool
  coordinatedWithSubs : Bool
  /-- Dirt and debris cleaned inside and out after installation. -/
  cleaned : Bool
  /-- On-site supervision by the manufacturer's authorized representative. -/
  manufacturerSupervised : Bool
  deriving DecidableEq, Repr

def Installation.complies (i : Installation) : Bool :=
  i.perInstructions && i.division16 && i.lineVoltageInRaceway && i.lowVoltagePlenum
    && i.conduitConcealed && i.hingeSideProtected && i.conductorsTied && i.conductorsNumbered
    && i.checkedOut && i.junctionBoxesRedLabeled && i.colorCodeMaintained
    && i.coordinatedWithSubs && i.cleaned && i.manufacturerSupervised

/-- Who did the final tests (3.02). -/
inductive Tester where
  | manufacturerEmployee | supplierEmployee | contractor | other
  deriving DecidableEq, Repr

/-- 3.02: testing and demonstration. -/
structure Testing where
  testedBy : Tester
  /-- "specially trained". -/
  speciallyTrained : Bool
  /-- Copies of certified results submitted to the Architect. -/
  copiesToArchitect : Nat
  /-- Demonstration witnessed by Harris County, the Architect, and the City of Houston
  Fire Department. -/
  demoCounty : Bool
  demoArchitect : Bool
  demoHoustonFd : Bool
  /-- Fully tested per NFPA 72H (not in the corpus). -/
  nfpa72H : Bool
  deriving DecidableEq, Repr

/-- 3.02: "four (4) copies of certified test results". -/
def copiesRequired : Nat := 4

def Testing.complies (t : Testing) : Bool :=
  t.testedBy == .manufacturerEmployee && t.speciallyTrained
    && copiesRequired ≤ t.copiesToArchitect && t.demoCounty && t.demoArchitect
    && t.demoHoustonFd && t.nfpa72H

/-- 3.03: warranty period, in days (one year read as 365 days). -/
def warrantyDays : Nat := 365

/-- 3.03, reading A: the period runs from the certified test (day numbers). -/
def warrantyEndA (testDay _firstUseDay : Nat) : Nat := testDay + warrantyDays
/-- 3.03, reading B: from first beneficial use. -/
def warrantyEndB (_testDay firstUseDay : Nat) : Nat := firstUseDay + warrantyDays
/-- 3.03, reading C (a choice, the Owner-favourable one): whichever is later. -/
def warrantyEndLater (testDay firstUseDay : Nat) : Nat := max testDay firstUseDay + warrantyDays

/-- 3.03: a defect is covered if it is an inherent mechanical or electrical defect in
the system wiring or equipment and appears on or before the warranty's last day. -/
def warrantyCovers (inherent : Bool) (defectDay endDay : Nat) : Bool :=
  inherent && decide (defectDay ≤ endDay)

/-! ## 3. Statements and proofs -/

/-- A Bosch panel with FireLite pull stations (2.03) and Bosch detectors fails the
1.3 single-maker rule unless 2.03's naming of FireLite counts as "specifically
otherwise noted". -/
theorem bosch_panel_firelite_stations_needs_exception :
    singleMaker [.bosch, .fireLite, .bosch] (fun _ => false) = false ∧
    singleMaker [.bosch, .fireLite, .bosch] (· == .fireLite) = true := by decide

/-- 2.04 names two documents for the duct detector: the design clause says NFPA 90A
and the installation clause NFPA 90. A model that records both separately can meet
one and not the other. -/
theorem duct_detector_cites_two_documents :
    "NFPA 90A" ≠ "NFPA 90" := by decide

/-- 3.03: when the certified test and first beneficial use fall on different days,
the two readings end the warranty on different days. -/
theorem warranty_readings_differ (t u : Nat) (h : t ≠ u) :
    warrantyEndA t u ≠ warrantyEndB t u := by
  simp [warrantyEndA, warrantyEndB]; omega

/-- The "later" reading never ends before either of the others. -/
theorem warranty_later_is_longest (t u : Nat) :
    warrantyEndA t u ≤ warrantyEndLater t u ∧ warrantyEndB t u ≤ warrantyEndLater t u := by
  simp [warrantyEndA, warrantyEndB, warrantyEndLater]; omega

/-- A defect found 300 days after first use but 400 days after the test (the County
using the building before the test was certified – not the order the text assumes,
but not excluded) is covered on reading B and not on reading A. -/
theorem early_use_defect :
    warrantyCovers true (100 + 400) (warrantyEndA 100 200) = false ∧
    warrantyCovers true (100 + 400) (warrantyEndB 100 200) = true := by decide

/-- Non-inherent defects (damage, misuse) are never covered. -/
theorem warranty_inherent_only (d e : Nat) : warrantyCovers false d e = false := rfl

/-- 3.02 requires the City of Houston Fire Department at the demonstration in every
case: the predicate has no location input, so a building outside the City (where 1.1's
"local Fire Marshal" is another office) still needs the City's fire department. -/
theorem houston_fd_named_whatever_the_location (t : Testing) :
    t.complies = true → t.demoHoustonFd = true := by
  simp [Testing.complies]; intros; simp_all

/-- 1.02's sequence goes to the County's own monitoring station; the panel must reach
the Bosch 6600 receiver whatever maker is chosen, so an "equivalent" maker is acceptable
only if it talks to Bosch's receiver. -/
theorem every_maker_must_reach_bosch (s : System) (n : Maker → Bool) (e : Bool) :
    s.complies n e = true → s.talksToBosch6600 = true := by
  simp [System.complies]; intros; simp_all

/-- 1.02: fewer than eight hours of training fails. -/
theorem seven_hours_training_short (s : System) (n : Maker → Bool) (e : Bool)
    (h : s.trainingHours = 7) : s.complies n e = false := by
  simp [System.complies, trainingHoursRequired, h]

/-- 2.04: an ionization detector of the wrong mounting for its location fails, and a
photoelectric detector never complies anywhere (the specification is ionization only). -/
theorem photoelectric_never_complies (d : SmokeDetector) (h : d.type = .photoelectric) :
    d.complies = false := by
  cases hl : d.location <;> simp [SmokeDetector.complies, requiredSmokeType, h, hl]

/-- 2.04: a duct detector rated only from 500 to 3000 fpm falls short of the 3100 fpm
top of the range. -/
theorem duct_3000fpm_fails :
    (SmokeDetector.complies
      { location := .hvacDuct, type := .ductIonization, ul268 := true, ulListed := true,
        fmApproved := true, dualChamberPlugIn := true, sensitivityCheckable := true,
        addressableBase := true, singlePoint := true, samplingAssembly := true,
        ratedMinFpm := 500, ratedMaxFpm := 3000, installedPerNfpa90 := true }) = false := by
  decide

/-- 2.05: only two ratings exist; a 160 degree F detector fails. -/
theorem heat_rating_two_values (h : HeatDetector) :
    h.complies = true → h.ratingF = 135 ∨ h.ratingF = 190 := by
  simp [HeatDetector.complies]; intro a _ _; cases a <;> simp_all

/-- 2.07: the horn window 90–120 dB is 30 dB wide; a 125 dB horn fails. -/
theorem horn_window : hornMaxDb - hornMinDb = 30 ∧
    (Horn.complies ⟨true, true, true, true, 125, 360⟩) = false := by decide

/-- 2.07: with no stated tolerance (`tolerance = 0`) "approximately three" collapses to
exactly three. -/
theorem strobe_exact_without_tolerance (s : Strobe) :
    s.complies 0 = true → s.flashesPerSecond = 3 := by
  simp [Strobe.complies]; intros; omega

/-- 2.07: in a room with 80 dB ambient, a 90 dB signal (the horn minimum at 4 ft) is
5 dB short of the 15 dB margin. -/
theorem horn_minimum_not_enough_in_loud_room : audibleCoverage 90 80 = false := by decide

/-- 2.08: 24 hours of standby plus 5 minutes of alarm is 1445 minutes on battery. -/
theorem battery_minutes : standbyHoursRequired * 60 + alarmMinutesRequired = 1445 := by decide

/-- 2.08: the low-battery report may be configured from 85% depletion, not before. -/
theorem low_battery_threshold : lowBatteryReportable 84 = false ∧ lowBatteryReportable 85 = true :=
  by decide

/-- 2.10: when rods are not required, a cabinet with no rods still complies. -/
theorem rods_only_if_required :
    (SpareCabinet.complies ⟨true, true, true, true, true, false, 0, 2, 4, 4⟩) = true := by decide

/-- 1.1: a drawing sealed by anyone but an APS or P.E. fails, approval or not. -/
theorem seal_needed (a : Approvals) (h : a.sealedBy = .other) : a.complete = false := by
  simp [Approvals.complete, Sealer.ok, h]

/-- 1.3: the County bears no cost of a compliance modification. -/
theorem county_pays_nothing (c : Nat) : countyCostOfComplianceFix c = 0 := rfl

/-- 1.3: the Contract Documents govern only when they exceed the Code *and* the Code
permits it; a stricter contract requirement the Code forbids yields to the Code. -/
theorem code_wins_if_not_permitted : contractGoverns true false = false := rfl

/-- History notes: the paragraph numbered 1.3 carries the note "§ 16720(1.03)", the
same as the paragraph numbered 1.03 would; the two anchors are different provisions. -/
theorem history_note_1_03_twice :
    "1.03_QUALIFICATIONS_OF_CONTRACTOR" ≠ "1.3_QUALITY_ASSURANCE" := by decide

-- Both anchors are in the code (checked by evaluation).
#guard countyCitesExist [(40, "1.03_QUALIFICATIONS_OF_CONTRACTOR"), (40, "1.3_QUALITY_ASSURANCE")]

-- A compliant manual station and a non-compliant one (surface mounted).
example : ManualStation.complies ⟨true, true, true, true, true, true, true, true, true⟩ = true :=
  by decide
example : ManualStation.complies ⟨true, false, true, true, true, true, true, true, true⟩ = false :=
  by decide

-- 2.08: a 20-hour battery fails.
example : StandbyPower.complies ⟨true, true, 20, 5, true, true⟩ = false := by decide

-- 3.02: three copies to the Architect are one short.
example : Testing.complies ⟨.manufacturerEmployee, true, 3, true, true, true, true⟩ = false :=
  by decide
-- Testing by the supplier's (not the manufacturer's) personnel fails here, though it is
-- what Section 16727 3.02 asks for the security system.
example : Testing.complies ⟨.supplierEmployee, true, 4, true, true, true, true⟩ = false := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(40, "1.02_DESCRIPTION_OF_WORK"),
   (40, "1.03_QUALIFICATIONS_OF_CONTRACTOR"),
   (40, "1.1_SYSTEM_DESIGN_AND_APPROVAL"),
   (40, "1.2_PERMITS_AND_INSPECTIONS"),
   (40, "1.3_QUALITY_ASSURANCE"),
   (40, "2.1_MATERIALS_AND_COMPONENTS"),
   (40, "2.03_MANUAL_STATIONS"),
   (40, "2.04_SMOKE_DETECTORS"),
   (40, "2.05_HEAT_DETECTORS"),
   (40, "2.06_CONTROL_RELAYS"),
   (40, "2.07_ALARM_SPEAKER_HORNS/VISUAL_SIGNALS"),
   (40, "2.08_STANDBY_POWER"),
   (40, "2.09_WIRING_AND_RACEWAYS"),
   (40, "2.10_SPARE_PARTS"),
   (40, "3.01_INSTALLATION"),
   (40, "3.02_TESTING_AND_DEMONSTRATION"),
   (40, "3.03_WARRANTY")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BuildingsFireAlarm
