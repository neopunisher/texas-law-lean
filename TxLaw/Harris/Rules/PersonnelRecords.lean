import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 48: Records and Information Management Plan

The *Harris County Records and Information Management Plan* (Order of
12-14-2021), printed in chapter 48 after the Fair Chance Policy, with parts
I (A applicability, B purpose, C definitions, D policy, E public property),
II (roles: A Records Management Officer, B Information Governance Technology
Committee, C Records Management Committee, D Department Heads, E Records
Liaison Officer) and III (lifecycle: A creation and capture, B use and access,
C storage, D retention and destruction, E web and social media, F archives).
Written from the text in `data/derived/harris/text.jsonl`, in three passes as
in `TxLaw.Rules.Theft`.

Measurements: inches, degrees Fahrenheit, percent relative humidity; periods in
days.

Findings stated as theorems rather than settled silently:
* II(D) says Department Heads "shall ... Designate, in writing, a staff
  designee to serve as the department Records Liaison Officer"; II(E) says each
  Department Head "may designate" one (`rlo_shall_vs_may`).
* III(D) "Non-Record Destruction" lets non-records be destroyed unless there is
  a request or "a legal or audit hold"; the destruction-hold paragraph of the
  same Part says that under any hold – "litigation, investigation, inspection,
  or audit" – "all Records and Information (regardless of administrative
  value) ... may not be destroyed". Under an investigation or inspection hold
  the two clauses disagree (`nonrecord_investigation_hold_conflict`). The
  Records Control Schedule Implementation clause has the same gap for expired
  Records: its exceptions are a request and "anticipated or pending litigation"
  (`expired_record_audit_hold_gap`).
* A destruction hold "supersedes the scheduled ... destruction of Records";
  an expunction order "requires the destruction of all" records of a case.
  Which prevails when both reach the same record is not said
  (`hold_vs_expunction_readings_differ`).
* II(C) has the Records Management Committee approve Records Control Schedule
  amendments before Commissioners Court; III(D) also requires the Office of
  County Administration (`amendment_approvers_differ`).
* The Records Management Committee has four members and no quorum or
  tie-break rule (`rmc_can_tie`).
* II(A) lists three duties of the Records Management Officer "per Tex. Loc.
  Gov't Code Ann. § 203.023"; § 203.023 lists eight
  (`rmo_duties_subset_of_203_023`); the rest are left to "Appendix A", which is
  not in the data.
* III(C) requires that a room for long-held paper records can maintain "a
  temperature of 70 degrees" – a single point, no tolerance – and humidity
  "between 40 and 50%" (`seventy_exactly`). "an extended period" is not
  defined (`extendedPeriodMonths` is a parameter).
* III(D) has the Records Management Officer submit "the amended Records and
  Information Management Plan" to TSLAC within 30 days, "certifying" the
  Records Control Schedule; LG § 203.026(e) has the *governing body* file an
  amended order within 30 days, and § 203.041(a)(2) the certification of
  schedules. The 30 days agree (`tslac_thirty_days`).
* I(B) says the Plan is adopted "in compliance with Tex. Loc. Gov't Code Ann.
  § 203.005", the section on *elected county officers'* own plans; the county
  program of a governing body is § 203.026. I(A) relies on § 203.005(g) for
  elected officials joining the county program, which fits.

Not modelled: the documents I(D) lists as supplements (the Records Control
Schedule of Subchapter 51H, County Personnel Regulations, the Equipment, Media
and Services Policy, departmental manuals) and Appendix A, which are outside
this chapter; 13 TAC ch. 7, which the Plan follows but which is not in the
corpus. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.PersonnelRecords

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Who may be subject to the Plan (I(A)). -/
inductive Person where
  /-- An appointed Harris County official or their staff. -/
  | appointedOrStaff
  /-- A Harris County Flood Control District official or employee. -/
  | floodControl
  /-- An elected Harris County official (and office). -/
  | elected
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- What an item of recorded information is (I(C)). -/
inductive Kind where
  /-- "Record": created or received under Texas law or in the transaction of public business. -/
  | record
  /-- "Non-Record": temporary value or not a Record. -/
  | nonRecord
  deriving DecidableEq, Repr

/-- The listed kinds of Non-Record (I(C)). -/
inductive NonRecordKind where
  | extraCopy
  /-- "Physical records that have been imaged and that image is the official record." -/
  | imagedOriginal
  | preliminaryDraft
  | personalConvenienceNotes
  | blankForm
  | publicationStock
  | personalCorrespondence
  | referenceMaterial
  deriving DecidableEq, Repr

/-- Facts about an item of recorded information. -/
structure Item where
  /-- Created or received by the County or its officers or staff under Texas law
  or in the transaction of public business. -/
  publicBusiness : Bool := true
  /-- Falls in one of the listed Non-Record kinds. -/
  nonRecordKind : Option NonRecordKind := none
  /-- III(A): "The latest, complete, and final version". -/
  finalVersion : Bool := true
  /-- Historical value, preserved permanently (Archival Record). -/
  historical : Bool := false
  /-- Necessary for emergency operations, re-creating legal and financial
  status, or statutory or constitutional obligations (Essential Record). -/
  essential : Bool := false
  /-- The Records Control Schedule gives the retention period as "permanent". -/
  permanent : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### I(A) Applicability, I(B) Purpose -/

/-- I(A): the Plan applies to appointed officials and their staff, Flood
Control District officials and employees, and elected officials who have
elected to participate under LG § 203.005(g). -/
def applies (p : Person) (electedParticipates : Bool) : Bool :=
  match p with
  | .appointedOrStaff | .floodControl => true
  | .elected => electedParticipates
  | .other => false

/-- I(B): "The Records Management Program has been superseded by the
Information Governance (IG) Program ... This Plan is a component of the IG
Program." -/
inductive Program where
  | recordsManagement | informationGovernance
  deriving DecidableEq, Repr

/-- The program in force. -/
def programInForce : Program := .informationGovernance

/-- I(B): the lifecycle stages the Plan governs. -/
inductive Stage where
  | creation | access | use | storage | retention | disposition
  deriving DecidableEq, Repr

def stages : List Stage := [.creation, .access, .use, .storage, .retention, .disposition]

/-! ### I(C) Definitions -/

/-- I(C), "Record" and "Non-Record"; III(A): only the final version is the
Record, "All drafts, duplicates, and convenience copies are Transitory or
Non-Records". -/
def classify (i : Item) : Kind :=
  if i.publicBusiness && i.nonRecordKind.isNone && i.finalVersion then .record else .nonRecord

/-- I(C), "Information": Records and Non-Records together – every item is
Information. -/
def isInformation (_i : Item) : Bool := true

/-- I(C), "Archival Record": a Record of historical value preserved permanently. -/
def isArchival (i : Item) : Bool := classify i == .record && i.historical

/-- I(C), "Essential Record". -/
def isEssential (i : Item) : Bool := classify i == .record && i.essential

/-- I(C), "Permanent Record": retention "permanent" on the approved schedule. -/
def isPermanent (i : Item) : Bool := classify i == .record && i.permanent

/-- I(C), "Active Records" / "Inactive Records"; III(C): active "while they
relate to current or in-process activities and are routinely referenced";
inactive when the activities are closed or completed, or no longer referenced
regularly. -/
def isActive (activityOpen routinelyReferenced : Bool) : Bool :=
  activityOpen && routinelyReferenced

/-- I(C), "Retention period": the *minimum* time before a Record "is eligible
for destruction", in days after the triggering event. -/
def eligibleForDestruction (retentionDays daysSinceTrigger : Nat) : Bool :=
  retentionDays ≤ daysSinceTrigger

/-- I(C), "Records Custodian": "the appointed or elected public officer who is
in charge of a Harris County department". -/
def isCustodian (inChargeOfDepartment : Bool) : Bool := inChargeOfDepartment

/-- I(C), "Chief Information Officer": the Executive Director of the Universal
Services Department; the CISO function also resides in Universal Services. -/
def cioIs : String := "Executive Director, Harris County Universal Services Department"

/-! ### I(D) Policy, I(E) Public Property -/

/-- I(D): "all officers and staff members shall manage and protect Information
according to its value and risk": the protection level must not be below the
level the risk calls for (levels on any common scale). -/
def protectedAdequately (riskLevel protectionLevel : Nat) : Bool := riskLevel ≤ protectionLevel

/-- I(E): "All Harris County Information is the property of Harris County. No
County official, employee, or contractor has any personal or property right". -/
def personalPropertyRight (_developedOrCompiledIt : Bool) : Bool := false

/-- I(E): "Harris County forbids the unauthorized destruction, removal, or use
of its Record and Non-Record Information." -/
def actPermitted (authorized : Bool) : Bool := authorized

/-- I(E): the County may access and review all Information on County systems
"except as provided by law"; staff "should not expect any right to privacy". -/
def countyMayReview (lawForbids : Bool) : Bool := !lawForbids

/-! ### II(A) Records Management Officer -/

/-- II(A): "The Harris County Records Manager Officer role resides in the
Universal Services Department." -/
def rmoDepartment : String := "Universal Services Department"

/-- The duties of LG § 203.023, numbered (1)-(8). -/
def duties203_023 : List Nat := [1, 2, 3, 4, 5, 6, 7, 8]

/-- II(A) "per Tex. Loc. Gov't Code Ann. § 203.023 shall": assist in
establishing policies (203.023(1)); administer the program (203.023(2));
distribute information (203.023(7), to the Office of County Administration and
department heads rather than "the governing body and custodians"). -/
def rmoDutiesListed : List Nat := [1, 2, 7]

/-- II(A)'s further duties stated with "will": work with the Office of County
Administration to identify non-compliance, guidance on Records Management Fund
expenditures, guidance and assistance through on-site consultation and a
policies and procedures manual. -/
inductive RmoWill where
  | identifyNoncompliance | fundGuidance | consultAndManual
  deriving DecidableEq, Repr

def rmoWill : List RmoWill := [.identifyNoncompliance, .fundGuidance, .consultAndManual]

/-! ### II(B) Information Governance Technology Committee -/

/-- II(B): the committee's four seats. -/
inductive IgSeat where
  /-- Co-chairs: "the County Auditor and County Attorney". -/
  | countyAuditor | countyAttorney
  | recordsManagementOfficer
  | hcusEnterpriseProgramManager
  /-- "Records Liaison Officer referral to represent the departments/agencies". -/
  | rloReferral
  deriving DecidableEq, Repr

def igCommittee : List IgSeat :=
  [.countyAuditor, .countyAttorney, .recordsManagementOfficer, .hcusEnterpriseProgramManager,
   .rloReferral]

def igChairs : List IgSeat := [.countyAuditor, .countyAttorney]

/-- II(B): the committee "may recommend county-wide policies to the Office of
County Administration and final adoption by Commissioners Court"; it adopts
nothing itself. -/
def igMayAdoptPolicy : Bool := false

/-! ### II(C) Records Management Committee -/

/-- II(C): members. Each of the last three may act through a designated representative. -/
inductive RmcMember where
  | recordsManagementOfficer | countyAttorney | districtAttorney | countyAuditor
  deriving DecidableEq, Repr

def rmc : List RmcMember := [.recordsManagementOfficer, .countyAttorney, .districtAttorney, .countyAuditor]

/-- II(C): may the member act through a designated representative? -/
def mayDesignate : RmcMember → Bool
  | .recordsManagementOfficer => false
  | _ => true

/-- Approvals in order before a Records Control Schedule amendment is adopted. -/
inductive Approver where
  | rmc | officeOfCountyAdministration | commissionersCourt
  deriving DecidableEq, Repr

/-- II(C): RMC approval "before they are submitted to the Commissioner's Court". -/
def amendmentApproversIIC : List Approver := [.rmc, .commissionersCourt]

/-- III(D): "approved by the members of the Records Management Committee, Office
of County Administration and Commissioners Court". -/
def amendmentApproversIIID : List Approver := [.rmc, .officeOfCountyAdministration, .commissionersCourt]

/-- A Records Control Schedule amendment may be adopted once every III(D)
approver has approved. -/
def amendmentAdoptable (approvals : List Approver) : Bool :=
  amendmentApproversIIID.all approvals.contains

/-! ### II(D) Department Heads, II(E) Records Liaison Officer -/

/-- II(D): the five duties of a Department Head. -/
structure DeptHeadDuties where
  cooperateWithRMO : Bool
  documentBusiness : Bool
  /-- Maintain Records, including "migrating and refreshing electronic media as necessary". -/
  maintainRecords : Bool
  /-- "Establish, as necessary, internal policies and procedures". -/
  internalPolicies : Bool
  /-- "Designate, in writing, a staff designee to serve as the department Records
  Liaison Officer." -/
  designatedRLOInWriting : Bool
  deriving DecidableEq, Repr

def DeptHeadDuties.complies (d : DeptHeadDuties) : Bool :=
  d.cooperateWithRMO && d.documentBusiness && d.maintainRecords && d.internalPolicies
    && d.designatedRLOInWriting

/-- II(D): is designating a Records Liaison Officer required? ("shall ... Designate") -/
def rloRequiredIID : Bool := true
/-- II(E): "Each Department Head may designate". -/
def rloRequiredIIE : Bool := false

/-- II(E): who may serve. A member of senior staff, or the Department Head
personally; one or "two or more ... for different sections". -/
def mayServeAsRLO (seniorStaff isDeptHead : Bool) : Bool := seniorStaff || isDeptHead

/-- II(E): RLO qualifications: "thoroughly familiar with all the Information
created and maintained by the department" and "a thorough knowledge of the
security policies and practices" of the CISO. -/
def rloQualified (familiarWithInformation knowsSecurityPolicies : Bool) : Bool :=
  familiarWithInformation && knowsSecurityPolicies

/-- II(E): the five RLO duties. -/
inductive RloDuty where
  | assistSchedule | coordinatePlan | representOnIgCommittee | disseminate | leadRecordsCenterLiaison
  deriving DecidableEq, Repr

def rloDuties : List RloDuty :=
  [.assistSchedule, .coordinatePlan, .representOnIgCommittee, .disseminate, .leadRecordsCenterLiaison]

/-! ### III(A) Creation and capture, III(B) Use and access -/

/-- III(A): Transitory and Non-Records are kept "as long as they are of
administrative value or otherwise required by law, regulation, or this plan". -/
def keepNonRecord (adminValue requiredByLaw : Bool) : Bool := adminValue || requiredByLaw

/-- III(A): "Employees, contractors, and agents are expected to capture and
retain County Records in an approved recordkeeping system." -/
def captureProper (k : Kind) (inApprovedSystem : Bool) : Bool := k != .record || inApprovedSystem

/-- III(B): public access under Gov't Code ch. 552 unless law provides otherwise. -/
def publiclyAccessible (exceptedOrConfidential : Bool) : Bool := !exceptedOrConfidential

/-- III(B): who may access a department's Records for operational purposes:
employees the Department Head designates, others the Department Head grants
"based on the business need", and the Records Management Officer "for
litigation, investigation, and audit support, to the extent allowed by law". -/
inductive Accessor where
  | designatedEmployee
  | grantedByDeptHead (businessNeed : Bool)
  | rmo (litigationInvestigationAudit : Bool) (lawAllows : Bool)
  | other
  deriving DecidableEq, Repr

def mayAccess : Accessor → Bool
  | .designatedEmployee => true
  | .grantedByDeptHead n => n
  | .rmo p l => p && l
  | .other => false

/-! ### III(C) Storage -/

/-- III(C): where a Record may be stored. -/
inductive Location where
  | countyPremises | approvedOffsite | countySystem | cioApprovedVendor | unapproved
  deriving DecidableEq, Repr

/-- III(C): physical Records "on County premises or in an approved off-site
storage facility"; electronic Records "in County systems or with vendors
approved by the Chief Information Officer or designee". -/
def storageAllowed (electronic : Bool) : Location → Bool
  | .countyPremises | .approvedOffsite => !electronic
  | .countySystem | .cioApprovedVendor => electronic
  | .unapproved => false

/-- III(C): the Harris County Records Center is free to all departments (cents). -/
def recordsCenterFee : Nat := 0

/-- III(C): a room holding paper or analog records. -/
structure Room where
  /-- Shelving height above the floor, inches. -/
  inchesAboveFloor : Nat
  /-- Distance from exterior walls, inches. -/
  inchesFromExteriorWall : Nat
  protectsAgainstTheft : Bool
  /-- "an active and regularly inspected Fire Suppression System". -/
  fireSuppressionActive : Bool
  fireSuppressionInspected : Bool
  pestPlan : Bool
  sunlightProtection : Bool
  /-- Temperatures (°F) the room can maintain, as an inclusive range. -/
  tempLow : Nat
  tempHigh : Nat
  /-- Relative humidity (%) the room can maintain, as an inclusive range. -/
  rhLow : Nat
  rhHigh : Nat
  deriving DecidableEq, Repr

/-- III(C): "at least 4 inches above the floor and at least 4 inches from exterior walls". -/
def minClearanceInches : Nat := 4
/-- III(C): "a temperature of 70 degrees". -/
def targetTempF : Nat := 70
/-- III(C): "relative humidity between 40 and 50%". -/
def rhMin : Nat := 40
def rhMax : Nat := 50

/-- III(C): "For records held permanently or for an extended period". The text
does not say how long "extended" is; this is the threshold in months, a
parameter. -/
abbrev ExtendedPeriodMonths := Nat

/-- Does the climate rule apply? -/
def climateApplies (extendedPeriodMonths : ExtendedPeriodMonths) (permanent : Bool) (heldMonths : Nat) : Bool :=
  permanent || extendedPeriodMonths ≤ heldMonths

/-- III(C): the room complies. The climate rule applies only when `climate` is
true; the room must be able to maintain 70 °F and some humidity within 40–50%. -/
def Room.complies (r : Room) (climate : Bool) : Bool :=
  minClearanceInches ≤ r.inchesAboveFloor && minClearanceInches ≤ r.inchesFromExteriorWall
  && r.protectsAgainstTheft && r.fireSuppressionActive && r.fireSuppressionInspected
  && r.pestPlan && r.sunlightProtection
  && (!climate || (r.tempLow ≤ targetTempF && targetTempF ≤ r.tempHigh
                   && r.rhLow ≤ rhMax && rhMin ≤ r.rhHigh && r.rhLow ≤ r.rhHigh))

/-- III(C): on damage to Records, notify "the Records Management US Helpdesk
and Risk Management ... immediately" – within 0 days. -/
def damageNoticeDays : Nat := 0

/-- III(C): departments retaining physical records must know disaster measures
and "designate a professional entity that will assist in the recovery". -/
def disasterReady (knowsMeasures designatedRecoveryEntity : Bool) : Bool :=
  knowsMeasures && designatedRecoveryEntity

/-- III(C): the five directives for information systems. -/
structure SystemDesign where
  accessSecurityRecovery : Bool
  reproducesOriginalForm : Bool
  /-- Retains Records through retention, and migrates all on replacement. -/
  retainsAndMigrates : Bool
  permitsDeletionAtExpiry : Bool
  keepsMetadata : Bool
  deriving DecidableEq, Repr

def SystemDesign.complies (s : SystemDesign) : Bool :=
  s.accessSecurityRecovery && s.reproducesOriginalForm && s.retainsAndMigrates
    && s.permitsDeletionAtExpiry && s.keepsMetadata

/-- III(C) last paragraph (and "Physical Records Storage"): where the electronic
version is the Record (13 TAC 7 subch. C), a paper copy is a Non-Record,
"eligible for immediate destruction, and must not be retained longer than the
Record". May the paper copy still be kept on `day` given the Record's
destruction day? -/
def paperCopyMayBeKept (electronicIsRecord : Bool) (recordDestroyedDay day : Nat) : Bool :=
  !electronicIsRecord || day ≤ recordDestroyedDay

/-! ### III(D) Retention and destruction -/

/-- The kinds of hold the destruction-hold paragraph names: "litigation,
investigation, inspection, or audit". -/
inductive Hold where
  | litigation | investigation | inspection | audit
  deriving DecidableEq, Repr

/-- Facts at the time destruction is considered. -/
structure Status where
  /-- The retention period on the approved schedule has run. -/
  retentionExpired : Bool := true
  /-- A request for the record has been made under Texas law (e.g. a Public
  Information Act request). -/
  requestPending : Bool := false
  /-- A destruction hold, if any. -/
  hold : Option Hold := none
  /-- An expunction order covers it. -/
  expunction : Bool := false
  deriving DecidableEq, Repr

/-- Destruction-hold paragraph: under a hold "all Records and Information ...
may not be destroyed, even if otherwise eligible until the hold order is lifted". -/
def holdBars (s : Status) : Bool := s.hold.isSome

/-- Records Control Schedule Implementation: an expired Record "should be
destroyed unless" a request has been made or the subject matter is responsive
to "anticipated or pending litigation". -/
def implementationSaysDestroy (s : Status) : Bool :=
  s.retentionExpired && !s.requestPending && s.hold != some .litigation

/-- Non-Record Destruction: may be destroyed when its usefulness has ceased
unless there is a request "or ... a legal or audit hold". -/
def nonRecordClauseAllows (usefulnessCeased : Bool) (s : Status) : Bool :=
  usefulnessCeased && !s.requestPending && s.hold != some .litigation && s.hold != some .audit

/-- Reading 1: the destruction hold controls everything, expunction included. -/
def mayDestroyHoldFirst (s : Status) : Bool :=
  !holdBars s && (s.expunction || (s.retentionExpired && !s.requestPending))

/-- Reading 2: an expunction order (a court order) controls even over a hold. -/
def mayDestroyExpunctionFirst (s : Status) : Bool :=
  s.expunction || (!holdBars s && s.retentionExpired && !s.requestPending)

/-- The two authorized destruction procedures. -/
inductive Procedure where
  | informal | formal
  deriving DecidableEq, Repr

/-- Informal Records Destruction: no Commissioners Court action; the Records are
in the owning department's possession; the Department Head or a designated
subordinate authorizes; and the Department Head ensures there are no
outstanding PIA requests, the Records are not needed for legal proceedings or
investigations, and they have reached their scheduled age. -/
structure InformalFacts where
  inOwningDeptPossession : Bool
  authorizedByDeptHeadOrDesignee : Bool
  noOutstandingPIA : Bool
  notNeededLegally : Bool
  reachedAge : Bool
  deriving DecidableEq, Repr

def InformalFacts.valid (f : InformalFacts) : Bool :=
  f.inOwningDeptPossession && f.authorizedByDeptHeadOrDesignee && f.noOutstandingPIA
    && f.notNeededLegally && f.reachedAge

/-- Formal Records Destruction: concurrence of the Records Management Committee
and the Office of County Administration, approval of Commissioners Court, and a
form identifying classification, dates and quantity endorsed by the custodian
(or Department Head), the Records Management Officer and the Committee members. -/
structure FormalFacts where
  rmcConcurs : Bool
  ocaConcurs : Bool
  ccApproves : Bool
  formHasClassificationDatesQuantity : Bool
  endorsedByCustodian : Bool
  endorsedByRMO : Bool
  endorsedByRMCMembers : Bool
  deriving DecidableEq, Repr

def FormalFacts.valid (f : FormalFacts) : Bool :=
  f.rmcConcurs && f.ocaConcurs && f.ccApproves && f.formHasClassificationDatesQuantity
    && f.endorsedByCustodian && f.endorsedByRMO && f.endorsedByRMCMembers

/-- "A Formal Records Destruction is: Required whenever the Records Center is
destroying Records held for another department or agency. Permitted whenever
the department determines" it prudent. -/
def procedureAllowed (recordsCenterForAnother : Bool) : Procedure → Bool
  | .formal => true
  | .informal => !recordsCenterForAnother

/-- Electronic Deletion: automated deletion at the end of retention is
authorized "provided that such automated destruction can be overridden" for PIA
requests and holds. -/
def automatedDeletionAuthorized (overridable : Bool) : Bool := overridable

/-- Electronic Deletion: when a system is retired, Records not migrated may be
destroyed only with approval of all affected Department Heads, the Records
Management Committee, the Office of County Administration and Commissioners
Court. -/
def retirementDestructionApproved (allDeptHeads rmcOk ocaOk ccOk : Bool) : Bool :=
  allDeptHeads && rmcOk && ocaOk && ccOk

/-- Non-Record Destruction: such material "shall not be sent to the County
Records Center", and "No Record of such destruction is needed". -/
def nonRecordToRecordsCenter : Bool := false
def nonRecordDestructionLogged : Bool := false

/-- Maintenance and Approval: "Within 30 days following Commissioner Court
approval, the Records Management Officer must submit" to TSLAC. -/
def tslacDays : Nat := 30

/-- LG § 203.026(e): an amended order filed "within 30 days after the date of its adoption". -/
def lg203_026eDays : Nat := 30

/-- Is the TSLAC submission timely? Days after Commissioners Court approval. -/
def tslacTimely (daysAfterApproval : Nat) : Bool := daysAfterApproval ≤ tslacDays

/-! ### III(E) Web and social media, III(F) Archives -/

/-- III(E): Information posted on county websites and social media is subject
to the Plan and the Records Control Schedule; the posting agency must identify
and maintain it by record series and periodically review it. -/
def webContentCompliant (identifiedBySeries periodicallyReviewed capturedIfRecord : Bool) : Bool :=
  identifiedBySeries && periodicallyReviewed && capturedIfRecord

/-- III(F): the Archives takes records "determined by the Harris County's
Archivist to be of value in documenting the history" of the County, from
public and private donors. -/
def archivesAccepts (archivistFindsHistoricalValue : Bool) (_privateDonor : Bool) : Bool :=
  archivistFindsHistoricalValue

/-! ## 3. Statements and proofs -/

/-- I(A): an elected official is covered only on electing to participate. -/
theorem elected_opt_in : applies .elected false = false ∧ applies .elected true = true := ⟨rfl, rfl⟩

/-- I(B): the IG Program is in force; the Records Management Program is superseded. -/
theorem ig_in_force : programInForce ≠ .recordsManagement := by decide

/-- III(A): a draft is never a Record. -/
theorem draft_not_record (i : Item) (h : i.finalVersion = false) : classify i = .nonRecord := by
  simp [classify, h]

/-- I(C): an imaged original, where the image is the official record, is a Non-Record. -/
theorem imaged_original_nonrecord : classify { nonRecordKind := some .imagedOriginal } = .nonRecord := rfl

/-- I(C): every Permanent Record is a Record. -/
theorem permanent_is_record (i : Item) (h : isPermanent i = true) : classify i = .record := by
  simp [isPermanent] at h; exact h.1

/-- I(C): Retention is a minimum – before it runs, never eligible. -/
theorem not_before_retention (r d : Nat) (h : d < r) : eligibleForDestruction r d = false := by
  simp [eligibleForDestruction]; omega

/-- I(E): compiling information gives no property right in it. -/
theorem no_property_right : personalPropertyRight true = false := rfl

/-- **II(A) against § 203.023.** The three duties II(A) lists "per § 203.023"
are among the eight of § 203.023; five are not listed. -/
theorem rmo_duties_subset_of_203_023 :
    rmoDutiesListed.all duties203_023.contains = true
    ∧ duties203_023.length - rmoDutiesListed.length = 5 := by decide

/-- II(B): five seats (counting the two chairs), two chairs. -/
theorem ig_committee_size : igCommittee.length = 5 ∧ igChairs.length = 2
    ∧ igChairs.all igCommittee.contains = true := by decide

/-- II(B): the IG Committee only recommends. -/
theorem ig_only_recommends : igMayAdoptPolicy = false := rfl

/-- **RMC can tie.** Four members, no quorum or tie-break stated: two against
two is possible, and a majority needs three. -/
theorem rmc_can_tie : rmc.length = 4 ∧ rmc.length / 2 + 1 = 3 ∧ 2 + 2 = rmc.length := by decide

/-- **Amendment approvers.** II(C) names the RMC and Commissioners Court; III(D)
adds the Office of County Administration. -/
theorem amendment_approvers_differ :
    amendmentApproversIIC.all amendmentApproversIIID.contains = true
    ∧ amendmentApproversIIID.contains .officeOfCountyAdministration = true
    ∧ amendmentApproversIIC.contains .officeOfCountyAdministration = false := by decide

/-- Approval by the RMC and Commissioners Court alone does not suffice under III(D). -/
theorem rmc_and_cc_not_enough : amendmentAdoptable [.rmc, .commissionersCourt] = false := by decide

/-- **Shall or may.** II(D) requires the Records Liaison Officer; II(E) permits it. -/
theorem rlo_shall_vs_may : rloRequiredIID = true ∧ rloRequiredIIE = false := ⟨rfl, rfl⟩

/-- Under II(D), a Department Head who has not designated an RLO in writing
falls short, whatever else is done. -/
theorem no_rlo_noncompliant (d : DeptHeadDuties) (h : d.designatedRLOInWriting = false) :
    d.complies = false := by
  simp [DeptHeadDuties.complies, h]

/-- II(E): a Department Head may be the Records Liaison Officer. -/
theorem dept_head_may_serve : mayServeAsRLO false true = true := rfl

/-- III(B): the Records Management Officer may access for an audit only to the
extent the law allows. -/
theorem rmo_access_bounded : mayAccess (.rmo true false) = false ∧ mayAccess (.rmo true true) = true :=
  ⟨rfl, rfl⟩

/-- III(C): paper may not go to a vendor's cloud, electronic Records may not sit
in an off-site box warehouse. -/
theorem storage_media_split :
    storageAllowed false .cioApprovedVendor = false ∧ storageAllowed true .approvedOffsite = false := ⟨rfl, rfl⟩

/-- The model room: 6 inches up, 6 inches from the wall, all protections, able
to hold 68–72 °F and 40–55% RH. -/
def goodRoom : Room :=
  { inchesAboveFloor := 6, inchesFromExteriorWall := 6, protectsAgainstTheft := true,
    fireSuppressionActive := true, fireSuppressionInspected := true, pestPlan := true,
    sunlightProtection := true, tempLow := 68, tempHigh := 72, rhLow := 40, rhHigh := 55 }

/-- III(C): the model room complies, with or without the climate rule; on the
floor (0 inches) it does not. -/
theorem good_room_complies :
    goodRoom.complies true = true ∧ goodRoom.complies false = true
    ∧ ({ goodRoom with inchesAboveFloor := 0 }).complies false = false := by decide

/-- **Seventy exactly.** A room that can hold 71–75 °F, however stable, fails the
climate rule for permanent records; it passes when the climate rule does not apply. -/
theorem seventy_exactly :
    ({ goodRoom with tempLow := 71, tempHigh := 75 }).complies true = false
    ∧ ({ goodRoom with tempLow := 71, tempHigh := 75 }).complies false = true := by decide

/-- Permanent records always trigger the climate rule, whatever "extended" means. -/
theorem permanent_triggers_climate (m h : Nat) : climateApplies m true h = true := by
  simp [climateApplies]

/-- III(C): the paper copy of an electronic Record may not outlive the Record. -/
theorem paper_not_longer (r d : Nat) (h : r < d) : paperCopyMayBeKept true r d = false := by
  simp [paperCopyMayBeKept]; omega

/-- **Non-records under an investigation hold.** The Non-Record clause allows
destruction; the destruction-hold paragraph forbids it. -/
theorem nonrecord_investigation_hold_conflict :
    let s : Status := { hold := some .investigation }
    nonRecordClauseAllows true s = true ∧ holdBars s = true := by decide

/-- **Expired Records under an audit hold.** The Implementation clause says
"should be destroyed"; the hold paragraph forbids it. -/
theorem expired_record_audit_hold_gap :
    let s : Status := { hold := some .audit }
    implementationSaysDestroy s = true ∧ holdBars s = true := by decide

/-- **Hold against expunction.** With a litigation hold and an expunction order
on the same file, the readings differ. -/
theorem hold_vs_expunction_readings_differ :
    let s : Status := { hold := some .litigation, expunction := true }
    mayDestroyHoldFirst s = false ∧ mayDestroyExpunctionFirst s = true := by decide

/-- Without an expunction order the readings agree. -/
theorem readings_agree_without_expunction (s : Status) (h : s.expunction = false) :
    mayDestroyHoldFirst s = mayDestroyExpunctionFirst s := by
  simp [mayDestroyHoldFirst, mayDestroyExpunctionFirst, h, Bool.and_assoc]

/-- A pending PIA request blocks scheduled destruction under every reading. -/
theorem request_blocks (s : Status) (h : s.requestPending = true) (he : s.expunction = false) :
    implementationSaysDestroy s = false ∧ mayDestroyHoldFirst s = false := by
  simp [implementationSaysDestroy, mayDestroyHoldFirst, h, he]

/-- The Records Center destroying another department's records must use the
formal procedure. -/
theorem records_center_formal : procedureAllowed true .informal = false := rfl

/-- A formal destruction needs Commissioners Court, an informal one never does. -/
theorem formal_needs_cc (f : FormalFacts) (h : f.ccApproves = false) : f.valid = false := by
  simp [FormalFacts.valid, h]

/-- An informal destruction with an outstanding PIA request is invalid. -/
theorem informal_pia_blocks (f : InformalFacts) (h : f.noOutstandingPIA = false) : f.valid = false := by
  simp [InformalFacts.valid, h]

/-- Automated deletion that cannot be overridden is not authorized. -/
theorem automation_must_be_overridable : automatedDeletionAuthorized false = false := rfl

/-- System retirement: one affected Department Head's refusal blocks destruction
of unmigrated Records. -/
theorem retirement_unanimous : retirementDestructionApproved false true true true = false := rfl

/-- **TSLAC.** The county's 30 days match LG § 203.026(e)'s. -/
theorem tslac_thirty_days : tslacDays = lg203_026eDays ∧ tslacTimely 30 = true ∧ tslacTimely 31 = false :=
  by decide

/-- Non-records never go to the Records Center and their destruction is not logged. -/
theorem nonrecord_handling : nonRecordToRecordsCenter = false ∧ nonRecordDestructionLogged = false :=
  ⟨rfl, rfl⟩

/-- The Records Center is free. -/
theorem records_center_free : recordsCenterFee = 0 := rfl

/-- III(F): a private donor's papers are accepted only on the Archivist's finding. -/
theorem archives_archivist_decides : archivesAccepts false true = false ∧ archivesAccepts true true = true :=
  ⟨rfl, rfl⟩

/-! ### Worked cases -/

-- A clerk's sticky-note calendar: a Non-Record, destroyable when no longer useful.
example : classify { nonRecordKind := some .personalConvenienceNotes } = .nonRecord
    ∧ nonRecordClauseAllows true {} = true := by decide
-- A signed contract whose 7-year retention (2555 days) has run, with no request or hold:
-- should be destroyed.
example : eligibleForDestruction 2555 2600 = true ∧ implementationSaysDestroy {} = true := by decide
-- The same contract under a pending litigation hold: may not be destroyed.
example : mayDestroyHoldFirst { hold := some .litigation } = false := by decide
-- Facebook posts: compliant only if identified by series, reviewed, and Records captured.
example : webContentCompliant true true false = false := rfl

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(48, "*A_Applicability"),
   (48, "B_Purpose"),
   (48, "C_Definitions"),
   (48, "D_Policy"),
   (48, "E_Public_Property"),
   (48, "A_Records_Management_Officer"),
   (48, "B_Information_Governance_Technology_Committee"),
   (48, "C_Records_Management_Committee"),
   (48, "D_Department_Heads"),
   (48, "E_Records_Liaison_Officer"),
   (48, "A_Creation_And_Capture"),
   (48, "B_Use_And_Access"),
   (48, "C_Storage"),
   (48, "D_Retention_And_Destruction"),
   (48, "E_Web_And_Social_Media"),
   (48, "F_Archives")]

#guard countyCitesExist countyCites

/-- State sections the Plan cites. -/
def cites : List (Code × String) :=
  [(.LG, "203.005"), (.LG, "203.023"), (.LG, "203.025"), (.LG, "203.026"), (.LG, "203.041"),
   (.GV, "552.001")]

#guard citesExist cites

end TxLaw.Harris.Rules.PersonnelRecords
