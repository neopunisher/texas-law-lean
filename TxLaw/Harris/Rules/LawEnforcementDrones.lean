import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 34: sUAS Model Law Enforcement Policy (drones)

The small Unmanned Aircraft Systems model policy for County law enforcement
(Order of 10-8-2024), §§ 1.3–8.1. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`.
§§ 1.1 (what Universal Services is), 1.2 (expected benefits), 3.2 (design
purpose) and 6.1 (introductory sentence) state no rule and are recorded as
narrative in `data/harris/coverage/C34.csv`.

Money is in cents, deadlines in hours.

Findings stated as theorems rather than settled silently:
* § 2.1 calls the policy "a recommendation" that applies only "If adopted",
  but § 2.2 says "All County and contractor operations involving sUAS shall be
  guided by" it (`model_vs_mandatory`).
* § 6.4's FAA trigger reads "damage to any property (other than the sUAS) in
  excess of $500 to repair or replace the property, whichever is lower"; read
  (as in 14 CFR 107.9) as: the lower of repair and replacement cost exceeds
  $500. Every FAA-reportable accident is also reportable to County Risk
  Management, and the County deadline (24 hours) comes first
  (`faa_reportable_implies_county`, `county_deadline_first`).
* The FAA threshold "at least serious injury" vs the County's "any injury":
  a minor injury goes to the County only (`minor_injury_county_only`).
* The numbering jumps from § 3.3 to § 5.1 (no Section 4), and the first
  definition under § 5.5 is numbered "5.51" against "5.5.2".
* Many duties are "should" (5.3 injury/damage, signal-loss settings, 5.7
  contracts, 5.9 posting, 7.2 agency training offer, 7.3 notification); they
  are modelled as recommendations and do not make a deployment noncompliant
  (`shoulds_do_not_bind`).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.LawEnforcementDrones

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- § 1.3: the missions deployments "will be in direct support of". -/
inductive Mission where
  | emergencyEvent
  | crimeSceneForensics
  | accidentForensics
  | tactical
  | officerTraining
  | firefightingSupport
  | disasterResponse
  /-- "any other mission requiring aerial surveillance". -/
  | otherAerialSurveillance
  /-- A purpose outside § 1.3. -/
  | unlisted
  deriving DecidableEq, Repr

/-- § 3.1: the FAA authority the flight relies on. -/
inductive Authority where
  /-- An FAA Certificate of Waiver or Authorization. -/
  | coa
  /-- Civil/commercial operation under 14 CFR Part 107. -/
  | part107
  | none
  deriving DecidableEq, Repr

/-- § 5.2: how the aircraft meets the Remote ID requirement. -/
inductive RemoteId where
  /-- Actively supports Remote ID (14 CFR 89). -/
  | standard
  /-- Older or non-standard aircraft complying with 14 CFR 89.115(a). -/
  | exempt89_115a
  /-- ... or 14 CFR 89.115(b). -/
  | exempt89_115b
  | noneProvided
  deriving DecidableEq, Repr

/-- § 5.3: what the aircraft is set to do on loss of signal or low power. -/
inductive FailSafe where
  | hover
  | returnToHome
  | other
  deriving DecidableEq, Repr

/-- The aircraft (§§ 5.2–5.3, 5.8). -/
structure Aircraft where
  remoteId : RemoteId := .standard
  /-- "software and/or firmware ... up to date and maintained" -/
  firmwareCurrent : Bool := true
  /-- "non-FAA approved features (e.g., lights, coloring)" -/
  nonFaaFeatures : Bool := false
  onGpsLoss : FailSafe := .hover
  onLinkLossOrLowPower : FailSafe := .returnToHome
  /-- § 5.8.2: a Dangerous Weapon attached, and with FAA Administrator
  authorization (FAA Reauthorization Act of 2018, § 363). -/
  weaponAttached : Bool := false
  faaWeaponAuthorization : Bool := false
  deriving DecidableEq, Repr

/-- A deployment and its operator (§§ 1.3, 2.3, 3.1, 5.3–5.5, 5.8, 7.2, 8.1). -/
structure Deployment where
  mission : Mission := .emergencyEvent
  inDesignatedOperationsArea : Bool := true
  authority : Authority := .part107
  /-- § 5.4: remote pilot certificate from the FAA. -/
  pilotCertified : Bool := true
  /-- § 7.2: trained on this policy and the agency's procedures. -/
  policyTrained : Bool := true
  /-- § 5.3: operated safely; distracts drivers or other aircraft. -/
  safe : Bool := true
  distracts : Bool := false
  /-- § 5.5: "an authorized purpose to collect information". -/
  authorizedPurpose : Bool := true
  /-- § 2.3: used solely to monitor First Amendment activity, and whether
  necessary to protect the people exercising those rights. -/
  solelyMonitorsProtectedActivity : Bool := false
  necessaryToProtect : Bool := false
  /-- § 5.8.1: used as an instrument of force, and to protect human life
  against serious bodily injury or death. -/
  usedAsForce : Bool := false
  protectsLife : Bool := false
  /-- §§ 2.3, 8.1: complies with federal, state and local law, including the
  Fourth Amendment and privacy laws (outside answer). -/
  lawful : Bool := true
  /-- § 7.3: approval at the level the agency set. -/
  approvedAtAgencyLevel : Bool := true
  deriving DecidableEq, Repr

/-- An accident (§ 6.4). Money in cents. -/
structure Accident where
  seriousInjury : Bool := false
  anyInjury : Bool := false
  lossOfConsciousness : Bool := false
  /-- Damage to property other than the sUAS: repair and replacement cost. -/
  repairCost : Nat := 0
  replaceCost : Nat := 0
  deriving DecidableEq, Repr

/-- Data handling (§§ 5.5–5.6). -/
structure DataHandling where
  /-- Incidentally collected PII or sensitive data. -/
  incidentalPii : Bool := false
  /-- All PII and sensitive data removed from raw footage. -/
  piiRemoved : Bool := true
  /-- Raw footage access limited to authorized staff. -/
  accessRestricted : Bool := true
  /-- Raw data distributed only to authorized departments for cleansing and
  processing. -/
  distributedOnlyForProcessing : Bool := true
  /-- Archived per the Records Retention Schedule (advised only). -/
  archivedPerSchedule : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 1.3: a deployment's mission is one listed, "within a Designated
Operations Area". -/
def missionPermitted (d : Deployment) : Bool :=
  d.mission != .unlisted && d.inDesignatedOperationsArea

/-- § 1.4: sUAS may be integrated with manned aircraft "when doing so provides
a more effective response". -/
def mayIntegrateWithManned (moreEffective : Bool) : Bool := moreEffective

/-- § 1.5 and § 2.1: a department "may adopt it in its current form or use it
as a model reference"; it applies only "If adopted". -/
def appliesUnder21 (adopted : Bool) : Bool := adopted

/-- § 2.2: "All County and contractor operations involving sUAS shall be
guided by the current sUAS Model Law Enforcement Policy." -/
def appliesUnder22 (_adopted : Bool) : Bool := true

/-- § 2.1: whom it reaches if adopted: officials, managers, employees and
service providers that supply, develop, implement, administer or use County
sUAS. -/
inductive Covered where
  | official | manager | employee | vendor | contractor | consultant | commercialEntity
  deriving DecidableEq, Repr

/-- § 2.3: never "solely for monitoring activities protected by the First
Amendment ... except as necessary to protect people who are exercising their
constitutional rights". -/
def s2_3_ok (d : Deployment) : Bool :=
  !(d.solelyMonitorsProtectedActivity && !d.necessaryToProtect) && d.lawful

/-- § 3.1: missions as permitted by a COA or under Part 107 (and in compliance
with Part 89, see § 5.2). -/
def s3_1_ok (d : Deployment) : Bool := d.authority != .none

/-- § 5.4: operators "must obtain remote pilot certifications from the FAA ...
unless the agency is operating under an FAA approved COA". -/
def s5_4_ok (d : Deployment) : Bool := d.pilotCertified || d.authority == .coa

/-- § 5.2: Remote ID or an 89.115 exemption, and current firmware. -/
def s5_2_ok (a : Aircraft) : Bool := a.remoteId != .noneProvided && a.firmwareCurrent

/-- § 5.3, the "must"/"may not" parts: operated safely, no non-FAA features,
no distracting drivers or aircraft. -/
def s5_3_ok (a : Aircraft) (d : Deployment) : Bool :=
  d.safe && !a.nonFaaFeatures && !d.distracts

/-- § 5.3, the "should" parts: hover on GPS loss; return home or hover on link
loss or low power. -/
def s5_3_recommended (a : Aircraft) : Bool :=
  a.onGpsLoss == .hover && a.onLinkLossOrLowPower != .other

/-- § 5.5: an authorized purpose. -/
def s5_5_ok (d : Deployment) : Bool := d.authorizedPurpose

/-- § 5.5: incidentally collected PII or sensitive data must be removed; § 5.6:
raw footage access restricted and distribution only for processing. -/
def dataOk (h : DataHandling) : Bool :=
  (!h.incidentalPii || h.piiRemoved) && h.accessRestricted && h.distributedOnlyForProcessing

/-- § 5.8.1–5.8.2: force only to protect life; a dangerous weapon only with
FAA authorization. -/
def s5_8_ok (a : Aircraft) (d : Deployment) : Bool :=
  (!d.usedAsForce || d.protectsLife) && (!a.weaponAttached || a.faaWeaponAuthorization)

/-- § 7.2: those who manage, supervise, maintain, fly or otherwise use sUAS
"must receive training on this policy and the agency-specific ... procedures". -/
def s7_2_ok (d : Deployment) : Bool := d.policyTrained

/-- § 7.3: approval authority "set at an appropriate and consistent level
within each agency". -/
def s7_3_ok (d : Deployment) : Bool := d.approvedAtAgencyLevel

/-- Every binding requirement for one flight. -/
def compliant (a : Aircraft) (d : Deployment) : Bool :=
  missionPermitted d && s2_3_ok d && s3_1_ok d && s5_2_ok a && s5_3_ok a d &&
    s5_4_ok d && s5_5_ok d && s5_8_ok a d && s7_2_ok d && s7_3_ok d

/-- § 3.3: unauthorized use or activities inconsistent with the policy "may
subject an employee to discipline, up to and including termination". -/
inductive Discipline where
  | none | lesser | termination
  deriving DecidableEq, Repr

def disciplineAvailable (a : Aircraft) (d : Deployment) : List Discipline :=
  if compliant a d then [.none] else [.none, .lesser, .termination]

/-! ### § 6.4: accident reports -/

/-- The FAA property threshold: $500, in cents. -/
def faaPropertyThreshold : Nat := 500_00

/-- "to repair or replace the property, whichever is lower". -/
def damageCost (x : Accident) : Nat := min x.repairCost x.replaceCost

/-- § 6.4 ¶2 (14 CFR 107.9): report to the FAA "within ten (10) days". -/
def faaReportable (x : Accident) : Bool :=
  x.seriousInjury || x.lossOfConsciousness || faaPropertyThreshold < damageCost x

def faaDeadlineHours : Nat := 10 * 24

/-- § 6.4 ¶3: report to Harris County Risk Management "within 24 hours" for
"any injury", loss of consciousness, or damage to any property other than the
sUAS. Choice: a serious injury is an injury. -/
def countyReportable (x : Accident) : Bool :=
  x.anyInjury || x.seriousInjury || x.lossOfConsciousness || 0 < damageCost x

def countyDeadlineHours : Nat := 24

/-! ### §§ 5.7, 5.9, 6.2–6.4, 7.1 roles and recommendations -/

/-- § 6.2: elected and appointed officials and department heads ensure
departments comply; § 6.3: the Program Coordinator is responsible for agency
employees' activities and the program; § 6.4: all personnel abide by law and
policy and report accidents; § 7.1: all personnel and contractors "accept
responsibility" for their decisions. -/
inductive Role where
  | officialOrHead
  | programCoordinator
  | personnel
  | contractor
  deriving DecidableEq, Repr

/-- The duties each role carries. -/
def duties : Role → List String
  | .officialOrHead => ["ensure departments comply (6.2)"]
  | .programCoordinator => ["employees' activities and performance (6.3)", "sUAS operation (6.3)",
      "program management (6.3)", "deployment/return notifications when practical (7.3)"]
  | .personnel => ["abide by law and County sUAS policy (6.4)", "report to FAA (6.4)",
      "report to Risk Management (6.4)", "accept responsibility (7.1)", "training (7.2)"]
  | .contractor => ["accept responsibility (7.1)", "training (7.2)"]

/-- Recommendations ("should"): § 5.7 contracts consider attaching the policy;
§ 5.9 agencies post their policy on their website; § 7.2 each agency defines
and offers the training; § 7.3 deployment and return notifications. -/
structure Recommendations where
  contractAttachesPolicy : Bool := false
  policyPostedOnline : Bool := false
  agencyOffersTraining : Bool := false
  notifiesCoordinator : Bool := false
  deriving DecidableEq, Repr

/-- § 5.1: department policies "must be consistent with this policy and comply
with all state and federal laws and regulations, and with all state and federal
constitutional guarantees" (FAA requirements at https://www.faa.gov/uas/). -/
def departmentPolicyOk (consistent lawful : Bool) : Bool := consistent && lawful

/-! ## 3. Statements and proofs -/

/-- **§ 2.1 against § 2.2**: for a department that has not adopted the
policy, § 2.1 says it does not apply and § 2.2 says it guides all operations. -/
theorem model_vs_mandatory : appliesUnder21 false ≠ appliesUnder22 false := by decide

/-- **Every FAA-reportable accident is reportable to the County.** -/
theorem faa_reportable_implies_county (x : Accident) (h : faaReportable x = true) :
    countyReportable x = true := by
  simp only [faaReportable, countyReportable, Bool.or_eq_true, decide_eq_true_eq] at *
  rcases h with (h | h) | h
  · simp [h]
  · simp [h]
  · right; unfold faaPropertyThreshold at h; omega

/-- The County deadline comes ten times sooner. -/
theorem county_deadline_first : countyDeadlineHours * 10 = faaDeadlineHours := by decide

/-- **A minor injury goes to the County only.** -/
theorem minor_injury_county_only :
    let x : Accident := { anyInjury := true }
    faaReportable x = false ∧ countyReportable x = true := by decide

/-- "Whichever is lower": $800 to repair but $400 to replace is not
FAA-reportable; $600 each is. -/
theorem whichever_lower :
    faaReportable { repairCost := 800_00, replaceCost := 400_00 } = false ∧
    faaReportable { repairCost := 600_00, replaceCost := 600_00 } = true := by decide

/-- **"Should" does not bind**: a compliant deployment stays compliant whatever
fail-safe settings or recommendations are followed. -/
theorem shoulds_do_not_bind (a : Aircraft) (d : Deployment) (f g : FailSafe)
    (h : compliant a d = true) :
    compliant { a with onGpsLoss := f, onLinkLossOrLowPower := g } d = true := by
  simpa [compliant, s5_2_ok, s5_3_ok, s5_8_ok] using h

/-- Under a COA the operator needs no FAA remote pilot certificate. -/
theorem coa_waives_certificate (d : Deployment) (h : d.authority = .coa) : s5_4_ok d = true := by
  simp [s5_4_ok, h]

/-- An armed drone without FAA authorization is never compliant. -/
theorem weapon_needs_faa (a : Aircraft) (d : Deployment) (hw : a.weaponAttached = true)
    (hf : a.faaWeaponAuthorization = false) : compliant a d = false := by
  simp [compliant, s5_8_ok, hw, hf]

/-- Watching a lawful protest solely to monitor it is barred, unless necessary
to protect the protesters. -/
theorem first_amendment :
    compliant {} { solelyMonitorsProtectedActivity := true } = false ∧
    compliant {} { solelyMonitorsProtectedActivity := true, necessaryToProtect := true } = true := by
  decide

/-- Force is allowed only to protect life. -/
theorem force_only_for_life :
    compliant {} { usedAsForce := true } = false ∧
    compliant {} { usedAsForce := true, protectsLife := true } = true := by decide

/-- A noncompliant flight exposes the employee to termination. -/
theorem noncompliant_termination (a : Aircraft) (d : Deployment) (h : compliant a d = false) :
    Discipline.termination ∈ disciplineAvailable a d := by
  simp [disciplineAvailable, h]

/-- Footage with incidental PII that is not scrubbed fails § 5.5. -/
example : dataOk { incidentalPii := true, piiRemoved := false } = false := by decide
-- The default flight (emergency, Part 107, certified pilot) complies.
example : compliant {} {} = true := by decide
-- An unlisted purpose does not.
example : compliant {} { mission := .unlisted } = false := by decide
-- An older aircraft under 89.115(b) meets § 5.2.
example : s5_2_ok { remoteId := .exempt89_115b } = true := by decide

/-! ### Citations -/

def countyCites : List (Nat × String) :=
  [(34, "1.3_Direct_Support"),
   (34, "1.4_SUAS_Operations"),
   (34, "1.5_Template"),
   (34, "2.1_Model_Policy"),
   (34, "2.2_All_Operations"),
   (34, "2.3_All_Laws_Apply"),
   (34, "3.1_Support_Law_Enforcement"),
   (34, "3.3_Penalties"),
   (34, "5.1_Privacy_And_Safety_Of_Residents"),
   (34, "5.2_Specifications"),
   (34, "5.3_Safety"),
   (34, "5.4_Training"),
   (34, "5.5_Privacy"),
   (34, "5.6_Data_Security"),
   (34, "5.7_Contractors"),
   (34, "5.8_Prohibited_Use"),
   (34, "5.9_Accessibility_/_Transparency_To_The_General_Public"),
   (34, "6.2_Elected_And_Appointed_Officials_And_Department_Heads"),
   (34, "6.3_Program_Coordinator"),
   (34, "6.4_Law_Enforcement_Employees,_Contractors_And_Vendors"),
   (34, "7.1_Promote_Accountability"),
   (34, "7.2_Training_And_Supervision"),
   (34, "7.3_Approval_Of_Authority"),
   (34, "8.1_Compliance_With_Law")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.LawEnforcementDrones
