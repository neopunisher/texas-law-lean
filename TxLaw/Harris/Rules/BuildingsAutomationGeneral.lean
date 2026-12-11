import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 40: video surveillance (§ 16727.01) and Part 1 of the
# building automation system specification (§ 17903, 1.02–1.06)

Chapter 40 (County Buildings and Improvements) prints, as part of the Order of
2016, the County's construction specifications for its own buildings. This
file reads two of them from `data/derived/harris/text.jsonl`:

* **§ 16727.01 Video Surveillance, Part 1** – when CCTV is in the design scope,
  every entrance must be covered by a digital, event-actuated, time-stamped,
  recorded camera of one of five listed Panasonic models (or its outdoor /
  vandal-resistant variant).
* **§ 17903 DDC Automatic Temperature Controls / Energy Management System,
  Part 1 – General**: overview (1.02), instructions to bidders (1.03), scope of
  work (1.04), general conditions (1.05) and submittals, documentation,
  acceptance and training (1.06).

1.01 ("Contract Documents, General Conditions ... apply") only adopts outside
contract documents and is recorded as `external`, not encoded.

Parts 2–6 of § 17903 are in `BuildingsAutomationSoftware`,
`BuildingsAutomationHardware`, `BuildingsAutomationField` and
`BuildingsAutomationSequences`.

Layout as in `TxLaw.Rules.Theft`: 1. types, 2. the text clause by clause,
3. statements and proofs.

Findings stated as theorems:
* 1.05 starts the one-year warranty "from the date of final acceptance";
  1.06 starts it when Harris County issues the "notice of completion", which
  follows a satisfactory acceptance test but not necessarily the approval of
  the as-built drawings, without which "the system will not be considered
  complete". The two readings end the warranty on different days whenever
  the events differ (`warranty_start_readings_differ`), and the notice of
  completion can issue for a system that 1.06 itself says is not complete
  (`notice_before_complete`).
* 1.06 requires 4 sets of as-built drawings twice, once under "As Built
  Drawings" and again, verbatim in substance, inside the Project Engineering
  Manual list (`asbuilt_sets_stated_twice_agree`).
* 1.02 reads "a Building Automation System (BAS) for:" and names no building;
  the project is a parameter (`Overview.project`).
* 1.04 points to a "1.0 Point Summary Schedule attached as Addendum A"; no
  Addendum A is in the data. The Part 6 "INPUT/OUTPUT POINT SUMMARY" is the
  only point list printed (see `BuildingsAutomationField`).
* 1.04 lists the Uniform Mechanical, Building and Plumbing Codes as current
  authorities; these model codes are no longer published under those names.
  They are kept as named authorities (`Authority`), not checked.

This is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.BuildingsAutomationGeneral

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-! ### § 16727.01 Video surveillance -/

/-- The camera models § 16727.01 Part 1 lists ("must be used"), with the
outdoor or vandal-resistant variants it names in parentheses. -/
inductive Camera where
  | WVSF135
  | WV_SFN531
  | WV_SFV531
  | WVSF138
  | WVSW158
  | WV_SFN631L
  | WV_SFV631
  | WVSW598
  /-- Any model not on the list. -/
  | other
  deriving DecidableEq, Repr

/-- One camera at a building entrance. -/
structure EntranceCamera where
  model : Camera
  digital : Bool
  eventActuated : Bool
  dateTimeStamp : Bool
  digitalRecording : Bool
  /-- Used outdoors or where vandal resistance is needed. -/
  outdoorOrVandal : Bool := false
  deriving DecidableEq, Repr

/-- A building entrance and the camera, if any, monitoring it. -/
structure Entrance where
  camera : Option EntranceCamera
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 16727.01 Part 1 -/

/-- § 16727.01: the list of models. For the three base models that have a
listed variant, the variant replaces the base model "if utilized outdoor or
vandal resistant". The text puts `WVSF135` and `WVSW598` without a variant;
they are allowed in any setting. -/
def Camera.allowed (outdoor : Bool) : Camera → Bool
  | .WVSF135 => true
  | .WVSW598 => true
  | .WV_SFN531 => !outdoor
  | .WV_SFV531 => outdoor
  | .WVSF138 => !outdoor
  | .WVSW158 => outdoor
  | .WV_SFN631L => !outdoor
  | .WV_SFV631 => outdoor
  | .other => false

/-- § 16727.01: each entrance camera is "digital, event actuated ... with date
time stamp and digital recording" and of a listed model. -/
def EntranceCamera.complies (c : EntranceCamera) : Bool :=
  c.digital && c.eventActuated && c.dateTimeStamp && c.digitalRecording
    && c.model.allowed c.outdoorOrVandal

/-- § 16727.01: "IF CCTV monitoring is included in the scope of design, then
all building entrances should monitored by" such cameras. Without CCTV in
scope the section asks nothing. -/
def surveillanceComplies (cctvInScope : Bool) (entrances : List Entrance) : Bool :=
  !cctvInScope || entrances.all fun e => match e.camera with
    | none => false
    | some c => c.complies

/-! ### § 17903, 1.02 Overview -/

/-- 1.02: what the system "shall provide" and interface with. The building
the specification is "for:" is left blank in the text; it is a parameter. -/
structure Overview where
  /-- The project named after "for:" (blank in the text). -/
  project : String := ""
  providesDDC : Bool
  providesEnergyManagement : Bool
  providesBAS : Bool
  /-- Covers "the air conditioning, heating and ventilating systems". -/
  coversHVAC : Bool
  /-- Interfaces "with other microprocessor based building subsystems as
  shown on the drawings and as specified". -/
  interfacesSubsystems : Bool
  deriving DecidableEq, Repr

/-- 1.02 met. -/
def Overview.complies (o : Overview) : Bool :=
  o.providesDDC && o.providesEnergyManagement && o.providesBAS && o.coversHVAC
    && o.interfacesSubsystems

/-! ### 1.03 Instructions to bidders -/

/-- 1.03: the base bid and the two named alternates. -/
inductive Bidder where
  /-- "Base Bid: Reliable Controls (installed by Unify Energy Solutions)",
  system WebView. -/
  | reliableControls
  /-- "Alternate #1 Automated Logic (Installed by Branch Office)". -/
  | automatedLogic
  /-- "Alternate #2 Convergentz (Installed by Branch Office)". -/
  | convergentz
  /-- Any other system. -/
  | other
  deriving DecidableEq, Repr

/-- The front end an alternate system displays on (1.03): "the Reliable
Controls WebView system or existing ALC WebCtrl through the existing Harris
County Building Automation Server". -/
inductive FrontEnd where
  | webView | alcWebCtrl | other
  deriving DecidableEq, Repr

/-- What 1.03 asks of an alternate system. -/
structure AlternateSystem where
  nativeBACnet : Bool
  /-- "web browser access described in this specification". -/
  webBrowserAccess : Bool
  /-- Meets the I/O Points Schedule. -/
  meetsIOSchedule : Bool
  /-- Where all equipment graphics and the controls database are displayed. -/
  displaysOn : FrontEnd
  /-- Through the existing Harris County Building Automation Server. -/
  viaExistingServer : Bool
  /-- Uses the existing BAS as primary operator interface with full
  functionality: monitoring through graphics, alarms, schedules, trends,
  setpoint adjustments. -/
  monitoringGraphics : Bool
  alarms : Bool
  schedules : Bool
  trends : Bool
  setpointAdjust : Bool
  deriving DecidableEq, Repr

/-- 1.03: "The Alternate systems will be acceptable providing they comply
with ..." -/
def AlternateSystem.acceptable (a : AlternateSystem) : Bool :=
  a.nativeBACnet && a.webBrowserAccess && a.meetsIOSchedule
    && (a.displaysOn == .webView || a.displaysOn == .alcWebCtrl) && a.viaExistingServer
    && a.monitoringGraphics && a.alarms && a.schedules && a.trends && a.setpointAdjust

/-- 1.03: "The system specified ... shall be WebView, manufactured by Reliable
Controls"; an alternate system is acceptable on the conditions above. The
text names two alternates; whether an unnamed system meeting the same
conditions is acceptable is not said. Here a bid is acceptable if it is the
base bid, or if it is a *named* alternate meeting the conditions (a choice). -/
def bidAcceptable (b : Bidder) (alt : Option AlternateSystem) : Bool :=
  match b with
  | .reliableControls => true
  | .automatedLogic | .convergentz => match alt with
    | some a => a.acceptable
    | none => false
  | .other => false

/-! ### 1.04 Scope of work -/

/-- The authorities 1.04 ("Standards Authority") names for electrical
equipment and installation. -/
inductive Authority where
  | OSHA | NEC | nationalFireCode | uniformMechanical | uniformBuilding | uniformPlumbing
  deriving DecidableEq, Repr

/-- All six authorities of 1.04. -/
def authorities : List Authority :=
  [.OSHA, .NEC, .nationalFireCode, .uniformMechanical, .uniformBuilding, .uniformPlumbing]

/-- The listings 1.04 ("Products Applicable Standards") requires of every
distributed, standalone and unitary controller. -/
inductive Listing where
  /-- UL916 for Open Energy Management (U.S. and Canada). -/
  | UL916
  /-- FCC Part 15, Sub-Part B, Class A. -/
  | FCC15B_A
  /-- CE Electro Magnetic Compatibility. -/
  | CE_EMC
  deriving DecidableEq, Repr

/-- The three listings. -/
def requiredListings : List Listing := [.UL916, .FCC15B_A, .CE_EMC]

/-- What a contractor's work under 1.04 is checked against. -/
structure Scope where
  /-- Furnishes and installs all software, hardware, wiring, pneumatic tubing
  and computing equipment. -/
  furnishesAll : Bool
  /-- Variances from the specification exist ... -/
  hasVariances : Bool
  /-- ... and were "submitted in writing at the time of bid". -/
  variancesInWritingAtBid : Bool
  /-- "standard components, regularly available, and not custom designed". -/
  standardComponents : Bool
  /-- "fully modular permitting expansion". -/
  modular : Bool
  /-- Performs all operating functions before acceptance. -/
  performsAllFunctions : Bool
  /-- Variable speed drives for supply fans, AHU fans and pumps supplied by
  this (controls) contractor. -/
  suppliesVSDs : Bool
  /-- ... and installed by the electrical contractor. -/
  vsdsInstalledByElectrical : Bool
  /-- All control modules, sensing devices, relays, switches, indicating
  devices, transducers, and all monitoring and communication wiring and air
  tubing. -/
  providesHardware : Bool
  /-- All software of Part 2, including connection to the existing ALC Server,
  configured database, graphics, thermal graphic floor diagram, reports,
  alarm/events. -/
  providesSoftware : Bool
  connectsExistingALC : Bool
  /-- GUI "completely Web based". -/
  guiWebBased : Bool
  /-- Monitors, controls and calculates every point of the Point Summary
  Schedule (Addendum A, not in the data). -/
  allScheduledPoints : Bool
  /-- Electrical work conforms to every listed authority. -/
  conformsTo : List Authority
  /-- Listings held by every controller supplied. -/
  controllerListings : List Listing
  /-- The manufacturer is ISO 9001 listed for design and manufacture of
  environmental control systems. -/
  iso9001 : Bool
  /-- The ISO registrar is accredited by an internationally recognized body. -/
  registrarAccredited : Bool
  /-- "Copy of ISO 9001 certificate shall be submitted with bid." -/
  isoCertWithBid : Bool
  deriving DecidableEq, Repr

/-- 1.04 met. -/
def Scope.complies (s : Scope) : Bool :=
  s.furnishesAll && (!s.hasVariances || s.variancesInWritingAtBid) && s.standardComponents
    && s.modular && s.performsAllFunctions && s.suppliesVSDs && s.vsdsInstalledByElectrical
    && s.providesHardware && s.providesSoftware && s.connectsExistingALC && s.guiWebBased
    && s.allScheduledPoints
    && authorities.all (fun a => s.conformsTo.contains a)
    && requiredListings.all (fun l => s.controllerListings.contains l)
    && s.iso9001 && s.registrarAccredited && s.isoCertWithBid

/-- 1.04 "Conflicts of Codes. Where two or more codes conflict, the most
restrictive shall apply." With requirements expressed as a minimum value
(a rating, a clearance), the most restrictive is the largest. -/
def mostRestrictiveMin (reqs : List Nat) : Nat := reqs.foldl max 0

/-- The same for requirements expressed as a maximum (a limit): the
smallest. `none` when no code speaks. -/
def mostRestrictiveMax : List Nat → Option Nat
  | [] => none
  | r :: rs => some (rs.foldl min r)

/-! ### 1.05 General conditions -/

/-- A change in the scope of work (1.05). -/
structure ScopeChange where
  writtenChangeOrder : Bool
  issuedByCounty : Bool
  deriving DecidableEq, Repr

/-- 1.05: "Any changes in the scope of work must be authorized by a written
Change Order, and issued by Harris County". -/
def ScopeChange.authorized (c : ScopeChange) : Bool :=
  c.writtenChangeOrder && c.issuedByCounty

/-- 1.05 Correction of work: who pays. The contractor "shall bear all costs of
correcting" work the County finds defective; damage his work causes is
repaired "at no additional cost to the owner". Cost to the County, in cents,
of a correction or repair (always zero). -/
def countyCostOfCorrection (_contractorCost : Nat) : Nat := 0

/-- 1.05: the contractor's duties during construction. -/
structure Coordination where
  coordinatesScheduling : Bool
  protectsOthersWork : Bool
  coordinatesTrades : Bool
  repairsDamageFree : Bool
  correctsDefectsPromptly : Bool
  deriving DecidableEq, Repr

/-- 1.05 met. -/
def Coordination.complies (c : Coordination) : Bool :=
  c.coordinatesScheduling && c.protectsOthersWork && c.coordinatesTrades && c.repairsDamageFree
    && c.correctsDefectsPromptly

/-- 1.05 Warranty: "for a period of one full year or longer as indicated in
this specification". Minimum warranty, in days (one year = 365; a leap year
choice is not made). -/
def minWarrantyDays : Nat := 365

/-- A warranty offered, in days. -/
def warrantyOk (days : Nat) : Bool := days ≥ minWarrantyDays

/-- 1.05 During Warranty: a defect found within the warranty period, counted
in days from the warranty start, must be corrected after written notice.
`found` is the day the defect is found. -/
def mustCorrectUnderWarranty (start found warrantyDays : Nat) : Bool :=
  start ≤ found && found < start + warrantyDays

/-! ### 1.06 Submittals, documentation, acceptance and training -/

/-- 1.06: minimum copies of shop drawings. -/
def minShopDrawingCopies : Nat := 4

/-- 1.06: sets of as-built drawings, stated under "As Built Drawings". -/
def asBuiltSetsA : Nat := 4

/-- 1.06: sets of as-built drawings, stated again in the Project Engineering
Manual list. -/
def asBuiltSetsB : Nat := 4

/-- The contents of a shop drawing submittal (1.06). -/
structure ShopDrawings where
  copies : Nat
  equipmentList : Bool
  materials : Bool
  techLiterature : Bool
  cutSheets : Bool
  installInstructions : Bool
  layout : Bool
  wiring : Bool
  routing : Bool
  schematics : Bool
  tagNumbers : Bool
  softwareDescriptions : Bool
  calculations : Bool
  installationDetails : Bool
  /-- Acknowledged in writing by Harris County before installation. -/
  acknowledgedBeforeInstall : Bool
  deriving DecidableEq, Repr

/-- 1.06 Shop Drawings met. -/
def ShopDrawings.complies (s : ShopDrawings) : Bool :=
  s.copies ≥ minShopDrawingCopies && s.equipmentList && s.materials && s.techLiterature
    && s.cutSheets && s.installInstructions && s.layout && s.wiring && s.routing && s.schematics
    && s.tagNumbers && s.softwareDescriptions && s.calculations && s.installationDetails
    && s.acknowledgedBeforeInstall

/-- The ten minimum topics of the BAS User's Manual (1.06). -/
inductive UserTopic where
  | overview | networking | browserLogin | guiMenus | schedules | upDownload | trends
  | alarmsReporting | reports | backup
  deriving DecidableEq, Repr

/-- All ten. -/
def userTopics : List UserTopic :=
  [.overview, .networking, .browserLogin, .guiMenus, .schedules, .upDownload, .trends,
   .alarmsReporting, .reports, .backup]

/-- The minimum contents of the Project Engineering Manual (1.06). -/
inductive EngTopic where
  | architecture | cutSheets | asBuilts | installationDetails | commissioning | terminology
  deriving DecidableEq, Repr

/-- All six. -/
def engTopics : List EngTopic :=
  [.architecture, .cutSheets, .asBuilts, .installationDetails, .commissioning, .terminology]

/-- The minimum contents of the BAS Software Documentation (1.06). -/
inductive SwTopic where
  /-- All graphical programs with a glossary / icon library. -/
  | graphicalPrograms
  /-- Graphical equipment hierarchy. -/
  | hierarchy
  /-- All alarm and event messages and required operator action. -/
  | alarmMessages
  deriving DecidableEq, Repr

/-- All three. -/
def swTopics : List SwTopic := [.graphicalPrograms, .hierarchy, .alarmMessages]

/-- The O&M documentation delivered (1.06). -/
structure Documentation where
  electronic : Bool
  userManual : List UserTopic
  engManual : List EngTopic
  swDoc : List SwTopic
  /-- Revisions during submittal, installation, start-up or acceptance are
  reflected in the as-builts. -/
  revisionsInAsBuilts : Bool
  deriving DecidableEq, Repr

/-- 1.06 Documentation met. -/
def Documentation.complies (d : Documentation) : Bool :=
  d.electronic && userTopics.all d.userManual.contains && engTopics.all d.engManual.contains
    && swTopics.all d.swDoc.contains && d.revisionsInAsBuilts

/-- The closeout events of 1.06, by day number (`none` = not yet). -/
structure Closeout where
  /-- Startup, calibration, testing and debugging done by the Contractor. -/
  startupDone : Bool
  /-- Acceptance test performed by the Contractor in the presence of the
  Owner's representative. -/
  testWithOwnerRep : Bool
  /-- System performance deemed satisfactory. -/
  satisfactory : Bool
  /-- Day the County issues the notice of completion. -/
  noticeOfCompletion : Option Nat
  /-- Day the as-built drawings receive final approval. -/
  asBuiltApproval : Option Nat
  /-- Day of final acceptance (1.05's warranty start). -/
  finalAcceptance : Option Nat
  /-- Sets of as-built drawings delivered. -/
  asBuiltSets : Nat
  /-- Full Computer Based Training plus training of designated personnel. -/
  cbt : Bool
  personnelTraining : Bool
  deriving DecidableEq, Repr

/-- 1.06: the County issues a notice of completion "when the system
performance is deemed satisfactory", after the acceptance test. -/
def mayIssueNotice (c : Closeout) : Bool :=
  c.startupDone && c.testWithOwnerRep && c.satisfactory

/-- 1.06: "The system will not be considered complete until the 'as-built'
drawings have received their final approval" (stated twice). Complete on
`day` when approval has happened by then. -/
def completeOn (c : Closeout) (day : Nat) : Bool :=
  match c.asBuiltApproval with
  | some a => a ≤ day
  | none => false

/-- 1.06: as-built sets and training. -/
def Closeout.deliverablesOk (c : Closeout) : Bool :=
  c.asBuiltSets ≥ asBuiltSetsA && c.cbt && c.personnelTraining

/-- The two warranty-start rules. -/
inductive WarrantyStart where
  /-- 1.05: "from the date of final acceptance by Harris County". -/
  | finalAcceptance
  /-- 1.06: at the notice of completion "the warranty period shall start". -/
  | noticeOfCompletion
  deriving DecidableEq, Repr

/-- The day the warranty starts under each reading. -/
def warrantyStart (c : Closeout) : WarrantyStart → Option Nat
  | .finalAcceptance => c.finalAcceptance
  | .noticeOfCompletion => c.noticeOfCompletion

/-- Day the minimum warranty ends under a reading. -/
def warrantyEnd (c : Closeout) (r : WarrantyStart) : Option Nat :=
  (warrantyStart c r).map (· + minWarrantyDays)

/-! ## 3. Statements and proofs -/

/-- § 16727.01: with no CCTV in the design scope nothing is required. -/
theorem no_cctv_no_requirement (es : List Entrance) : surveillanceComplies false es = true := by
  simp [surveillanceComplies]

/-- § 16727.01: with CCTV in scope an unmonitored entrance fails. -/
theorem unmonitored_entrance_fails (es : List Entrance) :
    surveillanceComplies true ({ camera := none } :: es) = false := by
  simp [surveillanceComplies]

/-- § 16727.01: the indoor base model and its outdoor variant are never both
right for the same setting. -/
theorem variant_exclusive (o : Bool) :
    !(Camera.WV_SFN531.allowed o && Camera.WV_SFV531.allowed o) = true := by
  cases o <;> rfl

/-- § 16727.01: an unlisted model never complies. -/
theorem other_model_fails (c : EntranceCamera) (h : c.model = .other) : c.complies = false := by
  simp [EntranceCamera.complies, h, Camera.allowed]

/-- 1.03: an unnamed system is not acceptable on this reading, even if it
meets every condition alternates must meet. -/
theorem unnamed_system_rejected (a : AlternateSystem) : bidAcceptable .other (some a) = false :=
  rfl

/-- 1.03: an alternate that displays on a third-party front end fails. -/
theorem alternate_needs_county_frontend (a : AlternateSystem) (h : a.displaysOn = .other) :
    a.acceptable = false := by
  simp [AlternateSystem.acceptable, h]

/-- 1.04: a variance not submitted in writing at bid time fails the scope
requirements, whatever else is met. -/
theorem late_variance_fails (s : Scope) (h1 : s.hasVariances = true)
    (h2 : s.variancesInWritingAtBid = false) : s.complies = false := by
  simp [Scope.complies, h1, h2]

/-- 1.04: missing the ISO 9001 certificate at bid fails. -/
theorem iso_cert_required (s : Scope) (h : s.isoCertWithBid = false) : s.complies = false := by
  simp [Scope.complies, h]

/-- 1.04: the most restrictive minimum meets every code's minimum. -/
theorem mostRestrictiveMin_ge (reqs : List Nat) : ∀ r ∈ reqs, r ≤ mostRestrictiveMin reqs := by
  unfold mostRestrictiveMin
  suffices h : ∀ (acc : Nat) (l : List Nat), acc ≤ l.foldl max acc ∧ ∀ r ∈ l, r ≤ l.foldl max acc by
    exact (h 0 reqs).2
  intro acc l
  induction l generalizing acc with
  | nil => simp
  | cons x xs ih =>
    have := ih (max acc x)
    refine ⟨?_, ?_⟩
    · simp only [List.foldl]; exact Nat.le_trans (Nat.le_max_left _ _) this.1
    · intro r hr
      simp only [List.foldl]
      rcases List.mem_cons.mp hr with h | h
      · subst h; exact Nat.le_trans (Nat.le_max_right _ _) this.1
      · exact this.2 r h

example : mostRestrictiveMin [125, 150, 100] = 150 := by decide
example : mostRestrictiveMax [5, 3, 8] = some 3 := by decide

/-- 1.05: correction and damage repair cost the County nothing. -/
theorem county_pays_nothing (c : Nat) : countyCostOfCorrection c = 0 := rfl

/-- 1.05: an unauthorized oral change is not a valid change of scope. -/
theorem oral_change_invalid :
    ScopeChange.authorized ⟨false, true⟩ = false := rfl

/-- 1.05: a defect found on day 364 after the start is covered by the
minimum warranty; one found on day 365 is not. -/
example : mustCorrectUnderWarranty 0 364 minWarrantyDays = true
    ∧ mustCorrectUnderWarranty 0 365 minWarrantyDays = false := by decide

/-- 1.06: the two statements of the number of as-built sets agree. -/
theorem asbuilt_sets_stated_twice_agree : asBuiltSetsA = asBuiltSetsB := rfl

/-- 1.05 vs 1.06: whenever final acceptance and the notice of completion fall
on different days, the minimum warranty ends on different days under the two
rules. -/
theorem warranty_start_readings_differ (c : Closeout) (a n : Nat)
    (ha : c.finalAcceptance = some a) (hn : c.noticeOfCompletion = some n) (hne : a ≠ n) :
    warrantyEnd c .finalAcceptance ≠ warrantyEnd c .noticeOfCompletion := by
  simp [warrantyEnd, warrantyStart, ha, hn]
  omega

/-- 1.06: the notice of completion (and so the warranty) can issue while the
as-builts are unapproved, i.e. for a system 1.06 says is "not ... complete".
-/
theorem notice_before_complete : ∃ c : Closeout, mayIssueNotice c = true
    ∧ c.noticeOfCompletion = some 10 ∧ completeOn c 10 = false :=
  ⟨{ startupDone := true, testWithOwnerRep := true, satisfactory := true,
     noticeOfCompletion := some 10, asBuiltApproval := none, finalAcceptance := none,
     asBuiltSets := 4, cbt := true, personnelTraining := true }, rfl, rfl, rfl⟩

/-- 1.06: without the Owner's representative present the acceptance test does
not count and no notice issues. -/
theorem owner_rep_required (c : Closeout) (h : c.testWithOwnerRep = false) :
    mayIssueNotice c = false := by
  simp [mayIssueNotice, h]

/-- 1.06: three copies of shop drawings are too few. -/
theorem three_copies_short (s : ShopDrawings) (h : s.copies = 3) : s.complies = false := by
  simp [ShopDrawings.complies, h, minShopDrawingCopies]

/-- 1.06: a user's manual missing the backup chapter fails. -/
theorem user_manual_needs_backup (d : Documentation) (h : d.userManual.contains .backup = false) :
    d.complies = false := by
  simp only [Documentation.complies, userTopics, List.all_cons, h]
  simp

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(40, "****PART_1_-_GENERAL"),
   (40, "1.02_OVERVIEW"),
   (40, "1.03_INSTRUCTIONS_TO_BIDDERS"),
   (40, "1.04_SCOPE_OF_WORK"),
   (40, "1.05_GENERAL_CONDITIONS"),
   (40, "1.06_SUBMITTALS,_DOCUMENTATION,_ACCEPTANCE_AND_TRAINING")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BuildingsAutomationGeneral
