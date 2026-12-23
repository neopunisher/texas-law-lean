import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 40, § 17903: BAS server, web GUI, DDC and
# application software (2.01, 2.02, 4.01, 5.01)

Parts 2, 4 and 5 of the County's specification for a Building Automation
System (BAS), Order of 2016, § 17903, read from
`data/derived/harris/text.jsonl`:

* **2.01 System overview** – server/thin-client architecture, protocols,
  database, operating systems, browsers, encryption.
* **2.02 Web browser GUI** – navigation, login, panes, graphics, the zone
  colour scheme, BACnet schedules, alarms and events, trends, security roles.
* **4.01 DDC software** – stand-alone functions, failure mode, orderly
  shutdown and automatic restart.
* **5.01 Applications software** – time-of-day scheduling, optimum start/stop,
  source temperature optimization (with its worked formula), demand
  limiting, day/night setback, timed local override, space temperature
  control and its colour code.

**Units.** Temperatures are `Int` in *hundredths of a degree Fahrenheit*
(`55_25` is 55.25 °F); periods in seconds or minutes as stated; versions as
whole numbers (IE "8.0" is `8`).

Findings stated as theorems:
* 5.01 STO: the cap "If (the number of requests received) x (the 'respond by'
  value) > (the 'but no more than' value), use the 'but no more than' value"
  never fires when read literally with the text's own signed values
  (respond by −0.50, no more than 2.0), since the product is never positive
  (`literal_cap_never_binds`). Read literally where it could fire, it would
  turn a downward reset into an upward one. With six requests the literal
  reading drives the setpoint to 54.25 °F, below the 55 °F minimum, while the
  magnitude reading gives 55.25 °F (`six_requests_readings_differ`). The
  worked example (four requests from 57.00 °F gives 55.25 °F) holds on both
  readings (`sto_worked_example`).
* 5.01 says "One of five colors shall be generated"; 2.02 says floor plans use
  green, orange, blue and red, four colours (`palette202_has_four`). The
  fifth colour of 5.01 can only be the "dark blue" band its garbled low-side
  sentence names, which 2.02 never shows (`dark_blue_only_in_501`).
* 5.01 STC examples convert 55 °F as 12.7 °C; 55 °F is 12.78 °C, which rounds
  to 12.8 (`c55_is_12_8`).
* 2.01 asks the GUI to support "Microsoft and Netscape Navigator browsers (5.5
  or later versions)" and in the same section says "Only Internet Explorer 8.0
  or higher will be required"; Netscape 5.5 meets the first and not the
  second (`netscape_55_readings_differ`).
* 2.02 cross-references "see 3.2 J below" for geographic areas of
  responsibility and "see section 3.2 F below" for floor-plan colours. 3.02
  is Network Routers and Bridges; the geographic role assignment is in 2.02
  itself (Security Access) and the colour code is in 5.01 (Space Temperature
  Control). "2.2 B thru 2.2 J" and "2.2 D" refer to lettered subsections the
  published text does not letter. See `wrong_cross_references`.
* 4.01 prints two paragraphs headed "Automatic Restart"; both are encoded.
* 2.02 says e-mail alarms are sent "via any POP3-compatible e-mail server";
  POP3 is a mail-retrieval protocol. Kept as written (`EmailServer.pop3`).
* 5.01 TLO: "The input point will cancel override time already entered" does
  not say what input cancels; read here as a further press restarting the
  override clock (a choice, `tloRemaining`).

Conflicts between these sections and the hardware of 3.01 (operating
systems, browser versions, screen size) are in `BuildingsAutomationHardware`.

This is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.BuildingsAutomationSoftware

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Network protocols named in 2.01. -/
inductive Protocol where
  | bacnetIP | bacnetEthernet | lonWorks | modbus | snmp | proprietaryTCP
  deriving DecidableEq, Repr

/-- Server databases (2.01). -/
inductive Database where
  | msSql2008R2 | msSql2012 | proprietary | other
  deriving DecidableEq, Repr

/-- Operating systems named anywhere in 2.01 or 3.01. -/
inductive OS where
  | winNT | winNT4 | win98 | win2000 | winXP | winServer2008R2 | winServer2012
  | sunSolaris | sunSolaris7 | linux | redHat6 | other
  deriving DecidableEq, Repr

/-- Browsers named in 2.01 / 3.01, with a major version. -/
inductive Browser where
  /-- Internet Explorer, by version in tenths: 5.5 is `55`, 8.0 is `80`. -/
  | ie (versionTenths : Nat)
  | netscape (versionTenths : Nat)
  | pdaBrowser
  | other
  deriving DecidableEq, Repr

/-- Who wrote the BAS server software (2.01). -/
inductive Developer where
  | controllerManufacturer | thirdParty
  deriving DecidableEq, Repr

/-- The six GUI features 2.01 requires "as a minimum". -/
inductive GuiFeature where
  | trending | scheduling | liveGraphics | parameterChange | setpointAdjust | alarmEvent
  deriving DecidableEq, Repr

/-- The six software components of 2.01. -/
inductive Component where
  | serverDbGui | configUtilities | programmingTools | ddcSoftware | applicationSoftware
  | serverDatabase
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### 2.01 System overview -/

/-- What a BAS server software offer provides (2.01). -/
structure Server where
  /-- Server/thin-client, open web standards. -/
  thinClient : Bool
  /-- Protocols supported concurrently over the same data link. -/
  protocols : List Protocol
  intranetAccess : Bool
  internetAccess : Bool
  /-- Client needs no special software (Active-X, fat Java clients). -/
  noSpecialClientSoftware : Bool
  /-- Server platforms supported. -/
  platforms : List OS
  developer : Developer
  features : List GuiFeature
  components : List Component
  database : Database
  /-- Native protocol: BACnet over Ethernet per ASHRAE SPC135. -/
  nativeBACnetEthernet : Bool
  /-- BACnet/IP Annex J. -/
  annexJ : Bool
  /-- OS the BAS client and server software utilize. -/
  utilizes : OS
  /-- Oldest IE version the GUI runs on. -/
  minIE : Nat
  /-- Encryption key length within SSL, bits. -/
  sslBits : Nat
  /-- HTTP as the communication protocol. -/
  http : Bool
  /-- Supports browsers of PDAs "like IPad". -/
  pdaSupport : Bool
  deriving DecidableEq, Repr

/-- 2.01: required concurrent protocols. -/
def requiredProtocols : List Protocol := [.bacnetIP, .lonWorks, .modbus, .snmp]

/-- 2.01: "must support at least the following server platforms (Windows NT,
Sun Solaris and Linux)". -/
def requiredPlatforms : List OS := [.winNT, .sunSolaris, .linux]

/-- 2.01: the six minimum GUI features. -/
def requiredFeatures : List GuiFeature :=
  [.trending, .scheduling, .liveGraphics, .parameterChange, .setpointAdjust, .alarmEvent]

/-- 2.01: the six components. -/
def requiredComponents : List Component :=
  [.serverDbGui, .configUtilities, .programmingTools, .ddcSoftware, .applicationSoftware,
   .serverDatabase]

/-- 2.01: "MS SQL 2008 R2 or 2012"; "Non standard and/or Proprietary
databases are NOT acceptable". -/
def Database.ok : Database → Bool
  | .msSql2008R2 | .msSql2012 => true
  | _ => false

/-- 2.01 Cross Platform Capability: "shall utilize Windows Server 2008 RS or
Windows Server 2012" ("RS" read as R2). -/
def OS.ok201 : OS → Bool
  | .winServer2008R2 | .winServer2012 => true
  | _ => false

/-- 2.01: minimum SSL key length, bits. -/
def minSslBits : Nat := 128

/-- 2.01: the IE version "Only Internet Explorer 8.0 or higher will be
required". -/
def minIE201 : Nat := 8

/-- 2.01 met. -/
def Server.complies (s : Server) : Bool :=
  s.thinClient && requiredProtocols.all s.protocols.contains
    && !s.protocols.contains .proprietaryTCP
    && s.intranetAccess && s.internetAccess && s.noSpecialClientSoftware
    && requiredPlatforms.all s.platforms.contains
    && s.developer == .controllerManufacturer
    && requiredFeatures.all s.features.contains && requiredComponents.all s.components.contains
    && s.database.ok && s.nativeBACnetEthernet && s.annexJ && s.utilizes.ok201
    && s.minIE ≤ minIE201 && s.sslBits ≥ minSslBits && s.http && s.pdaSupport

/-- 2.01: "it will support Microsoft and Netscape Navigator browsers (5.5 or
later versions)". The "5.5" is read of both browsers, so Internet Explorer 5.0
does not meet it. -/
def browserOk201a : Browser → Bool
  | .ie t => t ≥ 55
  | .netscape t => t ≥ 55
  | _ => false

/-- 2.01: "Only Internet Explorer 8.0 or higher will be required as the GUI". -/
def browserOk201b : Browser → Bool
  | .ie t => t ≥ 80
  | _ => false

/-! ### 2.02 Web browser GUI -/

/-- The panes and navigation of 2.02. -/
structure Navigation where
  navigationPane : Bool
  actionPane : Bool
  /-- Tree and action pane shown simultaneously. -/
  simultaneous : Bool
  /-- Login page requiring a login name and password. -/
  loginNameAndPassword : Bool
  /-- Navigation limited by role privileges and geographic area. -/
  roleBased : Bool
  /-- Action pane defaults to a graphical view. -/
  defaultsToGraphic : Bool
  /-- Graphic pages refresh automatically at an operator-defined rate. -/
  operatorRefreshRate : Bool
  /-- Properties, schedules and trends views; Print, Help, Command, Logout in
  a drop-down. -/
  propertiesView : Bool
  schedulesView : Bool
  trendsView : Bool
  dropDownActions : Bool
  deriving DecidableEq, Repr

/-- 2.02 navigation met. -/
def Navigation.complies (n : Navigation) : Bool :=
  n.navigationPane && n.actionPane && n.simultaneous && n.loginNameAndPassword && n.roleBased
    && n.defaultsToGraphic && n.operatorRefreshRate && n.propertiesView && n.schedulesView
    && n.trendsView && n.dropDownActions

/-- 2.02 Display Size: "1920 by 1080 pixels 24 bit True Color". -/
structure Display where
  width : Nat
  height : Nat
  colorBits : Nat
  deriving DecidableEq, Repr

/-- 2.02 display size met (at least the stated size and depth). -/
def Display.ok202 (d : Display) : Bool :=
  d.width ≥ 1920 && d.height ≥ 1080 && d.colorBits ≥ 24

/-- What a set of colour graphics covers (2.02 Minimum System Color Graphics:
each piece of equipment including each terminal unit, each building, each
floor and zone controlled; plus area maps and floor plans). -/
structure Graphics where
  everyEquipment : Bool
  everyTerminalUnit : Bool
  everyBuilding : Bool
  everyFloorAndZone : Bool
  areaMaps : Bool
  colorFloorPlans : Bool
  /-- Floor-plan colours update dynamically. -/
  dynamicColors : Bool
  /-- Mechanical graphics show selected I/O points with engineering units. -/
  engineeringUnits : Bool
  /-- Rotating or moving components animated. -/
  animation : Bool
  /-- Graphics tools non-proprietary. -/
  nonProprietaryTools : Bool
  deriving DecidableEq, Repr

/-- 2.02 graphics met. -/
def Graphics.complies (g : Graphics) : Bool :=
  g.everyEquipment && g.everyTerminalUnit && g.everyBuilding && g.everyFloorAndZone && g.areaMaps
    && g.colorFloorPlans && g.dynamicColors && g.engineeringUnits && g.animation
    && g.nonProprietaryTools

/-- Colours of the zone display (2.02 and 5.01). -/
inductive Color where
  | green | orange | blue | darkBlue | red
  deriving DecidableEq, Repr

/-- 2.02 Zone Setpoint Adjustments: "The ideal temperature shall be shown as a
green color band. Temperatures warmer than ideal shall be shown in orange.
Temperatures cooler than ideal shall be blue. All alarm colors shall be in
red." -/
def color202 (alarm warmer cooler : Bool) : Color :=
  if alarm then .red else if warmer then .orange else if cooler then .blue else .green

/-- The four colours 2.02 uses. -/
def palette202 : List Color := [.green, .orange, .blue, .red]

/-- Schedule types (2.02): "Types of schedule shall be Normal, Holiday or
Override". -/
inductive ScheduleType where
  | normal | holiday | override
  deriving DecidableEq, Repr

/-- A week-of-month field (2.02): 1–5, last, or any. -/
inductive WeekOfMonth where
  | nth (n : Nat)
  | last
  | any
  deriving DecidableEq, Repr

/-- A date for schedule matching: month 1–12, day of month, day of week 0–6
(Monday = 0), and the number of days in the month. -/
structure Day where
  month : Nat
  dom : Nat
  dow : Nat
  daysInMonth : Nat
  deriving DecidableEq, Repr

/-- 2.02: "Any combination of Month of Year (1-12, any), Week of Month (1-5,
last, any), Day of Week (M-Sun, Any)". `none` is "any". -/
structure Recurrence where
  month : Option Nat
  week : WeekOfMonth
  dow : Option Nat
  deriving DecidableEq, Repr

/-- Is a recurrence field set well-formed (months 1–12, weeks 1–5, days 0–6)? -/
def Recurrence.wellFormed (r : Recurrence) : Bool :=
  (match r.month with | some m => 1 ≤ m && m ≤ 12 | none => true)
    && (match r.week with | .nth n => 1 ≤ n && n ≤ 5 | _ => true)
    && (match r.dow with | some d => d ≤ 6 | none => true)

/-- Does a day fall under a recurrence? Week n of the month is days
7(n−1)+1 … 7n; "last" is the last seven days. -/
def Recurrence.matches (r : Recurrence) (d : Day) : Bool :=
  (match r.month with | some m => m == d.month | none => true)
    && (match r.week with
        | .nth n => 7 * (n - 1) < d.dom && d.dom ≤ 7 * n
        | .last => d.dom + 7 > d.daysInMonth
        | .any => true)
    && (match r.dow with | some w => w == d.dow | none => true)

/-- 2.02's own example: "second Tuesday of every month". -/
def secondTuesday : Recurrence := { month := none, week := .nth 2, dow := some 1 }

/-- The schedule capabilities of 2.02. -/
structure Scheduling where
  /-- BACnet Schedule Object, Calendar Object, Weekly Schedule and Exception
  Schedule properties. -/
  bacnetObjects : Bool
  types : List ScheduleType
  specificDate : Bool
  dateRange : Bool
  recurrence : Bool
  savedCalendars : Bool
  clickAndDrag : Bool
  partialDayExceptions : Bool
  /-- Field devices keep only their part of the schedule; the server writes
  the needed objects into each device. -/
  distributed : Bool
  /-- Operator "with password access" downloads the schedule by clicking. -/
  passwordForDownload : Bool
  deriving DecidableEq, Repr

/-- 2.02 scheduling met. -/
def Scheduling.complies (s : Scheduling) : Bool :=
  s.bacnetObjects && [ScheduleType.normal, .holiday, .override].all s.types.contains
    && s.specificDate && s.dateRange && s.recurrence && s.savedCalendars && s.clickAndDrag
    && s.partialDayExceptions && s.distributed && s.passwordForDownload

/-- Alarm reporting actions (2.02). -/
inductive Reporting where
  | print | email | fileWrite
  deriving DecidableEq, Repr

/-- The mail server alarms are sent through (2.02: "any POP3-compatible e-mail
server"). -/
inductive EmailServer where
  | pop3 | other
  deriving DecidableEq, Repr

/-- The alarm and event capabilities of 2.02. -/
structure Alarms where
  actions : List Reporting
  emailServer : EmailServer
  /-- Copies to several e-mail accounts; paging through e-mail. -/
  multipleRecipients : Bool
  paging : Bool
  /-- The ASCII file-write content is operator-definable. -/
  fileOperatorDefined : Bool
  /-- Each event shows category (icon per category), date/time, status, report,
  and a bold URL link to the graphic. -/
  eventCategoryIcon : Bool
  eventTimestamp : Bool
  eventStatus : Bool
  eventReport : Bool
  eventUrl : Bool
  /-- Sort, edit templates, acknowledge, force return to normal. -/
  operatorActions : Bool
  /-- Template properties: name, description, severity, ack requirement,
  high/low limit, out-of-range. -/
  templateProps : Nat
  /-- Events time-stamped at the DDC control module using its own clock. -/
  stampedAtModule : Bool
  /-- Event type configurable per BACnet object. -/
  perObjectConfig : Bool
  /-- Acknowledged and closed events auto-deleted and archived to a text file
  after an operator-defined period. -/
  autoDeleteArchive : Bool
  deriving DecidableEq, Repr

/-- 2.02: the six minimum template properties. -/
def minTemplateProps : Nat := 6

/-- 2.02 alarms met. -/
def Alarms.complies (a : Alarms) : Bool :=
  [Reporting.print, .email, .fileWrite].all a.actions.contains && a.emailServer == .pop3
    && a.multipleRecipients && a.paging && a.fileOperatorDefined && a.eventCategoryIcon
    && a.eventTimestamp && a.eventStatus && a.eventReport && a.eventUrl && a.operatorActions
    && a.templateProps ≥ minTemplateProps && a.stampedAtModule && a.perObjectConfig
    && a.autoDeleteArchive

/-- The trend capabilities of 2.02. -/
structure Trends where
  bacnetTrendLog : Bool
  /-- Analog, digital or calculated points displayed simultaneously. -/
  mixedPoints : Bool
  /-- Collected locally by controllers, kept in non-volatile memory. -/
  localCollection : Bool
  nonVolatile : Bool
  /-- Relies on a gateway/router to run trends (NOT acceptable). -/
  gatewayTrends : Bool
  /-- Smallest sample interval, seconds. -/
  minIntervalSec : Nat
  perPointInterval : Bool
  autoScaleAxis : Bool
  dynamicUpdate : Bool
  zoomPan : Bool
  copyPaste : Bool
  viewFromEquipment : Bool
  deriving DecidableEq, Repr

/-- 2.02: "Sample intervals shall be as small as one second." -/
def maxMinIntervalSec : Nat := 1

/-- 2.02 trends met. -/
def Trends.complies (t : Trends) : Bool :=
  t.bacnetTrendLog && t.mixedPoints && t.localCollection && t.nonVolatile && !t.gatewayTrends
    && t.minIntervalSec ≤ maxMinIntervalSec && t.perPointInterval && t.autoScaleAxis
    && t.dynamicUpdate && t.zoomPan && t.copyPaste && t.viewFromEquipment

/-- Privilege classes (2.02 Security Access). -/
inductive Privilege where
  -- View
  | navTrees | operators | rolesPrivileges | templatesReporting
  -- Edit
  | setpoint | tuningLogic | manualOverride | pointAssignment
  -- Function
  | alarmAck | memoryDownload | upload | schedules | scheduleGroups | manualCommands | print
  | alarmMaintenance
  deriving DecidableEq, Repr

/-- 2.02: the edit privileges. -/
def Privilege.isEdit : Privilege → Bool
  | .setpoint | .tuningLogic | .manualOverride | .pointAssignment => true
  | _ => false

/-- An operator role (2.02): privileges plus a geographic area. -/
structure Role where
  privileges : List Privilege
  areas : List String
  deriving DecidableEq, Repr

/-- An operator. -/
structure Operator where
  loggedIn : Bool
  role : Role
  deriving DecidableEq, Repr

/-- 2.02: an operator may change a setpoint in an area only when logged in
with a role holding the setpoint privilege for that area. -/
def mayAdjustSetpoint (o : Operator) (area : String) : Bool :=
  o.loggedIn && o.role.privileges.contains .setpoint && o.role.areas.contains area

/-! ### 4.01 DDC software -/

/-- The four minimum functions of each control module (4.01). -/
inductive ModuleFunction where
  | events | applications | ddc | trends
  deriving DecidableEq, Repr

/-- A control module's behaviour (4.01). -/
structure ControlModule where
  standalone : Bool
  /-- Operator can design and modify sequences and tuning. -/
  operatorProgrammable : Bool
  functions : List ModuleFunction
  /-- All DDC software resides in the module. -/
  softwareResident : Bool
  /-- On module failure, points go to the failure mode of the I/O table. -/
  failureModeOnFault : Bool
  /-- Power failure causes orderly shutdown without loss of program memory. -/
  orderlyShutdown : Bool
  keepsMemory : Bool
  /-- Restarts automatically and reports time and date of failure and
  restoration at the workstation (first "Automatic Restart"). -/
  autoRestart : Bool
  reportsOutage : Bool
  /-- Restarts field equipment with an operator-defined delay per piece of
  equipment (second "Automatic Restart"). -/
  perEquipmentDelay : Bool
  deriving DecidableEq, Repr

/-- 4.01 met. -/
def ControlModule.complies (m : ControlModule) : Bool :=
  m.standalone && m.operatorProgrammable
    && [ModuleFunction.events, .applications, .ddc, .trends].all m.functions.contains
    && m.softwareResident && m.failureModeOnFault && m.orderlyShutdown && m.keepsMemory
    && m.autoRestart && m.reportsOutage && m.perEquipmentDelay

/-- 4.01: equipment restart times after power returns at `t`: each piece
starts at `t + delay` for its own operator-defined delay. -/
def restartTimes (t : Nat) (delays : List Nat) : List Nat := delays.map (t + ·)

/-! ### 5.01 Applications software -/

/-- Where an application algorithm runs (5.01 opening words). -/
inductive Host where
  | multiAppController | singleAppController | workstation | server | router
  deriving DecidableEq, Repr

/-- 5.01: algorithms "MUST reside at the local Multi-Application or
Single-Application Controller level". -/
def Host.ok : Host → Bool
  | .multiAppController | .singleAppController => true
  | _ => false

/-- Time-of-day scheduling (5.01 TOD). -/
structure TOD where
  byBuildingAreaZoneGroups : Bool
  beginEndDatesTimes : Bool
  /-- Years in advance dated schedules may be entered. -/
  yearsAdvance : Nat
  selfDeleting : Bool
  autoLeapYear : Bool
  deriving DecidableEq, Repr

/-- 5.01: "Dated schedules shall be entered up to 9 (nine) years in advance." -/
def minYearsAdvance : Nat := 9

/-- 5.01 TOD met. -/
def TOD.complies (t : TOD) : Bool :=
  t.byBuildingAreaZoneGroups && t.beginEndDatesTimes && t.yearsAdvance ≥ minYearsAdvance
    && t.selfDeleting && t.autoLeapYear

/-- 5.01: a self-deleting schedule is active on `day` only up to its end date. -/
def scheduleRetained (endDay day : Nat) : Bool := day ≤ endDay

/-- 5.01 OSS/OED: start lead time, in minutes, for a zone `gap` hundredths
of a degree from setpoint served by equipment of capacity `rate` hundredths
of a degree per hour (operator adjustable). The text says the schedule
"slides" on these two values without a formula; time = gap / rate, rounded
up, is the reading used here. -/
def ossLeadMinutes (gap rate : Nat) : Nat :=
  if rate = 0 then 0 else (gap * 60 + rate - 1) / rate

/-- 5.01 STO parameters, all in hundredths of °F (owner defined). -/
structure STO where
  initial : Int
  max : Int
  min : Int
  /-- Update period, seconds. -/
  periodSec : Nat
  trimBy : Int
  respondBy : Int
  noMoreThan : Int
  deriving DecidableEq, Repr

/-- The text's example: "Initial setpoint is 60.00, Max. setpoint is 65.00,
Min. setpoint is 55.00. Every 2.0 mins, trim by 0.25 and respond by -0.50 but
no more than 2.0." -/
def stoExample : STO :=
  { initial := 60_00, max := 65_00, min := 55_00, periodSec := 120, trimBy := 25,
    respondBy := -50, noMoreThan := 2_00 }

/-- Clamp into [min, max] ("reset between an operator defined maximum and a
minimum setpoint"). -/
def STO.clamp (p : STO) (x : Int) : Int := if x < p.min then p.min else if x > p.max then p.max
  else x

/-- 5.01, literally: "New setpoint = prev setpoint + 'trim by' + ('respond by'
x no. of req.) ... If (the number of requests received) x (the 'respond by'
value) > (the 'but no more than' value), use the 'but no more than' value
inside the parenthesis". -/
def STO.nextLiteral (p : STO) (prev : Int) (n : Nat) : Int :=
  let resp := p.respondBy * n
  let resp := if resp > p.noMoreThan then p.noMoreThan else resp
  p.clamp (prev + p.trimBy + resp)

/-- 5.01, read by magnitude: the response is limited to `noMoreThan` in size,
keeping its sign. -/
def STO.nextMagnitude (p : STO) (prev : Int) (n : Nat) : Int :=
  let resp := p.respondBy * n
  let resp := if resp > p.noMoreThan then p.noMoreThan
    else if resp < -p.noMoreThan then -p.noMoreThan else resp
  p.clamp (prev + p.trimBy + resp)

/-- The same without clamping (the text's formula as printed). -/
def STO.rawLiteral (p : STO) (prev : Int) (n : Nat) : Int :=
  let resp := p.respondBy * n
  prev + p.trimBy + (if resp > p.noMoreThan then p.noMoreThan else resp)

/-- Demand limiting (5.01 DL). -/
structure DemandLimit where
  ratePeriods : Nat
  multipleMeters : Bool
  demandLevels : Nat
  /-- Sliding window length, minutes (operator selectable). -/
  windowMin : Nat
  rotatingShedTables : Bool
  /-- Equipment setpoints settable per demand level, not shed. -/
  perLevelSetpoints : Bool
  /-- Alarm when no kW pulse within an operator-adjustable time. -/
  failedMeterAlarm : Bool
  failSafeShed : Bool
  /-- Archive current day, month to date, year to date. -/
  archive : Bool
  deriving DecidableEq, Repr

/-- 5.01 DL met: at least six rate periods, at least three demand levels,
window 1 to 60 whole minutes, no rotating shed tables. -/
def DemandLimit.complies (d : DemandLimit) : Bool :=
  d.ratePeriods ≥ 6 && d.multipleMeters && d.demandLevels ≥ 3 && 1 ≤ d.windowMin
    && d.windowMin ≤ 60 && !d.rotatingShedTables && d.perLevelSetpoints && d.failedMeterAlarm
    && d.failSafeShed && d.archive

/-- 5.01 DL failed meter protection: alarm when the time since the last kW
pulse exceeds the operator's limit. -/
def failedMeter (sinceLastPulse limit : Nat) : Bool := sinceLastPulse > limit

/-- 5.01 DNS: heating in unoccupied mode. Heating comes on when the space
reaches the low end of the setback range and stays on until it is back in
the range (read: above the low end). -/
def dnsHeating (wasOn : Bool) (t low : Int) : Bool :=
  if t ≤ low then true else if wasOn then t < low else false

/-- 5.01 DNS: outside and exhaust air dampers closed when unoccupied, "except
for 100% outside air units". `true` = dampers may be closed. -/
def dnsCloseDampers (unoccupied hundredPctOA : Bool) : Bool := unoccupied && !hundredPctOA

/-- 5.01 DNS: the three operator parameters. -/
inductive DnsParam where
  | setpoints | nightBand | period
  deriving DecidableEq, Repr

/-- Timed local override input device (5.01 TLO). -/
inductive TloDevice where
  | pushButton | windUpTimer | onOffSwitch
  deriving DecidableEq, Repr

/-- 5.01 TLO, push button: override time remaining after a press, in
minutes, given the time left, the operator's ON time per pulse and the
total maximum. "The input point will cancel override time already
entered" is read as: a press replaces the remaining time with one pulse's
worth (a choice), never above the maximum. -/
def tloRemaining (_left perPulse maxTotal : Nat) : Nat := min perPulse maxTotal

/-- 5.01 TLO, the other reading: each press adds a pulse's worth, up to the
maximum. -/
def tloRemainingAdd (left perPulse maxTotal : Nat) : Nat := min (left + perPulse) maxTotal

/-- 5.01 TLO: override history kept for year to date, month to date and the
current day. -/
structure TloHistory where
  ytd : Bool
  mtd : Bool
  today : Bool
  storedOrPrintedDaily : Bool
  deriving DecidableEq, Repr

/-! #### 5.01 Space temperature control -/

/-- 5.01 STC: the setpoints of one mode, hundredths of °F. -/
structure Setpoints where
  heat : Int
  cool : Int
  deriving DecidableEq, Repr

/-- "two space temperature setpoints ... separated by a dead band". -/
def Setpoints.ok (s : Setpoints) : Bool := s.heat < s.cool

/-- 5.01 examples: occupied heating 72 °F, cooling 76 °F. -/
def occupiedExample : Setpoints := { heat := 72_00, cool := 76_00 }

/-- 5.01 examples: unoccupied heating 55 °F, cooling 90 °F. -/
def unoccupiedExample : Setpoints := { heat := 55_00, cool := 90_00 }

/-- Which setpoint is operative. -/
inductive Operative where
  | heating | cooling
  deriving DecidableEq, Repr

/-- 5.01: "The cooling setpoint is operative if the actual space temperature
has more recently been equal to or greater than the cooling setpoint. The
heating setpoint is operative if the actual space temperature has more
recently been equal to or less than the heating setpoint." -/
def operative (s : Setpoints) (prev : Operative) (t : Int) : Operative :=
  if t ≥ s.cool then .cooling else if t ≤ s.heat then .heating else prev

/-- 5.01 colour bands (operator definable), hundredths of °F. -/
structure Bands where
  orangeOffset : Int
  blueOffset : Int
  darkBlueOffset : Int
  deriving DecidableEq, Repr

/-- 5.01 Color Code, as read here: green in the dead band; orange above the
cooling setpoint up to the orange offset, red beyond; blue below the heating
setpoint down to the blue offset, dark blue down to a further dark blue
offset, red beyond. The low-side sentence ("Upon further temperature
decrease blue band offset minus the dark blue band offset the color shall
change to red") is garbled; this reading is the one that yields the "five
colors" the text announces. -/
def color501 (s : Setpoints) (b : Bands) (t : Int) : Color :=
  if t > s.cool + b.orangeOffset then .red
  else if t > s.cool then .orange
  else if t < s.heat - b.blueOffset - b.darkBlueOffset then .red
  else if t < s.heat - b.blueOffset then .darkBlue
  else if t < s.heat then .blue
  else .green

/-- 5.01: at red "an alarm shall be generated to notify the operator". -/
def alarm501 (s : Setpoints) (b : Bands) (t : Int) : Bool := color501 s b t == .red

/-- 5.01 Additional Cooling: requested when orange or high red, unless the
operator disabled it. -/
def coolingRequest (s : Setpoints) (_b : Bands) (t : Int) (enabled : Bool) : Bool :=
  enabled && t > s.cool

/-- 5.01 Additional Heating: requested when blue or low red, unless
disabled. -/
def heatingRequest (s : Setpoints) (_b : Bands) (t : Int) (enabled : Bool) : Bool :=
  enabled && t < s.heat

/-- 5.01 STC: the operator's mode schedule may be by time, date or day of
week; optimum start moves from unoccupied to occupied setpoints; a PID loop
modulates dampers (and heat) to setpoint. -/
structure STCFeatures where
  scheduleByTimeDateDow : Bool
  optimumStart : Bool
  /-- Optimum start considers rate of rise/fall, outside temperature, and
  envelope coefficients. -/
  optimumStartInputs : Nat
  pidLoop : Bool
  operatorDefinable : Bool
  deriving DecidableEq, Repr

/-- 5.01 STC features met (the optimum start algorithm considers the three
inputs the text lists). -/
def STCFeatures.complies (f : STCFeatures) : Bool :=
  f.scheduleByTimeDateDow && f.optimumStart && f.optimumStartInputs ≥ 3 && f.pidLoop
    && f.operatorDefinable

/-- Fahrenheit (hundredths) to Celsius (tenths), rounded to nearest. -/
def fToCTenthsRounded (f : Int) : Int := ((f - 32_00) * 10 * 5 / 9 + 50) / 100

/-! ### Cross-references -/

/-- Sections of § 17903 by the topic they actually hold. -/
inductive Topic where
  | systemOverview | webGui | geographicRoles | serverHardware | routers | controllers
  | integration | fieldHardware | ddc | colorCode
  deriving DecidableEq, Repr

/-- Where each topic lives in the published text. -/
def sectionOf : Topic → String
  | .systemOverview => "2.01"
  | .webGui => "2.02"
  | .geographicRoles => "2.02"
  | .serverHardware => "3.01"
  | .routers => "3.02"
  | .controllers => "3.03"
  | .integration => "3.04"
  | .fieldHardware => "3.05"
  | .ddc => "4.01"
  | .colorCode => "5.01"

/-! ## 3. Statements and proofs -/

/-- 2.01: a proprietary database fails, whatever else is offered. -/
theorem proprietary_db_fails (s : Server) (h : s.database = .proprietary) :
    s.complies = false := by
  simp [Server.complies, h, Database.ok]

/-- 2.01: a server not supporting Linux fails. -/
theorem linux_required (s : Server) (h : s.platforms.contains .linux = false) :
    s.complies = false := by
  simp only [Server.complies, requiredPlatforms, List.all_cons, h]
  simp

/-- 2.01: third-party BAS software is not acceptable. -/
theorem third_party_fails (s : Server) (h : s.developer = .thirdParty) : s.complies = false := by
  simp [Server.complies, h]

/-- 2.01: Netscape 5.5 meets the "Microsoft and Netscape Navigator browsers
(5.5 or later versions)" sentence and not the "Only Internet Explorer 8.0 or higher"
sentence; IE 6 likewise. -/
theorem netscape_55_readings_differ :
    browserOk201a (.netscape 55) = true ∧ browserOk201b (.netscape 55) = false
    ∧ browserOk201a (.ie 60) = true ∧ browserOk201b (.ie 60) = false := by decide

/-- 2.01: Internet Explorer 5.0 is below "5.5 or later versions"; 5.5 meets it. -/
example : browserOk201a (.ie 50) = false ∧ browserOk201a (.ie 55) = true := by decide

/-- 2.02: a 1024 × 768 display falls short. -/
theorem xga_short : Display.ok202 { width := 1024, height := 768, colorBits := 24 } = false := by
  decide

/-- 2.02: the second Tuesday of a month (here the 9th, a Tuesday) matches the
text's example recurrence; the 2nd and 16th do not. -/
example : secondTuesday.matches { month := 3, dom := 9, dow := 1, daysInMonth := 31 } = true
    ∧ secondTuesday.matches { month := 3, dom := 2, dow := 1, daysInMonth := 31 } = false
    ∧ secondTuesday.matches { month := 3, dom := 16, dow := 1, daysInMonth := 31 } = false := by
  decide

/-- 2.02: "any" in every field matches every day. -/
theorem any_matches_all (d : Day) :
    Recurrence.matches { month := none, week := .any, dow := none } d = true := by
  simp [Recurrence.matches]

/-- 2.02: a week-of-month of 6 is outside the "1-5" the text allows. -/
example : Recurrence.wellFormed { month := none, week := .nth 6, dow := none } = false := by decide

/-- 2.02: the GUI palette has four colours. -/
theorem palette202_has_four : palette202.length = 4 := rfl

/-- 2.02: the 2.02 rule never yields dark blue. -/
theorem color202_no_dark_blue (a w c : Bool) : color202 a w c ≠ .darkBlue := by
  cases a <;> cases w <;> cases c <;> simp [color202]

/-- 5.01 vs 2.02: with any positive blue band, some temperature shows dark
blue under 5.01, a colour 2.02 never uses. -/
theorem dark_blue_only_in_501 (s : Setpoints) (b : Bands) (hb : 0 ≤ b.blueOffset)
    (ho : 0 ≤ b.orangeOffset) (hd : 0 < b.darkBlueOffset) (hs : s.ok = true) :
    color501 s b (s.heat - b.blueOffset - 1) = .darkBlue ∧ Color.darkBlue ∉ palette202 := by
  simp [Setpoints.ok] at hs
  refine ⟨?_, by decide⟩
  unfold color501
  split
  · omega
  · split
    · omega
    · split
      · omega
      · split
        · rfl
        · omega

/-- 5.01 with the text's occupied example and 2 °F bands: 74 °F is green,
77 °F orange, 79 °F red (alarm), 71 °F blue, 69 °F dark blue, 67 °F red. -/
example : let b : Bands := { orangeOffset := 2_00, blueOffset := 2_00, darkBlueOffset := 2_00 }
    color501 occupiedExample b 74_00 = .green ∧ color501 occupiedExample b 77_00 = .orange
    ∧ color501 occupiedExample b 79_00 = .red ∧ color501 occupiedExample b 71_00 = .blue
    ∧ color501 occupiedExample b 69_00 = .darkBlue ∧ color501 occupiedExample b 67_00 = .red := by
  decide

/-- 5.01: the operative setpoint is the cooling one at or above the cooling
setpoint, whatever came before. -/
theorem cooling_operative (s : Setpoints) (p : Operative) (t : Int) (h : t ≥ s.cool) :
    operative s p t = .cooling := by
  simp [operative, h]

/-- 5.01: inside the dead band the operative setpoint does not change. -/
theorem deadband_keeps (s : Setpoints) (p : Operative) (t : Int) (h1 : t < s.cool)
    (h2 : t > s.heat) : operative s p t = p := by
  simp only [operative]
  split
  · omega
  · split
    · omega
    · rfl

/-- 5.01: both examples keep heating below cooling. -/
example : occupiedExample.ok = true ∧ unoccupiedExample.ok = true := by decide

/-- 5.01: heating and cooling are never requested together. -/
theorem no_simultaneous_requests (s : Setpoints) (b : Bands) (t : Int) (e1 e2 : Bool)
    (hs : s.ok = true) : !(coolingRequest s b t e1 && heatingRequest s b t e2) = true := by
  simp [Setpoints.ok] at hs
  simp only [coolingRequest, heatingRequest]
  cases e1 <;> cases e2 <;> simp
  omega

/-- The STC examples: 72 °F is 22.2 °C, 55 °F is 12.8 °C (the text prints
12.7), 90 °F is 32.2 °C (the text prints 32). -/
theorem c55_is_12_8 : fToCTenthsRounded 55_00 = 128 ∧ fToCTenthsRounded 72_00 = 222
    ∧ fToCTenthsRounded 76_00 = 244 ∧ fToCTenthsRounded 90_00 = 322 := by decide

/-- 5.01 STO: the worked example. Four requests from 57.00 °F give 55.25 °F,
on either reading. -/
theorem sto_worked_example :
    stoExample.nextLiteral 57_00 4 = 55_25 ∧ stoExample.nextMagnitude 57_00 4 = 55_25 := by
  decide

/-- 5.01 STO: with the text's negative "respond by" and positive cap, the
literal cap never fires: the raw formula is never limited. -/
theorem literal_cap_never_binds (n : Nat) (prev : Int) :
    stoExample.rawLiteral prev n = prev + 25 + (-50) * (n : Int) := by
  simp only [STO.rawLiteral, stoExample]
  have : ¬ ((-50 : Int) * (n : Int) > 2_00) := by omega
  simp [this]

/-- 5.01 STO: with six requests the literal formula drops 3.00 °F before the
minimum stops it at 55.00 °F, while the magnitude reading drops 2.00 °F to
55.25 °F. Unclamped, the literal formula gives 54.25 °F, below the 55 °F
minimum. -/
theorem six_requests_readings_differ :
    stoExample.rawLiteral 57_00 6 = 54_25 ∧ stoExample.nextLiteral 57_00 6 = 55_00
    ∧ stoExample.nextMagnitude 57_00 6 = 55_25 := by decide

/-- 5.01 STO: with no requests the setpoint trims up by 0.25 °F each period. -/
example : stoExample.nextLiteral 60_00 0 = 60_25 := by decide

/-- 5.01 STO: the setpoint never leaves [min, max] on either reading. -/
theorem clamp_bounded (p : STO) (x : Int) (h : p.min ≤ p.max) :
    p.min ≤ p.clamp x ∧ p.clamp x ≤ p.max := by
  unfold STO.clamp
  split
  · omega
  · split <;> omega

/-- 5.01 STO: with the example's limits the setpoint never leaves
[55.00, 65.00] °F on either reading. -/
theorem sto_bounded (prev : Int) (n : Nat) :
    55_00 ≤ stoExample.nextMagnitude prev n ∧ stoExample.nextMagnitude prev n ≤ 65_00
    ∧ 55_00 ≤ stoExample.nextLiteral prev n ∧ stoExample.nextLiteral prev n ≤ 65_00 := by
  have h : stoExample.min ≤ stoExample.max := by decide
  have h1 := clamp_bounded stoExample
    (prev + stoExample.trimBy + (if stoExample.respondBy * n > stoExample.noMoreThan then
      stoExample.noMoreThan else if stoExample.respondBy * n < -stoExample.noMoreThan then
      -stoExample.noMoreThan else stoExample.respondBy * n)) h
  have h2 := clamp_bounded stoExample
    (prev + stoExample.trimBy + (if stoExample.respondBy * n > stoExample.noMoreThan then
      stoExample.noMoreThan else stoExample.respondBy * n)) h
  exact ⟨h1.1, h1.2, h2.1, h2.2⟩

/-- 5.01 DL: five rate periods fall short; a 90-minute window is too long. -/
example : DemandLimit.complies ⟨5, true, 3, 15, false, true, true, true, true⟩ = false
    ∧ DemandLimit.complies ⟨6, true, 3, 90, false, true, true, true, true⟩ = false
    ∧ DemandLimit.complies ⟨6, true, 3, 15, false, true, true, true, true⟩ = true := by decide

/-- 5.01 DL: rotating shed tables are never acceptable. -/
theorem rotating_shed_fails (d : DemandLimit) (h : d.rotatingShedTables = true) :
    d.complies = false := by
  simp [DemandLimit.complies, h]

/-- 5.01: an algorithm on the server or workstation is not acceptable. -/
example : Host.server.ok = false ∧ Host.workstation.ok = false ∧ Host.router.ok = false := by
  decide

/-- 5.01 TOD: eight years of advance scheduling is short. -/
example : TOD.complies ⟨true, true, 8, true, true⟩ = false
    ∧ TOD.complies ⟨true, true, 9, true, true⟩ = true := by decide

/-- 5.01 DNS: 100% outside air units keep their dampers open unoccupied. -/
theorem dns_100pct_oa (u : Bool) : dnsCloseDampers u true = false := by cases u <;> rfl

/-- 5.01 DNS: heating that came on stays on while the space is below the low
end, and is off once inside the range. -/
example : dnsHeating false 55_00 55_00 = true ∧ dnsHeating true 54_50 55_00 = true
    ∧ dnsHeating true 56_00 55_00 = false := by decide

/-- 5.01 TLO: the two readings of "cancel override time already entered"
differ: with 30 minutes left and 60 per pulse (120 max) a press gives 60 or
90. -/
theorem tlo_readings_differ : tloRemaining 30 60 120 = 60 ∧ tloRemainingAdd 30 60 120 = 90 := by
  decide

/-- 5.01 TLO: either way the total never exceeds the operator's maximum. -/
theorem tlo_capped (l p m : Nat) : tloRemaining l p m ≤ m ∧ tloRemainingAdd l p m ≤ m := by
  simp [tloRemaining, tloRemainingAdd]; omega

/-- 5.01 OSS: a 4 °F gap with 2 °F/hour capacity needs a two-hour lead. -/
example : ossLeadMinutes 4_00 2_00 = 120 := by decide

/-- 4.01: each piece of equipment restarts after its own delay. -/
example : restartTimes 100 [0, 30, 60] = [100, 130, 160] := rfl

/-- 4.01: a module that loses program memory on power failure fails. -/
theorem memory_loss_fails (m : ControlModule) (h : m.keepsMemory = false) :
    m.complies = false := by
  simp [ControlModule.complies, h]

/-- 2.02: without the setpoint privilege no setpoint change, logged in or not. -/
theorem setpoint_needs_privilege (o : Operator) (a : String)
    (h : o.role.privileges.contains .setpoint = false) : mayAdjustSetpoint o a = false := by
  unfold mayAdjustSetpoint; rw [h]; simp

/-- 2.02: two technicians with the same role, different areas (the text's
example of geographic assignment). -/
example : let r1 : Role := { privileges := [.setpoint], areas := ["North"] }
    let r2 : Role := { privileges := [.setpoint], areas := ["South"] }
    mayAdjustSetpoint ⟨true, r1⟩ "North" = true ∧ mayAdjustSetpoint ⟨true, r2⟩ "North" = false := by
  decide

/-- 2.02's "see 3.2 J below" (geographic areas) and "see section 3.2 F below"
(floor-plan colours) point at 3.02, which is about routers; the topics are in
2.02 and 5.01. -/
theorem wrong_cross_references :
    sectionOf .routers = "3.02" ∧ sectionOf .geographicRoles ≠ "3.02"
    ∧ sectionOf .colorCode ≠ "3.02" := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(40, "2.01_SYSTEM_OVERVIEW"),
   (40, "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE"),
   (40, "4.01_OVERVIEW"),
   (40, "5.01_GENERAL")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BuildingsAutomationSoftware
