import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 9: alarm systems (part 2)

The provisions of the alarm Rules (Order of 1-8-2013) that
`TxLaw.Harris.Rules.Alarms` leaves aside: who the permit rules reach and what a
permit is not (Secs 2b, 2c, 2d, 2G, 2H); signature, contents, issuance and
denial (3b–3f); tenants (4b); transfer, renewal and reinstatement (5b, 5d–5g);
no refunds (6c); keeping two responders on file (7b); the Penal Code carve-out
(12b); evaluation, records and the emergency waiver for false alarms
(13c, 13d, 13f); a revoked permit as a non-permitted site (14c); the hearing
officer (15a); the alarm abuser class (17b–17e); alarm businesses' duties
(19a–19c); enforcement and miscellany (21C, 22a–22d, 22f–22i).

Layout as in `TxLaw/Rules/Theft.lean`: 1. Types, 2. the text clause by clause,
3. statements and proofs. Days are whole days; money in cents.

**Values the text leaves to the Sheriff**, kept as parameters: the
reliability standards for refusing a permit (3d(4)) – `unreliable`; the block
permitting rules (3f, 19a); the reinstatement renewal policies (5f); the list
of qualified emergencies (13f) – `qualifiedEmergency`; the abuser class
criteria (17c) – `AbuserCriteria`; the reproduction fee for a hard copy (22i,
"in accordance with Chapter 552, Texas Government Code") – `copyFee`.

Findings stated as theorems or comments:
* 3d grants the permit unless a ground in (1)–(4) is found, so the Sheriff has
  no discretion beyond them (`issue_unless_grounds`); 3d(3) needs both an
  earlier unpermitted period *and* money still owed – a debt alone already
  falls under 3d(2), so 3d(3) adds nothing (`ground3_subsumed_by_ground2`).
* 5b makes a permit expire on transfer "in advance" notice or not; the notice
  duty has no stated sanction beyond the general Sec 21 offence.
* 5d says renew "on or before the expiration"; 5g says the application "must
  be filed prior to the expiration date". Filing on the expiration day is timely
  under one and late under the other (`renewal_on_expiry_day`).
* 7b requires "at least two persons or an alarm system business" on file; a
  single person never suffices (`one_person_never_enough`).
* 15a bars as hearing officer anyone with direct knowledge of the allegations;
  the Sheriff is not excepted, so the Sheriff with such knowledge may not hear
  the matter either (`sheriff_with_knowledge_barred`).
* 22a deems mailed or e-mailed notice "sufficient"; Alarms' Sec 14b counts
  receipt of mail ten days after mailing but e-mail on the day sent.
* 22i puts the cost of the review copy "in the permit fee", yet senior
  residential holders pay no permit fee (Sec 6b) – they get the copy free.
-/

namespace TxLaw.Harris.Rules.Alarms2

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- What the Sheriff knows about an application (3d). -/
structure Application where
  /-- 3d(1): a statement was incomplete, misleading or false. -/
  badStatement : Bool := false
  /-- 3d(2): fees, fines, charges, costs or judgments owed to the county. -/
  owesCounty : Bool := false
  /-- 3d(3): the site was earlier unpermitted while under the applicant's control. -/
  previouslyUnpermitted : Bool := false
  /-- 3d(4): history of excessive false alarms from an unreliable system, judged
  by the Sheriff's reliability standards (a parameter, not in the text). -/
  unreliable : Bool := false
  /-- 2c: legal right of ownership or possession of the site. -/
  ownsOrPossesses : Bool := true
  /-- 3b: signed (or submitted electronically) with the affirmations. -/
  signed : Bool := true
  /-- 3b: if the signer is not the permit holder, certified as authorized. -/
  signerIsHolderOrAuthorized : Bool := true
  feePaid : Bool := true
  deriving DecidableEq, Repr

/-- Who is on file to answer alarms (7b). -/
structure Responders where
  persons : Nat
  alarmBusiness : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Sec 2 -/

/-- 2b: Sec 2 does not apply to an alarm business monitoring alarms on others'
premises. -/
def sec2Applies (isAlarmBusiness monitorsOthersPremises : Bool) : Bool :=
  !(isAlarmBusiness && monitorsOthersPremises)

/-- 2d: a permit is valid only for its holder and site. -/
def permitValidFor (holder site permitHolder permitSite : Nat) : Bool :=
  holder == permitHolder && site == permitSite

/-- 2G: county responses follow the responding agency's own policies. 2H: a
permit creates no contract, duty or guarantee of response, and no finding that
the system is suitable or lawful. -/
def permitCreatesDutyToRespond : Bool := false
def permitCertifiesSystem : Bool := false

/-! ### Sec 3: application and issuance -/

/-- 3b: an electronic submission through the Alarm Detail's form counts as the
signature. -/
def signatureOk (signedOnPaper submittedElectronically : Bool) : Bool :=
  signedOnPaper || submittedElectronically

/-- 3c: what the application form must list. -/
structure FormContents where
  permitFees : Bool
  revocationConditions : Bool
  responseFees : Bool
  incorporatesRules : Bool
  deriving DecidableEq, Repr

def formComplete (f : FormContents) : Bool :=
  f.permitFees && f.revocationConditions && f.responseFees && f.incorporatesRules

/-- 3d(3): previously unpermitted **and** still owing. -/
def ground3 (a : Application) : Bool := a.previouslyUnpermitted && a.owesCounty

/-- 3d: grounds on which the Sheriff refuses. -/
def refusalGround (a : Application) : Bool :=
  a.badStatement || a.owesCounty || ground3 a || a.unreliable

/-- 3d with 2c and 3b: the Sheriff "shall issue" on application and fee unless
a ground is found. -/
def shallIssue (a : Application) : Bool :=
  a.ownsOrPossesses && a.signed && a.signerIsHolderOrAuthorized && a.feePaid &&
    !refusalGround a

/-- 3e: a notice of denial is mailed or e-mailed to the address in the
application, states the basis, says the applicant may reapply once the
condition is cured, and a copy is kept. -/
structure DenialNotice where
  sentToApplicationAddress : Bool
  statesBasis : Bool
  saysMayReapply : Bool
  copyRetained : Bool
  deriving DecidableEq, Repr

def denialNoticeOk (n : DenialNotice) : Bool :=
  n.sentToApplicationAddress && n.statesBasis && n.saysMayReapply && n.copyRetained

/-- 3e: may reapply once the cause is resolved. -/
def mayReapply (causeResolved : Bool) : Bool := causeResolved

/-- 3f, 19a: block permitting follows the Sheriff's written rules (parameter);
a participating business files the application for the holder. -/
def blockPermitFiledByBusiness (participates : Bool) : Bool := participates

/-! ### Sec 4b: tenants -/

/-- 4b: a tenant needs a permit before operating the unit's alarm and must name
a representative of the owner or manager who can grant access. -/
def tenantMayOperate (hasPermit namedOwnerRepresentative : Bool) : Bool :=
  hasPermit && namedOwnerRepresentative

/-! ### Sec 5: term, transfer, renewal -/

/-- 5b: on transfer or relinquishment the permit expires on that day; the site
is unpermitted until the transferee obtains a permit. Day numbers. -/
def permitExpiry (termEnd : Nat) (transferDay : Option Nat) : Nat :=
  match transferDay with
  | some t => min t termEnd
  | none => termEnd

/-- 5b: notice must be in writing, by mail or e-mail, in advance. -/
def transferNoticeOk (writtenMailOrEmail : Bool) (noticeDay transferDay : Nat) : Bool :=
  writtenMailOrEmail && noticeDay < transferDay

/-- 5d: renewal "on or before the expiration". -/
def timely5d (filedDay expiryDay : Nat) : Bool := filedDay ≤ expiryDay

/-- 5g: renewal "prior to the expiration date"; filed when the completed,
certified application and fee are received. -/
def timely5g (receivedDay expiryDay : Nat) (complete feeReceived : Bool) : Bool :=
  complete && feeReceived && receivedDay < expiryDay

/-- 5e: renewal only if nothing is owed to the county. -/
def mayRenew (owed : Nat) : Bool := owed == 0

/-- 5f: renewal after revocation is by the Sheriff's reinstatement renewal
policies (a parameter). -/
def lateRenewalAfterRevocation (policyAllows : Bool) : Bool := policyAllows

/-! ### Secs 6c, 7b -/

/-- 6c: no refund of any fee. -/
def refund (_paid : Nat) : Nat := 0

/-- 7b: at all times at least two persons, or an alarm business, able and
willing to perform the Secs 8 and 9 duties. -/
def respondersOk (r : Responders) : Bool := 2 ≤ r.persons || r.alarmBusiness

/-! ### Secs 12b, 13c, 13d, 13f, 14c -/

/-- 12b: Sec 12 does not reach conduct prohibited by Penal Code § 42.06 (false
alarm or report). -/
def sec12Applies (penalCode4206Conduct : Bool) : Bool := !penalCode4206Conduct

/-- 13c: each response is evaluated as necessary to determine if false. 13d: a
record of all charges and payments for the holder, or for the owner or lessee
if there is no valid permit. -/
inductive RecordSubject where
  | permitHolder | ownerOrLessee
  deriving DecidableEq, Repr

def recordSubject (validPermit : Bool) : RecordSubject :=
  if validPermit then .permitHolder else .ownerOrLessee

/-- 13f: the Sheriff may waive false alarm fees for a permitted site in an area
where a qualified emergency (Sheriff's list, a parameter) caused the
activation. -/
def mayWaive (permitted inArea qualifiedEmergency causedActivation : Bool) : Bool :=
  permitted && inArea && qualifiedEmergency && causedActivation

/-- 14c: a revoked permit is a non-permitted site, open to every penalty
including Sec 21. -/
def treatedAsPermitted (revoked : Bool) (valid : Bool) : Bool := valid && !revoked

/-! ### Sec 15a: hearing officer -/

inductive Person where
  | sheriff | designee
  deriving DecidableEq, Repr

/-- 15a: the Sheriff or a designee, and never one with direct knowledge of the
allegations. The bar is worded for designees ("shall not designate any person
... who has direct knowledge"); read with "All hearings shall be held by" it
is applied here to whoever presides – a choice. -/
def mayPreside (_p : Person) (directKnowledge : Bool) : Bool := !directKnowledge

/-! ### Sec 17: alarm abuser class -/

/-- 17b: required content of the class. -/
structure ClassContent where
  responsibleUse : Bool
  problemsAndCosts : Bool
  howToAvoidFalseAlarms : Bool
  deriving DecidableEq, Repr

def classContentOk (c : ClassContent) : Bool :=
  c.responsibleUse && c.problemsAndCosts && c.howToAvoidFalseAlarms

/-- 17c: the Sheriff's criteria for who must attend (a parameter); they "shall
include the frequency and number of false alarms". -/
structure AbuserCriteria where
  mustAttend : (falseAlarms : Nat) → (spanDays : Nat) → Bool

/-- 17d–17e: the Administrator oversees the class and may compensate alarm
businesses, for professional and technical knowledge only. -/
inductive CompensationFor where
  | professionalKnowledge | other
  deriving DecidableEq, Repr

def mayCompensate : CompensationFor → Bool
  | .professionalKnowledge => true
  | .other => false

/-! ### Sec 19: alarm businesses -/

/-- 19b: what a business not in block permitting must provide. -/
structure InstallInfo where
  nameAddressPhone : Bool
  systemType : Bool
  confirmedNotified : Bool
  deriving DecidableEq, Repr

def installInfoOk (i : InstallInfo) : Bool := i.nameAddressPhone && i.systemType && i.confirmedNotified

/-- 19a/19b: which duty applies to a business that installs in the
unincorporated county. -/
inductive BusinessDuty where
  | fileApplication | provideInfo
  deriving DecidableEq, Repr

def businessDuty (blockPermitting : Bool) : BusinessDuty :=
  if blockPermitting then .fileApplication else .provideInfo

/-- 19c: on written request, divulge business records the Detail deems necessary. -/
def mustDivulge (writtenNotice deemedNecessary : Bool) : Bool := writtenNotice && deemedNecessary

/-! ### Secs 21C, 22 -/

/-- 21C: remedies are not limited to LGC ch. 233 subch. D or Transp. Code
§ 502.010. -/
def remediesExclusive : Bool := false

/-- 22a: notice is sufficient if mailed to the billing address or e-mailed to the
designated address in the application or latest amendment. -/
def noticeSufficient (toBillingAddressByMail toDesignatedEmail : Bool) : Bool :=
  toBillingAddressByMail || toDesignatedEmail

/-- 22b: an outage of online services beyond the Detail's control does not
excuse anyone's duties. -/
def outageExcuses : Bool := false

/-- 22d: the County Attorney represents the county in all hearings and collects
unpaid amounts. -/
def countyAttorneyRepresents : Bool := true

/-- 22f: patrol contracts do not affect enforcement. 22h: no liability for
regulating or failing to regulate. -/
def patrolContractsAffectEnforcement : Bool := false
def countyLiable : Bool := false

/-- 22g: words of one gender or number include the others. -/
def includesOtherGenderNumber : Bool := true

/-- 22i: a copy for review is included in the permit fee; a hard copy on request
costs the Gov't Code ch. 552 reproduction charge (`copyFee`, cents, not stated). -/
def hardCopyCharge (copyFee : Nat) (requested : Bool) : Nat := if requested then copyFee else 0

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. Sec 22e (severability) is in the
coverage CSV. Sec 4b is also read by `Alarms` through Sec 4, whose text
repeats it. -/
def countyCites : List (Nat × String) :=
  [(9, "Sec_2b_Premises"), (9, "Sec_2c_Ownership_Or_Possession_Of_Premises"),
   (9, "Sec_2d_Permits_Not_Transferable"), (9, "Sec_2G_Response_By_Law_Enforcement"),
   (9, "Sec_2H_No_Contractual_Duty"), (9, "Sec_3b_Signature_And_Affirmations"),
   (9, "Sec_3c_Fees_And_Conditions"), (9, "Sec_3d_Issuance_Of_Permit"),
   (9, "Sec_3e_Denial_Of_Permit"), (9, "Sec_3f_Rules_For_Block_Permitting"),
   (9, "Sec_4b_Tenants"), (9, "Sec_5b_Transfer_Or_Relinquisment"),
   (9, "Sec_5d_Renewal_Application"), (9, "Sec_5e_No_Unpaid_Fees"),
   (9, "Sec_5f_Reinstatement"), (9, "Sec_5g_Renew_Before_Expiration"),
   (9, "6c_No_Refunds"), (9, "7b_Persons_Named_In_Application"), (9, "Sec_12b_Penal_Code"),
   (9, "Sec_13c_Alarm_Detail_Evaluation"), (9, "Sec_13d_Record_Of_False_Alarms"),
   (9, "Sec_13f_Qualified_Emergency_Waiver"), (9, "Sec_14c_Non-Permitted_Site"),
   (9, "Sec_15a_Hearing_By_Sheriff"), (9, "Sec_17b_Class_Instruction"),
   (9, "Sec_17c_Who_Must_Attend"), (9, "Sec_17d_Administrator_Oversight"),
   (9, "Sec_17e_Compensation"), (9, "Sec_19a_Block_Permitting"),
   (9, "Sec_19b_Required_Information"), (9, "Sec_19c_Business_Records"),
   (9, "Sec_21C_Enforcement_Not_Limited"), (9, "Sec_22a_Manner_Of_Notice"),
   (9, "Sec_22b_Online_Permit_Business"), (9, "Sec_22c_Other_Policies_And_Procedures"),
   (9, "Sec_22d_Harris_County_Attorney"), (9, "Sec_22f_Patrol_Contracts"),
   (9, "Sec_22g_Gender"), (9, "Sec_22h_No_Liability"), (9, "Sec_22i_Copy_Of_Rules")]

#guard countyCitesExist countyCites

/-- State sections relied on. -/
def cites : List (Code × String) := [(.PE, "42.06")]

#guard citesExist cites

/-- With no ground found, the Sheriff must issue to an owner who signed and paid. -/
theorem issue_unless_grounds (a : Application) (h1 : a.ownsOrPossesses = true) (h2 : a.signed = true)
    (h3 : a.signerIsHolderOrAuthorized = true) (h4 : a.feePaid = true)
    (h : refusalGround a = false) : shallIssue a = true := by
  simp [shallIssue, h1, h2, h3, h4, h]

/-- **3d(3) adds nothing**: whenever it applies, 3d(2) does too. -/
theorem ground3_subsumed_by_ground2 (a : Application) (h : ground3 a = true) : a.owesCounty = true := by
  simp [ground3] at h; exact h.2

/-- No permit for someone without ownership or possession (2c). -/
theorem no_permit_without_possession (a : Application) (h : a.ownsOrPossesses = false) :
    shallIssue a = false := by simp [shallIssue, h]

/-- **Renewing on the expiry day.** Timely under 5d, late under 5g. -/
theorem renewal_on_expiry_day (d : Nat) : timely5d d d = true ∧ timely5g d d true true = false := by
  simp [timely5d, timely5g]

/-- A transfer ends the permit no later than the term. -/
theorem transfer_ends_early (e t : Nat) : permitExpiry e (some t) ≤ e := by
  simp [permitExpiry]; omega

/-- Notice on the day of transfer is not "in advance". -/
theorem same_day_notice_late (d : Nat) : transferNoticeOk true d d = false := by
  simp [transferNoticeOk]

/-- No refund, ever. -/
theorem no_refund (p : Nat) : refund p = 0 := rfl

/-- **One person is never enough** under 7b without an alarm business. -/
theorem one_person_never_enough : respondersOk ⟨1, false⟩ = false ∧ respondersOk ⟨0, true⟩ = true := by
  decide

/-- Any debt blocks renewal (5e). -/
theorem debt_blocks_renewal (n : Nat) (h : 0 < n) : mayRenew n = false := by
  simp [mayRenew]; omega

/-- A revoked permit never counts as permitted (14c). -/
theorem revoked_unpermitted (v : Bool) : treatedAsPermitted true v = false := by cases v <;> rfl

/-- **The Sheriff with direct knowledge may not preside** on this file's reading. -/
theorem sheriff_with_knowledge_barred : mayPreside .sheriff true = false := rfl

/-- The waiver needs a qualified emergency that caused the activation. -/
theorem waiver_needs_cause (p i q : Bool) : mayWaive p i q false = false := by
  cases p <;> cases i <;> cases q <;> rfl

/-- Unpermitted sites are recorded against owner or lessee. -/
theorem unpermitted_record : recordSubject false = .ownerOrLessee := rfl

/-- A tenant who names no owner's representative may not operate the alarm. -/
theorem tenant_needs_representative : tenantMayOperate true false = false := rfl

/-- Every installing business has exactly one of the 19a/19b duties. -/
theorem business_duty_total (b : Bool) :
    businessDuty b = .fileApplication ∨ businessDuty b = .provideInfo := by
  cases b <;> simp [businessDuty]

/-- No hard copy, no charge; the review copy is in the permit fee. -/
theorem copy_free_unless_requested (c : Nat) : hardCopyCharge c false = 0 := rfl

/-- A permit is good for one holder and one site only. -/
theorem not_transferable (h s : Nat) : permitValidFor (h + 1) s h s = false := by
  simp [permitValidFor]

/-! ### Worked cases -/

-- A clean application is issued.
example : shallIssue {} = true := by decide
-- An applicant who owes an old false-alarm fee is refused.
example : shallIssue { owesCounty := true } = false := by decide
-- A Penal Code § 42.06 false report is outside Sec 12.
example : sec12Applies true = false := rfl

end TxLaw.Harris.Rules.Alarms2
