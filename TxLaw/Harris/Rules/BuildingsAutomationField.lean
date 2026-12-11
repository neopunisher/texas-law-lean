import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 40, Section 17903: BAS field hardware and sequences of operation

The last two parts of the FPM building automation system (BAS) specification
(Order of 2016, § 17903):

* **3.05 Field Hardware/Instrumentation** – accuracy and range figures for
  temperature, humidity and pressure sensors; pressure, static and flow
  switches; flow meter; watt-hour transducers; relays; photocell; dampers and
  their operators; automatic valves.
* **Part 6 Sequences of Operation** – chilled water plant (lead/lag chillers,
  pump proving, staging by temperature and by load, supply reset, freeze
  protection), air handlers, fan-powered terminal boxes, smoke and kitchen
  hood interlocks, and the input/output point summary.

Written from `data/derived/harris/text.jsonl` in the three passes of
`TxLaw.Rules.Theft`. Part 6 marks almost every figure "(adjustable)"; those
figures are fields of `Setpoints` with the text's value as default, and the
theorems that matter hold for every value or say which values they need.
Units: tenths or hundredths of a degree F, tenths of a percent, seconds or
minutes as stated, inches of water column in tenths, PSI, gauge numbers.

Findings stated as theorems rather than settled silently:
* 3.05 Dampers: leakage at shutoff "shall not be less than 1%" – literally a
  *minimum* leakage, so a tighter damper fails (`damper_leakage_literal_minimum`).
* 3.05 Automatic valves: "1.2\" and smaller: Screwed" and "2-1/2\" and larger:
  Flanged" leave valves between 1.2" and 2-1/2" with no construction rule
  (`valve_construction_gap`); "1.2\"" probably means 2".
* Part 6: the supply temperature reset runs from 42° F to 49° F, but the lag
  chiller is called whenever supply is above 46° F for 15 minutes; a reset
  above 46° F calls the lag chiller every time with the defaults
  (`reset_band_calls_lag_chiller`).
* Part 6: two different lag-chiller triggers (temperature after 15 minutes,
  load above 95% after 10 minutes) and two different cancellations (return
  water at 49° F, load at 80% for 5 minutes) with no rule for when they
  disagree (`lag_triggers_disagree`).
* Part 6 vs Section 15050: during occupancy "outside air dampers ... will be
  100% open", while 15050 asks for "Outside air controlled with CO2 sensors
  and modulating dampers" (`oa_dampers_fixed_open`).
* Part 6: the terminal units use "electric heat strips", but the point
  summary lists a "Hot Water Valve" for terminal units
  (`terminal_hot_water_point_unused`).
* 3.05 static pressure sensor text repeats "a lightweight pressures. In the
  capacitance cell" (data note, not a rule).

Not modelled: the physical construction prose beyond its numbers (capacitance
principle, diaphragm linkage), and "Provide and install all relays ...
necessary" (a catch-all). This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BuildingsAutomationField

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Temperature sensor applications of 3.05. -/
inductive TempApp where
  | mixedAir | outsideAir | room | chilledWater | condenserWater | hotWater | other
  deriving DecidableEq, Repr

/-- A temperature sensor. Accuracy in hundredths of a degree F; range in
whole degrees F (outside air low end may be negative). -/
structure TempSensor where
  app : TempApp
  accuracyHundredthsF : Nat
  averaging : Bool := false
  rangeLowF : Int := 0
  rangeHighF : Int := 0
  deriving Repr

/-- A pressure or flow device of 3.05. Percentages in tenths of a percent. -/
structure PressureSensor where
  output4to20mA : Bool
  fieldCheckable : Bool
  /-- Withstands this percentage of rated pressure without damage. -/
  withstandPct : Nat
  accuracyTenthsPctFS : Nat
  /-- Leeds & Northrup, Setra, Robertshaw, Dwyer, Rosemont or approved equal. -/
  listedMaker : Bool
  deriving Repr

/-- Water differential pressure switch, 3.05. -/
structure PressureSwitch where
  repeatTenthsPct : Nat
  withstandPct : Nat
  diaphragmOrBourdon : Bool
  adjustable : Bool
  /-- Form C, snap-acting, self-wiping, platinum/silver alloy or gold plating. -/
  formCContact : Bool
  /-- Honeywell, Johnson Controls, MCC Powers, Dwyer or approved equal. -/
  listedMaker : Bool
  deriving Repr

/-- Control relay, 3.05 Output Devices. -/
structure ControlRelay where
  /-- Contact rating as a percentage of the load. -/
  ratingPctOfLoad : Nat
  formCSelfWiping : Bool
  dustProof : Bool
  silverCadmium : Bool
  lifeOperations : Nat
  coilSuppression : Bool
  deriving Repr

/-- Solid state relay, 3.05. -/
structure SSR where
  isolationOhms : Nat
  breakdownVrms : Nat
  lifeOperations : Nat
  ambientLowF : Int
  ambientHighF : Int
  inputImpedanceOhms : Nat
  switchTimeMs : Nat
  integralSuppression : Bool
  deriving Repr

/-- Control damper, 3.05. -/
structure Damper where
  /-- Leakage at shutoff, tenths of a percent of flow at 2000 fpm and 4" w.c. -/
  leakageTenthsPct : Nat
  modulating : Bool
  linearIfModulating : Bool
  frameGauge : Nat
  /-- Widest blade, inches. -/
  maxBladeIn : Nat
  /-- Number of blades and whether multi-blade is opposed action. -/
  blades : Nat
  opposedAction : Bool
  /-- Opening width, inches. -/
  openingIn : Nat
  bladeGauge : Nat
  replaceableEdgeSeal : Bool
  stainlessSideSeal : Bool
  corrosionResistantHardware : Bool
  acetalOrOiliteBearings : Bool
  /-- Low-voltage electric actuator (Belimo or equal), 0-10 VDC if modulating. -/
  lowVoltageActuator : Bool
  accepts0to10VDC : Bool
  deriving Repr

/-- Valve end construction. -/
inductive ValveEnd where
  | screwed | flanged
  deriving DecidableEq, Repr

/-- Modulating valve body type. -/
inductive ValveBody where
  | globe | ball | butterfly | threeWayLinear
  deriving DecidableEq, Repr

/-- An automatic valve. Size in eighths of an inch; pressures in PSI. -/
structure Valve where
  sizeEighths : Nat
  endKind : ValveEnd
  body : ValveBody
  modulatingStraightThrough : Bool
  ratingPsig : Nat
  maxPressureDropPsi : Nat
  inCentralPlant : Bool
  engineerApproved : Bool
  deriving Repr

/-! ## 2. The text, clause by clause -/

/-! ### 3.05 Input devices -/

/-- 3.05 Temperature sensors: per application, the required accuracy in
hundredths of a degree ("+1° F" mixed and outside air, "+0.25° F" room and
chilled/condenser water, "+0.75° F" hot water). The general "within 1% of the
temperature range" applies to other uses and is a parameter there. -/
def tempAccuracyHundredths (otherLimit : Nat) : TempApp → Nat
  | .mixedAir | .outsideAir => 100
  | .room | .chilledWater | .condenserWater => 25
  | .hotWater => 75
  | .other => otherLimit

/-- 3.05 temperature sensor clauses: accuracy; mixed air is averaging; outside
air ranges at least -52° F to 152° F; room accuracy over 45°–96° F. -/
def TempSensor.complies (otherLimit : Nat) (s : TempSensor) : Bool :=
  s.accuracyHundredthsF ≤ tempAccuracyHundredths otherLimit s.app
    && (s.app != .mixedAir || s.averaging)
    && (s.app != .outsideAir || (s.rangeLowF ≤ -52 && s.rangeHighF ≥ 152))
    && (s.app != .room || (s.rangeLowF ≤ 45 && s.rangeHighF ≥ 96))

/-- 3.05 Humidity: ±5% over 20%–95% RH. Arguments: accuracy (percent), range. -/
def humidityOk (accPct lowRH highRH : Nat) : Bool := accPct ≤ 5 && lowRH ≤ 20 && highRH ≥ 95

/-- 3.05 differential pressure and pressure sensors: 4-20 mA, field checking,
withstand 150%, accuracy within ±2% of full scale, listed maker. -/
def PressureSensor.complies (s : PressureSensor) : Bool :=
  s.output4to20mA && s.fieldCheckable && s.withstandPct ≥ 150 && s.accuracyTenthsPctFS ≤ 20
    && s.listedMaker

/-- 3.05 water differential pressure switches: ±2% repetitive, 150%
withstand, diaphragm or bourdon tube, adjustable, Form C, listed maker. -/
def PressureSwitch.complies (s : PressureSwitch) : Bool :=
  s.repeatTenthsPct ≤ 20 && s.withstandPct ≥ 150 && s.diaphragmOrBourdon && s.adjustable
    && s.formCContact && s.listedMaker

/-- 3.05 high static limit switch: 3-1/2" diaphragm (in eighths: 28), SPDT snap
switch, direct linkage, 1.4–5.5" w.c. range (tenths: 14–55), manual reset;
Dwyer 1900-5-MR or equal. Arguments: diaphragm eighths, range low/high
tenths, manual reset. -/
def highStaticOk (diaphragmEighths lowTenths highTenths : Nat) (manualReset : Bool) : Bool :=
  diaphragmEighths == 28 && lowTenths ≤ 14 && highTenths ≥ 55 && manualReset

/-- 3.05 static pressure sensor: 4-20 mA, ±1% of range, 5.0" range,
32°–125° F, 20%–90% RH; Modus T-30 or equal. -/
def staticSensorOk (mA420 : Bool) (accTenthsPct rangeTenthsIn lowF highF lowRH highRH : Nat) : Bool :=
  mA420 && accTenthsPct ≤ 10 && rangeTenthsIn == 50 && lowF ≤ 32 && highF ≥ 125
    && lowRH ≤ 20 && highRH ≥ 90

/-- 3.05 flow switches: ±1% repetitive, adjustable, Form C snap-acting. -/
def flowSwitchOk (repeatTenthsPct : Nat) (adjustable formC : Bool) : Bool :=
  repeatTenthsPct ≤ 10 && adjustable && formC

/-- 3.05 flow meter: brass hot-tap insertion sensor with isolation valve,
analog 4-20 mA transmitter; Data Industrial 225B or equal. -/
def flowMeterOk (brassHotTap isolationValve mA420 : Bool) : Bool :=
  brassHotTap && isolationValve && mA420

/-- 3.05 watt-hour transducers: ±0.25% (hundredths: 25) full lag to full lead,
ranges selectable without changing CTs or PTs, dry contact pulse output. -/
def wattHourOk (accHundredthsPct : Nat) (selectableRanges dryPulse : Bool) : Bool :=
  accHundredthsPct ≤ 25 && selectableRanges && dryPulse

/-- 3.05 voltage-to-digital alarm relays and current sensing relays: Form C
self-wiping snap-acting contacts not impeding the monitored contacts; the
current relay setpoint is field adjustable. -/
def monitorRelayOk (currentSensing formC notImpeding adjustableSetpoint : Bool) : Bool :=
  formC && (currentSensing || notImpeding) && (!currentSensing || adjustableSetpoint)

/-- 3.05 photocell: 4-20 mA, waterproof, 4 mA above 100 fc and 20 mA below
0.1 fc. Output current (mA) for an illuminance in tenths of a foot-candle;
between the two calibration points the text gives no curve, so a value is a
parameter. -/
def photocellMA (between : Nat) (tenthsFc : Nat) : Nat :=
  if tenthsFc > 1000 then 4 else if tenthsFc < 1 then 20 else between

/-! ### 3.05 Output devices -/

/-- 3.05 control relays: 150% rating, Form C self-wiping, dust proof, silver
cadmium, one million operations, coil suppression. -/
def ControlRelay.complies (r : ControlRelay) : Bool :=
  r.ratingPctOfLoad ≥ 150 && r.formCSelfWiping && r.dustProof && r.silverCadmium
    && r.lifeOperations ≥ 1000000 && r.coilSuppression

/-- 3.05 SSRs: isolation above 10 billion ohms, breakdown 15 V rms or more,
10 million operations, 20°–140° F ambient, input impedance above 500 ohms,
10 ms or less, integral suppression. -/
def SSR.complies (r : SSR) : Bool :=
  r.isolationOhms > 10000000000 && r.breakdownVrms ≥ 15 && r.lifeOperations ≥ 10000000
    && r.ambientLowF ≤ 20 && r.ambientHighF ≥ 140 && r.inputImpedanceOhms > 500
    && r.switchTimeMs ≤ 10 && r.integralSuppression

/-- 3.05 dampers, as written: leakage "shall not be less than 1%"; linear if
modulating; 13 gauge frame minimum (a *smaller* gauge number is thicker);
blades at most 8" wide; multi-blade opposed action above 8"; blades 16 gauge
or heavier; seals, hardware, bearings; electric low-voltage actuator taking
0-10 VDC when modulating. -/
def Damper.complies (d : Damper) : Bool :=
  d.leakageTenthsPct ≥ 10 && (!d.modulating || d.linearIfModulating) && d.frameGauge ≤ 13
    && d.maxBladeIn ≤ 8 && (d.openingIn ≤ 8 || (d.blades ≥ 2 && d.opposedAction))
    && d.bladeGauge ≤ 16 && d.replaceableEdgeSeal && d.stainlessSideSeal
    && d.corrosionResistantHardware && d.acetalOrOiliteBearings && d.lowVoltageActuator
    && (!d.modulating || d.accepts0to10VDC)

/-- The other reading of the leakage clause: "not more than 1%". -/
def Damper.leakageOkIntended (d : Damper) : Bool := d.leakageTenthsPct ≤ 10

/-! ### 3.05 Automatic valves -/

/-- 3.05: required end construction by size, in eighths of an inch.
"1.2\" and smaller" (≤ 9.6 eighths, i.e. ≤ 9) screwed; "2-1/2\" and larger"
(≥ 20) flanged; in between, nothing. -/
def requiredEnd (sizeEighths : Nat) : Option ValveEnd :=
  if sizeEighths ≤ 9 then some .screwed
  else if sizeEighths ≥ 20 then some .flanged
  else none

/-- 3.05 valves: rating 125 psig or 1.25 × the maximum system pressure
(whichever is meant; both are given, read here as at least the larger);
construction by size; modulating straight-through valves are globe ("Ball
valves are not acceptable"); maximum pressure drop 5 psi; butterfly only in
the central plant, 4" and larger, pre-approved. -/
def Valve.complies (maxSystemPsig : Nat) (v : Valve) : Bool :=
  v.ratingPsig ≥ 125 && v.ratingPsig * 4 ≥ maxSystemPsig * 5
    && (match requiredEnd v.sizeEighths with | some e => v.endKind == e | none => true)
    && (!v.modulatingStraightThrough || v.body == .globe)
    && v.maxPressureDropPsi ≤ 5
    && (v.body != .butterfly || (v.inCentralPlant && v.sizeEighths ≥ 32 && v.engineerApproved))

/-! ### Part 6 Sequences of operation -/

/-- The "(adjustable)" figures of Part 6, with the text's values. Temperatures
in whole degrees F; times in seconds or minutes as named; loads in percent of
the lead chiller's capacity. -/
structure Setpoints where
  pumpProveSec : Nat := 20
  debounceSec : Nat := 20
  pumpProvenBeforeChillerMin : Nat := 1
  chillerStartFailMin : Nat := 2
  lagTempDelayMin : Nat := 15
  lagSupplyAboveF : Nat := 46
  lagCancelReturnF : Nat := 49
  lagRunOnMin : Nat := 10
  lagPumpRunOnMin : Nat := 5
  lagLoadDelayMin : Nat := 10
  lagLoadAbovePct : Nat := 95
  lagLoadCancelPct : Nat := 80
  lagLoadCancelMin : Nat := 5
  antiShortCycleMin : Nat := 10
  resetLowF : Nat := 42
  resetHighF : Nat := 49
  freezeOAF : Nat := 40
  dischargeAirF : Nat := 55
  /-- Duct static, tenths of an inch w.c. (1.5"). -/
  staticTenthsIn : Nat := 15
  deriving Repr

/-- Chilled water plant state relevant to staging. -/
structure Plant where
  leadRunningMin : Nat
  supplyF : Nat
  returnF : Nat
  loadPct : Nat
  /-- Minutes the load has stayed at or below the cancel level. -/
  lowLoadMin : Nat
  deriving Repr

/-- Part 6: the lead pump alarms if its differential pressure switch is not
made within the proving time. -/
def pumpAlarm (s : Setpoints) (secondsWithoutProof : Nat) : Bool :=
  secondsWithoutProof > s.pumpProveSec

/-- Part 6: the chiller may be enabled once pump status has been proven for
the set time and flow is proven by the flow switch. -/
def chillerEnable (s : Setpoints) (provenMin : Nat) (flowProven : Bool) : Bool :=
  provenMin ≥ s.pumpProvenBeforeChillerMin && flowProven

/-- Part 6: if the lead chiller fails to start within the set time, its pump
is shut off, the Central Site alarmed, and the lag chiller and pump started. -/
def failoverToLag (s : Setpoints) (minutesWithoutStart : Nat) : Bool :=
  minutesWithoutStart > s.chillerStartFailMin

/-- Part 6, temperature staging: after 15 minutes, supply above 46° F calls
the lag chiller. -/
def lagCallByTemp (s : Setpoints) (p : Plant) : Bool :=
  p.leadRunningMin ≥ s.lagTempDelayMin && p.supplyF > s.lagSupplyAboveF

/-- Part 6, temperature cancellation: return water reaching 49° F. -/
def lagCancelByTemp (s : Setpoints) (p : Plant) : Bool := p.returnF ≤ s.lagCancelReturnF

/-- Part 6, load staging: after 10 minutes, load above 95% calls the lag
chiller. -/
def lagCallByLoad (s : Setpoints) (p : Plant) : Bool :=
  p.leadRunningMin ≥ s.lagLoadDelayMin && p.loadPct > s.lagLoadAbovePct

/-- Part 6, load cancellation: load at or below 80% for 5 minutes. -/
def lagCancelByLoad (s : Setpoints) (p : Plant) : Bool :=
  p.loadPct ≤ s.lagLoadCancelPct && p.lowLoadMin ≥ s.lagLoadCancelMin

/-- Part 6: the supply temperature reset stays within 42°–49° F. -/
def resetInBand (s : Setpoints) (supplySetF : Nat) : Bool :=
  s.resetLowF ≤ supplySetF && supplySetF ≤ s.resetHighF

/-- Part 6: with the plant inactive, outside air below 40° F starts the lead
chilled water pumps for freeze protection. -/
def freezePumps (s : Setpoints) (plantActive : Bool) (oaF : Int) : Bool :=
  !plantActive && oaF < s.freezeOAF

/-- Air handler kinds for the cooling valve control target. -/
inductive AhuKind where
  | vav | singleZone
  deriving DecidableEq, Repr

/-- Part 6: VAV air handlers hold 55° F discharge air; single zone hold the
space setpoint. `none` = space temperature setpoint. -/
def coolingTarget (s : Setpoints) : AhuKind → Option Nat
  | .vav => some s.dischargeAirF
  | .singleZone => none

/-- Air handler mode for outside air and exhaust. -/
structure AhuState where
  energized : Bool
  occupied : Bool
  mixedAirBelowSetpoint : Bool
  deriving Repr

/-- Part 6: outside air damper position, percent open. Occupied and
energized: 100%; de-energized: closed; low mixed air temperature: closed
(freeze protection). -/
def oaDamperPct (a : AhuState) : Nat :=
  if a.mixedAirBelowSetpoint then 0
  else if a.energized && a.occupied then 100
  else 0

/-- Part 6: the chilled water coil valve is full open for freeze protection;
closed when de-energized; otherwise modulated (`none`). -/
def chwValve (a : AhuState) : Option Nat :=
  if a.mixedAirBelowSetpoint then some 100
  else if !a.energized then some 0
  else none

/-- Part 6: smoke detected de-energizes the AHU fan (hardwired, Division 16). -/
def ahuFanRuns (requested smoke : Bool) : Bool := requested && !smoke

/-- Part 6: Exhaust Fan 3 is enabled if either kitchen hood is on. -/
def ef3Enabled (hood1 hood2 : Bool) : Bool := hood1 || hood2

/-- Part 6 terminal boxes: damper position (percent of full open, with the
minimum CFM position as a parameter) and whether heat strips are on. -/
inductive Demand where
  | cooling | heating | satisfied
  deriving DecidableEq, Repr

/-- Fan-powered CV terminal unit. -/
def terminalDamper (minPct : Nat) (occupied : Bool) (d : Demand) (loopOut : Nat) : Nat :=
  if !occupied then 0
  else match d with
    | .cooling => max minPct (min 100 loopOut)
    | _ => minPct

/-- Heat strips on only when occupied and heating is required. -/
def heatStrips (occupied : Bool) (d : Demand) : Bool := occupied && d == .heating

/-- The point summary's terminal unit points. -/
def terminalPoints : List String :=
  ["Fan Start/Stop", "ECM Speed", "Damper", "Hot Water Valve", "CFM Flow", "Zone Temp",
   "Discharge Air Temp"]

/-- The terminal sequence's heating means. -/
def terminalHeatingMeans : String := "electric heat strips"

/-! ## 3. Statements and proofs -/

/-- 3.05: an outside air sensor reaching only -40° F fails. -/
example : TempSensor.complies 0
    { app := .outsideAir, accuracyHundredthsF := 50, rangeLowF := -40, rangeHighF := 160 } = false := by
  decide

/-- 3.05: room sensors are four times tighter than outside air sensors. -/
theorem room_four_times_tighter (o : Nat) :
    tempAccuracyHundredths o .room * 4 = tempAccuracyHundredths o .outsideAir := rfl

/-- 3.05: a pressure sensor rated only 125% fails. -/
theorem withstand_150 (s : PressureSensor) (h : s.withstandPct < 150) : s.complies = false := by
  have : decide (s.withstandPct ≥ 150) = false := decide_eq_false (by omega)
  simp [PressureSensor.complies, this]

/-- Finding: read literally, a tight damper leaking 0.5% fails the 3.05
leakage clause while the intended reading accepts it. -/
theorem damper_leakage_literal_minimum (d : Damper) (h : d.leakageTenthsPct = 5) :
    d.complies = false ∧ d.leakageOkIntended = true := by
  simp [Damper.complies, Damper.leakageOkIntended, h]

/-- 3.05: a 12" opening needs a multi-blade opposed-action damper. -/
theorem wide_opening_multi_blade (d : Damper) (hw : d.openingIn = 12) (h : d.complies = true) :
    d.blades ≥ 2 ∧ d.opposedAction = true := by
  simp only [Damper.complies, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
  have := h.1.1.1.1.1.1.1.2
  rcases this with h1 | h1
  · omega
  · exact h1

/-- Finding: valves of 1-1/2" and 2" (12 and 16 eighths) have no construction
rule. -/
theorem valve_construction_gap : requiredEnd 12 = none ∧ requiredEnd 16 = none := by decide

/-- 3.05: a modulating straight-through ball valve fails whatever else. -/
theorem no_ball_valves (p : Nat) (v : Valve) (hm : v.modulatingStraightThrough = true)
    (hb : v.body = .ball) : v.complies p = false := by
  simp [Valve.complies, hm, hb]

/-- 3.05: a valve on a 120 psig system needs a 150 psig rating (1.25 × 120),
above the flat 125. -/
def valve4in125 : Valve :=
  { sizeEighths := 32, endKind := ValveEnd.flanged, body := ValveBody.globe,
    modulatingStraightThrough := true, ratingPsig := 125, maxPressureDropPsi := 5,
    inCentralPlant := false, engineerApproved := false }

example : valve4in125.complies 120 = false ∧ valve4in125.complies 100 = true := by decide

/-- 3.05 SSR: an SSR switching in 12 ms fails. -/
theorem ssr_slow_fails (r : SSR) (h : r.switchTimeMs = 12) : r.complies = false := by
  simp [SSR.complies, h]

/-- 3.05: the photocell is inverse: bright gives 4 mA, dark 20 mA. -/
theorem photocell_inverse (b : Nat) : photocellMA b 2000 = 4 ∧ photocellMA b 0 = 20 := by
  simp [photocellMA]

/-- Finding: with the default setpoints, any supply reset above 46° F (inside
the 42°–49° F band) calls the lag chiller once the lead has run 15 minutes. -/
theorem reset_band_calls_lag_chiller (p : Plant) (h15 : p.leadRunningMin ≥ 15)
    (hs : p.supplyF = 47 ∨ p.supplyF = 48 ∨ p.supplyF = 49) :
    resetInBand {} p.supplyF = true ∧ lagCallByTemp {} p = true := by
  simp only [resetInBand, lagCallByTemp, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- The band and the lag threshold overlap for every setpoint choice in which
the lag threshold is below the reset's upper bound. -/
theorem reset_overlap (s : Setpoints) (h : s.lagSupplyAboveF < s.resetHighF)
    (hl : s.resetLowF ≤ s.resetHighF) (p : Plant) (hp : p.supplyF = s.resetHighF)
    (ht : p.leadRunningMin ≥ s.lagTempDelayMin) :
    resetInBand s p.supplyF = true ∧ lagCallByTemp s p = true := by
  simp only [resetInBand, lagCallByTemp, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Finding: the two staging rules can disagree. At 20 minutes with supply
45° F and load 97%, the load rule calls the lag chiller and the temperature
rule does not. -/
theorem lag_triggers_disagree :
    let p : Plant := { leadRunningMin := 20, supplyF := 45, returnF := 50, loadPct := 97, lowLoadMin := 0 }
    lagCallByLoad {} p = true ∧ lagCallByTemp {} p = false := by decide

/-- And the cancellations: return at 49° F cancels by temperature while 90%
load does not cancel by load. -/
example :
    let p : Plant := { leadRunningMin := 30, supplyF := 44, returnF := 49, loadPct := 90, lowLoadMin := 10 }
    lagCancelByTemp {} p = true ∧ lagCancelByLoad {} p = false := by decide

/-- Part 6: the pump alarm fires at 21 seconds with the default 20. -/
example : pumpAlarm {} 21 = true ∧ pumpAlarm {} 20 = false := by decide

/-- Part 6: no chiller without proven flow, however long the pump has run. -/
theorem no_flow_no_chiller (s : Setpoints) (m : Nat) : chillerEnable s m false = false := by
  simp [chillerEnable]

/-- Part 6: freeze pumps run only with the plant inactive. -/
theorem freeze_pumps_only_inactive (s : Setpoints) (t : Int) : freezePumps s true t = false := by
  simp [freezePumps]

/-- Finding (Part 6 vs Section 15050): an energized, occupied air handler
without a freeze condition has its outside air damper fixed at 100%, not
modulated on CO2. -/
theorem oa_dampers_fixed_open (a : AhuState) (he : a.energized = true) (ho : a.occupied = true)
    (hm : a.mixedAirBelowSetpoint = false) : oaDamperPct a = 100 := by
  simp [oaDamperPct, he, ho, hm]

/-- Part 6: freeze protection opens the coil valve fully and closes the OA
damper even when occupied. -/
theorem freeze_protection (a : AhuState) (hm : a.mixedAirBelowSetpoint = true) :
    oaDamperPct a = 0 ∧ chwValve a = some 100 := by
  simp [oaDamperPct, chwValve, hm]

/-- Part 6: smoke stops the fan. -/
theorem smoke_stops_fan (r : Bool) : ahuFanRuns r true = false := by simp [ahuFanRuns]

/-- Part 6: unoccupied terminal units are closed with heat off. -/
theorem terminal_unoccupied (m l : Nat) (d : Demand) :
    terminalDamper m false d l = 0 ∧ heatStrips false d = false := by
  simp [terminalDamper, heatStrips]

/-- Part 6: in heating the damper stays at its minimum. -/
theorem heating_at_minimum (m l : Nat) : terminalDamper m true .heating l = m := by
  simp [terminalDamper]

/-- Finding: the point summary lists a terminal "Hot Water Valve" though the
terminal sequence heats with electric strips. -/
theorem terminal_hot_water_point_unused :
    terminalPoints.contains "Hot Water Valve" = true ∧ terminalHeatingMeans = "electric heat strips" := by
  decide

/-- Part 6: VAV units target 55° F discharge air. -/
example : coolingTarget {} .vav = some 55 ∧ coolingTarget {} .singleZone = none := by decide

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(40, "3.05_FIELD_HARDWARE/INSTRUMENTATION"),
   (40, "PART_6-SEQUENCES_OF_OPERATION")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BuildingsAutomationField
