import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42: OSSF equipment, Edwards Aquifer, graywater, sand media

Part of the county's OSSF order (Order of 5-5-2009), which adopts 30 TAC
ch. 285 section by section with Harris County insertions. This block covers
§§ 285.34–285.42 (pump tanks, holding tanks, effluent filters, emergency
repairs, abandonment, water treatment equipment, owner practices, the
Edwards Aquifer recharge zone), §§ 285.80–285.81 (graywater), and Table XI
(intermittent sand filter media). Its companion `BuildingOSSFOperations2`
covers licensing, enforcement, Table IX and the figures; `OnSiteSewage`
covers §§ 285.2–285.33 and the other tables. Written only from the text in
`data/derived/harris/text.jsonl` (chapter 42), in three passes:

1. **Types** – a pump tank, a holding tank, water treatment equipment, an
   Edwards Aquifer lot, a graywater system, a sieve analysis.
2. **The text, clause by clause.**
3. **Statements and proofs**, with examples.

**Units.** Flows in gallons per day; tank volumes in gallons; lot areas in
square feet; distances in feet; small dimensions in inches (fill particle
diameter in *tenths* of an inch); times in hours or days as named; dates as
`yyyymmdd` numbers; sieve results in whole percent; the fineness modulus in
*hundredths* (`2.3` is `230`).

**Not modelled:** the standards adopted by reference (NSF 46 and 41, the
National Electrical Code 1999, the Uniform Plumbing Code 2000, the 2004 AWWA
standards, 30 TAC ch. 213), which are named, not reproduced; whether a site
is in fact on the recharge zone (an input). This is a reading aid, not legal
or engineering advice.

Findings stated as theorems or comments:
* A holding tank of the minimum size raises its 75 % alarm after 5¼ days of
  design flow (`holding_alarm_after_five_and_a_quarter_days`).
* Above 1,000 gal/day dual pumps are mandatory, so the four-hour reserve is
  always available there; at or below it only if the owner fits a second pump
  (`reduced_reserve_above_1000`).
* Holding tanks are built to § 285.32(b)(1)(D)–(E), pump tanks and grease
  interceptors to (D)–(F) (`holding_tank_refs_narrower`).
* The § 285.35 emergency-repair notice and the installer's § 285.61 statement
  share one 72-hour window (stated in the companion block).
* § 285.40(e) grants its lot-size exception "according to the conditions of
  subsection (f)", but (f) is the purchaser-notice subsection; it states no
  conditions for the exception (`exception_points_to_notice`).
* § 285.40(c)'s 50 and 150 foot recharge-feature distances equal the Table X
  cells (`edwards_distances_match_tableX`).
* Table XI's percent-passing bands do not imply its fineness-modulus limits:
  the coarsest sand inside every band has FM 3.38 and the finest 2.15, both
  outside 2.3–3.1 (`tableXI_bands_do_not_fix_fm`); and the 45 % rule binds
  inside the bands (`tableXI_45_rule_binds`). Table XI is tagged "Figure: 30
  TAC § 285.91(12)" though it is item (11) of § 285.91's list; the text spells
  "finess modulus".
* § 285.81(a) frees a graywater system under 400 gal/day from permits and
  inspection, but the Harris insertion still requires disinfection to the
  secondary standard of every non-laundry discharge
  (`exempt_yet_must_disinfect`); exactly 400 gal/day is not exempt
  (`graywater_400_not_exempt`).
* § 285.81's last clause speaks of "subsection (h)" for the laundry
  grandfather rule; counting the published paragraphs with the Harris
  insertion, the laundry rule is the ninth, (i). Without the insertion it is
  (h). Named here, not settled.
-/

namespace TxLaw.Harris.Rules.BuildingOSSFOperations

open TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Division rounded up (volumes that must not fall short). -/
def ceilDiv (n d : Nat) : Nat := (n + d - 1) / d

/-- A pump tank as § 285.34(b) describes it. -/
structure PumpTank where
  /-- Design flow, gallons per day. -/
  flow : Nat
  /-- Number of pumps. -/
  pumps : Nat
  /-- Storage between the alarm-on level and the tank inlet, gallons. -/
  reserve : Nat
  separateTank : Bool := true
  antiSiphon : Bool := true
  audibleAlarm : Bool := true
  visibleAlarm : Bool := true
  /-- The alarm is electrical. -/
  electricAlarm : Bool := true
  /-- The alarm's power circuit is separate from the pump's. -/
  separateAlarmCircuit : Bool := true
  /-- Batteries used as the main (not back-up) power supply. -/
  batteryPrimary : Bool := false
  ulListed : Bool := true
  /-- Alarm-on level, inches above the tank floor. -/
  alarmOnIn : Nat := 0
  /-- Second-pump-on level, inches above the tank floor. -/
  secondPumpOnIn : Nat := 0
  alarmLockOn : Bool := true
  silenceSwitch : Bool := true
  alternating : Bool := true
  sewageRated : Bool := true
  deriving DecidableEq, Repr

/-- A holding tank, § 285.34(c). -/
structure HoldingTank where
  /-- Design flow, gallons per day (§ 285.91(3) usage rate). -/
  flow : Nat
  /-- Rated capacity, gallons. -/
  capacity : Nat
  /-- Level at which the alarm sounds, gallons. -/
  alarmAt : Nat
  /-- Smallest dimension of the lid port, inches. -/
  portIn : Nat
  inletFitting : Bool := true
  outletFitting : Bool := false
  otherMethodsFeasible : Bool := false
  pumpTruckAccess : Bool := true
  /-- A pumping contract with a registered transporter was given to the
  permitting authority before installation. -/
  contractFiled : Bool := true
  deriving DecidableEq, Repr

/-- Kinds of water treatment equipment, § 285.37(a). -/
inductive Equipment where
  | softener
  | roPointOfUse
  | roPointOfEntry
  | other
  deriving DecidableEq, Repr

/-- Graywater sources, § 285.80(a)–(b). -/
inductive Source where
  | shower | bathtub | lavatory | sink | clothesWasher | toilet
  deriving DecidableEq, Repr

/-- A sieve of Table XI, coarsest first. -/
inductive Sieve where
  | s3_8 | n4 | n8 | n16 | n30 | n50 | n100 | n200
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 285.34 Other requirements -/

/-- § 285.34(a): effluent filters in septic tanks must be NSF 46 listed
"Effective 180 days after the effective date of these rules". `days` counts
from that effective date (September 11, 2008 per the adoption note). -/
def effluentFilterOk (daysAfterEffective : Nat) (nsf46 : Bool) : Bool :=
  daysAfterEffective < 180 || nsf46

/-- § 285.34(b)(2): one-third of a day's flow between alarm-on and inlet;
"may be reduced to four hours average daily flow" with multiple pumps. -/
def requiredReserve (flow pumps : Nat) : Nat :=
  if 2 ≤ pumps then ceilDiv (flow * 4) 24 else ceilDiv flow 3

/-- § 285.34(b)(3): "A single pump may be used for flows equal to or less
than 1,000 gallons per day. Dual pumps are required for flows greater". -/
def pumpCountOk (flow pumps : Nat) : Bool :=
  if flow ≤ 1000 then 1 ≤ pumps else 2 ≤ pumps

/-- § 285.34(b)(1)–(3): every pump tank requirement that is a fact of the tank. -/
def pumpTankOk (t : PumpTank) : Bool :=
  t.separateTank && t.antiSiphon && t.audibleAlarm && t.visibleAlarm &&
  (!t.electricAlarm || t.separateAlarmCircuit) && !t.batteryPrimary && t.ulListed &&
  requiredReserve t.flow t.pumps ≤ t.reserve &&
  pumpCountOk t.flow t.pumps &&
  (t.pumps < 2 || (t.alarmOnIn < t.secondPumpOnIn && t.alarmLockOn && t.alternating)) &&
  t.silenceSwitch && t.sewageRated

/-- § 285.34(b)(4): electrical work. -/
structure Wiring where
  necCompliant : Bool
  rigidGrayNonMetallicConduit : Bool
  endsAtPanel : Bool
  junctionBoxes : Bool
  disconnectInView : Bool
  disconnectWeatherproof : Bool
  disconnectLockout : Bool
  deriving DecidableEq, Repr

def wiringOk (w : Wiring) : Bool :=
  w.necCompliant && w.rigidGrayNonMetallicConduit && w.endsAtPanel && w.junctionBoxes &&
  w.disconnectInView && w.disconnectWeatherproof && w.disconnectLockout

/-- Who discharges kitchen waste, § 285.34(c)(1). -/
inductive Occupant where
  | institution | hotel | restaurant | schoolWithLunchroom
  /-- Any other building; `heavyGrease` = "may discharge large amounts of
  greases and oils". -/
  | other (heavyGrease : Bool)
  deriving DecidableEq, Repr

/-- § 285.34(c)(1): grease interceptors on kitchen waste lines. -/
def greaseInterceptorRequired : Occupant → Bool
  | .other g => g
  | _ => true

/-- The paragraphs of § 285.32(b)(1) each tank type borrows (letters as
indices: D = 3, E = 4, F = 5). -/
def pumpTankRefs : List Nat := [3, 4, 5]
def greaseInterceptorRefs : List Nat := [3, 4, 5]
def holdingTankRefs : List Nat := [3, 4]

/-- § 285.34(c)(2)(A): capacity ≥ "daily wastewater flow … x seven days". -/
def holdingMinCapacity (flow : Nat) : Nat := 7 * flow

/-- § 285.34(c)(2): alarm "when the tank has been filled to within 75% of its
rated capacity" — read as at or before 75 % full. -/
def holdingAlarmOk (capacity alarmAt : Nat) : Bool := 4 * alarmAt ≤ 3 * capacity

/-- § 285.34(c)(2): the holding tank rules that are facts of the tank.
§ 285.34(c)(2)(B) location distances are those of Table X (§ 285.91(10)),
modelled in `OnSiteSewage`. -/
def holdingTankOk (h : HoldingTank) : Bool :=
  h.inletFitting && !h.outletFitting && !h.otherMethodsFeasible &&
  holdingAlarmOk h.capacity h.alarmAt && 12 ≤ h.portIn &&
  holdingMinCapacity h.flow ≤ h.capacity && h.pumpTruckAccess && h.contractFiled

/-- § 285.34(c)(2): "these holding tank provisions do not apply to portable
toilets or to an office trailer at a construction site". -/
def holdingRulesApply (portableToilet constructionTrailer : Bool) : Bool :=
  !portableToilet && !constructionTrailer

/-- § 285.34(c)(2)(C): pumping records kept five years. -/
def pumpingRecordYears : Nat := 5

/-- § 285.34(d): composting toilets approved if certified under NSF 41 (1999)
or another standard the executive director approves. -/
def compostingToiletOk (nsf41 otherApproved : Bool) : Bool := nsf41 || otherApproved

/-- § 285.34(e): condensate plumbed into an OSSF is "added to the usage rate". -/
def usageWithCondensate (usage condensate : Nat) (plumbedIn : Bool) : Nat :=
  if plumbedIn then usage + condensate else usage

/-! ### § 285.35 Emergency repairs -/

/-- § 285.35(a): a repair is an emergency repair if it abates "an immediate,
serious and dangerous health hazard" and does not alter planning materials
and function. -/
def emergencyRepairAllowed (abatesHazard altersDesign : Bool) : Bool :=
  abatesHazard && !altersDesign

/-- § 285.35(b): written notice "within 72 hours after starting". -/
def emergencyNoticeHours : Nat := 72

def emergencyNoticeOk (hoursAfterStart : Nat) (describesMethods : Bool) : Bool :=
  hoursAfterStart ≤ emergencyNoticeHours && describesMethods

/-! ### § 285.36 Abandoned tanks, boreholes, cesspools, seepage pits -/

/-- The two steps of § 285.36(b). -/
inductive AbandonStep where
  | pumpOut
  | fill
  deriving DecidableEq, Repr

/-- § 285.36(b): "in the order listed" — remove the wastewater (by a
registered transporter), then fill to ground level with fill under three
inches in diameter and free of organic and construction debris. -/
def abandonedProperly (steps : List AbandonStep) (registeredTransporter : Bool)
    (maxParticleTenthsIn : Nat) (debrisFree toGroundLevel : Bool) : Bool :=
  steps == [.pumpOut, .fill] && registeredTransporter && maxParticleTenthsIn < 30 &&
  debrisFree && toGroundLevel

/-! ### § 285.37 Water treatment equipment -/

/-- A water softener, § 285.37(c)(1). -/
structure Softener where
  installedBefore2003 : Bool
  /-- Demand-initiated regeneration control. -/
  dir : Bool
  /-- Label outside, readable, naming the installing company. -/
  labelOk : Bool
  /-- The OSSF uses a non-standard or proprietary treatment system. -/
  nonStandardOSSF : Bool
  /-- The drain line bypasses treatment and enters the pump tank (or the
  pipe between treatment and disposal if there is none). -/
  drainBypasses : Bool
  deriving DecidableEq, Repr

/-- § 285.37(c)(1)(A). -/
def softenerA (s : Softener) : Bool := s.dir && s.labelOk

/-- § 285.37(c)(1)(B). -/
def softenerB (s : Softener) : Bool := !s.nonStandardOSSF || s.drainBypasses

/-- § 285.37(c)(1)(C): a pre-September 1, 2003 softener may stay until it is
replaced or the OSSF is installed, altered, constructed or repaired. -/
def softenerMayDischarge (s : Softener) (trigger : Bool) : Bool :=
  (s.installedBefore2003 && !trigger) || (softenerA s && softenerB s)

/-- § 285.37(c)(2)–(3): may the back flush go to the OSSF? `demonstrated`:
the owner shows no hydraulic overloading; `accounted`: the volume is added to
the § 285.91(3) usage rate with calculations in the planning materials. -/
def backflushMayDischarge : Equipment → (demonstrated accounted : Bool) → Bool
  | .roPointOfUse, _, _ => true
  | .roPointOfEntry, d, a => d || a
  | .other, _, a => a
  | .softener, _, _ => true

/-- § 285.37(d): every discharge enters "through an airgap or an airgap device". -/
def equipmentDischargeOk (e : Equipment) (softenerOk demonstrated accounted airgap : Bool) : Bool :=
  airgap && backflushMayDischarge e demonstrated accounted && (e != .softener || softenerOk)

/-! ### § 285.39 Maintenance and management practices -/

/-- § 285.39(b)–(c): an owner's standing duties. -/
structure OwnerPractice where
  pumpsRegularly : Bool
  usesRegisteredTransporter : Bool
  structureOverSystem : Bool
  deriving DecidableEq, Repr

def ownerPracticeOk (o : OwnerPractice) : Bool :=
  o.pumpsRegularly && o.usesRegisteredTransporter && !o.structureOverSystem

/-- § 285.39(a): the installer gives the owner written maintenance and water
conservation information for every OSSF installed, repaired or maintained. -/
def installerInfoRequired (installedRepairedOrMaintained : Bool) : Bool :=
  installedRepairedOrMaintained

/-! ### § 285.40 Edwards Aquifer recharge zone -/

/-- § 285.40(b): who may submit planning materials there. -/
inductive Preparer where
  | professionalEngineer | professionalSanitarian | other
  deriving DecidableEq, Repr

def edwardsPreparerOk : Preparer → Bool
  | .other => false
  | _ => true

/-- § 285.40(c)(1): "at least one acre (43,560 square feet) per single family
dwelling". -/
def acreSqFt : Nat := 43560

/-- § 285.40(e): counties and the plat/deed/tax record date before which a lot
is exempt from the one-acre minimum (`yyyymmdd`). -/
def exemptBefore : List (String × Nat) :=
  [("Kinney", 19740326), ("Uvalde", 19740326), ("Medina", 19740326),
   ("Bexar", 19740326), ("Comal", 19740326), ("Hays", 19840621),
   ("Travis", 19831121), ("Williamson", 19850521)]

def lotExempt (county : String) (recorded : Nat) : Bool :=
  exemptBefore.any fun (c, d) => c == county && recorded < d

/-- § 285.40(c)(1), (e). -/
def edwardsLotOk (areaSqFt dwellings : Nat) (county : String) (recorded : Nat) : Bool :=
  lotExempt county recorded || acreSqFt * dwellings ≤ areaSqFt

/-- § 285.40(c)(2): distances from a recharge feature, feet. -/
def edwardsTankFt : Nat := 50
def edwardsAbsorptionFt : Nat := 150

/-- An OSSF part for § 285.40(c)(2). -/
inductive EdwardsPart where
  | tank | absorption | other
  deriving DecidableEq, Repr

/-- § 285.40(c)(2): `none` where § 285.40 itself sets no distance (Table X
then governs, (c)(2)(C)). -/
def edwardsMinFt : EdwardsPart → Option Nat
  | .tank => some edwardsTankFt
  | .absorption => some edwardsAbsorptionFt
  | .other => none

/-- Table X's recharge-feature cells for a tank and for soil absorption, as
encoded in `OnSiteSewage.separation` (restated so this block stands alone). -/
def tableXEdwardsTank : Nat := 50
def tableXEdwardsAbsorption : Nat := 150

/-- § 285.40(d): an OSSF installed on the recharge zone before April 11, 1977
in Uvalde or Kinney County needs no permit if it is not polluting, not a
health threat, not a nuisance and not altered. -/
def oldUvaldeKinneyExempt (county : String) (installed : Nat)
    (polluting threat nuisance altered : Bool) : Bool :=
  (county == "Uvalde" || county == "Kinney") && installed < 19770411 &&
  !polluting && !threat && !nuisance && !altered

/-- § 285.40(f): the four things a subdivider tells each prospective
purchaser, lessee or renter in writing. -/
structure EdwardsNotice where
  whichLots : Bool
  atcRequired : Bool
  noticeOfApprovalRequired : Bool
  wpapStatus : Bool
  /-- § 285.41(b): where an Edwards Aquifer protection plan was approved, the
  separation distances to known or possible recharge features. -/
  featureDistances : Bool
  deriving DecidableEq, Repr

def edwardsNoticeOk (n : EdwardsNotice) (eappApproved : Bool) : Bool :=
  n.whichLots && n.atcRequired && n.noticeOfApprovalRequired && n.wpapStatus &&
  (!eappApproved || n.featureDistances)

/-- § 285.40 subsections in published order, for the cross-reference check. -/
def sec285_40 : List (Char × String) :=
  [('a', "Applicability"), ('b', "Additional application requirements"),
   ('c', "Conditions for obtaining an authorization to construct"),
   ('d', "Existing OSSFs"), ('e', "Exceptions for certain lots"), ('f', "Notice")]

/-! ### § 285.41 Edwards Aquifer protection plan -/

/-- § 285.41(a): no authorization to construct until the plan is approved by
the regional office. -/
def edwardsAtcMayIssue (onRechargeZone eappApproved : Bool) : Bool :=
  !onRechargeZone || eappApproved

/-! ### § 285.42 Other requirements -/

/-- § 285.42(a): after a recharge feature is found, work near it may resume
only after a PE-sealed protection plan is approved by the permitting
authority with the regional office; the regional office is told at once. -/
def workNearFeatureMayResume (planPESealed planApproved regionalNotified : Bool) : Bool :=
  planPESealed && planApproved && regionalNotified

/-- § 285.42(b): no OSSF within 75 feet of the banks of the Nueces, Dry Frio,
Frio or Sabinal Rivers (downstream from the northern Uvalde county line to
the recharge zone). -/
def riverBufferFt : Nat := 75

def riverOk (onThoseReaches : Bool) (feetFromBank : Nat) : Bool :=
  !onThoseReaches || riverBufferFt ≤ feetFromBank

/-! ### Table XI Intermittent sand filter media (ASTM C-33) -/

/-- Table XI bands: percent passing (min, max). The No. 200 row gives a
single "3", read with the note "not more than 3%" as 0–3. -/
def tableXI : Sieve → Nat × Nat
  | .s3_8 => (100, 100)
  | .n4 => (95, 100)
  | .n8 => (80, 100)
  | .n16 => (50, 85)
  | .n30 => (25, 60)
  | .n50 => (10, 30)
  | .n100 => (2, 10)
  | .n200 => (0, 3)

/-- Particle size in thousandths of a millimetre (µm). -/
def sieveMicrons : Sieve → Nat
  | .s3_8 => 9500 | .n4 => 4750 | .n8 => 2360 | .n16 => 1180
  | .n30 => 600 | .n50 => 300 | .n100 => 150 | .n200 => 75

def sieves : List Sieve := [.s3_8, .n4, .n8, .n16, .n30, .n50, .n100, .n200]

/-- The fineness-modulus screens: 3/8 inch through No. 100. -/
def fmSieves : List Sieve := [.s3_8, .n4, .n8, .n16, .n30, .n50, .n100]

/-- A sample: percent passing each sieve. -/
abbrev Analysis := Sieve → Nat

def inBands (a : Analysis) : Bool :=
  sieves.all fun s => (tableXI s).1 ≤ a s && a s ≤ (tableXI s).2

/-- "not more than 45% passing any one sieve and retained on the next". -/
def consecutiveOk (a : Analysis) : Bool :=
  (sieves.zip sieves.tail).all fun (s, t) => a s - a t ≤ 45

/-- Fineness modulus ×100: the sum of cumulative percents retained. -/
def fm100 (a : Analysis) : Nat :=
  (fmSieves.map fun s => 100 - a s).foldl (· + ·) 0

def fmOk (a : Analysis) : Bool := 230 ≤ fm100 a && fm100 a ≤ 310

def mediaOk (a : Analysis) : Bool := inBands a && consecutiveOk a && fmOk a

/-- The coarsest and finest samples inside every band. -/
def coarsest : Analysis := fun s => (tableXI s).1
def finest : Analysis := fun s => (tableXI s).2

/-! ### § 285.80 Graywater -/

/-- § 285.80(a)–(b). Sinks count only if not used for hazardous or toxic
ingredients nor for food preparation or disposal; nothing counts that washed
material soiled with excreta or touched toilet waste. -/
def isGraywater (src : Source) (hazardous foodPrep excreta : Bool) : Bool :=
  !excreta && match src with
    | .toilet => false
    | .sink => !hazardous && !foodPrep
    | _ => true

/-! ### § 285.81 Graywater disposal -/

/-- A graywater system, § 285.81(a). -/
structure Graywater where
  /-- Gallons per day. -/
  gpd : Nat
  singleFamily : Bool := true
  /-- 100 % can be diverted to the OSSF when not in use. -/
  divertAll : Bool := true
  /-- Connection between house stub-out and treatment tank. -/
  connectionPlaced : Bool := true
  backwaterValves : Nat := 2
  /-- Tanks labeled nonpotable, access restricted, no vector habitat,
  cleanable, 2004 AWWA structural standards. -/
  tanksOk : Bool := true
  purplePipe : Bool := true
  noPondingOrRunoff : Bool := true
  spray : Bool := false
  /-- Harris insertion: non-laundry discharges disinfected to the secondary
  effluent standard. -/
  disinfected : Bool := true
  /-- Some source other than washing machines. -/
  nonLaundry : Bool := true
  deriving DecidableEq, Repr

/-- § 285.81(a): no permit or inspection under 400 gal/day if (1)–(6). -/
def permitExempt (g : Graywater) : Bool :=
  g.gpd < 400 && g.singleFamily && g.divertAll && g.connectionPlaced &&
  2 ≤ g.backwaterValves && g.tanksOk && g.purplePipe && g.noPondingOrRunoff && !g.spray

/-- Harris insertion after § 285.81(a). -/
def harrisDisinfectionOk (g : Graywater) : Bool := !g.nonLaundry || g.disinfected

/-- § 285.81: "No reduction in the size of the OSSF system". -/
def ossfSizeWithGraywater (size : Nat) : Nat := size

/-- § 285.81, uses of exempt graywater. -/
inductive Use where
  | foundation | gardening | composting | landscapingSFD | other
  deriving DecidableEq, Repr

def useAllowed : Use → Bool
  | .other => false
  | _ => true

/-- § 285.81, laundry graywater discharged on the ground before the rule. -/
structure Laundry where
  publicNuisance : Bool := false
  ponding : Bool := false
  vegetated : Bool := true
  limitedAccess : Bool := true
  wasteContact : Bool := false
  wetSoil : Bool := false
  lintTrap : Bool := true
  altered : Bool := false
  otherSources : Bool := false
  deriving DecidableEq, Repr

/-- The phosphorus/sodium/boron detergent clause is "should be avoided", a
recommendation, and is not a condition. -/
def laundryMayContinue (l : Laundry) (before : Bool) : Bool :=
  before && !l.publicNuisance && !l.ponding && l.vegetated && l.limitedAccess &&
  !l.wasteContact && !l.wetSoil && l.lintTrap && !l.altered && !l.otherSources

/-! ### Citations -/

def countyCites : List (Nat × String) :=
  [(42, "Section_285.34_Other_Requirements"),
   (42, "Section_285.35_Emergency_Repairs"),
   (42, "Section_285.36_Abandoned_Tanks,_Boreholes,_Cesspools,_Seepage_Pits"),
   (42, "Section_285.37_On-Site_Sewage_Facilities_And_Water_Treatment_Equipment_And_Appliances"),
   (42, "Section_285.39_On-Site_Sewage_Facilities_Maintenance_And_Management_Practices"),
   (42, "Section_285.40_OSSFs_On_The_Recharge_Zone_Of_The_Edwards_Aquifer"),
   (42, "Section_285.41_Edwards_Aquifer_Protection_Plan"),
   (42, "Section_285.42_Other_Requirements"),
   (42, "Section_285.80_Treatment_And_Disposal_Of_Greywater"),
   (42, "Section_285.81_Criteria_For_Disposal_Of_Graywater"),
   (42, "TABLE_XI_INTERMITTENT_SAND_FILTER_MEDIA_SPECIFICATIONS_(ASTM_C-33)")]

#guard countyCitesExist countyCites

/-! ## 3. Statements and proofs -/

/-- A single pump never meets § 285.34 above 1,000 gal/day. -/
theorem single_pump_limit (q : Nat) (h : 1000 < q) : pumpCountOk q 1 = false := by
  simp [pumpCountOk]; omega

/-- Above 1,000 gal/day every lawful pump tank has two pumps, so the
four-hour reserve applies. -/
theorem reduced_reserve_above_1000 (q p : Nat) (h : 1000 < q) (hp : pumpCountOk q p = true) :
    requiredReserve q p = ceilDiv (q * 4) 24 := by
  simp [pumpCountOk] at hp
  have : ¬ q ≤ 1000 := by omega
  simp [this] at hp
  simp [requiredReserve, hp]

/-- The reduction halves the reserve: 1,200 gal/day needs 400 gal with one
pump's worth of sizing and 200 with two. -/
theorem reserve_halved : requiredReserve 1200 1 = 400 ∧ requiredReserve 1200 2 = 200 := by decide

/-- A battery-powered primary supply fails whatever else is true. -/
theorem battery_primary_fails (t : PumpTank) (h : t.batteryPrimary = true) :
    pumpTankOk t = false := by
  simp [pumpTankOk, h]

/-- Holding tanks borrow fewer § 285.32(b)(1) paragraphs than pump tanks. -/
theorem holding_tank_refs_narrower :
    holdingTankRefs ≠ pumpTankRefs ∧ holdingTankRefs.all (· ∈ pumpTankRefs) = true ∧
    pumpTankRefs = greaseInterceptorRefs := by decide

/-- At minimum size the 75 % alarm is reached after 21/4 = 5¼ days of design
flow: four alarm volumes make 21 days' flow. -/
theorem holding_alarm_after_five_and_a_quarter_days (q : Nat) :
    4 * (3 * holdingMinCapacity q / 4) ≤ 21 * q ∧ holdingAlarmOk (holdingMinCapacity q) (3 * holdingMinCapacity q / 4) = true := by
  unfold holdingAlarmOk holdingMinCapacity
  refine ⟨by omega, ?_⟩
  simp only [decide_eq_true_eq]; omega

/-- A holding tank on a site where another method would work fails. -/
theorem holding_only_if_needed (h : HoldingTank) (hf : h.otherMethodsFeasible = true) :
    holdingTankOk h = false := by simp [holdingTankOk, hf]

example : holdingTankOk { flow := 300, capacity := 2100, alarmAt := 1575, portIn := 12 } = true := by decide
example : holdingTankOk { flow := 300, capacity := 2000, alarmAt := 1500, portIn := 12 } = false := by decide

/-- Grease interceptors: restaurants always, ordinary offices only if heavy grease. -/
theorem grease_cases : greaseInterceptorRequired .restaurant = true ∧
    greaseInterceptorRequired (.other false) = false := by decide

/-- Condensate is never subtracted. -/
theorem condensate_adds (u c : Nat) (b : Bool) : u ≤ usageWithCondensate u c b := by
  cases b <;> simp [usageWithCondensate]

/-- A repair that alters the design is not an emergency repair, however urgent. -/
theorem altering_not_emergency (h : Bool) : emergencyRepairAllowed h true = false := by
  cases h <;> rfl

/-- Filling first and pumping second is not proper abandonment. -/
theorem abandon_order_matters :
    abandonedProperly [.fill, .pumpOut] true 20 true true = false ∧
    abandonedProperly [.pumpOut, .fill] true 20 true true = true := by decide

/-- Three-inch fill is too coarse ("less than three inches"). -/
theorem three_inch_fill_fails : abandonedProperly [.pumpOut, .fill] true 30 true true = false := by decide

/-- A grandfathered softener loses its status once the OSSF is repaired,
unless it meets (A) and (B). -/
theorem grandfather_ends (s : Softener) (h : softenerA s = false) :
    softenerMayDischarge s true = false := by
  simp [softenerMayDischarge, h]

/-- A pre-2003 softener needs nothing while no trigger occurs. -/
theorem grandfather_holds (s : Softener) (h : s.installedBefore2003 = true) :
    softenerMayDischarge s false = true := by
  simp [softenerMayDischarge, h]

/-- No airgap, no discharge, for any equipment. -/
theorem airgap_always (e : Equipment) (s d a : Bool) : equipmentDischargeOk e s d a false = false := by
  simp [equipmentDischargeOk]

/-- Point-of-use RO needs no calculation; point-of-entry RO and other
equipment do unless overloading is disproved. -/
theorem ro_cases : backflushMayDischarge .roPointOfUse false false = true ∧
    backflushMayDischarge .roPointOfEntry false false = false ∧
    backflushMayDischarge .roPointOfEntry true false = true ∧
    backflushMayDischarge .other true false = false := by decide

/-- A driveway over the drainfield breaches § 285.39(c). -/
theorem no_driveway (p t : Bool) : ownerPracticeOk ⟨p, t, true⟩ = false := by
  cases p <;> cases t <;> rfl

/-- Two dwellings need two acres unless the lot is exempt. -/
theorem two_dwellings_two_acres :
    edwardsLotOk 87119 2 "Harris" 19700101 = false ∧
    edwardsLotOk 87120 2 "Harris" 19700101 = true := by decide

/-- A Bexar lot recorded in 1973 is exempt; in 1975 it is not. -/
theorem bexar_dates :
    edwardsLotOk 10000 1 "Bexar" 19731231 = true ∧ edwardsLotOk 10000 1 "Bexar" 19750101 = false := by decide

/-- Hays (1984) and Travis (1983) cut-offs differ: a lot recorded in
January 1984 is exempt in Hays but not in Travis. -/
theorem hays_travis_differ :
    lotExempt "Hays" 19840115 = true ∧ lotExempt "Travis" 19840115 = false := by decide

/-- § 285.40(c)(2) and Table X agree on the recharge-feature distances. -/
theorem edwards_distances_match_tableX :
    edwardsMinFt .tank = some tableXEdwardsTank ∧ edwardsMinFt .absorption = some tableXEdwardsAbsorption := by
  decide

/-- The absorption buffer is three times the tank buffer. -/
theorem absorption_three_times_tank : edwardsAbsorptionFt = 3 * edwardsTankFt := rfl

/-- § 285.40(e) says its exception follows "the conditions of subsection
(f)"; the sixth subsection, (f), is "Notice". -/
theorem exception_points_to_notice :
    sec285_40.lookup 'f' = some "Notice" ∧ sec285_40.lookup 'e' = some "Exceptions for certain lots" := by
  decide

/-- The Uvalde/Kinney grandfather ends with alteration. -/
theorem uvalde_altered :
    oldUvaldeKinneyExempt "Uvalde" 19760101 false false false false = true ∧
    oldUvaldeKinneyExempt "Uvalde" 19760101 false false false true = false ∧
    oldUvaldeKinneyExempt "Bexar" 19760101 false false false false = false := by decide

/-- On the recharge zone, no plan, no authorization to construct. -/
theorem no_eapp_no_atc : edwardsAtcMayIssue true false = false := rfl

/-- Where a plan was approved, the notice must also give feature distances. -/
theorem notice_needs_distances :
    edwardsNoticeOk ⟨true, true, true, true, false⟩ true = false ∧
    edwardsNoticeOk ⟨true, true, true, true, false⟩ false = true := by decide

/-- 74 feet from the Frio fails. -/
theorem frio_74 : riverOk true 74 = false ∧ riverOk true 75 = true := by decide

/-- The Table XI bands do not by themselves satisfy the fineness modulus. -/
theorem tableXI_bands_do_not_fix_fm :
    inBands coarsest = true ∧ fm100 coarsest = 338 ∧ fmOk coarsest = false ∧
    inBands finest = true ∧ fm100 finest = 215 ∧ fmOk finest = false := by decide

/-- The 45 % rule cuts inside the bands: No. 16 at 85 % and No. 30 at 25 %
are each in band but 60 points apart. -/
theorem tableXI_45_rule_binds :
    (tableXI .n16).2 - (tableXI .n30).1 = 60 := by decide

/-- A sample that meets every Table XI test. -/
def goodSand : Analysis
  | .s3_8 => 100 | .n4 => 97 | .n8 => 85 | .n16 => 65
  | .n30 => 40 | .n50 => 18 | .n100 => 5 | .n200 => 2

example : mediaOk goodSand = true ∧ fm100 goodSand = 290 := by decide

/-- Sieve sizes fall strictly from coarse to fine. -/
theorem sieves_descending :
    (sieves.zip sieves.tail).all (fun (s, t) => sieveMicrons t < sieveMicrons s) = true := by decide

/-- Toilet water and kitchen sinks are never graywater; a lavatory is. -/
theorem graywater_sources :
    isGraywater .toilet false false false = false ∧ isGraywater .sink false true false = false ∧
    isGraywater .lavatory false false false = true ∧ isGraywater .clothesWasher false false true = false := by
  decide

/-- Exactly 400 gal/day is not under the § 285.81(a) exemption. -/
theorem graywater_400_not_exempt :
    permitExempt { gpd := 400 } = false ∧ permitExempt { gpd := 399 } = true := by decide

/-- An exempt system can still break the Harris disinfection rule. -/
theorem exempt_yet_must_disinfect :
    permitExempt { gpd := 200, disinfected := false } = true ∧
    harrisDisinfectionOk { gpd := 200, disinfected := false } = false := by decide

/-- Spray distribution always loses the exemption. -/
theorem spray_not_exempt (g : Graywater) (h : g.spray = true) : permitExempt g = false := by
  simp [permitExempt, h]

/-- One backwater valve is not enough. -/
theorem one_valve : permitExempt { gpd := 100, backwaterValves := 1 } = false := by decide

/-- Graywater never shrinks the OSSF. -/
theorem no_size_reduction (s : Nat) : ossfSizeWithGraywater s = s := rfl

/-- A laundry discharge that has picked up other sources loses the grandfather. -/
theorem laundry_other_sources : laundryMayContinue { otherSources := true } true = false ∧
    laundryMayContinue {} true = true ∧ laundryMayContinue {} false = false := by decide

end TxLaw.Harris.Rules.BuildingOSSFOperations
