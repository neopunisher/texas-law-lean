import TxLaw.Rules.Core

/-!
# Government Code §§ 51.3071, 51.903, 74.094, 2001.035, 2001.051

Transfer of cases by district clerks, the motion against a fraudulent lien,
who may hear a case in a county's district and statutory county courts,
substantial compliance in rulemaking, and the opportunity for a hearing in a
contested case. From the official text as downloaded.

**Modelled.** § 51.3071(a)–(g). § 51.903(a)–(g), with the ground the motion
alleges, § 51.901(c)(2), and both blocks of the suggested form order; the
counter-presumption of § 51.901(c-1). § 74.094(a)–(f). § 2001.035(a)–(d), with
the text of (a) and (b) for a rule proposed before September 1, 2025, which
S.B. 14 (89th Leg., R.S.) keeps in force for those rules. § 2001.051(1)–(2),
with the definitions of "contested case", "party" and "state agency" in
§ 2001.003(1), (4), (7).

**Dated.** § 51.901(c)(2) and (c-1): S.B. 647 (89th Leg., R.S.), effective
September 1, 2025, reworded (c)(2), added "grantor" to (c)(2)(B) and added
(c-1), and keeps the former law for a document filed, recorded or offered
before that day. § 51.903(d): H.B. 16 (89th Leg., 2nd C.S.) § 7.09, effective
December 4, 2025, inserted "under Section 12.005, Civil Practice and Remedies
Code", so the earlier text barred every filing fee for filing a motion.

**Not modelled.** The wording of the motion, affidavit and form order beyond
the items they must or may contain. §§ 51.901(a)–(b), (c)(1), (c)(3)–(4),
(d)–(g), 51.902 (judgment liens), 51.9035 (fraudulent conveyances) and
51.904–51.905. Earlier texts of § 51.3071 (amended
2021 and 2023). The other duties of assigned judges and local administrative
judges (ch. 74, subchs. C and D). § 2001.040 (a court may remand a rule and
leave it in effect meanwhile), what each of §§ 2001.022–2001.034 requires,
which date is the date a rule adopted without a proposal was "proposed", and
texts of § 2001.035 older than September 1, 1999. The contents of the notice
(§ 2001.052), licenses (§ 2001.054) and informal disposition (§ 2001.056).

Reasonableness, substantial compliance, prejudice, reason to believe and the
like stay findings. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.ContestedCasesClerksAndCourtAdministration

/-- The kinds of court these sections speak of. § 21.009(2): a "statutory
county court" "does not include statutory probate courts". -/
inductive CourtKind where
  | district | constitutionalCounty | statutoryCounty | statutoryProbate | justice | other
  deriving DecidableEq, Repr

/-! ## § 51.3071: transfer of cases -/

structure Transfer where
  /-- The court transferring the case. -/
  source : CourtKind
  /-- The court it is transferred to: a different court. -/
  dest : CourtKind
  /-- The two courts are in the same county. (g) -/
  sameCounty : Bool := true
  deriving DecidableEq, Repr

/-- (a), with (g): "If a case is transferred from a district court to a
constitutional or statutory county court or another district court". (g): "This
section applies regardless of whether the transferee court and the
transferring court are in the same or different counties." -/
def s3071Applies (t : Transfer) : Bool :=
  t.source == .district &&
    (t.dest == .constitutionalCounty || t.dest == .statutoryCounty || t.dest == .district)

#guard s3071Applies { source := .district, dest := .statutoryCounty }
#guard s3071Applies { source := .district, dest := .district, sameCounty := false }
#guard !s3071Applies { source := .district, dest := .statutoryProbate }
#guard !s3071Applies { source := .statutoryCounty, dest := .district }

/-- **The county does not matter.** (g) -/
theorem county_irrelevant (t : Transfer) (b : Bool) :
    s3071Applies { t with sameCounty := b } = s3071Applies t := rfl

/-- The six things of (a)(1)–(6). -/
inductive Item where
  /-- (1) "a transfer certificate and index of transferred documents" -/
  | certificateAndIndex
  /-- (2) "a copy of the original papers filed in the transferring court" -/
  | originalPapers
  /-- (3) "a copy of the order of transfer signed by the transferring court" -/
  | orderOfTransfer
  /-- (4) "a copy of each final order" -/
  | finalOrder
  /-- (5) "a copy of the transfer certificate and index of transferred documents
  from each previous transfer" -/
  | previousCertificate
  /-- (6) "a bill of any costs that have accrued in the transferring court" -/
  | billOfCosts
  deriving DecidableEq, Repr

/-- How something may be sent. -/
inductive Method where
  /-- "the electronic filing system established under Section 72.031" -/
  | electronicFilingSystem
  | mail | email | handDelivery
  deriving DecidableEq, Repr

/-- What the case holds and what the transferring clerk sent. -/
structure Sending where
  method : Method
  /-- (b): the Office of Court Administration's standardized form, § 72.037. -/
  standardForm : Bool
  certificateAndIndex : Bool
  originalPapers : Bool
  signedOrderOfTransfer : Bool
  /-- Final orders in the case, and copies of them sent. -/
  finalOrders : Nat := 0
  finalOrdersSent : Nat := 0
  /-- Previous transfers, and copies of their certificates sent. -/
  previousTransfers : Nat := 0
  previousCertificatesSent : Nat := 0
  /-- Costs accrued in the transferring court, and whether a bill went. -/
  costsAccrued : Cents := 0
  billSent : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1)–(6): everything listed. "Each" final order and previous transfer,
and a bill of "any" costs that have accrued, so none is due where there is
none. -/
def s3071aContents (s : Sending) : Bool :=
  s.certificateAndIndex && s.originalPapers && s.signedOrderOfTransfer &&
    decide (s.finalOrders ≤ s.finalOrdersSent) &&
    decide (s.previousTransfers ≤ s.previousCertificatesSent) &&
    (s.costsAccrued == 0 || s.billSent)

/-- (e): "Sections 80.001 and 80.002 do not apply to the transfer of documents
under this section." Those sections let a clerk send by mail or electronic
mail; (a) names the electronic filing system, so that is the method left. -/
def s3071eMethod (m : Method) : Bool := m == .electronicFilingSystem

#guard s3071eMethod .electronicFilingSystem && !s3071eMethod .mail && !s3071eMethod .email

/-- (b): "shall use the standardized transfer certificate and index of
transferred documents form created by the Office of Court Administration". -/
def s3071bForm (s : Sending) : Bool := s.standardForm

/-- (a), (b), (e): the transferring clerk's duty is done. -/
def transferringClerkComplies (s : Sending) : Bool :=
  s3071eMethod s.method && s3071aContents s && s3071bForm s

def fullSending : Sending :=
  { method := .electronicFilingSystem, standardForm := true, certificateAndIndex := true,
    originalPapers := true, signedOrderOfTransfer := true, finalOrders := 2,
    finalOrdersSent := 2, costsAccrued := 350_00, billSent := true }

#guard transferringClerkComplies fullSending
#guard !transferringClerkComplies { fullSending with method := .mail }
#guard !transferringClerkComplies { fullSending with finalOrdersSent := 1 }
#guard !transferringClerkComplies { fullSending with previousTransfers := 1 }
#guard !transferringClerkComplies { fullSending with billSent := false }
#guard transferringClerkComplies { fullSending with costsAccrued := 0, billSent := false }
#guard !transferringClerkComplies { fullSending with standardForm := false }

/-- (c): "The clerk of the transferee court shall accept documents transferred
under Subsection (a) and docket the case." -/
def s3071cComplies (accepted docketed : Bool) : Bool := accepted && docketed

#guard s3071cComplies true true && !s3071cComplies true false && !s3071cComplies false true

/-- (d), first half: "shall physically or electronically mark or stamp the
transfer certificate and index of transferred documents to evidence the date
and time of acceptance". -/
def s3071dMustMark (i : Item) : Bool := i == .certificateAndIndex

/-- (d), second half: "may not physically or electronically mark or stamp any
other document transferred under Subsection (a)". -/
def s3071dMayMark (i : Item) : Bool := i == .certificateAndIndex

#guard s3071dMustMark .certificateAndIndex && !s3071dMayMark .orderOfTransfer &&
  !s3071dMayMark .previousCertificate

/-- **(d) is consistent:** what must be marked is exactly what may be. -/
theorem must_mark_iff_may_mark (i : Item) : s3071dMustMark i = s3071dMayMark i := rfl

inductive Clerk where
  | transferring | transferee | other
  deriving DecidableEq, Repr

/-- (f): the clerks of both courts "may each produce, under this chapter,
certified or uncertified copies of documents transferred under Subsection (a)
and must include a copy of the transfer certificate and index of transferred
documents with each document produced". Is this production one (f) allows?
Certified or not makes no difference. -/
def s3071fProduction (who : Clerk) (_certified includesCertificate : Bool) : Bool :=
  (who == .transferring || who == .transferee) && includesCertificate

#guard s3071fProduction .transferring true true && s3071fProduction .transferee false true
#guard !s3071fProduction .transferee true false && !s3071fProduction .other true true

/-! ## § 51.901(c)(2), (c-1): the ground a § 51.903 motion alleges -/

/-- The two texts of (c)(2) and (c-1) modelled. -/
inductive FraudText where
  /-- From May 21, 1997: no "grantor" in (c)(2)(B), and no (c-1). -/
  | of1997
  /-- As amended by S.B. 647 (2025). -/
  | of2025
  deriving DecidableEq, Repr

def FraudText.since : FraudText → Day
  | .of1997 => date 1997 5 21
  | .of2025 => date 2025 9 1

/-- S.B. 647, Sec. 3: the changes apply only to a document "filed, recorded, or
offered for filing or recording on or after" September 1, 2025; one filed,
recorded or offered before is governed by the former law. So the text turns on
that day, not on the day of a later § 51.903 motion.

**A choice:** the clause speaks of a document "conveying or purporting to convey
an interest"; a lien or claim document is treated as one, and where it was
offered before September 1, 2025, and recorded later, `filed` is the day it was
offered. `CaseLaw.reachOfSB647Transition`. -/
def fraudTextFor (filed : Day) : Option FraudText :=
  inForceOn FraudText.since [.of1997, .of2025] filed

#guard fraudTextFor (date 2020 3 1) == some .of1997
#guard fraudTextFor (date 2025 8 31) == some .of1997
#guard fraudTextFor (date 2025 9 1) == some .of2025
#guard fraudTextFor (date 1997 5 20) == none

/-- The document or instrument, as (c)(2) and the form order ask about it. -/
structure Instrument where
  /-- It "purports to create a lien against or assert a claim to or an interest
  in real or personal property". -/
  purportsLienOrClaim : Bool := true
  /-- It is asserted against real or personal property (form order). -/
  assertedAgainstProperty : Bool := true
  /-- "a document or instrument provided for by the constitution or laws of
  this state or of the United States" -/
  providedForByLaw : Bool
  /-- The laws of this state require consent or agreement. -/
  consentRequired : Bool
  /-- "created by implied or express consent or agreement of the ... obligor,
  debtor, or the owner", or of an agent, fiduciary or representative of that
  person. -/
  consented : Bool
  /-- "an equitable, constructive, or other lien imposed by a court with
  jurisdiction" -/
  courtImposed : Bool
  /-- The grantor, or the grantor's agent, fiduciary or representative,
  consented or agreed. S.B. 647 added "grantor". -/
  grantorConsented : Bool := false
  deriving DecidableEq, Repr

/-- (c)(2)(A): "is not a document or instrument provided for by the
constitution or laws". -/
def c2A (i : Instrument) : Bool := !i.providedForByLaw
/-- (c)(2)(B): "is not created by implied or express consent or agreement of the
grantor, obligor, debtor, or the owner ... if required under the laws of this
state". The former text did not name the grantor. -/
def c2B (t : FraudText) (i : Instrument) : Bool :=
  i.consentRequired && !(i.consented || (t == .of2025 && i.grantorConsented))
/-- (c)(2)(C): "is not an equitable, constructive, or other lien imposed by a
court". -/
def c2C (i : Instrument) : Bool := !i.courtImposed

/-- § 51.901(c)(2): presumed fraudulent if the document purports to create a
lien or claim "and: (A) ...; (B) ...; or (C) ...". This is (c)(2) alone; for
(c-1) see `s901c1` and `presumedFraudulent`.

**A choice:** the "or" is read as written, so any one of (A), (B), (C) raises
the presumption. Read so, (c)(2) reaches every lien no court imposed
(`every_lien_no_court_imposed_is_within_c2`); the positive block of the
§ 51.903(g) form order treats any one of the three bases as enough.
`CaseLaw.connectiveInC2`. -/
def s901c2 (t : FraudText) (i : Instrument) : Bool :=
  i.purportsLienOrClaim && (c2A i || c2B t i || c2C i)

/-- A signed deed of trust: provided for by law, consented to, not imposed by a
court. -/
def deedOfTrust : Instrument :=
  { providedForByLaw := true, consentRequired := true, consented := true, courtImposed := false }

/-- A "lien" of no kind the law knows, that the owner never agreed to. -/
def bogusLien : Instrument :=
  { providedForByLaw := false, consentRequired := true, consented := false, courtImposed := false }

#guard c2A bogusLien && c2B .of2025 bogusLien && c2C bogusLien && s901c2 .of2025 bogusLien
#guard !c2A deedOfTrust && !c2B .of2025 deedOfTrust && c2C deedOfTrust &&
  s901c2 .of2025 deedOfTrust
#guard !s901c2 .of2025 { bogusLien with purportsLienOrClaim := false }
-- The grantor's consent counts only under the 2025 text.
#guard c2B .of1997 { bogusLien with grantorConsented := true } &&
  !c2B .of2025 { bogusLien with grantorConsented := true }

/-- **(C) alone brings a lien within (c)(2)**, whatever law or consent supports
it. (c-1) may still presume the opposite. -/
theorem every_lien_no_court_imposed_is_within_c2 (t : FraudText) (i : Instrument)
    (h₁ : i.purportsLienOrClaim = true) (h₂ : i.courtImposed = false) : s901c2 t i = true := by
  simp [s901c2, c2C, h₁, h₂]

/-- The "prospective filer", as (c-1) asks. -/
structure Filer where
  /-- (1): "provides to the county clerk, at the time of filing or on the
  clerk's request, additional documentation" -/
  providedAtFilingOrOnRequest : Bool := false
  /-- (1): the documentation, "such as a contract for the sale of or another
  document creating a lien against or asserting a claim to the property",
  "contains the signature of the property owner". -/
  signedByOwner : Bool := false
  /-- (2): "engaged solely in the business of providing closing, settlement, or
  other transactional services in connection with the transfer of real
  property, including an attorney, title agent, title company, or escrow
  company". -/
  solelyTransactionalServices : Bool := false
  deriving DecidableEq, Repr

/-- (c-1): "a document or instrument is presumed to not be fraudulent if the
prospective filer" does (1) "or" is (2). The former law had no (c-1). -/
def s901c1 (t : FraudText) (f : Filer) : Bool :=
  t == .of2025 &&
    ((f.providedAtFilingOrOnRequest && f.signedByOwner) || f.solelyTransactionalServices)

def titleCompany : Filer := { solelyTransactionalServices := true }

#guard s901c1 .of2025 titleCompany && !s901c1 .of1997 titleCompany
#guard s901c1 .of2025 { providedAtFilingOrOnRequest := true, signedByOwner := true }
#guard !s901c1 .of2025 { providedAtFilingOrOnRequest := true }
#guard !s901c1 .of2025 { signedByOwner := true }
#guard !s901c1 .of2025 {}

/-- Is a (c)(2) document presumed fraudulent, with (c-1) taken into account?

**A choice:** (c) and (c-1) can both apply, and the section does not say which
gives way. (c-1) is applied as the exception, also when the document is later
attacked by a § 51.903 motion. `CaseLaw.whichPresumptionPrevails`. -/
def presumedFraudulent (t : FraudText) (i : Instrument) (f : Filer) : Bool :=
  s901c2 t i && !s901c1 t f

#guard presumedFraudulent .of2025 deedOfTrust {}
#guard !presumedFraudulent .of2025 deedOfTrust titleCompany
#guard presumedFraudulent .of1997 deedOfTrust titleCompany

/-- **Both presumptions arise at once** for a deed of trust that a title company
offers for filing. -/
theorem both_presumptions_can_arise :
    s901c2 .of2025 deedOfTrust = true ∧ s901c1 .of2025 titleCompany = true := by decide

/-- **Before S.B. 647 there was no counter-presumption.** -/
theorem no_counter_presumption_before_sb647 (i : Instrument) (f : Filer) :
    presumedFraudulent .of1997 i f = s901c2 .of1997 i := by
  simp [presumedFraudulent, s901c1]

/-! ## § 51.903: action on a fraudulent lien on property -/

/-- Who moves, and what the document is. (a) -/
structure Movant where
  /-- "the purported debtor or obligor" -/
  purportedDebtorOrObligor : Bool
  /-- "owns real or personal property or an interest in real or personal property" -/
  ownsPropertyOrInterest : Bool
  /-- "has reason to believe that the document ... is fraudulent" -/
  reasonToBelieve : Bool
  /-- The document purports to create a lien or claim against the property. -/
  documentPurportsLien : Bool := true
  /-- It was "previously filed or submitted for filing and recording". -/
  previouslyFiledOrSubmitted : Bool := true
  deriving DecidableEq, Repr

/-- (a): who may complete and file the motion. -/
def s903aMayFile (m : Movant) : Bool :=
  (m.purportedDebtorOrObligor || m.ownsPropertyOrInterest) && m.reasonToBelieve &&
    m.documentPurportsLien && m.previouslyFiledOrSubmitted

#guard s903aMayFile { purportedDebtorOrObligor := true, ownsPropertyOrInterest := false,
                      reasonToBelieve := true }
#guard s903aMayFile { purportedDebtorOrObligor := false, ownsPropertyOrInterest := true,
                      reasonToBelieve := true }
#guard !s903aMayFile { purportedDebtorOrObligor := false, ownsPropertyOrInterest := false,
                       reasonToBelieve := true }
#guard !s903aMayFile { purportedDebtorOrObligor := true, ownsPropertyOrInterest := true,
                       reasonToBelieve := false }
#guard !s903aMayFile { purportedDebtorOrObligor := true, ownsPropertyOrInterest := true,
                       reasonToBelieve := true, previouslyFiledOrSubmitted := false }

/-- The information in the suggested form of motion, which the motion must
contain "at a minimum". -/
inductive MotionItem where
  /-- The caption: docket, judicial district, county, purported debtor. -/
  | caption
  /-- The movant's name and the request for "a judicial determination of the
  status" of the instrument filed with the county clerk. -/
  | requestForDetermination
  /-- I: movant is the purported obligor or debtor or owns the property. -/
  | movantStatus
  /-- II: when the county clerk filed it, the instrument attached, its pages,
  and against whom it purports a lien. -/
  | filingAndAttachment
  /-- III: "fraudulent, as defined by Section 51.901(c)(2), Government Code" -/
  | allegationUnderC2
  /-- IV: "assertions herein are true and correct" -/
  | attestation
  /-- V: no finding asked on an underlying claim, and no attempt "to invalidate
  a legitimate lien". -/
  | noUnderlyingClaim
  /-- V: "may be subject to sanctions, as provided by Chapter 10, Civil
  Practice and Remedies Code, if this motion is determined to be frivolous" -/
  | sanctionsAcknowledgment
  /-- The prayer for review and an order. -/
  | prayer
  /-- "Signature and typed name and address" -/
  | signatureNameAddress
  deriving DecidableEq, Repr

def motionMinimum : List MotionItem :=
  [.caption, .requestForDetermination, .movantStatus, .filingAndAttachment, .allegationUnderC2,
   .attestation, .noUnderlyingClaim, .sanctionsAcknowledgment, .prayer, .signatureNameAddress]

inductive Office where
  | districtClerk | countyClerk | other
  deriving DecidableEq, Repr

/-- The recitals of the affidavit in (b), which "must be as follows". -/
structure Affidavit where
  over21 : Bool
  soundMind : Bool
  personalKnowledge : Bool
  fullyCompetent : Bool
  attestsMotionTrue : Bool
  /-- "SUBSCRIBED and SWORN TO before me", a notary public. -/
  sworn : Bool
  deriving DecidableEq, Repr

/-- (b): the affidavit carries every recital of the form. -/
def s903bAffidavit (a : Affidavit) : Bool :=
  a.over21 && a.soundMind && a.personalKnowledge && a.fullyCompetent && a.attestsMotionTrue &&
    a.sworn

def goodAffidavit : Affidavit := ⟨true, true, true, true, true, true⟩

#guard s903bAffidavit goodAffidavit && !s903bAffidavit { goodAffidavit with sworn := false }

structure Motion where
  filedWith : Office
  items : List MotionItem
  affidavit : Affidavit
  deriving Repr

/-- (a)–(b): filed "with the district clerk", verified by the affidavit, with
at least the information of the form. -/
def s903MotionProper (m : Motion) : Bool :=
  m.filedWith == .districtClerk && motionMinimum.all m.items.contains &&
    s903bAffidavit m.affidavit

#guard s903MotionProper ⟨.districtClerk, motionMinimum, goodAffidavit⟩
#guard !s903MotionProper ⟨.countyClerk, motionMinimum, goodAffidavit⟩
#guard !s903MotionProper ⟨.districtClerk, motionMinimum.erase .sanctionsAcknowledgment,
  goodAffidavit⟩

structure RulingJudge where
  districtJudge : Bool
  /-- "having jurisdiction over real property matters" -/
  realPropertyJurisdiction : Bool
  /-- That jurisdiction is in the county where the subject document was filed. -/
  inCountyOfFiling : Bool
  deriving DecidableEq, Repr

/-- (c), first sentence: who may rule on the motion. The words are the same for
a claim on personal property. -/
def s903cMayRule (j : RulingJudge) : Bool :=
  j.districtJudge && j.realPropertyJurisdiction && j.inCountyOfFiling

#guard s903cMayRule ⟨true, true, true⟩ && !s903cMayRule ⟨true, false, true⟩ &&
  !s903cMayRule ⟨false, true, true⟩ && !s903cMayRule ⟨true, true, false⟩

/-- How the court reached its finding. -/
structure Review where
  testimonyHeard : Bool
  noticeGiven : Bool
  deriving DecidableEq, Repr

/-- (c), second and third sentences: the finding "may be made solely on a
review of the documentation ... without hearing any testimonial evidence", and
the review "may be made ex parte without delay or notice of any kind". Neither
testimony nor notice is a condition of the finding; both are permissive. -/
def s903cFindingMayStand (j : RulingJudge) (_ : Review) : Bool := s903cMayRule j

/-- (c): a finding on the documents alone, ex parte, is allowed. -/
theorem ex_parte_on_the_papers (j : RulingJudge) (h : s903cMayRule j = true) :
    s903cFindingMayStand j ⟨false, false⟩ = true := h

/-- (c), last sentence: "An appellate court shall expedite review of a court's
finding under this section." -/
def s903cMustExpedite (reviewingFindingUnderThisSection : Bool) : Bool :=
  reviewingFindingUnderThisSection

#guard s903cMustExpedite true && !s903cMustExpedite false

/-- Something the district clerk might collect for a filing. -/
inductive DistrictClerkCharge where
  /-- "a filing fee under Section 12.005, Civil Practice and Remedies Code",
  which is now "the fee that generally applies to the filing of a civil case". -/
  | cpr12005
  /-- A filing fee under some other law. -/
  | otherFilingFee
  /-- A charge that is not a filing fee. -/
  | notAFilingFee
  deriving DecidableEq, Repr

/-- The two texts of (d). -/
inductive FeeText where
  /-- "may not collect a filing fee for filing a motion under this section". -/
  | of1997
  /-- H.B. 16 § 7.09: "a filing fee under Section 12.005 ... for a filing under
  this section". -/
  | of2025
  deriving DecidableEq, Repr

def FeeText.since : FeeText → Day
  | .of1997 => date 1997 5 21
  | .of2025 => date 2025 12 4

/-- H.B. 16 has no transition clause for § 7.09: the text in force on the day
the clerk collects is used. -/
def feeTextFor (collected : Day) : Option FeeText :=
  inForceOn FeeText.since [.of1997, .of2025] collected

#guard feeTextFor (date 2025 12 3) == some .of1997
#guard feeTextFor (date 2025 12 4) == some .of2025

/-- (d): does (d) leave the district clerk free to collect this charge, for a
filing under the section that is or is not the motion? `true` means (d) is
silent, not that other law allows the charge. -/
def s903dNotBarred (t : FeeText) (c : DistrictClerkCharge) (isMotion : Bool) : Bool :=
  match t with
  | .of1997 => !(isMotion && c != .notAFilingFee)
  | .of2025 => c != .cpr12005

#guard !s903dNotBarred .of1997 .cpr12005 true && !s903dNotBarred .of1997 .otherFilingFee true
#guard s903dNotBarred .of1997 .notAFilingFee true && s903dNotBarred .of1997 .otherFilingFee false
#guard !s903dNotBarred .of2025 .cpr12005 true && s903dNotBarred .of2025 .otherFilingFee true

/-- **H.B. 16 narrowed the bar for a motion:** another filing fee was barred
before and is not now. -/
theorem hb16_narrows_the_bar :
    s903dNotBarred .of1997 .otherFilingFee true = false ∧
      s903dNotBarred .of2025 .otherFilingFee true = true := by decide

/-- (e), first sentence: the judge's finding of fact and conclusion of law is
"filed and indexed in the same class of records in which the subject
documentation or instrument was originally filed". -/
def s903eFiledRight (sameClassOfRecords indexed : Bool) : Bool := sameClassOfRecords && indexed

#guard s903eFiledRight true true && !s903eFiledRight false true

/-- (e), second sentence: the last day to send the copy, "within seven days of
the date that the finding of fact and conclusion of law is issued", moved off a
Saturday, Sunday or legal holiday (§ 311.014(a)–(b)). -/
def s903eDeadline (holiday : Holidays) (issued : Day) : Day :=
  (issued.plus 7).rollPast (fun d => isWeekend d || holiday d)

-- Issued Tuesday 1 December 2026: due Tuesday the 8th. Issued Saturday the 5th:
-- the seventh day is Saturday the 12th, so Monday the 14th.
#guard s903eDeadline noHolidays (date 2026 12 1) == date 2026 12 8
#guard s903eDeadline noHolidays (date 2026 12 5) == date 2026 12 14

/-- **The copy always has at least seven days.** -/
theorem at_least_seven_days (holiday : Holidays) (issued : Day) :
    issued.plus 7 ≤ s903eDeadline holiday issued :=
  Day.le_rollPast _ _ _

inductive MailClass where
  | firstClass | otherMail | notByMail
  deriving DecidableEq, Repr

/-- One copy of the finding, to one recipient. -/
structure CopySent where
  how : MailClass
  /-- To the recipient's last known address. -/
  lastKnownAddress : Bool
  sentOn : Day
  deriving DecidableEq

def s903eCopy (holiday : Holidays) (issued : Day) (c : CopySent) : Bool :=
  c.how == .firstClass && c.lastKnownAddress && decide (c.sentOn ≤ s903eDeadline holiday issued)

/-- (e): a copy goes "to the movant and to the person who filed the fraudulent
lien or claim".

**A choice:** the person who filed is sent one whatever the finding says, though
the words call what he filed "fraudulent". `CaseLaw.copyWhenLienUpheld`. -/
def s903eCopies (holiday : Holidays) (issued : Day) (toMovant toFiler : Option CopySent) : Bool :=
  toMovant.any (s903eCopy holiday issued) && toFiler.any (s903eCopy holiday issued)

def onTheEighth : CopySent := ⟨.firstClass, true, date 2026 12 8⟩

#guard s903eCopies noHolidays (date 2026 12 1) (some onTheEighth) (some onTheEighth)
#guard !s903eCopies noHolidays (date 2026 12 1) (some onTheEighth) none
#guard !s903eCopy noHolidays (date 2026 12 1) { onTheEighth with sentOn := date 2026 12 9 }
#guard !s903eCopy noHolidays (date 2026 12 1) { onTheEighth with how := .otherMail }
#guard !s903eCopy noHolidays (date 2026 12 1) { onTheEighth with lastKnownAddress := false }

/-- (f): "The county clerk may not collect a fee for filing a district judge's
finding of fact and conclusion of law under this section." -/
def s903fCountyClerkMayCollect (filingTheJudgesFinding : Bool) : Bool := !filingTheJudgesFinding

#guard !s903fCountyClerkMayCollect true

/-- (g): "only an item checked and initialed is a valid court ruling". -/
def s903gValidItem (checked initialed : Bool) : Bool := checked && initialed

#guard s903gValidItem true true && !s903gValidItem true false && !s903gValidItem false true

/-- The form's item (2): consent "of the obligor, debtor, or the owner", or of
a representative, is required and wanting. S.B. 647 added "grantor" to
§ 51.901(c)(2)(B) but not to the form. -/
def formLacksConsent (i : Instrument) : Bool := i.consentRequired && !i.consented

/-- (g), first finding: the instrument "IS asserted against real or personal
property or an interest in real or personal property and: (1) IS provided for
...; (2) IS created by implied or express consent ... if required under the laws
of this state ...; or (3) IS an equitable, constructive, or other lien imposed by
a court".

**A choice:** each "IS" is read as the opposite of the matching "IS NOT", so (2)
is satisfied where no consent is required, though no one consented.
`CaseLaw.consentNotRequiredInForm`. -/
def formSaysValid (i : Instrument) : Bool :=
  i.assertedAgainstProperty && (!c2A i || !formLacksConsent i || !c2C i)

/-- (g), second finding: "(1) IS NOT provided for ...; (2) IS NOT created by
...; (3) IS NOT an equitable, constructive, or other lien ...; or (4) IS NOT
asserted against real or personal property or an interest in real or personal
property. There is no valid lien or claim". -/
def formSaysNoValidLien (i : Instrument) : Bool :=
  c2A i || formLacksConsent i || c2C i || !i.assertedAgainstProperty

#guard formSaysValid deedOfTrust && formSaysNoValidLien deedOfTrust
#guard !formSaysValid bogusLien && formSaysNoValidLien bogusLien
#guard formSaysValid { deedOfTrust with courtImposed := true } &&
  !formSaysNoValidLien { deedOfTrust with courtImposed := true }
-- Nothing supports it but that no consent is required.
#guard formSaysValid { bogusLien with consentRequired := false }

/-- **The form leaves no instrument without a finding.** -/
theorem form_has_an_answer (i : Instrument) :
    formSaysValid i = true ∨ formSaysNoValidLien i = true := by
  obtain ⟨_, a, p, r, c, k, _⟩ := i
  cases a <;> cases p <;> cases r <;> cases c <;> cases k <;>
    simp [formSaysValid, formSaysNoValidLien, formLacksConsent, c2A, c2C]

/-- **The form gives both findings for an ordinary deed of trust.** -/
theorem form_gives_both_answers :
    formSaysValid deedOfTrust = true ∧ formSaysNoValidLien deedOfTrust = true := by decide

/-- **The form and the section now part on the grantor:** a lien only the
grantor agreed to is not within (c)(2)(B), yet the form's "IS NOT" item (2) is
true of it. -/
theorem form_and_section_part_on_grantor :
    c2B .of2025 { bogusLien with grantorConsented := true } = false ∧
      formLacksConsent { bogusLien with grantorConsented := true } = true := by decide

/-! ## § 74.094: hearing cases -/

inductive JudgeStatus where
  | active | former | retired
  deriving DecidableEq, Repr

/-- An assignment of a judge to a court. -/
structure Assignment where
  status : JudgeStatus
  /-- "as provided by Subchapter C" -/
  underSubchapterC : Bool
  /-- The court assigned to has jurisdiction. -/
  courtHasJurisdiction : Bool
  /-- It is a district or statutory county court in this county. -/
  toCourtInCounty : Bool
  deriving DecidableEq, Repr

structure Judge where
  /-- The court the judge sits on by election or appointment, if any. -/
  benchInCounty : Option CourtKind := none
  assignment : Option Assignment := none
  deriving DecidableEq, Repr

structure Matter where
  court : CourtKind
  inCounty : Bool := true
  /-- The matter is preliminary, not final. -/
  preliminary : Bool := false
  /-- There is a judgment in the matter. -/
  judgmentEntered : Bool := false
  /-- The case has been transferred to the acting judge's court. -/
  transferred : Bool := false
  deriving DecidableEq, Repr

def isDistrictOrStatutoryCounty (c : CourtKind) : Bool := c == .district || c == .statutoryCounty

/-- (a), last sentence: "an active, former, or retired judge assigned to a court
having jurisdiction as provided by Subchapter C". All three statuses count. -/
def s094aAssigned (a : Assignment) : Bool :=
  a.underSubchapterC && a.courtHasJurisdiction && a.toCourtInCounty

/-- (a): "A district or statutory county court judge may hear and determine a
matter pending in any district or statutory county court in the county
regardless of whether the matter is preliminary or final or whether there is a
judgment in the matter."

**A choice:** "the county" is the county of the judge's own court, so a judge
of another county acts only by assignment. `CaseLaw.whichCounty`.

**A choice:** the judge's own court need not have jurisdiction over the matter,
since (a) says "any district or statutory county court"; § 74.121(a), on
exchanges among county and justice courts, says a judge may not act in a case
outside "the jurisdiction of his court". `CaseLaw.ownCourtJurisdiction`. -/
def s094aMayHear (j : Judge) (m : Matter) : Bool :=
  isDistrictOrStatutoryCounty m.court && m.inCounty &&
    (j.benchInCounty.any isDistrictOrStatutoryCounty || j.assignment.any s094aAssigned)

/-- (a), second sentence: "The judge may sign a judgment or order in any of the
courts regardless of whether the case is transferred." -/
def s094aMaySign (j : Judge) (m : Matter) : Bool := s094aMayHear j m

/-- (a), third sentence: the judgment, order or action "is valid and binding as
if the case were pending in the court of the judge who acts in the matter".
This says only what (a) itself makes valid. -/
def s094aValidUnderA (j : Judge) (m : Matter) : Bool := s094aMayHear j m

def countyCourtAtLawJudge : Judge := { benchInCounty := some .statutoryCounty }
def retiredAssigned : Judge := { assignment := some ⟨.retired, true, true, true⟩ }

#guard s094aMayHear countyCourtAtLawJudge { court := .district }
#guard s094aMaySign countyCourtAtLawJudge { court := .district, judgmentEntered := true }
#guard s094aValidUnderA retiredAssigned { court := .statutoryCounty, preliminary := true }
#guard !s094aMayHear countyCourtAtLawJudge { court := .constitutionalCounty }
#guard !s094aMayHear countyCourtAtLawJudge { court := .district, inCounty := false }
#guard !s094aMayHear { benchInCounty := some .constitutionalCounty } { court := .district }
#guard !s094aMayHear { benchInCounty := some .statutoryProbate } { court := .district }
#guard !s094aMayHear { assignment := some ⟨.former, true, false, true⟩ } { court := .district }

/-- **Stage, judgment and transfer make no difference.** -/
theorem stage_judgment_transfer_irrelevant (j : Judge) (m : Matter) (p g t : Bool) :
    s094aMayHear j { m with preliminary := p, judgmentEntered := g, transferred := t }
      = s094aMayHear j m := rfl

/-- (b): "The judges shall try any case and hear any proceeding as assigned by
the local administrative judge." Must the judge hear it, as far as (b) goes? -/
def s094bMustHear (assignedByLocalAdministrativeJudge : Bool) : Bool :=
  assignedByLocalAdministrativeJudge

#guard s094bMustHear true && !s094bMustHear false

/-- (c): the clerk shall file, docket, transfer and assign cases "as directed by
the local administrative judge in accordance with the local rules". -/
def s094cClerkProper (asDirected inAccordWithLocalRules : Bool) : Bool :=
  asDirected && inAccordWithLocalRules

#guard s094cClerkProper true true && !s094cClerkProper true false &&
  !s094cClerkProper false true

/-- (d): district and statutory county court judges "may serve as masters and
magistrates of courts, other than their own, subject to other provisions of law
and court rules". -/
def s094dMayServe (judgeOf : CourtKind) (ownCourt otherLawAllows : Bool) : Bool :=
  isDistrictOrStatutoryCounty judgeOf && !ownCourt && otherLawAllows

#guard s094dMayServe .district false true && !s094dMayServe .district true true &&
  !s094dMayServe .justice false true && !s094dMayServe .statutoryCounty false false

inductive Proceeding where
  | trialOnTheMerits | otherJudicialProceeding
  deriving DecidableEq, Repr

/-- (e): "A judge who has jurisdiction over a suit pending in one county may,
unless objected to by any party, conduct any of the judicial proceedings except
the trial on the merits in a different county." -/
def s094eMayConductElsewhere (hasJurisdiction anyPartyObjects : Bool) (p : Proceeding) : Bool :=
  hasJurisdiction && !anyPartyObjects && p != .trialOnTheMerits

#guard s094eMayConductElsewhere true false .otherJudicialProceeding
#guard !s094eMayConductElsewhere true true .otherJudicialProceeding
#guard !s094eMayConductElsewhere true false .trialOnTheMerits
#guard !s094eMayConductElsewhere false false .otherJudicialProceeding

/-- **No trial on the merits in another county under (e), objection or not.** -/
theorem no_trial_elsewhere (h o : Bool) :
    s094eMayConductElsewhere h o .trialOnTheMerits = false := by
  simp [s094eMayConductElsewhere]

/-- The county where a pretrial judge would sit, for (f). -/
inductive PretrialPlace where
  /-- (1) "the county in which the case is pending" -/
  | countyOfCase
  /-- (2) "a county in which there is pending a related case to which the
  pretrial judge has been assigned" -/
  | countyOfRelatedAssignedCase
  | elsewhere
  deriving DecidableEq, Repr

/-- (f): a pretrial judge assigned under Rule 11, Texas Rules of Judicial
Administration, "may hold pretrial proceedings and hearings on pretrial matters
for a case to which the judge has been assigned" in either county. (f) has no
clause about objections. -/
def s094fMayHold (assignedUnderRule11 assignedToThisCase pretrialMatter : Bool)
    (place : PretrialPlace) : Bool :=
  assignedUnderRule11 && assignedToThisCase && pretrialMatter && place != .elsewhere

#guard s094fMayHold true true true .countyOfCase &&
  s094fMayHold true true true .countyOfRelatedAssignedCase
#guard !s094fMayHold true true true .elsewhere && !s094fMayHold true true false .countyOfCase &&
  !s094fMayHold true false true .countyOfCase && !s094fMayHold false true true .countyOfCase

/-! ## § 2001.035: substantial compliance, and the time to challenge -/

/-- Sections 2001.022 through 2001.034, in order. -/
inductive ApaStep where
  | s022 | s0221 | s0225 | s023 | s024 | s025 | s026 | s0261 | s027 | s028 | s029 | s030
  | s031 | s032 | s033 | s034
  deriving DecidableEq, Repr

/-- The two texts of (a) and (b) modelled. -/
inductive Version where
  /-- As amended in 1999: "Sections 2001.0225 through 2001.034". -/
  | of1999
  /-- As amended by S.B. 14 (2025): "Sections 2001.022 through 2001.034". -/
  | of2025
  deriving DecidableEq, Repr

def Version.since : Version → Day
  | .of1999 => date 1999 9 1
  | .of2025 => date 2025 9 1

/-- S.B. 14, Sec. 10: the amendment applies "only to a rule proposed by a state
agency on or after the effective date of this Act"; a rule proposed before is
governed by the former law. So the text turns on the day of proposal. -/
def versionFor (proposed : Day) : Option Version :=
  inForceOn Version.since [.of1999, .of2025] proposed

#guard versionFor (date 2025 8 31) == some .of1999
#guard versionFor (date 2025 9 1) == some .of2025
#guard versionFor (date 1998 1 1) == none

/-- Is this one of the sections (a) and (b) name? -/
def inRange (v : Version) (s : ApaStep) : Bool :=
  match v with
  | .of1999 => s != .s022 && s != .s0221
  | .of2025 => true

#guard inRange .of2025 .s022 && !inRange .of1999 .s022 && !inRange .of1999 .s0221 &&
  inRange .of1999 .s0225 && inRange .of1999 .s034

/-- A shortfall in meeting one section's requirement, with the findings about it. -/
structure Defect where
  step : ApaStep
  /-- The agency nevertheless substantially complied, apart from (c). -/
  substantialCompliance : Bool := false
  /-- (c): the reasoned justification "demonstrates in a relatively clear and
  logical fashion that the rule is a reasonable means to a legitimate
  objective". -/
  justificationShowsReasonableMeans : Bool := false
  /-- (d): "A mere technical defect" -/
  merelyTechnical : Bool := false
  /-- (d): it results "in prejudice to a person's rights or privileges". -/
  prejudicial : Bool
  deriving DecidableEq, Repr

/-- (c): "A state agency substantially complies with the requirements of Section
2001.033 if" the justification so demonstrates.

**A choice:** (c) is read as written: sufficient for all of § 2001.033's
requirements, and not the only way to comply. `CaseLaw.justificationCuresAll`. -/
def s035cComplies (d : Defect) : Bool :=
  d.step == .s033 && d.justificationShowsReasonableMeans

def substantiallyComplies (d : Defect) : Bool := d.substantialCompliance || s035cComplies d

/-- (d): "A mere technical defect that does not result in prejudice to a
person's rights or privileges is not grounds for invalidation of a rule." -/
def s035dNotGrounds (d : Defect) : Bool := d.merelyTechnical && !d.prejudicial

/-- (a) with (d): is this shortfall a ground to avoid the rule? It must be in
one of the named sections, without substantial compliance, and not excused by
(d). -/
def isGround (v : Version) (d : Defect) : Bool :=
  inRange v d.step && !substantiallyComplies d && !s035dNotGrounds d

/-- (a): "A rule is voidable unless a state agency adopts it in substantial
compliance with" the named sections. Voidable, not void: it stands until
avoided. -/
def s035aVoidable (v : Version) (defects : List Defect) : Bool := defects.any (isGround v)

def badNotice : Defect := { step := .s023, prejudicial := true }

#guard s035aVoidable .of2025 [badNotice] && !s035aVoidable .of2025 []
#guard !s035aVoidable .of2025 [{ badNotice with substantialCompliance := true }]
#guard !s035aVoidable .of2025 [{ badNotice with merelyTechnical := true, prejudicial := false }]
#guard s035aVoidable .of2025 [{ badNotice with merelyTechnical := true }]
#guard s035aVoidable .of2025 [{ badNotice with prejudicial := false }]
#guard s035aVoidable .of2025 [{ step := .s022, prejudicial := true }] &&
  !s035aVoidable .of1999 [{ step := .s022, prejudicial := true }]
#guard !s035cComplies { step := .s023, justificationShowsReasonableMeans := true,
                        prejudicial := true }
#guard !s035aVoidable .of2025 [{ step := .s033, justificationShowsReasonableMeans := true,
                                 prejudicial := true }]

/-- **A harmless technicality never invalidates** (d). -/
theorem harmless_technicality (v : Version) (d : Defect) (h₁ : d.merelyTechnical = true)
    (h₂ : d.prejudicial = false) : isGround v d = false := by
  simp [isGround, s035dNotGrounds, h₁, h₂]

/-- **S.B. 14 only adds grounds:** what was a ground under the 1999 text is one
under the 2025 text. -/
theorem sb14_only_adds (d : Defect) (h : isGround .of1999 d = true) : isGround .of2025 d = true := by
  simp only [isGround, Bool.and_eq_true] at h ⊢
  exact ⟨⟨rfl, h.1.2⟩, h.2⟩

/-- (b): the last day to initiate a proceeding, "not later than the second
anniversary of the effective date of the rule", moved off a Saturday, Sunday or
legal holiday (§ 311.014(b)). -/
def s035bDeadline (holiday : Holidays) (effective : Day) : Day :=
  (plusYears effective 2).rollPast (fun d => isWeekend d || holiday d)

-- The second anniversary of Friday 1 March 2024 is a Sunday.
#guard s035bDeadline noHolidays (date 2024 3 1) == date 2026 3 2
#guard s035bDeadline noHolidays (date 2024 2 29) == date 2026 3 2
#guard s035bDeadline noHolidays (date 2025 9 22) == date 2027 9 22

/-- Why the rule is contested. -/
inductive Contest where
  /-- "on the ground of noncompliance with the procedural requirements" of this
  section's requirement. -/
  | procedure (step : ApaStep)
  /-- Any other ground, which (b) does not reach. -/
  | otherGround
  deriving DecidableEq, Repr

/-- (b): is the proceeding too late under (b)? -/
def s035bBarred (holiday : Holidays) (v : Version) (effective initiated : Day) : Contest → Bool
  | .procedure s => inRange v s && decide (s035bDeadline holiday effective < initiated)
  | .otherGround => false

#guard !s035bBarred noHolidays .of2025 (date 2025 9 22) (date 2027 9 22) (.procedure .s029)
#guard s035bBarred noHolidays .of2025 (date 2025 9 22) (date 2027 9 23) (.procedure .s029)
#guard !s035bBarred noHolidays .of2025 (date 2025 9 22) (date 2030 1 1) .otherGround
#guard !s035bBarred noHolidays .of1999 (date 2020 1 1) (date 2030 1 1) (.procedure .s022)

/-- **A proceeding begun on or before the second anniversary is never barred.** -/
theorem on_the_anniversary_is_in_time (holiday : Holidays) (v : Version) (effective initiated : Day)
    (g : Contest) (h : initiated ≤ plusYears effective 2) :
    s035bBarred holiday v effective initiated g = false := by
  cases g with
  | otherGround => rfl
  | procedure s =>
    have h' : initiated ≤ s035bDeadline holiday effective :=
      Nat.le_trans h (Day.le_rollPast _ _ _)
    simp [s035bBarred, Day.lt_def, Nat.not_lt.mpr h']

/-! ## § 2001.051: opportunity for hearing and participation -/

/-- What § 2001.003(7) asks about a body. -/
inductive BodyKind where
  | officerBoardCommissionDepartment
  /-- "the State Office of Administrative Hearings" -/
  | soah
  /-- (A): "a state agency wholly financed by federal money" -/
  | whollyFederallyFinanced
  | legislature
  | court
  /-- (D): the Texas Department of Insurance, the commissioner of insurance or
  the commissioner of workers' compensation; `true` if the proceeding or
  activity is under Title 5, Labor Code. -/
  | insuranceOrWorkersComp (underTitle5LaborCode : Bool)
  | higherEducation
  | other
  deriving DecidableEq, Repr

structure Body where
  kind : BodyKind
  statewide : Bool := true
  /-- "makes rules or determines contested cases" -/
  makesRulesOrDeterminesCases : Bool := true
  deriving DecidableEq, Repr

/-- § 2001.003(7), for the purpose of determining contested cases. -/
def isStateAgency (b : Body) : Bool :=
  match b.kind with
  | .soah => true
  | .officerBoardCommissionDepartment => b.statewide && b.makesRulesOrDeterminesCases
  | .insuranceOrWorkersComp title5 => !title5 && b.statewide && b.makesRulesOrDeterminesCases
  | .whollyFederallyFinanced | .legislature | .court | .higherEducation | .other => false

#guard isStateAgency { kind := .officerBoardCommissionDepartment } && isStateAgency { kind := .soah }
#guard !isStateAgency { kind := .officerBoardCommissionDepartment, statewide := false }
#guard !isStateAgency { kind := .higherEducation } && !isStateAgency { kind := .court }
#guard isStateAgency { kind := .insuranceOrWorkersComp false } &&
  !isStateAgency { kind := .insuranceOrWorkersComp true }

structure Proceedings where
  agency : Body
  /-- "legal rights, duties, or privileges of a party are to be determined" by
  the agency. -/
  determinesPartyRights : Bool
  /-- "after an opportunity for adjudicative hearing" -/
  afterAdjudicativeHearingOpportunity : Bool
  deriving DecidableEq, Repr

/-- § 2001.003(1): "Contested case". A ratemaking or licensing proceeding is
included, on the same test. -/
def isContestedCase (p : Proceedings) : Bool :=
  isStateAgency p.agency && p.determinesPartyRights && p.afterAdjudicativeHearingOpportunity

#guard isContestedCase ⟨{ kind := .officerBoardCommissionDepartment }, true, true⟩
#guard !isContestedCase ⟨{ kind := .officerBoardCommissionDepartment }, true, false⟩
#guard !isContestedCase ⟨{ kind := .legislature }, true, true⟩

/-- One issue involved in the case, and what the party was given a chance to do
on it. -/
structure Issue where
  mayRespond : Bool
  mayPresentEvidence : Bool
  mayPresentArgument : Bool
  deriving DecidableEq, Repr

structure Party where
  /-- § 2001.003(4): "a person or state agency named or admitted as a party". -/
  namedOrAdmitted : Bool := true
  /-- An opportunity for a hearing was offered. -/
  hearingOffered : Bool
  /-- The day the party was given notice of the hearing. -/
  noticeOn : Day
  hearingOn : Day
  /-- The notice was reasonable. -/
  noticeReasonable : Bool
  /-- "each issue involved in the case" -/
  issues : List Issue
  /-- The party came. Nothing in § 2001.051 turns on it. -/
  appeared : Bool := true

/-- (1): "for hearing after reasonable notice of not less than 10 days": the
notice is reasonable and the hearing at least ten days after it, the day of
notice excluded and the day of hearing included (§ 311.014(a)).

**A choice:** a tenth day that falls on a weekend or holiday does not push the
hearing later; § 311.014(b) extends a period for acting, and this is a minimum
interval. `CaseLaw.tenthDayOnWeekend`. -/
def s051_1 (p : Party) : Bool :=
  p.hearingOffered && p.noticeReasonable && decide (p.noticeOn.plus 10 ≤ p.hearingOn)

/-- (2): "to respond and to present evidence and argument on each issue involved
in the case". -/
def s051_2 (p : Party) : Bool :=
  p.issues.all fun i => i.mayRespond && i.mayPresentEvidence && i.mayPresentArgument

/-- § 2001.051: "In a contested case, each party is entitled to an opportunity"
for both. `true` when the section asks nothing (no contested case, or not a
party) or what it asks was given. -/
def s051Honoured (c : Proceedings) (p : Party) : Bool :=
  !(isContestedCase c && p.namedOrAdmitted) || (s051_1 p && s051_2 p)

def someCase : Proceedings := ⟨{ kind := .officerBoardCommissionDepartment }, true, true⟩

def tenDays : Party :=
  { hearingOffered := true, noticeOn := date 2026 3 2, hearingOn := date 2026 3 12,
    noticeReasonable := true, issues := [⟨true, true, true⟩] }

#guard s051_1 tenDays && s051_2 tenDays && s051Honoured someCase tenDays
#guard !s051_1 { tenDays with hearingOn := date 2026 3 11 }
#guard !s051_1 { tenDays with noticeReasonable := false }
#guard !s051_1 { tenDays with hearingOffered := false }
#guard !s051_2 { tenDays with issues := [⟨true, true, true⟩, ⟨true, false, true⟩] }
#guard s051Honoured someCase { tenDays with appeared := false }
#guard !s051Honoured someCase { tenDays with noticeReasonable := false }
#guard s051Honoured someCase { tenDays with namedOrAdmitted := false, noticeReasonable := false }
#guard s051Honoured { someCase with afterAdjudicativeHearingOpportunity := false }
  { tenDays with hearingOffered := false }

/-- **Ten days of notice is never enough by itself:** it must also be
reasonable. -/
theorem notice_must_be_reasonable (p : Party) (h : p.noticeReasonable = false) :
    s051_1 p = false := by simp [s051_1, h]

/-- **Nine days is never enough**, however reasonable. -/
theorem nine_days_is_too_few (p : Party) (h : p.hearingOn < p.noticeOn.plus 10) :
    s051_1 p = false := by
  have : ¬ p.noticeOn.plus 10 ≤ p.hearingOn := Nat.not_le.mpr h
  simp [s051_1, this]

/-- **What was given does not depend on whether the party came.** -/
theorem attendance_irrelevant (c : Proceedings) (p : Party) (b : Bool) :
    s051Honoured c { p with appeared := b } = s051Honoured c p := rfl

def cites : List (Code × String) :=
  [(.GV, "21.009"), (.GV, "51.3071"), (.GV, "51.901"), (.GV, "51.903"), (.GV, "72.031"),
   (.GV, "72.037"), (.GV, "74.094"), (.GV, "74.121"), (.GV, "80.001"), (.GV, "80.002"),
   (.GV, "311.014"), (.GV, "2001.003"), (.GV, "2001.022"), (.GV, "2001.0221"),
   (.GV, "2001.0225"), (.GV, "2001.033"), (.GV, "2001.034"), (.GV, "2001.035"),
   (.GV, "2001.040"), (.GV, "2001.051"), (.CP, "12.005"), (.CP, "121.007")]

#guard citesExist cites

namespace CaseLaw

/-- `fraudTextFor`. -/
def reachOfSB647Transition : OpenQuestion where
  sections := [(.GV, "51.901")]
  question := "S.B. 647 § 3 applies to a document \"conveying or purporting to convey an \
    interest\" filed, recorded, or offered on or after September 1, 2025. Does it date a lien \
    or claim document, and which day counts for one offered before and recorded after?"
  assumed := "It does, and the day the document was first offered counts."

theorem reachOfSB647Transition_settled : Settled reachOfSB647Transition := sorry

/-- `presumedFraudulent`. -/
def whichPresumptionPrevails : OpenQuestion where
  sections := [(.GV, "51.901"), (.GV, "51.903")]
  question := "§ 51.901(c)(2) presumes a document fraudulent and (c-1) presumes it not \
    fraudulent because of who offers it or what came with it. When both apply, which gives \
    way, and does (c-1), which speaks of the \"prospective filer\", count on a later \
    § 51.903 motion?"
  assumed := "(c-1) is the exception and displaces (c)(2), on a later motion too."

theorem whichPresumptionPrevails_settled : Settled whichPresumptionPrevails := sorry

/-- `formSaysValid`. -/
def consentNotRequiredInForm : OpenQuestion where
  sections := [(.GV, "51.903")]
  question := "In the positive block of the § 51.903(g) form, is item (2), \"IS created by \
    implied or express consent or agreement ..., if required under the laws of this state\", \
    satisfied when no consent is required and none was given?"
  assumed := "Yes: it is the opposite of the \"IS NOT\" item (2)."

theorem consentNotRequiredInForm_settled : Settled consentNotRequiredInForm := sorry

/-- `s901c2`. -/
def connectiveInC2 : OpenQuestion where
  sections := [(.GV, "51.901"), (.GV, "51.903")]
  question := "§ 51.901(c)(2) joins (A) not provided for by law, (B) not consented to, and (C) \
    not imposed by a court with \"or\". Is a lien presumed fraudulent when any one holds, or only \
    when it has none of the three bases, as the positive block of the § 51.903(g) form suggests?"
  assumed := "Any one of (A), (B), (C) raises the presumption, as the words say."

theorem connectiveInC2_settled : Settled connectiveInC2 := sorry

/-- `s903eCopies`. -/
def copyWhenLienUpheld : OpenQuestion where
  sections := [(.GV, "51.903")]
  question := "§ 51.903(e) sends the finding to the movant and to \"the person who filed the \
    fraudulent lien or claim\". Must the filer be sent a copy when the court finds the lien is \
    provided for by law?"
  assumed := "Yes: movant and filer are sent copies whatever the finding."

theorem copyWhenLienUpheld_settled : Settled copyWhenLienUpheld := sorry

/-- `s094aMayHear`. -/
def whichCounty : OpenQuestion where
  sections := [(.GV, "74.094")]
  question := "§ 74.094(a) lets a judge hear a matter pending in any district or statutory county \
    court \"in the county\". May a sitting judge of another county's court act under (a) without \
    an assignment?"
  assumed := "No: the county is that of the judge's own court; others act by assignment."

theorem whichCounty_settled : Settled whichCounty := sorry

/-- `s094aMayHear`. -/
def ownCourtJurisdiction : OpenQuestion where
  sections := [(.GV, "74.094"), (.GV, "74.121")]
  question := "May a statutory county court judge, under § 74.094(a), decide a district court \
    matter that the judge's own court would have no jurisdiction to hear?"
  assumed := "Yes: (a) asks nothing of the jurisdiction of the judge's own court."

theorem ownCourtJurisdiction_settled : Settled ownCourtJurisdiction := sorry

/-- `s035cComplies`. -/
def justificationCuresAll : OpenQuestion where
  sections := [(.GV, "2001.035"), (.GV, "2001.033")]
  question := "§ 2001.035(c) says an agency substantially complies with the requirements of \
    § 2001.033 if its reasoned justification shows the rule is a reasonable means to a \
    legitimate objective. Does that also excuse a missing certification or restatement of \
    authority under § 2001.033(a)(2)-(3)?"
  assumed := "Yes: (c) is read as sufficient for all of § 2001.033's requirements."

theorem justificationCuresAll_settled : Settled justificationCuresAll := sorry

/-- `s051_1`. -/
def tenthDayOnWeekend : OpenQuestion where
  sections := [(.GV, "2001.051"), (.GV, "311.014")]
  question := "When the tenth day after notice of a contested case hearing is a Saturday, Sunday \
    or legal holiday, does § 311.014(b) require the hearing to be later?"
  assumed := "No: a hearing on or after the tenth day satisfies § 2001.051(1)."

theorem tenthDayOnWeekend_settled : Settled tenthDayOnWeekend := sorry

end CaseLaw

end TxLaw.Rules.GV.ContestedCasesClerksAndCourtAdministration
