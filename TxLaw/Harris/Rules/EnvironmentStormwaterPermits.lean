import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 36, Subchapter 36C, Part B: Stormwater Quality Permits

Post-construction controls on new development and significant redevelopment:
who needs a Stormwater Quality (SWQ) Permit (§§ 1.01–1.02), the grandfather
and linear-project exemptions (§ 1.04), the Industrial Activity Certification
alternative (§ 1.05), application, issuance, duration, renewal and term
(§§ 1.03, 1.06–1.09), Stormwater Quality Management Plans (§§ 2.01–2.04),
ownership (§ 3.01), permittee duties, certification, recordation and transfer
(§§ 4.01–4.04), suspension and revocation (§§ 5.01–5.03), appeals, hearings
and variances (§§ 6.01–6.06), forms, fees and enforcement (§§ 7.01–9.02).
Written from the text in `data/derived/harris/text.jsonl`.

1. **Types** – dates, a project, a permit, an application.
2. **The text, clause by clause.**
3. **Statements and proofs**, with examples.

**Units.** Dates are `Nat` written `yyyymmdd` (`2001_10_01`), which orders
correctly. Periods are days. Areas are hundredths of an acre. Money in cents.
Fee amounts are set by Commissioners Court in a schedule outside the text
(§ 8.01) and are fields of `FeeSchedule`.

Findings stated as theorems:
* § 1.02 lets an Industrial Activity Certification stand in for a SWQ Permit,
  but its second paragraph says any project draining directly into a county or
  Flood Control MS4 "must have a SWQ Permit" (`iac_vs_direct_drainage`).
* § 1.04(a) needs a plat application "prior to" October 1, 2001; § 1.04(b) a
  plan review "by" that date, so October 1 itself counts for one and not the
  other (`by_vs_prior_to`).
* The § 1.04(f) trail exemption is defined by the *large* trails (over five
  acres, or over one acre of new impervious surface) (`trail_exemption_large_only`).
* § 1.09 gives 180 days to start, then two "six-month" extensions — days and
  months mixed (`term_with_extensions`).
* § 2.18 of Part A says the Hearing Examiner hears appeals of a permit
  *denial*, but § 6.05 sends denials to Commissioners Court
  (`denial_appeal_forum_conflict`); under § 6.05 the court's silence for 60
  days approves the permit or waives the inspection (`silence_approves`).
* § 5.02 joins its seventh ground with "or" and then adds an eighth
  (`eight_revocation_grounds`).
* § 4.03(a) sends "substantial changes" to the *application* procedure of
  § 1.06, not to the amendment procedure of § 2.03 (noted at `changeRoute`).
* The $1,000-a-day penalty of § 9.01 equals the Local Government Code
  § 573.003 cap (`penalty_matches_state_cap`).

This is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.EnvironmentStormwaterPermits

open TxLaw.Rules

/-! ## 1. Types -/

/-- A date written `yyyymmdd`. -/
abbrev Date := Nat

/-- October 1, 2001, the regulations' start date for exemptions and for counting
impervious surface. -/
def oct2001 : Date := 2001_10_01

/-- October 1, 2003, by which grandfathered projects had to be "substantially underway". -/
def oct2003 : Date := 2003_10_01

/-- The kinds of project Part B treats. -/
inductive Kind where
  | ordinary
  /-- § 1.04(c). -/
  | tollRoad
  /-- § 1.04(d): County or Flood Control channel, basin, roadway or bridge project. -/
  | countyProject
  /-- § 1.04(e): underground pipelines, utilities or drainage. -/
  | linear
  /-- § 1.04(f). -/
  | hikeAndBikeTrail
  deriving DecidableEq, Repr

/-- The facts §§ 1.02 and 1.04 ask about a project. -/
structure Project where
  /-- New development or significant redevelopment (Part A §§ 2.23, 2.39). -/
  covered : Bool := true
  unincorporated : Bool := true
  /-- § 1.02 ¶2: some portion drains directly into an MS4 owned by Harris
  County or the Flood Control District in the unincorporated area. -/
  drainsDirectlyToCountyMS4 : Bool := false
  /-- § 1.05: has or will have industrial stormwater permit coverage from the TCEQ. -/
  industrialCoverage : Bool := false
  kind : Kind := .ordinary
  /-- § 1.04(a): date a completed, unexpired preliminary or final plat
  application was on file with a municipality. -/
  platApplication : Option Date := none
  /-- § 1.04(b): date of initial construction plan review by Harris County, or
  if none, of a valid development permit application. -/
  planReview : Option Date := none
  /-- §§ 1.04(a)–(b): date the project was substantially underway. -/
  underway : Option Date := none
  /-- § 1.04(c): date of a preliminary or approved master drainage plan. -/
  masterDrainagePlan : Option Date := none
  /-- § 1.04(d): date of authorization or notice to proceed with the preliminary
  engineering report. -/
  noticeToProceed : Option Date := none
  /-- § 1.04(e): total resulting impervious surface, counting all future
  extensions, hundredths of an acre. -/
  resultingImpervious : Nat := 0
  /-- § 1.04(e): plans showing total resultant impervious surface submitted. -/
  imperviousPlansSubmitted : Bool := false
  /-- § 1.04(f): public signage (with water quality messages) and trash receptacles. -/
  signageAndReceptacles : Bool := false
  /-- § 1.04(f): total area, hundredths of an acre. -/
  area : Nat := 0
  /-- § 1.04(f): existing development on the land. -/
  existingDevelopment : Bool := false
  /-- § 1.04(f): net new impervious surface for redevelopment, hundredths of an acre. -/
  netImpervious : Nat := 0
  deriving DecidableEq, Repr

/-- `d` is on or before `limit` (if present). -/
def onOrBefore (d : Option Date) (limit : Date) : Bool :=
  match d with
  | some x => decide (x ≤ limit)
  | none => false

/-- `d` is strictly before `limit` (if present). -/
def before (d : Option Date) (limit : Date) : Bool :=
  match d with
  | some x => decide (x < limit)
  | none => false

/-! ## 2. The text, clause by clause -/

/-! ### Section 1: Permit process -/

/-- § 1.01 (and Part C § 1.01): the County Engineer or a designee administers
Part B, issues SWQ Permits, enforces and keeps records. -/
inductive Administrator where
  | countyEngineer | designee
  deriving DecidableEq, Repr

/-- § 1.04(a). -/
def exA (p : Project) : Bool := before p.platApplication oct2001 && onOrBefore p.underway oct2003

/-- § 1.04(b). -/
def exB (p : Project) : Bool := onOrBefore p.planReview oct2001 && onOrBefore p.underway oct2003

/-- § 1.04(c): toll roads with a master drainage plan prior to October 1, 2001. -/
def exC (p : Project) : Bool := p.kind == .tollRoad && before p.masterDrainagePlan oct2001

/-- § 1.04(d): county and Flood Control projects authorized prior to October 1, 2001. -/
def exD (p : Project) : Bool := p.kind == .countyProject && before p.noticeToProceed oct2001

/-- § 1.04(e): linear projects with resulting impervious surface under one
acre, plans submitted; future extensions count toward the acre. -/
def exE (p : Project) : Bool :=
  p.kind == .linear && decide (p.resultingImpervious < 1_00) && p.imperviousPlansSubmitted

/-- § 1.04(f): hike & bike trails with signage and receptacles that are
"either greater than five acres with no existing development, or greater than
one acre of net impervious surface for redevelopment". -/
def exF (p : Project) : Bool :=
  p.kind == .hikeAndBikeTrail && p.signageAndReceptacles &&
    ((decide (p.area > 5_00) && !p.existingDevelopment) ||
     (p.existingDevelopment && decide (p.netImpervious > 1_00)))

/-- § 1.04: the exemptions, which apply "except as provided in Part B, Section
1.02" — read here as: not to a project draining directly to a county MS4. -/
def exempt (p : Project) : Bool :=
  !p.drainsDirectlyToCountyMS4 && (exA p || exB p || exC p || exD p || exE p || exF p)

/-- § 1.02: what a project must have before it proceeds. -/
inductive Authorization where
  | swqPermit
  | industrialActivityCertification
  deriving DecidableEq, Repr

/-- § 1.02 ¶1: new development or significant redevelopment in the
unincorporated area is prohibited without a SWQ Permit *or* an Industrial
Activity Certification under § 1.05 (available only with industrial coverage). -/
def para1Satisfied (p : Project) (a : Authorization) : Bool :=
  match a with
  | .swqPermit => true
  | .industrialActivityCertification => p.industrialCoverage

/-- § 1.02 ¶2: a project with any portion draining directly into a county or
HCFCD MS4 in the unincorporated area "must have a SWQ Permit issued by Harris
County". -/
def para2Satisfied (p : Project) (a : Authorization) : Bool :=
  !(p.drainsDirectlyToCountyMS4 && p.unincorporated) || a == .swqPermit

/-- § 1.02 together: is this authorization enough? Projects not covered or
exempt need none. ¶3: a project permitted by another local government but in
the unincorporated area is treated the same (nothing else changes). -/
def authorized (p : Project) (a : Option Authorization) : Bool :=
  if (p.covered && p.unincorporated && !exempt p) || (p.drainsDirectlyToCountyMS4 && p.unincorporated)
  then match a with
    | some a => para1Satisfied p a && para2Satisfied p a
    | none => false
  else true

/-- § 1.05: what an Industrial Activity Certification must include — any one
of the five. -/
inductive IACAttachment where
  | individualPermitApplication
  | permitCopy
  | generalPermitNOIOrNoExposureCertification
  | commitmentToApplyIndividual
  | commitmentToFileNOI
  deriving DecidableEq, Repr

/-- § 1.05: the operator submits the certification, on the County Engineer's
form, to the Stormwater Quality Engineer, with at least one attachment. -/
def iacComplete (onCountyForm : Bool) (attachments : List IACAttachment) : Bool :=
  onCountyForm && !attachments.isEmpty

/-- § 1.06(e): who demonstrates ownership and maintenance responsibility. -/
inductive OwnershipProof where
  | districtLetter | poaCreationDocuments | individualOwnerDocuments
  deriving DecidableEq, Repr

/-- § 1.06: an application. -/
structure Application where
  onCountyForm : Bool := true
  /-- (a): complete construction plans with a SWQMP approved under Part B § 2. -/
  plansWithApprovedSWQMP : Bool := false
  /-- (b): fee paid under § 8.01. -/
  feePaid : Bool := false
  /-- (c): a bond is required by the Infrastructure Regulations. -/
  bondRequired : Bool := false
  /-- (c): bond amount, cents. -/
  bond : Cents := 0
  /-- (c): the infrastructure bond before the increase, cents. -/
  baseBond : Cents := 0
  /-- (c): cost of constructing the Stormwater Quality Features, cents. -/
  featureCost : Cents := 0
  /-- (d): copy of the construction NOI submitted or to be submitted. -/
  constructionNOI : Bool := false
  /-- (e): one of the three proofs "where appropriate". -/
  ownershipProof : Option OwnershipProof := none
  /-- (f): recorded Affidavit to the Public (§ 4.03). -/
  affidavitRecorded : Bool := false
  /-- Additional information the County Engineer required and whether supplied. -/
  extraRequested : Bool := false
  extraSupplied : Bool := false
  deriving DecidableEq, Repr

/-- § 1.06(c): when a bond is required it is increased by the cost of the features. -/
def bondOk (a : Application) : Bool :=
  !a.bondRequired || decide (a.bond ≥ a.baseBond + a.featureCost)

/-- § 1.06: the application is supported by everything listed. Ownership proof
is required "where appropriate"; `ownershipAppropriate` says whether it is. -/
def applicationComplete (a : Application) (ownershipAppropriate : Bool) : Bool :=
  a.onCountyForm && a.plansWithApprovedSWQMP && a.feePaid && bondOk a && a.constructionNOI &&
    (!ownershipAppropriate || a.ownershipProof.isSome) && a.affidavitRecorded &&
    (!a.extraRequested || a.extraSupplied)

/-- § 1.07: the County Engineer either issues the permit or returns the
application with written notice of what is required. -/
inductive Determination where
  | issue
  | returnWithWrittenNotice
  deriving DecidableEq, Repr

/-- § 1.07. -/
def determine (a : Application) (ownershipAppropriate : Bool) : Determination :=
  if applicationComplete a ownershipAppropriate then .issue else .returnWithWrittenNotice

/-- § 2.01: no SWQ Permit before the Stormwater Quality Engineer approves the SWQMP. -/
def mayApprovePermit (swqmpApproved : Bool) : Bool := swqmpApproved

/-- §§ 1.03, 1.08: the permit expires one year after final approval for
operation (the Certificate of Compliance, § 4.02) and on each anniversary
after; it must be renewed "on or before the expiration date". A permit is
current in the `n`-th year (0-based) after approval if renewed `n` times. -/
def expiryYear (approvalYear renewals : Nat) : Nat := approvalYear + 1 + renewals

/-- § 1.08: failure to renew means the permit expires, and the permittee "must
pay the expired permit renewal fee for each year the permit is expired". -/
def expiredRenewalFees (yearsExpired : Nat) (feePerYear : Cents) : Cents := yearsExpired * feePerYear

/-- § 1.08: a renewal package. -/
structure Renewal where
  /-- (a). -/
  applicationForm : Bool := false
  /-- (b): Certificate of Proper Operation by the owner or agent. -/
  properOperation : Bool := false
  /-- (c): a Texas professional engineer certifies conformity to the SWQMP. -/
  engineerCertification : Bool := false
  /-- (d): age in days of the newest time-stamped photographs. -/
  photoAgeDays : Nat := 0
  /-- (d): at least one location-establishing picture. -/
  locationPhoto : Bool := false
  /-- (e): waste manifests for the latest hydrodynamic separator maintenance
  (needed only if there is such a separator). -/
  hasSeparator : Bool := false
  separatorManifests : Bool := false
  /-- (f): renewal fee paid. -/
  feePaid : Bool := false
  /-- (f): inspection, transfer or other fees still owed. -/
  outstandingFees : Cents := 0
  deriving DecidableEq, Repr

/-- § 1.08: the county renews only with all items, photos no more than 30 days
old, and nothing outstanding ("Harris County shall not renew a SWQ Permit if
such fees are outstanding"). -/
def mayRenew (r : Renewal) : Bool :=
  r.applicationForm && r.properOperation && r.engineerCertification &&
    decide (r.photoAgeDays ≤ 30) && r.locationPhoto && (!r.hasSeparator || r.separatorManifests) &&
    r.feePaid && r.outstandingFees == 0

/-- § 1.09: development must start within 180 days of issuance; the County
Engineer "may grant two six-month extensions" on written request. Months are
counted with `monthDays` days, which the text does not fix. -/
def startDeadline (extensions monthDays : Nat) : Nat := 180 + min extensions 2 * 6 * monthDays

/-- § 1.09: the permit becomes invalid if development has not started by the deadline. -/
def permitValidForStart (daysSinceIssue extensions monthDays : Nat) (started : Bool) : Bool :=
  started || decide (daysSinceIssue ≤ startDeadline extensions monthDays)

/-! ### Section 2: Stormwater Quality Management Plans -/

/-- § 2.02(a): the guidance documents a SWQMP follows, and Appendix A where the
chosen BMP is one of its five. -/
inductive Guidance where
  | handbookForConstruction | guidanceManual | guidanceDocumentNewDevelopment | appendixA
  deriving DecidableEq, Repr

/-- § 2.02: a SWQMP submission. -/
structure Submission where
  /-- (a): prepared per the handbook and one of the two guidance documents. -/
  followsGuidance : Bool := false
  /-- (a): the BMP is an Appendix A BMP, and if so whether Appendix A features are incorporated. -/
  appendixABmp : Bool := false
  incorporatesAppendixA : Bool := false
  /-- (a): an alternate technique (reviewed case by case). -/
  alternate : Bool := false
  alternateAccepted : Bool := false
  /-- (b): preliminary drawings to the One-Stop Shop, with the Civil Development Review Sheet. -/
  preliminaryDrawings : Bool := false
  civilReviewSheet : Bool := false
  /-- (b): the site has construction stormwater discharges; then a SWPPP is included. -/
  constructionDischarges : Bool := false
  swppp : Bool := false
  /-- (b): construction control measures and standard drawings included. -/
  constructionControls : Bool := false
  /-- (d): drawings meet the infrastructure/PCPM drafting standards. -/
  draftingStandards : Bool := false
  /-- (e): an LID proposal, and whether it follows Appendix C. -/
  lid : Bool := false
  followsAppendixC : Bool := false
  deriving DecidableEq, Repr

/-- § 2.02(a)–(e): the submission is acceptable for review. -/
def submissionOk (s : Submission) : Bool :=
  (s.followsGuidance || s.lid) && (!s.appendixABmp || s.incorporatesAppendixA) &&
    (!s.alternate || s.alternateAccepted) && s.preliminaryDrawings && s.civilReviewSheet &&
    (!s.constructionDischarges || s.swppp) && s.constructionControls && s.draftingStandards &&
    (!s.lid || s.followsAppendixC)

/-- § 2.02(b): the regulations reviewed together with the SWQMP. -/
inductive ConcurrentReview where
  | floodPlainManagement | drivewaysAndCulverts | infrastructure | hcfcdPCPM | otherApplicable
  deriving DecidableEq, Repr

def concurrentReviews : List ConcurrentReview :=
  [.floodPlainManagement, .drivewaysAndCulverts, .infrastructure, .hcfcdPCPM, .otherApplicable]

/-- § 2.02(c): drawings altered by the Stormwater Quality Engineer are
resubmitted with corrected originals; if more corrections are needed the
package goes back to the applicant. -/
def resubmissionStep (furtherCorrections : Bool) : String :=
  if furtherCorrections then "returned to applicant" else "signed"

/-- § 2.02(f): a SWQMP first permitted by a co-permittee must be updated if its
BMP does not meet Appendix A (or an accepted alternate). -/
def coPermitteeUpdateRequired (meetsAppendixA alternateAccepted : Bool) : Bool :=
  !(meetsAppendixA || alternateAccepted)

/-- § 2.03: an amendment is resubmitted under § 2.02; a fee is charged only
when the design of a previously approved structural control changes. -/
def amendmentFee (changesStructuralDesign : Bool) (fee : Cents) : Cents :=
  if changesStructuralDesign then fee else 0

/-- § 2.04: Master Stormwater Quality Permit. -/
structure MasterRequest where
  /-- Requested by a political subdivision of the state. -/
  politicalSubdivision : Bool
  /-- Days to renewal of each permit to be consolidated (all within its boundaries). -/
  daysToRenewal : List Nat
  /-- Each permit compliant? -/
  compliant : List Bool
  deriving DecidableEq, Repr

/-- § 2.04: allowed for a political subdivision with more than one feature,
once every permit is brought into compliance. -/
def masterApprovable (m : MasterRequest) : Bool :=
  m.politicalSubdivision && decide (m.daysToRenewal.length > 1) && m.compliant.all id

/-- § 2.04: the permit "closest to renewal" becomes the master; its days to renewal. -/
def masterAnchor (m : MasterRequest) : Option Nat := m.daysToRenewal.min?

/-! ### Section 3: Ownership and maintenance -/

/-- § 3.01: who is responsible for a feature. -/
inductive Responsible where
  | propertyOwner | transferee | county
  deriving DecidableEq, Repr

/-- § 3.01(a)–(b): the owner, unless transferred under § 4.04; if the County or
HCFCD accepts the feature for maintenance, the permit and renewal duties of
§§ 1.02 and 1.08 end (other duties remain). -/
def responsible (transferred acceptedByCounty : Bool) : Responsible :=
  if acceptedByCounty then .county else if transferred then .transferee else .propertyOwner

/-- § 3.01(b): permit and renewal duties remain unless the county accepted the feature. -/
def renewalDutyContinues (acceptedByCounty : Bool) : Bool := !acceptedByCounty

/-! ### Section 4: Permittee responsibilities -/

/-- § 4.01: the duties of every permittee on a given day. -/
structure Day where
  compliesWithSWQMP : Bool
  /-- (b): days since soil deposits were last removed from the adjacent road
  and roadside ditch; daily or more often unless the SWQMP specifies otherwise. -/
  daysSinceSoilRemoval : Nat
  swqmpRemovalIntervalDays : Option Nat
  /-- (c): during construction, the permit posted visible from the nearest road. -/
  constructionPhase : Bool
  permitPosted : Bool
  /-- (d): inspection allowed. -/
  allowsInspection : Bool
  deriving DecidableEq, Repr

/-- § 4.01. -/
def permitteeCompliant (d : Day) : Bool :=
  d.compliesWithSWQMP &&
    decide (d.daysSinceSoilRemoval ≤ d.swqmpRemovalIntervalDays.getD 1) &&
    (!d.constructionPhase || d.permitPosted) && d.allowsInspection

/-- § 4.01(d): with no specific inspection standard, an inspection only checks
the drawings and specifications furnished with the application. -/
def inspectionScope (specificStandard : Option String) : String :=
  specificStandard.getD "drawings and specifications furnished with the application"

/-- § 4.02: the as-built package. -/
structure AsBuilt where
  /-- (a): a Texas PE inspected, certified and documented with photographs. -/
  engineerInspected : Bool
  /-- (a): As-Built Certification completed, signed and sealed by a Texas PE. -/
  signedSealed : Bool
  /-- (a): several time- and date-stamped pictures, one location-establishing. -/
  photos : Nat
  locationPhoto : Bool
  /-- (b): waste manifests if any hydrodynamic separator maintenance was done. -/
  separatorMaintained : Bool
  manifests : Bool
  /-- (c): any certification the SWQMP itself requires. -/
  swqmpCertifications : Bool
  /-- Built as approved. -/
  builtAsApproved : Bool
  deriving DecidableEq, Repr

/-- "Several" pictures is read as at least two (a choice; the text gives no number). -/
def severalPhotos : Nat := 2

/-- § 4.02(c): the County Engineer "will issue or deny" a Certificate of
Compliance; it may be denied if not built as approved. Modelled as: issued
when every certification is in and the features were built as approved. -/
def certificateOfCompliance (a : AsBuilt) : Bool :=
  a.engineerInspected && a.signedSealed && decide (a.photos ≥ severalPhotos) && a.locationPhoto &&
    (!a.separatorMaintained || a.manifests) && a.swqmpCertifications && a.builtAsApproved

/-- § 4.02(c): missing certifications or any rule not followed may start
enforcement (revocation or civil enforcement). -/
def enforcementMayCommence (a : AsBuilt) (ruleBroken : Bool) : Bool :=
  !(a.engineerInspected && a.signedSealed && a.swqmpCertifications) || ruleBroken

/-- § 4.02(d): additional inspection or survey work for non-compliance may be
charged under § 8; the amount is in the fee schedule. -/
def extraInspectionFees (visits : Nat) (feePerVisit : Cents) : Cents := visits * feePerVisit

/-- § 4.03(a): what a substantial change to the controls must go through. The
text says "the procedures as outlined in Part B, Section 1.06" — the permit
*application*; the plan *amendment* procedure is § 2.03. Followed as written. -/
def changeRoute : String := "Part B, Section 1.06 (new application)"

/-- § 4.03: recordation duties. -/
structure Recordation where
  /-- (a): Affidavit to the Public recorded for the parcel. -/
  affidavit : Bool
  /-- (a): features not accepted by HCFCD are recorded as private. -/
  acceptedByHCFCD : Bool
  notedPrivate : Bool
  /-- (b): a reserve tract is platted; then the plat carries the SWQ Permit note. -/
  reserveTract : Bool
  platNote : Bool
  /-- (c): a third-party permittee (POA or other) and whether the agreement is recorded. -/
  thirdParty : Bool
  agreementRecorded : Bool
  /-- (d): recording fees paid by the applicant or permittee. -/
  recordingFeesPaid : Bool
  deriving DecidableEq, Repr

/-- § 4.03. -/
def recordationOk (r : Recordation) : Bool :=
  r.affidavit && (r.acceptedByHCFCD || r.notedPrivate) && (!r.reserveTract || r.platNote) &&
    (!r.thirdParty || r.agreementRecorded) && r.recordingFeesPaid

/-- § 4.04: a transfer agreement. -/
structure TransferAgreement where
  /-- (a): binding legal agreement; transferee agrees to comply, including § 3 maintenance. -/
  binding : Bool
  agreesToComply : Bool
  /-- (b): fee simple title to all structural controls. -/
  feeSimpleTitle : Bool
  /-- (b): an access easement and drainage across adjacent property "if necessary". -/
  easementNeeded : Bool
  easement : Bool
  /-- (b): obligation reverts to the landowner on termination for any reason. -/
  reversionClause : Bool
  deriving DecidableEq, Repr

/-- § 4.04: the agreement meets the section. -/
def transferAgreementOk (t : TransferAgreement) : Bool :=
  t.binding && t.agreesToComply && t.feeSimpleTitle && (!t.easementNeeded || t.easement) &&
    t.reversionClause

/-- § 4.04(c): the transfer takes effect on County Engineer approval. -/
def transferEffective (t : TransferAgreement) (approved : Bool) : Bool :=
  transferAgreementOk t && approved

/-- § 4.04(b): who holds the obligation, given whether the agreement is in force. -/
def obligationHolder (agreementInForce : Bool) : Responsible :=
  if agreementInForce then .transferee else .propertyOwner

/-! ### Section 5: Suspension and revocation -/

/-- § 5.02: grounds for revocation (after notice and a hearing under § 5.03). -/
inductive RevocationGround where
  | materialDeviation | refusalToUncover | removalOfSuspensionNotice | workWhileSuspended
  | violenceOrThreats | falsifiedApplication | missingCertifications | consistentPermitViolation
  deriving DecidableEq, Repr

def revocationGrounds : List RevocationGround :=
  [.materialDeviation, .refusalToUncover, .removalOfSuspensionNotice, .workWhileSuspended,
   .violenceOrThreats, .falsifiedApplication, .missingCertifications, .consistentPermitViolation]

/-- § 5.01(b): grounds for suspension. -/
inductive SuspensionGround where
  /-- Non-compliance with Part B § 2 or § 4. -/
  | nonCompliance
  /-- Deviating from filed drawings and refusing corrections. -/
  | deviationRefusingCorrection
  /-- Any ground for revocation. -/
  | revocable (g : RevocationGround)
  deriving DecidableEq, Repr

/-- § 5.01(a): a suspension takes effect when the County Engineer or county
inspector advises the permittee (or a responsible person on the job) *and*
posts the written notice over the permit. -/
def suspended (advised posted : Bool) : Bool := advised && posted

/-- § 5.01(c): who may remove a suspension notice; removal by anyone else is
ineffective. -/
inductive Remover where
  | countyEngineer | countyInspector | other
  deriving DecidableEq, Repr

/-- § 5.01(c): the suspension is abated when the corrective work passed
inspection and the County Engineer or inspector removes the notice. -/
def abated (correctiveWorkPassed : Bool) (removedBy : Option Remover) : Bool :=
  correctiveWorkPassed && (removedBy == some .countyEngineer || removedBy == some .countyInspector)

/-- § 5.01(c): while suspended only work needed to abate the suspension may continue. -/
def workAllowedWhileSuspended (neededToAbate : Bool) : Bool := neededToAbate

/-- § 5.03: how the Complaint and Hearing Notice is served at the site, in order. -/
inductive Service where
  | handToPermittee | handToPersonInCharge | postAtJob
  deriving DecidableEq, Repr

/-- § 5.03(d): the method of service. -/
def serviceMethod (permitteeIsIndividualOnSite anyoneOnSite : Bool) : Service :=
  if permitteeIsIndividualOnSite then .handToPermittee
  else if anyoneOnSite then .handToPersonInCharge else .postAtJob

/-- § 5.03(d)(3): posting the complaint suspends the permit. -/
def postingSuspends (s : Service) : Bool := s == .postAtJob

/-- § 5.03(b): the Examiner sets the hearing "as soon as practicable, but
within 30 days"; (f): the Examiner may proceed only if the returned copy shows
service perfected. -/
def revocationHearingOk (daysAfterComplaint : Nat) (servicePerfected : Bool) : Bool :=
  decide (daysAfterComplaint ≤ 30) && servicePerfected

/-- § 5.03(c): copies of the Complaint and Hearing Notice: the original to the
Clerk of Commissioners Court, one to the County Engineer, two to the Serving Agent. -/
def complaintCopies : Nat := 1 + 1 + 2

/-! ### Section 6: Appeals, hearings, variances -/

/-- § 6.01: a suspension appeal: written complaint or exception request to the
Hearing Examiner; hearing within 30 days of receipt. -/
def suspensionHearingTimely (daysAfterReceipt : Nat) : Bool := decide (daysAfterReceipt ≤ 30)

/-- § 6.01(b): copies of the Notice of Public Hearing — original to the Clerk,
one in the Examiner's file, one to the appellant, one to the County Engineer. -/
def hearingNoticeCopies : Nat := 4

/-- §§ 6.01(c), 6.04: an appeal, and review by Commissioners Court, do not
abate a suspension. -/
def suspensionDuringAppeal (suspendedNow : Bool) (_appealPending : Bool) : Bool := suspendedNow

/-- § 6.01: exhaustion — judicial relief only after all remedies here;
applying for a permit waives challenges to the Regulations before exhaustion. -/
def mayGoToCourt (remediesExhausted : Bool) : Bool := remediesExhausted

/-- § 6.02: the Examiner hears both sides, reviews exhibits, is not bound by
formal rules of evidence, may exclude irrelevant evidence, keeps a record. -/
structure HearingConduct where
  heardCountyEngineer : Bool
  heardAppellant : Bool
  reviewedExhibits : Bool
  recordKept : Bool
  deriving DecidableEq, Repr

def hearingProper (h : HearingConduct) : Bool :=
  h.heardCountyEngineer && h.heardAppellant && h.reviewedExhibits && h.recordKept

/-- § 6.03: the written decision is due within three working days of the hearing. -/
def decisionTimely (workingDaysAfterHearing : Nat) : Bool := decide (workingDaysAfterHearing ≤ 3)

/-- § 6.04: an objection to Commissioners Court is filed with its Clerk within
10 days after the decision is filed. -/
def objectionTimely (daysAfterDecision : Nat) : Bool := decide (daysAfterDecision ≤ 10)

/-- § 6.04: Commissioners Court may affirm or reverse. -/
inductive CourtAction where
  | affirm | reverse
  deriving DecidableEq, Repr

/-- § 6.05: what may be appealed to Commissioners Court. -/
inductive Appealable where
  | denial | conditionalApproval | inspectionDecision
  deriving DecidableEq, Repr

/-- § 6.05: filed through the electronic system or by letter to the County
Engineer no later than 15 days after the decision. -/
def directAppealTimely (daysAfterDecision : Nat) : Bool := decide (daysAfterDecision ≤ 15)

/-- § 6.05(1)–(2): what the appeal must state. -/
structure AppealContents where
  /-- Permit application(s), address and project number — or, for an inspection, the permit number. -/
  identifiesPermit : Bool
  /-- For denials or conditional approvals: the comments appealed. -/
  identifiesComments : Bool
  disputedIssues : Bool
  contactInfo : Bool
  deriving DecidableEq, Repr

def appealContentsOk (k : Appealable) (c : AppealContents) : Bool :=
  c.identifiesPermit && c.disputedIssues && c.contactInfo &&
    (k == .inspectionDecision || c.identifiesComments)

/-- § 6.05: the outcome. If the court has not affirmed or reversed within 60
days after filing, a denial or conditional approval becomes an approved permit
and an inspection is waived. -/
inductive Outcome where
  | asDecidedByCourt (a : CourtAction)
  | pending
  | permitDeemedApproved
  | inspectionWaived
  deriving DecidableEq, Repr

def directAppealOutcome (k : Appealable) (daysSinceFiling : Nat) (action : Option CourtAction) :
    Outcome :=
  match action with
  | some a => .asDecidedByCourt a
  | none =>
    if daysSinceFiling > 60 then
      (if k == .inspectionDecision then .inspectionWaived else .permitDeemedApproved)
    else .pending

/-- Which forum hears an appeal of a permit *denial*, according to the
provision consulted. -/
inductive Forum where
  | hearingExaminer | commissionersCourt
  deriving DecidableEq, Repr

/-- Part A § 2.18: the Hearing Examiner holds hearings on "the appeal of a
revocation, suspension, or denial of a SWQ Permit". -/
def denialForum_218 : Forum := .hearingExaminer

/-- Part B § 6.05: "A permit application denial ... may be appealed to Harris
County Commissioners Court". -/
def denialForum_605 : Forum := .commissionersCourt

/-- § 6.06: a variance is granted only on all three findings; economic
hardship alone is never enough. -/
structure VarianceFacts where
  goodCause : Bool
  exceptionalHardship : Bool
  /-- The hardship is only economic. -/
  onlyEconomic : Bool
  /-- No pollutant discharge, public-safety threat, extraordinary public
  expense, nuisance, fraud or victimization of the public. -/
  noHarm : Bool
  deriving DecidableEq, Repr

def varianceGrantable (v : VarianceFacts) : Bool :=
  v.goodCause && v.exceptionalHardship && !v.onlyEconomic && v.noHarm

/-! ### Sections 7–9 -/

/-- § 7.01: forms are provided and approved by the County Engineer and may be
amended or supplanted by the County Engineer. -/
def formAuthority : String := "County Engineer"

/-- § 8.01: fees are set by Commissioners Court; the schedule is not in the text. -/
structure FeeSchedule where
  permit : Cents
  renewal : Cents
  expiredRenewalPerYear : Cents
  amendment : Cents
  master : Cents
  reinspection : Cents
  transfer : Cents
  deriving DecidableEq, Repr

/-- § 8.01: accepted means of payment. -/
inductive Payment where
  | cash | cashiersCheck | moneyOrder | personalCheck | online
  deriving DecidableEq, Repr

/-- § 8.01: a permit paid by a check returned for insufficient funds "becomes invalid". -/
def validAfterPayment (p : Payment) (returnedNSF : Bool) : Bool :=
  !(returnedNSF && (p == .personalCheck || p == .cashiersCheck))

/-- § 8.01: fees are paid when the permit is delivered unless the County
Auditor approved other arrangements. -/
def feeDueAtDelivery (auditorArrangement : Bool) : Bool := !auditorArrangement

/-- § 9.01: civil penalties "up to $1,000 a day for each violation"; each day
is a separate violation. Cents. -/
def maxCivilPenalty (violations days : Nat) : Cents := violations * days * 1_000_00

/-- Local Government Code § 573.003(a): "not more than $1,000 for each
violation", each day a separate violation. Cents. -/
def stateCap (violations days : Nat) : Cents := violations * days * 1_000_00

/-- § 9.02: the County Engineer may issue and file a Certificate of
Non-Compliance when a site does not comply. -/
def mayFileNonCompliance (siteComplies : Bool) : Bool := !siteComplies

/-! ## 3. Statements and proofs -/

/-- **An Industrial Activity Certification is not enough where the project
drains directly to a county MS4.** § 1.02 ¶1 accepts it; ¶2 demands a SWQ
Permit. Read together the permit wins. -/
theorem iac_vs_direct_drainage :
    let p : Project := { industrialCoverage := true, drainsDirectlyToCountyMS4 := true }
    para1Satisfied p .industrialActivityCertification = true ∧
    para2Satisfied p .industrialActivityCertification = false ∧
    authorized p (some .industrialActivityCertification) = false ∧
    authorized p (some .swqPermit) = true := by decide

/-- A covered project with industrial coverage not draining directly may rely
on the certification. -/
example : authorized { industrialCoverage := true } (some .industrialActivityCertification) = true := by
  decide

/-- **"By" and "prior to".** A plat application filed on October 1, 2001 does
not qualify under § 1.04(a); a plan review on that day does under § 1.04(b). -/
theorem by_vs_prior_to :
    exA { platApplication := some 2001_10_01, underway := some 2003_01_01 } = false ∧
    exB { planReview := some 2001_10_01, underway := some 2003_01_01 } = true := by decide

/-- A grandfathered project not underway by October 1, 2003 loses the exemption. -/
example : exB { planReview := some 2001_06_01, underway := some 2003_10_02 } = false := by decide

/-- **The trail exemption reaches only large trails.** A four-acre trail on
undeveloped land is not within § 1.04(f); a six-acre one is. (A four-acre
trail would not be "new development" anyway, Part A § 2.23.) -/
theorem trail_exemption_large_only :
    exF { kind := .hikeAndBikeTrail, signageAndReceptacles := true, area := 4_00 } = false ∧
    exF { kind := .hikeAndBikeTrail, signageAndReceptacles := true, area := 6_00 } = true ∧
    exF { kind := .hikeAndBikeTrail, signageAndReceptacles := false, area := 6_00 } = false := by
  decide

/-- § 1.04(e): a pipeline whose surface reaches one acre with its extensions
loses the exemption. -/
example : exE { kind := .linear, resultingImpervious := 99, imperviousPlansSubmitted := true } = true ∧
    exE { kind := .linear, resultingImpervious := 1_00, imperviousPlansSubmitted := true } = false := by
  decide

/-- Exemptions never reach a project draining directly to a county MS4. -/
theorem no_exemption_with_direct_drainage (p : Project) (h : p.drainsDirectlyToCountyMS4 = true) :
    exempt p = false := by
  simp [exempt, h]

/-- An incomplete application is returned, never issued (§ 1.07). -/
theorem incomplete_returned (a : Application) (o : Bool) (h : applicationComplete a o = false) :
    determine a o = .returnWithWrittenNotice := by
  simp [determine, h]

/-- § 1.06(c): the bond must cover the features on top of the base bond. -/
example : bondOk { bondRequired := true, baseBond := 100_000_00, featureCost := 20_000_00, bond := 119_999_99 } = false := by decide

/-- § 1.08: renewal is refused while any fee is outstanding, whatever else is in. -/
theorem outstanding_blocks_renewal (r : Renewal) (h : r.outstandingFees ≠ 0) : mayRenew r = false := by
  simp [mayRenew, h]

/-- § 1.08: photographs 31 days old are too old. -/
example : mayRenew { applicationForm := true, properOperation := true, engineerCertification := true, photoAgeDays := 31, locationPhoto := true, feePaid := true } = false := by decide

/-- § 1.08: three years expired, three expired-renewal fees. -/
example : expiredRenewalFees 3 500_00 = 1_500_00 := by decide

/-- **Days and months.** § 1.09: 180 days, then up to two six-month
extensions; a third is never counted. With 30-day months the longest period is
540 days; with 31-day months, 552. -/
theorem term_with_extensions :
    startDeadline 2 30 = 540 ∧ startDeadline 2 31 = 552 ∧ startDeadline 5 30 = startDeadline 2 30 := by
  decide

/-- § 1.09: a permit unstarted after 181 days with no extension is invalid. -/
example : permitValidForStart 181 0 30 false = false ∧ permitValidForStart 180 0 30 false = true := by
  decide

/-- § 2.03: changing a structural control's design costs the fee; other changes are free. -/
theorem amendment_fee_only_structural (f : Cents) :
    amendmentFee true f = f ∧ amendmentFee false f = 0 := ⟨rfl, rfl⟩

/-- § 2.04: one non-compliant permit blocks the master permit; the master is
anchored at the permit nearest renewal. -/
example : masterApprovable { politicalSubdivision := true, daysToRenewal := [40, 200], compliant := [true, false] } = false ∧
    masterApprovable { politicalSubdivision := true, daysToRenewal := [40, 200], compliant := [true, true] } = true ∧
    masterAnchor { politicalSubdivision := true, daysToRenewal := [200, 40, 90], compliant := [true, true, true] } = some 40 := by decide

/-- § 3.01: acceptance by the county ends the renewal duty; transfer does not. -/
theorem acceptance_ends_renewal :
    renewalDutyContinues true = false ∧ renewalDutyContinues false = true ∧
      responsible true false = .transferee := ⟨rfl, rfl, rfl⟩

/-- § 4.01(b): with no SWQMP interval, two days without clearing the ditch is a breach. -/
example : permitteeCompliant { compliesWithSWQMP := true, daysSinceSoilRemoval := 2, swqmpRemovalIntervalDays := none, constructionPhase := true, permitPosted := true, allowsInspection := true } = false := by decide

/-- § 4.02: no Certificate of Compliance for features not built as approved. -/
theorem not_as_built_no_certificate (a : AsBuilt) (h : a.builtAsApproved = false) :
    certificateOfCompliance a = false := by
  simp [certificateOfCompliance, h]

/-- § 4.04: on termination of a transfer agreement the obligation reverts to the landowner. -/
theorem reversion : obligationHolder false = .propertyOwner := rfl

/-- § 4.04: without County Engineer approval no transfer takes effect. -/
theorem transfer_needs_approval (t : TransferAgreement) : transferEffective t false = false := by
  simp [transferEffective]

/-- § 5.01: posting without telling anyone does not suspend; both are needed. -/
example : suspended false true = false ∧ suspended true true = true := by decide

/-- § 5.01(c): a notice torn down by anyone else leaves the suspension in force. -/
theorem other_removal_ineffective (c : Bool) : abated c (some .other) = false := by
  cases c <;> rfl

/-- Every revocation ground is a suspension ground (§ 5.01(b)(3)). -/
theorem revocable_suspendable (g : RevocationGround) :
    ∃ s : SuspensionGround, s = .revocable g := ⟨_, rfl⟩

/-- **Eight grounds behind an "or" after the seventh.** § 5.02 ends its list
"Falsifying information ...; or Failing to submit all required certifications"
and then adds "Consistent violation of the NPDES or TPDES permit". Read as an
eighth ground. -/
theorem eight_revocation_grounds : revocationGrounds.length = 8 := rfl

/-- § 5.03: service falls back from permittee to person in charge to posting,
and only posting suspends. -/
theorem service_order :
    serviceMethod true true = .handToPermittee ∧ serviceMethod false true = .handToPersonInCharge ∧
      serviceMethod false false = .postAtJob ∧ postingSuspends (serviceMethod false false) = true := by
  decide

/-- § 5.03: four copies of the complaint in all. -/
example : complaintCopies = 4 := rfl

/-- §§ 5.03, 6.01: both hearing deadlines are 30 days. -/
theorem thirty_day_hearings (d : Nat) : revocationHearingOk d true = suspensionHearingTimely d := by
  simp [revocationHearingOk, suspensionHearingTimely]

/-- §§ 6.01, 6.04: appealing does not lift a suspension. -/
theorem appeal_does_not_abate (b : Bool) : suspensionDuringAppeal true b = true := rfl

/-- **Silence approves.** § 6.05: 61 days after an appeal of a denial with no
court action, the permit is deemed approved; for an inspection, the inspection
is waived; at 60 days the matter is still pending. -/
theorem silence_approves :
    directAppealOutcome .denial 61 none = .permitDeemedApproved ∧
    directAppealOutcome .inspectionDecision 61 none = .inspectionWaived ∧
    directAppealOutcome .denial 60 none = .pending := by decide

/-- An appeal filed on day 16 is late; on day 15, in time (§ 6.05). -/
example : directAppealTimely 16 = false ∧ directAppealTimely 15 = true := by decide

/-- **Two forums for a denial.** Part A § 2.18 places appeals of a permit denial
with the Hearing Examiner; Part B § 6.05 sends them to Commissioners Court. -/
theorem denial_appeal_forum_conflict : denialForum_218 ≠ denialForum_605 := by decide

/-- § 6.06: economic hardship alone never earns a variance. -/
theorem economic_hardship_not_enough (g e n : Bool) :
    varianceGrantable { goodCause := g, exceptionalHardship := e, onlyEconomic := true, noHarm := n } =
      false := by
  simp [varianceGrantable]

/-- § 8.01: a bounced personal check voids the permit; cash cannot bounce. -/
example : validAfterPayment .personalCheck true = false ∧ validAfterPayment .cash true = true := by
  decide

/-- **The county penalty is the state cap.** § 9.01 repeats Local Government
Code § 573.003(a) exactly. -/
theorem penalty_matches_state_cap (v d : Nat) : maxCivilPenalty v d = stateCap v d := rfl

/-- Three violations for ten days: up to $30,000. -/
example : maxCivilPenalty 3 10 = 30_000_00 := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(36, "2.18_-_Hearing_Examiner"),
   (36, "Sec_1.01_Administration_By_County_Engineer"), (36, "Sec_1.02_Permits_Required"),
   (36, "Sec_1.03_Duration"), (36, "Sec_1.04_Applicability"),
   (36, "Sec_1.05_Industrial_Activity_Certification"),
   (36, "Sec_1.06_Stormwater_Quality_Permit_Application"),
   (36, "Sec_1.07_Determination_Of_Permit_Eligibility"), (36, "Sec_1.08_Permit_Renewal"),
   (36, "Sec_1.09_Term_Of_Permits"), (36, "Sec_2.01_Plan_Approval_Required"),
   (36, "Sec_2.02_Plan_Approval_Process"), (36, "Sec_2.03_Plan_Amendment_Process"),
   (36, "Sec_2.04_Master_Stormwater_Quality_Management_Plan_Permit"),
   (36, "Sec_3.01_Ownership_And_Maintenance"),
   (36, "Sec_4.01_Responsibilities_Of_All_Permittees"),
   (36, "Sec_4.02_Certifications_And_Inspections"), (36, "Sec_4.03_Recordation"),
   (36, "Sec_4.04_Transfer"), (36, "Sec_5.01_Suspension_Of_Permits"),
   (36, "Sec_5.02_Permit_Revocation"), (36, "Sec_5.03_Permit_Revocation_Procedures"),
   (36, "Sec_6.01_Permit_Suspension_Appeals"), (36, "Sec_6.02_Hearing_Before_The_Examiner"),
   (36, "Sec_6.03_Filing_Of_Examiner's_Decision"), (36, "Sec_6.04_Review_By_Commissioners_Court"),
   (36, "Sec_6.05_Appeals_-_Permit_Denials_And_Conditional_Approvals_And_Inspections"),
   (36, "Sec_6.06_Variances"), (36, "Sec_7.01_Forms_And_Records"), (36, "Sec_8.01_Fees"),
   (36, "Sec_9.01_Civil_Enforcement"), (36, "Sec_9.02_Certificate_Of_Non-Compliance")]

#guard countyCitesExist countyCites

/-- State sections relied on: Local Government Code § 573.003 (civil penalty). -/
def cites : List (Code × String) := [(.LG, "573.003")]

#guard citesExist cites

end TxLaw.Harris.Rules.EnvironmentStormwaterPermits
