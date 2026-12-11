import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 40: the 7-pin and 8-pin lock specifications (Sections 08700, 08800)

Chapter 40 (County Buildings and Improvements) prints two door-hardware
specifications, Section 08700 *Seven (7) Pin Lock Specification and Standards*
and Section 08800 *Eight (8) Pin Lock Specification and Standards* (Order of
2016). Both open: "Confer with Harris County Project Manager regarding
selection and use of 7 or 8 pin specifications in the facility being
designed." Written from the text in `data/derived/harris/text.jsonl`, in three
passes as in `TxLaw.Rules.Theft`:

1. **Types** – which section applies, the contractor's work, a core, a key
   system, a closer, a door operator, a door and its hinges, a stand-alone
   electronic lock, panic and cylindrical hardware.
2. **The text, clause by clause** – Part 1 (1.01–1.04: related documents,
   scope, coordination, work included) and Part 2 (2.01 cores, 2.02 keying,
   2.03 closure, 2.04 door openers, 2.05 hinges and pivots, 2.08 stand-alone
   electronic locks, 2.09 grade and, in 08800 only, panic and cylindrical
   hardware). 2.06 Pull and 2.07 Stops are empty headings in both sections.
3. **Statements and proofs.**

**One model for both sections.** The two sections are the same text but for the
pin figure in 2.01, the history notes, and the panic/cylindrical paragraphs
that only 08800 prints after *2.09 (checked against the source and recorded in
`sectionFacts`). Every rule here is therefore a function of `PinSpec`, and the
theorems say where the two agree (`sections_agree_except_pins`) and differ.

Units: lengths in inches (closer projection in sixteenths of an inch), forces in
pounds-force, times in seconds, temperatures in °F (as `Int`), angles in
degrees, percentages in tenths of a percent where the text has a half percent.

Findings stated as theorems rather than settled silently:
* 2.01 requires "no less than (7) seven pin tumblers capable of 78,125 different
  combination"; 78,125 = 5⁷, five depths on seven pins (`seven_pin_figure`).
  Section 08800 copies the figure unchanged for eight pins, where it is not
  d⁸ for any number of depths d (`eight_pin_figure_not_a_power`); five depths on
  eight pins give 390,625 (`eight_pin_five_depths`).
* 2.08 supplies the electronic lock with a "standard 6 pin cylinder, optional 6
  or 7 pin IC type core"; 2.01 says "All locks, for whatever purpose or whatever
  application, shall conform" to the 7 (8) pin core. Under 08700 only the
  optional 7-pin IC core conforms (`seven_pin_electronic_needs_ic_option`);
  under 08800 no electronic lock the section allows can conform
  (`eight_pin_electronic_lock_never_conforms`), yet 2.08 says "No approved
  equals".
* 2.08 first gives "key override *or* the optional 2-wire remote release", then
  "All locks to have standard key bypass *and* 2wire remote release"
  (`remote_release_optional_and_required`).
* 2.03 prints the closer paragraph twice with different spring-power rules
  (sizes 1–4 or 2–6 in the first; a 50 % increase over minimum force in the
  second); a closer can meet either without the other (`closure_paragraphs_differ`).
* 2.05: a high-traffic glass storefront door "shall have a full continuous gear
  hinge", while every leaf up to 7'6" takes three hinges; read literally, a
  continuous-hinged leaf fails the count (`continuous_hinge_fails_count`).
* 2.04's hold-open and assist timers are "adjustable 0 to 30 seconds in 5 second
  increments": seven settings (`timer_settings`); its output is printed
  "24VCD" (read as 24 V DC).
* History notes: 08800's 2.04 is cited "§ 08800(2.0)", the 08700 twin
  "§ 08700(2.04)"; 1.04 reads "during bidding the bidding period".

Not modelled: the bracketed "[...]" alternatives of 2.03 and 2.04 are treated
as alternatives a designer picks, not as all being required; the hardware sets
and existing styles that 2.09 and 2.08 ("Lock function as shown in hardware
sets") point to are facts of each project. This is a reading aid, not legal
advice.
-/

namespace TxLaw.Harris.Rules.BuildingsSpecsLocks

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Which lock section the project manager selects (08700 or 08800 headnote). -/
inductive PinSpec where
  | seven
  | eight
  deriving DecidableEq, Repr

/-- The pin figure of 2.01: "figure seven (7)" / "figure eight (8)" interchangeable
core with "no less than" that many pin tumblers. -/
def PinSpec.pins : PinSpec → Nat
  | .seven => 7
  | .eight => 8

/-- Section number. -/
def PinSpec.sectionNo : PinSpec → Nat
  | .seven => 8700
  | .eight => 8800

/-- What differs between the two printed sections (compared line by line with
the source): the pin figure, the combinations figure (identical), and whether
the panic/cylindrical hardware paragraphs after 2.09 are printed. -/
structure SectionFacts where
  pins : Nat
  statedCombinations : Nat
  panicAddendum : Bool
  /-- 2.06 Pull and 2.07 Stops have text. -/
  pullAndStopsHaveText : Bool
  deriving DecidableEq, Repr

/-- The two sections as printed. -/
def sectionFacts : PinSpec → SectionFacts
  | .seven => { pins := 7, statedCombinations := 78125, panicAddendum := false,
                pullAndStopsHaveText := false }
  | .eight => { pins := 8, statedCombinations := 78125, panicAddendum := true,
                pullAndStopsHaveText := false }

/-- The designer's selection (08700/08800 headnote). -/
structure Selection where
  spec : PinSpec
  /-- "Confer with Harris County Project Manager regarding selection and use of
  7 or 8 pin specifications in the facility being designed." -/
  conferredWithProjectManager : Bool
  deriving DecidableEq, Repr

/-- The contractor's Part 1 duties. -/
structure HardwareWork where
  /-- 1.01: contract documents and general conditions apply to the work. -/
  followsContractDocuments : Bool
  /-- 1.02: all finish door hardware indicated, locksets included. -/
  allFinishHardwareAndLocksets : Bool
  /-- 1.02: keying done by the contractor. -/
  keyedByContractor : Bool
  /-- 1.02: keying matches existing county master keying requirements. -/
  matchesCountyMasterKeying : Bool
  /-- 1.02: conferred with Locksmith Services for exact keying. -/
  conferredWithLocksmith : Bool
  /-- 1.02: hardware complies with handicapped codes, the ADA, and other codes. -/
  meetsAccessibilityAndCodes : Bool
  /-- 1.03: work coordinated with other sections and drawings. -/
  coordinated : Bool
  /-- 1.04: furnished and installed everything for a complete installation. -/
  completeInstallation : Bool
  /-- 1.04: required hardware not mentioned was called to the attention of the
  architect and the FPM liaison during the bidding period. -/
  unlistedHardwareRaisedInBidding : Bool
  /-- 1.04: all required hardware furnished unless specifically excluded. -/
  allRequiredHardwareFurnished : Bool
  /-- 1.04: extra cost claimed for changes or corrections to install hardware, in cents. -/
  extraCostClaimed : Nat
  /-- 1.04: proper fabrication of work on material to receive hardware. -/
  properFabrication : Bool
  /-- 1.04: templates furnished to the door and frame manufacturer. -/
  templatesFurnished : Bool
  /-- 1.04: as-built floor plans given to Locksmith Services ("(1) true and as built"). -/
  asBuiltFloorPlans : Nat
  /-- 1.04: complete as-built keying system with door lock keying assignments. -/
  asBuiltKeyingSystem : Bool
  deriving DecidableEq, Repr

/-- An interchangeable core (2.01). -/
structure Core where
  /-- The "figure" of the interchangeable core. -/
  figure : Nat
  /-- Completely detachable and usable in other locks without alteration. -/
  detachableAndReusable : Bool
  /-- Segment barrels drilled from top, loadable by pre-coded numbers without
  disassembling the plug from the body. -/
  topDrilledBarrels : Bool
  /-- Any pin segment removable without removing the cap or seal of other barrels. -/
  segmentsRemovableSeparately : Bool
  /-- Key bits located by the nose of the key striking the key stop. -/
  keyStopLocation : Bool
  /-- Pin tumblers. -/
  pins : Nat
  /-- Different combinations the core is capable of. -/
  combinations : Nat
  /-- ANSI grade. -/
  ansiGrade : Nat
  deriving DecidableEq, Repr

/-- The master key system (2.02). -/
structure KeySystem where
  masterKeyed : Bool
  removableInterchangeableCores : Bool
  /-- Cores removable with a special control key. -/
  controlKeyRemoval : Bool
  /-- The control key's shear line is independent of the grand master, master,
  sub-master and operating keys'. -/
  independentShearLine : Bool
  controlKeyCuts : Nat
  masterKeyCuts : Nat
  /-- The control key differs in size from the other keys only in depth of cuts. -/
  differsOnlyInDepth : Bool
  /-- Keyed into the uniform system established by FPM Locksmith Services. -/
  uniformCountySystem : Bool
  /-- All locks, locksets and lockable panic hardware have IC cylinders. -/
  icCylinders : Bool
  deriving DecidableEq, Repr

/-- The closer covers and models of 2.03's second paragraph. -/
inductive CloserCover where
  | moldedResin
  | platedOrSprayedMetal
  | none
  deriving DecidableEq, Repr

/-- "Closers to be Norton [8300/8500] [8500M] [8500A]." -/
inductive CloserModel where
  | norton8300_8500
  | norton8500M
  | norton8500A
  | other
  deriving DecidableEq, Repr

/-- A door closer (2.03). -/
structure Closer where
  rackAndPinion : Bool
  castAluminumShell : Bool
  surfaceMounted : Bool
  /-- Projection from the door surface with standard cover, sixteenths of an inch. -/
  projection16ths : Nat
  nonHanded : Bool
  /-- Fluid with lubricity and anti-oxidation agents. -/
  fluidAgents : Bool
  /-- Lowest temperature at which viscosity stays stable, °F. -/
  lowestTempF : Int
  /-- Smallest and largest spring size the multi-size adjustment reaches. -/
  springMin : Nat
  springMax : Nat
  /-- Power increase available over the minimum closing force, percent. -/
  powerIncreasePct : Nat
  /-- Non-critical hex-key valves regulating sweep and latch independently. -/
  sweepLatchValves : Nat
  hexKeyBackcheck : Bool
  /-- Regular arm or top jamb closer. -/
  regularArmOrTopJamb : Bool
  /-- Power adjustment of the non-hold-open shoe, tenths of a percent. -/
  shoeAdjust10ths : Nat
  cover : CloserCover
  model : CloserModel
  ansiGrade : Nat
  deriving DecidableEq, Repr

/-- The 2.04 bracketed activation choices. -/
inductive Activation where
  | pushAndGo
  | selective
  | both
  deriving DecidableEq, Repr

/-- A door operator (2.04). -/
structure Operator where
  rackAndPinionCastAluminum : Bool
  closingForceAdjustable : Bool
  hydraulicSweepLatchValves : Bool
  conventionalUnlessMotor : Bool
  openingForceSpeedAdjustable : Bool
  hydraulicBackcheck : Bool
  onboardButtons : Nat
  activation : Activation
  delaySwitches : Bool
  spdtRelay : Bool
  /-- Auxiliary DC output, volts and milliamps. -/
  outputVolts : Nat
  outputMilliamps : Nat
  vestibuleInput : Bool
  smokeVentInput : Bool
  /-- Positions of the Selector Mode Switch (ON, H/O, OFF). -/
  selectorPositions : Nat
  ulListedAutoClosing : Bool
  adaAndAnsiA117A156_19 : Bool
  ulCulUl10CUl10B : Bool
  /-- Hold-open (power operator) or assist (power assist) timer settings, seconds. -/
  timerSettings : List Nat
  /-- Closing force under full spring power, pounds-force. -/
  closingForceLbf : Nat
  restartsAtMaxOnReinit : Bool
  revertsToOpenWhenInitiatedClosing : Bool
  toggledHoldOpen : Bool
  integralObstructionDetection : Bool
  deriving DecidableEq, Repr

/-- A door leaf (2.05). -/
structure Door where
  heightIn : Nat
  widthIn : Nat
  panicOrFireExit : Bool
  outswingExterior : Bool
  exteriorOrCorrosive : Bool
  glassStorefront : Bool
  highTraffic : Bool
  deriving DecidableEq, Repr

/-- The hinges and pivots on a leaf (2.05). -/
structure Hinges where
  /-- Butt hinges per leaf. -/
  count : Nat
  extraHeavy : Bool
  nonFerrous : Bool
  nonRemovablePins : Bool
  shimsAndInstructions : Bool
  intermediateJackPivot : Bool
  continuousGearHinge : Bool
  deriving DecidableEq, Repr

/-- A stand-alone electronic lock (2.08). -/
structure ElectronicLock where
  ansiA156_2Series4000Grade1 : Bool
  fccCertified : Bool
  ul10CPositivePressure : Bool
  fireRatingHours : Nat
  adaTrim : Bool
  deadlockingLatch : Bool
  batteryDigital : Bool
  codes : Nat
  scheduledEvents : Nat
  holidayScheduling : Bool
  userLockout : Bool
  quickSchedules : Nat
  ulListed : Bool
  powerPack : Bool
  batteries : Bool
  keyOverride : Bool
  twoWireRemoteRelease : Bool
  formCRelay : Bool
  allMetalKeypad : Bool
  keypadButtons : Nat
  programmableKeypadOrPC : Bool
  ansiA115Prep : Bool
  nonHanded : Bool
  strikes : Bool
  /-- Pins of the cylinder or IC core fitted. -/
  cylinderPins : Nat
  /-- An interchangeable (IC) core rather than the standard cylinder. -/
  icCore : Bool
  exteriorOrWet : Bool
  waterproofWP : Bool
  /-- Alarm Lock Trilogy T3 DL3000 series. -/
  trilogyT3 : Bool
  deriving DecidableEq, Repr

/-- 08800 after 2.09: outside trim functions of the exit devices. -/
inductive Trim where
  /-- Blank Escutcheon: no cylinder, lever or knob always active. -/
  | BE
  /-- Night Latch: rigid lever or knob, key retracts latch bolt. -/
  | NL
  /-- Dummy Trim: rigid lever or knob for pull operation. -/
  | DT
  deriving DecidableEq, Repr

/-- Preferred vendors for cylindrical hardware (08800, "Schalge" in the text). -/
inductive Vendor where
  | stanley
  | sargent
  | arrow
  | schlage
  | other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Selection and Part 1 -/

/-- Headnote of both sections: the choice is made after conferring with the
Project Manager. -/
def selectionValid (s : Selection) : Bool := s.conferredWithProjectManager

/-- 1.01–1.04: the contractor's duties, all of which must hold. -/
def workComplies (w : HardwareWork) : Bool :=
  w.followsContractDocuments && w.allFinishHardwareAndLocksets && w.keyedByContractor &&
  w.matchesCountyMasterKeying && w.conferredWithLocksmith && w.meetsAccessibilityAndCodes &&
  w.coordinated && w.completeInstallation && w.unlistedHardwareRaisedInBidding &&
  w.allRequiredHardwareFurnished && w.extraCostClaimed == 0 && w.properFabrication &&
  w.templatesFurnished && 1 ≤ w.asBuiltFloorPlans && w.asBuiltKeyingSystem

/-! ### 2.01 Cores -/

/-- 2.01: the core of every lock: figure-n interchangeable, detachable and
reusable, top-drilled, separately removable segments, key-stop location, no
less than n pins, 78,125 combinations, ANSI grade 1. -/
def coreComplies (s : PinSpec) (c : Core) : Bool :=
  c.figure == s.pins && c.detachableAndReusable && c.topDrilledBarrels &&
  c.segmentsRemovableSeparately && c.keyStopLocation && s.pins ≤ c.pins &&
  (sectionFacts s).statedCombinations ≤ c.combinations && c.ansiGrade == 1

/-! ### 2.02 Keying -/

/-- 2.02: master keyed with removable interchangeable cores, a control key on an
independent shear line with the same number of cuts as the master keys and
differing only in depth, in the uniform county system, IC cylinders throughout. -/
def keyingComplies (k : KeySystem) : Bool :=
  k.masterKeyed && k.removableInterchangeableCores && k.controlKeyRemoval &&
  k.independentShearLine && k.controlKeyCuts == k.masterKeyCuts && k.differsOnlyInDepth &&
  k.uniformCountySystem && k.icCylinders

/-! ### 2.03 Closure -/

/-- 2.03, what both paragraphs require: rack-and-pinion, cast aluminum shell,
surface mounted, at most 2-1/8" (34/16") projection, non-handed, fluid agents,
stable to -40 °F, two hex-key sweep/latch valves, hex-key backcheck, grade 1. -/
def closerCommon (c : Closer) : Bool :=
  c.rackAndPinion && c.castAluminumShell && c.surfaceMounted && c.projection16ths ≤ 34 &&
  c.nonHanded && c.fluidAgents && decide (c.lowestTempF ≤ -40) && 2 ≤ c.sweepLatchValves &&
  c.hexKeyBackcheck && c.ansiGrade == 1

/-- 2.03 first paragraph: multi-size spring power "[(BF) 1 through 4] [2 through 6]". -/
def closerParagraph1 (c : Closer) : Bool :=
  closerCommon c && ((c.springMin ≤ 1 && 4 ≤ c.springMax) || (c.springMin ≤ 2 && 6 ≤ c.springMax))

/-- The non-hold-open shoe: "15% (+ or - 7-1/2%)", i.e. 7.5 % to 22.5 %. -/
def shoeOk (c : Closer) : Bool :=
  !c.regularArmOrTopJamb || (75 ≤ c.shoeAdjust10ths && c.shoeAdjust10ths ≤ 225)

/-- 2.03 second paragraph: 50 % power increase over minimum, the shoe, a cover,
and a Norton model. -/
def closerParagraph2 (c : Closer) : Bool :=
  closerCommon c && 50 ≤ c.powerIncreasePct && shoeOk c && c.cover != .none && c.model != .other

/-! ### 2.04 Door openers -/

/-- "adjustable 0 to 30 seconds in 5 second increments". -/
def timerRange : List Nat := (List.range 7).map (· * 5)

/-- 2.04: the operator. -/
def operatorComplies (o : Operator) : Bool :=
  o.rackAndPinionCastAluminum && o.closingForceAdjustable && o.hydraulicSweepLatchValves &&
  o.conventionalUnlessMotor && o.openingForceSpeedAdjustable && o.hydraulicBackcheck &&
  o.onboardButtons == 2 && o.delaySwitches && o.spdtRelay && o.outputVolts == 24 &&
  500 ≤ o.outputMilliamps && o.vestibuleInput && o.smokeVentInput && o.selectorPositions == 3 &&
  o.ulListedAutoClosing && o.adaAndAnsiA117A156_19 && o.ulCulUl10CUl10B &&
  timerRange.all (o.timerSettings.contains ·) && o.closingForceLbf ≤ 15 &&
  o.restartsAtMaxOnReinit && o.revertsToOpenWhenInitiatedClosing && o.toggledHoldOpen &&
  o.integralObstructionDetection

/-! ### 2.05 Hinges and pivots -/

/-- "Three hinges per leaf to 7 foot, 6 inch in height. Add one hinge for each
additional 30 inches in height, or any fraction thereof." -/
def hingesRequired (heightIn : Nat) : Nat :=
  if heightIn ≤ 90 then 3 else 3 + (heightIn - 90 + 29) / 30

/-- Extra-heavy hinges on doors over 3'5" (41") wide or with panic hardware or
fire exit devices. -/
def extraHeavyRequired (d : Door) : Bool := 41 < d.widthIn || d.panicOrFireExit

/-- 2.05, all rules. -/
def hingesComply (d : Door) (h : Hinges) : Bool :=
  hingesRequired d.heightIn ≤ h.count &&
  (!extraHeavyRequired d || h.extraHeavy) &&
  (!d.outswingExterior || (h.nonFerrous && h.nonRemovablePins)) &&
  (!d.exteriorOrCorrosive || h.nonFerrous) &&
  h.shimsAndInstructions &&
  (!d.glassStorefront || h.intermediateJackPivot) &&
  (!(d.glassStorefront && d.highTraffic) || h.continuousGearHinge)

/-! ### 2.08 Stand-alone electronic locks -/

/-- 2.08, the lock itself. "up to 300 available codes" is read as a capacity of
at least 300; the cylinder is the standard 6-pin or an optional 6- or 7-pin IC
core. The remote release follows the second, stricter sentence ("All locks to
have standard key bypass and 2wire remote release"). -/
def electronicLockComplies (l : ElectronicLock) : Bool :=
  l.ansiA156_2Series4000Grade1 && l.fccCertified && l.ul10CPositivePressure &&
  3 ≤ l.fireRatingHours && l.adaTrim && l.deadlockingLatch && l.batteryDigital &&
  300 ≤ l.codes && 150 ≤ l.scheduledEvents && l.holidayScheduling && l.userLockout &&
  4 ≤ l.quickSchedules && l.ulListed && l.powerPack && l.batteries && l.keyOverride &&
  l.twoWireRemoteRelease && l.formCRelay && l.allMetalKeypad && l.keypadButtons == 12 &&
  l.programmableKeypadOrPC && l.ansiA115Prep && l.nonHanded && l.strikes &&
  (l.cylinderPins == 6 || (l.icCore && l.cylinderPins == 7)) &&
  (!l.exteriorOrWet || l.waterproofWP) && l.trilogyT3

/-- 2.08's first sentence on release: "key override or the optional 2-wire
remote release". -/
def releaseFirstSentence (l : ElectronicLock) : Bool := l.keyOverride || l.twoWireRemoteRelease

/-- 2.08's later sentence: "standard key bypass and 2wire remote release". -/
def releaseLaterSentence (l : ElectronicLock) : Bool := l.keyOverride && l.twoWireRemoteRelease

/-- The pins of an electronic lock's cylinder seen as a 2.01 core (2.01 reaches
"All locks, for whatever purpose or whatever application"). -/
def electronicAsCore (s : PinSpec) (l : ElectronicLock) : Bool := s.pins ≤ l.cylinderPins

/-! ### 2.09 and the 08800 panic/cylindrical paragraphs -/

/-- 2.09: grade 1 and matching the existing style in the facility. -/
def gradeComplies (ansiGrade : Nat) (matchesExistingStyle : Bool) : Bool :=
  ansiGrade == 1 && matchesExistingStyle

/-- 08800: the panic device series: "33 EO" for single store front doors,
"99 EO Rim" otherwise. -/
def panicSeries (singleStorefront : Bool) : Nat := if singleStorefront then 33 else 99

/-- Does a trim function use a cylinder? ("BE ... no cylinder used"; "NL ... Key
retracts latch bolt"; "DT" is a pull.) -/
def Trim.usesCylinder : Trim → Bool
  | .BE => false
  | .NL => true
  | .DT => false

/-- 08800: vertical rods on either exit device only after getting with project
management and the locksmith. -/
def verticalRodsOk (verticalRods conferred : Bool) : Bool := !verticalRods || conferred

/-- 08800: "All cylindrical hardware must have small format IC core capability." -/
def cylindricalOk (smallFormatIC : Bool) : Bool := smallFormatIC

/-- 08800: preferred (not required) vendors. -/
def Vendor.preferred : Vendor → Bool
  | .other => false
  | _ => true

/-- Which panic/cylindrical rules apply: only where printed (08800). -/
def panicRulesApply (s : PinSpec) : Bool := (sectionFacts s).panicAddendum

/-! ## 3. Statements and proofs -/

/-- **The two sections agree except on pins and the 08800 addendum.** -/
theorem sections_agree_except_pins :
    sectionFacts .seven = { sectionFacts .eight with pins := 7, panicAddendum := false } ∧
    (sectionFacts .seven).statedCombinations = (sectionFacts .eight).statedCombinations := by
  decide

/-- The 7-pin figure is five depths on seven pins. -/
theorem seven_pin_figure : 5 ^ 7 = (sectionFacts .seven).statedCombinations := by decide

/-- **The 8-pin figure is copied.** No number of depths on eight pins gives
78,125 combinations. -/
theorem eight_pin_figure_not_a_power (d : Nat) : d ^ 8 ≠ (sectionFacts .eight).statedCombinations := by
  show d ^ 8 ≠ 78125
  intro h
  by_cases hd : d ≤ 4
  · have : d ^ 8 ≤ 4 ^ 8 := Nat.pow_le_pow_left hd 8
    have : (4 : Nat) ^ 8 = 65536 := by decide
    omega
  · have : 5 ^ 8 ≤ d ^ 8 := Nat.pow_le_pow_left (by omega) 8
    have : (5 : Nat) ^ 8 = 390625 := by decide
    omega

/-- Five depths on eight pins give five times the stated figure. -/
theorem eight_pin_five_depths : 5 ^ 8 = 5 * (sectionFacts .eight).statedCombinations := by decide

/-- An 8-pin conforming core also conforms to the 7-pin section if its figure
is changed: the only differing requirement is the figure/pin count. -/
theorem eight_core_fits_seven_but_figure (c : Core) (h : coreComplies .eight c = true) :
    coreComplies .seven { c with figure := 7 } = true := by
  simp only [coreComplies, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at *
  simp only [PinSpec.pins, sectionFacts] at *
  refine ⟨⟨⟨⟨⟨⟨⟨trivial, h.1.1.1.1.1.1.2⟩, h.1.1.1.1.1.2⟩, h.1.1.1.1.2⟩, h.1.1.1.2⟩, by omega⟩, h.1.2⟩, h.2⟩

/-- A 7-pin core never conforms to the 8-pin section. -/
theorem seven_core_not_eight (c : Core) (h : c.figure = 7) : coreComplies .eight c = false := by
  simp [coreComplies, PinSpec.pins, h]

/-- The standard 6-pin cylinder of 2.08 fails 2.01 under either section. -/
theorem standard_cylinder_fails_2_01 (s : PinSpec) (l : ElectronicLock) (h : l.cylinderPins = 6) :
    electronicAsCore s l = false := by
  cases s <;> simp [electronicAsCore, PinSpec.pins, h]

/-- **Under 08700 only the optional 7-pin IC core lets 2.08 meet 2.01.** -/
theorem seven_pin_electronic_needs_ic_option (l : ElectronicLock)
    (h : electronicLockComplies l = true) (h2 : electronicAsCore .seven l = true) :
    l.icCore = true ∧ l.cylinderPins = 7 := by
  simp only [electronicLockComplies, electronicAsCore, Bool.and_eq_true, Bool.or_eq_true,
    beq_iff_eq, decide_eq_true_eq] at h h2
  simp only [PinSpec.pins] at h2
  rcases h.1.1.2 with h6 | h7
  · omega
  · exact h7

/-- **Under 08800 no lock 2.08 allows can meet 2.01** ("No approved equals"). -/
theorem eight_pin_electronic_lock_never_conforms (l : ElectronicLock)
    (h : electronicLockComplies l = true) : electronicAsCore .eight l = false := by
  simp only [electronicLockComplies, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq,
    decide_eq_true_eq] at h
  have : l.cylinderPins ≤ 7 := by rcases h.1.1.2 with h6 | h7 <;> omega
  simp only [electronicAsCore, decide_eq_false_iff_not]
  simp only [PinSpec.pins]
  omega

/-- A lock meeting every 2.08 requirement, with the optional 7-pin IC core. -/
def sampleLock : ElectronicLock :=
  { ansiA156_2Series4000Grade1 := true, fccCertified := true, ul10CPositivePressure := true,
    fireRatingHours := 3, adaTrim := true, deadlockingLatch := true, batteryDigital := true,
    codes := 300, scheduledEvents := 150, holidayScheduling := true, userLockout := true,
    quickSchedules := 4, ulListed := true, powerPack := true, batteries := true,
    keyOverride := true, twoWireRemoteRelease := true, formCRelay := true,
    allMetalKeypad := true, keypadButtons := 12, programmableKeypadOrPC := true,
    ansiA115Prep := true, nonHanded := true, strikes := true, cylinderPins := 7, icCore := true,
    exteriorOrWet := true, waterproofWP := true, trilogyT3 := true }

example : electronicLockComplies sampleLock = true ∧ electronicAsCore .seven sampleLock = true ∧
    electronicAsCore .eight sampleLock = false := by decide

/-- **2.08's two release sentences differ**: a lock with key override only
meets "or the optional" and fails "and". -/
theorem remote_release_optional_and_required :
    ∃ l : ElectronicLock, releaseFirstSentence l = true ∧ releaseLaterSentence l = false :=
  ⟨{ sampleLock with twoWireRemoteRelease := false }, by decide⟩

/-- The later sentence implies the first. -/
theorem later_release_implies_first (l : ElectronicLock) (h : releaseLaterSentence l = true) :
    releaseFirstSentence l = true := by
  simp only [releaseLaterSentence, releaseFirstSentence, Bool.and_eq_true, Bool.or_eq_true] at *
  exact Or.inl h.1

/-- A closer meeting the shared 2.03 requirements. -/
def baseCloser : Closer :=
  { rackAndPinion := true, castAluminumShell := true, surfaceMounted := true,
    projection16ths := 34, nonHanded := true, fluidAgents := true, lowestTempF := -40,
    springMin := 1, springMax := 4, powerIncreasePct := 0, sweepLatchValves := 2,
    hexKeyBackcheck := true, regularArmOrTopJamb := true, shoeAdjust10ths := 150,
    cover := .moldedResin, model := .norton8500A, ansiGrade := 1 }

/-- **The two 2.03 paragraphs differ** in both directions. -/
theorem closure_paragraphs_differ :
    (closerParagraph1 baseCloser = true ∧ closerParagraph2 baseCloser = false) ∧
    (closerParagraph1 { baseCloser with springMin := 3, springMax := 3, powerIncreasePct := 50 }
        = false ∧
     closerParagraph2 { baseCloser with springMin := 3, springMax := 3, powerIncreasePct := 50 }
        = true) := by decide

/-- A closer projecting 2-3/16" fails, at -30 °F fails. -/
example : closerCommon { baseCloser with projection16ths := 35 } = false := by decide
example : closerCommon { baseCloser with lowestTempF := -30 } = false := by decide

/-- The shoe band is 15 % ± 7.5 %. -/
theorem shoe_band (c : Closer) (h : c.regularArmOrTopJamb = true) :
    shoeOk c = true ↔ 75 ≤ c.shoeAdjust10ths ∧ c.shoeAdjust10ths ≤ 225 := by
  simp [shoeOk, h]

/-- The 2.04 timers have seven settings, 0 to 30 seconds. -/
theorem timer_settings : timerRange = [0, 5, 10, 15, 20, 25, 30] := by decide

/-- An operator closing at 16 lbf fails 2.04 whatever else it does. -/
theorem operator_force_cap (o : Operator) (h : 15 < o.closingForceLbf) :
    operatorComplies o = false := by
  have : decide (o.closingForceLbf ≤ 15) = false := by simp; omega
  simp [operatorComplies, this]

/-- Hinges required, worked: 7'0" and 7'6" doors take three; 7'7" and 10'0"
take four; 10'1" takes five. -/
example : hingesRequired 84 = 3 ∧ hingesRequired 90 = 3 ∧ hingesRequired 91 = 4 ∧
    hingesRequired 120 = 4 ∧ hingesRequired 121 = 5 := by decide

/-- Taller doors never need fewer hinges. -/
theorem hinges_monotone (a b : Nat) (h : a ≤ b) : hingesRequired a ≤ hingesRequired b := by
  unfold hingesRequired; split <;> split <;> omega

/-- Every door needs at least three hinges. -/
theorem at_least_three_hinges (h : Nat) : 3 ≤ hingesRequired h := by
  unfold hingesRequired; split <;> omega

/-- A plain 3'0" by 7'0" interior door. -/
def plainDoor : Door :=
  { heightIn := 84, widthIn := 36, panicOrFireExit := false, outswingExterior := false,
    exteriorOrCorrosive := false, glassStorefront := false, highTraffic := false }

/-- 3'5" wide is not "over 3 foot, 5 inch"; 3'6" is. -/
example : extraHeavyRequired { plainDoor with widthIn := 41 } = false ∧
    extraHeavyRequired { plainDoor with widthIn := 42 } = true := by decide

/-- **The continuous gear hinge fails the count.** A high-traffic glass
storefront leaf hung on its required continuous gear hinge (one hinge) fails
the three-per-leaf rule read literally. -/
theorem continuous_hinge_fails_count :
    hingesComply { plainDoor with glassStorefront := true, highTraffic := true }
      { count := 1, extraHeavy := false, nonFerrous := false, nonRemovablePins := false,
        shimsAndInstructions := true, intermediateJackPivot := true,
        continuousGearHinge := true } = false := by decide

/-- The panic rules exist only in 08800. -/
theorem panic_rules_only_eight : panicRulesApply .eight = true ∧ panicRulesApply .seven = false := by
  decide

/-- Only the Night Latch trim takes a cylinder (and so, under 2.02, an IC core). -/
theorem only_nl_uses_cylinder (t : Trim) : t.usesCylinder = true ↔ t = .NL := by
  cases t <;> decide

example : panicSeries true = 33 ∧ panicSeries false = 99 := by decide

/-- Part 1 compliance fails on any claimed extra cost. -/
theorem extra_cost_fails (w : HardwareWork) (h : 0 < w.extraCostClaimed) : workComplies w = false := by
  have : (w.extraCostClaimed == 0) = false := by simp; omega
  simp [workComplies, this]

/-- The control key must have exactly as many cuts as the master keys. -/
theorem control_key_cuts (k : KeySystem) (h : keyingComplies k = true) :
    k.controlKeyCuts = k.masterKeyCuts := by
  simp only [keyingComplies, Bool.and_eq_true, beq_iff_eq] at h
  exact h.1.1.1.2

/-! ### Citations -/

/-- The county provisions this file reads (both sections). -/
def countyCites : List (Nat × String) :=
  [(40, "Section_08700_Seven_(7)_Pin_Lock_Specification_And_Standards"),
   (40, "1.01_RELATED_DOCUMENTS"),
   (40, "1.02_SCOPE"),
   (40, "1.03_RELATED_WORK_DESCRIBED_ELSEWHERE"),
   (40, "1.04_WORK_INCLUDED"),
   (40, "2.01_CORES"),
   (40, "2.02_KEYING"),
   (40, "2.03_CLOSURE"),
   (40, "2.04_DOOR_OPENERS"),
   (40, "2.05_HINGES_AND_PIVOTS"),
   (40, "2.08_STAND_ALONE_ELECTRONICS_LOCKS"),
   (40, "2.09"),
   (40, "Section_08800_Eight_(8)_Pin_Lock_Specification_And_Standards"),
   (40, "*1.01_RELATED_DOCUMENTS"),
   (40, "*1.02_SCOPE"),
   (40, "*1.03_RELATED_WORK_DESCRIBED_ELSEWHERE"),
   (40, "*1.04_WORK_INCLUDED"),
   (40, "*2.01_CORES"),
   (40, "*2.02_KEYING"),
   (40, "*2.03_CLOSURE"),
   (40, "*2.04_DOOR_OPENERS"),
   (40, "*2.05_HINGES_AND_PIVOTS"),
   (40, "*2.08_STAND_ALONE_ELECTRONICS_LOCKS"),
   (40, "*2.09")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BuildingsSpecsLocks
