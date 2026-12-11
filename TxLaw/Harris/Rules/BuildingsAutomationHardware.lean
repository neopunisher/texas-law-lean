import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 40, § 17903: BAS server hardware, routers,
# controllers and systems integration (3.01–3.04)

Part 3 of the County's Building Automation System specification (Order of
2016, § 17903), read from `data/derived/harris/text.jsonl`:

* **3.01 BAS server hardware** – the minimum server an alternate vendor must
  supply, and the standard client.
* **3.02 Network routers and bridges** – BACnet/IP to MS/TP routing, the
  router's BACnet Interoperability Building Blocks (BIBBs), flash firmware.
* **3.03 Standalone controllers** – general purpose multiple application,
  single application, and unitary controllers and their router.
* **3.04 Building systems integration** – OEM cooperation and the Protocol
  Translator Module (PTM).

Field devices (3.05) are in `BuildingsAutomationField`.

**Units.** Speeds in tenths of a kbps (76.8 kbps = `768`); memory in MB;
temperatures in whole °F as `Int`; torque in inch-pounds; warranty in years.

**The BIBB tables.** The published text flattens each BIBB table column by
column into broken lines ("AE-N-B AE-", "ACK-B AE-", "ASUM-B", ...). The lists
below put the fragments back together as `AE-N-B`, `AE-ACK-B`, `AE-ASUM-B`
and so on; that reconstruction is a reading. The unitary controllers' list
prints "DM-D-B DM-PT-B", which are kept as printed.

Findings stated as theorems:
* 3.01 lets an alternate vendor's server run Windows NT 4.0, 2000, XP, Red Hat
  Linux 6.0 or Solaris 7.0; 2.01 says the BAS software "(client and server)
  shall utilize Windows Server 2008 RS or Windows Server 2012". No operating
  system meets both (`server_os_disjoint`).
* 3.01's server needs only "Internet Explorer 6.0 or later"; 2.01 and 3.01's
  own standard client need IE 8.0 (`ie6_server_short_of_ie8`).
* 3.01's minimum display (SVGA 1024 × 768) cannot show the 1920 × 1080 GUI
  2.02 requires (`min_server_display_short`).
* 3.03: multiple application controllers talk MS/TP over a *shielded* twisted
  pair, single application controllers over an *unshielded* one; both "must
  use BACnet as the native communication protocol between controllers". A
  trunk shared by both kinds meets one sentence only (`shared_trunk_conflict`).
* 3.03: after the unitary controller I/O list, a full general-purpose BIBB
  table is printed with no heading, and the "Unitary Controller Router"
  paragraph then ends "must, as a minimum support the following BIBBS:" with
  nothing after it. Read literally, the router has no BIBB minimum and any
  router passes (`unitary_router_literal_vacuous`); read with the stray table
  it needs 17 BIBBs.
* 3.03: the multiple application controller wants a battery backup for its
  "non-volatile flash memory", the single application controller for "All
  RAM memory"; both stated as at least five years (`battery_years_agree`).
* 3.03: triac outputs are allowed on general purpose controllers and "NOT
  acceptable" on unitary controllers; the same output module passes one and
  fails the other (`triac_ok_general_not_unitary`). The thermistor curves also
  differ: BAPI Curve II vs Precon Type II.
* 3.04 sends LonWorks OEMs to "the requirements of 2.1.C.2"; 2.01 is not
  lettered in the published text. Kept as a pointer.

This is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.BuildingsAutomationHardware

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Operating systems named in 2.01 or 3.01 (as in `BuildingsAutomationSoftware.OS`,
restated so this file stands alone). -/
inductive OS where
  | winNT | winNT4 | win98 | win2000 | winXP | winServer2008R2 | winServer2012
  | sunSolaris | sunSolaris7 | linux | redHat6 | other
  deriving DecidableEq, Repr

/-- 2.01 Cross Platform Capability, restated: the BAS software "(client and
server) shall utilize Windows Server 2008 RS or Windows Server 2012". -/
def OS.ok201 : OS → Bool
  | .winServer2008R2 | .winServer2012 => true
  | _ => false

/-- 2.01, restated: "Only Internet Explorer 8.0 or higher will be required". -/
def minIE201 : Nat := 8

/-- 2.02 Display Size, restated: "1920 by 1080 pixels 24 bit True Color". -/
def displayOk202 (w h bits : Nat) : Bool := w ≥ 1920 && h ≥ 1080 && bits ≥ 24

/-- Base bid or alternate (1.03, 3.01). -/
inductive Bid where
  | base | alternate
  deriving DecidableEq, Repr

/-- The server an alternate vendor supplies (3.01). -/
structure ServerHw where
  /-- CPU clock, in tenths of a GHz. The text's "GHz, PIII or higher CPU"
  drops the number; the minimum is a parameter (`Params.minCpuTenthsGHz`). -/
  cpuTenthsGHz : Nat
  dualProcessor : Bool
  ramMB : Nat
  diskGB : Nat
  floppy : Bool
  displayWidth : Nat
  displayHeight : Nat
  colorBits : Nat
  backupDrive : Bool
  /-- CD-ROM speed, "24X". -/
  cdSpeed : Nat
  /-- Monitor size, inches. -/
  monitorIn : Nat
  /-- Modem speed, kbps, with auto answer/originate. -/
  modemKbps : Nat
  os : OS
  ieVersion : Nat
  /-- 10Base-T Ethernet port. -/
  ethernet10BaseT : Bool
  letterQualityPrinter : Bool
  deriving DecidableEq, Repr

/-- Values the text leaves out. -/
structure Params where
  /-- 3.01 "GHz, PIII or higher CPU": the number of GHz is missing; tenths of
  a GHz. -/
  minCpuTenthsGHz : Nat
  deriving DecidableEq, Repr

/-- A BACnet Interoperability Building Block, by its printed name. -/
abbrev Bibb := String

/-- The kinds of controller in 3.03. -/
inductive Kind where
  | multiApp | singleApp | unitary
  deriving DecidableEq, Repr

/-- Twisted-pair cable (3.03). -/
inductive Cable where
  | shielded | unshielded
  deriving DecidableEq, Repr

/-- Output types (3.03). -/
inductive OutKind where
  | analog | digitalRelay | digitalTriac
  deriving DecidableEq, Repr

/-- Universal input types the general purpose controllers must accept (3.03). -/
inductive InputKind where
  /-- Thermistor, BAPI Curve II, 10K ohm at 77 °F. -/
  | thermistorBapi
  /-- Thermistor, Precon Type II (unitary). -/
  | thermistorPrecon
  /-- 0–5 VDC. -/
  | v0to5
  /-- 0–20 mA, 24 VDC loop power. -/
  | ma0to20
  /-- Dry contact, 0.5 mA maximum. -/
  | dryContact
  deriving DecidableEq, Repr

/-- A controller as offered (3.03). -/
structure Controller where
  kind : Kind
  bibbs : List Bibb
  /-- Speed in tenths of a kbps. -/
  speedTenthsKbps : Nat
  cable : Cable
  overEIA485 : Bool
  msTP : Bool
  nativeBACnet : Bool
  processorBits : Nat
  flash : Bool
  /-- A to D resolution, bits. -/
  adBits : Nat
  clock : Bool
  transientProtection : Bool
  lightningProtection : Bool
  coProcessor : Bool
  batteryYears : Nat
  remoteFirmware : Bool
  /-- Needs component changes for firmware revisions (NOT acceptable). -/
  firmwareNeedsParts : Bool
  /-- Maximum point capacity with expanders. -/
  maxPoints : Nat
  programmableFromWorkstation : Bool
  selfTest : Bool
  pid : Bool
  outputs : List OutKind
  /-- Indicator lights on each output. -/
  outputLights : Bool
  /-- HOA switch for digital outputs, set screw for analog, hand feedback. -/
  hoaOverride : Bool
  inputs : List InputKind
  rooftopMountable : Bool
  /-- Operating ambient range, °F. -/
  minAmbientF : Int
  maxAmbientF : Int
  deriving DecidableEq, Repr

/-- The VAV actuator integral to a unitary controller (3.03). -/
structure Actuator where
  onOffFloating : Bool
  torqueInLb : Nat
  vBoltClamp : Bool
  needsLimitSwitches : Bool
  overloadProtected : Bool
  autoStopAtEnd : Bool
  manualDisengageButton : Bool
  positionPointer : Bool
  antiRotationStrap : Bool
  mfrWarrantyYears : Nat
  deriving DecidableEq, Repr

/-- The rest of a unitary controller (3.03). -/
structure Unitary where
  base : Controller
  /-- Supports sensor only, sensor with override, sensor with setpoint
  adjust. -/
  sensorTypes : Nat
  pressureIndependentVAV : Bool
  /-- Honeywell AWM series airflow transducer built in. -/
  awmTransducer : Bool
  actuator : Option Actuator
  ledStatus : Bool
  standaloneAlgorithm : Bool
  /-- Relay voltage maximum, volts; current maximum, tenths of an amp. -/
  relayMaxV : Nat
  relayMaxTenthsA : Nat
  relayNoNcConfigurable : Bool
  relayDryContact : Bool
  enhancedZoneSensor : Bool
  /-- Analog output 0–10 VDC voltage mode. -/
  ao0to10 : Bool
  deriving DecidableEq, Repr

/-- The Protocol Translator Module (3.04). -/
structure PTM where
  microprocessor : Bool
  twoWay : Bool
  bacnetMSTP : Bool
  modbus : Bool
  jBus : Bool
  ports : Nat
  /-- One port for native BACnet controllers. -/
  bacnetPort : Bool
  /-- Ports beyond the BACnet one configurable for other protocols. -/
  configurablePorts : Nat
  sameLanguage : Bool
  globalData : Bool
  deriving DecidableEq, Repr

/-- An OEM equipment bid (3.04). -/
inductive OemProtocol where
  | bacnet | lonWorks | other
  deriving DecidableEq, Repr

/-- An OEM's bid under 3.04. -/
structure OemBid where
  protocol : OemProtocol
  /-- Includes the cost of a BTM (BACnet translator module). -/
  includesBTM : Bool
  /-- Certified LONMARK compliant and meets "2.1.C.2". -/
  lonmarkCertified : Bool
  /-- The OEM has the capability to integrate. -/
  capable : Bool
  /-- If not: contacted the BAS representative and priced the equipment. -/
  contactedBASRep : Bool
  pricedNeededEquipment : Bool
  cooperates : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### 3.01 BAS server hardware -/

/-- 3.01: "Under the Base Bid Unify Energy Solutions does not have to provide
the BAS server"; alternates must. -/
def mustProvideServer : Bid → Bool
  | .base => false
  | .alternate => true

/-- 3.01: the operating systems allowed for the alternate's server. -/
def OS.ok301 : OS → Bool
  | .winNT4 | .win2000 | .winXP | .redHat6 | .sunSolaris7 => true
  | _ => false

/-- 3.01: the alternate vendor's minimum server. -/
def ServerHw.complies (p : Params) (s : ServerHw) : Bool :=
  s.cpuTenthsGHz ≥ p.minCpuTenthsGHz && s.dualProcessor && s.ramMB ≥ 256 && s.diskGB ≥ 40
    && s.floppy && s.displayWidth ≥ 1024 && s.displayHeight ≥ 768 && s.colorBits ≥ 24
    && s.backupDrive && s.cdSpeed ≥ 24 && s.monitorIn ≥ 17 && s.modemKbps ≥ 56 && s.os.ok301
    && s.ieVersion ≥ 6 && s.ethernet10BaseT && s.letterQualityPrinter

/-- 3.01: "512 MB RAM preferred" (a preference, not a requirement). -/
def ramPreferred (s : ServerHw) : Bool := s.ramMB ≥ 512

/-- 3.01: the bare minimum alternate server, for the given CPU minimum. -/
def minServer (p : Params) (os : OS) : ServerHw :=
  { cpuTenthsGHz := p.minCpuTenthsGHz, dualProcessor := true, ramMB := 256, diskGB := 40,
    floppy := true, displayWidth := 1024, displayHeight := 768, colorBits := 24,
    backupDrive := true, cdSpeed := 24, monitorIn := 17, modemKbps := 56, os := os,
    ieVersion := 6, ethernet10BaseT := true, letterQualityPrinter := true }

/-- 3.01 Standard Client: IE 8.0 or later on "Microsoft 98, 2000, NT, XP",
with no special software. -/
def clientOk (ie : Nat) (os : OS) (specialSoftware : Bool) : Bool :=
  ie ≥ 8 && (os == .win98 || os == .win2000 || os == .winNT || os == .winXP) && !specialSoftware

/-! ### 3.02 Routers -/

/-- 3.02: the BACnet router's minimum BIBBs (reconstructed). -/
def routerBibbs : List Bibb :=
  ["DS-RP-A", "DS-RP-B", "DS-RPM-B", "DS-WP-A", "DS-WP-B", "DS-WPM-B", "DS-COVU-A", "DS-COVU-B",
   "AE-N-B", "AE-ACK-B", "AE-ASUM-B", "SCHED-B", "T-VMT-B", "T-ATR-B",
   "DM-DDB-A", "DM-DDB-B", "DM-DOB-B", "DM-DCC-B", "NM-RC-A"]

/-- The router as offered (3.02). -/
structure Router where
  modular : Bool
  nativeBACnet : Bool
  /-- Server-to-controller over BACnet/IP on the building LAN. -/
  bacnetIPToServer : Bool
  /-- Bridges BACnet/IP and BACnet MS/TP. -/
  bridgesMSTP : Bool
  proprietary : Bool
  bibbs : List Bibb
  /-- Flash memory for remote firmware updates. -/
  flashRemoteFirmware : Bool
  deriving DecidableEq, Repr

/-- 3.02 met. -/
def Router.complies (r : Router) : Bool :=
  r.modular && r.nativeBACnet && r.bacnetIPToServer && r.bridgesMSTP && !r.proprietary
    && routerBibbs.all r.bibbs.contains && r.flashRemoteFirmware

/-! ### 3.03 Controllers -/

/-- 3.03: the general purpose (multiple and single application) controllers'
minimum BIBBs (reconstructed; the two tables are printed identically). -/
def generalBibbs : List Bibb :=
  ["DS-RP-A", "DS-RP-B", "DS-RPM-B", "DS-WP-A", "DS-WP-B", "DS-WPM-B", "DS-COVU-A", "DS-COVU-B",
   "AE-N-B", "AE-ACK-B", "AE-ASUM-B", "SCHED-B", "T-VMT-B", "T-ATR-B",
   "DM-DDB-A", "DM-DDB-B", "DM-DOB-B", "DM-DCC-B", "DM-TS-B", "DM-UTC-B", "DM-RD-B"]

/-- 3.03: the unitary controllers' minimum BIBBs, as printed. -/
def unitaryBibbs : List Bibb := ["DS-RP-B", "DS-WP-B", "DM-D-B", "DM-PT-B"]

/-- 3.03: the unitary controller router's minimum BIBBs. `literal`: the
sentence ends with a colon and nothing; otherwise the unheaded table printed
just before it. -/
def unitaryRouterBibbs (literal : Bool) : List Bibb := if literal then [] else generalBibbs

/-- 3.03: minimum speed, tenths of a kbps (76.8 kbps for every kind). -/
def minSpeed : Nat := 768

/-- 3.03: minimum battery backup, years ("at least five years"). -/
def minBatteryYears : Nat := 5

/-- 3.03: the universal inputs a general purpose controller must accept. -/
def generalInputs : List InputKind := [.thermistorBapi, .v0to5, .ma0to20, .dryContact]

/-- 3.03: what each kind of controller must meet, in common. -/
def Controller.commonOk (c : Controller) : Bool :=
  c.nativeBACnet && c.speedTenthsKbps ≥ minSpeed && c.overEIA485 && c.msTP

/-- 3.03: general purpose outputs are "universal capable of providing analog
or digital, and capable of being triac or relay outputs". -/
def generalOutputOk (_o : OutKind) : Bool := true

/-- 3.03 General Purpose Multiple Application Controllers. -/
def Controller.multiAppOk (c : Controller) : Bool :=
  c.kind == .multiApp && c.commonOk && generalBibbs.all c.bibbs.contains
    && c.cable == .shielded && c.processorBits ≥ 32 && c.flash && c.adBits ≥ 12 && c.clock
    && c.transientProtection && c.lightningProtection && c.coProcessor
    && c.batteryYears ≥ minBatteryYears && c.remoteFirmware && !c.firmwareNeedsParts
    && c.maxPoints ≥ 192 && c.programmableFromWorkstation && c.selfTest && c.pid
    && c.outputs.all generalOutputOk && c.outputLights && c.hoaOverride
    && generalInputs.all c.inputs.contains

/-- 3.03 General Purpose Single Application Controllers: 8 bit A to D,
unshielded pair, rooftop mounting, −20 °F to +150 °F. -/
def Controller.singleAppOk (c : Controller) : Bool :=
  c.kind == .singleApp && c.commonOk && generalBibbs.all c.bibbs.contains
    && c.cable == .unshielded && c.processorBits ≥ 32 && c.flash && c.adBits ≥ 8 && c.clock
    && c.transientProtection && c.coProcessor && c.batteryYears ≥ minBatteryYears
    && c.remoteFirmware && !c.firmwareNeedsParts && c.programmableFromWorkstation && c.selfTest
    && c.pid && c.rooftopMountable && c.minAmbientF ≤ -20 && c.maxAmbientF ≥ 150
    && c.outputLights && generalInputs.all c.inputs.contains

/-- 3.03: unitary digital outputs are relays; "Triac outputs are NOT
acceptable". -/
def unitaryOutputOk : OutKind → Bool
  | .digitalTriac => false
  | _ => true

/-- 3.03 integral actuator. -/
def Actuator.complies (a : Actuator) : Bool :=
  a.onOffFloating && a.torqueInLb ≥ 35 && a.vBoltClamp && !a.needsLimitSwitches
    && a.overloadProtected && a.autoStopAtEnd && a.manualDisengageButton && a.positionPointer
    && a.antiRotationStrap && a.mfrWarrantyYears ≥ 5

/-- 3.03 unitary controllers. -/
def Unitary.complies (u : Unitary) : Bool :=
  u.base.kind == .unitary && u.base.commonOk && unitaryBibbs.all u.base.bibbs.contains
    && u.sensorTypes ≥ 3
    && (!u.pressureIndependentVAV || u.awmTransducer)
    && (match u.actuator with | some a => a.complies | none => false)
    && u.ledStatus && u.standaloneAlgorithm
    && u.relayMaxV ≤ 24 && u.relayMaxTenthsA ≤ 10 && u.relayNoNcConfigurable && u.relayDryContact
    && u.base.outputs.all unitaryOutputOk
    && [InputKind.thermistorPrecon, .dryContact, .v0to5].all u.base.inputs.contains
    && u.enhancedZoneSensor && u.ao0to10

/-- 3.03 Standalone Algorithm: on loss of communication the unitary
controller keeps the assigned space temperature until communication
returns. The setpoint in force is the last one received. -/
def unitarySetpoint (commOk : Bool) (fromNetwork lastAssigned : Int) : Int :=
  if commOk then fromNetwork else lastAssigned

/-- 3.03: a unitary controller router is "provided ... as required" to
bridge the unitary and main controller networks. -/
def unitaryRouterNeeded (separateNetworks : Bool) : Bool := separateNetworks

/-! ### 3.04 Building systems integration -/

/-- 3.04 PTM: microprocessor, two-way, BACnet MS/TP, Modbus and J-Bus, at
least three ports (one BACnet, two configurable), same programming language,
global data. -/
def PTM.complies (p : PTM) : Bool :=
  p.microprocessor && p.twoWay && p.bacnetMSTP && p.modbus && p.jBus && p.ports ≥ 3
    && p.bacnetPort && p.configurablePorts ≥ 2 && p.sameLanguage && p.globalData

/-- 3.04 OEM Cooperation and Necessary Equipment: "OEM manufacturers shall
bid BACnet"; others "shall include the cost of a BTM"; LonWorks OEMs "shall
certify their devices are LONMARK compliant"; an OEM without the capability
contacts the BAS representative and includes the equipment in its price.
Full cooperation is "a requirement for bidding". -/
def OemBid.ok (b : OemBid) : Bool :=
  b.cooperates
    && (match b.protocol with
        | .bacnet => true
        | .lonWorks => b.includesBTM && b.lonmarkCertified
        | .other => b.includesBTM)
    && (b.capable || (b.contactedBASRep && b.pricedNeededEquipment))

/-! ## 3. Statements and proofs -/

/-- 3.01 vs 2.01: no operating system is both on 3.01's list for the
alternate's server and one 2.01 says the server software "shall utilize". -/
theorem server_os_disjoint (os : OS) : !(os.ok301 && OS.ok201 os) := by
  cases os <;> rfl

/-- 3.01 vs 2.01: hence the minimum alternate server never satisfies 2.01's
operating-system sentence. -/
theorem min_server_fails_201 (p : Params) (os : OS) (h : (minServer p os).complies p = true) :
    OS.ok201 os = false := by
  have := server_os_disjoint os
  simp [ServerHw.complies, minServer] at h
  revert this; cases os <;> simp_all [OS.ok301, OS.ok201]

/-- 3.01 vs 2.01: the server's "Internet Explorer 6.0 or later" admits IE 6,
below the 8.0 that 2.01 and the 3.01 standard client require. -/
theorem ie6_server_short_of_ie8 (p : Params) (os : OS) :
    (minServer p os).ieVersion < minIE201 ∧ clientOk 6 .winXP false = false := by
  simp [minServer, minIE201, clientOk]

/-- 3.01 vs 2.02: the minimum server display (1024 × 768) cannot show the
1920 × 1080 GUI. -/
theorem min_server_display_short (p : Params) (os : OS) :
    displayOk202 (minServer p os).displayWidth (minServer p os).displayHeight
      (minServer p os).colorBits = false := by
  simp [minServer, displayOk202]

/-- 3.01: the base bid supplies no server; an alternate must. -/
example : mustProvideServer .base = false ∧ mustProvideServer .alternate = true := by decide

/-- 3.01: 256 MB meets the minimum but not the preference. -/
example (p : Params) : ramPreferred (minServer p .winXP) = false := by
  simp [minServer, ramPreferred]

/-- 3.02: a router missing NM-RC-A fails. -/
theorem router_needs_nm_rc (r : Router) (h : r.bibbs.contains "NM-RC-A" = false) :
    r.complies = false := by
  simp only [Router.complies, routerBibbs, List.all_cons, h]
  simp

/-- 3.03: a multi-application and a single-application controller can never
share a cable type, so a trunk shared by both meets only one of the two
cable sentences. -/
theorem shared_trunk_conflict (m s : Controller) (hm : m.multiAppOk = true)
    (hs : s.singleAppOk = true) : m.cable ≠ s.cable := by
  simp [Controller.multiAppOk] at hm
  simp [Controller.singleAppOk] at hs
  intro h
  have h1 : m.cable = .shielded := by cases hc : m.cable <;> simp_all
  have h2 : s.cable = .unshielded := by cases hc : s.cable <;> simp_all
  rw [h1, h2] at h
  cases h

/-- 3.03: the literal unitary router BIBB list is empty, so every router
meets it; the other reading asks for 21 BIBBs. -/
theorem unitary_router_literal_vacuous (bs : List Bibb) :
    (unitaryRouterBibbs true).all bs.contains = true ∧ (unitaryRouterBibbs false).length = 21 := by
  simp [unitaryRouterBibbs, generalBibbs]

/-- 3.03: both battery sentences ask for the same five years. -/
theorem battery_years_agree : minBatteryYears = 5 := rfl

/-- 3.03: a triac output passes the general purpose rule and fails the
unitary one. -/
theorem triac_ok_general_not_unitary :
    generalOutputOk .digitalTriac = true ∧ unitaryOutputOk .digitalTriac = false := by decide

/-- 3.03: an actuator of 30 in-lb is too weak; one with a 3-year warranty
falls short too. -/
example : Actuator.complies ⟨true, 30, true, false, true, true, true, true, true, 5⟩ = false
    ∧ Actuator.complies ⟨true, 35, true, false, true, true, true, true, true, 3⟩ = false
    ∧ Actuator.complies ⟨true, 35, true, false, true, true, true, true, true, 5⟩ = true := by
  decide

/-- 3.03: a 38.4 kbps controller is too slow for any kind. -/
theorem slow_controller_fails (c : Controller) (h : c.speedTenthsKbps = 384) :
    c.commonOk = false := by
  simp [Controller.commonOk, h, minSpeed]

/-- 3.03: a single application controller rated only to 120 °F fails. -/
theorem single_app_heat_rating (c : Controller) (h : c.maxAmbientF = 120) :
    c.singleAppOk = false := by
  simp [Controller.singleAppOk, h]

/-- 3.03: a multi-application controller expandable to only 128 points fails. -/
theorem multi_app_points (c : Controller) (h : c.maxPoints = 128) : c.multiAppOk = false := by
  simp [Controller.multiAppOk, h]

/-- 3.03: with communication lost, the unitary controller holds its last
assigned setpoint. -/
theorem standalone_holds (n l : Int) : unitarySetpoint false n l = l := rfl

/-- 3.04: a two-port PTM fails. -/
theorem two_port_ptm_fails (p : PTM) (h : p.ports = 2) : p.complies = false := by
  simp [PTM.complies, h]

/-- 3.04: a LonWorks OEM must both certify LONMARK compliance and carry the
BTM cost. -/
theorem lonworks_needs_lonmark (b : OemBid) (h1 : b.protocol = .lonWorks)
    (h2 : b.lonmarkCertified = false) : b.ok = false := by
  simp [OemBid.ok, h1, h2]

/-- 3.04: a BACnet OEM with the capability needs nothing more than
cooperation. -/
example : OemBid.ok ⟨.bacnet, false, false, true, false, false, true⟩ = true := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(40, "3.01_BAS_SERVER_HARDWARE"),
   (40, "3.02_NETWORK_ROUTERS_AND_BRIDGES"),
   (40, "3.03_STANDALONE_CONTROLLERS"),
   (40, "3.04_BUILDING_SYSTEMS_INTEGRATION")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BuildingsAutomationHardware
