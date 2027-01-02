import TxLaw.Rules.Core
import TxLaw.Rules.FA.ConservatorshipAndStanding

/-!
# Family Code §§ 261.201, 157.008, 156.102, 105.002, 107.016, 161.004, 153.134

Confidentiality of abuse reports, the defenses and offset in child support
enforcement, the affidavit needed to modify within one year, juries in suits
affecting children, how long an appointed ad litem serves, termination after an
earlier denial, and court-ordered joint conservatorship. From the official text
as downloaded (current through 2025). §§ 157.006, 107.0141, 153.004(b),
153.133(b)–(c), 156.101 and GV 311.014 are read where these turn on them; the six months of
§ 156.102(b)(3) and (d) are counted by
`FA.ConservatorshipAndStanding.relinquishment`, which already reads the same
words in § 156.101.

**Modelled.**

* § 261.201(a), (b), (b-1), (c), (d), (e), (f), (f-1), (g), (h), (i), (j), (k),
  (l), (m), with (h) applied to each.
* § 157.008(a)–(e), with § 157.006(a)–(b).
* § 156.102(a)–(d).
* § 105.002(a)–(c).
* § 107.016(1)–(2), with the temporary appointment of § 107.0141(a), (d)–(f).
* § 161.004(a)–(b).
* § 153.134(a)–(b), with § 153.133(b)–(c).

**Not modelled.**

* § 261.201(n), a rulemaking duty; what "purposes consistent with this code",
  "essential to the administration of justice" and "likely to endanger" mean;
  the release of fatality information under § 261.203 (a fact here); the
  separate limits on a reporter's identity in § 261.101(d).
* How the balance of a support judgment is computed (§ 157.263),
  interest, the credit of § 157.009, and the possession defense of § 157.007.
* Whether the facts in a § 156.102 affidavit are adequate (a finding), and the
  temporary-order limits of § 156.006.
* The time and fee for a jury demand (Tex. R. Civ. P. 216) and review of a
  verdict for sufficiency of the evidence.
* Who is appointed ad litem in the first place (§§ 107.011–107.013) and fees.
* The grounds of § 161.001 themselves, the standard of proof, and res judicata
  outside § 161.004.
* How the factors of § 153.134(a) are weighed: they are listed, not scored.
* Earlier versions of these sections and the transition clauses of their
  amending acts (among them Acts 2021 ch. 228 and ch. 801 and Acts 2023
  ch. 381), which were not read. A case governed by an older text needs a dated
  version.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.EnforcementOffsetsAndAbuseReports

/-! ## 1. § 261.201: confidentiality of reports and investigation files -/

/-- What a request is about. -/
inductive Info where
  /-- (a)(1): "a report of alleged or suspected abuse or neglect made under this
  chapter". -/
  | report
  /-- (a)(1): "the identity of the person making the report". -/
  | reporterIdentity
  /-- (a)(2): "the files, reports, records, communications, audiotapes,
  videotapes, and working papers used or developed in an investigation under this
  chapter or in providing services as a result of an investigation". -/
  | investigationFile
  /-- Anything neither subdivision names. -/
  | other
  deriving DecidableEq, Repr

/-- (h): "This section does not apply to an investigation of child abuse or
neglect in a home or facility regulated under Chapter 42, Human Resources
Code." -/
def h_sectionApplies (regulatedUnderChapter42 : Bool) : Bool := !regulatedUnderChapter42

/-- (a): "Except as provided by Section 261.203, the following information is
confidential, is not subject to public release under Chapter 552, Government
Code". -/
def a_confidential (regulatedUnderChapter42 releasedUnder261203 : Bool) (x : Info) : Bool :=
  h_sectionApplies regulatedUnderChapter42 && !releasedUnder261203 && x != .other

/-- (a): confidential information "may be disclosed only for purposes consistent
with this code and applicable federal or state law or under rules adopted by an
investigating agency". `true` means this subsection does not forbid it. -/
def a_mayDisclose (confidential consistentWithCodeAndLaw underAgencyRules : Bool) : Bool :=
  !confidential || consistentWithCodeAndLaw || underAgencyRules

/-- (b)(3)(B): whose "life or safety" the disclosure is likely to endanger. -/
structure Danger where
  /-- (i): "a child who is the subject of the report". -/
  childSubject : Bool := false
  /-- (ii): "a person who makes a report". -/
  reporter : Bool := false
  /-- (iii): "any other person who participates in an investigation of reported
  abuse or neglect or who provides care for the child". -/
  participantOrCaregiver : Bool := false
  deriving DecidableEq, Repr

/-- (b)(3)(B) and (c)(2)(B): "not likely to endanger the life or safety of" any
of the three. -/
def notLikelyToEndanger (d : Danger) : Bool :=
  !d.childSubject && !d.reporter && !d.participantOrCaregiver

/-- The steps and findings of (b), also borrowed by (b-1). -/
structure DisclosureRecord where
  /-- (h): the investigation was of a home or facility regulated under Chapter
  42, Human Resources Code. -/
  regulatedUnderChapter42 : Bool := false
  /-- (b)(1): "a motion has been filed"; for (b-1), a party's motion before the
  judge. -/
  motionFiled : Bool := false
  /-- (b)(2): notice of hearing "served on the investigating agency". -/
  agencyServed : Bool := false
  /-- (b)(2): "and all other interested parties". -/
  otherInterestedPartiesServed : Bool := false
  hearingHeld : Bool := false
  inCameraReview : Bool := false
  /-- (b)(3)(A): "essential to the administration of justice". -/
  essential : Bool := false
  danger : Danger := {}
  deriving DecidableEq, Repr

/-- (b)(2) with the review and determination of (b)(3). -/
def b2b3 (r : DisclosureRecord) : Bool :=
  r.agencyServed && r.otherInterestedPartiesServed && r.hearingHeld && r.inCameraReview &&
    r.essential && notLikelyToEndanger r.danger

/-- (b): "A court may order the disclosure" if (1), (2) and (3). `false` for a
Chapter 42 facility means that this section gives no order, (h). -/
def b_mayOrder (r : DisclosureRecord) : Bool :=
  h_sectionApplies r.regulatedUnderChapter42 && r.motionFiled && b2b3 r

/-- (b-1): "the license or certification of a professional, as defined by Section
261.101(b), or an educator, as defined by Section 5.001, Education Code". -/
inductive LicenseMatter where
  | professional | educator | other
  deriving DecidableEq, Repr

/-- (b-1): "On a motion of one of the parties in a contested case before an
administrative law judge ... the administrative law judge may order the
disclosure of information ... that relates to the matter", after the (b)(2)
notice and the (b)(3) review and determination. -/
def b1_mayOrder (contestedCase : Bool) (subject : LicenseMatter) (relatesToMatter : Bool)
    (r : DisclosureRecord) : Bool :=
  h_sectionApplies r.regulatedUnderChapter42 && contestedCase && subject != .other &&
    r.motionFiled && relatesToMatter && b2b3 r

/-- (b-1): "Before the department may release information under this subsection,
the department must edit the information to protect the confidentiality of the
identity of any person who makes a report". -/
def b1_mayRelease (ordered reporterIdentityEditedOut : Bool) : Bool :=
  ordered && reporterIdentityEditedOut

/-- The facts of a disclosure on the court's own motion. -/
structure OwnMotionRecord where
  /-- (h), as in `DisclosureRecord`. -/
  regulatedUnderChapter42 : Bool := false
  /-- (c)(1): rendered "at a hearing for which all parties have been given
  notice". -/
  allPartiesNoticed : Bool := false
  essential : Bool := false
  danger : Danger := {}
  reducedToWriting : Bool := false
  onRecordInOpenCourt : Bool := false
  deriving DecidableEq, Repr

/-- (c): "In addition to Subsection (b), a court, on its own motion, may order
disclosure" if (1), (2) and "(3) the order is reduced to writing or made on the
record in open court". -/
def c_mayOrder (r : OwnMotionRecord) : Bool :=
  h_sectionApplies r.regulatedUnderChapter42 && r.allPartiesNoticed && r.essential &&
    notLikelyToEndanger r.danger &&
    (r.reducedToWriting || r.onRecordInOpenCourt)

/-- (d): who asks for the history of a child. -/
inductive HistoryRequester where
  /-- "The adoptive parents of a child who was the subject of an investigation". -/
  | adoptiveParentOfSubject
  /-- "an adult who was the subject of an investigation as a child". -/
  | adultFormerSubject
  | other
  deriving DecidableEq, Repr

/-- (d): entitled "to examine and make copies of any report, record, working
paper, or other information in the possession, custody, or control of the state
that pertains to the history of the child". -/
def d_entitled (regulatedUnderChapter42 : Bool) (who : HistoryRequester) : Bool :=
  h_sectionApplies regulatedUnderChapter42 && who != .other

/-- (d): the department "may edit the documents to protect the identity of the
biological parents and any other person whose identity is confidential, unless
this information is already known to the adoptive parents or is readily
available through other sources". A choice: the words "known to the adoptive
parents" are applied as written even when the requester is the adult former
subject. Under (h) there is no power under this section to edit. -/
def d_mayEditIdentity (regulatedUnderChapter42 knownToAdoptiveParents readilyAvailable : Bool) :
    Bool :=
  h_sectionApplies regulatedUnderChapter42 && !knownToAdoptiveParents && !readilyAvailable

/-- (e) and (f), with (h): is the department under the duty to notify of the
right to examine, and to give the opportunity? (f) says "a child"; there is
information "under this section" to examine where there was an
investigation. -/
def e_noticeRequired (regulatedUnderChapter42 childWasSubjectOfInvestigation : Bool) : Bool :=
  h_sectionApplies regulatedUnderChapter42 && childWasSubjectOfInvestigation

/-- (e): "Before placing a child who was the subject of an investigation, the
department shall notify the prospective adoptive parents of their right to
examine". A `Day` carries no hour, so notice on the day of placement counts only
on a finding that it came first. Only the order of the two events is asked here;
whether there is a duty at all is `e_noticeRequired`. -/
def e_noticeTimely (notified placed : Day) (earlierTheSameDay : Bool) : Bool :=
  decide (notified < placed) || (notified == placed && earlierTheSameDay)

/-- (f): an opportunity to examine "as early as practicable before placing a
child". Practicability is a finding; the opportunity must also come first. -/
def f_opportunityTimely (offered placed : Day) (earlierTheSameDay asEarlyAsPracticable : Bool) :
    Bool :=
  asEarlyAsPracticable && e_noticeTimely offered placed earlierTheSameDay

/-- (f-1): the department "shall provide to a relative or other individual with
whom a child is placed any information the department considers necessary" to
meet the child's needs. -/
def f1_mustProvide
    (regulatedUnderChapter42 childPlacedWithRecipient departmentConsidersNecessary : Bool) : Bool :=
  h_sectionApplies regulatedUnderChapter42 && childPlacedWithRecipient &&
    departmentConsidersNecessary

/-- Who holds the information. -/
inductive Agency where
  /-- "the department". -/
  | department
  /-- The Texas Juvenile Justice Department. -/
  | juvenileJustice
  /-- "an investigating agency, other than the department or the Texas Juvenile
  Justice Department". -/
  | otherInvestigatingAgency
  deriving DecidableEq, Repr

/-- Who asks about reported abuse of a child. -/
inductive Requester where
  | parent | managingConservator | legalRepresentative
  /-- The child who is the subject, with age in completed years. -/
  | theChild (age : Nat)
  | other
  deriving DecidableEq, Repr

/-- "the parent, managing conservator, or other legal representative of a child
who is the subject of reported abuse or neglect". -/
def isParentOrRepresentative : Requester → Bool
  | .parent | .managingConservator | .legalRepresentative => true
  | _ => false

/-- (g): "Notwithstanding Subsection (b), the department, on request and subject
to department rule, shall provide" that person the information "if the
department has edited the information to protect the confidentiality of the
identity of the person who made the report and any other person whose life or
safety may be endangered". `edited` covers both. -/
def g_departmentProvides (regulatedUnderChapter42 : Bool) (agency : Agency) (who : Requester)
    (requested edited : Bool) : Bool :=
  h_sectionApplies regulatedUnderChapter42 && agency == .department &&
    isParentOrRepresentative who && requested && edited

/-- (k): "Notwithstanding Subsection (a), an investigating agency, other than the
department or the Texas Juvenile Justice Department, on request, shall provide"
it to the same persons, "or to the child if the child is at least 18 years of
age", and "shall withhold information under this subsection if the parent,
managing conservator, or other legal representative of the child requesting the
information is alleged to have committed the abuse or neglect". -/
def k_agencyProvides (regulatedUnderChapter42 : Bool) (agency : Agency) (who : Requester)
    (requested allegedToHaveCommitted : Bool) : Bool :=
  h_sectionApplies regulatedUnderChapter42 && agency == .otherInvestigatingAgency && requested &&
    match who with
    | .theChild age => decide (18 ≤ age)
    | .other => false
    | _ => !allegedToHaveCommitted

/-- (i): the Texas Juvenile Justice Department "shall release a report" if "(1)
the report relates to a report of abuse or neglect involving a child committed
to the Texas Juvenile Justice Department during the period that the child is
committed to that department; and (2)" it "is not prohibited by Chapter 552,
Government Code, or other law from disclosing the report". A choice: "during
the period" dates the report, not the release, which may come later. -/
def i_mustRelease (regulatedUnderChapter42 : Bool) (committed : Day) (discharged : Option Day)
    (reported : Day) (prohibitedByLaw : Bool) : Bool :=
  h_sectionApplies regulatedUnderChapter42 && decide (committed ≤ reported) &&
    discharged.all (fun d => decide (reported ≤ d)) && !prohibitedByLaw

/-- (j): whose identity the Texas Juvenile Justice Department edits out of a
report released under (i). -/
inductive NamedIn where
  | childSubject | reporter
  /-- "any other person whose life or safety may be endangered". -/
  | otherPerson (mayBeEndangered : Bool)
  deriving DecidableEq, Repr

/-- (j)(1)–(3). -/
def j_mustEdit (regulatedUnderChapter42 : Bool) (who : NamedIn) : Bool :=
  h_sectionApplies regulatedUnderChapter42 && match who with
    | .childSubject | .reporter => true
    | .otherPerson endangered => endangered

/-- (l): an item in a record to be inspected or copied under (k). -/
inductive RecordItem where
  /-- (l)(1): "personally identifiable information about a victim or witness".
  A choice: the age is the age at the time of redaction. -/
  | victimOrWitness (age : Nat) (isSubjectChild otherChildOfRequester : Bool)
  /-- (l)(2): excepted from required disclosure under Chapter 552 or other law. -/
  | exceptedByOtherLaw
  /-- (l)(3): "the identity of the person who made the report". -/
  | reporterIdentity
  | other
  deriving DecidableEq, Repr

/-- (l): what the custodian "must redact". (l)(1)(B) excepts "another child of
the parent, managing conservator, or other legal representative requesting the
information", so it does nothing when the adult child is the requester. -/
def l_mustRedact (regulatedUnderChapter42 : Bool) (who : Requester) (item : RecordItem) : Bool :=
  h_sectionApplies regulatedUnderChapter42 && match item with
    | .victimOrWitness age isSubject sibling =>
        decide (age < 18) && !isSubject && !(isParentOrRepresentative who && sibling)
    | .exceptedByOtherLaw | .reporterIdentity => true
    | .other => false

/-- (m): why a department employee wants the reporter's identity. -/
inductive EmployeeBasis where
  /-- (m)(1): "directly involved with an investigation, case, or other process
  involving the child who is the subject of the report or the child's parent or
  other person having legal custody of the child". -/
  | directlyInvolved
  /-- (m)(2): "supervises, directly or indirectly, an employee described by
  Subdivision (1)". -/
  | supervisesDirectlyInvolved
  /-- (m)(3): "any other legitimate professional interest" in such a matter,
  and whether it "necessitates access to the identity". -/
  | otherInterest (legitimate necessitatesAccess : Bool)
  | none
  deriving DecidableEq, Repr

/-- (m): the employee "may only have access" to the reporter's identity if (1),
(2) or (3). `true` means this subsection does not forbid it, so under (h), which
lifts the limit, it is `true` for any basis. -/
def m_mayAccess (regulatedUnderChapter42 : Bool) (basis : EmployeeBasis) : Bool :=
  !h_sectionApplies regulatedUnderChapter42 || match basis with
    | .directlyInvolved | .supervisesDirectlyInvolved => true
    | .otherInterest legitimate necessary => legitimate && necessary
    | .none => false

/-! ## 2. § 157.008: defenses to enforcing child support, and the offset -/

/-- The facts behind (a) and (b). -/
structure Relinquishment where
  /-- (a): "the obligee voluntarily relinquished". -/
  voluntary : Bool
  /-- (a): "to the obligor actual possession and control of a child". -/
  actualPossessionAndControl : Bool
  /-- The days the obligor had the child that way. -/
  days : List Day
  /-- (b): the days of "court-ordered periods of possession of and access to the
  child". -/
  courtOrdered : List Day := []
  /-- (b): "actual support must have been supplied by the obligor". -/
  obligorSuppliedSupport : Bool
  deriving Repr

/-- (b): the relinquished time "in excess of any court-ordered periods". A
choice: measured day by day, so any relinquished day outside the ordered periods
is excess, and the defense, pleaded "in whole or in part", reaches that part. -/
def b_excessDays (r : Relinquishment) : List Day :=
  r.days.filter fun d => !r.courtOrdered.contains d

/-- (a) and (b) together. -/
def a_possessionDefense (r : Relinquishment) : Bool :=
  r.voluntary && r.actualPossessionAndControl && !(b_excessDays r).isEmpty &&
    r.obligorSuppliedSupport

/-- What the motion for enforcement asks for. -/
inductive Sought where
  | contempt
  /-- "the violation of a condition of community service requiring payment of
  child support". -/
  | communityServiceViolation
  | moneyJudgment
  | otherRemedy
  deriving DecidableEq, Repr

/-- (c): "lacked the ability ... lacked property ... attempted unsuccessfully to
borrow ... and knew of no source". -/
structure Inability where
  lackedAbility : Bool
  lackedProperty : Bool
  attemptedToBorrow : Bool
  obtainedTheLoan : Bool
  knewOfASource : Bool
  deriving DecidableEq, Repr

/-- (c)(1)–(4), all four. -/
def c_inability (i : Inability) : Bool :=
  i.lackedAbility && i.lackedProperty && (i.attemptedToBorrow && !i.obtainedTheLoan) &&
    !i.knewOfASource

/-- (c): inability is a defense "to an allegation of contempt or of the violation
of a condition of community service", not to other relief. -/
def c_reaches : Sought → Bool
  | .contempt | .communityServiceViolation => true
  | .moneyJudgment | .otherRemedy => false

/-- § 157.006: "The issue of the existence of an affirmative defense ... does not
arise unless evidence is admitted supporting the defense" and "The respondent
must prove the affirmative defense by a preponderance of the evidence." -/
def s157_006 (evidenceAdmitted provedByPreponderance : Bool) : Bool :=
  evidenceAdmitted && provedByPreponderance

/-- Whether a proved defense under § 157.008 answers the relief sought, "in whole
or in part". (a) answers "a motion for enforcement of child support", whatever it
asks. -/
def defeats (sought : Sought) (possession : Option Relinquishment)
    (inability : Option Inability) (evidenceAdmitted provedByPreponderance : Bool) : Bool :=
  s157_006 evidenceAdmitted provedByPreponderance &&
    (possession.any a_possessionDefense || (c_reaches sought && inability.any c_inability))

/-- (d): "during a time subject to an affirmative defense under this section". A
choice: the words read literally, so a time under (c) counts as well. -/
def d_timeSubject (underA underC : Bool) : Bool := underA || underC

/-- How "actual support" is shown for a month (*In re A.M.*, `CaseLaw`). -/
inductive SupportProof where
  /-- An amount proved. -/
  | proved (amount : Cents)
  /-- Undisputed that the obligor alone supported the child: the court may take
  the ordered amount. -/
  | soleSupportUndisputed
  | notShown
  deriving DecidableEq, Repr

/-- One periodic payment. -/
structure Month where
  /-- (e): the periodic payment "previously ordered by the court". -/
  ordered : Cents
  /-- How much of it the obligor paid the obligee. -/
  paid : Cents
  support : SupportProof
  /-- (d): the month is "a time subject to an affirmative defense". -/
  subjectToDefense : Bool := true
  deriving DecidableEq, Repr

/-- The actual support shown for a month. -/
def supportShown (m : Month) : Cents :=
  match m.support with
  | .proved a => a
  | .soleSupportUndisputed => m.ordered
  | .notShown => 0

/-- (e): "An action against the obligee for support supplied to a child is
limited to the amount of periodic payments previously ordered by the court." A
choice: the limit is taken payment by payment, and reaches offsets as well as
counterclaims. -/
def e_limit (amount ordered : Cents) : Cents := min amount ordered

/-- What (d) can give for one month. (d) is a defense, so nothing without a
"claim of the obligee" (*In re A.M.*). -/
def d_credit (claimPending : Bool) (m : Month) : Cents :=
  if claimPending && m.subjectToDefense then e_limit (supportShown m) m.ordered else 0

/-- (d) as an offset: against what was not paid. -/
def d_offset (claimPending : Bool) (m : Month) : Cents :=
  min (d_credit claimPending m) (m.ordered - m.paid)

/-- (d) as a counterclaim for reimbursement: for what was paid. A choice for a
month paid in part: the unpaid part is offset first and only the rest of the
credit is reimbursed. -/
def d_reimbursement (claimPending : Bool) (m : Month) : Cents :=
  min (d_credit claimPending m - d_offset claimPending m) m.paid

/-- Offsets and reimbursements over several months. -/
def d_total (claimPending : Bool) (months : List Month) : Cents :=
  (months.map fun m => d_offset claimPending m + d_reimbursement claimPending m).sum

/-- What remains of the obligee's claim after (d). The reimbursement is "against
the claim of the obligee", and the Supreme Court calls the statute "purely
defensive" (*In re A.M.*, `CaseLaw.reimbursementIsDefensive_ruling`). A choice: a
credit larger than the claim wipes it out and recovers nothing more from the
obligee (`CaseLaw.recoveryBeyondClaim`). -/
def d_balance (claim : Cents) (months : List Month) : Cents :=
  claim - d_total true months

/-! ## 3. § 156.102: changing the primary residence within a year -/

/-- The order sought to be modified. -/
structure PriorOrder where
  /-- (a): "the date of the rendition of the order". -/
  rendered : Day
  /-- (a): the signing of "a mediated or collaborative law settlement agreement
  on which the order is based". -/
  settlementSigned : Option Day := none
  deriving DecidableEq, Repr

/-- (a): the last day that is "not later than one year after the earlier of" the
two. A choice: Gov't Code § 311.014(b) extends a period ending on a Saturday,
Sunday or legal holiday. -/
def a_lastDayWithinYear (holiday : Holidays) (o : PriorOrder) : Day :=
  let start := match o.settlementSigned with
    | none => o.rendered
    | some s => o.rendered.earlier s
  (plusYears start 1).rollPast fun d => isWeekend d || holiday d

/-- (a): the affidavit is required of a suit "seeking to modify the designation
of the person having the exclusive right to designate the primary residence" and
filed within the year. -/
def a_affidavitRequired (holiday : Holidays) (o : PriorOrder) (seeksToChangeHolder : Bool)
    (filed : Day) : Bool :=
  seeksToChangeHolder && decide (filed ≤ a_lastDayWithinYear holiday o)

/-- (b)(1)–(3): the allegations an affidavit may make. -/
inductive Allegation where
  /-- (1): the child's "present environment may endanger the child's physical
  health or significantly impair the child's emotional development". -/
  | endangerment
  /-- (2): the holder of the right "is the person seeking or consenting to the
  modification and the modification is in the best interest of the child". -/
  | holderSeeksOrConsents (bestInterestAlleged : Bool)
  /-- (3): the holder "has voluntarily relinquished the primary care and
  possession of the child for at least six months and the modification is in the
  best interest of the child". `military`: the relinquishment was temporary,
  during deployment, mobilization or temporary military duty. -/
  | relinquished (since : Day) (military bestInterestAlleged : Bool)
  deriving DecidableEq, Repr

/-- (b), with (d): may this allegation be relied on? "Subsection (b)(3) does not
apply to a person who ... has temporarily relinquished" the child during
military duty. A choice: the months of "for at least six months" are counted to
the day of filing, not to a later affidavit or the hearing
(`CaseLaw.sixMonthsCountedToFiling`). -/
def b_available (filed : Day) : Allegation → Bool
  | .endangerment => true
  | .holderSeeksOrConsents best => best
  | .relinquished since military best =>
      best && FA.ConservatorshipAndStanding.relinquishment
        { bestInterest := best, relinquishedSince := some since, militaryDuty := military } filed

/-- An allegation and the court's determination "that facts adequate to support"
it "are stated in the affidavit". -/
structure Pleaded where
  allegation : Allegation
  factsAdequate : Bool
  deriving DecidableEq, Repr

/-- What (c) does with the suit. -/
inductive Gate where
  /-- This section asks for no affidavit. -/
  | noAffidavitNeeded
  /-- "the court shall set a time and place for the hearing". -/
  | setHearing
  /-- "The court shall deny the relief sought and refuse to schedule a
  hearing". -/
  | denyNoHearing
  deriving DecidableEq, Repr

/-- (c). `affidavit` is what is on file when the court decides, `none` if none
was executed and attached. -/
def c_gate (holiday : Holidays) (o : PriorOrder) (seeksToChangeHolder : Bool) (filed : Day)
    (affidavit : Option (List Pleaded)) : Gate :=
  if a_affidavitRequired holiday o seeksToChangeHolder filed then
    if affidavit.any (fun ps => ps.any fun p => b_available filed p.allegation && p.factsAdequate)
    then .setHearing else .denyNoHearing
  else .noAffidavitNeeded

/-! ## 4. § 105.002: trial by jury -/

/-- (a) and (b): "a party may demand a jury trial" except in "(1) a suit in which
adoption is sought, including a trial on the issue of denial or revocation of
consent to the adoption by the managing conservator; or (2) a suit to adjudicate
parentage under Chapter 160". A choice: the bar reaches the whole suit, also the
termination or custody issues joined in it. -/
def ab_mayDemandJury (adoptionSought adjudicatesParentageUnder160 : Bool) : Bool :=
  !adoptionSought && !adjudicatesParentageUnder160

/-- The issues (c) names, and `other` for the rest. -/
inductive Issue where
  /-- (c)(1)(A)–(C). -/
  | soleManagingConservator | jointManagingConservators | possessoryConservator
  /-- (c)(1)(D): which joint managing conservator designates the primary
  residence. -/
  | whichJointDesignatesResidence
  /-- (c)(1)(E): whether to restrict the area. -/
  | whetherToRestrictArea
  /-- (c)(1)(F): the area, which arises only "if a restriction described by
  Paragraph (E) is imposed". -/
  | restrictedArea (restrictionImposed : Bool)
  /-- (c)(2)(A): "support under Chapter 154 or Chapter 159". -/
  | support
  /-- (c)(2)(B): "a specific term or condition of possession of or access to the
  child". -/
  | possessionTerm
  /-- (c)(2)(C): any other "right or duty of a conservator". -/
  | otherRightOrDuty
  /-- Not named in (c), such as the grounds for termination. -/
  | other
  deriving DecidableEq, Repr

inductive JuryEffect where
  /-- "a party is entitled to a verdict by the jury and the court may not
  contravene" it. -/
  | binding
  /-- "the court may not submit to the jury questions" on it. -/
  | maySubmitNoQuestion
  /-- (c) says nothing. -/
  | notAddressed
  deriving DecidableEq, Repr

/-- (c): "In a jury trial". -/
def c_effect : Issue → JuryEffect
  | .soleManagingConservator | .jointManagingConservators | .possessoryConservator
  | .whichJointDesignatesResidence | .whetherToRestrictArea => .binding
  | .restrictedArea imposed => if imposed then .binding else .notAddressed
  | .support | .possessionTerm | .otherRightOrDuty => .maySubmitNoQuestion
  | .other => .notAddressed

/-! ## 5. § 107.016: how long the ad litem serves -/

/-- (1): the child's representatives. -/
inductive ChildRep where
  | guardianAdLitem | attorneyAdLitem | dualRole
  deriving DecidableEq, Repr

/-- The lead-in: "a suit filed by a governmental entity in which termination of
the parent-child relationship or appointment of the entity as conservator of the
child is requested". -/
def leadIn (filedByGovernmentalEntity terminationRequested entityConservatorRequested : Bool) :
    Bool :=
  filedByGovernmentalEntity && (terminationRequested || entityConservatorRequested)

/-- (1)(A)–(B): an order appointing DFPS managing conservator "shall provide for
the continuation of the appointment of the guardian ad litem or the attorney ad
litem for the child, or an attorney appointed to serve in the dual role", and
"may provide for the continuation" of both "if both have been appointed". -/
def one_orderSuffices (suitInLeadIn appointsDfps : Bool) (appointed continued : List ChildRep) :
    Bool :=
  !(suitInLeadIn && appointsDfps) ||
    (!continued.isEmpty && continued.all appointed.contains)

/-- (1): the continued appointment lasts "as long as the child remains in the
conservatorship of the department". -/
def one_childAppointmentLasts (continuedByOrder inDfpsConservatorship : Bool) : Bool :=
  continuedByOrder && inDfpsConservatorship

/-- (2): what has happened to end a parent's (or alleged father's) attorney ad
litem. -/
structure ParentAttorney where
  /-- (A): "the suit affecting the parent-child relationship is dismissed". -/
  suitDismissed : Option Day := none
  /-- (B): "all appeals in relation to any final order terminating parental
  rights are exhausted or waived". -/
  terminationAppealsEnded : Option Day := none
  /-- (C): the attorney "is relieved of the attorney's duties or replaced". -/
  relievedOrReplaced : Option Day := none
  /-- (C): the "finding of good cause is rendered by the court on the record". -/
  goodCauseOnRecord : Option Day := none
  deriving DecidableEq, Repr

/-- (2)(C): the relief or replacement counts only "after a finding of good
cause is rendered by the court on the record". A choice: a finding rendered the
same day counts, a `Day` carrying no hour (`CaseLaw.sameDayGoodCause`). -/
def two_c (a : ParentAttorney) : Option Day :=
  match a.relievedOrReplaced, a.goodCauseOnRecord with
  | some r, some g => if g ≤ r then some r else none
  | _, _ => none

/-- The earliest of the days that have occurred. -/
def earliestOf (ds : List (Option Day)) : Option Day :=
  match ds.filterMap id with
  | [] => none
  | d :: rest => some (rest.foldl LawCore.Day.earlier d)

/-- How long a parent's or alleged father's attorney ad litem serves, as asked of
these sections. -/
inductive ParentTerm where
  /-- The suit is outside the lead-in, so § 107.016 says nothing. -/
  | notSpoken
  /-- No ending event has occurred. -/
  | goesOn
  | endsOn (d : Day)
  deriving DecidableEq, Repr

/-- The three events of (2)(A)–(C). -/
def two_events (a : ParentAttorney) : List (Option Day) :=
  [a.suitDismissed, a.terminationAppealsEnded, two_c a]

/-- (2), under the lead-in "In a suit filed by a governmental entity in which
termination ... or appointment of the entity as conservator of the child is
requested" (`leadIn`): the attorney "continues to serve in that capacity until
the earliest of" (A), (B) and (C). This is (2) read alone; for a temporary
appointment see `parentAppointmentEnds`. -/
def two_appointmentEnds (suitInLeadIn : Bool) (a : ParentAttorney) : ParentTerm :=
  if suitInLeadIn then
    match earliestOf (two_events a) with
    | some d => .endsOn d
    | none => .goesOn
  else .notSpoken

/-- § 107.0141: the temporary appointment of an attorney ad litem for a parent,
made when a temporary restraining order or attachment of the child issues under
Chapter 262. -/
structure TemporaryAppointment where
  /-- (a): the day of "the court's determination of whether the parent is
  indigent". -/
  indigencyDetermined : Option Day := none
  /-- (e): the day the court receives the summary that the parent could not be
  identified or located. -/
  notLocatedSummaryReceived : Option Day := none
  /-- (d): the parent is indigent and the court appoints the attorney "to continue
  to represent the parent under Section 107.013(a)(1)". -/
  continuedUnder107013 : Bool := false
  deriving DecidableEq, Repr

/-- § 107.0141(e): "On receipt of the summary" that the attorney "was unable to
identify or locate the parent", "the court shall discharge the attorney ad
litem". No good cause is asked. -/
def s107_0141e_mustDischarge (identifiedOrLocated summaryReceived : Bool) : Bool :=
  !identifiedOrLocated && summaryReceived

/-- § 107.0141(f): the parent is identified or located "and the court determines
that the parent is not indigent". -/
def s107_0141f_mustDischarge (identifiedOrLocated determinedNotIndigent : Bool) : Bool :=
  identifiedOrLocated && determinedNotIndigent

/-- § 107.0141(a), (d), (e): the day the temporary appointment ends. `none`: it
has not, or it was continued under (d), and § 107.016(2) is left to govern. -/
def s107_0141_temporaryEnds (t : TemporaryAppointment) : Option Day :=
  if t.continuedUnder107013 then none
  else earliestOf [t.indigencyDetermined, t.notLocatedSummaryReceived]

/-- The end of a parent's appointment, `temporary` being `none` for one not made
under § 107.0141. A choice: a temporary appointment ends as § 107.0141 says,
though § 107.016(2) speaks of any attorney ad litem for a parent "appointed
under this subchapter"; an earlier event under (2) ends it too
(`CaseLaw.temporaryAppointmentEnds`). -/
def parentAppointmentEnds (suitInLeadIn : Bool) (temporary : Option TemporaryAppointment)
    (a : ParentAttorney) : ParentTerm :=
  match temporary.bind s107_0141_temporaryEnds with
  | none => two_appointmentEnds suitInLeadIn a
  | some t =>
    match earliestOf (some t :: if suitInLeadIn then two_events a else []) with
    | some d => .endsOn d
    | none => .goesOn

/-! ## 6. § 161.004: termination after an earlier petition was denied -/

/-- (a)(2): "the circumstances of the child, parent, sole managing conservator,
possessory conservator, or other party affected by the order denying
termination". -/
inductive Affected where
  | child | parent | soleManagingConservator | possessoryConservator | otherAffectedParty
  deriving DecidableEq, Repr

structure RenewedPetition where
  /-- When the order that denied termination was rendered. -/
  denialRendered : Day
  /-- (a)(1): when this petition was filed. -/
  filed : Day
  /-- (a)(2): those whose circumstances "have materially and substantially
  changed since the date that the order was rendered". -/
  changedSinceDenial : List Affected
  /-- (a)(3): the days on which the parent committed "an act listed under
  Section 161.001". -/
  actDays : List Day
  /-- (a)(4). -/
  bestInterest : Bool
  deriving Repr

/-- (a): "The court may terminate" if (1), (2), (3) and (4). (1) is "filed after
the date" and (3) "before the date" the denial was rendered, so the day itself
satisfies neither. -/
def a_mayTerminate (p : RenewedPetition) : Bool :=
  decide (p.denialRendered < p.filed) && !p.changedSinceDenial.isEmpty &&
    p.actDays.any (fun d => decide (d < p.denialRendered)) && p.bestInterest

/-- (b): "the court may consider evidence presented at a previous hearing in a
suit for termination of the parent-child relationship of the parent with respect
to the same child". -/
def b_mayConsider (suitForTermination sameParent sameChild : Bool) : Bool :=
  suitForTermination && sameParent && sameChild

/-! ## 7. § 153.134: court-ordered joint conservatorship -/

/-- (a)(1)–(7). -/
inductive Factor where
  | childBenefits | sharedDecisions | encouragesOtherParent | priorChildRearing
  | proximity | childPreference | otherRelevant
  deriving DecidableEq, Repr

/-- (a): the factors for a child of this age. (6) reads "if the child is 12 years
of age or older, the child's preference, if any". -/
def a_factors (childAge : Nat) : List Factor :=
  [.childBenefits, .sharedDecisions, .encouragesOtherParent, .priorChildRearing, .proximity] ++
    (if 12 ≤ childAge then [.childPreference] else []) ++ [.otherRelevant]

/-- (a): "If a written agreed parenting plan is not filed with the court". A
choice: a plan a parent has repudiated is no longer "agreed". -/
def a_governs (planFiled planRepudiated : Bool) : Bool := !planFiled || planRepudiated

/-- (a): may the court appoint joint managing conservators under this
subsection: "only if the appointment is in the best interest of the child", and
never against § 153.004(b). `false` with an agreed plan on file means only that
§ 153.134(a) is not the route, not that the appointment may not be made: there
§ 153.133 decides, and (c) requires the order on a plan that meets (a)(2)–(6)
and sets a geographic area (subject to § 153.004(b)). -/
def a_mayAppoint (planFiled planRepudiated bestInterest barredBy153004b : Bool) : Bool :=
  a_governs planFiled planRepudiated && bestInterest && !barredBy153004b

/-- A jury verdict for joint managing conservators. A choice where § 105.002(c)
says the court may not contravene it and § 153.004(b) says the court may not
appoint: the prohibition controls. -/
def appointJointOnVerdict (verdictForJoint barredBy153004b : Bool) : Bool :=
  verdictForJoint && !barredBy153004b

/-- What the decree says about trying alternative dispute resolution first.
`reachesEmergencies`: the clause applies even in an emergency. -/
inductive AdrClause where
  | none
  | recommends (reachesEmergencies : Bool)
  /-- Makes completing it a condition of filing; `agreed`: the parties agreed to
  that. A clause asking only for an attempt, with release if the other side will
  not join, is not this (Swaab v. Swaab, 282 S.W.3d 519, 531–32) and is not
  modelled. -/
  | requiresFirst (agreed reachesEmergencies : Bool)
  deriving DecidableEq, Repr

/-- (b)(5): "if feasible, recommend that the parties use an alternative dispute
resolution method before requesting enforcement or modification of the terms and
conditions of the joint conservatorship through litigation, except in an
emergency." A requirement imposed without agreement is not a recommendation
(*Dennis*, `CaseLaw`). A choice: a clause that reaches emergencies does not
conform (`CaseLaw.adrReachingEmergencies`). -/
def b5_clausePermitted (feasible : Bool) : AdrClause → Bool
  | .none => !feasible
  | .recommends emergencies => !emergencies
  | .requiresFirst agreed emergencies => agreed && !emergencies

/-- § 153.133(b): an agreed plan "may contain an alternative dispute resolution
procedure that the parties agree to use before requesting enforcement or
modification ... through litigation, except in an emergency." A choice: a
procedure that reaches emergencies is outside these words
(`CaseLaw.adrReachingEmergencies`). -/
def s133b_procedurePermitted (partiesAgreeToUseIt reachesEmergencies : Bool) : Bool :=
  partiesAgreeToUseIt && !reachesEmergencies

structure JointOrder where
  /-- (b)(1): designates who determines the primary residence. -/
  designatesResidenceConservator : Bool
  /-- (b)(1)(A): establishes a geographic area. -/
  setsArea : Bool := false
  /-- (b)(1)(B): says residence may be set "without regard to geographic
  location". -/
  anyLocation : Bool := false
  /-- (b)(2). -/
  specifiesCareSupportEducation : Bool
  /-- (b)(3). -/
  minimizesDisruption : Bool
  /-- (b)(4). -/
  allocatesRemainingRights : Bool
  /-- (b)(5). -/
  adr : AdrClause := .recommends false
  adrFeasible : Bool := true
  /-- The order adopts an agreed plan under § 153.133(c), which names only a
  geographic area. -/
  adoptsPlanUnder153133c : Bool := false
  deriving Repr

/-- (b)(1): designate the conservator "and" either (A) or (B). A choice: an order
adopting a plan under § 153.133(c), "Notwithstanding Subsection (a)(1)", need
not designate one; (c)(2) still asks that "the child's primary residence shall be
within a specified geographic area". -/
def b1_satisfied (o : JointOrder) : Bool :=
  (o.adoptsPlanUnder153133c && o.setsArea) ||
    (o.designatesResidenceConservator && (o.setsArea || o.anyLocation))

/-- (b): "In rendering an order appointing joint managing conservators, the court
shall" do (1)–(5). -/
def b_satisfied (o : JointOrder) : Bool :=
  b1_satisfied o && o.specifiesCareSupportEducation && o.minimizesDisruption &&
    o.allocatesRemainingRights && b5_clausePermitted o.adrFeasible o.adr

/-! ## 8. Citations -/

def cites : List (Code × String) :=
  [(.FA, "261.201"), (.FA, "261.203"), (.FA, "261.101"), (.FA, "157.008"), (.FA, "157.006"),
   (.FA, "157.263"), (.FA, "156.102"), (.FA, "156.101"), (.FA, "153.701"),
   (.FA, "105.002"), (.FA, "107.016"), (.FA, "107.0141"), (.FA, "161.004"), (.FA, "161.001"), (.FA, "153.134"),
   (.FA, "153.004"), (.FA, "153.133"), (.FA, "153.131"), (.FA, "153.0071"), (.GV, "311.014")]

#guard citesExist cites

/-! ## 9. Worked examples -/

#guard a_confidential false false .report && a_confidential false false .reporterIdentity
#guard !a_confidential true false .investigationFile && !a_confidential false true .report
#guard !a_mayDisclose true false false && a_mayDisclose true false true
#guard !notLikelyToEndanger { participantOrCaregiver := true }

/-- A complete (b) record. -/
def fullRecord : DisclosureRecord :=
  { motionFiled := true, agencyServed := true, otherInterestedPartiesServed := true,
    hearingHeld := true, inCameraReview := true, essential := true }

#guard b_mayOrder fullRecord
#guard !b_mayOrder { fullRecord with inCameraReview := false }
#guard !b_mayOrder { fullRecord with danger := { reporter := true } }
#guard b1_mayOrder true .educator true fullRecord && !b1_mayOrder true .other true fullRecord
#guard !b1_mayRelease true false
#guard c_mayOrder { allPartiesNoticed := true, essential := true, onRecordInOpenCourt := true }
#guard !c_mayOrder { allPartiesNoticed := true, essential := true }
#guard d_entitled false .adultFormerSubject && !d_entitled false .other
#guard !d_entitled true .adultFormerSubject
#guard d_mayEditIdentity false false false && !d_mayEditIdentity false false true
#guard !d_mayEditIdentity true false false
#guard e_noticeRequired false true && !e_noticeRequired true true && !e_noticeRequired false false
#guard e_noticeTimely (date 2026 3 1) (date 2026 3 2) false
#guard !e_noticeTimely (date 2026 3 2) (date 2026 3 2) false
#guard !f_opportunityTimely (date 2026 3 1) (date 2026 3 2) false false
#guard f1_mustProvide false true true && !f1_mustProvide false true false && !f1_mustProvide true true true
#guard g_departmentProvides false .department .parent true true
#guard !g_departmentProvides false .department .parent true false
#guard !k_agencyProvides false .otherInvestigatingAgency .parent true true
#guard k_agencyProvides false .otherInvestigatingAgency (.theChild 18) true false
#guard !k_agencyProvides false .otherInvestigatingAgency (.theChild 17) true false
#guard i_mustRelease false (date 2025 1 1) (some (date 2025 12 31)) (date 2025 6 1) false
#guard !i_mustRelease false (date 2025 1 1) (some (date 2025 12 31)) (date 2026 1 1) false
#guard !i_mustRelease true (date 2025 1 1) (some (date 2025 12 31)) (date 2025 6 1) false
#guard j_mustEdit false .reporter && !j_mustEdit false (.otherPerson false) && !j_mustEdit true .reporter
#guard l_mustRedact false .parent (.victimOrWitness 17 false false)
#guard !l_mustRedact false .parent (.victimOrWitness 18 false false)
#guard !l_mustRedact false .parent (.victimOrWitness 10 false true)
#guard !l_mustRedact true .parent .reporterIdentity
#guard m_mayAccess false .supervisesDirectlyInvolved && !m_mayAccess false (.otherInterest true false)
#guard m_mayAccess true .none
#guard !b_mayOrder { fullRecord with regulatedUnderChapter42 := true }
#guard !b1_mayOrder true .educator true { fullRecord with regulatedUnderChapter42 := true }
#guard !c_mayOrder
    { regulatedUnderChapter42 := true, allPartiesNoticed := true, essential := true,
      onRecordInOpenCourt := true }

/-- Ten days with the child, two of them ordered. -/
def summer : Relinquishment :=
  { voluntary := true, actualPossessionAndControl := true,
    days := (List.range 10).map (date 2026 6 1).plus,
    courtOrdered := [date 2026 6 6, date 2026 6 7], obligorSuppliedSupport := true }

#guard (b_excessDays summer).length = 8 && a_possessionDefense summer
#guard !a_possessionDefense { summer with courtOrdered := summer.days }
#guard !a_possessionDefense { summer with obligorSuppliedSupport := false }
#guard c_inability ⟨true, true, true, false, false⟩ && !c_inability ⟨true, true, false, false, false⟩
#guard defeats .contempt none (some ⟨true, true, true, false, false⟩) true true
#guard !defeats .moneyJudgment none (some ⟨true, true, true, false, false⟩) true true
#guard defeats .moneyJudgment (some summer) none true true
#guard !defeats .contempt (some summer) none true false
#guard d_timeSubject false true
#guard supportShown ⟨450_00, 0, .soleSupportUndisputed, true⟩ = 450_00
#guard e_limit 600_00 450_00 = 450_00
-- Unpaid month: offset. Paid month: reimbursement. Half paid: split.
#guard d_offset true ⟨450_00, 0, .proved 600_00, true⟩ = 450_00
#guard d_reimbursement true ⟨450_00, 450_00, .proved 600_00, true⟩ = 450_00
#guard d_offset true ⟨450_00, 225_00, .proved 450_00, true⟩ = 225_00
#guard d_reimbursement true ⟨450_00, 225_00, .proved 450_00, true⟩ = 225_00
#guard d_credit false ⟨450_00, 0, .proved 450_00, true⟩ = 0
#guard d_balance 450_00 [⟨450_00, 450_00, .proved 450_00, true⟩,
    ⟨450_00, 450_00, .proved 450_00, true⟩] = 0
-- A $100 claim against two years of paid months: wiped out, nothing back.
#guard d_balance 100_00 (List.replicate 24 ⟨450_00, 450_00, .proved 450_00, true⟩) = 0
#guard d_balance 0 [⟨450_00, 450_00, .proved 450_00, true⟩] = 0
#guard d_balance 900_00 [⟨450_00, 450_00, .proved 450_00, true⟩] = 450_00

-- The anniversary counts; the next day does not.
#guard a_affidavitRequired noHolidays { rendered := date 2025 3 10 } true (date 2026 3 10)
#guard !a_affidavitRequired noHolidays { rendered := date 2025 3 10 } true (date 2026 3 11)
-- An earlier settlement agreement starts the year.
#guard !a_affidavitRequired noHolidays
    { rendered := date 2025 3 10, settlementSigned := some (date 2025 2 3) } true (date 2026 2 4)
-- 4 January 2026 is a Sunday.
#guard a_lastDayWithinYear noHolidays { rendered := date 2025 1 4 } = date 2026 1 5
#guard b_available (date 2026 7 1) (.relinquished (date 2026 1 1) false true)
#guard !b_available (date 2026 6 30) (.relinquished (date 2026 1 1) false true)
#guard !b_available (date 2026 7 1) (.relinquished (date 2026 1 1) true true)
#guard c_gate noHolidays { rendered := date 2025 3 10 } true (date 2025 9 1) none = .denyNoHearing
#guard c_gate noHolidays { rendered := date 2025 3 10 } true (date 2025 9 1)
    (some [⟨.endangerment, true⟩]) = .setHearing
#guard c_gate noHolidays { rendered := date 2025 3 10 } false (date 2025 9 1) none
    = .noAffidavitNeeded

#guard ab_mayDemandJury false false && !ab_mayDemandJury true false && !ab_mayDemandJury false true
#guard c_effect .whichJointDesignatesResidence = .binding
#guard c_effect .otherRightOrDuty = .maySubmitNoQuestion
#guard c_effect (.restrictedArea false) = .notAddressed

#guard leadIn true false true && !leadIn false true true
#guard one_orderSuffices true true [.attorneyAdLitem, .guardianAdLitem] [.attorneyAdLitem]
#guard !one_orderSuffices true true [.dualRole] []
#guard !one_childAppointmentLasts true false
#guard two_appointmentEnds true {} = .goesOn && two_appointmentEnds false {} = .notSpoken
#guard two_appointmentEnds true
    { suitDismissed := some (date 2026 5 1), terminationAppealsEnded := some (date 2026 4 1) }
    = .endsOn (date 2026 4 1)
#guard two_appointmentEnds true { relievedOrReplaced := some (date 2026 5 1) } = .goesOn
#guard two_appointmentEnds true
    { relievedOrReplaced := some (date 2026 5 1), goodCauseOnRecord := some (date 2026 5 1) }
    = .endsOn (date 2026 5 1)
#guard s107_0141e_mustDischarge false true && !s107_0141e_mustDischarge true true
#guard s107_0141f_mustDischarge true true && !s107_0141f_mustDischarge true false
#guard s107_0141_temporaryEnds { indigencyDetermined := some (date 2026 3 1) } = some (date 2026 3 1)
#guard s107_0141_temporaryEnds { notLocatedSummaryReceived := some (date 2026 3 5) }
    = some (date 2026 3 5)
#guard s107_0141_temporaryEnds
    { indigencyDetermined := some (date 2026 3 1), continuedUnder107013 := true } = none
#guard parentAppointmentEnds true (some { indigencyDetermined := some (date 2026 3 1) }) {}
    = .endsOn (date 2026 3 1)
#guard parentAppointmentEnds true
    (some { indigencyDetermined := some (date 2026 3 1), continuedUnder107013 := true }) {}
    = .goesOn
#guard parentAppointmentEnds true (some { indigencyDetermined := some (date 2026 3 1) })
    { suitDismissed := some (date 2026 2 1) } = .endsOn (date 2026 2 1)
#guard parentAppointmentEnds true none {} = .goesOn

/-- A petition that meets all four. -/
def renewed : RenewedPetition :=
  { denialRendered := date 2025 2 1, filed := date 2026 2 1, changedSinceDenial := [.parent],
    actDays := [date 2024 6 1], bestInterest := true }

#guard a_mayTerminate renewed
#guard !a_mayTerminate { renewed with filed := date 2025 2 1 }
#guard !a_mayTerminate { renewed with actDays := [date 2025 2 1] }
#guard !a_mayTerminate { renewed with changedSinceDenial := [] }
#guard b_mayConsider true true true && !b_mayConsider true true false

#guard (a_factors 11).length = 6 && (a_factors 12).length = 7
#guard a_mayAppoint false false true false && !a_mayAppoint true false true false
#guard a_mayAppoint true true true false && !a_mayAppoint false false true true
#guard appointJointOnVerdict true false && !appointJointOnVerdict true true
#guard b5_clausePermitted true (.recommends false) && !b5_clausePermitted true .none
#guard !b5_clausePermitted true (.requiresFirst false false) &&
    b5_clausePermitted true (.requiresFirst true false)
#guard !b5_clausePermitted true (.requiresFirst true true) && !b5_clausePermitted true (.recommends true)
#guard s133b_procedurePermitted true false && !s133b_procedurePermitted true true
/-- A joint order with everything but a choice under (b)(1)(A) or (B). -/
def jointOrder : JointOrder :=
  { designatesResidenceConservator := true, specifiesCareSupportEducation := true,
    minimizesDisruption := true, allocatesRemainingRights := true }

#guard b_satisfied { jointOrder with setsArea := true }
#guard b_satisfied { jointOrder with anyLocation := true }
#guard !b_satisfied jointOrder
-- An adopted plan under § 153.133(c) needs its area.
#guard b1_satisfied
    { jointOrder with designatesResidenceConservator := false, setsArea := true,
                      adoptsPlanUnder153133c := true }
#guard !b1_satisfied
    { jointOrder with designatesResidenceConservator := false, anyLocation := true,
                      adoptsPlanUnder153133c := true }

/-! ## 10. What the text guarantees -/

/-! ### § 261.201 -/

/-- **No motion, no order under (b)**, whatever the findings. -/
theorem b_needs_motion (r : DisclosureRecord) (h : r.motionFiled = false) :
    b_mayOrder r = false := by simp [b_mayOrder, h]

/-- **A Chapter 42 investigation is outside the section**, (h): no order, no
entitlement, no duty to provide, release or redact. -/
theorem chapter42_gives_nothing (r : DisclosureRecord) (s : OwnMotionRecord)
    (hr : r.regulatedUnderChapter42 = true) (hs : s.regulatedUnderChapter42 = true)
    (h : HistoryRequester) (who : Requester) (item : RecordItem) (x : Info) (rel : Bool)
    (agency : Agency) (committed reported : Day) (discharged : Option Day) (a b : Bool) :
    b_mayOrder r = false ∧ c_mayOrder s = false ∧ a_confidential true rel x = false ∧
      d_entitled true h = false ∧ l_mustRedact true who item = false ∧
      f1_mustProvide true a b = false ∧ g_departmentProvides true agency who a b = false ∧
      k_agencyProvides true agency who a b = false ∧
      i_mustRelease true committed discharged reported a = false := by
  simp [b_mayOrder, c_mayOrder, a_confidential, d_entitled, l_mustRedact, f1_mustProvide,
    g_departmentProvides, k_agencyProvides, i_mustRelease, h_sectionApplies, hr, hs]

/-- **Essential is not enough**: a likely danger to any one of the three defeats
both routes. -/
theorem danger_defeats_both (r : DisclosureRecord) (s : OwnMotionRecord)
    (h : notLikelyToEndanger r.danger = false) (k : notLikelyToEndanger s.danger = false) :
    b_mayOrder r = false ∧ c_mayOrder s = false := by
  simp [b_mayOrder, b2b3, c_mayOrder, h, k]

/-- **The court's own motion needs no in camera review**: (c) orders what (b)
could not on a record with no review and no motion. -/
theorem own_motion_needs_no_review :
    b_mayOrder { fullRecord with inCameraReview := false, motionFiled := false } = false ∧
      c_mayOrder { allPartiesNoticed := true, essential := true, reducedToWriting := true }
        = true := by decide

/-- **An accused parent is refused under (k) but not under (g)**: (g) has no
withholding sentence, only the editing for safety. -/
theorem accused_parent_depends_on_agency :
    g_departmentProvides false .department .parent true true = true ∧
      k_agencyProvides false .otherInvestigatingAgency .parent true true = false := by decide

/-- **Neither (g) nor (k) answers a request to the juvenile justice
department.** -/
theorem juvenile_justice_has_neither (who : Requester) (req x : Bool) :
    g_departmentProvides x .juvenileJustice who req true = false ∧
      k_agencyProvides x .juvenileJustice who req false = false := by
  cases x <;> simp [g_departmentProvides, k_agencyProvides, h_sectionApplies]

/-- **The reporter is redacted for every requester**, where the section
applies. -/
theorem reporter_always_redacted (who : Requester) :
    l_mustRedact false who .reporterIdentity = true := rfl

/-- **The sibling exception is for parents and representatives**: an adult asking
about himself gets a minor sibling redacted. -/
theorem adult_child_gets_no_sibling_exception :
    l_mustRedact false (.theChild 20) (.victimOrWitness 15 false true) = true := by decide

/-! ### § 157.008 -/

/-- **Days within the ordered periods are no defense**, whatever support was
given. -/
theorem no_excess_no_defense (r : Relinquishment) (h : b_excessDays r = []) :
    a_possessionDefense r = false := by simp [a_possessionDefense, h]

/-- **Inability to pay never defeats a money judgment.** -/
theorem inability_not_against_judgment (i : Option Inability) (a b : Bool) :
    defeats .moneyJudgment none i a b = false := by simp [defeats, c_reaches]

/-- **Offset and reimbursement together never pass the ordered payment.** -/
theorem credit_within_order (p : Bool) (m : Month) :
    d_offset p m + d_reimbursement p m ≤ m.ordered := by
  have h : d_credit p m ≤ m.ordered := by
    unfold d_credit e_limit
    split
    · exact Nat.min_le_right _ _
    · exact Nat.zero_le _
  unfold d_reimbursement d_offset
  revert h
  generalize d_credit p m = c
  intro h
  refine Nat.le_trans (Nat.add_le_add_left (Nat.min_le_left _ _) _) ?_
  rw [Nat.add_sub_cancel' (Nat.min_le_left _ _)]
  exact h

/-- **A month paid in full gives no offset**, only reimbursement. -/
theorem paid_month_no_offset (p : Bool) (m : Month) (h : m.ordered ≤ m.paid) :
    d_offset p m = 0 := by
  unfold d_offset
  rw [Nat.sub_eq_zero_of_le h]
  exact Nat.min_zero _

/-- **An unpaid month gives no reimbursement**, only an offset. -/
theorem unpaid_month_no_reimbursement (p : Bool) (m : Month) (h : m.paid = 0) :
    d_reimbursement p m = 0 := by simp [d_reimbursement, h]

/-- **No claim, no credit.** -/
theorem no_claim_no_credit (m : Month) :
    d_offset false m = 0 ∧ d_reimbursement false m = 0 := by
  simp [d_offset, d_reimbursement, d_credit]

/-- **(d) only reduces the claim**: nothing is added to it, and a claim of
nothing leaves nothing either way. -/
theorem balance_within_claim (claim : Cents) (months : List Month) :
    d_balance claim months ≤ claim ∧ d_balance 0 months = 0 :=
  ⟨Nat.sub_le _ _, Nat.zero_sub _⟩

/-! ### § 156.102 -/

/-- **Without an affidavit a suit within the year gets no hearing.** -/
theorem no_affidavit_no_hearing (hol : Holidays) (o : PriorOrder) (filed : Day)
    (h : filed ≤ a_lastDayWithinYear hol o) : c_gate hol o true filed none = .denyNoHearing := by
  simp [c_gate, a_affidavitRequired, h]

/-- **A suit that does not seek to move the right is never gated.** -/
theorem other_relief_not_gated (hol : Holidays) (o : PriorOrder) (filed : Day)
    (a : Option (List Pleaded)) : c_gate hol o false filed a = .noAffidavitNeeded := by
  simp [c_gate, a_affidavitRequired]

/-- **An allegation under (b)(3) is also a ground under § 156.101(a)(3)**, given
best interest. -/
theorem b3_is_a_modification_ground (since filed : Day) (military best : Bool)
    (h : b_available filed (.relinquished since military best) = true) :
    FA.ConservatorshipAndStanding.mayModify
      { bestInterest := true, relinquishedSince := some since, militaryDuty := military } filed
        = true := by
  simp only [b_available, Bool.and_eq_true] at h
  have h2 : FA.ConservatorshipAndStanding.relinquishment
      { bestInterest := true, relinquishedSince := some since, militaryDuty := military } filed
      = true := h.2
  simp [FA.ConservatorshipAndStanding.mayModify, h2]

/-- **Passing the gate under (b)(2) is not a ground to modify**: consent and best
interest open a hearing, and § 156.101(a) still asks for one of its three. -/
theorem consent_opens_hearing_but_is_no_ground :
    c_gate noHolidays { rendered := date 2025 3 10 } true (date 2025 9 1)
        (some [⟨.holderSeeksOrConsents true, true⟩]) = .setHearing ∧
      FA.ConservatorshipAndStanding.mayModify { bestInterest := true } (date 2025 9 1) = false := by
  decide

/-! ### § 105.002 -/

/-- **The three determinations (c)(2)(C) excepts are binding**, not barred. -/
theorem residence_issues_binding :
    c_effect .whichJointDesignatesResidence = .binding ∧
      c_effect .whetherToRestrictArea = .binding ∧ c_effect (.restrictedArea true) = .binding := by
  decide

/-- **Two answers for one case**: the verdict on joint conservators binds the
court (§ 105.002(c)(1)(B)), and § 153.004(b) forbids the appointment. -/
theorem verdict_and_prohibition_collide :
    c_effect .jointManagingConservators = .binding ∧
      a_mayAppoint false false true true = false := by decide

/-! ### § 107.016 -/

/-- **A final order that does not terminate ends nothing by itself**: without a
dismissal, a terminating order's appeals, or good cause, the parent's attorney
goes on. -/
theorem no_event_no_end (a : ParentAttorney) (h1 : a.suitDismissed = none)
    (h2 : a.terminationAppealsEnded = none) (h3 : a.goodCauseOnRecord = none) :
    two_appointmentEnds true a = .goesOn := by
  have h : two_c a = none := by
    unfold two_c; rw [h3]; cases a.relievedOrReplaced <;> rfl
  simp [two_appointmentEnds, two_events, earliestOf, h1, h2, h]

/-- **Outside the lead-in, (2) says nothing**, whatever has happened. -/
theorem outside_lead_in_not_spoken (a : ParentAttorney) :
    two_appointmentEnds false a = .notSpoken := rfl

/-- **Two answers for a temporary attorney**: the parent is found not indigent and
the attorney is discharged under § 107.0141(f), with no finding of good cause.
§ 107.016(2) read alone has the attorney go on; § 107.0141 ends it. -/
theorem temporary_discharge_two_answers :
    two_appointmentEnds true { relievedOrReplaced := some (date 2026 3 1) } = .goesOn ∧
    s107_0141f_mustDischarge true true = true ∧
    parentAppointmentEnds true (some { indigencyDetermined := some (date 2026 3 1) })
      { relievedOrReplaced := some (date 2026 3 1) } = .endsOn (date 2026 3 1) := by decide

/-- **A DFPS order cannot drop every representative of the child.** -/
theorem some_child_rep_continues (appointed : List ChildRep) :
    one_orderSuffices true true appointed [] = false := by
  simp [one_orderSuffices]

/-! ### § 161.004 -/

/-- **Only acts before the denial count**: with none, this section gives nothing,
whatever has changed. -/
theorem later_acts_do_not_count (p : RenewedPetition)
    (h : ∀ d ∈ p.actDays, p.denialRendered ≤ d) : a_mayTerminate p = false := by
  have : p.actDays.any (fun d => decide (d < p.denialRendered)) = false := by
    rw [List.any_eq_false]
    intro d hd
    have := h d hd
    simp only [LawCore.Day.le_def, LawCore.Day.lt_def, decide_eq_true_eq] at *
    omega
  simp [a_mayTerminate, this]

/-! ### § 153.134 -/

/-- **The catch-all factor is there at every age.** -/
theorem other_factor_always (age : Nat) : Factor.otherRelevant ∈ a_factors age := by
  simp [a_factors]

/-- **No best-interest finding, no joint appointment** under (a), with or without
a plan or a history of abuse. -/
theorem no_best_interest_no_joint (filed rep barred : Bool) :
    a_mayAppoint filed rep false barred = false := by simp [a_mayAppoint]

/-- **Two answers**: an order adopting a plan under § 153.133(c) designates no one,
which § 153.134(b)(1) read alone would not allow. -/
theorem plan_133c_and_134b1_differ (o : JointOrder) (h : o.adoptsPlanUnder153133c = true)
    (a : o.setsArea = true) (k : o.designatesResidenceConservator = false) :
    b1_satisfied o = true ∧ b1_satisfied { o with adoptsPlanUnder153133c := false } = false := by
  simp [b1_satisfied, h, a, k]

/-! ## 11. Case law -/

namespace CaseLaw

/-- `d_offset`, `d_reimbursement`. -/
def offsetOrReimbursement : OpenQuestion where
  sections := [(.FA, "157.008")]
  question := "May an obligor have both an offset and reimbursement under § 157.008(d) for the \
    same periodic payment?"
  assumed := "No: an unpaid payment is offset and a paid one reimbursed, never both for the \
    full amount."

def offsetOrReimbursement_ruling : Ruling offsetOrReimbursement where
  citation := "In re A.M., 192 S.W.3d 570, 574 (Tex. 2006)"
  opinion := 1355065
  court := .highest
  words := "In either event, section 157.008's reimbursement remedies of offset or counterclaim \
    are alternative, not cumulative. During any particular month, the obligor may be entitled to \
    one or the other, but not both as the court of appeals suggests."
  holding := "No. If support was paid for the month the obligor seeks reimbursement, if not, an \
    offset. The court did not speak to a month paid in part."
  changed := false
  currency := "§§ 157.006 and 157.008 have not been amended since Acts 1995, 74th Leg., ch. 20, \
    eff. April 20, 1995."

/-- `d_credit`: a claim must be pending. -/
def reimbursementIsDefensive : OpenQuestion where
  sections := [(.FA, "157.008")]
  question := "Does § 157.008(d) give the obligor a claim of his own against the obligee, \
    apart from her claim for support?"
  assumed := "No: it is only a counterclaim or offset against the obligee's claim."

def reimbursementIsDefensive_ruling : Ruling reimbursementIsDefensive where
  citation := "In re A.M., 192 S.W.3d 570, 574 (Tex. 2006)"
  opinion := 1355065
  court := .highest
  words := "Moreover, the statute is purely defensive. It does not grant the obligor an \
    independent right to seek reimbursement for support paid during periods of excess \
    possession, but rather provides for reimbursement \"against the claim of the obligee.\""
  holding := "No. The statute operates only as a defense to a motion to enforce an existing \
    order."
  changed := false
  currency := "§ 157.008 has not been amended since Acts 1995, 74th Leg., ch. 20, eff. April 20, \
    1995."

/-- `supportShown`. -/
def proofOfActualSupport : OpenQuestion where
  sections := [(.FA, "157.008")]
  question := "Must the obligor itemize expenses to show the 'actual support' of § 157.008, or \
    may the ordered amount measure it?"
  assumed := "Where it is undisputed that the obligor alone supported the child in the excess \
    possession, the court may take the ordered monthly amount."

def proofOfActualSupport_ruling : Ruling proofOfActualSupport where
  citation := "In re A.M., 192 S.W.3d 570, 575-76 (Tex. 2006)"
  opinion := 1355065
  court := .highest
  words := "the court of appeals could reasonably presume, as it did, that during the period of \
    excess possession Mullen was entitled to equate his monthly child support obligation to the \
    actual support he provided each child."
  holding := "On an undisputed record of sole support, the ordered monthly amount may be taken \
    as the actual support, with no itemized accounting. The court did not set a rule for a \
    disputed record."
  changed := false
  currency := "§ 157.008 has not been amended since Acts 1995, 74th Leg., ch. 20, eff. April 20, \
    1995."

/-- `b5_clausePermitted`. -/
def adrCannotBeRequired : OpenQuestion where
  sections := [(.FA, "153.134"), (.FA, "153.0071")]
  question := "May a court, without the parties' agreement, make alternative dispute resolution \
    itself (not merely an attempt at it) a condition of filing to modify, where \
    § 153.134(b)(5) says to recommend it?"
  assumed := "No: the court may only recommend it."

def adrCannotBeRequired_ruling : Ruling adrCannotBeRequired where
  citation := "Dennis v. Smith, 962 S.W.2d 67, 74 (Tex. App.—Houston [1st Dist.] 1997, pet. \
    denied)"
  opinion := 1774389
  court := .appeals
  words := "The judge's order here is not a \"recommendation.\" We hold the court erred by \
    ordering mediation as a prerequisite to filing a motion to modify."
  holding := "No, where mediation itself is the prerequisite: a decree requiring three mediation \
    sessions before any motion to modify was reformed to strike the paragraph. Swaab v. Swaab, \
    282 S.W.3d 519, 531–32 (Tex. App.—Houston [14th Dist.] 2008, pet. dism'd w.o.j.), upheld a \
    clause requiring only an attempt to mediate, which released the movant if the other party \
    would not agree on a mediator or attend; this answer does not reach such a clause."
  changed := false
  currency := "§ 153.134 was amended in 1999, 2003 and 2005; subsection (b)(5) still says 'if \
    feasible, recommend'. § 153.0071 has been amended, and still refers a 'suit', not a future \
    dispute, to mediation."

/-- `a_lastDayWithinYear`. -/
def yearEndingOnWeekend : OpenQuestion where
  sections := [(.FA, "156.102"), (.GV, "311.014")]
  question := "When the year of § 156.102(a) ends on a Saturday, Sunday or legal holiday, does \
    a suit filed the next business day still need the affidavit?"
  assumed := "Yes: § 311.014(b) extends the period."

theorem yearEndingOnWeekend_settled : Settled yearEndingOnWeekend := sorry

/-- `c_gate`: the affidavit is whatever is on file when the court decides.
*In re A.D.* (Tex. App.—Houston [14th Dist.] May 6, 2014), CourtListener opinion
2984098, footnote 3, treats a later affidavit as amending the petition. Its text
is not among the checked candidates, so the stub stays. -/
def lateAffidavit : OpenQuestion where
  sections := [(.FA, "156.102")]
  question := "Is an affidavit filed after the petition 'attached' within § 156.102(a)?"
  assumed := "Yes, if on file when the court decides whether to set a hearing."

theorem lateAffidavit_settled : Settled lateAffidavit := sorry

/-- `b_excessDays`. -/
def measureOfExcess : OpenQuestion where
  sections := [(.FA, "157.008")]
  question := "Is possession 'in excess of any court-ordered periods' measured day by day, or \
    must the relinquishment as a whole outlast the total ordered time?"
  assumed := "Day by day."

theorem measureOfExcess_settled : Settled measureOfExcess := sorry

/-- `d_offset`, `d_reimbursement`. -/
def paymentPaidInPart : OpenQuestion where
  sections := [(.FA, "157.008")]
  question := "For a periodic payment paid in part, is the obligor's credit offset, reimbursed \
    or split?"
  assumed := "Split: offset of the unpaid part first, reimbursement of the rest."

theorem paymentPaidInPart_settled : Settled paymentPaidInPart := sorry

/-- `e_limit`. -/
def measureOfLimit : OpenQuestion where
  sections := [(.FA, "157.008")]
  question := "Is the limit of § 157.008(e) the ordered amount for the months the support was \
    supplied, and does it reach an offset as well as an action?"
  assumed := "Yes to both: payment by payment."

theorem measureOfLimit_settled : Settled measureOfLimit := sorry

/-- `d_balance`. -/
def recoveryBeyondClaim : OpenQuestion where
  sections := [(.FA, "157.008")]
  question := "May reimbursement on the counterclaim exceed the obligee's claim, leaving the \
    obligee to pay the difference? (In re A.M. calls the statute purely defensive and rejects \
    'an affirmative right to collect child support from the obligee', but also speaks of \
    affirmative reimbursement for support that was paid, and § 157.008(e) speaks of an action \
    against the obligee.)"
  assumed := "No: the credit is against the claim and goes no further."

theorem recoveryBeyondClaim_settled : Settled recoveryBeyondClaim := sorry

/-- `d_timeSubject`. -/
def offsetInInabilityTime : OpenQuestion where
  sections := [(.FA, "157.008")]
  question := "Does 'a time subject to an affirmative defense under this section' in (d) \
    include a time covered only by the inability defense of (c)?"
  assumed := "Yes, as the words read."

theorem offsetInInabilityTime_settled : Settled offsetInInabilityTime := sorry

/-- `ab_mayDemandJury`. -/
def jointClaimsInBarredSuit : OpenQuestion where
  sections := [(.FA, "105.002")]
  question := "In a suit seeking adoption or adjudicating parentage, may a party have a jury on \
    termination or conservatorship issues joined in it?"
  assumed := "No: the bar reaches the whole suit."

theorem jointClaimsInBarredSuit_settled : Settled jointClaimsInBarredSuit := sorry

/-- `appointJointOnVerdict`. -/
def verdictAgainstProhibition : OpenQuestion where
  sections := [(.FA, "105.002"), (.FA, "153.004")]
  question := "May a court refuse to follow a verdict for joint managing conservators where \
    § 153.004(b) forbids the appointment?"
  assumed := "Yes: the prohibition controls."

theorem verdictAgainstProhibition_settled : Settled verdictAgainstProhibition := sorry

/-- `a_governs`. -/
def repudiatedPlan : OpenQuestion where
  sections := [(.FA, "153.134"), (.FA, "153.133")]
  question := "When an agreed parenting plan is filed and then repudiated, may the court still \
    appoint joint managing conservators under § 153.134(a)?"
  assumed := "Yes: a repudiated plan is not a filed agreed plan."

theorem repudiatedPlan_settled : Settled repudiatedPlan := sorry

/-- `b1_satisfied`. -/
def areaOnlyPlan : OpenQuestion where
  sections := [(.FA, "153.134"), (.FA, "153.133")]
  question := "Must an order adopting a plan under § 153.133(c) still designate a conservator \
    as § 153.134(b)(1) says?"
  assumed := "No: § 153.133(c) controls."

theorem areaOnlyPlan_settled : Settled areaOnlyPlan := sorry

/-- `b_available`. -/
def sixMonthsCountedToFiling : OpenQuestion where
  sections := [(.FA, "156.102")]
  question := "To what day are the 'at least six months' of relinquishment in § 156.102(b)(3) \
    counted: filing, the affidavit or the hearing?"
  assumed := "To the day of filing."

theorem sixMonthsCountedToFiling_settled : Settled sixMonthsCountedToFiling := sorry

/-- `two_c`. -/
def sameDayGoodCause : OpenQuestion where
  sections := [(.FA, "107.016")]
  question := "Is an attorney relieved 'after' a finding of good cause when the finding is \
    rendered the same day?"
  assumed := "Yes."

def sameDayGoodCause_statute : StatuteAnswer sameDayGoodCause where
  citation := "Tex. Fam. Code § 107.016(2)(C)"
  code := .FA
  sect := "107.016"
  words := "the date the attorney is relieved of the attorney's duties or replaced by another attorney \
    after a finding of good cause is rendered by the court on the record."
  holding := "Yes, if the finding comes first. The words require that the attorney be relieved or \
    replaced after a finding of good cause is rendered on the record, not on a later day."
  changed := false

/-- `parentAppointmentEnds`, `temporary_discharge_two_answers`. -/
def temporaryAppointmentEnds : OpenQuestion where
  sections := [(.FA, "107.016"), (.FA, "107.0141")]
  question := "Does a temporary appointment for a parent end as § 107.0141 says, with no finding \
    of good cause, although § 107.016(2) continues an attorney ad litem for a parent appointed \
    under the subchapter until dismissal, the end of appeals or relief for good cause?"
  assumed := "Yes: the section on temporary appointments controls."

theorem temporaryAppointmentEnds_settled : Settled temporaryAppointmentEnds := sorry

/-- `b5_clausePermitted`. -/
def adrReachingEmergencies : OpenQuestion where
  sections := [(.FA, "153.134"), (.FA, "153.133")]
  question := "May a decree's alternative dispute resolution clause, agreed or recommended, \
    apply even in an emergency?"
  assumed := "No: both sections except emergencies."

theorem adrReachingEmergencies_settled : Settled adrReachingEmergencies := sorry

/-- `two_appointmentEnds`. -/
def afterNonTerminationOrder : OpenQuestion where
  sections := [(.FA, "107.016")]
  question := "After a final order that does not terminate parental rights, does the parent's \
    attorney ad litem go on serving until dismissal or relief for good cause?"
  assumed := "Yes: none of (2)(A)-(C) has occurred."

def afterNonTerminationOrder_statute : StatuteAnswer afterNonTerminationOrder where
  citation := "Tex. Fam. Code § 107.016(2)"
  code := .FA
  sect := "107.016"
  words := "continues to serve in that capacity until the earliest of: (A) the date the suit affecting \
    the parent-child relationship is dismissed; (B) the date all appeals in relation to any \
    final order terminating parental rights are exhausted or waived; or (C)"
  holding := "Yes. § 107.016(2) continues the appointment until the earliest of three events, and a \
    final order that does not terminate parental rights is by itself none of them: it is not a \
    dismissal of the suit, not the end of appeals from a termination order, and not a relief \
    or replacement on a finding of good cause. Provisions that separately require discharge of \
    a particular appointee (§§ 107.0132(d), 107.014(e), 107.0141(e)-(f)) still apply."
  changed := false

/-- `i_mustRelease`. -/
def periodOfCommitment : OpenQuestion where
  sections := [(.FA, "261.201")]
  question := "In § 261.201(i)(1), does 'during the period that the child is committed' date \
    the report or the release?"
  assumed := "The report; the release may come later."

theorem periodOfCommitment_settled : Settled periodOfCommitment := sorry

/-- `l_mustRedact`. -/
def ageForRedaction : OpenQuestion where
  sections := [(.FA, "261.201")]
  question := "Is a victim or witness 'under 18 years of age' in § 261.201(l)(1) measured at \
    the redaction or at the events reported?"
  assumed := "At the redaction."

theorem ageForRedaction_settled : Settled ageForRedaction := sorry

/-- `d_mayEditIdentity`. -/
def knownToAdoptiveParentsForAdult : OpenQuestion where
  sections := [(.FA, "261.201")]
  question := "When the requester is the adult former subject, does knowledge of the adoptive \
    parents end the department's power to edit out an identity?"
  assumed := "Yes, as the words read."

theorem knownToAdoptiveParentsForAdult_settled : Settled knownToAdoptiveParentsForAdult := sorry

end CaseLaw

end TxLaw.Rules.FA.EnforcementOffsetsAndAbuseReports
