import TxLaw.Rules.Core

/-!
# Business and Commerce Code ch. 503A and § 503.001: consumer DNA testing and biometrics

**Chapter 503A** (HB 2545, 2023, in force 1 September 2023) governs
direct-to-consumer genetic testing companies: who is one, whom it covers, the
individual's property right in the sample and results, the company's duties,
the consents each use needs, the disclosures it may not make, and a civil
penalty of up to $2,500 a violation.

**§ 503.001** governs *biometric identifiers* captured for a commercial
purpose: a retina or iris scan, fingerprint, voiceprint, or record of hand or
face geometry. DNA is not on the list. Dated: HB 3186 (2009) added the
destruction rules, SB 1343 (2017) the voiceprint exemption, and HB 149 (2025),
in force 1 January 2026, added (b-1), the artificial intelligence exemptions
and (f). Earlier words were read from the enrolled bills in
`data/raw/session-laws/`. The exemptions of (e) take what they reach out of the
whole section: capture, disclosure (`mayDisclose`) and destruction (`destroyBy`).
HB 3186 § 2(b) gave identifiers already held until 1 October 2009. `destroyBy`
is the day the section names; `destroyByOn` carries it past a weekend or holiday
(Gov't Code § 311.014(b)).

**Where the text of ch. 503A gives two answers** (both stated as theorems; the
first is contestable, see `CaseLaw.specificPermissionControls`):

* § 503A.003 says test results "may not be disclosed to another person without
  the individual's express consent"; § 503A.007(a)(2) lets a company disclose
  genetic data to a law enforcement body on a warrant, with no consent.
* § 503A.006(a)(1)(A) requires separate express consent to disclose to anyone
  "other than the company's vendors and service providers"; § 503A.003 has no
  such exception for results.

**Marketing.** § 503A.006(a)(3) names marketing by the company on a person's
genetic data and marketing by a third party on the person's *ordering or
purchasing* a test. It does not name third-party marketing on the genetic data
itself; the block reaches that, and the company's own marketing on the data,
through (a)(1)(B) as a use for another purpose
(`CaseLaw.marketingIsSecondaryUse`).

**Not modelled.** § 503.001(c)(2)'s standard for storing and protecting an
identifier (reasonable care, at least as protective as for other confidential
information); "within a reasonable time" in (c)(3) and (c-1); Health and Safety
Code ch. 174 (the Texas Genomic Act of 2025: foreign-adversary sequencing
technology, storage and sale of genomic data); the content of the privacy
notices beyond their presence;
federal HIPAA and research rules the chapter borrows; Business and Commerce
Code ch. 541 (the Texas Data Privacy and Security Act), which also treats
genetic and biometric data as sensitive; any private remedy (the chapter names
none); whether a capture or use has a "commercial purpose". This is a reading
aid, not legal advice.
-/

namespace TxLaw.Rules.BC.GeneticTesting

def cites : List (Code × String) :=
  [(.BC, "503A.001"), (.BC, "503A.002"), (.BC, "503A.003"), (.BC, "503A.004"),
   (.BC, "503A.005"), (.BC, "503A.006"), (.BC, "503A.007"), (.BC, "503A.008"),
   (.BC, "503.001"), (.GV, "311.014")]

#guard citesExist cites

/-! ## 1. § 503A.001: the company and the data -/

/-- What § 503A.001(3) and § 503A.002(a) ask about a business. -/
structure Entity where
  /-- "offers genetic testing products or services directly to individuals as
  consumers of those products or services". (3)(A) -/
  offersTestingToConsumers : Bool := false
  /-- "collects, uses, or analyzes genetic data". (3)(B) -/
  handlesGeneticData : Bool := true
  /-- The data "results from a direct-to-consumer genetic testing product or
  service". (3)(B)(i) -/
  dataFromDtcProduct : Bool := false
  /-- "an individual rather than a health care provider provides" it to the
  entity. (3)(B)(ii) -/
  providedByIndividual : Bool := false
  /-- "offers its products or services to individuals who are residents of this
  state". § 503A.002(a)(1) -/
  offersToTexasResidents : Bool := false
  /-- The data "results from the company's [own] products or services".
  § 503A.002(a)(2)(A) -/
  dataFromOwnProducts : Bool := false
  /-- A Texas resident provided it, "rather than by or at the direction of a
  health care provider". § 503A.002(a)(2)(B) -/
  providedByTexasResident : Bool := false
  deriving DecidableEq, Repr

/-- § 503A.001(3): "Direct-to-consumer genetic testing company". -/
def dtcCompany (e : Entity) : Bool :=
  e.offersTestingToConsumers ||
    (e.handlesGeneticData && e.dataFromDtcProduct && e.providedByIndividual)

/-- § 503A.002(a)(1). -/
def a002a1 (e : Entity) : Bool := e.offersToTexasResidents

/-- § 503A.002(a)(2). -/
def a002a2 (e : Entity) : Bool :=
  e.handlesGeneticData && e.dataFromOwnProducts && e.providedByTexasResident

/-- What a company is doing when it collects, uses or analyzes, for the
exclusions of § 503A.002(b). -/
structure Activity where
  /-- "research, as defined by 45 C.F.R. Section 164.501". (b)(1) -/
  research : Bool := false
  /-- The research follows 45 C.F.R. Part 46, the ICH good clinical practice
  guidelines, or 21 C.F.R. Parts 50 and 56. (b)(1)(A)–(C) -/
  underHumanSubjectRules : Bool := false
  /-- The genetic data is protected health information collected by a HIPAA
  covered entity or business associate. (b)(2) -/
  hipaaPhi : Bool := false
  /-- The entity is an institution of higher education, public or private. (b)(3) -/
  institutionOfHigherEducation : Bool := false
  /-- The testing is offered "through a health care provider". (b)(4) -/
  throughHealthCareProvider : Bool := false
  /-- The collection, use or analysis is "by a health care provider". (b)(5) -/
  byHealthCareProvider : Bool := false
  deriving DecidableEq, Repr

/-- § 503A.002(b). -/
def excluded (a : Activity) : Bool :=
  (a.research && a.underHumanSubjectRules) || a.hipaaPhi ||
    a.institutionOfHigherEducation || a.throughHealthCareProvider || a.byHealthCareProvider

/-- Does ch. 503A apply to this company doing this? -/
def applies (e : Entity) (a : Activity) : Bool :=
  dtcCompany e && (a002a1 e || a002a2 e) && !excluded a

/-- An item of data, for § 503A.001(6). -/
structure Datum where
  /-- "data ... concerning an individual's genetic characteristics". -/
  concernsGeneticCharacteristics : Bool := false
  /-- Raw sequence data from the individual's extracted DNA. (6)(A)(i) -/
  rawSequence : Bool := false
  /-- Genotypic or phenotypic information from analyzing raw sequence data. (6)(A)(ii) -/
  fromSequenceAnalysis : Bool := false
  /-- Health information the individual self-reports to a company. (6)(A)(iii) -/
  selfReportedHealth : Bool := false
  /-- The company uses it "for scientific research or product development". (6)(A)(iii)(a) -/
  usedForResearchOrProducts : Bool := false
  /-- It is analyzed "in connection with the individual's raw sequence data". (6)(A)(iii)(b) -/
  analyzedWithSequence : Bool := false
  /-- "not reasonably linked to and ... cannot reasonably be used to infer
  information about an identifiable individual". (2), (6)(B) -/
  deidentified : Bool := false
  deriving DecidableEq, Repr

/-- § 503A.001(6): "Genetic data". The list in (6)(A) is introduced by
"includes", so data concerning genetic characteristics counts even when off it. -/
def geneticData (d : Datum) : Bool :=
  (d.concernsGeneticCharacteristics || d.rawSequence || d.fromSequenceAnalysis ||
    (d.selfReportedHealth && d.usedForResearchOrProducts && d.analyzedWithSequence))
  && !d.deidentified

/-- Deidentified data is never genetic data. (6)(B) -/
theorem deidentified_not_genetic (d : Datum) (h : d.deidentified = true) :
    geneticData d = false := by
  simp [geneticData, h]

/-- A lab to which residents upload another company's results reaches the
chapter only through (a)(1): (a)(2) asks that the data result from "the
company's products". -/
theorem uploaded_data_needs_offer (e : Entity) (a : Activity)
    (h : e.dataFromOwnProducts = false) (h' : e.offersToTexasResidents = false) :
    applies e a = false := by
  simp [applies, a002a1, a002a2, h, h']

/-! ## 2. §§ 503A.003 and 503A.006: consent -/

/-- The kinds of consent the chapter names. "Express consent" is "an
individual's affirmative response to a clear and meaningful notice regarding
the collection, use, or disclosure of genetic data for a specific purpose"
(§ 503A.001(5)). -/
structure Consent where
  express : Bool := false
  /-- A *separate* express consent for this activity. § 503A.006(a)(1) -/
  separate : Bool := false
  /-- Informed consent under 45 C.F.R. Part 46. § 503A.006(a)(2) -/
  informed : Bool := false
  /-- "written consent". § 503A.007(b) -/
  written : Bool := false
  deriving DecidableEq, Repr

/-- The activities § 503A.006 names, and two that (a)(3) and (b) do not treat as
marketing needing consent. A third party who gets data for research is taken not
to be one of the company's "vendors and service providers". -/
inductive Activity006 where
  /-- Transfer or disclosure of genetic data to the company's vendors and service providers. -/
  | discloseToVendor
  /-- Transfer or disclosure to any other person. (a)(1)(A) -/
  | discloseToOther
  /-- Use "for a purpose other than the primary purpose" of the product. (a)(1)(B) -/
  | secondaryUse
  /-- Keeping the biological sample after the initial testing service is done. (a)(1)(C) -/
  | retainSample
  /-- Transfer or disclosure to a third party for research. (a)(2)(A) -/
  | discloseForResearch
  /-- Transfer or disclosure to a third party for research under the company's
  control, for publication or generalizable knowledge. (a)(2)(B) -/
  | discloseForCompanyStudy
  /-- Marketing by the company based on the individual's genetic data. (a)(3)(A) -/
  | companyMarketingOnData
  /-- Marketing by a third party based on the ordering or purchasing of a test. (a)(3)(B) -/
  | thirdPartyMarketingOnPurchase
  /-- Marketing by a third party based on the genetic data itself: not named in
  (a)(3), but a use of the data for another purpose, (a)(1)(B). -/
  | thirdPartyMarketingOnData
  /-- Customized content or offers on the company's own site or app to a
  first-party customer: "marketing" does not include it. (b) -/
  | firstPartyContent
  deriving DecidableEq, Repr

/-- § 503A.006(a)(1): separate express consent. A disclosure to a third party for
research is also a disclosure to a person other than vendors; marketing on
genetic data is also a use for a purpose other than the primary one, (a)(1)(B)
(assumed: `CaseLaw.marketingIsSecondaryUse`). -/
def needsSeparateExpress : Activity006 → Bool
  | .discloseToOther | .secondaryUse | .retainSample
  | .discloseForResearch | .discloseForCompanyStudy
  | .companyMarketingOnData | .thirdPartyMarketingOnData => true
  | _ => false

/-- § 503A.006(a)(2): informed consent for research. -/
def needsInformed : Activity006 → Bool
  | .discloseForResearch | .discloseForCompanyStudy => true
  | _ => false

/-- § 503A.006(a)(3): express consent for marketing. -/
def needsExpressForMarketing : Activity006 → Bool
  | .companyMarketingOnData | .thirdPartyMarketingOnPurchase => true
  | _ => false

/-- Has the company what § 503A.006 requires for this activity? A separate
express consent is an express consent. -/
def consent006Met (x : Activity006) (c : Consent) : Bool :=
  (!needsSeparateExpress x || (c.express && c.separate)) &&
  (!needsInformed x || c.informed) &&
  (!needsExpressForMarketing x || c.express)

/-- Research disclosure needs both the separate express consent and informed consent. -/
theorem research_needs_both (c : Consent) (h : consent006Met .discloseForResearch c = true) :
    c.express = true ∧ c.separate = true ∧ c.informed = true := by
  simp [consent006Met, needsSeparateExpress, needsInformed, needsExpressForMarketing] at h
  exact ⟨h.1.1, h.1.2, h.2⟩

/-- Third-party marketing on the genetic data is not named in (a)(3), and still
needs the separate express consent of (a)(1). -/
theorem third_party_marketing_on_data_needs_a1 :
    needsExpressForMarketing .thirdPartyMarketingOnData = false ∧
      consent006Met .thirdPartyMarketingOnData {} = false ∧
      consent006Met .thirdPartyMarketingOnData { express := true, separate := true } = true := by
  decide

/-- § 503A.003: "The results of the genetic testing of an individual's DNA are
confidential and may not be disclosed to another person without the
individual's express consent." -/
def breaches003 (isTestResults : Bool) (c : Consent) : Bool := isTestResults && !c.express

/-! ## 3. § 503A.007: prohibited disclosures -/

/-- Who receives the data. -/
inductive Recipient where
  /-- "a law enforcement entity or other governmental body". (a) -/
  | government
  /-- "an entity that offers health insurance, life insurance, or long-term care
  insurance". (b)(1) -/
  | insurer
  /-- "an employer of the individual". (b)(2) -/
  | employer
  | vendor
  | otherPerson
  deriving DecidableEq, Repr

/-- One disclosure of an individual's genetic data. -/
structure Disclosure where
  recipient : Recipient
  consent : Consent := {}
  /-- "express written consent". (a)(1) -/
  expressWritten : Bool := false
  /-- "the entity or body obtains a warrant". (a)(2) -/
  warrant : Bool := false
  /-- It "complies with another valid legal process required by the company". (a)(2) -/
  otherLegalProcess : Bool := false
  /-- The data disclosed includes results of testing the individual's DNA. -/
  isTestResults : Bool := true
  deriving DecidableEq, Repr

/-- § 503A.007(a)–(b). "written consent" in (b) is met by written or express
written consent. -/
def prohibited007 (d : Disclosure) : Bool :=
  match d.recipient with
  | .government => !(d.expressWritten || d.warrant || d.otherLegalProcess)
  | .insurer | .employer => !(d.consent.written || d.expressWritten)
  | .vendor | .otherPerson => false

/-- **Two answers**, if a governmental body is "another person". A warrant and no
consent: § 503A.007(a)(2) allows the disclosure, § 503A.003 forbids disclosing
results "to another person" without express consent. The chapter's definition of
"person" (§ 503A.001(8)) lists no governmental body. -/
theorem warrant_two_answers :
    ∃ d : Disclosure, d.warrant = true ∧ prohibited007 d = false ∧
      breaches003 d.isTestResults d.consent = true :=
  ⟨{ recipient := .government, warrant := true }, rfl, rfl, rfl⟩

/-- **Two answers.** Disclosure to a vendor without consent: excepted from
§ 503A.006(a)(1)(A), forbidden for results by § 503A.003. -/
theorem vendor_two_answers :
    consent006Met .discloseToVendor {} = true ∧ breaches003 true {} = true := by decide

/-- No warrant exception lets an insurer or employer have the data: without a
writing the disclosure is prohibited whatever process is served. -/
theorem insurer_needs_writing (d : Disclosure) (h : d.recipient = .insurer)
    (w : d.consent.written = false) (e : d.expressWritten = false) :
    prohibited007 d = true := by
  simp [prohibited007, h, w, e]

/-- §§ 503A.003, 503A.006(a)(1)(A) and 503A.007 together, on the assumption of
`CaseLaw.specificPermissionControls`: § 503A.007(a) alone governs disclosures to
government; a vendor gets results only with express consent (§ 503A.003); anyone
else needs that and the separate express consent of § 503A.006(a)(1)(A), on top
of the writing § 503A.007(b) asks for an insurer or employer. -/
def unlawfulDisclosure (d : Disclosure) : Bool :=
  match d.recipient with
  | .government => prohibited007 d
  | .vendor => breaches003 d.isTestResults d.consent
  | .insurer | .employer | .otherPerson =>
    prohibited007 d || breaches003 d.isTestResults d.consent ||
      !consent006Met .discloseToOther d.consent

/-- A writing that satisfies § 503A.007(b) is not by itself the separate express
consent § 503A.006(a)(1)(A) asks to disclose to an insurer. -/
theorem written_consent_alone_not_enough :
    let d : Disclosure := { recipient := .insurer, consent := { written := true, express := true } }
    prohibited007 d = false ∧ unlawfulDisclosure d = true := by
  decide

/-! ## 4. §§ 503A.004, 503A.005 and 503A.008: duties and penalty -/

/-- What a company has in place. -/
structure Practices where
  /-- "a comprehensive security program". § 503A.005(a)(1) -/
  securityProgram : Bool := false
  /-- A public high-level privacy policy overview. (a)(2)(A) -/
  privacyOverview : Bool := false
  /-- A prominent privacy notice on collection, consent, use, access,
  disclosure, transfer, security, retention and deletion. (a)(2)(B) -/
  privacyNotice : Bool := false
  /-- Told each individual, before collecting, its use of the data, who has
  access to results, and how it may share the data. (b) -/
  priorInformation : Bool := false
  /-- A process to access the data. (c)(1) -/
  accessProcess : Bool := false
  /-- A process to delete the account and data. (c)(2) -/
  deleteProcess : Bool := false
  /-- A process to destroy the biological sample, or require it. (c)(3) -/
  destroyProcess : Bool := false
  /-- It holds deidentified data. § 503A.004(a) -/
  holdsDeidentified : Bool := false
  /-- Technical and administrative measures against re-association. § 503A.004(a)(1) -/
  noReassociationMeasures : Bool := false
  /-- A public commitment not to re-identify. § 503A.004(a)(2) -/
  publicCommitment : Bool := false
  /-- It shares deidentified data. § 503A.004(b) -/
  sharesDeidentified : Bool := false
  /-- A contract binding the recipient not to re-identify. § 503A.004(b) -/
  recipientContract : Bool := false
  deriving DecidableEq, Repr

/-- The duties of §§ 503A.004–503A.005 the company is not meeting. -/
def missingDuties (p : Practices) : List String :=
  [(p.securityProgram, "503A.005(a)(1) security program"),
   (p.privacyOverview, "503A.005(a)(2)(A) privacy policy overview"),
   (p.privacyNotice, "503A.005(a)(2)(B) privacy notice"),
   (p.priorInformation, "503A.005(b) information before collection, use or disclosure"),
   (p.accessProcess, "503A.005(c)(1) access to data"),
   (p.deleteProcess, "503A.005(c)(2) deletion of account and data"),
   (p.destroyProcess, "503A.005(c)(3) destruction of sample"),
   (!p.holdsDeidentified || p.noReassociationMeasures, "503A.004(a)(1) keep data deidentified"),
   (!p.holdsDeidentified || p.publicCommitment, "503A.004(a)(2) public commitment"),
   (!p.sharesDeidentified || p.recipientContract, "503A.004(b) contract with recipient")]
  |>.filterMap fun (met, name) => if met then none else some name

/-- § 503A.008(a): the most the State can recover for `violations` violations,
"not to exceed $2,500 for each". Attorney's fees and costs are extra (b). -/
def maxCivilPenalty (violations : Nat) : Cents := violations * 2_500_00

example : maxCivilPenalty 1 = 2_500_00 := by decide
example : maxCivilPenalty 1000 = 2_500_000_00 := by decide

/-! ## 5. § 503.001: biometric identifiers -/

/-- What might be captured. Only the first four are "biometric identifiers"
(§ 503.001(a)(2)). -/
inductive Identifier where
  | retinaOrIrisScan
  | fingerprint
  | voiceprint
  | handOrFaceGeometry
  | dnaSample
  | photograph
  deriving DecidableEq, Repr

/-- § 503.001(a)(2). -/
def biometric : Identifier → Bool
  | .retinaOrIrisScan | .fingerprint | .voiceprint | .handOrFaceGeometry => true
  | .dnaSample | .photograph => false

/-- DNA is not a "biometric identifier"; ch. 503A, not § 503.001, speaks to it. -/
theorem dna_not_biometric : biometric .dnaSample = false := rfl

/-- The versions of § 503.001 since the destruction rules. -/
inductive Version where
  /-- HB 3186 (2009). -/
  | v2009
  /-- SB 1343 (2017) added (e), financial institutions' voiceprints. -/
  | v2017
  /-- HB 149 (2025): (b-1), (e)(2)–(3), (f). -/
  | v2026
  deriving DecidableEq, Repr

/-- The day each version took effect. -/
def Version.since : Version → Day
  | .v2009 => date 2009 9 1
  | .v2017 => date 2017 9 1
  | .v2026 => date 2026 1 1

def Version.all : List Version := [.v2009, .v2017, .v2026]

/-- The version in force on `d`; `none` before 1 September 2009 (not modelled). -/
def versionOn (d : Day) : Option Version := inForceOn Version.since Version.all d

/-- What a person asserting an exemption under (e) is doing. -/
structure Use where
  /-- "voiceprint data retained by a financial institution or an affiliate". (e)(1) -/
  financialInstitutionVoiceprint : Bool := false
  /-- Developing, training, evaluating, disseminating or otherwise offering an
  AI model or system. (e)(2) -/
  aiTraining : Bool := false
  /-- A system "used or deployed for the purpose of uniquely identifying a
  specific individual". (e)(2) -/
  aiIdentifiesIndividual : Bool := false
  /-- AI developed or deployed to guard against fraud, security incidents or
  other illegal activity, to preserve a system's integrity, or to investigate
  or prosecute. (e)(3) -/
  aiSecurityPurpose : Bool := false
  deriving DecidableEq, Repr

/-- § 503.001(e) in version `v`. (e)(2) names "training, processing, or storage",
not capture; that it covers the capture is assumed
(`CaseLaw.captureForTrainingExempt`). -/
def exempt (v : Version) (u : Use) : Bool :=
  match v with
  | .v2009 => false
  | .v2017 => u.financialInstitutionVoiceprint
  | .v2026 => u.financialInstitutionVoiceprint ||
      (u.aiTraining && !u.aiIdentifiesIndividual) || u.aiSecurityPurpose

/-- A capture of something from a person. -/
structure Capture where
  identifier : Identifier
  /-- "for a commercial purpose". -/
  commercialPurpose : Bool
  /-- The capturer informed the individual before capturing. (b)(1) -/
  informedBefore : Bool := false
  /-- The capturer received the individual's consent. (b)(2) -/
  consented : Bool := false
  /-- The only "notice" is that an image or media with the identifier is on the
  Internet or another public source. (b-1) -/
  publiclyAvailableMedia : Bool := false
  /-- The individual made that media public. (b-1) -/
  postedByIndividual : Bool := false
  use : Use := {}
  deriving DecidableEq, Repr

/-- Does this capture violate § 503.001(b) under version `v`? Informing and
consent are facts about what the capturer did. Under (b-1) public media adds
nothing; see `CaseLaw.ownPostingIsNotConsent` for media the person posted. -/
def captureViolatesIn (v : Version) (c : Capture) : Bool :=
  biometric c.identifier && c.commercialPurpose &&
    !exempt v { c.use with
      financialInstitutionVoiceprint :=
        c.use.financialInstitutionVoiceprint && c.identifier == .voiceprint } &&
    !(c.informedBefore && c.consented)

/-- § 503.001(b) on the day of the capture. -/
def captureViolates (on_ : Day) (c : Capture) : Option Bool :=
  (versionOn on_).map (captureViolatesIn · c)

/-- A photograph found online gives no consent to take face geometry from it. -/
theorem scraped_face_geometry_violates (mine : Bool) :
    captureViolatesIn .v2026
      { identifier := .handOrFaceGeometry, commercialPurpose := true,
        publiclyAvailableMedia := true, postedByIndividual := mine } = true := by
  cases mine <;> rfl

/-- A person holding a biometric identifier, asked to pass it on. (c)(1) -/
structure Passing where
  /-- The identifier was "captured for a commercial purpose". -/
  capturedForCommercialPurpose : Bool := true
  /-- The individual "consents to the disclosure for identification purposes in
  the event of the individual's disappearance or death". (c)(1)(A) -/
  consentForDisappearanceOrDeath : Bool := false
  /-- Consent to the sale or disclosure for any other purpose. No exception. -/
  otherConsent : Bool := false
  /-- "completes a financial transaction that the individual requested or
  authorized". (c)(1)(B) -/
  completesTransaction : Bool := false
  /-- "required or permitted by a federal statute or by a state statute other
  than Chapter 552, Government Code". (c)(1)(C) -/
  statuteRequiresOrPermits : Bool := false
  /-- By or to a law enforcement agency, for a law enforcement purpose. (c)(1)(D) -/
  lawEnforcement : Bool := false
  /-- "in response to a warrant". (c)(1)(D) -/
  warrant : Bool := false
  /-- What (e) asks about the identifier and its holder. (e)(3) reaches "the
  development or deployment" of such a system, so `aiSecurityPurpose` is set
  only where the disclosure is part of it. -/
  use : Use := {}
  /-- The version of § 503.001 whose (e) applies. -/
  version : Version := .v2026
  deriving DecidableEq, Repr

/-- § 503.001(c)(1): may the possessor "sell, lease, or otherwise disclose"? (e)
takes what it reaches out of the section, this ban included. **A choice:**
(e)(2) names "training, processing, or storage", and a sale or disclosure is none
of them, so holding an identifier to train AI does not lift the ban
(`CaseLaw.disclosureDuringTraining`). -/
def mayDisclose (p : Passing) : Bool :=
  exempt p.version { p.use with aiTraining := false } ||
  !p.capturedForCommercialPurpose || p.consentForDisappearanceOrDeath ||
    p.completesTransaction || p.statuteRequiresOrPermits || (p.lawEnforcement && p.warrant)

/-- Consent to a sale is not an exception: only the consent (c)(1)(A) describes is. -/
theorem consent_does_not_permit_sale : mayDisclose { otherConsent := true } = false := rfl

/-- Handing police an identifier without a warrant is not excepted by (c)(1)(D). -/
theorem police_need_warrant : mayDisclose { lawEnforcement := true } = false := rfl

/-- A financial institution's voiceprints are outside the ban, (e)(1), from 2017;
AI training alone is not read to lift it. -/
example : mayDisclose { otherConsent := true, use := { financialInstitutionVoiceprint := true } }
      = true ∧
    mayDisclose { use := { financialInstitutionVoiceprint := true }, version := .v2009 } = false ∧
    mayDisclose { otherConsent := true, use := { aiTraining := true } } = false := by decide

/-- Why the identifier was collected, for the destruction deadline. -/
structure Retention where
  /-- The day "the purpose for collecting the identifier expires". (c)(3) -/
  purposeExpires : Option Day := none
  /-- Collected by an employer for security purposes, and the employment ended
  on this day: the purpose is *presumed* to expire then. (c-2) -/
  employmentEnded : Option Day := none
  /-- It is used with an instrument or document another law requires to be kept;
  the day that requirement ends. (c-1) applies only if this is longer than the
  period of (c)(3). -/
  documentNoLongerRequired : Option Day := none
  /-- What (e) asks about what the holder is doing with the identifier. For one
  that (f) reaches, this is the later commercial use. -/
  use : Use := {}
  /-- The version of § 503.001 whose (e) applies. -/
  version : Version := .v2026
  deriving Repr

/-- "The first anniversary" of a day. **A choice:** Core's `plusYears`, 12 months
a year (Gov't Code § 311.005(12)) ending as § 311.014(c) ends a count of months,
which § 311.002 applies to this code. So the anniversary of 29 February is
28 February. -/
def firstAnniversary (d : Day) : Day := plusYears d 1

/-- HB 3186 (2009) § 2(b): an identifier held before 1 September 2009 that the
Act requires to be destroyed is destroyed "on or before October 1, 2009"
(`data/raw/session-laws/81R/HB03186F.htm`). -/
def heldIdentifierDate : Day := date 2009 10 1

/-- The last day the section names to destroy the identifier under (c)(3), (c-1)
and (c-2), before any weekend or holiday (`destroyByOn`); it must also go "within
a reasonable time", which may be sooner. `none` while the purpose has not
expired, or where (e) takes the identifier out of the section. (c-1) replaces the
deadline only where the document must be kept for "a period longer than the
period prescribed by Subsection (c)(3)", which ends on the first anniversary of
the purpose's expiry. A day before 1 October 2009 becomes that day, HB 3186
§ 2(b): such a purpose expired before the Act took effect, and the identifier is
taken to have been held then. **A choice:** a later day stands
(`CaseLaw.heldIdentifierLaterAnniversary`). -/
def destroyBy (r : Retention) : Option Day :=
  if exempt r.version r.use then none else
  let expiry := match r.purposeExpires with | some d => some d | none => r.employmentEnded
  expiry.map fun e =>
    let due := match r.documentNoLongerRequired with
      | some d => if firstAnniversary e < d then firstAnniversary d else firstAnniversary e
      | none => firstAnniversary e
    if due < heldIdentifierDate then heldIdentifierDate else due

/-- `destroyBy` carried past a Saturday, Sunday or legal holiday, Gov't Code
§ 311.014(b). **A choice:** the time ending on the anniversary is a "period"
(`CaseLaw.destructionDeadlineRolls`). -/
def destroyByOn (holiday : Holidays) (r : Retention) : Option Day :=
  (destroyBy r).map fun d => d.rollPast fun x => isWeekend x || holiday x

example : destroyBy { employmentEnded := some (date 2024 6 30) } = some (date 2025 6 30) := by decide
/-- A document released before the (c)(3) deadline does not shorten it. -/
example : destroyBy
    { purposeExpires := some (date 2024 6 30), documentNoLongerRequired := some (date 2023 1 1) }
    = some (date 2025 6 30) := by decide
example : destroyBy
    { purposeExpires := some (date 2024 6 30), documentNoLongerRequired := some (date 2030 1 1) }
    = some (date 2031 1 1) := by decide
/-- (e): no deadline for a financial institution's voiceprints or in AI training. -/
example : destroyBy { purposeExpires := some (date 2024 6 30),
                      use := { financialInstitutionVoiceprint := true } } = none ∧
    destroyBy { purposeExpires := some (date 2024 6 30), use := { aiTraining := true } } = none := by
  decide
/-- HB 3186 § 2(b): a purpose that expired in January 2007. -/
example : destroyBy { purposeExpires := some (date 2007 1 15) } = some (date 2009 10 1) := by decide
/-- 1 March 2025 is a Saturday: Monday the 3rd. -/
example : destroyByOn noHolidays { purposeExpires := some (date 2024 3 1) }
    = some (date 2025 3 3) := by decide

/-- § 503.001(f) (2026): an identifier captured to train AI and later used
commercially outside (e) is subject to the possession and destruction rules and
the penalties. The capture-consent rule of (b) is not named. -/
def reachedByF (capturedToTrainAi laterCommercialUse : Bool) (u : Use) : Bool :=
  capturedToTrainAi && laterCommercialUse && !exempt .v2026 u

/-- § 503.001(d): "not more than $25,000 for each violation", recovered by the
attorney general. -/
def maxBiometricPenalty (violations : Nat) : Cents := violations * 25_000_00

/-! ## 6. Open questions -/

namespace CaseLaw

def specificPermissionControls : OpenQuestion where
  sections := [(.BC, "503A.003"), (.BC, "503A.007"), (.BC, "503A.006")]
  question := "May a genetic testing company disclose results to law enforcement on a warrant, \
    or to its vendors, without the express consent § 503A.003 requires to disclose results \
    \"to another person\"? (§ 503A.001(8)'s \"person\" lists no governmental body, so § 503A.003 \
    may not reach a disclosure to one at all.)"
  assumed := "To government on the terms of § 503A.007(a), the more specific rule; to vendors \
    only with express consent (`unlawfulDisclosure`)."

theorem specificPermissionControls_settled : Settled specificPermissionControls := sorry

def marketingIsSecondaryUse : OpenQuestion where
  sections := [(.BC, "503A.006")]
  question := "Is marketing on a person's genetic data a use \"for a purpose other than the \
    primary purpose\" of the testing product, so that § 503A.006(a)(1)(B) asks a separate \
    express consent, whether the company or a third party markets? And are the customized \
    offers that subsection (b) takes out of \"marketing\" such a use too?"
  assumed := "Marketing on the data is such a use (`needsSeparateExpress`); the first-party \
    content of (b) is not."

theorem marketingIsSecondaryUse_settled : Settled marketingIsSecondaryUse := sorry

def captureForTrainingExempt : OpenQuestion where
  sections := [(.BC, "503.001")]
  question := "§ 503.001(e)(2) exempts the \"training, processing, or storage\" of biometric \
    identifiers involved in AI, and does not say capture. Is capturing them to train AI exempt \
    from the notice and consent of (b)?"
  assumed := "Yes: (f) speaks of an identifier \"captured for the purpose of training\" and \
    brings it back only on later commercial use, and only for possession, destruction and \
    penalties (`exempt`)."

theorem captureForTrainingExempt_settled : Settled captureForTrainingExempt := sorry

def ownPostingIsNotConsent : OpenQuestion where
  sections := [(.BC, "503.001")]
  question := "§ 503.001(b-1) says public media is no notice or consent \"unless\" the \
    individual made it public. Does a person who posts their own photograph thereby consent to \
    capture of their face geometry?"
  assumed := "No: (b) still asks that the capturer inform the person before capturing and \
    receive consent."

theorem ownPostingIsNotConsent_settled : Settled ownPostingIsNotConsent := sorry

/-- `mayDisclose`. -/
def disclosureDuringTraining : OpenQuestion where
  sections := [(.BC, "503.001")]
  question := "§ 503.001(e)(2) exempts the \"training, processing, or storage\" of biometric \
    identifiers involved in AI. May a person holding identifiers for that purpose sell or \
    disclose them without an exception under (c)(1)?"
  assumed := "No: a sale or disclosure is not training, processing or storage."

theorem disclosureDuringTraining_settled : Settled disclosureDuringTraining := sorry

/-- `destroyBy`. -/
def heldIdentifierLaterAnniversary : OpenQuestion where
  sections := [(.BC, "503.001")]
  question := "H.B. 3186 (2009) § 2(b) says an identifier held before 1 September 2009 that \
    the Act requires to be destroyed is destroyed by 1 October 2009. Does that cut short the \
    time of § 503.001(c)(3) where the first anniversary of the purpose's expiry is later?"
  assumed := "No: it is not yet required to be destroyed, and the later day stands."

theorem heldIdentifierLaterAnniversary_settled : Settled heldIdentifierLaterAnniversary := sorry

/-- `destroyByOn`. -/
def destructionDeadlineRolls : OpenQuestion where
  sections := [(.BC, "503.001"), (.GV, "311.014")]
  question := "§ 503.001(c)(3) and (c-1) require destruction \"not later than the first \
    anniversary\". When that day is a weekend or holiday, does Gov't Code § 311.014(b) allow \
    the next business day?"
  assumed := "Yes (`destroyByOn`)."

def destructionDeadlineRolls_statute : StatuteAnswer destructionDeadlineRolls where
  citation := "Tex. Gov't Code § 311.014(b); Tex. Bus. & Com. Code § 503.001(c)(3), (c-1)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes, for the outer limit. 'Not later than the first anniversary' sets a period for an act, \
    and its last day is the anniversary. Chapter 311 applies to the Business & Commerce Code \
    (§ 311.002). The separate duty to destroy 'within a reasonable time' may still require \
    earlier destruction."
  changed := false

end CaseLaw

end TxLaw.Rules.BC.GeneticTesting
