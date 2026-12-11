import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42: OSSF licensees, enforcement, Table IX, figures

Second part of `BuildingOSSFOperations` (the county's OSSF order of
5-5-2009 adopting 30 TAC ch. 285). Covers § 285.50 (who must be licensed),
§§ 285.60–285.64 (duties of site evaluators, installers, designated
representatives, apprentices, maintenance providers and technicians),
§ 285.65 (suspension and revocation), § 285.70 (owners of malfunctioning
OSSFs), § 285.71 (authorized agent enforcement), Table IX (system
designation), and the figures of § 285.90 whose text gives rules or form
content (the list itself, Figure 2's deed certification and Harris
"Affidavit to the Public", Figure 3's testing record and Harris
"Acknowledgment of Testing Requirements"). Written only from the text in
`data/derived/harris/text.jsonl` (chapter 42), in three passes: types; the
text clause by clause; statements and proofs.

**Units.** Periods in days, hours or months as named; money in cents;
frequencies per year.

**Not modelled:** the licensing procedures of 30 TAC ch. 30 (named by
§ 285.50(a), not in the text); Tex. Water Code § 7.303's own grounds; the
drawings of Figures 1 and 4–9 (title only in the text; recorded as external).
A duty list is modelled as a structure of the facts it asks about with a
`…Ok` test; this is a reading aid, not legal advice.

Findings stated as theorems or comments:
* § 285.70(a): a third notice in 12 months fits both "at least once" (20th
  day) and "at least twice" (10th day); the deadlines are read as the
  earliest that applies (`repair_deadline_overlap`).
* § 285.70(b) says an agent or the commission "require" (no "may"); read as
  permissive, as subsection (c)'s "If … requires" suggests.
* § 285.65: failing to submit reports for an individual OSSF in a 12-month
  period is a ground both for suspension and for revocation
  (`report_ground_both`); eight months without maintenance suspends, twelve
  revokes (`maintenance_revoke_implies_suspend`).
* § 285.65(b) speaks of "a maintenance company's registration", which no
  section creates (§ 285.50(j) licenses providers and registers technicians);
  it cites "Tex. Water Code Ann. § 7.303 of this title"; and has "form someone".
* The conflict-of-interest lists differ: § 285.50(g) bars working "for an
  OSSF maintenance provider or maintenance technician"; § 285.62(19) only
  "for an OSSF maintenance provider" (`conflict_lists_differ`).
* The designated representative's 30-day complaint duty in § 285.65 matches
  § 285.71's 30 days (`complaint_days_agree`); the 72-hour emergency notice of
  § 285.61 matches § 285.35 (`emergency_hours_agree`).
* Every licensee keeps the executive director informed of address changes
  within 30 days (`address_days_uniform`).
* Table IX: Installer I may build every standard system except the lined ET
  bed, and soil substitution is the only engineered (R.S./P.E.) system an
  Installer I may build (`installerI_rows`); an Installer II may build every
  listed row (`installerII_all`). "Any Other Subsurface Disposal System" is
  left to the executive director (footnote 1).
* § 285.90's list says Figure 2 is "Replaced with Harris County's Affidavit To
  The Public", but the Figure 2 heading says "Replace with Harris County's
  'Acknowledgement of Testing Requirements'", which § 285.90 assigns to
  Figure 3 (`figure2_replacement_conflict`).
* The Harris affidavit gives the Permit Group's address as Suite 146 in the
  body and Suite 120 in the recorder note (`affidavit_suite_mismatch`); its
  phone number "(713) 056-3000" has an exchange beginning with 0.
* The Harris acknowledgment's quarterly/monthly chlorine and pH schedule
  matches Harris Table IV (4 a year residential, 12 commercial) and its
  initial two-year contract matches § 285.7(c) (`acknowledgment_matches`).
-/

namespace TxLaw.Harris.Rules.BuildingOSSFOperations2

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The licensed or registered roles of § 285.50. -/
inductive Role where
  | installer | designatedRep | apprentice | siteEvaluator
  | maintenanceProvider | maintenanceTech
  deriving DecidableEq, Repr

/-- Installer classes, § 285.50(h)–(i). -/
inductive InstallerClass where
  | I | II
  deriving DecidableEq, Repr

/-- OSSF-related activities a permitting authority's people may not do in its
jurisdiction (§§ 285.50(g), 285.62(19)). -/
inductive Activity where
  | apprentice | installer | forMaintenanceProvider | forMaintenanceTech
  | siteEvaluator | otherRegulated
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 285.50 General requirements -/

/-- What an individual is doing, for § 285.50(b)–(e), (j). -/
structure Work where
  role : Role
  /-- Works under the direct supervision of a licensed installer or
  registered apprentice (§ 285.50(b)). -/
  supervised : Bool := false
  /-- Exempt under 30 TAC § 30.244 (not in the text; an input). -/
  exempt30_244 : Bool := false
  isPE : Bool := false
  deriving DecidableEq, Repr

/-- § 285.50(b)–(e), (j): must this individual hold a credential of their own? -/
def needsCredential (w : Work) : Bool :=
  match w.role with
  | .installer => !w.supervised && !w.exempt30_244
  | .siteEvaluator => !w.isPE
  | _ => true

/-- § 285.50(c): advertising as a designated representative needs both the
license and employment, appointment or contract with an authorized agent. -/
def mayAdvertiseAsDR (licensed engagedByAgent : Bool) : Bool := licensed && engagedByAgent

/-- § 285.50(f): presence at inspection, when the permitting authority requires it. -/
def presenceOk (required installerOrApprenticePresent : Bool) : Bool :=
  !required || installerOrApprenticePresent

/-- § 285.50(g): barred activities for anyone acting for a permitting authority. -/
def barred_285_50 : List Activity :=
  [.apprentice, .installer, .forMaintenanceProvider, .forMaintenanceTech,
   .siteEvaluator, .otherRegulated]

/-! ### Table IX OSSF system designation -/

/-- Table IX "System Type". -/
inductive SysType where
  | standard | proprietary | nonStandard | unspecified
  deriving DecidableEq, Repr

/-- Table IX "Planning material to be prepared by R.S. or P.E." -/
inductive Planner where
  | no | yes | engineerOnly
  /-- Footnote 1: "Determined by the executive director based upon review
  required by § 285.5(b)(2)". -/
  | byED
  deriving DecidableEq, Repr

/-- Table IX "Installer requirements". -/
inductive InstallerReq where
  | IorII | II
  | byED
  deriving DecidableEq, Repr

/-- Table IX rows, in order. -/
inductive System where
  | stAbsorptive | stETUnlined | stETLined | stPumped | stLeaching | stGravelless
  | stLPD | stMound | stSoilSubstitution | stSecondaryFilterSurface
  | aerAbsorptive | aerET | aerLeaching | aerGravelless | aerFilterDrip | aerLPD
  | aerMound | aerSurface
  | otherTreatment | otherSubsurface | otherSurface | nonStdWhenSecondary | holdingTank
  deriving DecidableEq, Repr

def allSystems : List System :=
  [.stAbsorptive, .stETUnlined, .stETLined, .stPumped, .stLeaching, .stGravelless,
   .stLPD, .stMound, .stSoilSubstitution, .stSecondaryFilterSurface,
   .aerAbsorptive, .aerET, .aerLeaching, .aerGravelless, .aerFilterDrip, .aerLPD,
   .aerMound, .aerSurface,
   .otherTreatment, .otherSubsurface, .otherSurface, .nonStdWhenSecondary, .holdingTank]

/-- Table IX, row by row: (type, planner, installer). -/
def tableIX : System → SysType × Planner × InstallerReq
  | .stAbsorptive => (.standard, .no, .IorII)
  | .stETUnlined => (.standard, .no, .IorII)
  | .stETLined => (.standard, .no, .II)
  | .stPumped => (.standard, .no, .IorII)
  | .stLeaching => (.proprietary, .no, .IorII)
  | .stGravelless => (.proprietary, .no, .IorII)
  | .stLPD => (.nonStandard, .yes, .II)
  | .stMound => (.nonStandard, .yes, .II)
  | .stSoilSubstitution => (.nonStandard, .yes, .IorII)
  | .stSecondaryFilterSurface => (.nonStandard, .yes, .II)
  | .aerAbsorptive => (.proprietary, .yes, .II)
  | .aerET => (.proprietary, .yes, .II)
  | .aerLeaching => (.proprietary, .yes, .II)
  | .aerGravelless => (.proprietary, .yes, .II)
  | .aerFilterDrip => (.proprietary, .yes, .II)
  | .aerLPD => (.proprietary, .yes, .II)
  | .aerMound => (.proprietary, .yes, .II)
  | .aerSurface => (.proprietary, .yes, .II)
  | .otherTreatment => (.unspecified, .yes, .II)
  | .otherSubsurface => (.unspecified, .byED, .byED)
  | .otherSurface => (.unspecified, .yes, .II)
  | .nonStdWhenSecondary => (.nonStandard, .engineerOnly, .II)
  | .holdingTank => (.unspecified, .no, .IorII)

/-- § 285.50(h)–(i) with Table IX: may this installer build the system?
`edAllows` is the executive director's determination for footnote-1 rows. -/
def mayInstall (c : InstallerClass) (s : System) (edAllows : Bool := false) : Bool :=
  match (tableIX s).2.2, c with
  | .IorII, _ => true
  | .II, .II => true
  | .II, .I => false
  | .byED, _ => edAllows

/-- Table IX footnote 2: "The site evaluation is required to be performed by
either a site evaluator or a professional engineer." -/
def siteEvaluationBy (siteEvaluator pe : Bool) : Bool := siteEvaluator || pe

/-! ### §§ 285.60–285.64 Duties -/

/-- §§ 285.60(6), 285.61(14), 285.62(21), 285.63(5), 285.64(a)(4), (b)(5):
address and phone changes reported in writing within 30 days. -/
def addressChangeDays : Role → Nat
  | _ => 30

def addressChangeOk (r : Role) (daysAfterChange : Nat) : Bool :=
  daysAfterChange ≤ addressChangeDays r

/-- § 285.60: a site evaluator's duties. -/
structure SiteEvaluator where
  licensed : Bool
  recordsNumber : Bool
  truthful : Bool
  /-- The license was granted on the basis of a PE, sanitarian, geoscientist
  or soil scientist credential. -/
  grantedOnCredential : Bool
  credentialCurrent : Bool
  visitsAndTestsSite : Bool
  deriving DecidableEq, Repr

def siteEvaluatorOk (s : SiteEvaluator) : Bool :=
  s.licensed && s.recordsNumber && s.truthful && (!s.grantedOnCredential || s.credentialCurrent) &&
  s.visitsAndTestsSite

/-- § 285.61: an installer's duties that are facts of one job. -/
structure InstallerJob where
  licensed : Bool := true
  permitRequired : Bool := true
  /-- Has documentation of the authorization to construct. -/
  hasATC : Bool := true
  notifiedStart : Bool := true
  meetsChapter : Bool := true
  /-- Construction is the authorized system at the evaluated location. -/
  asAuthorized : Bool := true
  /-- Site or soil made the plans impossible and the installer kept going. -/
  continuedDespiteImpossible : Bool := false
  /-- Work days on the job. -/
  workDays : Nat := 1
  /-- Work days the installer was present. -/
  installerDays : Nat := 1
  /-- Work days on which only an apprentice was present (the rest: nobody). -/
  apprenticeOnlyDays : Nat := 0
  requestedInspections : Bool := true
  alteredAfterFinal : Bool := false
  /-- Hours from starting an emergency repair to the written statement, if any. -/
  emergencyStatementHours : Option Nat := none
  emergencyRepair : Bool := false
  /-- Harris insertion: plans, contracts, manifests, well and material data
  kept on site until all inspections are done. -/
  documentsOnSite : Bool := true
  deriving DecidableEq, Repr

/-- § 285.61(15)–(16). The installer is "present … or … represented by an
apprentice" on every work day, and present "at least once each work day" when
an apprentice supervises: together, present every work day. Read so, an
apprentice-only day breaks the second clause. -/
def installerPresenceOk (j : InstallerJob) : Bool :=
  j.installerDays = j.workDays

def installerJobOk (j : InstallerJob) : Bool :=
  j.licensed && (!j.permitRequired || (j.hasATC && j.notifiedStart)) && j.meetsChapter &&
  j.asAuthorized && !j.continuedDespiteImpossible && installerPresenceOk j &&
  j.requestedInspections && !j.alteredAfterFinal &&
  (!j.emergencyRepair || match j.emergencyStatementHours with
    | some h => h ≤ 72
    | none => false) &&
  j.documentsOnSite

/-- § 285.61(13): the emergency statement window, hours. -/
def installerEmergencyHours : Nat := 72

/-- § 285.35(b) emergency notice, hours (restated from the companion block). -/
def sec285_35Hours : Nat := 72

/-- § 285.62(19): what a designated representative may not do in the agent's
jurisdiction while engaged by it. -/
def barred_285_62 : List Activity :=
  [.apprentice, .installer, .forMaintenanceProvider, .siteEvaluator, .otherRegulated]

/-- § 285.62: the designated representative's duties for one permit. -/
structure DRPermit where
  licensed : Bool
  engagedByAgent : Bool
  /-- Verified installer license and class before the initial inspection. -/
  verifiedInstaller : Bool
  /-- Approved only conforming plans and construction. -/
  approvedOnlyConforming : Bool
  /-- Verified the maintenance contract (§ 285.7(c)) where one is needed. -/
  verifiedContract : Bool
  /-- Paid for OSSF services in the jurisdiction only by the agent. -/
  paidOnlyByAgent : Bool
  /-- Activities done in the jurisdiction outside the job. -/
  sideWork : List Activity
  /-- Paid OSSF work outside the jurisdiction, with written permission on file. -/
  outsideWork : Bool
  outsidePermission : Bool
  deriving DecidableEq, Repr

def drOk (d : DRPermit) : Bool :=
  d.licensed && d.engagedByAgent && d.verifiedInstaller && d.approvedOnlyConforming &&
  d.verifiedContract && d.paidOnlyByAgent &&
  d.sideWork.all (fun a => !barred_285_62.contains a) &&
  (!d.outsideWork || d.outsidePermission)

/-- § 285.63: an apprentice. -/
structure Apprentice where
  registered : Bool
  /-- Working under direct supervision, or in direct communication, with
  the supervising installer. -/
  supervisedOrInContact : Bool
  paidOnlyBySupervisor : Bool
  actsAsInstaller : Bool
  deriving DecidableEq, Repr

def apprenticeOk (a : Apprentice) : Bool :=
  a.registered && a.supervisedOrInContact && a.paidOnlyBySupervisor && !a.actsAsInstaller

/-- § 285.64(b): a maintenance technician. -/
structure Technician where
  licensed : Bool
  supervisedOrInContact : Bool
  paidOnlyByProvider : Bool
  portraysAsProvider : Bool
  deriving DecidableEq, Repr

def technicianOk (t : Technician) : Bool :=
  t.licensed && t.supervisedOrInContact && t.paidOnlyByProvider && !t.portraysAsProvider

/-! ### § 285.65 Suspension and revocation -/

/-- A maintenance provider's record. -/
structure ProviderRecord where
  /-- Longest run of consecutive months with required maintenance not done
  on some OSSF (missing records count as not done). -/
  monthsUnmaintained : Nat
  /-- Some OSSF had its § 285.7(d) reports not properly submitted within a
  12-month period. -/
  missedReportsOneOSSF12 : Bool
  /-- Required reports not properly submitted over the worst two-year window. -/
  missedReports2y : Nat
  deriving DecidableEq, Repr

/-- § 285.65(a)(1). -/
def providerSuspendable (r : ProviderRecord) : Bool :=
  8 ≤ r.monthsUnmaintained || r.missedReportsOneOSSF12 || 4 ≤ r.missedReports2y

/-- § 285.65(b)(6): "failing to perform required maintenance on an aerobic
OSSF in a 12-month period" — read as a whole 12-month run with none done
(the text does not say consecutive; this is the narrower reading); or
failing to submit reports "for an individual homeowner in any consecutive
12-month period". -/
def providerRevocable (r : ProviderRecord) : Bool :=
  12 ≤ r.monthsUnmaintained || r.missedReportsOneOSSF12

/-- § 285.65(a)(2): designated representative suspension. -/
def drSuspendable (verifiedInstaller : Bool) (complaintDays : Nat) (enforcedOrder : Bool) : Bool :=
  !verifiedInstaller || 30 < complaintDays || !enforcedOrder

/-- § 285.65(b)(1): installer revocation. -/
def installerRevocable (builtNonCompliant builtWithoutRequiredPermit : Bool) : Bool :=
  builtNonCompliant || builtWithoutRequiredPermit

/-- § 285.65(b)(2): designated representative revocation; `practiced` lists
what the DR did in the agent's jurisdiction while engaged. -/
def barred_285_65 : List Activity :=
  [.apprentice, .forMaintenanceProvider, .forMaintenanceTech, .siteEvaluator, .installer]

def drRevocable (approvedNonConforming : Bool) (practiced : List Activity) : Bool :=
  approvedNonConforming || practiced.any barred_285_65.contains

/-- § 285.65(b)(3): a site evaluator's license can be revoked for letting the
underlying credential lapse. -/
def siteEvaluatorRevocable (grantedOnCredential credentialCurrent : Bool) : Bool :=
  grantedOnCredential && !credentialCurrent

/-- § 285.65(b)(4)–(5), (7): apprentice and technician revocation is the
breach of their § 285.63 / § 285.64(b) duties that the list names. -/
def apprenticeRevocable (a : Apprentice) : Bool :=
  (a.actsAsInstaller || !a.supervisedOrInContact) || !a.paidOnlyBySupervisor

def technicianRevocable (t : Technician) : Bool :=
  t.portraysAsProvider || !t.supervisedOrInContact || !t.paidOnlyByProvider

/-! ### § 285.70 Malfunctioning OSSFs -/

/-- § 285.70(a)(1)–(3): days after notice by which repair must start, given
the notices in the previous 12 months. The bands overlap (two notices are
also "at least once"); the earliest applicable deadline is taken. -/
def repairDeadline (priorNotices : Nat) : Nat :=
  if 2 ≤ priorNotices then 10 else if 1 ≤ priorNotices then 20 else 30

/-- The three clauses separately: each gives a deadline if its condition holds. -/
def clauseDeadlines (priorNotices : Nat) : List Nat :=
  (if priorNotices = 0 then [30] else []) ++ (if 1 ≤ priorNotices then [20] else []) ++
  (if 2 ≤ priorNotices then [10] else [])

/-- § 285.70(b): when an agent or the commission may require a homeowner who
maintains his own aerobic single-family system to contract for maintenance.
`countyPop` is the county's population (not in the text; Harris County's is
an input). -/
def mayRequireContract (countyPop : Nat) (selfMaintained aerobic singleFamily : Bool)
    (daysToCorrect : Option Nat) (repeatBeforeThirdAnniversary : Bool) : Bool :=
  40000 ≤ countyPop && selfMaintained && aerobic && singleFamily &&
  ((match daysToCorrect with
    | some d => 10 < d
    | none => true) || repeatBeforeThirdAnniversary)

/-- § 285.70(c): what the order may then ask of the maintenance provider. -/
structure ContractTerms where
  inspectAtIntervals : Bool
  reportToAgent : Bool
  copyToOwner : Bool
  deriving DecidableEq, Repr

/-! ### § 285.71 Authorized agent enforcement -/

/-- § 285.71(a): investigate within 30 days after receipt. -/
def complaintDays : Nat := 30

def complaintHandled (daysToInvestigate : Nat) (notifiedComplainant actedOnViolations : Bool) : Bool :=
  daysToInvestigate ≤ complaintDays && notifiedComplainant && actedOnViolations

/-- § 285.71(b): a conviction or judgment on an (a)(1)–(2) complaint goes to
the executive director. -/
def sendJudgment (convicted complaintAgainstLicensee : Bool) : Bool :=
  convicted && complaintAgainstLicensee

/-- § 285.71(c): referral to the executive director, in writing, after a
documented investigation, if circumstances are unusual or the agent cannot act. -/
def mayRefer (investigationDocumented unusualOrUnable inWriting : Bool) : Bool :=
  investigationDocumented && unusualOrUnable && inWriting

/-! ### § 285.90 Figures -/

/-- § 285.90's list: figure number, title, and the Harris replacement it
names (if any). -/
def figures : List (Nat × String × Option String) :=
  [(1, "Maximum Application Rates for Surface Application of Treated Effluent in Texas", none),
   (2, "Model Deed and Affidavit Language", some "Affidavit To The Public"),
   (3, "Sample Testing and Reporting Record", some "Acknowledgement of Testing Requirements"),
   (4, "Typical Drainfields - Sectional View", none),
   (5, "Typical Drainfields", none),
   (6, "Two Compartment Septic Tank", none),
   (7, "Two Septic Tanks in Series", none),
   (8, "Intermittent Sand Filters", none),
   (9, "Intermittent Sand Filter Underdrain and Pumpwell", none)]

/-- The replacement named in the Figure 2 heading itself. -/
def figure2HeadingReplacement : String := "Acknowledgement of Testing Requirements"

/-- Figure 2, state model: deed certification of an OSSF needing a
maintenance contract. A signed contract goes to the permitting authority
"within 30 days after the property has been transferred". -/
def deedContractDays : Nat := 30

/-- Figure 2, Harris "Affidavit to the Public": what the owner undertakes. -/
structure Affidavit where
  /-- Subsurface system: immediate correction of surfacing effluent on notice. -/
  correctsSurfacing : Bool
  /-- Proprietary, secondary or non-standard: maintenance agreement for the
  life of the system, Engineering Division told when it changes companies. -/
  lifeMaintenance : Bool
  notifiesChange : Bool
  /-- Requests transfer of the license on sale. -/
  requestsTransfer : Bool
  deriving DecidableEq, Repr

inductive Treatment where
  | subsurfaceStandard | proprietary | secondary | nonStandard
  deriving DecidableEq, Repr

def affidavitKept (t : Treatment) (a : Affidavit) : Bool :=
  a.requestsTransfer &&
  match t with
  | .subsurfaceStandard => a.correctsSurfacing
  | _ => a.lifeMaintenance && a.notifiesChange

/-- Figure 2, Harris: failure "will result in the filing of a complaint with
the Justice of the Peace Court". -/
def affidavitBreachConsequence : String := "complaint in Justice of the Peace Court"

/-- The Permit Group's suite in the affidavit body and in the recorder note. -/
def affidavitSuiteBody : Nat := 146
def affidavitSuiteRecorder : Nat := 120

/-- Figure 3, state record: copy 1 kept by the maintenance company (or the
maintaining homeowner), copy 2 to the permitting authority, copy 3 (if
applicable) to the owner. -/
inductive Recipient where
  | maintainer | permittingAuthority | owner
  deriving DecidableEq, Repr

def recordCopies : List Recipient := [.maintainer, .permittingAuthority, .owner]

/-- Figure 3, state record: the frequencies the form offers, per year
("daily, weekly, monthly, quarterly, every 4 months"). -/
def formFrequencies : List Nat := [365, 52, 12, 4, 3]

/-- Figure 3, state record: the grab tests on the form. -/
def formTests : List String := ["BOD", "TSS", "Cl2", "Fecal Coliform"]

/-- Figure 3, Harris acknowledgment: tests per year. -/
inductive Test where
  | bod5 | tss | chlorineOrFecal | pH
  deriving DecidableEq, Repr

def ackTestsPerYear (t : Test) (residential : Bool) : Nat :=
  match t with
  | .bod5 | .tss => 1
  | .chlorineOrFecal | .pH => if residential then 4 else 12

/-- Figure 3, Harris: "an initial two-year prepaid maintenance contract",
and a certified operator for the system's whole life. -/
def ackInitialContractYears : Nat := 2

/-- Figure 3, Harris: a fine "of up to $200.00 per day", cents. -/
def ackMaxFinePerDay : Cents := 200_00

def ackMaxFine (days : Nat) : Nat := 200_00 * days

/-- Values from `OnSiteSewage` restated so this block stands alone: Harris
Table IV surface-application visits a year (`harrisSurfacePerYear`) and
§ 285.7(c)'s initial service policy (`initialPolicyYears`). -/
def harrisTableIVPerYear (singleFamily : Bool) : Nat := if singleFamily then 4 else 12
def policyYears_285_7 : Nat := 2

/-! ### Citations -/

def countyCites : List (Nat × String) :=
  [(42, "Section_285.50_General_Requirements"),
   (42, "Section_285.60_Duties_And_Responsibilities_Of_Site_Evaluators"),
   (42, "Section_285.61_Duties_And_Responsibilities_Of_Installers"),
   (42, "Section_285.62_Duties_And_Responsibilities_Of_Designated_Representatives"),
   (42, "Section_285.63_Duties_And_Responsibilities_Of_Registered_Apprentices"),
   (42, "Section_285.64_Duties_And_Responsibilities_Of_Maintenance_Providers_And_Maintenance_Technicians"),
   (42, "Section_285.65_Suspension_Or_Revocation_Of_License_Or_Registration"),
   (42, "Section_285.70_Duties_Of_Owners_With_Malfunctioning_OSSFs"),
   (42, "Section_285.71_Authorized_Agent_Enforcement_Of_OSSFs"),
   (42, "Section_285.90_Figures"),
   (42, "Figure:_30_TAC_Section_285.90(2)"),
   (42, "Figure:_30_TAC_Section_285.90(3)"),
   (42, "Table_IX_OSSF_System_Designation")]

#guard countyCitesExist countyCites

/-! ## 3. Statements and proofs -/

/-- A professional engineer needs no site evaluator license; anyone else does. -/
theorem pe_no_site_license :
    needsCredential { role := .siteEvaluator, isPE := true } = false ∧
    needsCredential { role := .siteEvaluator } = true := by decide

/-- Helpers under a licensed installer's direct supervision need no license. -/
theorem helpers_unlicensed : needsCredential { role := .installer, supervised := true } = false := rfl

/-- A licensed DR not engaged by an agent may not advertise as one. -/
theorem dr_advertise : mayAdvertiseAsDR true false = false := rfl

/-- Installer I's Table IX rows: every standard system but the lined ET bed,
the two proprietary septic-tank systems, soil substitution and holding tanks. -/
theorem installerI_rows :
    allSystems.filter (fun s => mayInstall .I s) =
      [.stAbsorptive, .stETUnlined, .stPumped, .stLeaching, .stGravelless,
       .stSoilSubstitution, .holdingTank] := by decide

/-- The lined ET bed is the one standard system an Installer I may not build. -/
theorem lined_et_exception :
    (allSystems.filter fun s => (tableIX s).1 == .standard && !mayInstall .I s) = [.stETLined] := by
  decide

/-- Soil substitution is the only R.S./P.E.-planned row open to Installer I. -/
theorem soil_substitution_exception :
    (allSystems.filter fun s => (tableIX s).2.1 == .yes && mayInstall .I s) = [.stSoilSubstitution] := by
  decide

/-- § 285.50(i): "An Installer II is authorized to construct all types" —
every row except the one the executive director decides. -/
theorem installerII_all :
    (allSystems.filter fun s => !mayInstall .II s) = [.otherSubsurface] ∧
    mayInstall .II .otherSubsurface true = true := by decide

/-- Every aerobic row is proprietary, engineered and Installer II. -/
theorem aerobic_rows :
    [System.aerAbsorptive, .aerET, .aerLeaching, .aerGravelless, .aerFilterDrip, .aerLPD,
      .aerMound, .aerSurface].all (fun s => tableIX s == (.proprietary, .yes, .II)) = true := by
  decide

/-- Only one row is "Engineer Only". -/
theorem engineer_only :
    (allSystems.filter fun s => (tableIX s).2.1 == .engineerOnly) = [.nonStdWhenSecondary] := by decide

/-- Table IX has 23 rows. -/
theorem tableIX_rows : allSystems.length = 23 := rfl

/-- All six roles report address changes within the same 30 days. -/
theorem address_days_uniform (r r' : Role) : addressChangeDays r = addressChangeDays r' := rfl

/-- The installer's emergency statement and § 285.35's notice share one window. -/
theorem emergency_hours_agree : installerEmergencyHours = sec285_35Hours := rfl

/-- An emergency repair reported at 73 hours breaches § 285.61. -/
theorem emergency_73 :
    installerJobOk { emergencyRepair := true, emergencyStatementHours := some 73 } = false ∧
    installerJobOk { emergencyRepair := true, emergencyStatementHours := some 72 } = true := by decide

/-- Starting without an authorization to construct breaches § 285.61 when a
permit is required, but not when none is. -/
theorem no_atc :
    installerJobOk { hasATC := false } = false ∧
    installerJobOk { hasATC := false, permitRequired := false } = true := by decide

/-- An apprentice-only work day breaks the daily-presence rule. -/
theorem apprentice_only_day :
    installerJobOk { workDays := 3, installerDays := 2, apprenticeOnlyDays := 1 } = false := by decide

/-- The conflict lists differ: § 285.50(g) bars working for a maintenance
technician; § 285.62(19) does not. -/
theorem conflict_lists_differ :
    barred_285_50.contains .forMaintenanceTech = true ∧
    barred_285_62.contains .forMaintenanceTech = false ∧
    barred_285_62.all barred_285_50.contains = true := by decide

/-- § 285.65(b)(2) reaches working for a technician, though § 285.62 does
not list it as a duty: a DR can lose the license for something § 285.62 does
not forbid (it is still forbidden by § 285.50(g)). -/
theorem revocation_reaches_technician :
    drRevocable false [.forMaintenanceTech] = true ∧
    drOk ⟨true, true, true, true, true, true, [.forMaintenanceTech], false, false⟩ = true := by decide

/-- Missing reports for one OSSF in 12 months is both a suspension and a
revocation ground. -/
theorem report_ground_both (m n : Nat) :
    providerSuspendable ⟨m, true, n⟩ = true ∧ providerRevocable ⟨m, true, n⟩ = true := by
  simp [providerSuspendable, providerRevocable]

/-- Every revocation ground of § 285.65(b)(6) is also a suspension ground. -/
theorem maintenance_revoke_implies_suspend (r : ProviderRecord) :
    providerRevocable r = true → providerSuspendable r = true := by
  intro h
  simp only [providerRevocable, providerSuspendable, Bool.or_eq_true, decide_eq_true_eq] at h ⊢
  rcases h with h | h
  · exact Or.inl (Or.inl (by omega))
  · exact Or.inl (Or.inr h)

/-- Nine months without maintenance suspends but does not revoke. -/
theorem nine_months : providerSuspendable ⟨9, false, 0⟩ = true ∧ providerRevocable ⟨9, false, 0⟩ = false := by
  decide

/-- Four missed reports in two years suspends; three does not. -/
theorem four_reports : providerSuspendable ⟨0, false, 4⟩ = true ∧ providerSuspendable ⟨0, false, 3⟩ = false := by
  decide

/-- § 285.65's 30-day complaint ground matches § 285.71's 30 days. -/
theorem complaint_days_agree (d : Nat) :
    drSuspendable true d true = !complaintHandled d true true := by
  by_cases h : d ≤ 30
  · have : ¬ 30 < d := by omega
    simp [drSuspendable, complaintHandled, complaintDays, h, this]
  · have : 30 < d := by omega
    simp [drSuspendable, complaintHandled, complaintDays, h, this]

/-- A site evaluator whose PE lapsed breaches § 285.60 and is revocable. -/
theorem lapsed_credential :
    siteEvaluatorOk ⟨true, true, true, true, false, true⟩ = false ∧
    siteEvaluatorRevocable true false = true := by decide

/-- Every apprentice who keeps § 285.63 is safe from § 285.65(b)(4). -/
theorem apprentice_ok_not_revocable (a : Apprentice) (h : apprenticeOk a = true) :
    apprenticeRevocable a = false := by
  cases a; simp_all [apprenticeOk, apprenticeRevocable]

theorem technician_ok_not_revocable (t : Technician) (h : technicianOk t = true) :
    technicianRevocable t = false := by
  cases t; simp_all [technicianOk, technicianRevocable]

/-- The repair deadline shrinks as notices accumulate: 30, 20, 10. -/
theorem repair_deadlines : repairDeadline 0 = 30 ∧ repairDeadline 1 = 20 ∧ repairDeadline 2 = 10 := by
  decide

/-- With two or more prior notices both the "once" and "twice" clauses apply;
the chosen deadline is the smallest. -/
theorem repair_deadline_overlap :
    clauseDeadlines 2 = [20, 10] ∧ repairDeadline 2 = 10 := by decide

theorem repair_deadline_is_min (n : Nat) :
    (clauseDeadlines n).all (repairDeadline n ≤ ·) = true ∧ repairDeadline n ∈ clauseDeadlines n := by
  unfold clauseDeadlines repairDeadline
  by_cases h2 : 2 ≤ n
  · have h1 : 1 ≤ n := by omega
    have h0 : n ≠ 0 := by omega
    simp [h2, h1, h0]
  · by_cases h1 : 1 ≤ n
    · have h0 : n ≠ 0 := by omega
      simp [h2, h1, h0]
    · have h0 : n = 0 := by omega
      subst h0; decide

/-- The deadline never grows with more notices. -/
theorem repair_deadline_antitone {m n : Nat} (h : m ≤ n) : repairDeadline n ≤ repairDeadline m := by
  unfold repairDeadline; split <;> split <;> (try split) <;> (try split) <;> omega

/-- Below 40,000 people no contract can be required; at or above, a failure
to correct within 10 days suffices. -/
theorem contract_threshold :
    mayRequireContract 39999 true true true (some 11) true = false ∧
    mayRequireContract 40000 true true true (some 11) false = true ∧
    mayRequireContract 40000 true true true (some 10) false = false := by decide

/-- For every county population of at least 40,000 (the text gives none for
Harris), a repeat violation before the third anniversary suffices. -/
theorem repeat_violation (pop : Nat) (h : 40000 ≤ pop) (d : Option Nat) :
    mayRequireContract pop true true true d true = true := by
  simp [mayRequireContract, h]

/-- A complaint investigated on day 31 is late. -/
theorem complaint_31 : complaintHandled 31 true true = false ∧ complaintHandled 30 true true = true := by
  decide

/-- Referral needs a documented investigation first. -/
theorem referral_after_investigation (u w : Bool) : mayRefer false u w = false := rfl

/-- § 285.90's list and the Figure 2 heading name different replacements;
the heading's matches the list's Figure 3. -/
theorem figure2_replacement_conflict :
    (figures.lookup 2).map (·.2) = some (some "Affidavit To The Public") ∧
    (figures.lookup 3).map (·.2) = some (some figure2HeadingReplacement) := by decide

/-- § 285.90 lists nine figures; two are replaced by Harris forms. -/
theorem nine_figures :
    figures.length = 9 ∧ (figures.filter fun f => f.2.2.isSome).length = 2 := by decide

/-- The affidavit's two Permit Group addresses disagree on the suite. -/
theorem affidavit_suite_mismatch : affidavitSuiteBody ≠ affidavitSuiteRecorder := by decide

/-- A proprietary system's owner who lets the maintenance agreement lapse
breaks the affidavit even if he corrects surfacing. -/
theorem affidavit_proprietary :
    affidavitKept .proprietary ⟨true, false, true, true⟩ = false ∧
    affidavitKept .subsurfaceStandard ⟨true, false, false, true⟩ = true := by decide

/-- The Harris acknowledgment matches Harris Table IV's 4/12 a year and
§ 285.7(c)'s two-year initial policy. -/
theorem acknowledgment_matches :
    (∀ r : Bool, ackTestsPerYear .chlorineOrFecal r = harrisTableIVPerYear r) ∧
    ackInitialContractYears = policyYears_285_7 := by
  refine ⟨fun r => by cases r <;> rfl, rfl⟩

/-- The state form's "every 4 months" is three a year, and the form has
three copies. -/
theorem state_form : formFrequencies.contains 3 = true ∧ recordCopies.length = 3 := by decide

/-- A violation lasting 30 days can draw up to $6,000. -/
theorem fine_30_days : ackMaxFine 30 = 6000_00 := rfl

/-- The fine grows with the days. -/
theorem fine_monotone {a b : Nat} (h : a ≤ b) : ackMaxFine a ≤ ackMaxFine b := by
  unfold ackMaxFine; omega

end TxLaw.Harris.Rules.BuildingOSSFOperations2
