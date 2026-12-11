import TxLaw.Harris.Rules.Core
import TxLaw.Harris.Rules.Alarms

/-!
# Harris County Code ch. 40, Section 16727: security monitoring (intrusion) system

The County's specification for the intrusion alarm in its own buildings (Order
of 2016, § 16727), Parts 1 to 3 (1.02–3.03; 1.01 only applies the Contract
Documents and is recorded as external). Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – the installer, the submittals, each component as a structure of
   the model and features the text names.
2. **The text, clause by clause** – one `complies` test per paragraph.
3. **Statements and proofs**, with worked examples.

Units: inches, hours, characters, days as each clause states them. The named
models (Honeywell Vista V128BPTSIA, 6160, 7847i-E, IS2500 SN, 5899; Lantronix
UDS1100) are compared by name; "or equal" is a parameter.

Findings stated as theorems rather than settled silently:
* 2.02: "Occurrence of a fault in wiring on any supervised circuit within the
  system shall result in the following actions and indications." – no actions
  follow; the next sentence is about night-set intrusion alarms. The required
  fault response is empty (`wiring_fault_response_empty`).
* 3.01 "Wiring" is the fire alarm paragraph copied: "as specified for the fire
  alarm system", "Install fire alarm system line voltage wiring", "Conceal fire
  alarm system conduit". Read literally it puts no wiring duty on the security
  system (`wiring_paragraph_names_fire_alarm`); read as intended it does. Both
  readings are given (`literalWiringDuty`, `intendedWiringDuty`).
* 1.02 requires "the standard products of Honeywell Intrusion System"; 1.06 lets
  equipment other than the control panel and control devices be substituted with
  written approval; 2.04 names a Lantronix communicator. All equipment cannot be
  Honeywell and the communicator Lantronix
  (`lantronix_communicator_not_honeywell`).
* 2.03's option "Instant of Delay Zone" is read as "Instant or Delay Zone".
* 2.05 asks for a "nickel-cadium" battery (nickel-cadmium) and an 8-hour standby;
  the fire alarm specification asks for 24 hours plus 5 minutes of alarm
  (`security_standby_third_of_fire`).
* 1.05 makes the Houston Police Department Alarm Detail the AHJ for every
  installation. The County's own alarm permit rules (ch. 9) do not apply to
  premises occupied by Harris County (Alarms Sec 1), so no Sheriff permit is
  needed for a County building wherever it is (`county_building_outside_ch9`),
  and the spec names HPD even for a building outside the City of Houston.
* 3.03 runs the guarantee "from the date of project completion as determined by
  the Architect"; the fire alarm warranty (16720, 3.03) runs from the certified
  test or first beneficial use. The same building can have its two alarm
  warranties end on different days (`two_warranties_differ`).
* 3.02 has testing by the "security system supplier"'s personnel; 16720, 3.02
  requires the fire alarm manufacturer's.
* Cross-reference: "Section 01300" (1.06) is not in the corpus.

Not modelled: the address blocks in 1.04 and 1.05 (data); UL standards (a Bool).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BuildingsIntrusion

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Equipment makers that matter to the text. -/
inductive Maker where
  | honeywell | lantronix | other
  deriving DecidableEq, Repr

/-- A component as furnished: its maker, its model (by name), and whether it is the
named model or an approved equal. -/
structure Item where
  maker : Maker
  model : String
  deriving DecidableEq, Repr

/-- The installer (1.04). -/
structure Installer where
  experienced : Bool
  /-- Firm licensed by the State (DPS is the AHJ for security alarm licensure). -/
  firmLicensedByDps : Bool
  techniciansLicensedByDps : Bool
  deriving DecidableEq, Repr

/-- Paperwork: 1.03, 1.05, 1.06, 1.07. -/
structure Paperwork where
  /-- 1.03: proof of UL conformance submitted. -/
  ulProof : Bool
  /-- 1.03: the proof is a UL label/seal or a listing in the UL Security Protection
  Equipment List (accepted as evidence); other proof is at the County's judgement. -/
  ulLabelOrListing : Bool
  /-- 1.05: contractor provided all required permits. -/
  permits : Bool
  /-- 1.05: inspections required by HPD obtained, incl. demonstrations, ending in
  certification of the system as a whole. -/
  hpdInspections : Bool
  certified : Bool
  /-- 1.07: point-to-point wiring diagram (equipment, terminations, routing, size) with
  the shop drawings. -/
  pointToPointDiagram : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- 1.04. -/
def Installer.qualified (i : Installer) : Bool :=
  i.experienced && i.firmLicensedByDps && i.techniciansLicensedByDps

/-- 1.03: UL conformance is shown by proof; a label/seal or listing "will be accepted".
`otherProofAccepted` is the County's call on any other proof. -/
def ulShown (p : Paperwork) (otherProofAccepted : Bool) : Bool :=
  p.ulProof && (p.ulLabelOrListing || otherProofAccepted)

/-- 1.03, 1.05, 1.07 together. -/
def Paperwork.complete (p : Paperwork) (otherProofAccepted : Bool) : Bool :=
  ulShown p otherProofAccepted && p.permits && p.hpdInspections && p.certified
    && p.pointToPointDiagram

/-- 1.02: the system as a whole. -/
structure System where
  /-- All components, interfaces and communications links (modems, repeaters, ...). -/
  complete : Bool
  /-- Compatible with and able to communicate to the Harris County Central Monitoring
  System. -/
  talksToCentral : Bool
  /-- In full compliance with applicable local and national codes. -/
  codes : Bool
  multiplexed : Bool
  supervised : Bool
  lowVoltage : Bool
  solidState : Bool
  modular : Bool
  /-- 2.02: power limited. -/
  powerLimited : Bool
  deriving DecidableEq, Repr

def System.complies (s : System) : Bool :=
  s.complete && s.talksToCentral && s.codes && s.multiplexed && s.supervised && s.lowVoltage
    && s.solidState && s.modular && s.powerLimited

/-- 1.02: every item a Honeywell standard product. -/
def allHoneywell (items : List Item) : Bool := items.all (·.maker == .honeywell)

/-- 1.06: the control panel and control devices must be Honeywell; other equipment as
specified, or a substitute with written approval (Section 01300, not in the corpus)
that "complies in all respects to the operational requirements". -/
def substitutionOk (isControl isAsSpecified writtenApproval meetsOperational : Bool)
    (i : Item) : Bool :=
  if isControl then i.maker == .honeywell
  else isAsSpecified || (writtenApproval && meetsOperational)

/-- 2.02: what an alarm from a monitored door or area must do. -/
structure AlarmResponse where
  /-- Origin shown on the arming station's display. -/
  originDisplayed : Bool
  /-- An adjustable time delay starts. -/
  delayStarted : Bool
  delayAdjustable : Bool
  /-- All audible signals sound when the delay expires. -/
  audiblesAtExpiry : Bool
  deriving DecidableEq, Repr

def AlarmResponse.complies (r : AlarmResponse) : Bool :=
  r.originDisplayed && r.delayStarted && r.delayAdjustable && r.audiblesAtExpiry

/-- 2.02: the actions required on a wiring fault on a supervised circuit, as printed:
"shall result in the following actions and indications." followed by none. -/
def wiringFaultActions : List String := []

/-- 2.02: in the night set condition, an intrusion device's alarm must transmit an
intrusion signal to the County central station and sound local security signals. -/
def nightSetOk (nightSet transmitted localSounded : Bool) : Bool :=
  !nightSet || (transmitted && localSounded)

/-- 2.03: the zone programming options. -/
inductive ZoneOption where
  | alarm | instantOrDelay | interiorOrPerimeter | twentyFourHourOrControlled | subZone
  | shuntOrPriority | silentSteadyPulsed | localOrReporting | keypadCustomDisplay
  deriving DecidableEq, Repr

def zoneOptionsRequired : List ZoneOption :=
  [.alarm, .instantOrDelay, .interiorOrPerimeter, .twentyFourHourOrControlled, .subZone,
   .shuntOrPriority, .silentSteadyPulsed, .localOrReporting, .keypadCustomDisplay]

/-- 2.03: the control panel. -/
structure ControlPanel where
  item : Item
  ulListed : Bool
  zones : Nat
  /-- Each zone programmed individually. -/
  perZoneProgramming : Bool
  options : List ZoneOption
  deriving DecidableEq, Repr

/-- 2.03: "a Vista UL listed Turbo Series model V128BPTSIA with 128 separate protection
zones". No "or equal" here. -/
def ControlPanel.complies (c : ControlPanel) : Bool :=
  c.item == ⟨.honeywell, "V128BPTSIA"⟩ && c.ulListed && 128 ≤ c.zones && c.perZoneProgramming
    && zoneOptionsRequired.all c.options.contains

/-- 2.04: the communicator. -/
structure Communicator where
  item : Item
  /-- Power over Ethernet version. -/
  poe : Bool
  rs232 : Bool
  rs485 : Bool
  rj45Lan : Bool
  deriving DecidableEq, Repr

def Communicator.complies (c : Communicator) : Bool :=
  c.item == ⟨.lantronix, "UDS1100"⟩ && c.poe && c.rs232 && c.rs485 && c.rj45Lan

/-- Battery chemistry (2.05). -/
inductive Chemistry where
  | leadAcid | nickelCadmium | lithium | other
  deriving DecidableEq, Repr

/-- 2.05: other features. Dimensions in sixteenths of an inch so 3-1/2" is whole. -/
structure Features where
  emiProtection : Bool
  surfaceMounted : Bool
  /-- Enclosure width, height, depth in sixteenths of an inch. -/
  widthSixteenths : Nat
  heightSixteenths : Nat
  depthSixteenths : Nat
  /-- Steel gauge (larger is thinner). -/
  steelGauge : Nat
  lockAndKey : Bool
  /-- One yellow LED for the charging circuit and one red LED for battery voltage. -/
  yellowChargeLed : Bool
  redVoltageLed : Bool
  /-- Self-resetting thermal breakers on the battery circuit. -/
  thermalBreakers : Nat
  chemistry : Chemistry
  rechargeableWithCharger : Bool
  batteryInEnclosure : Bool
  /-- Hours of operation on battery after loss of normal power. -/
  standbyHours : Nat
  deriving DecidableEq, Repr

/-- 2.05: 16" x 16" x 3-1/2"D, eighteen gauge steel. -/
def enclosureSixteenths : Nat × Nat × Nat := (16 * 16, 16 * 16, 3 * 16 + 8)
def steelGaugeRequired : Nat := 18
def standbyHoursRequired : Nat := 8

/-- 2.05. The enclosure size is read as exact; the gauge as exact (the text gives one
gauge, not a minimum). -/
def Features.complies (f : Features) : Bool :=
  f.emiProtection && f.surfaceMounted
    && (f.widthSixteenths, f.heightSixteenths, f.depthSixteenths) == enclosureSixteenths
    && f.steelGauge == steelGaugeRequired && f.lockAndKey && f.yellowChargeLed && f.redVoltageLed
    && f.thermalBreakers == 2
    && (f.chemistry == .leadAcid || f.chemistry == .nickelCadmium)
    && f.rechargeableWithCharger && f.batteryInEnclosure && standbyHoursRequired ≤ f.standbyHours

/-- 2.06: the remote "Master" controller (keypad). `equal` is the "or equal" judgement. -/
structure Keypad where
  item : Item
  backlit : Bool
  displayChars : Nat
  commandFunctionKeys : Bool
  prewarningTone : Bool
  /-- Arms/disarms controlled zones, annunciates status, initiates tests, controls
  other panel functions. -/
  functions : Bool
  /-- 3.01: mounting height above finished floor, inches. -/
  mountingInches : Nat
  deriving DecidableEq, Repr

def keypadMountingInches : Nat := 54

def Keypad.complies (k : Keypad) (equal : Bool) : Bool :=
  (k.item == ⟨.honeywell, "6160"⟩ || equal) && k.backlit && 32 ≤ k.displayChars
    && k.commandFunctionKeys && k.prewarningTone && k.functions
    && k.mountingInches == keypadMountingInches

/-- 2.07: the IP communicator, Honeywell 7847i-E, configured in the central station's
Compass software. No "or equal". -/
def ipCommunicatorOk (i : Item) (configuredInCompass : Bool) : Bool :=
  i == ⟨.honeywell, "7847i-E"⟩ && configuredInCompass

/-- 2.08: the intrusion detector. -/
structure Detector where
  item : Item
  passiveInfrared : Bool
  /-- Selectable Barrier/Broad coverage. -/
  barrierBroad : Bool
  /-- Long range detectors: optional Long Range/Trap module. -/
  longRange : Bool
  longRangeModule : Bool
  /-- Complete with mounting hardware and accessories. -/
  complete : Bool
  deriving DecidableEq, Repr

def Detector.complies (d : Detector) (equal : Bool) : Bool :=
  (d.item == ⟨.honeywell, "IS2500 SN"⟩ || equal) && d.passiveInfrared && d.barrierBroad
    && (!d.longRange || d.longRangeModule) && d.complete

/-- 2.09: a magnetic door switch. -/
structure DoorSwitch where
  item : Item
  concealed : Bool
  /-- The plans call for surface mounting here. -/
  surfaceIndicated : Bool
  /-- Gap, sixteenths of an inch. -/
  gapSixteenths : Nat
  suitableForDoor : Bool
  /-- Top of the door jamb, strike side. -/
  topOfJambStrikeSide : Bool
  deriving DecidableEq, Repr

/-- 2.09: concealed switches with a 1/2" gap unless surface mounting is indicated on
the plans; either way Honeywell 5899 or equal at the top of the jamb on the strike side.
(The 1/2" gap is stated only for concealed switches.) -/
def DoorSwitch.complies (s : DoorSwitch) (equal : Bool) : Bool :=
  (s.item == ⟨.honeywell, "5899"⟩ || equal) && s.suitableForDoor && s.topOfJambStrikeSide
    && (if s.surfaceIndicated then !s.concealed else s.concealed && s.gapSixteenths == 8)

/-- 3.01: installation duties other than wiring. -/
structure Installation where
  perInstructions : Bool
  division16 : Bool
  conductorsNumbered : Bool
  checkedOut : Bool
  deriving DecidableEq, Repr

/-- Wiring duties (the 3.01 "Wiring" paragraph, as a structure). -/
structure Wiring where
  lineVoltageInRaceway : Bool
  lowVoltagePlenum : Bool
  conduitConcealed : Bool
  hingeSideProtected : Bool
  tied : Bool
  deriving DecidableEq, Repr

def Wiring.ok (w : Wiring) : Bool :=
  w.lineVoltageInRaceway && w.lowVoltagePlenum && w.conduitConcealed && w.hingeSideProtected
    && w.tied

/-- Which system a wiring paragraph names. -/
inductive SystemKind where
  | fireAlarm | security
  deriving DecidableEq, Repr

/-- The system 16727, 3.01 "Wiring" names: the fire alarm system. -/
def wiringParagraphNames : SystemKind := .fireAlarm

/-- Literal reading: the paragraph binds the security wiring only if it names the
security system. -/
def literalWiringDuty (w : Wiring) : Bool := wiringParagraphNames != .security || w.ok
/-- Intended reading: the paragraph binds the security wiring. -/
def intendedWiringDuty (w : Wiring) : Bool := w.ok

def Installation.complies (i : Installation) (wiringDuty : Wiring → Bool) (w : Wiring) : Bool :=
  i.perInstructions && i.division16 && i.conductorsNumbered && i.checkedOut && wiringDuty w

/-- 3.02: who tests. -/
inductive Tester where
  | supplierEmployee | manufacturerEmployee | contractor | other
  deriving DecidableEq, Repr

/-- 3.02: final tests by specially trained personnel employed by the security system
supplier, and a demonstration for County personnel by them. -/
def testingOk (t : Tester) (trained demoForCounty : Bool) : Bool :=
  t == .supplierEmployee && trained && demoForCounty

/-- 3.03: guarantee period, days (one year read as 365). -/
def guaranteeDays : Nat := 365

/-- 3.03: what the guarantee covers on a given day after project completion (as
determined by the Architect). -/
structure Claim where
  /-- Day of the failure, and day of project completion. -/
  failureDay : Nat
  completionDay : Nat
  /-- The failed item is new work, new material or new equipment. -/
  isNew : Bool
  /-- For an existing device or wiring: its failure was caused by the installation or the
  new equipment. -/
  causedByInstallation : Bool
  deriving DecidableEq, Repr

/-- 3.03: covered (labour and materials, at no cost to the County) within a year of
completion, for new items always and for existing devices or wiring only if the
installation or new equipment caused the failure. -/
def covered (c : Claim) : Bool :=
  decide (c.completionDay ≤ c.failureDay) && decide (c.failureDay ≤ c.completionDay + guaranteeDays)
    && (c.isNew || c.causedByInstallation)

/-- 3.03: the County's cost of a covered repair is zero; otherwise the repair cost
(cents). -/
def countyCost (c : Claim) (repairCost : Nat) : Nat := if covered c then 0 else repairCost

/-- 3.03: "Existing equipment must be operating at the time of project completion as it
was prior to start of construction." -/
def existingRestored (operatingBefore operatingAtCompletion : Bool) : Bool :=
  !operatingBefore || operatingAtCompletion

/-! ## 3. Statements and proofs -/

/-- 2.02 promises "the following actions and indications" on a wiring fault and lists
none. -/
theorem wiring_fault_response_empty : wiringFaultActions.length = 0 := rfl

/-- 3.01 "Wiring" names the fire alarm system; on the literal reading any wiring at all
passes, on the intended reading the five duties apply. -/
theorem wiring_paragraph_names_fire_alarm (w : Wiring) :
    literalWiringDuty w = true ∧ intendedWiringDuty w = w.ok := by
  simp [literalWiringDuty, intendedWiringDuty, wiringParagraphNames]

/-- The readings differ for unconcealed conduit. -/
theorem wiring_readings_differ :
    literalWiringDuty ⟨true, true, false, true, true⟩ = true ∧
    intendedWiringDuty ⟨true, true, false, true, true⟩ = false := by decide

/-- 1.02 "All equipment supplied shall be the standard products of Honeywell" cannot be
met together with 2.04's Lantronix communicator. -/
theorem lantronix_communicator_not_honeywell (items : List Item) (c : Communicator)
    (hc : c.complies = true) (hin : c.item ∈ items) : allHoneywell items = false := by
  simp [Communicator.complies] at hc
  have hm : c.item.maker = .lantronix := by rw [hc.1.1.1.1]
  cases h : allHoneywell items
  · rfl
  · simp [allHoneywell] at h
    have := h c.item hin
    rw [hm] at this
    exact absurd this (by decide)

/-- 1.06: the control panel cannot be substituted, whatever approval is given. -/
theorem control_panel_no_substitute (a b c : Bool) :
    substitutionOk true a b c ⟨.other, "X"⟩ = false := by simp [substitutionOk]

/-- 2.05's 8 hours against 16720 2.08's 24 hours plus 5 minutes: under a third. -/
theorem security_standby_third_of_fire : standbyHoursRequired * 60 * 3 < 24 * 60 + 5 := by decide

/-- 2.05: a lithium battery fails, however long it lasts. -/
theorem lithium_fails (f : Features) (h : f.chemistry = .lithium) : f.complies = false := by
  simp [Features.complies, h]

/-- 2.05: a 16-gauge (thicker) enclosure fails the exact reading of "eighteen (18) gauge". -/
theorem sixteen_gauge_fails (f : Features) (h : f.steelGauge = 16) : f.complies = false := by
  simp [Features.complies, h, steelGaugeRequired]

/-- 2.05: the enclosure's depth is 3-1/2 inches = 56 sixteenths. -/
theorem enclosure_depth : enclosureSixteenths.2.2 = 56 := rfl

/-- 3.01: a keypad at 48 inches fails the 54-inch mounting height. -/
theorem keypad_height (k : Keypad) (e : Bool) (h : k.mountingInches = 48) :
    k.complies e = false := by
  simp [Keypad.complies, h, keypadMountingInches]

/-- 2.09: a concealed switch where the plans call for surface mounting fails, and a
surface switch where none is indicated fails. -/
theorem door_switch_mounting :
    DoorSwitch.complies ⟨⟨.honeywell, "5899"⟩, true, true, 8, true, true⟩ false = false ∧
    DoorSwitch.complies ⟨⟨.honeywell, "5899"⟩, false, false, 0, true, true⟩ false = false ∧
    DoorSwitch.complies ⟨⟨.honeywell, "5899"⟩, true, false, 8, true, true⟩ false = true := by
  decide

/-- 3.03: an existing device that fails on its own within the year is not covered; one
whose failure the installation caused is. -/
theorem existing_devices_only_if_caused :
    covered ⟨100, 0, false, false⟩ = false ∧ covered ⟨100, 0, false, true⟩ = true := by decide

/-- 3.03: the County pays nothing for a covered failure. -/
theorem county_pays_nothing_if_covered (c : Claim) (r : Nat) (h : covered c = true) :
    countyCost c r = 0 := by simp [countyCost, h]

/-- 3.03: day 366 after completion is outside the guarantee. -/
theorem guarantee_ends : covered ⟨366, 0, true, false⟩ = false ∧ covered ⟨365, 0, true, false⟩ = true
    := by decide

/-- The fire alarm warranty (16720 3.03) runs from the certified test; this guarantee
from project completion. If the Architect sets completion 30 days after the fire test,
the security guarantee ends 30 days later. -/
theorem two_warranties_differ (testDay : Nat) :
    (testDay + 30) + guaranteeDays ≠ testDay + 365 := by simp [guaranteeDays]

/-- 2.02: outside night set no transmission is required; in night set both are. -/
theorem night_set_only : nightSetOk false false false = true ∧ nightSetOk true true false = false
    := by decide

/-- A County building is outside the ch. 9 alarm permit rules (Alarms Sec 1: "premises
occupied by ... Harris County"), wherever it is; this specification then names the
Houston Police Department as the AHJ in every case. -/
theorem county_building_outside_ch9 (s : Alarms.Site) (h : s.governmentPremises = true) :
    Alarms.rulesApply s = false := by
  simp [Alarms.rulesApply, h]

/-- 2.03: nine zone programming options. -/
theorem nine_zone_options : zoneOptionsRequired.length = 9 := rfl

-- A conforming panel and one with only 64 zones.
example : ControlPanel.complies ⟨⟨.honeywell, "V128BPTSIA"⟩, true, 128, true, zoneOptionsRequired⟩
    = true := by decide
example : ControlPanel.complies ⟨⟨.honeywell, "V128BPTSIA"⟩, true, 64, true, zoneOptionsRequired⟩
    = false := by decide

-- 3.02: the manufacturer's (not supplier's) personnel do not satisfy this paragraph.
example : testingOk .manufacturerEmployee true true = false := by decide

-- 1.03: a UL listing with proof is enough; no proof is never enough.
example (p : Paperwork) (h : p.ulProof = false) : ulShown p true = false := by
  simp [ulShown, h]

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(40, "1.02_GENERAL_REQUIREMENTS"),
   (40, "1.03_QUALITY_REQUIREMENTS"),
   (40, "1.04_QUALIFICATIONS_OF_INSTALLER"),
   (40, "1.05_PERMITS_AND_INSPECTIONS"),
   (40, "1.06_MANUFACTURER"),
   (40, "1.07_SHOP_DRAWINGS"),
   (40, "2.01_GENERAL"),
   (40, "2.02_SYSTEM_OPERATION"),
   (40, "2.03_CONTROL_PANEL"),
   (40, "2.04_COMMUNICATOR"),
   (40, "2.05_OTHER_FEATURES"),
   (40, "2.06_REMOTE_\"MASTER\"_CONTROLLER"),
   (40, "2.07_IP_COMMUNICATOR"),
   (40, "2.08_INTRUSION_DETECTOR"),
   (40, "2.09_MAGNETIC_DOOR_SWITCHES"),
   (40, "*3.01_INSTALLATION"),
   (40, "*3.02_TESTING_AND_DEMONSTRATION"),
   (40, "3.03_GUARANTEE"),
   (9, "Sec_1_Definitions")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BuildingsIntrusion
