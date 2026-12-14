import TxLaw.Harris.Norm
import TxLaw.Harris.Rules.BuildingsFireAlarm
import TxLaw.Harris.Rules.BuildingsIntrusion
import TxLaw.Harris.Rules.BuildingsAutomationGeneral
import TxLaw.Harris.Rules.BuildingsAutomationSoftware
import TxLaw.Harris.Rules.BuildingsAutomationHardware

/-!
# Norms of shard S29

Chapter 40 (County Buildings and Improvements), the County's construction
specifications for its own buildings (Order of 2016):

* § 16720 Fire Alarm Systems, Part 2 devices 2.03–2.10 and Part 3 (3.01–3.03);
* § 16727 Security Monitoring System, 1.01 (added, see below) to 3.03;
* § 16727.01 Video Surveillance, Part 1;
* § 17903 DDC Automatic Temperature Controls / Energy Management System,
  1.01 (added) to 1.06, 2.01, 2.02, 3.01–3.03.

Most clauses are technical specifications (`standard`); imperative sentences
("Provide ...", "Install ...") are read as addressed to the Contractor
(`obligation`, `who := .inferred ctr`, with a gloss saying so).

Added under BRIEF § 7 (marked `external` in coverage): § 16727 1.01 and
§ 17903 1.01, which apply the Contract Documents and General Conditions to the
work of their section.

Findings recorded as `issues`:
* 16720 2.03 names a Firelite pull station while 1.3 requires each item to be
  a product of a single manufacturer communicating with a Bosch receiver.
* 16720 2.04 cites NFPA 90A for duct detectors and then NFPA 90 for their
  installation.
* 16720 2.05 allows 135 °F or 190 °F heat detectors without saying where each.
* 16720 2.07 "approximately three (3) flashes per second": no tolerance given.
* 16720 2.08 "ACC" is undefined; the low battery report goes to the "Harris
  County Central Station", elsewhere "Central Monitoring Station".
* 16720 2.09 and 3.01 "as specified" / "Division 16 sections" point to
  specifications not in the corpus; "jacked cable" is read "jacketed".
* 16720 3.02 "Testing: completion of system installation" lacks "After"; the
  City of Houston Fire Department witnesses the demonstration wherever the
  building is.
* 16720 3.03 warranty runs from the certified test "or" first beneficial use.
* 16727 1.02 requires all equipment to be Honeywell standard products; 2.04
  names a Lantronix communicator.
* 16727 1.05 names the Houston Police Department as AHJ for every County
  building; "installation the security system" lacks "of".
* 16727 1.06 cites "Section 01300", not in the corpus.
* 16727 2.01 "indicted" for "indicated"; 2.03 "Instant of Delay Zone" for
  "Instant or Delay"; 2.05 "nickel-cadium" for nickel-cadmium; 8 hours standby
  versus the fire alarm's 24 hours plus 5 minutes.
* 16727 2.02: the wiring-fault sentence announces "the following actions and
  indications" and lists none.
* 16727 3.01 lines 2 and 4 repeat 16720 3.01 lines 2 and 4 word for word
  (clusters D365, D366) but speak of "the fire alarm system" / "the system"
  inside the security specification: SameAs refused, formalized in full.
* 16727 3.03 guarantee runs from project completion as determined by the
  Architect, unlike the fire alarm warranty.
* 16727.01: "should monitored" (missing "be"), and "should" then "must be
  used": recommendation or requirement; whether every listed model must be
  used or each camera must be one of them.
* 17903 1.02 names no project after "for:"; 1.04 cites a "1.0 Point Summary
  Schedule attached as Addendum A" that is not in the data; 1.04 lists the
  Uniform Mechanical/Building/Plumbing Codes (stale names).
* 17903 1.05 starts the warranty at final acceptance, 1.06 at the notice of
  completion; 1.06 says the system is not complete until as-builts are
  approved, yet the notice can issue on a satisfactory acceptance test.
* 17903 1.06 states the 4 as-built sets twice (line 2, and line 16 inside the
  Project Engineering Manual list); "Project Engineering Handbook" vs
  "Project Engineering Manual".
* 17903 2.01: Netscape 5.5 vs "Only Internet Explorer 8.0"; server platforms
  NT/Solaris/Linux vs "Windows Server 2008 RS [R2] or Windows Server 2012";
  SSL encryption with "Hyper-Text Transfer Protocol (HTTP)"; line 17 "BAS
  Server Database" is a caption or a sixth component.
* 17903 2.02 cross-references "2.2 B thru 2.2 J", "2.2 D", "3.2 J" and
  "3.2 F" that do not exist as lettered; four colours vs 5.01's "one of five
  colors"; POP3 named as a sending server.
* 17903 3.01: the CPU speed figure is missing ("GHz, PIII"); NT/2000/XP/Red
  Hat/Solaris and IE 6.0 conflict with 2.01; SVGA 1024 × 768 cannot show the
  1920 × 1080 GUI of 2.02.
* 17903 3.02/3.03: BIBB tables printed flattened column by column (the
  reconstruction is a reading); shielded vs unshielded twisted pair for
  multiple vs single application controllers; battery backup of "flash" vs
  "RAM" memory; an unheaded BIBB table followed by the unitary router
  sentence with no list; triac outputs allowed on general purpose controllers
  and "NOT acceptable" on unitary controllers.
* 17903 3.03 near-duplicates D368–D372 (single vs multiple application
  controller paragraphs) differ as recorded.
-/

namespace TxLaw.Harris.Norms.S29

open TxLaw TxLaw.Rules TxLaw.Harris.Norm TxLaw.Harris.Rules

/-- The provisions of shard S29, as (chapter, anchor name). Generated by
`python3 -I tools/harris_shards.py . lean S29`; do not edit. Two `external`
provisions added in document order (BRIEF § 7): `***1.01_RELATED_DOCUMENTS`
(§ 16727) and `****1.01_RELATED_DOCUMENTS` (§ 17903). -/
def items : List (Nat × String) := [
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
  (40, "3.03_WARRANTY"),
  (40, "***1.01_RELATED_DOCUMENTS"),
  (40, "1.02_GENERAL_REQUIREMENTS"),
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
  (40, "****PART_1_-_GENERAL"),
  (40, "****1.01_RELATED_DOCUMENTS"),
  (40, "1.02_OVERVIEW"),
  (40, "1.03_INSTRUCTIONS_TO_BIDDERS"),
  (40, "1.04_SCOPE_OF_WORK"),
  (40, "1.05_GENERAL_CONDITIONS"),
  (40, "1.06_SUBMITTALS,_DOCUMENTATION,_ACCEPTANCE_AND_TRAINING"),
  (40, "2.01_SYSTEM_OVERVIEW"),
  (40, "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE"),
  (40, "3.01_BAS_SERVER_HARDWARE"),
  (40, "3.02_NETWORK_ROUTERS_AND_BRIDGES"),
  (40, "3.03_STANDALONE_CONTROLLERS")]

/-! ## Helpers -/

def s40 (name : String) (l : List Nat) : Src := src 40 name l

def ctr : Party := .role "Contractor"
def archi : Party := .role "Architect"
def operator : Party := .role "operator"
def basCtr : Party := .role "BAS contractor"
def ctlCtr : Party := .role "Controls Contractor"
def altVendor : Party := .role "Alternate vendor"

def fpm : UoM := .quot .foot .minute
def candela : UoM := .other "candela"
def kbps : UoM := .other "Kbps"
def ohm : UoM := .other "Ohm"
def mA : UoM := .other "mA"
def bit : UoM := .other "bit"

/-- A norm with the commonly used fields. -/
def nm (id : String) (k : Kind) (s : Src) (act : String) (who : Party := .unspecified)
    (whom : Option Party := none) (cond : List Cond := []) (except : List Cond := [])
    (vals : List Val := []) (timing : List Timing := []) (refs : List Ref := [])
    (model : List Lean.Name := []) (issues : List Issue := []) (gloss : String := "") : Norm :=
  { id := id, src := s, kind := k, who := who, whom := whom, act := act, cond := cond,
    except := except, vals := vals, timing := timing, refs := refs, model := model,
    issues := issues, gloss := gloss }

/-- An imperative sentence of a specification ("Provide ...", "Install ..."),
read as addressed to the Contractor. -/
def imp (id : String) (s : Src) (act : String) (cond : List Cond := []) (except : List Cond := [])
    (vals : List Val := []) (refs : List Ref := []) (model : List Lean.Name := [])
    (issues : List Issue := []) (gloss : String := "") : Norm :=
  { id := id, src := s, kind := .obligation, who := .inferred ctr, act := act, cond := cond,
    except := except, vals := vals, refs := refs, model := model, issues := issues,
    gloss := "imperative sentence of the specification; the Contractor is the addressee by context" ++
      (if gloss == "" then "" else "; " ++ gloss) }

def hist (name : String) (l : Nat) (sec : String) : Aside :=
  { src := s40 name [l], kind := .history, gloss := s!"(Order of 2016, § {sec})" }

def cap (name : String) (ls : List Nat) (g : String := "") : Aside :=
  { src := s40 name ls, kind := .caption, gloss := g }

/-! ## § 16720 Fire alarm systems: devices 2.03–2.10 -/

def fMS (l : List Nat) : Src := s40 "2.03_MANUAL_STATIONS" l
def fSD (l : List Nat) : Src := s40 "2.04_SMOKE_DETECTORS" l
def fHD (l : List Nat) : Src := s40 "2.05_HEAT_DETECTORS" l
def fCR (l : List Nat) : Src := s40 "2.06_CONTROL_RELAYS" l
def fHV (l : List Nat) : Src := s40 "2.07_ALARM_SPEAKER_HORNS/VISUAL_SIGNALS" l
def fSP (l : List Nat) : Src := s40 "2.08_STANDBY_POWER" l
def fWR (l : List Nat) : Src := s40 "2.09_WIRING_AND_RACEWAYS" l
def fSpare (l : List Nat) : Src := s40 "2.10_SPARE_PARTS" l
def fIn (l : List Nat) : Src := s40 "3.01_INSTALLATION" l
def fTD (l : List Nat) : Src := s40 "3.02_TESTING_AND_DEMONSTRATION" l
def fW (l : List Nat) : Src := s40 "3.03_WARRANTY" l

def fireDevices : List Norm := [
  -- 2.03
  nm "16720.2.03.type" .standard (fMS [1])
    "manual fire alarm pull stations are typical double action Firelite BG-10, semi-flush mounted and non-coded"
    (refs := [.ext "Firelite BG-10"])
    (model := [``BuildingsFireAlarm.ManualStation.complies, ``BuildingsFireAlarm.bosch_panel_firelite_stations_needs_exception])
    (issues := [.conflict (.county 40 "1.3_QUALITY_ASSURANCE" [3])
      "1.3 requires each item to be a product of a single manufacturer, unless specifically otherwise noted, communicating with the Bosch 6600 receiver; a Firelite station with a Bosch panel meets that only if this naming counts as 'specifically otherwise noted'"]),
  nm "16720.2.03.action" .standard (fMS [1])
    "the action of a manual station actuates a positive snap action switch to initiate the alarm and identify the source by means of an alphanumeric display"
    (model := [``BuildingsFireAlarm.ManualStation.complies]),
  nm "16720.2.03.reset" .standard (fMS [1])
    "the station remains actuated until reset by means of a common tool"
    (model := [``BuildingsFireAlarm.ManualStation.complies]),
  nm "16720.2.03.locks" .standard (fMS [1])
    "station locks are keyed alike to all fire alarm control cabinets, terminal cabinets and relay cabinets"
    (model := [``BuildingsFireAlarm.ManualStation.complies]),
  nm "16720.2.03.addr" .standard (fMS [1])
    "manual pull stations are point addressable and identifiable at the FACP and at the Harris County Central Monitoring Station"
    (model := [``BuildingsFireAlarm.ManualStation.complies]),
  -- 2.04
  nm "16720.2.04.finished" .standard (fSD [1])
    "smoke detectors installed in finished ceiling areas are semi-flush mounted ionized type detectors"
    (cond := [.fact "installed in a finished ceiling area"])
    (model := [``BuildingsFireAlarm.requiredSmokeType, ``BuildingsFireAlarm.SmokeDetector.complies]),
  nm "16720.2.04.unfinished" .standard (fSD [1])
    "smoke detectors installed in non-finished ceiling areas and in mechanical return air plenums are surface mounted ionization type detectors"
    (cond := [.fact "installed in a non-finished ceiling area or a mechanical return air plenum"])
    (model := [``BuildingsFireAlarm.requiredSmokeType, ``BuildingsFireAlarm.SmokeDetector.complies]),
  nm "16720.2.04.duct" .standard (fSD [1])
    "smoke detectors installed in building HVAC ventilation duct work are ionization type air duct detectors"
    (cond := [.fact "installed in building HVAC ventilation duct work"])
    (model := [``BuildingsFireAlarm.requiredSmokeType, ``BuildingsFireAlarm.SmokeDetector.complies]),
  nm "16720.2.04.ul268" .standard (fSD [1])
    "all smoke detectors meet the requirements of UL 268"
    (refs := [.ext "UL 268"]) (model := [``BuildingsFireAlarm.SmokeDetector.complies]),
  nm "16720.2.04.ion.principle" .standard (fSD [2])
    "surface and semi-flush mounted ionization detectors operate on the ionization principle, activated by the presence of combustion products"
    (model := [``BuildingsFireAlarm.SmokeDetector.complies]),
  nm "16720.2.04.ion.listed" .standard (fSD [2])
    "the detectors are listed by UL and approved by Factory Mutual (FM)"
    (refs := [.ext "UL listing", .ext "Factory Mutual (FM) approval"])
    (model := [``BuildingsFireAlarm.SmokeDetector.complies]),
  nm "16720.2.04.head" .standard (fSD [3])
    "the detector head is a plug-in unit containing dual ionization chambers, amplifier switching circuitry and an alarm indicator lamp; one chamber is for fire detection; the second functions as a reference to stabilize the chamber for changes in environmental temperature, humidity and pressure"
    (model := [``BuildingsFireAlarm.SmokeDetector.complies]),
  nm "16720.2.04.sensitivity" .standard (fSD [3])
    "detector sensitivity is checkable and adjustable"
    (model := [``BuildingsFireAlarm.SmokeDetector.complies]),
  nm "16720.2.04.base" .standard (fSD [4])
    "the detector base is either addressable or non-addressable according to the zone or the point to be identified"
    (model := [``BuildingsFireAlarm.baseOk]),
  nm "16720.2.04.base.addr" .standard (fSD [4])
    "addressable bases are used"
    (cond := [.fact "a single detector is used as a single identifiable zone point"])
    (model := [``BuildingsFireAlarm.baseOk]),
  nm "16720.2.04.base.nonaddr" .standard (fSD [4])
    "non-addressable detectors are used"
    (cond := [.fact "a group of detectors is identified as a zone"])
    (model := [``BuildingsFireAlarm.baseOk]),
  nm "16720.2.04.duct.principle" .standard (fSD [5])
    "ionization type air duct detectors operate on the ionization principle, activated by the presence of combustion products"
    (model := [``BuildingsFireAlarm.SmokeDetector.complies]),
  nm "16720.2.04.duct.listed" .standard (fSD [5])
    "air duct detectors are listed by UL and approved by FM specifically for use in air handling systems"
    (refs := [.ext "UL listing", .ext "Factory Mutual (FM) approval"])
    (model := [``BuildingsFireAlarm.SmokeDetector.complies]),
  nm "16720.2.04.duct.design" .standard (fSD [6])
    "air duct detectors are designed to detect invisible combustion products, fire and smoke in HVAC system ducts in compliance with NFPA 90A"
    (refs := [.ext "NFPA 90A"]) (model := [``BuildingsFireAlarm.SmokeDetector.complies]),
  nm "16720.2.04.duct.assembly" .standard (fSD [6])
    "air duct detectors consist of an ionization type detector and an air sampling assembly, the assembly consisting of a housing for sampling tubes that extend across the duct of the HVAC system"
    (model := [``BuildingsFireAlarm.SmokeDetector.complies]),
  nm "16720.2.04.duct.sampling" .standard (fSD [6])
    "while the fan is operating, a continuous cross sectional sampling of air from the duct flows through the ionization detector, after which the sampled air is returned to the duct"
    (cond := [.fact "the fan is operating"]),
  nm "16720.2.04.duct.head" .standard (fSD [7])
    "the unit uses a plug-in detector head located in the air sampling chamber, similar to that specified for surface and flush mounted ionization detectors"
    (refs := [.norm "16720.2.04.head"])
    (issues := [.ambiguous "refers to 'surface and flush mounted' ionization detectors; line 2 specifies 'surface and semi-flush mounted' ones"]),
  nm "16720.2.04.duct.velocity" .standard (fSD [8])
    "the sensitivity of the duct detector is independent of air velocity and remains uniform over the stated air velocity range"
    (vals := [⟨"air velocity range of uniform sensitivity", .between (qty 500 fpm) (qty 3100 fpm)⟩])
    (model := [``BuildingsFireAlarm.ductMinFpm, ``BuildingsFireAlarm.ductMaxFpm, ``BuildingsFireAlarm.duct_3000fpm_fails]),
  nm "16720.2.04.duct.check" .standard (fSD [8])
    "each duct detector includes a convenient means for checking the sensitivity under actual dynamic airflow conditions",
  imp "16720.2.04.duct.install" (fSD [9])
    "install the duct detector and sampling tube in compliance with NFPA 90 and the manufacturer's recommendations"
    (refs := [.ext "NFPA 90", .ext "manufacturer's recommendations"])
    (model := [``BuildingsFireAlarm.duct_detector_cites_two_documents])
    (issues := [.ambiguous "line 6 requires the duct detector to comply with NFPA 90A, line 9 its installation to comply with 'NFPA 90': two document names for one detector"]),
  -- 2.05
  nm "16720.2.05.rating" .standard (fHD [1])
    "heat detectors are 135 or 190 degree F rate compensated/fixed temperature type detectors"
    (vals := [⟨"fixed temperature rating", .oneOf [qty 135 .degF, qty 190 .degF]⟩])
    (model := [``BuildingsFireAlarm.HeatDetector.complies, ``BuildingsFireAlarm.heat_rating_two_values])
    (issues := [.gap "the text does not say where a 135 °F and where a 190 °F detector is required"]),
  nm "16720.2.05.restore" .standard (fHD [1])
    "detector elements are self-restoring after operation"
    (model := [``BuildingsFireAlarm.HeatDetector.complies]),
  -- 2.06
  nm "16720.2.06.provide" .standard (fCR [1])
    "auxiliary control relays are provided as required"
    (model := [``BuildingsFireAlarm.RelayUnit.complies])
    (issues := [.gap "'as required' does not say by what"]),
  nm "16720.2.06.terminals" .standard (fCR [1])
    "all external connections are made with UL approved terminal strips"
    (refs := [.ext "UL approval"]) (model := [``BuildingsFireAlarm.RelayUnit.complies]),
  nm "16720.2.06.cabinet" .standard (fCR [1])
    "the entire relay unit is housed in an approved cabinet, keyed alike to the FACP, and finished in factory approved enamel"
    (model := [``BuildingsFireAlarm.RelayUnit.complies]),
  -- 2.07
  nm "16720.2.07.horn" .standard (fHV [1])
    "alarm horns are flush mounted, UL listed re-entrant horns with a high efficiency diaphragm or compression driver"
    (refs := [.ext "UL listing"]) (model := [``BuildingsFireAlarm.Horn.complies]),
  nm "16720.2.07.horn.level" .standard (fHV [1])
    "sound level at rated output, measured at 4'-0\" on axis, with a 360 degree dispersion pattern"
    (vals := [⟨"sound level at rated output", .between (qty 90 .decibel) (qty 120 .decibel)⟩,
              ⟨"measuring distance on axis", .eq (qty 4 .foot)⟩,
              ⟨"dispersion pattern", .eq (qty 360 .degree)⟩])
    (model := [``BuildingsFireAlarm.hornMinDb, ``BuildingsFireAlarm.hornMaxDb, ``BuildingsFireAlarm.Horn.complies]),
  nm "16720.2.07.visual" .standard (fHV [2])
    "visual alarm signals consist of a flush mounted plate with a protruding clear lens and the word \"Fire\" visible from a minimum number of directions"
    (vals := [⟨"directions from which \"Fire\" is visible", .ge (qty 2 .count)⟩])
    (model := [``BuildingsFireAlarm.Strobe.complies]),
  nm "16720.2.07.flash" .standard (fHV [2])
    "the visual signal flashes at a rate of approximately three flashes per second"
    (vals := [⟨"flash rate (approximately)", .eq (qty 3 (.quot (.item "flash") .second))⟩])
    (model := [``BuildingsFireAlarm.Strobe.complies, ``BuildingsFireAlarm.strobe_exact_without_tolerance])
    (issues := [.gap "'approximately' gives no tolerance"]),
  nm "16720.2.07.lamp" .standard (fHV [2])
    "the visual signal uses a xenon lamp or other high intensity light source"
    (vals := [⟨"light output", .ge (qty 100 candela)⟩])
    (model := [``BuildingsFireAlarm.Strobe.complies]),
  nm "16720.2.07.combo" .standard (fHV [3])
    "combination alarm horn/visual signals are mounted flush to the wall and comply with the Americans With Disabilities Act"
    (refs := [.ext "Americans With Disabilities Act"]) (model := [``BuildingsFireAlarm.comboMountingOk]),
  imp "16720.2.07.coverage" (fHV [4])
    "provide a sufficient number of horns so that the audible signal can be heard throughout the building"
    (vals := [⟨"audible signal above ambient noise level", .ge (qty 15 .decibel)⟩])
    (model := [``BuildingsFireAlarm.audibleCoverage, ``BuildingsFireAlarm.horn_minimum_not_enough_in_loud_room]),
  -- 2.08
  nm "16720.2.08.standby" .standard (fSP [1])
    "standby power is provided from a charger/battery module within the fire alarm control panel, in accordance with NFPA 72A"
    (refs := [.ext "NFPA 72A"]) (model := [``BuildingsFireAlarm.StandbyPower.complies]),
  nm "16720.2.08.primary" .standard (fSP [1])
    "the primary power source to the FACP is a three-wire emergency power branch circuit"
    (vals := [⟨"wires of the emergency power branch circuit", .eq (qty 3 .count)⟩])
    (model := [``BuildingsFireAlarm.StandbyPower.complies]),
  nm "16720.2.08.battery" .standard (fSP [1])
    "the battery provides power for continuous operation in case of 120 volt power failures, and supports alarm operation at the end of that period"
    (cond := [.fact "a 120 volt power failure"])
    (vals := [⟨"continuous operation on battery", .ge (qty 24 .hour)⟩,
              ⟨"alarm operation at the end of the 24-hour period", .ge (qty 5 .minute)⟩,
              ⟨"normal supply voltage", .eq (qty 120 .volt)⟩])
    (model := [``BuildingsFireAlarm.standbyHoursRequired, ``BuildingsFireAlarm.alarmMinutesRequired, ``BuildingsFireAlarm.battery_minutes]),
  nm "16720.2.08.lowbatt.report" .standard (fSP [2])
    "the system can be configured to report a \"Low Battery\" message to Harris County Central Station when the secondary power source experiences an 85% depletion of its standby capacity"
    (cond := [.cmp "depletion of the secondary power source's standby capacity" (.ge (qty 85 .percent))])
    (model := [``BuildingsFireAlarm.lowBatteryReportable, ``BuildingsFireAlarm.lowBatteryDepletionPct, ``BuildingsFireAlarm.low_battery_threshold])
    (issues := [.ambiguous "'can be configured' states a capability, not a duty to configure the report",
                .ambiguous "'Harris County Central Station' here; elsewhere 'Harris County Central Monitoring Station'"]),
  nm "16720.2.08.lowbatt.display" .standard (fSP [2])
    "the system always displays a low battery condition on the ACC"
    (issues := [.gap "'ACC' is not defined"]),
  nm "16720.2.08.lowbatt.audible" .standard (fSP [2])
    "the system may be configured to provide an additional audible warning of low battery"
    (gloss := "a capability of the system"),
  -- 2.09
  nm "16720.2.09.line" .standard (fWR [1]) "line voltage wiring is as specified"
    (model := [``BuildingsFireAlarm.wiringOk])
    (issues := [.dangling "'as specified' names no specification; line voltage wiring is specified elsewhere (not in this section)"]),
  nm "16720.2.09.low" .standard (fWR [2])
    "low voltage wiring is copper plenum rated multi conductor jacketed cable approved for use in fire alarm systems"
    (model := [``BuildingsFireAlarm.wiringOk])
    (issues := [.typo "printed 'jacked cable', read 'jacketed cable'"]),
  nm "16720.2.09.raceways" .standard (fWR [3])
    "raceways for line voltage and low voltage wiring are as specified"
    (model := [``BuildingsFireAlarm.wiringOk])
    (issues := [.dangling "'as specified' names no specification"]),
  -- 2.10
  imp "16720.2.10.cabinet" (fSpare [1])
    "provide a wall mounted spare parts cabinet of code gauge steel, factory finished in red enamel, keyed like the FACP, located in the first floor mechanical room"
    (model := [``BuildingsFireAlarm.SpareCabinet.complies]),
  nm "16720.2.10.rods" .standard (fSpare [3, 4])
    "the cabinet contains spare break glass rods (if required)"
    (cond := [.fact "break glass rods are required"])
    (vals := [⟨"spare break glass rods", .eq (qty 4 .count)⟩])
    (model := [``BuildingsFireAlarm.SpareCabinet.complies, ``BuildingsFireAlarm.rods_only_if_required]),
  nm "16720.2.10.keys" .standard (fSpare [3, 5])
    "the cabinet contains spare system keys"
    (vals := [⟨"spare system keys", .eq (qty 2 .count)⟩])
    (model := [``BuildingsFireAlarm.SpareCabinet.complies]),
  nm "16720.2.10.fuses" .standard (fSpare [3, 6])
    "the cabinet contains spare fuses for each type used"
    (vals := [⟨"spare fuses per type used", .eq (qty 4 .count)⟩])
    (model := [``BuildingsFireAlarm.SpareCabinet.complies]),
  nm "16720.2.10.lamps" .standard (fSpare [3, 7])
    "the cabinet contains spare lamps for each type used"
    (vals := [⟨"spare lamps per type used", .eq (qty 4 .count)⟩])
    (model := [``BuildingsFireAlarm.SpareCabinet.complies])
]

/-! ## § 16720 Part 3: installation, testing, warranty -/

def div16 : Ref := .ext "applicable Division 16 sections of these specifications"

def fireExecution : List Norm := [
  imp "16720.3.01.install" (fIn [1])
    "provide and install the system and materials in accordance with the manufacturer's instructions, roughing in drawings, and details on the drawings"
    (refs := [.ext "manufacturer's instructions", .ext "roughing in drawings and details on the drawings"])
    (model := [``BuildingsFireAlarm.Installation.complies]),
  imp "16720.3.01.div16" (fIn [1])
    "install electrical work and use electrical products complying with the requirements of the applicable Division 16 sections of these specifications"
    (refs := [div16])
    (issues := [.dangling "'Division 16 sections of these specifications' are not identified in the corpus"]),
  imp "16720.3.01.ada" (fIn [1])
    "mount manual stations such that they comply with the Americans With Disabilities Act"
    (refs := [.ext "Americans With Disabilities Act"]) (model := [``BuildingsFireAlarm.Installation.complies]),
  imp "16720.3.01.wiring" (fIn [2])
    "provide and install wiring as specified for the fire alarm system"
    (model := [``BuildingsFireAlarm.Installation.complies]),
  imp "16720.3.01.raceway" (fIn [2])
    "install fire alarm system line voltage wiring in a suitable raceway",
  nm "16720.3.01.plenum" .standard (fIn [2])
    "low voltage wiring is plenum rated for use without conduits",
  imp "16720.3.01.stub" (fIn [2])
    "utilize conduit stub inside walls where indicated on the drawings"
    (cond := [.fact "indicated on the drawings"]),
  imp "16720.3.01.conceal" (fIn [2])
    "conceal fire alarm system conduit"
    (except := [.fact "in mechanical rooms", .fact "in areas where other conduit and piping are exposed"]),
  imp "16720.3.01.flex" (fIn [2])
    "fasten flexible conductors which bridge cabinets and doors neatly along the hinge side and protect them against abrasion; tie and support the conductors neatly",
  imp "16720.3.01.coding" (fIn [3])
    "number code each conductor appropriately for future identification and servicing of the system"
    (model := [``BuildingsFireAlarm.Installation.complies]),
  imp "16720.3.01.checkout" (fIn [4])
    "check wiring to ensure that it is in accordance with the system manufacturer's wiring diagrams and that the system is free of open circuits, short circuits and grounds"
    (refs := [.ext "system manufacturer's wiring diagrams"]) (model := [``BuildingsFireAlarm.Installation.complies]),
  nm "16720.3.01.jboxes" .standard (fIn [5])
    "all junction boxes are sprayed red and labeled \"Fire Alarm\""
    (model := [``BuildingsFireAlarm.Installation.complies]),
  nm "16720.3.01.colorcode" .standard (fIn [5])
    "the wiring color code is maintained throughout the installation",
  nm "16720.3.01.coordinate" .obligation (fIn [6])
    "closely coordinate installation of equipment and devices that pertain to other work in the contract with the appropriate subcontractors"
    (who := .inferred ctr) (issues := [.gap "passive voice: who coordinates is not stated; read as the Contractor, who installs the system"]),
  nm "16720.3.01.clean" .obligation (fIn [7])
    "clean all dirt and debris from the inside and the outside of the fire alarm equipment"
    (who := ctr) (timing := [.upon "completion of the installation"])
    (model := [``BuildingsFireAlarm.Installation.complies]),
  nm "16720.3.01.supervise" .obligation (fIn [8])
    "provide on-site supervision of the installation"
    (who := .role "manufacturer's authorized representative")
    (model := [``BuildingsFireAlarm.Installation.complies]),
  -- 3.02
  { imp "16720.3.02.test" (fTD [1])
    "after completion of system installation, perform final tests and adjustments on the system by specially trained personnel in the direct employ of the fire alarm system manufacturer"
    (cond := [.fact "system installation is complete"])
    (model := [``BuildingsFireAlarm.Testing.complies])
    (issues := [.typo "'Testing: completion of system installation' lacks 'After' (present in § 16727 3.02)"])
    with hence := ["16720.3.02.results"] },
  imp "16720.3.02.results" (fTD [1])
    "submit copies of certified test results to the Architect for review"
    (vals := [⟨"copies of certified test results", .eq (qty 4 .count)⟩])
    (model := [``BuildingsFireAlarm.copiesRequired, ``BuildingsFireAlarm.Testing.complies]),
  imp "16720.3.02.demo" (fTD [2])
    "perform a demonstration of the total system operation for Harris County, the Architect, and the City of Houston Fire Department by the specially trained personnel described in 3.02 Testing"
    (refs := [.norm "16720.3.02.test"])
    (model := [``BuildingsFireAlarm.Testing.complies, ``BuildingsFireAlarm.houston_fd_named_whatever_the_location])
    (issues := [.ambiguous "names the City of Houston Fire Department whatever the building's location, while 1.1 and 1.2 refer to 'the local Fire Marshal's Office'"]),
  nm "16720.3.02.nfpa72h" .standard (fTD [2])
    "the fire alarm system is fully tested in accordance with NFPA-72H"
    (refs := [.ext "NFPA-72H"]) (model := [``BuildingsFireAlarm.Testing.complies]),
  -- 3.03
  nm "16720.3.03.warranty" .obligation (fW [1])
    "warrant the completed fire alarm system wiring and equipment to be free from inherent mechanical and electrical defects"
    (who := ctr)
    (timing := [.anyOf [.through (qty 1 .year) "the date of the completed and certified test",
                        .through (qty 1 .year) "the date of first beneficial use"]])
    (model := [``BuildingsFireAlarm.warrantyEndA, ``BuildingsFireAlarm.warrantyEndB, ``BuildingsFireAlarm.warrantyCovers,
               ``BuildingsFireAlarm.warranty_readings_differ])
    (issues := [.ambiguous "the period runs from the certified test 'or' from first beneficial use; the text does not say which governs when they differ"])
]

def fireAsides : List Aside := [
  hist "2.03_MANUAL_STATIONS" 2 "16720(2.03)",
  hist "2.04_SMOKE_DETECTORS" 10 "16720(2.04)",
  hist "2.05_HEAT_DETECTORS" 2 "16720(2.05)",
  hist "2.06_CONTROL_RELAYS" 2 "16720(2.06)",
  hist "2.07_ALARM_SPEAKER_HORNS/VISUAL_SIGNALS" 5 "16720(2.07)",
  hist "2.08_STANDBY_POWER" 3 "16720(2.08)",
  hist "2.09_WIRING_AND_RACEWAYS" 4 "16720(2.09)",
  cap "2.10_SPARE_PARTS" [2] "Features:",
  hist "2.10_SPARE_PARTS" 8 "16720(2.10)",
  hist "3.01_INSTALLATION" 9 "16720(3.01)",
  hist "3.02_TESTING_AND_DEMONSTRATION" 3 "16720(3.02)",
  hist "3.03_WARRANTY" 2 "16720(3.03)"
]

/-! ## § 16727 Security monitoring system -/

def iRD (l : List Nat) : Src := s40 "***1.01_RELATED_DOCUMENTS" l
def iGR (l : List Nat) : Src := s40 "1.02_GENERAL_REQUIREMENTS" l
def iQR (l : List Nat) : Src := s40 "1.03_QUALITY_REQUIREMENTS" l
def iQI (l : List Nat) : Src := s40 "1.04_QUALIFICATIONS_OF_INSTALLER" l
def iPI (l : List Nat) : Src := s40 "1.05_PERMITS_AND_INSPECTIONS" l
def iMf (l : List Nat) : Src := s40 "1.06_MANUFACTURER" l
def iSh (l : List Nat) : Src := s40 "1.07_SHOP_DRAWINGS" l
def iG (l : List Nat) : Src := s40 "2.01_GENERAL" l
def iSO (l : List Nat) : Src := s40 "2.02_SYSTEM_OPERATION" l
def iCP (l : List Nat) : Src := s40 "2.03_CONTROL_PANEL" l
def iCm (l : List Nat) : Src := s40 "2.04_COMMUNICATOR" l
def iOF (l : List Nat) : Src := s40 "2.05_OTHER_FEATURES" l
def iRM (l : List Nat) : Src := s40 "2.06_REMOTE_\"MASTER\"_CONTROLLER" l
def iIP (l : List Nat) : Src := s40 "2.07_IP_COMMUNICATOR" l
def iID (l : List Nat) : Src := s40 "2.08_INTRUSION_DETECTOR" l
def iDS (l : List Nat) : Src := s40 "2.09_MAGNETIC_DOOR_SWITCHES" l
def iIn (l : List Nat) : Src := s40 "*3.01_INSTALLATION" l
def iTD (l : List Nat) : Src := s40 "*3.02_TESTING_AND_DEMONSTRATION" l
def iGu (l : List Nat) : Src := s40 "3.03_GUARANTEE" l

def contractDocs : Ref := .ext "Contract Documents, General Conditions for Building Construction and Related Work"

def intrusionGeneral : List Norm := [
  nm "16727.1.01.adopt" .adoption (iRD [1])
    "the Contract Documents, General Conditions for Building Construction and Related Work, apply to work specified in § 16727"
    (refs := [contractDocs])
    (issues := [.differs (.county 40 "1.01_RELATED_DOCUMENTS" [1]) "D053" "adds 'in this section'; the section is 16727, not 08700"]),
  nm "16727.1.02.supply" .obligation (iGR [1])
    "supply and install all components, interface and communications link devices (i.e. modems, repeaters, etc.) so as to form a complete and working Security Monitoring system"
    (who := ctr) (model := [``BuildingsIntrusion.System.complies]),
  nm "16727.1.02.compatible" .standard (iGR [1])
    "the system is totally compatible with and capable of communicating to the Harris County Central Monitoring System"
    (model := [``BuildingsIntrusion.System.complies]),
  nm "16727.1.02.describe" .scope (iGR [2])
    "the paragraphs that follow describe a monitoring and central station reporting system",
  nm "16727.1.02.codes" .standard (iGR [2])
    "the system is in full compliance with all applicable local and National codes"
    (refs := [.ext "applicable local and National codes"]),
  nm "16727.1.02.type" .standard (iGR [2])
    "the system is multiplexed, supervised, low voltage, solid state and modular"
    (model := [``BuildingsIntrusion.System.complies]),
  nm "16727.1.02.honeywell" .standard (iGR [2])
    "all equipment supplied is the standard products of Honeywell Intrusion System and approved for use as indicated"
    (refs := [.ext "Honeywell Intrusion System"])
    (model := [``BuildingsIntrusion.allHoneywell, ``BuildingsIntrusion.lantronix_communicator_not_honeywell])
    (issues := [.conflict (.county 40 "2.04_COMMUNICATOR" [1]) "2.04 requires a Lantronix communicator, which is not a Honeywell product",
                .conflict (.county 40 "1.06_MANUFACTURER" [1]) "1.06 lets equipment other than the control panel and control devices be substituted with written approval"]),
  nm "16727.1.03.ul" .standard (iQR [1])
    "all materials and equipment conform to the requirements of Underwriters Laboratories (UL) for security alarm systems of the type indicated"
    (refs := [.ext "Underwriters Laboratories (UL) requirements for security alarm systems"])
    (model := [``BuildingsIntrusion.Paperwork.complete]),
  nm "16727.1.03.proof" .obligation (iQR [1])
    "submit proof that the items furnished under this specification conform to the UL requirements"
    (who := ctr) (model := [``BuildingsIntrusion.Paperwork.complete]),
  nm "16727.1.03.evidence" .construction (iQR [1])
    "the UL label or seal, or listing in the UL Security Protection Equipment List, is accepted as evidence that the items conform to UL requirements"
    (refs := [.ext "UL Security Protection Equipment List"])
    (model := [``BuildingsIntrusion.ulShown])
    (issues := [.gap "the text does not say whether other proof may be accepted"]),
  nm "16727.1.04.firm" .eligibility (iQI [1])
    "the system is installed by an experienced firm regularly engaged in, and licensed by the State of Texas for, the installation of automatic security detection and alarm systems"
    (who := ctr) (model := [``BuildingsIntrusion.Installer.qualified]),
  nm "16727.1.04.ahj" .record (iQI [1])
    "the Texas Department of Public Safety (DPS) is the Authority Having Jurisdiction (AHJ) over security alarm licensure"
    (who := .outside "Texas Department of Public Safety (DPS)"),
  nm "16727.1.04.techs" .eligibility (iQI [1])
    "installation technicians employed by the contractor are also appropriately licensed by the DPS"
    (who := .role "installation technician employed by the contractor")
    (model := [``BuildingsIntrusion.Installer.qualified]),
  nm "16727.1.04.address" .record (iQI (lns 2 6))
    "Texas Department of Public Safety, Private Security Bureau, 5805 North Lamar Blvd., Austin, Texas 78752-4422, (512) 424-7710"
    (who := .outside "Texas Department of Public Safety, Private Security Bureau"),
  nm "16727.1.05.permits" .obligation (iPI [1])
    "provide all required permits for the installation of the security system"
    (who := ctr)
    (issues := [.typo "printed 'the installation the security system', missing 'of'"]),
  nm "16727.1.05.ahj" .record (iPI [1])
    "the Houston Police Department (HPD), Burglary and Theft Division, Alarm Detail is the AHJ for security alarm installations"
    (who := .outside "Houston Police Department, Burglary and Theft Division, Alarm Detail")
    (model := [``BuildingsIntrusion.county_building_outside_ch9])
    (issues := [.ambiguous "names HPD as AHJ even for a County building outside the City of Houston; the County's own alarm permit rules do not apply to County-occupied premises"]),
  nm "16727.1.05.inspections" .obligation (iPI [2])
    "coordinate and obtain all inspections required by the HPD as necessary for the approval of the system, including but not limited to demonstrations of the system's functionality"
    (who := ctr),
  nm "16727.1.05.certify" .standard (iPI [2])
    "the inspections result in the certification of the system as a whole",
  nm "16727.1.05.address" .record (iPI (lns 3 8))
    "Houston Police Department, Burglary and Theft Division, Alarm Detail, 1200 Travis, Houston, Texas 77002, (713) 308-1400"
    (who := .outside "Houston Police Department, Burglary and Theft Division, Alarm Detail"),
  nm "16727.1.06.desired" .construction (iMf [1])
    "the equipment specified constitutes the type of operation, features, appearance, and quality of construction and design desired",
  nm "16727.1.06.honeywell" .standard (iMf [1])
    "the control panel and control devices are as manufactured by Honeywell to match and interface with Harris County's central station"
    (model := [``BuildingsIntrusion.substitutionOk, ``BuildingsIntrusion.control_panel_no_substitute]),
  nm "16727.1.06.other" .standard (iMf [1])
    "other equipment and devices are as specified in this section"
    (model := [``BuildingsIntrusion.substitutionOk]),
  nm "16727.1.06.substitutes" .exemption (iMf [1])
    "a substitute for other equipment and devices may be used with written approval in accordance with Section 01300"
    (cond := [.fact "written approval in accordance with Section 01300",
              .fact "the substitute item complies in all respects with the operational requirements of the plans, specifications and features of the equipment specified"])
    (refs := [.ext "Section 01300", .norm "16727.1.06.other"])
    (model := [``BuildingsIntrusion.substitutionOk])
    (issues := [.dangling "Section 01300 is not in the corpus"]),
  nm "16727.1.07.wiring" .obligation (iSh [1])
    "submit with the equipment shop drawings a complete and comprehensive point to point wiring diagram showing all system equipment and wiring terminations as well as wiring routing and size"
    (who := .role "equipment supplier") (model := [``BuildingsIntrusion.Paperwork.complete]),
  imp "16727.2.01.products" (iG [1])
    "provide the required security system products in the sizes and capacities indicated, complying with the manufacturer's published product information of standard materials and components, designed and constructed for the applications indicated"
    (refs := [.ext "manufacturer's published product information"])
    (issues := [.typo "printed 'indicted', read 'indicated'"])
]

def intrusionProducts : List Norm := [
  nm "16727.2.02.type" .standard (iSO [1])
    "the system is low voltage, supervised power limited, and functions as follows"
    (model := [``BuildingsIntrusion.System.complies]),
  nm "16727.2.02.alarm.origin" .standard (iSO [2, 3])
    "initiation of an alarm from any monitored door or area causes indication at the arming station of the origin of the alarm via the alarm display"
    (cond := [.fact "an alarm is initiated from a monitored door or area"])
    (model := [``BuildingsIntrusion.AlarmResponse.complies]),
  nm "16727.2.02.alarm.delay" .standard (iSO [2, 4])
    "initiation of an alarm starts an adjustable time delay cycle"
    (cond := [.fact "an alarm is initiated from a monitored door or area"])
    (model := [``BuildingsIntrusion.AlarmResponse.complies]),
  nm "16727.2.02.alarm.audible" .standard (iSO [2, 5])
    "all audible signals are activated upon expiration of the time delay"
    (cond := [.fact "an alarm is initiated from a monitored door or area"])
    (timing := [.upon "expiration of the time delay"])
    (model := [``BuildingsIntrusion.AlarmResponse.complies]),
  nm "16727.2.02.fault" .standard (iSO [6])
    "occurrence of a fault in wiring on any supervised circuit within the system results in \"the following actions and indications\""
    (cond := [.fact "a fault in wiring on a supervised circuit"])
    (model := [``BuildingsIntrusion.wiringFaultActions, ``BuildingsIntrusion.wiring_fault_response_empty])
    (issues := [.gap "no actions or indications follow; the next sentence concerns night-set intrusion alarms"]),
  nm "16727.2.02.nightset" .standard (iSO [7])
    "activation of alarms from any security intrusion device while in the night set condition causes an intrusion signal to be transmitted to the Harris County central station and local security signals to sound"
    (cond := [.fact "the system is in the night set condition"])
    (model := [``BuildingsIntrusion.nightSetOk]),
  nm "16727.2.03.panel" .standard (iCP [1])
    "each control panel is a Vista UL listed Turbo Series model V128BPTSIA with separate protection zones to detect and respond to intrusion and system status conditions"
    (vals := [⟨"separate protection zones", .eq (qty 128 .count)⟩])
    (refs := [.ext "Honeywell Vista Turbo Series V128BPTSIA"])
    (model := [``BuildingsIntrusion.ControlPanel.complies]),
  nm "16727.2.03.program" .standard (iCP [1])
    "each zone is programmed individually with options to custom fit the system to a particular installation"
    (model := [``BuildingsIntrusion.ControlPanel.complies]),
  nm "16727.2.03.options" .standard (iCP (lns 1 10))
    "optional zone programming responses include: alarm and/or; instant or delay zone; interior or perimeter zone; 24-hour or controlled (burglary) zone; sub-zone control (independent zone control); shunt and/or priority zone; silent, steady or pulsed alarm output; local and/or reporting zone; command module keypad custom display"
    (model := [``BuildingsIntrusion.zoneOptionsRequired, ``BuildingsIntrusion.nine_zone_options])
    (issues := [.typo "printed 'Instant of Delay Zone', read 'Instant or Delay Zone'"]),
  nm "16727.2.04.model" .standard (iCm [1])
    "the communicator is Lantronix model UDS1100 (POE), for sending system status reports to the central station IP Receiver software"
    (refs := [.ext "Lantronix UDS1100 (POE)"])
    (model := [``BuildingsIntrusion.Communicator.complies, ``BuildingsIntrusion.lantronix_communicator_not_honeywell])
    (issues := [.conflict (.county 40 "1.02_GENERAL_REQUIREMENTS" [2]) "1.02 requires all equipment to be standard Honeywell products"]),
  nm "16727.2.04.formats" .standard (iCm [1])
    "the communicator is programmable for RS232 and RS485 transmitting formats"
    (model := [``BuildingsIntrusion.Communicator.complies]),
  nm "16727.2.04.rj45" .standard (iCm [1])
    "the unit connects to an RJ45 jack for LAN signaling"
    (model := [``BuildingsIntrusion.Communicator.complies]),
  imp "16727.2.05.emi" (iOF [1])
    "provide protection from electromagnetic interference generally caused by lightning"
    (model := [``BuildingsIntrusion.Features.complies]),
  nm "16727.2.05.enclosure" .standard (iOF [2])
    "the enclosure is surface mounted, 16\" x 16\" x 3-1/2\" deep, constructed of steel with integral lock and key"
    (vals := [⟨"enclosure width", .eq (qty 16 .inch)⟩, ⟨"enclosure height", .eq (qty 16 .inch)⟩,
              ⟨"enclosure depth", .eq (.frac 7 2 .inch)⟩, ⟨"steel gauge", .eq (qty 18 .gauge)⟩])
    (model := [``BuildingsIntrusion.enclosureSixteenths, ``BuildingsIntrusion.steelGaugeRequired, ``BuildingsIntrusion.Features.complies]),
  imp "16727.2.05.leds" (iOF [3])
    "provide one yellow LED indicating the status (on/off) of the battery charging circuit and one red LED indicating the condition of battery voltage (okay/not okay)"
    (model := [``BuildingsIntrusion.Features.complies]),
  imp "16727.2.05.breakers" (iOF [4])
    "provide self resetting thermal circuit breakers to protect the battery circuit from shorts"
    (vals := [⟨"self resetting thermal circuit breakers", .eq (qty 2 .count)⟩])
    (model := [``BuildingsIntrusion.Features.complies]),
  imp "16727.2.05.battery" (iOF [5])
    "provide a lead-acid or nickel-cadmium rechargeable battery and automatic charging circuit within the control panel enclosure"
    (model := [``BuildingsIntrusion.Features.complies, ``BuildingsIntrusion.lithium_fails])
    (issues := [.typo "printed 'nickel-cadium', read 'nickel-cadmium'"]),
  nm "16727.2.05.standby" .standard (iOF [5])
    "batteries are sized as required to provide system operation upon loss of normal power"
    (cond := [.fact "loss of normal power"])
    (vals := [⟨"system operation on battery", .ge (qty 8 .hour)⟩])
    (model := [``BuildingsIntrusion.standbyHoursRequired, ``BuildingsIntrusion.security_standby_third_of_fire])
    (issues := [.conflict (.county 40 "2.08_STANDBY_POWER" [1]) "the fire alarm standby is 24 hours plus 5 minutes of alarm; the security system's is 8 hours"]),
  nm "16727.2.06.keypad" .standard (iRM [1])
    "the remote \"Master\" controller is a Honeywell model 6160 Deluxe Keypad or equal with back lighted alpha/numeric display, command and function keys, and built in pre-warning tone and alarm audible"
    (vals := [⟨"display characters", .eq (qty 32 (.item "character"))⟩])
    (refs := [.ext "Honeywell 6160 Deluxe Keypad"])
    (model := [``BuildingsIntrusion.Keypad.complies]),
  nm "16727.2.06.functions" .standard (iRM [1])
    "the digital keypad arms/disarms controlled zones, annunciates system status, initiates system tests, and controls other functions of the main control panel"
    (model := [``BuildingsIntrusion.Keypad.complies]),
  nm "16727.2.07.model" .standard (iIP [1])
    "the internet protocol communicator is Honeywell model 7847i-E, for arming and disarming functions of a zone"
    (refs := [.ext "Honeywell 7847i-E"]) (model := [``BuildingsIntrusion.ipCommunicatorOk]),
  nm "16727.2.07.compass" .standard (iIP [1])
    "the unit is installed and configured within the central station Compass software"
    (model := [``BuildingsIntrusion.ipCommunicatorOk]),
  nm "16727.2.08.pir" .standard (iID [1])
    "the intrusion detector is passive infrared type, Honeywell IS2500 SN or equal, with selectable Barrier/Broad coverage feature"
    (refs := [.ext "Honeywell IS2500 SN"]) (model := [``BuildingsIntrusion.Detector.complies]),
  nm "16727.2.08.longrange" .standard (iID [1])
    "long range detectors have an optional module for Long Range/Trap coverage"
    (model := [``BuildingsIntrusion.Detector.complies]),
  nm "16727.2.08.install" .standard (iID [1])
    "the detector is installed complete, with mounting hardware and accessories as indicated or required"
    (model := [``BuildingsIntrusion.Detector.complies]),
  imp "16727.2.09.concealed" (iDS [2])
    "furnish and install concealed magnetic door switches suitable for use in the specified door types"
    (vals := [⟨"gap", .eq (.frac 1 2 .inch)⟩])
    (model := [``BuildingsIntrusion.DoorSwitch.complies]),
  nm "16727.2.09.concealed.model" .standard (iDS [2])
    "concealed switches are as manufactured by Honeywell, model 5899 or equal, mounted in the top of the door jamb on the strike side"
    (refs := [.ext "Honeywell 5899"])
    (model := [``BuildingsIntrusion.DoorSwitch.complies, ``BuildingsIntrusion.door_switch_mounting])
    (issues := [.ambiguous "the same model 5899 is named for concealed and for surface mounted switches"]),
  imp "16727.2.09.surface" (iDS [4])
    "furnish and install surface mounted magnetic door switches suitable for use with the specified door types"
    (cond := [.fact "indicated on the construction plans"])
    (model := [``BuildingsIntrusion.DoorSwitch.complies]),
  nm "16727.2.09.surface.model" .standard (iDS [4])
    "surface mounted switches are as manufactured by Honeywell, model 5899 or equal, mounted at the top of the door jamb on the strike side"
    (refs := [.ext "Honeywell 5899"]) (model := [``BuildingsIntrusion.DoorSwitch.complies])
]

def samAsRefused : Issue :=
  .ambiguous "word for word the same as § 16720 3.01 (dedup cluster), but here inside the security monitoring specification: SameAs refused because 'the system' / 'the fire alarm system' has a different referent in this section"

def intrusionExecution : List Norm := [
  imp "16727.3.01.install" (iIn [1])
    "install the system and materials in accordance with the manufacturer's instructions, roughing in drawings, and the plans and specifications"
    (refs := [.ext "manufacturer's instructions", .ext "roughing in drawings", .ext "plans and specifications"])
    (model := [``BuildingsIntrusion.Installation.complies])
    (gloss := "compare (40, 3.01_INSTALLATION) line 1: § 16720 says 'Provide and install' and 'details on the drawings'; here 'Install' and 'the plans and specifications'"),
  imp "16727.3.01.div16" (iIn [1])
    "install electrical work and use electrical products complying with the requirements of the applicable Division 16 sections of these specifications"
    (refs := [div16])
    (issues := [.dangling "'Division 16 sections of these specifications' are not identified in the corpus"]),
  nm "16727.3.01.keypad" .standard (iIn [1])
    "keypad controllers are mounted above finished floor"
    (who := ctr) (vals := [⟨"keypad mounting height above finished floor", .eq (qty 54 .inch)⟩])
    (model := [``BuildingsIntrusion.keypadMountingInches, ``BuildingsIntrusion.Keypad.complies]),
  imp "16727.3.01.wiring" (iIn [2])
    "provide and install wiring as specified for the fire alarm system; install fire alarm system line voltage wiring in a suitable raceway"
    (model := [``BuildingsIntrusion.literalWiringDuty, ``BuildingsIntrusion.intendedWiringDuty,
               ``BuildingsIntrusion.wiring_paragraph_names_fire_alarm])
    (issues := [samAsRefused,
                .ambiguous "the paragraph names the fire alarm system; read literally it imposes no wiring duty on the security system, read as intended it governs the security system wiring"]),
  nm "16727.3.01.plenum" .standard (iIn [2])
    "low voltage wiring is plenum rated for use without conduits"
    (model := [``BuildingsIntrusion.Wiring.ok]) (issues := [samAsRefused]),
  imp "16727.3.01.stub" (iIn [2])
    "utilize conduit stub inside walls where indicated on the drawings"
    (cond := [.fact "indicated on the drawings"]) (issues := [samAsRefused]),
  imp "16727.3.01.conceal" (iIn [2])
    "conceal fire alarm system conduit"
    (except := [.fact "in mechanical rooms", .fact "in areas where other conduit and piping are exposed"])
    (issues := [samAsRefused]),
  imp "16727.3.01.flex" (iIn [2])
    "fasten flexible conductors which bridge cabinets and doors neatly along the hinge side and protect them against abrasion; tie and support the conductors neatly"
    (issues := [samAsRefused]),
  imp "16727.3.01.coding" (iIn [3])
    "number code each conductor appropriately for future identification and servicing of the system"
    (model := [``BuildingsIntrusion.Installation.complies]),
  imp "16727.3.01.checkout" (iIn [4])
    "check wiring to ensure that it is in accordance with the system manufacturer's wiring diagrams and that the system is free of open circuits, short circuits and grounds"
    (refs := [.ext "system manufacturer's wiring diagrams"])
    (model := [``BuildingsIntrusion.Installation.complies]) (issues := [samAsRefused]),
  imp "16727.3.02.test" (iTD [1])
    "after completion of system installation, perform final tests and adjustments on the system by specially trained personnel in the direct employ of the security system supplier"
    (cond := [.fact "system installation is complete"])
    (model := [``BuildingsIntrusion.testingOk])
    (gloss := "compare (40, 3.02_TESTING_AND_DEMONSTRATION) line 1: § 16720 requires the fire alarm system manufacturer's personnel and 4 copies of certified results to the Architect; here the security system supplier's personnel and no results"),
  imp "16727.3.02.demo" (iTD [2])
    "perform a demonstration of system operation for County personnel by the specially trained personnel described in 3.02 Testing"
    (refs := [.norm "16727.3.02.test"]) (model := [``BuildingsIntrusion.testingOk]),
  nm "16727.3.03.guarantee" .obligation (iGu [1])
    "guarantee all work, new materials and new equipment"
    (who := .inferred ctr)
    (timing := [.through (qty 1 .year) "the date of project completion as determined by the Architect"])
    (model := [``BuildingsIntrusion.guaranteeDays, ``BuildingsIntrusion.covered, ``BuildingsIntrusion.two_warranties_differ])
    (issues := [.conflict (.county 40 "3.03_WARRANTY" [1]) "the fire alarm warranty runs from the certified test or first beneficial use; the same building's two alarm warranties can end on different days",
                .gap "passive voice: the guarantor is not named; read as the Contractor from the last sentence"]),
  nm "16727.3.03.nocost" .obligation (iGu [1])
    "the guarantee includes all labor and materials required for maintenance, replacement, modifications, etc. at no cost to Harris County during the period of the guarantee"
    (who := ctr) (model := [``BuildingsIntrusion.countyCost, ``BuildingsIntrusion.county_pays_nothing_if_covered]),
  nm "16727.3.03.existing" .obligation (iGu [1])
    "existing equipment must be operating at the time of project completion as it was prior to start of construction"
    (who := .inferred ctr) (model := [``BuildingsIntrusion.existingRestored])
    (issues := [.gap "passive voice: who must ensure existing equipment operates is not stated; read as the Contractor, named in the next sentence"]),
  nm "16727.3.03.existing.exempt" .exemption (iGu [1])
    "the Contractor is not required to guarantee existing devices or wiring"
    (who := ctr)
    (except := [.fact "their failure is caused by the Contractor's installation or the new equipment"])
    (refs := [.norm "16727.3.03.guarantee"])
    (model := [``BuildingsIntrusion.covered, ``BuildingsIntrusion.existing_devices_only_if_caused])
]

def intrusionAsides : List Aside := [
  hist "***1.01_RELATED_DOCUMENTS" 2 "16727(1.01)",
  hist "1.02_GENERAL_REQUIREMENTS" 3 "16727(1.02)",
  hist "1.03_QUALITY_REQUIREMENTS" 2 "16727(1.03)",
  hist "1.04_QUALIFICATIONS_OF_INSTALLER" 7 "16727(1.04)",
  hist "1.05_PERMITS_AND_INSPECTIONS" 9 "16727(1.05)",
  hist "1.06_MANUFACTURER" 2 "16727(1.06)",
  hist "1.07_SHOP_DRAWINGS" 2 "16727(1.07)",
  hist "2.01_GENERAL" 2 "16727(2.01)",
  hist "2.02_SYSTEM_OPERATION" 8 "16727(2.02)",
  hist "2.03_CONTROL_PANEL" 11 "16727(2.03)",
  hist "2.04_COMMUNICATOR" 2 "16727(2.04)",
  hist "2.05_OTHER_FEATURES" 6 "16727(2.05)",
  hist "2.06_REMOTE_\"MASTER\"_CONTROLLER" 2 "16727(2.06)",
  hist "2.07_IP_COMMUNICATOR" 2 "16727(2.07)",
  hist "2.08_INTRUSION_DETECTOR" 2 "16727(2.08)",
  cap "2.09_MAGNETIC_DOOR_SWITCHES" [1] "Concealed mounted",
  cap "2.09_MAGNETIC_DOOR_SWITCHES" [3] "Surfaced Mounted",
  hist "2.09_MAGNETIC_DOOR_SWITCHES" 5 "16727(2.09)",
  hist "*3.01_INSTALLATION" 5 "16727(3.01)",
  hist "*3.02_TESTING_AND_DEMONSTRATION" 3 "16727(3.02)",
  hist "3.03_GUARANTEE" 2 "16727(3.03)"
]

/-! ## § 16727.01 Video surveillance -/

def vP (l : List Nat) : Src := s40 "****PART_1_-_GENERAL" l

def video : List Norm := [
  nm "16727.01.entrances" .recommendation (vP [1])
    "all building entrances should be monitored by digital, event actuated cameras with date time stamp and digital recording"
    (cond := [.fact "CCTV monitoring is included in the scope of design"])
    (refs := [.ext "Video Insight monitoring"])
    (model := [``BuildingsAutomationGeneral.surveillanceComplies, ``BuildingsAutomationGeneral.EntranceCamera.complies,
               ``BuildingsAutomationGeneral.no_cctv_no_requirement])
    (issues := [.typo "printed 'should monitored', missing 'be'",
                .ambiguous "'should' is advisory, but the next sentence says the listed cameras 'must be used' and the rules block reads the entrance coverage as required"]),
  nm "16727.01.models" .standard (vP (lns 2 7))
    "cameras are of the listed models: Panasonic WVSF135; Panasonic WV-SFN531; Panasonic WVSF138; Panasonic WV-SFN631L; Panasonic WVSW598"
    (cond := [.fact "CCTV monitoring is included in the scope of design"])
    (refs := [.ext "Panasonic camera models"])
    (model := [``BuildingsAutomationGeneral.Camera.allowed, ``BuildingsAutomationGeneral.other_model_fails])
    (issues := [.ambiguous "'a list of camera models that must be used' may mean every camera is one of the listed models, or that each listed model must be used"]),
  nm "16727.01.variants" .standard (vP [4, 5, 6])
    "where utilized outdoor or vandal resistant, the variant models are used: WV-SFV531 for WV-SFN531; WVSW158 for WVSF138; WV-SFV631 for WV-SFN631L"
    (cond := [.fact "CCTV monitoring is included in the scope of design",
              .fact "the camera is utilized outdoor or is vandal resistant"])
    (model := [``BuildingsAutomationGeneral.Camera.allowed, ``BuildingsAutomationGeneral.variant_exclusive])
]

def videoAsides : List Aside := [hist "****PART_1_-_GENERAL" 8 "16727.01"]

/-! ## § 17903 Part 1: building automation system, general -/

def bRD (l : List Nat) : Src := s40 "****1.01_RELATED_DOCUMENTS" l
def bOv (l : List Nat) : Src := s40 "1.02_OVERVIEW" l
def bIB (l : List Nat) : Src := s40 "1.03_INSTRUCTIONS_TO_BIDDERS" l
def bSW (l : List Nat) : Src := s40 "1.04_SCOPE_OF_WORK" l
def bGC (l : List Nat) : Src := s40 "1.05_GENERAL_CONDITIONS" l
def bSu (l : List Nat) : Src := s40 "1.06_SUBMITTALS,_DOCUMENTATION,_ACCEPTANCE_AND_TRAINING" l

def basPart1a : List Norm := [
  nm "17903.1.01.adopt" .adoption (bRD [1])
    "the Contract Documents, General Conditions for Building Construction and Related Work, apply to work specified by § 17903"
    (refs := [contractDocs])
    (issues := [.differs (.county 40 "1.01_RELATED_DOCUMENTS" [1]) "D053" "adds 'by this section'; the section is 17903, not 08700"]),
  nm "17903.1.02.doc" .record (bOv [1])
    "this document contains the specification and input/output summaries for a Building Automation System (BAS)"
    (issues := [.gap "the sentence ends 'for:' and names no building or project"]),
  nm "17903.1.02.provide" .standard (bOv [2])
    "the system provides the Direct Digital Control (DDC), Energy Management and Building Automation System (BAS) for the air conditioning, heating and ventilating systems"
    (model := [``BuildingsAutomationGeneral.Overview.complies]),
  nm "17903.1.02.interface" .standard (bOv [2])
    "the system interfaces with other microprocessor based building subsystems as shown on the drawings and as specified"
    (model := [``BuildingsAutomationGeneral.Overview.complies]),
  nm "17903.1.03.webview" .standard (bIB [1])
    "the system specified is WebView, manufactured by Reliable Controls"
    (refs := [.ext "Reliable Controls WebView"]) (model := [``BuildingsAutomationGeneral.bidAcceptable]),
  nm "17903.1.03.base" .record (bIB [2])
    "Base Bid: Reliable Controls (installed by Unify Energy Solutions)"
    (model := [``BuildingsAutomationGeneral.bidAcceptable]),
  nm "17903.1.03.alt.ok" .eligibility (bIB [3])
    "alternate systems are acceptable"
    (who := .role "Alternate system")
    (cond := [.fact "the alternate complies with the native BACnet architecture",
              .fact "the alternate complies with the web browser access described in the specification",
              .fact "the alternate complies with the I/O Points Schedule"])
    (model := [``BuildingsAutomationGeneral.AlternateSystem.acceptable, ``BuildingsAutomationGeneral.bidAcceptable]),
  nm "17903.1.03.alt.display" .standard (bIB [3])
    "alternate systems display all equipment graphics and controls database on the Reliable Controls WebView system or existing ALC WebCtrl through the existing Harris County Building Automation Server"
    (who := .role "Alternate system")
    (model := [``BuildingsAutomationGeneral.AlternateSystem.acceptable, ``BuildingsAutomationGeneral.alternate_needs_county_frontend]),
  nm "17903.1.03.alt.frontend" .standard (bIB [3])
    "the installed system is able to use the existing BAS as the primary operator interface with full functionality to the system programming, including but not limited to monitoring the system through the graphic interface, alarms, schedules, trends, and setpoint adjustments to equipment parameters"
    (model := [``BuildingsAutomationGeneral.AlternateSystem.acceptable]),
  nm "17903.1.03.alternates" .record (bIB [4, 5])
    "Alternate #1: Automated Logic (installed by Branch Office), o: 281.837.0777; Alternate #2: Convergentz (installed by Branch Office), o: 713.267.5790"
    (model := [``BuildingsAutomationGeneral.bidAcceptable, ``BuildingsAutomationGeneral.unnamed_system_rejected]),
  nm "17903.1.04.furnish" .obligation (bSW [2])
    "furnish and install all necessary software and hardware, wiring, pneumatic tubing, and computing equipment in compliance with this specification"
    (who := ctr) (model := [``BuildingsAutomationGeneral.Scope.complies]),
  nm "17903.1.04.variances" .deadline (bSW [2])
    "submit any variances from this specification or related documentation in writing"
    (who := .inferred ctr) (timing := [.upon "submission of the bid"])
    (issues := [.gap "passive voice: the submitter is not named; read as the contractor of the preceding sentence"])
    (model := [``BuildingsAutomationGeneral.late_variance_fails]),
  nm "17903.1.04.standard" .standard (bSW [4])
    "all material and equipment used are standard components, regularly available, and not custom designed especially for this project"
    (model := [``BuildingsAutomationGeneral.Scope.complies]),
  nm "17903.1.04.modular" .standard (bSW [5])
    "the system architecture is fully modular, permitting expansion of application software, system peripherals and field hardware"
    (model := [``BuildingsAutomationGeneral.Scope.complies]),
  nm "17903.1.04.performance" .standard (bSW [6])
    "the system performs all operating functions as detailed in this specification"
    (timing := [.span (.upon "completion of the installation") (.priorTo "acceptance of the project")])
    (model := [``BuildingsAutomationGeneral.Scope.complies]),
  nm "17903.1.04.vsd.supply" .obligation (bSW [9])
    "supply variable speed drives for supply fans, air handler unit fans and pumps"
    (who := ctr) (model := [``BuildingsAutomationGeneral.Scope.complies]),
  nm "17903.1.04.vsd.install" .obligation (bSW [9])
    "install the variable speed drives supplied by the controls contractor"
    (who := .role "electrical contractor"),
  nm "17903.1.04.hardware" .obligation (bSW (lns 10 13))
    "provide: all control modules as specified; all sensing devices, relays, switches, indicating devices and transducers required to perform the functions listed in the I/O Summary Tables; all monitoring and communication control wiring and air tubing"
    (who := ctr) (model := [``BuildingsAutomationGeneral.Scope.complies]),
  nm "17903.1.04.software" .obligation (bSW [15])
    "provide all software identified in Part 2 of this specification, including connection to the existing ALC Server, fully configured database, graphics, thermal graphic floor space diagram, reports, and alarm/events"
    (who := ctlCtr)
    (refs := [.county 40 "2.01_SYSTEM_OVERVIEW", .county 40 "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE"])
    (model := [``BuildingsAutomationGeneral.Scope.complies]),
  nm "17903.1.04.gui" .standard (bSW [15])
    "the Graphical User Interface (GUI) is completely Web based as specified",
  nm "17903.1.04.points" .standard (bSW [17])
    "the system monitors, controls and calculates all of the points and performs all the functions listed in the 1.0 Point Summary Schedule attached as Addendum A"
    (refs := [.ext "1.0 Point Summary Schedule, Addendum A"])
    (issues := [.dangling "no Addendum A is in the data; Part 6 prints an input/output point summary"]),
  nm "17903.1.04.authorities" .standard (bSW (lns 19 25))
    "all electrical equipment and material, and its installation, conform to the current requirements of: the Occupational Safety and Health Act (OSHA); the National Electric Code (NEC); the National Fire Code; the Uniform Mechanical Code; the Uniform Building Code; the Uniform Plumbing Code"
    (refs := [.ext "Occupational Safety and Health Act (OSHA)", .ext "National Electric Code (NEC)", .ext "National Fire Code",
              .ext "Uniform Mechanical Code", .ext "Uniform Building Code", .ext "Uniform Plumbing Code"])
    (model := [``BuildingsAutomationGeneral.authorities])
    (issues := [.stale "the Uniform Mechanical, Building and Plumbing Codes are no longer published under those names"]),
  nm "17903.1.04.listings" .standard (bSW (lns 26 29))
    "all distributed, standalone and unitary controllers supplied comply with: UL916 for Open Energy Management (for U.S. and Canada); FCC Part 15, Sub-Part B, Class A; CE Electro Magnetic Compatibility"
    (refs := [.ext "UL916", .ext "FCC Part 15, Sub-Part B, Class A", .ext "CE Electro Magnetic Compatibility"])
    (model := [``BuildingsAutomationGeneral.requiredListings]),
  nm "17903.1.04.iso" .eligibility (bSW [30])
    "the control system manufacturer is ISO9001 listed for design and manufacture of environmental control systems for precise control and comfort, indoor air quality, HVAC plant operation, energy savings, and preventative maintenance"
    (who := .role "control system manufacturer") (refs := [.ext "ISO 9001"])
    (model := [``BuildingsAutomationGeneral.Scope.complies]),
  nm "17903.1.04.registrar" .standard (bSW [30])
    "the ISO certification is by a registrar accredited by an internationally recognized organization such as BSI (British Standards Institute)"
    (issues := [.typo "printed 'ISO Certification shall be a registrar', read 'by a registrar'"]),
  nm "17903.1.04.isocopy" .deadline (bSW [30])
    "submit a copy of the ISO 9001 certificate with the bid"
    (who := .inferred ctr) (timing := [.upon "submission of the bid"])
    (issues := [.gap "passive voice: the submitter is not named; read as the bidding contractor"])
    (model := [``BuildingsAutomationGeneral.iso_cert_required]),
  nm "17903.1.04.restrictive" .construction (bSW [31])
    "where two or more codes conflict, the most restrictive applies"
    (model := [``BuildingsAutomationGeneral.mostRestrictiveMin, ``BuildingsAutomationGeneral.mostRestrictiveMax]),
  nm "17903.1.04.nonconforming" .construction (bSW [31])
    "nothing in this specification or related documentation is construed to permit work not conforming to applicable codes"
]

def basPart1b : List Norm := [
  nm "17903.1.05.changeorder" .procedure (bGC [2])
    "any change in the scope of work must be authorized by a written Change Order issued by Harris County in accordance with the Contract Conditions"
    (who := .county) (refs := [.ext "Contract Conditions"])
    (model := [``BuildingsAutomationGeneral.ScopeChange.authorized, ``BuildingsAutomationGeneral.oral_change_invalid]),
  nm "17903.1.05.correct" .obligation (bGC [4])
    "promptly correct all work Harris County finds defective or failing to conform to the Contract Documents"
    (who := ctr) (refs := [.ext "Contract Documents"]),
  nm "17903.1.05.cost" .obligation (bGC [4])
    "bear all costs of correcting such work"
    (who := ctr) (model := [``BuildingsAutomationGeneral.countyCostOfCorrection, ``BuildingsAutomationGeneral.county_pays_nothing]),
  nm "17903.1.05.warranty.correct" .obligation (bGC [5])
    "correct promptly work found defective or not in accordance with the Contract Documents within the warranty period"
    (who := ctr)
    (cond := [.fact "within the warranty period required by the Contract Documents, work is found defective or not in accordance with them"])
    (timing := [.other "promptly after receipt of a written notice from Harris County to do so"])
    (model := [``BuildingsAutomationGeneral.mustCorrectUnderWarranty]),
  { nm "17903.1.05.warranty.notice" .obligation (bGC [5])
    "give notice promptly after discovery of the condition"
    (who := .county) (whom := some ctr) (timing := [.other "promptly after discovery of the condition"])
    with hence := ["17903.1.05.warranty.correct"] },
  nm "17903.1.05.schedule" .obligation (bGC [7])
    "coordinate any necessary changes in work scheduling with Harris County to minimize disruption"
    (who := ctr) (model := [``BuildingsAutomationGeneral.Coordination.complies]),
  nm "17903.1.05.protect" .obligation (bGC [8])
    "protect the installed works by other trades"
    (who := ctr) (model := [``BuildingsAutomationGeneral.Coordination.complies]),
  nm "17903.1.05.trades" .obligation (bGC [9])
    "coordinate with other trades"
    (who := ctr) (model := [``BuildingsAutomationGeneral.Coordination.complies]),
  nm "17903.1.05.damage" .obligation (bGC [10])
    "repair any damage caused by his work to building(s) and equipment at no additional cost to the owner"
    (who := ctr) (model := [``BuildingsAutomationGeneral.Coordination.complies]),
  nm "17903.1.05.warranty" .obligation (bGC [12])
    "warrant that all systems, subsystems, component parts and software are fully free from defective design, materials and workmanship"
    (who := ctr)
    (timing := [.through (.var "warranty period: one full year or longer as indicated in this specification") "the date of final acceptance by Harris County"])
    (vals := [⟨"warranty period", .ge (qty 1 .year)⟩])
    (model := [``BuildingsAutomationGeneral.warrantyOk, ``BuildingsAutomationGeneral.minWarrantyDays,
               ``BuildingsAutomationGeneral.warranty_start_readings_differ])
    (issues := [.conflict (.county 40 "1.06_SUBMITTALS,_DOCUMENTATION,_ACCEPTANCE_AND_TRAINING" [24])
      "1.06 starts the warranty period when Harris County issues the notice of completion; here it runs from final acceptance"]),
  -- 1.06
  nm "17903.1.06.shop.copies" .obligation (bSu [1])
    "submit shop drawings consisting of a complete list of equipment, materials, manufacturer's technical literature, cut-sheets and installation instructions"
    (who := .inferred ctr) (vals := [⟨"copies of shop drawings", .ge (qty 4 .count)⟩])
    (model := [``BuildingsAutomationGeneral.minShopDrawingCopies, ``BuildingsAutomationGeneral.ShopDrawings.complies,
               ``BuildingsAutomationGeneral.three_copies_short])
    (issues := [.gap "passive voice: the submitter is not named; read as the Contractor"]),
  nm "17903.1.06.shop.content" .standard (bSu [1])
    "drawings contain proposed layout, complete wiring, routing, schematic diagrams, tag number of devices, software descriptions, calculations, installation details, and any other details required to demonstrate that the system will function properly"
    (model := [``BuildingsAutomationGeneral.ShopDrawings.complies]),
  nm "17903.1.06.asbuilt.update" .obligation (bSu [2])
    "review all drawings after the final system checkout and update or correct them to provide 'as-built' drawings showing the exact installation"
    (who := .inferred ctr) (timing := [.other "after the final system checkout"])
    (issues := [.gap "passive voice: who reviews and updates is not named; read as the Contractor"]),
  nm "17903.1.06.ack" .procedure (bSu [2])
    "acknowledge all shop drawings in writing before installation is started and again after the final checkout of the system"
    (who := .county) (timing := [.priorTo "installation is started", .other "again after the final checkout of the system"]),
  nm "17903.1.06.complete" .construction (bSu [2])
    "the system is not considered complete until the 'as-built' drawings have received their final approval"
    (model := [``BuildingsAutomationGeneral.completeOn, ``BuildingsAutomationGeneral.notice_before_complete]),
  nm "17903.1.06.asbuilt.sets" .obligation (bSu [2])
    "deliver sets of 'as-built' drawings"
    (who := ctr) (vals := [⟨"sets of as-built drawings", .eq (qty 4 .count)⟩])
    (model := [``BuildingsAutomationGeneral.asBuiltSetsA, ``BuildingsAutomationGeneral.Closeout.deliverablesOk]),
  nm "17903.1.06.om" .standard (bSu [4])
    "Operating and Maintenance (O&M) manuals for the system are made available electronically and include the categories: Workstation User's Manual; Project Engineering Handbook; Software Documentation"
    (model := [``BuildingsAutomationGeneral.Documentation.complies])
    (issues := [.ambiguous "the category is called 'Project Engineering Handbook' here and 'Project Engineering Manual' at line 14"]),
  nm "17903.1.06.usermanual" .standard (bSu (lns 4 13))
    "the BAS User's Manual contains as a minimum: system overview; networking concepts; launching a web browser from a networked PC and login; web browser GUI screen menus and their definitions; creating, modifying or deleting schedules; uploading and downloading software to the field hardware; creating historical trends, collecting trend data and generating trend graphs; enabling and assigning alarms and messages to reporting actions/groups; report generation and 'third party software'; backing up software and data files"
    (model := [``BuildingsAutomationGeneral.userTopics, ``BuildingsAutomationGeneral.user_manual_needs_backup]),
  nm "17903.1.06.engmanual" .standard (bSu [14, 15, 17, 18, 19])
    "the Project Engineering Manual for Harris County contains as a minimum: system architecture overview and networking configuration; hardware cut-sheets and product descriptions; installation, mounting and connection details for all field hardware and accessories; commissioning, setup and backup procedures for all control modules/accessories, BAS server software and database; listing of basic terminology, alarms/messages, error messages and frequently used commands or shortcuts"
    (model := [``BuildingsAutomationGeneral.engTopics]),
  nm "17903.1.06.asbuilt.sets2" .obligation (bSu [16])
    "deliver sets of 'as-built' drawings; review all drawings after the final system checkout and update them to provide 'as-built' drawings"
    (who := ctr) (vals := [⟨"sets of as-built drawings", .eq (qty 4 .count)⟩])
    (model := [``BuildingsAutomationGeneral.asBuiltSetsB, ``BuildingsAutomationGeneral.asbuilt_sets_stated_twice_agree])
    (issues := [.ambiguous "restates line 2 inside the Project Engineering Manual list; the two statements agree"]),
  nm "17903.1.06.complete2" .construction (bSu [16])
    "the system is not considered complete until the 'as-built' drawings have received their final approval"
    (refs := [.norm "17903.1.06.complete"]) (gloss := "repeats line 2"),
  nm "17903.1.06.swdoc" .standard (bSu (lns 20 22))
    "the BAS Software Documentation contains as a minimum: all Graphical Programs, detailing their application to specific HVAC equipment and electrical/mechanical subsystems, with a glossary or icon symbol library detailing the function of each graphical icon; a graphical representation of the mechanical equipment hierarchy for the project including all equipment controlled by the BAS; a detailed listing of all alarm and event messages programmed for designated mechanical/electrical equipment and required operator action"
    (who := ctr) (model := [``BuildingsAutomationGeneral.swTopics])
    (gloss := "line 21 includes an example (VAV terminal box -> primary VAV AHU -> chillers) that states no rule of its own"),
  nm "17903.1.06.revisions" .obligation (bSu [20])
    "accurately reflect in the 'as-builts' revisions made as a result of the submittal process, during the installation, start-up or acceptance portion of the project"
    (who := .inferred ctr) (issues := [.gap "passive voice: who reflects the revisions is not named; read as the Contractor, who provides the documentation in the same line"]),
  nm "17903.1.06.startup" .obligation (bSu [23])
    "start up the system and perform all necessary calibration, testing and debugging operations"
    (who := ctr) (timing := [.upon "completion of the installation"]),
  nm "17903.1.06.acceptance" .procedure (bSu [23])
    "perform an acceptance test in the presence of the Owner's representative"
    (who := ctr) (model := [``BuildingsAutomationGeneral.owner_rep_required]),
  nm "17903.1.06.accepted" .procedure (bSu [24])
    "the system parts are accepted for beneficial use and placed under warranty"
    (who := .inferred .county) (cond := [.fact "system performance is deemed satisfactory"])
    (model := [``BuildingsAutomationGeneral.mayIssueNotice])
    (issues := [.gap "passive voice: does not say who accepts the parts or who deems the performance satisfactory; read as Harris County, which issues the notice of completion 'at this time'"]),
  nm "17903.1.06.notice" .procedure (bSu [24])
    "issue a \"notice of completion\", at which time the warranty period starts"
    (who := .county) (cond := [.fact "system performance is deemed satisfactory"])
    (model := [``BuildingsAutomationGeneral.mayIssueNotice, ``BuildingsAutomationGeneral.warrantyStart,
               ``BuildingsAutomationGeneral.notice_before_complete])
    (issues := [.conflict (.county 40 "1.05_GENERAL_CONDITIONS" [12]) "1.05 runs the warranty from final acceptance",
                .ambiguous "the notice can issue on a satisfactory acceptance test though line 2 says the system is not complete until the as-builts are approved"]),
  nm "17903.1.06.training" .obligation (bSu [25])
    "provide full Computer Based Training (CBT) in addition to training of designated personnel in the operation, maintenance and programming of the system"
    (who := ctlCtr)
]

def basPart1Asides : List Aside := [
  hist "****1.01_RELATED_DOCUMENTS" 2 "17903(1.01)",
  hist "1.02_OVERVIEW" 3 "17903(1.02)",
  hist "1.03_INSTRUCTIONS_TO_BIDDERS" 6 "17903(1.03)",
  cap "1.04_SCOPE_OF_WORK" [1] "Contractor's Responsibilities",
  cap "1.04_SCOPE_OF_WORK" [3] "System Requirements",
  cap "1.04_SCOPE_OF_WORK" [7, 8] "Equipment; Variable Speed Drives",
  cap "1.04_SCOPE_OF_WORK" [14] "System Software",
  cap "1.04_SCOPE_OF_WORK" [16] "Input/Output Point Summary Schedule",
  cap "1.04_SCOPE_OF_WORK" [18] "Codes and Schedules",
  hist "1.04_SCOPE_OF_WORK" 32 "17903(1.04)",
  cap "1.05_GENERAL_CONDITIONS" [1] "Changes in Scope of Work",
  cap "1.05_GENERAL_CONDITIONS" [3] "Correction of Work",
  cap "1.05_GENERAL_CONDITIONS" [6] "Coordination of Work During Construction",
  cap "1.05_GENERAL_CONDITIONS" [11] "Warranty",
  hist "1.05_GENERAL_CONDITIONS" 13 "17903(1.05)",
  cap "1.06_SUBMITTALS,_DOCUMENTATION,_ACCEPTANCE_AND_TRAINING" [3] "Documentation",
  hist "1.06_SUBMITTALS,_DOCUMENTATION,_ACCEPTANCE_AND_TRAINING" 26 "17903(1.06)"
]

/-! ## § 17903 2.01 System overview -/

def sO (l : List Nat) : Src := s40 "2.01_SYSTEM_OVERVIEW" l

def basSoftware : List Norm := [
  nm "17903.2.01.architecture" .obligation (sO [1])
    "provide system software based on a server/thin-client architecture, designed around the open standards of web technology"
    (who := basCtr) (model := [``BuildingsAutomationSoftware.Server.complies]),
  nm "17903.2.01.protocols" .standard (sO [1])
    "the BAS server communicates using ASHRAE's BACnet/IP protocol and in addition offers concurrent support over the same data-link of LonWorks, MODBUS and SNMP"
    (refs := [.ext "ASHRAE BACnet/IP"])
    (model := [``BuildingsAutomationSoftware.requiredProtocols, ``BuildingsAutomationSoftware.Server.complies]),
  nm "17903.2.01.access" .standard (sO [1])
    "the server is accessed using a web browser over the Harris County intranet and remotely over the Internet",
  nm "17903.2.01.intent" .purpose (sO [2])
    "the intent of the thin-client architecture is to provide the operator(s) complete access to the BAS system via a web browser",
  nm "17903.2.01.agnostic" .standard (sO [2])
    "the thin-client web browser GUI is browser and operating system agnostic: it supports Microsoft and Netscape Navigator browsers (5.5 or later versions), and Windows as well as non-Windows operating systems"
    (vals := [⟨"minimum browser version", .ge (dec 55 1 (.item "version"))⟩])
    (model := [``BuildingsAutomationSoftware.browserOk201a, ``BuildingsAutomationSoftware.netscape_55_readings_differ])
    (issues := [.conflict (.county 40 "2.01_SYSTEM_OVERVIEW" [24]) "line 24 says only Internet Explorer 8.0 or higher will be required; Netscape 5.5 meets this line and not that one"]),
  nm "17903.2.01.nospecial" .standard (sO [2])
    "no special software (active-x components or fat java clients) is required to be installed on the PCs/PDAs used to access the BAS via a web browser",
  nm "17903.2.01.platforms" .standard (sO [3])
    "the BAS server software supports at least the following server platforms: Windows NT; Sun Solaris; Linux"
    (model := [``BuildingsAutomationSoftware.requiredPlatforms, ``BuildingsAutomationSoftware.linux_required])
    (issues := [.conflict (.county 40 "2.01_SYSTEM_OVERVIEW" [22]) "line 22 requires the server software to utilize Windows Server 2008 R2 or Windows Server 2012"]),
  nm "17903.2.01.developer" .standard (sO [3])
    "the BAS server software is developed and tested by the manufacturer of the system standalone controllers and network controllers/routers"
    (model := [``BuildingsAutomationSoftware.Server.complies]),
  nm "17903.2.01.thirdparty" .prohibition (sO [3])
    "supply third party manufactured and developed BAS software (not acceptable)"
    (who := basCtr) (model := [``BuildingsAutomationSoftware.third_party_fails]),
  nm "17903.2.01.features" .standard (sO (lns 4 10))
    "the web browser GUI provides a completely interactive user interface and offers as a minimum: trending; scheduling; real time 'live' graphic programs; parameter change of properties; setpoint adjustments; alarm/event information"
    (model := [``BuildingsAutomationSoftware.requiredFeatures]),
  nm "17903.2.01.install" .standard (sO [12])
    "all software components of the BAS system software are installed and completed in accordance with the specification",
  nm "17903.2.01.components" .standard (sO (lns 12 17))
    "BAS system components include: server software, database and web browser GUI; system configuration utilities for future modifications to the system; programming tools; Direct Digital Control software; application software; BAS server database"
    (model := [``BuildingsAutomationSoftware.requiredComponents])
    (issues := [.ambiguous "line 17 'BAS Server Database' may be the caption of line 18 rather than a sixth component; the rules block reads it as a component"]),
  nm "17903.2.01.database" .standard (sO [18])
    "the BAS server software utilizes MS SQL 2008 R2 or 2012"
    (refs := [.ext "MS SQL 2008 R2", .ext "MS SQL 2012"]) (model := [``BuildingsAutomationSoftware.Database.ok]),
  nm "17903.2.01.proprietarydb" .prohibition (sO [18])
    "offer BAS systems written to non-standard and/or proprietary databases (NOT acceptable)"
    (who := basCtr) (model := [``BuildingsAutomationSoftware.proprietary_db_fails]),
  nm "17903.2.01.native" .standard (sO [20])
    "the native protocol for the BAS server software is BACnet over Ethernet DataLink as defined by ASHRAE standard SPC135"
    (refs := [.ext "ASHRAE standard SPC135"]),
  nm "17903.2.01.annexj" .standard (sO [20])
    "the BAS server supports BACnet/IP Annex J to enable communication through common routers"
    (refs := [.ext "BACnet/IP Annex J"]),
  nm "17903.2.01.proprietary" .prohibition (sO [20])
    "use proprietary protocols over TCP/IP (NOT acceptable)"
    (who := basCtr),
  nm "17903.2.01.os" .standard (sO [22])
    "the BAS system software (client and server) utilizes Windows Server 2008 R2 or Windows Server 2012"
    (model := [``BuildingsAutomationSoftware.OS.ok201, ``BuildingsAutomationHardware.server_os_disjoint])
    (issues := [.typo "printed 'Windows Server 2008 RS', read 'R2'",
                .conflict (.county 40 "3.01_BAS_SERVER_HARDWARE" [6]) "3.01 lets the server run Windows NT 4.0, 2000, XP, Red Hat Linux 6.0 or Solaris 7.0; no operating system meets both",
                .ambiguous "a 'client' utilizing Windows Server conflicts with line 2's operating-system-agnostic client"]),
  nm "17903.2.01.ie8" .standard (sO [24])
    "the GUI is thin client or browser based; for PCs only Internet Explorer 8.0 or higher will be required as the GUI, with a valid connection to the server network"
    (vals := [⟨"minimum Internet Explorer version", .ge (dec 80 1 (.item "version"))⟩])
    (model := [``BuildingsAutomationSoftware.browserOk201b, ``BuildingsAutomationSoftware.minIE201]),
  nm "17903.2.01.connection" .standard (sO [24])
    "connection is over an intranet or the Internet",
  nm "17903.2.01.ssl" .standard (sO [25])
    "communication between the web browser GUI and the BAS server offers encryption using 128-bit encryption technology within Secure Socket Layers (SSL)"
    (vals := [⟨"encryption key length", .eq (qty 128 bit)⟩])
    (model := [``BuildingsAutomationSoftware.minSslBits]),
  nm "17903.2.01.http" .standard (sO [25])
    "the communication protocol is Hyper-Text Transfer Protocol (HTTP)"
    (issues := [.ambiguous "plain HTTP named alongside SSL encryption; HTTPS may be meant"]),
  nm "17903.2.01.pda" .standard (sO [26])
    "the BAS server software supports other browsers used by Personal Digital Assistants like iPad and other Internet appliances"
]

def basSoftwareAsides : List Aside := [
  cap "2.01_SYSTEM_OVERVIEW" [11] "Software Components",
  cap "2.01_SYSTEM_OVERVIEW" [19] "Communication Protocol(s)",
  cap "2.01_SYSTEM_OVERVIEW" [21] "Cross Platform Capability",
  cap "2.01_SYSTEM_OVERVIEW" [23] "Thin Client - Web Browser Based",
  hist "2.01_SYSTEM_OVERVIEW" 27 "17903(2.01)"
]

/-! ## § 17903 2.02 Web browser GUI -/

def g (l : List Nat) : Src := s40 "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" l

def basGuiA : List Norm := [
  nm "17903.2.02.ui" .standard (g [2])
    "the thin client web browser GUI provides a comprehensive user interface constructed from a collection of web pages to 'feel' like a single application, with a complete and intuitive mouse/menu driven operator interface"
    (model := [``BuildingsAutomationSoftware.Navigation.complies]),
  nm "17903.2.02.navall" .standard (g [2])
    "it is possible to navigate through the system using a web browser to accomplish 2.2 B thru 2.2 J of this specification"
    (refs := [.ext "2.2 B thru 2.2 J of this specification"])
    (model := [``BuildingsAutomationSoftware.wrong_cross_references])
    (issues := [.dangling "the published 2.02 is not lettered; '2.2 B thru 2.2 J' cannot be identified"]),
  nm "17903.2.02.panes" .standard (g [2])
    "the web browser GUI provides as a minimum a Navigation Pane or overall Building Summary for navigation, and an Action Pane for display of animated graphics, schedules, alarms/events, active graphic setpoint controls, configuration menus for operator access, reports, and reporting actions for events"
    (model := [``BuildingsAutomationSoftware.Navigation.complies]),
  nm "17903.2.02.login" .standard (g [4])
    "on launching the web browser and selecting the domain name or IP address, the operator is presented with a login page requiring a login name and password"
    (model := [``BuildingsAutomationSoftware.Navigation.complies]),
  nm "17903.2.02.roleNav" .standard (g [4])
    "navigation in the system depends on the operator's role privileges and geographic area of responsibility (see 3.2 J below)"
    (refs := [.ext "3.2 J"]) (model := [``BuildingsAutomationSoftware.wrong_cross_references])
    (issues := [.dangling "'3.2 J below' does not exist; 3.02 is Network Routers and Bridges; geographic assignment of roles is in 2.02 Security Access (line 52)"]),
  nm "17903.2.02.tree" .standard (g [6])
    "the Navigation Pane comprises a Navigation Tree defining a geographic hierarchy of the Harris County BAS system"
    (model := [``BuildingsAutomationSoftware.Navigation.complies]),
  nm "17903.2.02.treeclick" .standard (g [6])
    "navigation through the GUI is by clicking on the appropriate level of an expandable and collapsible navigation tree, and/or by selecting dynamic links to other system graphics",
  nm "17903.2.02.simultaneous" .standard (g [6])
    "both the navigation tree and the action pane defined in 2.2 D are displayed simultaneously, enabling the operator to select a specific system or equipment and view the corresponding graphic"
    (refs := [.ext "2.2 D"]) (model := [``BuildingsAutomationSoftware.wrong_cross_references])
    (issues := [.dangling "'2.2 D' refers to a lettered subsection the published text does not letter"]),
  nm "17903.2.02.action" .standard (g [8])
    "the Action Pane provides a functional view for each HVAC or mechanical/electrical subsystem specified, accessed by clicking on the area in the navigation pane or action pane"
    (model := [``BuildingsAutomationSoftware.Navigation.complies]),
  nm "17903.2.02.default" .standard (g [8])
    "the action pane defaults to a graphical view of the area or subsystem and has a link to a system properties view for parameter changes",
  nm "17903.2.02.graphics" .standard (g [8])
    "using animated gifs or another graphical format suitable for a web browser, graphics include aerial building/campus views, color building floor-plans, equipment drawings, active graphic setpoint controls, web content and other valid HTML elements"
    (model := [``BuildingsAutomationSoftware.Graphics.complies]),
  nm "17903.2.02.refresh" .standard (g [8])
    "the data on each graphic page refreshes automatically at a rate defined by the operator"
    (vals := [⟨"graphic refresh rate", .eq (.param "refresh rate" operator)⟩]),
  nm "17903.2.02.properties" .standard (g [9])
    "Properties include text for locking or overriding BACnet objects, demand strategies, and any other valid data required for setup",
  nm "17903.2.02.schedview" .standard (g [10])
    "Schedules are used to create, modify/edit and view schedules",
  nm "17903.2.02.trendview" .standard (g [11])
    "Trends are used to display associated trend and historical data and to modify colors, date range, axis and scaling",
  nm "17903.2.02.dropdown" .standard (g [11])
    "other actions such as Print, Help, Command and Logout are available via a drop-down window",
  nm "17903.2.02.color" .standard (g [13])
    "the web browser GUI makes extensive use of color in the graphic pane to communicate information related to setpoints and comfort; animated .gif's or .jpg and active setpoint graphic controls are used to enhance usability"
    (model := [``BuildingsAutomationSoftware.Graphics.complies]),
  nm "17903.2.02.tools" .standard (g [13])
    "graphics tools used to create web browser graphics are non-proprietary and conform to the criteria that follow",
  nm "17903.2.02.display" .standard (g [13])
    "the GUI workstation software displays graphically in 1920 by 1080 pixels, 24 bit True Color"
    (vals := [⟨"display width", .eq (qty 1920 (.item "pixel"))⟩, ⟨"display height", .eq (qty 1080 (.item "pixel"))⟩,
              ⟨"color depth", .eq (qty 24 bit)⟩])
    (model := [``BuildingsAutomationSoftware.Display.ok202, ``BuildingsAutomationSoftware.xga_short]),
  nm "17903.2.02.maps" .standard (g [14])
    "general area maps show locations of controlled buildings in relation to local landmarks",
  nm "17903.2.02.floorplans" .standard (g [15])
    "floor plan graphics show heating and cooling zones throughout the buildings in a range of colors giving a visual display of temperature relative to their setpoints (see section 3.2 F below)"
    (refs := [.ext "section 3.2 F"]) (model := [``BuildingsAutomationSoftware.wrong_cross_references])
    (issues := [.dangling "'section 3.2 F below' does not exist; the color code is in 5.01 Space Temperature Control"]),
  nm "17903.2.02.dynamic" .standard (g [15])
    "the colors are updated dynamically as a zone's actual comfort condition changes",
  nm "17903.2.02.mech" .standard (g [16])
    "mechanical system graphics show the type of mechanical system components serving any zone through a pictorial representation of components",
  nm "17903.2.02.io" .standard (g [16])
    "selected I/O points being controlled or monitored for each piece of equipment are displayed with the appropriate engineering units",
  nm "17903.2.02.anim" .standard (g [16])
    "animation is used for rotating or moving mechanical components to enhance usability",
  nm "17903.2.02.mingraphics" .standard (g (lns 17 19))
    "color graphics are selected and displayed via a web browser for: each piece of equipment monitored or controlled, including each terminal unit; each building; each floor and zone controlled"
    (model := [``BuildingsAutomationSoftware.Graphics.complies]),
  nm "17903.2.02.zonecolors" .standard (g [21])
    "color floor plans use a contiguous band of colors, each corresponding to actual zone temperature relative to the heating and cooling setpoints: ideal temperature green; warmer than ideal orange; cooler than ideal blue; all alarm colors red"
    (model := [``BuildingsAutomationSoftware.color202, ``BuildingsAutomationSoftware.palette202,
               ``BuildingsAutomationSoftware.palette202_has_four, ``BuildingsAutomationSoftware.dark_blue_only_in_501])
    (issues := [.conflict (.county 40 "5.01_GENERAL" [32]) "5.01 says 'One of five colors shall be generated'; this paragraph names four"])
]

def basGuiB : List Norm := [
  nm "17903.2.02.schedclick" .standard (g [23])
    "an operator with password access can click the schedule icon for an area, building or piece of equipment to download a BACnet schedule for that area"
    (cond := [.fact "the operator has password access"])
    (model := [``BuildingsAutomationSoftware.Scheduling.complies]),
  nm "17903.2.02.bacnetsched" .standard (g [23])
    "schedules comply with the BACnet standard (Schedule Object, Calendar Object, Weekly Schedule property and Exception Schedule property)"
    (refs := [.ext "BACnet standard"]) (model := [``BuildingsAutomationSoftware.Scheduling.complies]),
  nm "17903.2.02.schedtypes" .standard (g [23])
    "types of schedule are Normal, Holiday or Override"
    (model := [``BuildingsAutomationSoftware.Scheduling.complies]),
  nm "17903.2.02.schedbasis" .standard (g (lns 23 27))
    "schedules allow events to be scheduled based on: a specific date; a range of dates; any combination of Month of Year (1-12, any), Week of Month (1-5, last, any) and Day of Week (M-Sun, any); recurrence (e.g. second Tuesday of every month)"
    (model := [``BuildingsAutomationSoftware.Recurrence.matches, ``BuildingsAutomationSoftware.secondTuesday]),
  nm "17903.2.02.calendars" .standard (g [28])
    "operators are able to save schedule calendars for operating the same schedule of occupancy or unoccupancy times over several different days",
  nm "17903.2.02.drag" .standard (g [29])
    "operators are able to schedule times and dates via a click and drag interface in the schedule window",
  nm "17903.2.02.partial" .standard (g [30])
    "schedule events accommodate a time range specified by the operator (e.g. a board meeting from 6 pm to 9 pm overriding the Normal schedule for a conference room)",
  nm "17903.2.02.distribution" .standard (g [31])
    "field devices keep only their part of the schedule locally, instead of a single schedule in one field device writing over the network to notify other devices",
  nm "17903.2.02.distribution.server" .standard (g [31])
    "the BAS server software determines which nodes a hierarchical schedule applies to and creates/modifies the necessary schedule objects in each field device",
  nm "17903.2.02.alarmdisplay" .standard (g [33])
    "alarms associated with a system, area or equipment selected in the Navigation Tree are displayed in the Action Pane by selecting Alarms from the \"More\" drop down menu"
    (model := [``BuildingsAutomationSoftware.Alarms.complies]),
  nm "17903.2.02.alerts" .standard (g [33])
    "alerts specified are automatically launched (under certain conditions) after an event is received by the BAS server software"
    (issues := [.gap "'under certain conditions' does not say which"]),
  nm "17903.2.02.print" .standard (g [33])
    "Print reporting action: alarm/event information is printed to the BAS server's PC or a networked printer"
    (model := [``BuildingsAutomationSoftware.Alarms.complies]),
  nm "17903.2.02.email" .standard (g [34])
    "Email reporting action: email is sent via any POP3-compatible e-mail server"
    (model := [``BuildingsAutomationSoftware.Alarms.complies])
    (issues := [.ambiguous "POP3 is a mail-retrieval protocol; sending is normally by SMTP"]),
  nm "17903.2.02.emailcopy" .standard (g [34])
    "email messages may be copied to several email accounts"
    (gloss := "a capability of the system"),
  nm "17903.2.02.paging" .standard (g [35])
    "the email reporting action is also used to support alphanumeric paging services, where email servers support pagers"
    (cond := [.fact "email servers support pagers"]),
  nm "17903.2.02.filewrite" .standard (g [36])
    "the ASCII File Write reporting action enables the operator to append operator defined alarm information to any alarm through a text file; the alarm information written is completely definable by the operator",
  nm "17903.2.02.filewrite.attach" .permission (g [36])
    "enter text or attach other data point information (such as AHU discharge temperature and fan condition upon a high room temperature alarm)"
    (who := operator),
  nm "17903.2.02.eventdisplay" .standard (g [36])
    "each event displays an event category (a different icon for each), date/time of occurrence, current status, event report, and a bold URL link to the associated graphic for the selected system, area or equipment; the URL link indicates the system location, address and other pertinent information",
  nm "17903.2.02.eventops" .standard (g [36])
    "an operator is easily able to sort events, edit event templates and categories, acknowledge, or force a return to normal in the Events View",
  nm "17903.2.02.templates" .standard (g [37])
    "BACnet event templates define different types of alarms and their properties, including as a minimum: reference name; verbose description; severity of event; acknowledgement requirements; high/low limit; out of range information"
    (model := [``BuildingsAutomationSoftware.minTemplateProps]),
  nm "17903.2.02.timestamp" .standard (g [38])
    "all events are generated at the DDC control module level and carry a time/date stamp using the standalone control module's time and date",
  nm "17903.2.02.eventconfig" .standard (g [39])
    "operators are able to define the type of events generated per BACnet object, including assignment of event, alarm, type of acknowledgement, and notification for return to normal or fault status",
  nm "17903.2.02.autodelete" .standard (g [40])
    "events that are acknowledged and closed are auto-deleted from the database and archived to a text file after an operator defined period"
    (timing := [.after (.param "auto-deletion period" operator) "the event is acknowledged and closed"]),
  nm "17903.2.02.trendlog" .standard (g [42])
    "trends conform to the BACnet Trend Log Object specification, are displayed and user selectable through the web browser GUI, and comprise analog, digital or calculated points simultaneously"
    (refs := [.ext "BACnet Trend Log Object specification"]) (model := [``BuildingsAutomationSoftware.Trends.complies]),
  nm "17903.2.02.trendview2" .standard (g [42])
    "the operator is able to view trends by clicking the trend link or icon when viewing a piece of equipment",
  nm "17903.2.02.localtrend" .standard (g [43])
    "trend data is collected locally by Multi-Equipment/Single Equipment general-purpose controllers and periodically uploaded to the BAS server if RC-Archive is enabled for the BACnet object"
    (model := [``BuildingsAutomationSoftware.Trends.complies])
    (issues := [.ambiguous "'RC-Archive' is a vendor feature name; how an alternate system meets it is not stated"]),
  nm "17903.2.02.retain" .standard (g [43])
    "trend data, including run time hours and start time date, is retained in non-volatile module memory",
  nm "17903.2.02.gateway" .prohibition (g [43])
    "offer systems that rely on a gateway/router to run trends (NOT acceptable)"
    (who := basCtr),
  nm "17903.2.02.resolution" .standard (g [44])
    "sample intervals are as small as one second; each trended point can be trended at a different interval"
    (vals := [⟨"smallest sample interval supported", .le (qty 1 .second)⟩])
    (model := [``BuildingsAutomationSoftware.maxMinIntervalSec]),
  nm "17903.2.02.autoscale" .standard (g [44])
    "when multiple points with different trend intervals are displayed, the system automatically scales the axis",
  nm "17903.2.02.dynupdate" .standard (g [45])
    "trends are able to update dynamically at operator-defined intervals",
  nm "17903.2.02.zoom" .standard (g [46])
    "it is possible to zoom in on a section of a trend and pan through historical data by scrolling the mouse",
  nm "17903.2.02.copy" .standard (g [47])
    "the operator has the ability to pan through a historical trend and copy the data viewed to the clipboard using standard keystrokes (i.e. CTRL+C, CTRL+V)",
  nm "17903.2.02.loginreq" .standard (g [49])
    "systems that access the BAS server from the web browser GUI require a login name and password"
    (model := [``BuildingsAutomationSoftware.mayAdjustSetpoint]),
  nm "17903.2.02.roles" .standard (g [49])
    "access to different areas of the BAS system is defined in terms of roles, privileges and geographic area of responsibility; roles reflect the actual roles of different types of operators, each comprising a set of easily understood English language privileges, defined in terms of View, Edit and Function privileges"
    (model := [``BuildingsAutomationSoftware.mayAdjustSetpoint, ``BuildingsAutomationSoftware.setpoint_needs_privilege]),
  nm "17903.2.02.view" .standard (g [49])
    "View privileges comprise: Navigation, Network and Configuration Trees; Operators; Roles and Privileges; Alarm/Event Template; Reporting Action",
  nm "17903.2.02.edit" .standard (g [50])
    "Edit privileges comprise: Setpoint; Tuning and Logic; Manual Override; Point Assignment Parameters"
    (model := [``BuildingsAutomationSoftware.Privilege.isEdit]),
  nm "17903.2.02.function" .standard (g [51])
    "Function privileges comprise: Alarm/Event Acknowledgement; Control Module Memory Download; Upload; Schedules; Schedule Groups; Manual Commands; Print; Alarm/Event Maintenance",
  nm "17903.2.02.geo" .standard (g [52])
    "roles can be assigned to users by geographic area (e.g. two HVAC technicians with the same operator defined HVAC role assigned to different areas of the system)"
    (model := [``BuildingsAutomationSoftware.mayAdjustSetpoint])
]

def basGuiAsides : List Aside := [
  cap "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" [1] "Web Browser Navigation",
  cap "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" [3] "Login",
  cap "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" [5] "Navigation Pane",
  cap "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" [7] "Action Pane",
  cap "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" [12] "Color Graphics",
  cap "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" [20] "Zone Setpoint Adjustments",
  cap "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" [22] "Schedules",
  cap "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" [32] "Alarms / Events",
  cap "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" [41] "Trends",
  cap "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" [48] "Security Access",
  hist "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" 53 "17903(2.02)"
]

/-! ## § 17903 3.01–3.02 Server hardware, routers -/

def hS (l : List Nat) : Src := s40 "3.01_BAS_SERVER_HARDWARE" l
def hR (l : List Nat) : Src := s40 "3.02_NETWORK_ROUTERS_AND_BRIDGES" l

def basServer : List Norm := [
  nm "17903.3.01.basebid" .exemption (hS [2])
    "under the Base Bid, Unify Energy Solutions does not have to provide the BAS server"
    (who := .role "Unify Energy Solutions (Base Bid)")
    (model := [``BuildingsAutomationHardware.mustProvideServer]),
  nm "17903.3.01.existing" .record (hS [2])
    "the BAS server is an existing piece of network hardware",
  nm "17903.3.01.dbmods" .standard (hS [2])
    "all control database modifications are installed on the existing server",
  nm "17903.3.01.alt" .obligation (hS [2])
    "provide a server configuration that includes as a minimum the components listed in 3.01"
    (who := altVendor) (model := [``BuildingsAutomationHardware.mustProvideServer, ``BuildingsAutomationHardware.ServerHw.complies]),
  nm "17903.3.01.cpu" .standard (hS [3])
    "the server has a GHz, PIII or higher CPU (or non-Intel platform equivalent) - dual processor"
    (who := altVendor) (model := [``BuildingsAutomationHardware.ServerHw.complies])
    (issues := [.gap "the CPU speed figure before 'GHz' is missing"]),
  nm "17903.3.01.ram" .standard (hS [4])
    "the server has RAM of at least the stated minimum"
    (who := altVendor) (vals := [⟨"RAM", .ge (qty 256 (.other "MB"))⟩])
    (model := [``BuildingsAutomationHardware.ServerHw.complies]),
  nm "17903.3.01.ram.pref" .recommendation (hS [4])
    "provide 512 MB of RAM (preferred)"
    (who := altVendor) (vals := [⟨"preferred RAM", .eq (qty 512 (.other "MB"))⟩])
    (model := [``BuildingsAutomationHardware.ramPreferred]),
  nm "17903.3.01.peripherals" .standard (hS [5])
    "the server has: a 40 gigabyte hard disk; a 1.44M 3 1/2\" floppy drive; an SVGA card with 1024 x 768, 24-bit True Color; an Iomega 100MB Zip Drive or back-up system of the customer's choice; a 24X CD Rom drive; a 17\" SVGA color monitor; keyboard and mouse; a 56Kbps EIA-232C modem with automatic answer/originate capability"
    (who := altVendor)
    (vals := [⟨"hard disk", .ge (qty 40 (.other "gigabyte"))⟩, ⟨"display width", .eq (qty 1024 (.item "pixel"))⟩,
              ⟨"display height", .eq (qty 768 (.item "pixel"))⟩, ⟨"color depth", .eq (qty 24 bit)⟩,
              ⟨"monitor size", .eq (qty 17 .inch)⟩, ⟨"modem speed", .eq (qty 56 kbps)⟩])
    (model := [``BuildingsAutomationHardware.ServerHw.complies, ``BuildingsAutomationHardware.min_server_display_short])
    (issues := [.conflict (.county 40 "2.02_WEB_BROWSER_GRAPHICAL_USER_INTERFACE" [13]) "2.02 requires the GUI to display at 1920 by 1080; a 1024 x 768 SVGA minimum cannot show it"]),
  nm "17903.3.01.os" .standard (hS [6])
    "the operating system for the operator workstation server is Microsoft Windows NT 4.0, 2000, XP, RedHat Linux 6.0 or Sun Solaris 7.0"
    (who := altVendor)
    (model := [``BuildingsAutomationHardware.OS.ok301, ``BuildingsAutomationHardware.server_os_disjoint])
    (issues := [.conflict (.county 40 "2.01_SYSTEM_OVERVIEW" [22]) "2.01 requires Windows Server 2008 R2 or Windows Server 2012"]),
  nm "17903.3.01.ie" .standard (hS [7])
    "the server has Internet Explorer 6.0 or later"
    (who := altVendor) (vals := [⟨"minimum Internet Explorer version", .ge (dec 60 1 (.item "version"))⟩])
    (model := [``BuildingsAutomationHardware.ie6_server_short_of_ie8])
    (issues := [.conflict (.county 40 "2.01_SYSTEM_OVERVIEW" [24]) "2.01 and 3.01's own standard client require Internet Explorer 8.0"]),
  nm "17903.3.01.ethernet" .standard (hS [8])
    "the server has a 10Base-T Ethernet port" (who := altVendor),
  nm "17903.3.01.printer" .standard (hS [9])
    "a printer capable of providing letter quality print" (who := altVendor),
  nm "17903.3.01.printer.color" .recommendation (hS [9])
    "provide a color printer (preferred)" (who := altVendor),
  nm "17903.3.01.printer.fanfold" .recommendation (hS [9])
    "for reporting alarms, provide a printer capable of handling fanfold paper (desirable)" (who := altVendor),
  nm "17903.3.01.client" .standard (hS [11])
    "the thin-client web browser BAS GUI is Microsoft Internet Explorer (8.0 or later) running on Microsoft 98, 2000, NT or XP"
    (vals := [⟨"minimum Internet Explorer version", .ge (dec 80 1 (.item "version"))⟩])
    (model := [``BuildingsAutomationHardware.clientOk])
    (issues := [.conflict (.county 40 "2.01_SYSTEM_OVERVIEW" [2]) "2.01 requires the GUI to be browser and operating system agnostic"]),
  nm "17903.3.01.nospecial" .standard (hS [11])
    "no special software (active-x components or fat java clients) is required to be installed on the PCs/PDAs used to access the BAS via a web browser"
    (model := [``BuildingsAutomationHardware.clientOk]),
  -- 3.02
  nm "17903.3.02.native" .standard (hR [1])
    "the controller network uses BACnet as its native communication protocol"
    (model := [``BuildingsAutomationHardware.Router.complies]),
  nm "17903.3.02.modular" .standard (hR [1])
    "network bridges and routers are of a modular design to ensure reliability and system performance"
    (model := [``BuildingsAutomationHardware.Router.complies]),
  nm "17903.3.02.lan" .standard (hR [3])
    "the central system uses the building Local Area Network (LAN) for communication; communication between the central server and the controllers is BACnet/IP"
    (model := [``BuildingsAutomationHardware.Router.complies]),
  nm "17903.3.02.router" .standard (hR [3])
    "a router is provided, as required, to bridge BACnet/IP and the data link used between the controllers (BACnet over MS/TP)"
    (model := [``BuildingsAutomationHardware.Router.complies]),
  nm "17903.3.02.proprietary" .prohibition (hR [3])
    "use proprietary protocols between the central server and the controllers (NOT acceptable)"
    (who := basCtr),
  nm "17903.3.02.bibbs" .standard (hR (lns 4 29))
    "BACnet routers use BACnet as the native communication protocol and support as a minimum the BIBBs: Data Sharing DS-RP-A,B, DS-RPM-B, DS-WP-A,B, DS-WPM-B, DS-COVU-A,B; Alarm Event AE-N-B, AE-ACK-B, AE-ASUM-B; Schedule SCHED-B; Trend T-VMT-B, T-ATR-B; Device Management DM-DDB-A,B, DM-DOB-B, DM-DCC-B; Network Management NM-RC-A"
    (model := [``BuildingsAutomationHardware.routerBibbs, ``BuildingsAutomationHardware.Router.complies,
               ``BuildingsAutomationHardware.router_needs_nm_rc])
    (issues := [.ambiguous "the BIBB table is printed flattened column by column (lines 5-29); the list is a reconstruction"]),
  nm "17903.3.02.flash" .standard (hR [30])
    "the BACnet router uses FLASH memory to allow firmware updates to be performed remotely"
    (model := [``BuildingsAutomationHardware.Router.complies])
]

def basServerAsides : List Aside := [
  cap "3.01_BAS_SERVER_HARDWARE" [1] "Computer Configuration (Hardware Independent)",
  cap "3.01_BAS_SERVER_HARDWARE" [10] "Standard Client",
  hist "3.01_BAS_SERVER_HARDWARE" 12 "17903(3.01)",
  cap "3.02_NETWORK_ROUTERS_AND_BRIDGES" [2] "BACnet Router",
  hist "3.02_NETWORK_ROUTERS_AND_BRIDGES" 31 "17903(3.02)"
]

/-! ## § 17903 3.03 Standalone controllers -/

def c (l : List Nat) : Src := s40 "3.03_STANDALONE_CONTROLLERS" l
def ctlAnchor : String := "3.03_STANDALONE_CONTROLLERS"
def gpm : Party := .role "General Purpose Multiple Application Controller"
def gps : Party := .role "General Purpose Single Application Controller"
def uc : Party := .role "Unitary Controller"

def bibbList : String :=
  "Data Sharing DS-RP-A,B, DS-RPM-B, DS-WP-A,B, DS-WPM-B, DS-COVU-A,B; Alarm Event AE-N-B, AE-ACK-B, AE-ASUM-B; Schedule SCHED-B; Trend T-VMT-B, T-ATR-B; Device Management DM-DDB-A,B, DM-DOB-B, DM-DCC-B, DM-TS-B, DM-UTC-B, DM-RD-B"

def bibbIssue : Issue :=
  .ambiguous "the BIBB table is printed flattened column by column; the list is a reconstruction"

def inputsText : String :=
  "universal inputs are Thermistor (BAPI Curve II) 10K Ohm at 77°F (25°C); 0-5VDC with 10K Ohm maximum source impedance; 0-20mA with 24 VDC loop power and 250 Ohm input impedance; dry contact with 0.5mA maximum current"

def inputVals : List Val := [
  ⟨"thermistor resistance at 77°F", .eq (qty 10000 ohm)⟩,
  ⟨"voltage input range", .between (qty 0 .volt) (qty 5 .volt)⟩,
  ⟨"maximum source impedance (voltage input)", .le (qty 10000 ohm)⟩,
  ⟨"current input range", .between (qty 0 mA) (qty 20 mA)⟩,
  ⟨"loop power", .eq (qty 24 .volt)⟩,
  ⟨"input impedance (current input)", .eq (qty 250 ohm)⟩,
  ⟨"dry contact maximum current", .le (dec 5 1 mA)⟩]

def basMulti : List Norm := [
  nm "17903.3.03.gpm.bibbs" .standard (c (lns 1 23))
    s!"General Purpose Multiple Application controllers use BACnet as the native communication protocol between controllers and support as a minimum the BIBBs: {bibbList}"
    (who := gpm)
    (model := [``BuildingsAutomationHardware.generalBibbs, ``BuildingsAutomationHardware.Controller.multiAppOk])
    (issues := [bibbIssue]),
  nm "17903.3.03.gpm.speed" .standard (c [24])
    "controllers communicate using BACnet over MS/TP implemented over EIA-485 using a shielded twisted pair at the Data Link Layer"
    (who := gpm) (vals := [⟨"communication speed", .ge (dec 768 1 kbps)⟩])
    (model := [``BuildingsAutomationHardware.minSpeed, ``BuildingsAutomationHardware.Controller.multiAppOk,
               ``BuildingsAutomationHardware.shared_trunk_conflict])
    (issues := [.conflict (.county 40 ctlAnchor [56]) "single application controllers use an unshielded twisted pair; a trunk shared by both kinds meets one sentence only"]),
  nm "17903.3.03.gpm.standalone" .standard (c [25])
    "each controller is capable of standalone direct digital operation using its own 32 bit processor, non-volatile flash memory, input/output, 12 bit A to D conversion, hardware clock/calendar and voltage transient and lightning protection devices"
    (who := gpm) (vals := [⟨"processor width", .eq (qty 32 bit)⟩, ⟨"A to D conversion resolution", .eq (qty 12 bit)⟩])
    (model := [``BuildingsAutomationHardware.Controller.multiAppOk]),
  nm "17903.3.03.gpm.coproc" .standard (c [25])
    "a separate co-processor is used for communications to the controller network" (who := gpm),
  nm "17903.3.03.gpm.battery" .standard (c [25])
    "all non-volatile flash memory has a battery backup"
    (who := gpm) (vals := [⟨"battery backup", .ge (qty 5 .year)⟩])
    (model := [``BuildingsAutomationHardware.minBatteryYears, ``BuildingsAutomationHardware.battery_years_agree])
    (issues := [.ambiguous "here the battery backs 'non-volatile flash memory' (which needs none); the single application controller's backs 'All RAM memory'"]),
  nm "17903.3.03.gpm.firmware" .standard (c [25])
    "firmware revisions to the module are made from the BAS server or remotely over the Intranet or Internet" (who := gpm),
  nm "17903.3.03.gpm.nocomponent" .prohibition (c [25])
    "supply controllers that require component changes to implement firmware revisions (NOT acceptable)" (who := basCtr),
  nm "17903.3.03.gpm.expand" .standard (c [26])
    "the controllers are expandable to the specified I/O point requirements; each accommodates multiple I/O Expander Modules via a designated expansion I/O bus port"
    (who := gpm) (model := [``BuildingsAutomationHardware.Controller.multiAppOk]),
  nm "17903.3.03.gpm.points" .standard (c [26])
    "the expander modules expand the total point capacity of each controller up to 192 points where specified"
    (who := gpm) (vals := [⟨"total point capacity with expanders (up to, where specified)", .le (qty 192 .count)⟩])
    (model := [``BuildingsAutomationHardware.multi_app_points]),
  nm "17903.3.03.gpm.one" .standard (c [26])
    "the controller, with the expansion modules, acts as one standalone controller" (who := gpm),
  nm "17903.3.03.gpm.program" .standard (c [27])
    "all point data, algorithms and application software within a controller are custom programmable from the operator workstation"
    (who := gpm),
  nm "17903.3.03.gpm.exec" .standard (c [28])
    "each controller executes application programs, calculations and commands via a 32-bit microcomputer resident in the controller"
    (who := gpm) (vals := [⟨"microcomputer width", .eq (qty 32 bit)⟩]),
  nm "17903.3.03.gpm.params" .standard (c [28])
    "all operating parameters for application programs residing in each controller are stored in read/writable nonvolatile flash memory within the controller and can be uploaded/downloaded to/from the BAS Server"
    (who := gpm),
  nm "17903.3.03.gpm.selftest" .standard (c [29])
    "each controller includes self-test diagnostics enabling it to report malfunctions to the router and BAS Server"
    (who := gpm),
  nm "17903.3.03.gpm.pid" .standard (c [30])
    "each controller contains both software and firmware to perform full DDC Proportional, Integral, Derivative (PID) control loops and programs"
    (who := gpm),
  nm "17903.3.03.gpm.outputs" .standard (c [31])
    "outputs are universal, capable of providing analog or digital, and capable of being triac or relay outputs"
    (who := gpm) (model := [``BuildingsAutomationHardware.generalOutputOk, ``BuildingsAutomationHardware.triac_ok_general_not_unitary]),
  nm "17903.3.03.gpm.lights" .standard (c [31])
    "each output has indicator lights, on or off for digital outputs and various stages of dimming for analog outputs" (who := gpm),
  nm "17903.3.03.gpm.override" .standard (c [31])
    "each output has override capability, by HOA switch for digital outputs and by set screw for analog outputs" (who := gpm),
  nm "17903.3.03.gpm.feedback" .standard (c [31])
    "feedback is generated in the software to show if a point has been put in hand at the controller" (who := gpm),
  nm "17903.3.03.gpm.inputs" .standard (c [32]) inputsText (who := gpm) (vals := inputVals)
    (model := [``BuildingsAutomationHardware.generalInputs])
]

def d (cl line : Nat) (how : String) : Issue :=
  .differs (.county 40 ctlAnchor [line]) s!"D{cl}" how

def basSingle : List Norm := [
  nm "17903.3.03.gps.bibbs" .standard (c (lns 33 55))
    s!"General Purpose Single Application Controllers use BACnet as the native communication protocol between controllers and support as a minimum the BIBBs: {bibbList}"
    (who := gps)
    (model := [``BuildingsAutomationHardware.generalBibbs, ``BuildingsAutomationHardware.Controller.singleAppOk])
    (issues := [bibbIssue, d 368 1 "'Multiple' -> 'Single' application controllers; adds 'The'; the BIBB list is printed identically"]),
  nm "17903.3.03.gps.speed" .standard (c [56])
    "controllers communicate using MS/TP implemented over EIA-485 using an unshielded twisted pair at the Data Link Layer"
    (who := gps) (vals := [⟨"communication speed", .ge (dec 768 1 kbps)⟩])
    (model := [``BuildingsAutomationHardware.minSpeed, ``BuildingsAutomationHardware.shared_trunk_conflict])
    (issues := [.conflict (.county 40 ctlAnchor [24]) "multiple application controllers use a shielded twisted pair"]),
  nm "17903.3.03.gps.standalone" .standard (c [57])
    "the controllers are capable of stand-alone DDC operation using their own 32 bit processor, nonvolatile flash memory, input/output, 8 bit A to D conversion, hardware clock/calendar and voltage transient protection devices"
    (who := gps) (vals := [⟨"processor width", .eq (qty 32 bit)⟩, ⟨"A to D conversion resolution", .eq (qty 8 bit)⟩])
    (model := [``BuildingsAutomationHardware.Controller.singleAppOk]),
  nm "17903.3.03.gps.coproc" .standard (c [57])
    "a separate co-processor is used for communications to the controller network" (who := gps),
  nm "17903.3.03.gps.battery" .standard (c [57])
    "all RAM memory has a battery backup"
    (who := gps) (vals := [⟨"battery backup", .ge (qty 5 .year)⟩])
    (model := [``BuildingsAutomationHardware.minBatteryYears, ``BuildingsAutomationHardware.battery_years_agree]),
  nm "17903.3.03.gps.firmware" .standard (c [57])
    "firmware revisions to the module are made from the BAS server or from remote locations over the Internet" (who := gps),
  nm "17903.3.03.gps.nocomponent" .prohibition (c [57])
    "supply single application controllers that require component changes to implement firmware revisions (NOT acceptable)" (who := basCtr),
  nm "17903.3.03.gps.program" .standard (c [58])
    "all point data, algorithms and application software within the controllers are custom programmable from the Operator Workstation"
    (who := gps) (issues := [d 369 27 "'a controller' -> 'the controllers'"]),
  nm "17903.3.03.gps.exec" .standard (c [59])
    "each controller executes application programs, calculations and commands via a 32-bit microcomputer resident in the controller"
    (who := gps) (vals := [⟨"microcomputer width", .eq (qty 32 bit)⟩])
    (issues := [d 370 28 "'Multiple' -> 'Single' application controller"]),
  nm "17903.3.03.gps.params" .standard (c [59])
    "all operating parameters for the application program residing in each controller are stored in read/writable nonvolatile flash memory within the controller and can be uploaded/downloaded to/from the Operator Workstation"
    (who := gps)
    (issues := [d 370 28 "'application programs' -> 'the application program'; uploads/downloads to/from the Operator Workstation instead of the BAS Server"]),
  nm "17903.3.03.gps.selftest" .standard (c [60])
    "each controller includes self-test diagnostics enabling it to report malfunctions to the router and BAS Server input"
    (who := gps)
    (issues := [d 371 29 "adds 'input' after 'BAS Server', which reads as a misprint"]),
  nm "17903.3.03.gps.pid" .standard (c [61])
    "each controller contains both software and firmware to perform full DDC PID control loops"
    (who := gps)
    (gloss := "compare line 30 (multiple application controllers): omits 'and programs' and the expansion of PID"),
  nm "17903.3.03.gps.rooftop" .standard (c [62])
    "the controllers are capable of being mounted directly in or on rooftop AHU equipment" (who := gps),
  nm "17903.3.03.gps.temp" .standard (c [63])
    "the controllers operate properly in an ambient temperature environment of -20°F to +150°F (-28.9° to 65.6°C)"
    (who := gps)
    (vals := [⟨"ambient operating temperature", .between (.neg (qty 20 .degF)) (qty 150 .degF)⟩,
              ⟨"ambient operating temperature, Celsius as printed", .between (.neg (dec 289 1 .degC)) (dec 656 1 .degC)⟩])
    (model := [``BuildingsAutomationHardware.single_app_heat_rating])
    (gloss := "the Celsius figures (-28.9° to 65.6°C) are the printed conversion of -20°F to +150°F"),
  nm "17903.3.03.gps.outputs" .standard (c [64])
    "outputs are universal, capable of providing analog or digital, and capable of being triac or relay outputs; each output has indicator lights, on or off for digital outputs and various stages of dimming for analog outputs"
    (who := gps)
    (gloss := "compare line 31 (multiple application controllers): omits the override (HOA switch / set screw) and hand-feedback requirements"),
  nm "17903.3.03.gps.inputs" .standard (c [65]) inputsText (who := gps) (vals := inputVals)
    (model := [``BuildingsAutomationHardware.generalInputs])
    (issues := [d 372 32 "punctuation only ('0-5VDC - 10K Ohm'); same requirement"])
]

def basUnitary : List Norm := [
  nm "17903.3.03.uc.bibbs" .standard (c (lns 66 70))
    "Unitary Controllers use BACnet as the native communications protocol between controllers on the unitary controller network and support as a minimum the BIBBs: Data Sharing DS-RP-B, DS-WP-B; Device Management DM-D-B, DM-PT-B"
    (who := uc) (model := [``BuildingsAutomationHardware.unitaryBibbs, ``BuildingsAutomationHardware.Unitary.complies]),
  nm "17903.3.03.uc.speed" .standard (c [71])
    "communication between unitary controllers is over EIA-485 using an MS/TP architecture"
    (who := uc) (vals := [⟨"communication speed", .ge (dec 768 1 kbps)⟩])
    (model := [``BuildingsAutomationHardware.minSpeed]),
  nm "17903.3.03.uc.sensors" .standard (c [72])
    "each Unitary Controller supports various types of zone temperature sensors, such as temperature sensor only, temperature sensor with built-in local override switch, and temperature sensor with built-in setpoint adjustment switch"
    (who := uc) (model := [``BuildingsAutomationHardware.Unitary.complies]),
  nm "17903.3.03.uc.airflow" .standard (c [73])
    "Unitary Controllers for pressure independent VAV applications have a precision built-in Honeywell AWM series airflow transducer for accurate air flow measurement"
    (who := uc) (cond := [.fact "pressure independent VAV application"])
    (refs := [.ext "Honeywell AWM series airflow transducer"])
    (model := [``BuildingsAutomationHardware.Unitary.complies]),
  nm "17903.3.03.uc.actuator" .standard (c [74])
    "each Unitary Controller for VAV applications has an integral direct coupled electronic actuator with the following features"
    (who := uc) (cond := [.fact "VAV application"])
    (model := [``BuildingsAutomationHardware.Actuator.complies]),
  nm "17903.3.03.uc.torque" .standard (c [74, 75])
    "the actuator provides on-off/floating point control"
    (vals := [⟨"actuator torque", .ge (qty 35 (.prod .inch .pound))⟩])
    (model := [``BuildingsAutomationHardware.Actuator.complies]),
  nm "17903.3.03.uc.vbolt" .standard (c [74, 76])
    "the assembly mounts directly to the damper operating shaft with a universal V-Bolt clamp assembly"
    (model := [``BuildingsAutomationHardware.Actuator.complies]),
  nm "17903.3.03.uc.limits" .standard (c [74, 77])
    "the actuator does not require any limit switches and is electronically protected against overload"
    (model := [``BuildingsAutomationHardware.Actuator.complies]),
  nm "17903.3.03.uc.stop" .standard (c [74, 78])
    "the actuator automatically stops when reaching the damper or actuator end position",
  nm "17903.3.03.uc.disengage" .standard (c [74, 79])
    "the gears are capable of being manually disengaged with a button on the assembly cover",
  nm "17903.3.03.uc.pointer" .standard (c [74, 80])
    "the actuator has a visual pointer for its position",
  nm "17903.3.03.uc.strap" .standard (c [74, 81])
    "the assembly has an anti-rotational strap supplied with it that prevents lateral movement",
  nm "17903.3.03.uc.warranty" .standard (c [74, 82])
    "the actuator carries a warranty from the manufacturer"
    (vals := [⟨"manufacturer's warranty", .eq (qty 5 .year)⟩])
    (model := [``BuildingsAutomationHardware.Actuator.complies]),
  nm "17903.3.03.uc.leds" .standard (c [83])
    "each Unitary Controller and Unitary Controller Interface has LED indication for visual status of communication, power and all outputs"
    (who := uc) (model := [``BuildingsAutomationHardware.Unitary.complies]),
  nm "17903.3.03.uc.standalone" .standard (c [84])
    "in the event of a loss of communication, each Unitary Controller controls from a standalone algorithm which maintains the assigned space temperature until communication with the Unitary Control Router is restored"
    (who := uc) (cond := [.fact "loss of communication"])
    (model := [``BuildingsAutomationHardware.unitarySetpoint, ``BuildingsAutomationHardware.standalone_holds]),
  nm "17903.3.03.uc.do" .standard (c [86])
    "digital outputs are relays, configured as normally open or normally closed, providing a dry contact"
    (who := uc) (vals := [⟨"relay voltage, AC or DC", .le (qty 24 .volt)⟩, ⟨"relay current", .le (qty 1 .amp)⟩])
    (model := [``BuildingsAutomationHardware.unitaryOutputOk]),
  nm "17903.3.03.uc.triac" .prohibition (c [86])
    "use triac outputs on unitary controllers (NOT acceptable)"
    (who := basCtr)
    (model := [``BuildingsAutomationHardware.unitaryOutputOk, ``BuildingsAutomationHardware.triac_ok_general_not_unitary])
    (issues := [.conflict (.county 40 ctlAnchor [31]) "triac outputs are allowed on general purpose controllers"]),
  nm "17903.3.03.uc.ui" .standard (c [87])
    "universal inputs are Thermistor Precon Type II, dry contacts or 0-5VDC with 0-10K Ohm input impedance"
    (who := uc)
    (vals := [⟨"voltage input range", .between (qty 0 .volt) (qty 5 .volt)⟩,
              ⟨"input impedance", .between (qty 0 ohm) (qty 10000 ohm)⟩])
    (issues := [.ambiguous "general purpose controllers use BAPI Curve II thermistors, unitary controllers Precon Type II"]),
  nm "17903.3.03.uc.zone" .standard (c [88])
    "the Enhanced Zone Sensor Input provides one thermistor input, one local setpoint adjustment, one timed local override switch, and an occupancy LED indicator"
    (who := uc),
  nm "17903.3.03.uc.ao" .standard (c [89])
    "analog outputs are electronic, voltage mode"
    (who := uc) (vals := [⟨"analog output range", .between (qty 0 .volt) (qty 10 .volt)⟩]),
  nm "17903.3.03.ucr.provide" .standard (c [113])
    "a router is provided, as required, to bridge between the unitary controller network and the main controller network"
    (model := [``BuildingsAutomationHardware.unitaryRouterNeeded]),
  nm "17903.3.03.ucr.bibbs" .standard (c ([113] ++ lns 90 111))
    "the Unitary Controller Routers use BACnet as the native communications protocol between controllers on the unitary controller network and support as a minimum \"the following BIBBS:\""
    (who := .role "Unitary Controller Router")
    (model := [``BuildingsAutomationHardware.unitaryRouterBibbs, ``BuildingsAutomationHardware.unitary_router_literal_vacuous])
    (issues := [.gap "the sentence ends 'the following BIBBS:' with nothing after it",
                .ambiguous s!"an unheaded BIBB table ({bibbList}) is printed at lines 90-111, before the router paragraph; read with it the router needs those BIBBs, read literally it has no minimum"])
]

def basCtlAsides : List Aside := [
  cap ctlAnchor [85] "Input/Output Processing:",
  cap ctlAnchor [112] "Unitary Controller Router",
  hist ctlAnchor 114 "17903(3.03)"
]

/-! ## The shard -/

def norms : List Norm :=
  fireDevices ++ fireExecution ++ intrusionGeneral ++ intrusionProducts ++ intrusionExecution ++
  video ++ basPart1a ++ basPart1b ++ basSoftware ++ basGuiA ++ basGuiB ++ basServer ++
  basMulti ++ basSingle ++ basUnitary

/-- No SameAs: the two paragraph clusters D365 and D366 (§ 16727 3.01 lines 2
and 4 repeating § 16720 3.01) were refused, see `samAsRefused`. -/
def sameAs : List SameAs := []

def asides : List Aside :=
  fireAsides ++ intrusionAsides ++ videoAsides ++ basPart1Asides ++ basSoftwareAsides ++
  basGuiAsides ++ basServerAsides ++ basCtlAsides

def shard : Shard := { id := "S29", items := items, norms := norms, sameAs := sameAs, asides := asides }

#guard shard.problems.isEmpty

end TxLaw.Harris.Norms.S29
