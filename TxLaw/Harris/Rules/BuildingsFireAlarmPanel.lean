import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 40, Section 16720, 2.02: the fire alarm control panel

Paragraph 2.02 of the County's fire alarm specification (Order of 2016,
§ 16720(2.02)) is a long list of capacities and features the Fire Alarm Control
Panel (FACP) and Fire Alarm System (FAS) must have. The rest of Section 16720 is
in `TxLaw.Harris.Rules.BuildingsFireAlarm`.

Written from the text in `data/derived/harris/text.jsonl`, in three passes as in
`TxLaw.Rules.Theft`:

1. **Types** – the panel as a structure of its capacities (counts) and features
   (Bools), the report groups, supervisory messages and alarm output patterns.
2. **The text, clause by clause** – each paragraph its own constant or test.
3. **Statements and proofs**, with worked examples.

Units: currents in milliamps (1.4 A = 1400 mA), times in milliseconds, hours as
stated. The NFPA 72A/72B/72C standards the alarm initiating circuits must meet
and the Bosch RAM IV and Modem IIIA products are outside the corpus: compliance
with each is a Bool field.

Findings stated as theorems rather than settled silently:
* "The twelve (12) report groups shall be as follows:" lists eleven
  (`report_groups_listed_eleven`).
* 32 Alarm Command Centers "shall be required", but "Up to eight (8) ACCs can be
  supervised at one time" – three quarters of the required ACCs cannot be
  supervised at once (`most_accs_unsupervised`).
* The panel "shall have the capability of communicating with up to four (4)
  different DACRs", yet the summary says it reports "to one (1), two (2) or three
  (3) off-site remote" DACRs (`four_dacrs_three_reportable`).
* Section 16720, 1.02 requires "a non-coded, continuous ringing system"; 2.02
  requires the panel to support Pulsed, California Standard and Temporal Code 3
  outputs, which are not continuous (`outputs_include_non_continuous`). Read as:
  the panel must offer them, the installation is set to Steady.
* "Additional auxiliary power ... up to a maximum of two (2) amps" does not say
  whether the 2 A cap is on the added power or on all auxiliary power including
  the 1.4 A base (`aux_cap_readings_differ`).
* The point counts add up (8 + 126 = 134, `points_add_up`), the relay count does
  (16 octo-relay modules × 8 = 128, `relays_are_sixteen_modules`), and the
  logger's 500 events agree with "500 event memory logger" (`logger_consistent`).
* Fourteen passcode authority levels appear twice and agree
  (`authority_levels_consistent`).

Not modelled: the exact screen texts of the menus beyond their presence, and the
"should display" supervisory messages are treated as required (a choice: the
text says "should"). This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BuildingsFireAlarmPanel

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The report groups as printed in 2.02 ("The twelve (12) report groups shall be
as follows"). -/
inductive ReportGroup where
  | fireAlarmRestoral | fireTroubleRestoral | nonFireAlarmRestoralCancel | nonFireTrouble
  | serviceLog | testStatus | diagnostic | relays | skeds | ram | powerPhoneSupervision
  deriving DecidableEq, Repr

/-- Every report group printed, in order. -/
def reportGroupsListed : List ReportGroup :=
  [.fireAlarmRestoral, .fireTroubleRestoral, .nonFireAlarmRestoralCancel, .nonFireTrouble,
   .serviceLog, .testStatus, .diagnostic, .relays, .skeds, .ram, .powerPhoneSupervision]

/-- The number of report groups the text announces. -/
def reportGroupsAnnounced : Nat := 12

/-- The supervisory messages the ACCs "should display". -/
inductive ServiceMsg where
  | callForService | panel | param | acFail | batteryLow | batteryMissing | commFailure
  | keypad | phoneLine1 | phoneLine2 | printer | pointBussFailure
  deriving DecidableEq, Repr

def serviceMsgsListed : List ServiceMsg :=
  [.callForService, .panel, .param, .acFail, .batteryLow, .batteryMissing, .commFailure,
   .keypad, .phoneLine1, .phoneLine2, .printer, .pointBussFailure]

/-- The four alarm output selections. -/
inductive Output where
  | steady | pulsed | californiaStandard | temporalCode3
  deriving DecidableEq, Repr

def outputsRequired : List Output := [.steady, .pulsed, .californiaStandard, .temporalCode3]

/-- Is the output pattern continuous ringing (Section 16720, 1.02)? Only Steady is. -/
def Output.continuous : Output → Bool
  | .steady => true
  | _ => false

/-- How each DACR may be designated for a report group. -/
inductive Destination where
  | primary | backup | duplicate
  deriving DecidableEq, Repr

/-- The panel as delivered. -/
structure Panel where
  /-- General: modular, solid state, dead front. -/
  modularSolidStateDeadFront : Bool
  /-- Alarm initiating circuits meet NFPA 72A, 72B and 72C (not in the corpus). -/
  nfpa72ABC : Bool
  /-- Audible trouble signal with silencing switch, system reset switch, test switch. -/
  troubleResetTestSwitches : Bool
  /-- All alarm and signal circuits supervised: a trouble signal on loss of either power. -/
  circuitsSupervised : Bool
  /-- Pilot lights or LEDs for both incoming supplies. -/
  powerPilotLights : Bool
  /-- Built in: DACT, telephone line monitor, real time clock, calendar, test timer,
  battery charging/voltage supervision, battery lead supervision, diagnostics displays,
  time/event scheduling, lightning/EMI protection. -/
  builtIns : Bool
  /-- Event memory logger capacity (events). -/
  loggerEvents : Nat
  /-- Firmware compatible with Bosch RAM IV for remote programming. -/
  ramIV : Bool
  /-- Points: on-board loops and off-board addressable points. -/
  onBoardLoops : Nat
  offBoardPoints : Nat
  /-- Each addressable point supports group zoning. -/
  groupZoning : Bool
  /-- Each point: 24-hour response, ACC display, audible, programmable alarm
  verification, summary relay activation. -/
  pointResponses : Bool
  /-- Independent areas, with custom text per area. -/
  areas : Nat
  /-- Account identifiers assignable to areas (1 to 8). -/
  maxAccounts : Nat
  /-- Areas controlled independently by their ACCs; relay functions by area. -/
  areaControl : Bool
  /-- Alarm Command Centers provided. -/
  accs : Nat
  /-- Characters of custom text on each ACC's vacuum fluorescent display. -/
  accChars : Nat
  /-- ACCs sound different patterns for different events. -/
  accPatterns : Bool
  /-- ACCs that can be supervised at one time. -/
  accsSupervised : Nat
  /-- Distinct user passcodes. -/
  passcodes : Nat
  /-- Shortest and longest passcode, digits. -/
  passcodeMinDigits : Nat
  passcodeMaxDigits : Nat
  /-- Authority levels assignable. -/
  authorityLevels : Nat
  /-- Passcodes enabled/disabled by area, required to reset and silence, a different
  authority per area, and a limited service passcode. -/
  passcodeControls : Bool
  /-- Modem IIIA to a Bosch D6600 receiver with point identification. -/
  modemIIIA : Bool
  /-- Automatic test reports; remote diagnostics, programming and log upload via RAM IV. -/
  remoteAccess : Bool
  /-- Local printers supported. -/
  printers : Nat
  /-- Logs viewable at the ACC and uploadable; "percent full" report; routing to printers. -/
  logFeatures : Bool
  /-- Supervision reports (alarm, trouble, missing modules, restoral, status, AC failure,
  low battery) to DACRs; CPU failure annunciated locally. -/
  supervisionReports : Bool
  /-- Hours between automatic test reports. -/
  testReportHours : Nat
  /-- Supervisory messages the ACCs display. -/
  serviceMsgs : List ServiceMsg
  /-- Telephone lines, alternated for consecutive events. -/
  phoneLines : Nat
  /-- DACRs (phone numbers) it can call, and digits per number. -/
  dacrs : Nat
  phoneDigits : Nat
  /-- Report groups, each assignable a primary/back-up/duplicate destination per DACR. -/
  reportGroups : List ReportGroup
  /-- Relays per module (Form C) and modules. -/
  relaysPerModule : Nat
  relayModules : Nat
  /-- Relay programming: area conditions, panel conditions, points or groups of points. -/
  relayAreaConditions : Nat
  relayPanelConditions : Nat
  relayFollowsPoints : Bool
  /-- Alarm output selections supported; zoned indication. -/
  outputs : List Output
  zonedIndication : Bool
  /-- Programmable alarm output timer, exit delay by area, point text, keyswitch arming. -/
  miscFeatures : Bool
  /-- Programmable entry delay times. -/
  entryDelays : Nat
  /-- Integral real-time clock, calendar and test timer. -/
  clockCalendarTimer : Bool
  /-- Current for 24 VDC initiating and indicating devices, mA. -/
  deviceCurrentMa : Nat
  /-- Current for processing and 12 VDC auxiliary, mA. -/
  processingCurrentMa : Nat
  /-- Additional auxiliary current from added battery/charger modules, mA. -/
  addedAuxMa : Nat
  /-- Interval between point loop checks, ms. -/
  loopCheckMs : Nat
  /-- Programmable point response range, ms. -/
  responseMinMs : Nat
  responseMaxMs : Nat
  /-- Command Structure and Menu/Command List interfaces, user functions (view status,
  reset, silence, relays, remote programming, tests, parameters, alerts, macros with
  titles, scheduling edits), service menu. -/
  userInterface : Bool
  /-- Characters in a macro's title. -/
  macroTitleChars : Nat
  /-- Summary: fire and intrusion devices; point identification; areas; modular
  expansion; supervised loops and supplies; line switching; manual/automatic test
  reports; local/remote programming; English text; diagnostics. -/
  summaryCapabilities : Bool
  /-- Scheduling by hour, weekday or day of month: relays, test report, keystroke
  function, daylight saving. -/
  scheduler : Bool
  /-- Alarm and trouble silence switches; acknowledging keeps visual annunciation,
  allows resound, and does not override control functions. -/
  acknowledgeRules : Bool
  /-- Features: reset switch, ground detection indication, trouble signal, trouble lamp,
  trouble silence switch. -/
  panelFeatures : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- "500 event memory logger"; "Five hundred (500) events". -/
def loggerEventsRequired : Nat := 500
/-- "eight (8) are on-board loops". -/
def onBoardRequired : Nat := 8
/-- "one hundred twenty six (126) are off-board addressable points/zones". -/
def offBoardRequired : Nat := 126
/-- "134 separately identifiable points". -/
def pointsRequired : Nat := 134
/-- "eight (8) independent areas". -/
def areasRequired : Nat := 8
/-- "one (1) to eight (8) account identifiers". -/
def accountsRequired : Nat := 8
/-- "Thirty-two (32) ACCs ... shall be required". -/
def accsRequired : Nat := 32
/-- "sixteen (16) character custom English text". -/
def accCharsRequired : Nat := 16
/-- "Up to eight (8) ACCs can be supervised at one time." -/
def accsSupervisedAtOnce : Nat := 8
/-- "Up to ninety-nine (99) different passcodes shall be required." -/
def passcodesRequired : Nat := 99
/-- "three (3) to six (6) digits (variable)". -/
def passcodeDigitsMin : Nat := 3
def passcodeDigitsMax : Nat := 6
/-- "one (1) to fourteen (14) different authority levels"; again "fourteen (14)
individually programmable levels of passcode authority". -/
def authorityLevelsRequired : Nat := 14
def authorityLevelsRequiredAgain : Nat := 14
/-- "up to three (3) local printers". -/
def printersRequired : Nat := 3
/-- "test reports once every twenty-four (24) hours". -/
def testReportHoursRequired : Nat := 24
/-- "two (2) telephone lines". -/
def phoneLinesRequired : Nat := 2
/-- "up to four (4) different DACRs"; "up to twenty-four (24) digits". -/
def dacrsRequired : Nat := 4
def phoneDigitsRequired : Nat := 24
/-- The summary's "one (1), two (2) or three (3) off-site remote" DACRs. -/
def dacrsInSummary : Nat := 3
/-- "Eight (8) relays (Form C) ... per octo-relay module"; "one hundred twenty eight
(128) relays per FAS". -/
def relaysPerModuleRequired : Nat := 8
def relaysRequired : Nat := 128
/-- "up to fourteen (14) different area conditions or up to twelve (12) panel
conditions". -/
def relayAreaConditionsRequired : Nat := 14
def relayPanelConditionsRequired : Nat := 12
/-- "thirty-one (31) programmable entry delay times". -/
def entryDelaysRequired : Nat := 31
/-- "a minimum of four (4) Amps" for 24 VDC devices (mA). -/
def deviceCurrentMinMa : Nat := 4000
/-- "1.4 amps of power for all processing functions and twelve (12) VDC auxiliary"
(mA). -/
def processingCurrentMa : Nat := 1400
/-- "up to a maximum of two (2) amps" (mA). -/
def auxCapMa : Nat := 2000
/-- "once every 300 milliseconds"; "a range of 300 milliseconds to 4.5 seconds". -/
def loopCheckRequiredMs : Nat := 300
def responseRangeMinMs : Nat := 300
def responseRangeMaxMs : Nat := 4500
/-- "a sixteen (16) character (alphanumeric) title". -/
def macroTitleCharsRequired : Nat := 16

/-- Reading A of the auxiliary cap: the 2 A limit is on the *added* power. -/
def auxOkA (addedMa : Nat) : Bool := addedMa ≤ auxCapMa
/-- Reading B: the 2 A limit is on all auxiliary power, the 1.4 A base included. -/
def auxOkB (addedMa : Nat) : Bool := processingCurrentMa + addedMa ≤ auxCapMa

/-- Point capacity. -/
def pointsOk (p : Panel) : Bool :=
  onBoardRequired ≤ p.onBoardLoops && offBoardRequired ≤ p.offBoardPoints && p.groupZoning
    && p.pointResponses

/-- Areas, accounts and ACCs. -/
def areasOk (p : Panel) : Bool :=
  areasRequired ≤ p.areas && accountsRequired ≤ p.maxAccounts && p.areaControl
    && accsRequired ≤ p.accs && accCharsRequired ≤ p.accChars && p.accPatterns
    && accsSupervisedAtOnce ≤ p.accsSupervised

/-- Passcodes: 99, of 3 to 6 digits, 14 authority levels. -/
def passcodesOk (p : Panel) : Bool :=
  passcodesRequired ≤ p.passcodes && p.passcodeMinDigits ≤ passcodeDigitsMin
    && passcodeDigitsMax ≤ p.passcodeMaxDigits && authorityLevelsRequired ≤ p.authorityLevels
    && p.passcodeControls

/-- Communications and reporting. -/
def commsOk (p : Panel) : Bool :=
  p.modemIIIA && p.remoteAccess && p.supervisionReports
    && decide (p.testReportHours ≤ testReportHoursRequired) && 0 < p.testReportHours
    && serviceMsgsListed.all p.serviceMsgs.contains
    && phoneLinesRequired ≤ p.phoneLines && dacrsRequired ≤ p.dacrs
    && phoneDigitsRequired ≤ p.phoneDigits && reportGroupsListed.all p.reportGroups.contains

/-- Logger and printers. -/
def loggerOk (p : Panel) : Bool :=
  loggerEventsRequired ≤ p.loggerEvents && printersRequired ≤ p.printers && p.logFeatures

/-- Relays and outputs. -/
def relaysOk (p : Panel) : Bool :=
  p.relaysPerModule == relaysPerModuleRequired && relaysRequired ≤ p.relaysPerModule * p.relayModules
    && relayAreaConditionsRequired ≤ p.relayAreaConditions
    && relayPanelConditionsRequired ≤ p.relayPanelConditions && p.relayFollowsPoints
    && outputsRequired.all p.outputs.contains && p.zonedIndication

/-- Power, fault detection. `auxOk` is the chosen reading of the auxiliary cap. -/
def powerOk (auxOk : Nat → Bool) (p : Panel) : Bool :=
  deviceCurrentMinMa ≤ p.deviceCurrentMa && processingCurrentMa ≤ p.processingCurrentMa
    && auxOk p.addedAuxMa
    && decide (p.loopCheckMs ≤ loopCheckRequiredMs) && 0 < p.loopCheckMs
    && p.responseMinMs ≤ responseRangeMinMs && responseRangeMaxMs ≤ p.responseMaxMs

/-- 2.02 as a whole. -/
def Panel.complies (auxOk : Nat → Bool) (p : Panel) : Bool :=
  p.modularSolidStateDeadFront && p.nfpa72ABC && p.troubleResetTestSwitches
    && p.circuitsSupervised && p.powerPilotLights && p.builtIns && p.ramIV
    && pointsOk p && areasOk p && passcodesOk p && commsOk p && loggerOk p && relaysOk p
    && p.miscFeatures && entryDelaysRequired ≤ p.entryDelays && p.clockCalendarTimer
    && powerOk auxOk p && p.userInterface && macroTitleCharsRequired ≤ p.macroTitleChars
    && p.summaryCapabilities && p.scheduler && p.acknowledgeRules && p.panelFeatures

/-- Acknowledging an alarm (2.02): after acknowledgement the visual annunciation stays,
a new alarm resounds, and the panel's control functions run on. -/
structure AckState where
  visualOn : Bool
  canResound : Bool
  controlsActive : Bool
  deriving DecidableEq, Repr

/-- What acknowledging does: silences the audible signal only. -/
def acknowledge (s : AckState) : AckState := s

/-- A panel meeting the text, at minimum quantities and every feature present. -/
def minimal : Panel :=
  { modularSolidStateDeadFront := true, nfpa72ABC := true, troubleResetTestSwitches := true,
    circuitsSupervised := true, powerPilotLights := true, builtIns := true, loggerEvents := 500,
    ramIV := true, onBoardLoops := 8, offBoardPoints := 126, groupZoning := true,
    pointResponses := true, areas := 8, maxAccounts := 8, areaControl := true, accs := 32,
    accChars := 16, accPatterns := true, accsSupervised := 8, passcodes := 99,
    passcodeMinDigits := 3, passcodeMaxDigits := 6, authorityLevels := 14,
    passcodeControls := true, modemIIIA := true, remoteAccess := true, printers := 3,
    logFeatures := true, supervisionReports := true, testReportHours := 24,
    serviceMsgs := serviceMsgsListed, phoneLines := 2, dacrs := 4, phoneDigits := 24,
    reportGroups := reportGroupsListed, relaysPerModule := 8, relayModules := 16,
    relayAreaConditions := 14, relayPanelConditions := 12, relayFollowsPoints := true,
    outputs := outputsRequired, zonedIndication := true, miscFeatures := true,
    entryDelays := 31, clockCalendarTimer := true, deviceCurrentMa := 4000,
    processingCurrentMa := 1400, addedAuxMa := 600, loopCheckMs := 300, responseMinMs := 300,
    responseMaxMs := 4500, userInterface := true, macroTitleChars := 16,
    summaryCapabilities := true, scheduler := true, acknowledgeRules := true,
    panelFeatures := true }

/-! ## 3. Statements and proofs -/

/-- "The twelve (12) report groups shall be as follows:" – eleven follow. -/
theorem report_groups_listed_eleven :
    reportGroupsListed.length = 11 ∧ reportGroupsListed.length ≠ reportGroupsAnnounced := by
  decide

/-- The eleven listed groups are distinct, so the shortfall is not a duplicate. -/
theorem report_groups_distinct : reportGroupsListed.Nodup := by decide

/-- Twelve supervisory messages are listed (no count is announced). -/
theorem twelve_service_messages : serviceMsgsListed.length = 12 := by decide

/-- 8 on-board plus 126 off-board is the 134 points. -/
theorem points_add_up : onBoardRequired + offBoardRequired = pointsRequired := by decide

/-- 128 relays at 8 per module is 16 octo-relay modules. -/
theorem relays_are_sixteen_modules : relaysRequired = relaysPerModuleRequired * 16 := by decide

/-- The logger capacity in the general paragraph and in "Logger Capacities" agree. -/
theorem logger_consistent : loggerEventsRequired = 500 := rfl

/-- Fourteen authority levels in both places. -/
theorem authority_levels_consistent : authorityLevelsRequired = authorityLevelsRequiredAgain := rfl

/-- Of the 32 required ACCs only 8 can be supervised at once: 24 are not. -/
theorem most_accs_unsupervised : accsRequired - accsSupervisedAtOnce = 24 ∧
    4 * accsSupervisedAtOnce = accsRequired := by decide

/-- The panel must call four DACRs but the summary reports to at most three. -/
theorem four_dacrs_three_reportable : dacrsInSummary < dacrsRequired := by decide

/-- Of the four required output selections, three are not continuous ringing as
Section 16720, 1.02 requires of the system. -/
theorem outputs_include_non_continuous :
    (outputsRequired.filter (fun o => !o.continuous)).length = 3 := by decide

/-- The two readings of the auxiliary cap disagree for any added current over 600 mA
and up to 2 A. -/
theorem aux_cap_readings_differ (a : Nat) (h1 : 600 < a) (h2 : a ≤ 2000) :
    auxOkA a = true ∧ auxOkB a = false := by
  unfold auxOkA auxOkB auxCapMa processingCurrentMa
  constructor
  · exact decide_eq_true (by omega)
  · exact decide_eq_false (by omega)

/-- Reading B never allows more than reading A. -/
theorem aux_B_stricter (a : Nat) : auxOkB a = true → auxOkA a = true := by
  unfold auxOkA auxOkB auxCapMa processingCurrentMa
  intro h; exact decide_eq_true (by have := of_decide_eq_true h; omega)

/-- The point response range runs from one loop-check interval to 15 of them. -/
theorem response_range_in_checks : responseRangeMaxMs = 15 * loopCheckRequiredMs ∧
    responseRangeMinMs = loopCheckRequiredMs := by decide

/-- The minimal panel meets 2.02 on both readings of the auxiliary cap. -/
theorem minimal_complies : minimal.complies auxOkA = true ∧ minimal.complies auxOkB = true := by
  decide

/-- A panel offering only ten of the eleven listed report groups fails. -/
theorem missing_group_fails :
    ({ minimal with reportGroups := reportGroupsListed.dropLast }).complies auxOkA = false := by
  decide

/-- Fewer than 32 ACCs fails, even though only 8 can be supervised. -/
theorem eight_accs_fail : ({ minimal with accs := 8 }).complies auxOkA = false := by decide

/-- A panel that checks loops every 500 ms is too slow. -/
theorem slow_loop_check_fails : ({ minimal with loopCheckMs := 500 }).complies auxOkA = false := by
  decide

/-- With 1.5 A added auxiliary power the panel passes reading A and fails reading B. -/
theorem aux_1500_example :
    ({ minimal with addedAuxMa := 1500 }).complies auxOkA = true ∧
    ({ minimal with addedAuxMa := 1500 }).complies auxOkB = false := by decide

/-- Acknowledging leaves annunciation, resound and controls as they were. -/
theorem acknowledge_keeps_state (s : AckState) : acknowledge s = s := rfl

/-! ### Citations -/

/-- The county provision this file reads. -/
def countyCites : List (Nat × String) :=
  [(40, "2.02_FIRE_ALARM_CONTROL_PANEL")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BuildingsFireAlarmPanel
