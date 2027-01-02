import TxLaw.Rules.Core
import TxLaw.Rules.HS.Abortion

/-!
# Practicing medicine, physician discipline and practicing chiropractic

Occupations Code §§ 151.002, 164.051, 164.052 and 201.002, from the official
text, with the provisions they turn on.

**Modelled.**
* § 151.002(a)(2), (3), (5), (6), (6-b), (7), (8), (9), (12), (13), (14): the
  definitions that state a test.
* Around "practicing medicine": the license requirement (§ 155.001) and the
  exemptions (§§ 151.052, 151.0521).
* § 164.051(a)–(e): the grounds for refusing a license or disciplining, and
  where the board must act.
* § 164.052(a)(1)–(24), (b), (c), (d): the prohibited practices and how long the
  consent form is kept, with the list of § 164.053 that (a)(5) adopts, and the
  dates from which (a)(21), (23) and (24) reach conduct (S.B. 8 (2017) § 19(a);
  H.B. 1434 (2021) § 4; S.B. 14 (2023) § 6).
* § 201.002(a)(3), (4), (b), (c), with the exceptions of § 201.003 and the
  license requirement of § 201.301.

**Not modelled.** § 151.002(a)(1), (4), (6-a), (10), (11) and (b), which only say
what a word refers to; (a)(1)–(2) of § 201.002, which adopt Health and Safety
Code definitions (§§ 481.002, 483.001); the choice of sanction (§ 164.001,
including its mandatory action against a continuing threat); the mandatory
suspensions and revocations of §§ 164.055, 164.0552, 164.057, 164.0571 and
164.058; temporary suspension (§ 164.059); the separate drug-record duty of
§ 164.054; the board's duty to adopt consent forms (§ 164.052(c), first
sentence); telemedicine, nutritional advice and self-care (§§ 151.053, 151.054,
151.056); criminal penalties (chapter 165, subchapter M of chapter 201); the
older texts of § 164.052(a)(19)–(20) (before 1 January 2016), of
§ 201.002(b) (before 1 September 2017), of § 164.051 before H.B. 1998 (1
September 2023), and the definition of "medical emergency" that § 171.002 had
before 20 June 2025 (this file applies § 170A.002(b)(2) for every date).
Findings such as "unprofessional", "wilfully" or a violation of another
chapter are inputs. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.OC.MedicalPractice

open TxLaw.Rules.HS.Abortion (Judgment Judgments s170A002b2)

/-! ## § 151.002: definitions -/

/-! ### (a)(13): practicing medicine -/

/-- "the diagnosis, treatment, or offer to treat ... or the attempt to effect
cures". -/
inductive CareAct where
  | diagnosis | treatment | offerToTreat | attemptToCure | other
  deriving DecidableEq, Repr

/-- "a mental or physical disease or disorder or a physical deformity or
injury". "Physical" governs deformity and injury: a mental injury is not named. -/
inductive Ailment where
  | mentalDisease | physicalDisease | mentalDisorder | physicalDisorder
  | physicalDeformity | physicalInjury | other
  deriving DecidableEq, Repr

structure Service where
  act : CareAct
  ailment : Ailment
  /-- (A): "publicly professes to be a physician or surgeon". -/
  professesPhysician : Bool := false
  /-- (B): "directly or indirectly charges money or other compensation for
  those services". -/
  chargesCompensation : Bool := false
  deriving DecidableEq, Repr

/-- § 151.002(a)(13). "by any system or method": the method is not a fact this
asks for. -/
def practicingMedicine (s : Service) : Bool :=
  s.act != .other && s.ailment != .other && (s.professesPhysician || s.chargesCompensation)

#guard practicingMedicine { act := .diagnosis, ailment := .mentalDisorder, chargesCompensation := true }
#guard practicingMedicine { act := .offerToTreat, ailment := .physicalInjury, professesPhysician := true }
#guard !practicingMedicine { act := .treatment, ailment := .physicalDisease }
#guard !practicingMedicine { act := .other, ailment := .physicalDisease, chargesCompensation := true }

/-! ### (a)(12), (14): physician and surgery -/

/-- (a)(12): "a person licensed to practice medicine in this state". -/
def isPhysician (holdsTexasMedicalLicense : Bool) : Bool := holdsTexasMedicalLicense

/-- (a)(14): "Surgery" includes "surgical services, procedures, and operations"
and the procedures of the surgery section of the common procedure coding
system. "Includes": the two limbs add to each other. -/
def isSurgery (surgicalServiceOrOperation inCodingSurgerySection : Bool) : Bool :=
  surgicalServiceOrOperation || inCodingSurgerySection

#guard isPhysician true && !isPhysician false
#guard isSurgery false true && isSurgery true false && !isSurgery false false

/-! ### (a)(2): continuing threat to the public welfare -/

/-- "lack of competence, impaired status, or failure to care adequately for the
physician's patients". -/
inductive ThreatCause where
  | lackOfCompetence | impairedStatus | failureToCare | other
  deriving DecidableEq, Repr

/-- (A)–(E): who determines it. -/
inductive Determiner where
  | board
  /-- "a medical peer review committee in this state" -/
  | peerReviewCommitteeInState
  /-- "a physician licensed ... in this state or otherwise lawfully practicing
  medicine in this state" -/
  | physicianLawfullyPracticingHere
  | graduateMedicalPhysician
  | medicalStudent
  | other
  deriving DecidableEq, Repr

structure Threat where
  /-- "a real danger to the health of a physician's patients or to the public". -/
  realDangerToPatientsOrPublic : Bool
  /-- "from the acts or omissions of the physician". -/
  fromActsOrOmissions : Bool
  cause : ThreatCause
  determinedBy : Determiner
  deriving DecidableEq, Repr

/-- § 151.002(a)(2). -/
def continuingThreat (t : Threat) : Bool :=
  t.realDangerToPatientsOrPublic && t.fromActsOrOmissions && t.cause != .other &&
  t.determinedBy != .other

#guard continuingThreat ⟨true, true, .impairedStatus, .medicalStudent⟩
#guard !continuingThreat ⟨true, true, .other, .board⟩
#guard !continuingThreat ⟨false, true, .lackOfCompetence, .board⟩

/-! ### (a)(3): disciplinary order -/

/-- "an action taken under Section 164.001, 164.053, 164.058, or 164.101". -/
def disciplinaryOrderSections : List String := ["164.001", "164.053", "164.058", "164.101"]

def isDisciplinaryOrder (actionUnder : String) : Bool :=
  disciplinaryOrderSections.contains actionUnder

#guard isDisciplinaryOrder "164.001" && isDisciplinaryOrder "164.101"
#guard !isDisciplinaryOrder "164.057" && !isDisciplinaryOrder "164.059"

/-! ### (a)(5): health care entity -/

structure EntityFacts where
  /-- (A): "a hospital licensed under Chapter 241 or 577, Health and Safety Code". -/
  licensedHospital : Bool := false
  /-- (B)(i): "provides or pays for medical care or health care services". -/
  providesOrPaysForCare : Bool := false
  /-- (B)(ii), (C): "follows a formal peer review process to further quality
  medical care or health care". -/
  formalPeerReview : Bool := false
  /-- (C): "a professional society or association of physicians, or a committee
  of such a society or association". -/
  physicianSocietyOrItsCommittee : Bool := false
  /-- (D): "established by a professional society or association of physicians,
  hospitals, or both". -/
  establishedBySocieties : Bool := false
  /-- (D)(i). -/
  collectsAndVerifiesCredentials : Bool := false
  /-- (D)(ii): "acts as a health care facility's agent" under the federal Health
  Care Quality Improvement Act of 1986. -/
  facilityAgentUnderHcqia : Bool := false
  /-- (E): certified under chapter 848, Insurance Code. -/
  certifiedCollaborative : Bool := false
  deriving DecidableEq, Repr

/-- § 151.002(a)(5). -/
def healthCareEntity (e : EntityFacts) : Bool :=
  e.licensedHospital ||
  (e.providesOrPaysForCare && e.formalPeerReview) ||
  (e.physicianSocietyOrItsCommittee && e.formalPeerReview) ||
  (e.establishedBySocieties && e.collectsAndVerifiesCredentials && e.facilityAgentUnderHcqia) ||
  e.certifiedCollaborative

#guard healthCareEntity { licensedHospital := true }
#guard !healthCareEntity { providesOrPaysForCare := true }
#guard healthCareEntity { providesOrPaysForCare := true, formalPeerReview := true }
#guard !healthCareEntity { establishedBySocieties := true, collectsAndVerifiesCredentials := true }

/-! ### (a)(6): legally authorized representative -/

structure PatientState where
  minor : Bool := false
  /-- "adjudicated incompetent to manage the patient's personal affairs". -/
  adjudicatedIncompetent : Bool := false
  deceased : Bool := false
  deriving DecidableEq, Repr

inductive Relation where
  | parent
  | legalGuardian
  /-- (C): agent "under a durable power of attorney for health care". -/
  | healthCareAgent
  | attorneyAdLitem
  | guardianAdLitem
  | personalRepresentative
  | statutoryBeneficiary
  | attorneyRetainedByPatient
  /-- (G): an attorney retained "by another person listed by this subdivision". -/
  | attorneyRetainedBy (r : Relation)
  | other
  deriving DecidableEq, Repr

/-- § 151.002(a)(6). **A choice** for (G): the other person must be listed for
this patient, condition and all: an attorney hired by the parent of an adult is
not a representative through the parent (`CaseLaw.retainedByListedPerson`). -/
def representative (p : PatientState) : Relation → Bool
  | .parent => p.minor
  | .legalGuardian => p.minor || p.adjudicatedIncompetent
  | .healthCareAgent | .attorneyAdLitem | .guardianAdLitem => true
  | .personalRepresentative | .statutoryBeneficiary => p.deceased
  | .attorneyRetainedByPatient => true
  | .attorneyRetainedBy r => representative p r
  | .other => false

#guard representative { minor := true } .parent && !representative {} .parent
#guard representative { adjudicatedIncompetent := true } .legalGuardian
#guard representative { minor := true } (.attorneyRetainedBy .parent)
#guard !representative {} (.attorneyRetainedBy .parent)
#guard !representative {} .personalRepresentative

/-! ### (a)(6-b): maintenance of certification -/

inductive CertifyingBoard where
  /-- (A): American Board of Medical Specialties member board. -/
  | abmsMember
  /-- (B): American Osteopathic Association specialty member board. -/
  | aoaMember
  /-- (C): American Board of Oral and Maxillofacial Surgery. -/
  | oralMaxillofacial
  /-- (D): "any other certifying board that is recognized by the Texas Medical Board". -/
  | recognizedByTexasBoard
  | other
  deriving DecidableEq, Repr

/-- § 151.002(a)(6-b): "the satisfactory completion of periodic recertification
requirements that are required for a physician to maintain certification after
initial certification". -/
def maintenanceOfCertification (completedSatisfactorily requiredToMaintain : Bool)
    (initialFrom : CertifyingBoard) : Bool :=
  completedSatisfactorily && requiredToMaintain && initialFrom != .other

#guard maintenanceOfCertification true true .abmsMember
#guard !maintenanceOfCertification true true .other && !maintenanceOfCertification false true .aoaMember

/-! ### (a)(7), (8): medical peer review and its committee -/

/-- What is evaluated: the opening words and (A)–(F). -/
inductive ReviewSubject where
  /-- "medical and health care services, including ... the qualifications and
  professional conduct of ... practitioners and of patient care" -/
  | servicesQualificationsOrCare
  | complaintMerits
  | diagnosisAccuracy
  | qualityOfCare
  | reportToCommittee
  /-- "report made by a medical peer review committee to another committee or to
  the board as permitted or required by law" -/
  | reportByCommittee
  | implementingDuties
  | other
  deriving DecidableEq, Repr

/-- § 151.002(a)(7). -/
def medicalPeerReview (isEvaluation : Bool) (s : ReviewSubject) : Bool :=
  isEvaluation && s != .other

structure Committee where
  /-- "a committee of a health care entity, the governing board of a health care
  entity, or the medical staff of a health care entity". -/
  ofHealthCareEntity : Bool
  /-- "operates under written bylaws approved by the policy-making body or the
  governing board of the health care entity". -/
  approvedBylaws : Bool
  /-- "authorized to evaluate the quality of medical and health care services or
  the competence of physicians". -/
  authorizedToEvaluate : Bool
  /-- (B): the governing body of a public hospital, a hospital authority or a
  hospital district. -/
  publicGoverningBody : Bool := false
  /-- (B)(i): the body is evaluating a physician's competence or the quality of
  the services. -/
  evaluatingCompetenceOrQuality : Bool := false
  /-- (B)(ii): the discussion or record "specifically or necessarily" identifies
  "an individual patient or physician". -/
  identifiesPatientOrPhysician : Bool := false
  deriving DecidableEq, Repr

/-- § 151.002(a)(8). (B) includes a public governing body "but only" under (i)
and (ii). **Choices:** such a body does not qualify through the opening words
(`publicGoverningBodyOpeningWords`), and (B) does not ask it for written bylaws
(`publicGoverningBodyBylaws`). -/
def peerReviewCommittee (c : Committee) : Bool :=
  if c.publicGoverningBody then
    c.evaluatingCompetenceOrQuality && c.identifiesPatientOrPhysician
  else
    c.ofHealthCareEntity && c.approvedBylaws && c.authorizedToEvaluate

/-- (a)(8)(A): the term includes "an employee or agent of the committee ... and
any other person or organization that serves the committee". -/
def withinCommittee (c : Committee) (employeeAgentOrServes : Bool) : Bool :=
  peerReviewCommittee c && employeeAgentOrServes

#guard medicalPeerReview true .diagnosisAccuracy && !medicalPeerReview true .other
#guard peerReviewCommittee { ofHealthCareEntity := true, approvedBylaws := true, authorizedToEvaluate := true }
#guard !peerReviewCommittee { ofHealthCareEntity := true, approvedBylaws := false, authorizedToEvaluate := true }
#guard !peerReviewCommittee { ofHealthCareEntity := true, approvedBylaws := true, authorizedToEvaluate := true,
                              publicGoverningBody := true, evaluatingCompetenceOrQuality := true }
#guard !withinCommittee { ofHealthCareEntity := false, approvedBylaws := true, authorizedToEvaluate := true } true

/-! ### (a)(9): medical records -/

inductive RecordSubject where
  | history | diagnosis | treatment | prognosis | other
  deriving DecidableEq, Repr

/-- § 151.002(a)(9): "all records relating to the history, diagnosis, treatment,
or prognosis of a patient". -/
def medicalRecord (relatesTo : List RecordSubject) : Bool := relatesTo.any (· != .other)

#guard medicalRecord [.other, .prognosis] && !medicalRecord [.other] && !medicalRecord []

/-! ## Who may practice medicine: §§ 151.052, 151.0521, 155.001 -/

/-- A claimed exemption, with the facts it asks for. "Strictly" is whether the
person is "engaged strictly in the practice of" the named profession. -/
inductive Exemption where
  | dentist (strictly : Bool)
  | optometrist (strictly : Bool)
  /-- (a)(3): "a licensed chiropractor engaged strictly in the practice of
  chiropractic as defined by law". -/
  | chiropractor (strictly : Bool)
  /-- (a)(4): registered or licensed vocational nurse, strictly and "in
  accordance with" the law. -/
  | nurse (strictlyInAccordance : Bool)
  | podiatrist (strictly : Bool)
  | psychologist (strictly : Bool)
  | physicalTherapist (strictlyInAccordance : Bool)
  /-- (a)(8): commissioned or contract surgeon of the uniformed services or
  Public Health Service. -/
  | uniformedSurgeon (performingDuties privatePractice : Bool)
  /-- (a)(9). -/
  | emergencyAssistance (emergencyOrDisaster chargeMade : Bool)
  /-- (a)(10), and (b) for a resident, intern or fellow. -/
  | medicalStudent (approvedSchool supervisedAssignedDuties residentInternOrFellow : Bool)
  /-- (a)(11): a physician of another state here to consult. -/
  | consultant (legallyQualified consultingTexasPhysician maintainsOffice appointsPlace : Bool)
  /-- (a)(12). -/
  | boardDesignated
  /-- § 151.0521. -/
  | visitingTeamPhysician (employedOrDesignatedForEvent homeStateLicense onlyTeamAndVisitingFamily
      betweenArrivalAndDeparture : Bool)
  deriving DecidableEq, Repr

/-- §§ 151.052, 151.0521: is the condition of the exemption met? -/
def Exemption.applies : Exemption → Bool
  | .dentist s | .optometrist s | .chiropractor s | .nurse s | .podiatrist s
  | .psychologist s | .physicalTherapist s => s
  | .uniformedSurgeon duties priv => duties && !priv
  | .emergencyAssistance emergency charged => emergency && !charged
  | .medicalStudent school supervised resident => school && supervised && !resident
  -- "does not: (A) maintain an office ...; or (B) appoint a place": neither.
  | .consultant qualified consulting office place => qualified && consulting && !(office || place)
  | .boardDesignated => true
  | .visitingTeamPhysician e l o w => e && l && o && w

/-- § 155.001: "A person may not practice medicine in this state unless the
person holds a license issued under this subtitle." `otherActAuthorizes`: the
person's own licensing Act authorizes this very act, which the Supreme Court of
Texas held to be an exception for marriage and family therapists
(`otherActIsAnException_ruling`). -/
def unlicensedPractice (s : Service) (holdsTexasLicense : Bool) (claimed : Option Exemption)
    (otherActAuthorizes : Bool) : Bool :=
  practicingMedicine s && !holdsTexasLicense && !claimed.any Exemption.applies &&
  !otherActAuthorizes

#guard !(Exemption.consultant true true true false).applies
#guard !(Exemption.consultant true true false true).applies
#guard (Exemption.consultant true true false false).applies
#guard !(Exemption.emergencyAssistance true true).applies
#guard !(Exemption.medicalStudent true true true).applies
#guard unlicensedPractice { act := .treatment, ailment := .physicalDisease, chargesCompensation := true }
  false none false
#guard !unlicensedPractice { act := .treatment, ailment := .physicalDisease, chargesCompensation := true }
  false (some (.dentist true)) false

/-! ## § 164.053: unprofessional or dishonorable conduct -/

/-- (a)(3) with the exceptions of (c). -/
structure AbuserPrescription where
  /-- (A): "is known to be an abuser of narcotic drugs, controlled substances,
  or dangerous drugs". -/
  knownAbuser : Bool := false
  /-- (B): "the physician should have known was an abuser". -/
  shouldHaveKnown : Bool := false
  /-- When the prescription was written or the drug dispensed. -/
  day : Day
  /-- (c)(1): the physician is treating the person for "the person's use of
  narcotics". -/
  treatingNarcoticUse : Bool := false
  /-- (c)(1): the day "the physician notifies the board in writing of the name
  and address of the person". -/
  boardNotified : Option Day := none
  /-- (c)(2): treating "intractable pain under the Intractable Pain Treatment
  Act". -/
  treatingIntractablePain : Bool := false

/-- (c). **A choice:** "after the physician notifies the board" is a later day
than the notice (`CaseLaw.afterNotice`). -/
def AbuserPrescription.excepted (p : AbuserPrescription) : Bool :=
  (p.treatingNarcoticUse && p.boardNotified.any (fun n => n < p.day)) ||
  p.treatingIntractablePain

/-- (a)(1)–(9): the listed conduct. -/
inductive Listed where
  /-- (1), with (b): no complaint, indictment or conviction is needed;
  commission "while in the practice of medicine or under the guise of" it is
  sufficient proof. -/
  | unlawfulAct (violatesStateOrFederalLaw connectedWithPractice : Bool)
  /-- (2): drugs of chapter 481 or federal controlled substances. -/
  | drugRecords (scheduledDrug completeAndAccurate : Bool)
  | abuserPrescription (p : AbuserPrescription)
  /-- (4): "false or fictitious prescriptions" for dangerous drugs or controlled
  substances. -/
  | falsePrescription (falseOrFictitious dangerousOrControlled : Bool)
  /-- (5): "nontherapeutic in nature or nontherapeutic in the manner". -/
  | nontherapeutic (inNature inManner : Bool)
  /-- (6): "in a manner inconsistent with public health and welfare". -/
  | inconsistentDispensing (inconsistentWithPublicHealth dangerousOrControlled : Bool)
  /-- (7): violates § 311.0025, Health and Safety Code. -/
  | billingViolation
  /-- (8): "fails to supervise adequately". -/
  | inadequateSupervision
  /-- (9): delegation to one not qualified "by training, experience, or
  licensure". -/
  | delegation (personQualified knows reasonToKnow : Bool)

def Listed.met : Listed → Bool
  | .unlawfulAct unlawful connected => unlawful && connected
  | .drugRecords scheduled kept => scheduled && !kept
  | .abuserPrescription p => (p.knownAbuser || p.shouldHaveKnown) && !p.excepted
  | .falsePrescription fake drug => fake && drug
  | .nontherapeutic nature manner => nature || manner
  | .inconsistentDispensing inconsistent drug => inconsistent && drug
  | .billingViolation | .inadequateSupervision => true
  | .delegation qualified knows reason => !qualified && (knows || reason)

#guard (Listed.abuserPrescription { knownAbuser := true, day := date 2026 3 2 }).met
#guard (Listed.abuserPrescription
  { knownAbuser := true, day := date 2026 3 2, treatingNarcoticUse := true,
    boardNotified := some (date 2026 3 2) }).met
#guard !(Listed.abuserPrescription
  { knownAbuser := true, day := date 2026 3 2, treatingNarcoticUse := true,
    boardNotified := some (date 2026 3 1) }).met
#guard !(Listed.delegation false false false).met && (Listed.delegation false false true).met

/-! ## § 164.052: prohibited practices -/

/-- "A physician or an applicant for a license". -/
inductive Standing where
  | physician | applicant | other
  deriving DecidableEq, Repr

/-- (a)(16): the ways of taking part. -/
inductive AbortionRole where
  | performs | procures | aidsProcuring | attemptsPerformOrProcure | attemptsAid | none
  deriving DecidableEq, Repr

/-- (a)(21): performing, inducing, or attempting either. -/
inductive Doing where
  | performs | induces | attempts
  deriving DecidableEq, Repr

/-- (a)(21): the subchapters of chapter 171, Health and Safety Code. -/
inductive Subchapter where
  | c | f | g | other
  deriving DecidableEq, Repr

/-- (b)(1)–(3): what an examination's rules protect. -/
inductive ExamSafeguard where
  | materialsSecurity | testAdministration | accreditation
  deriving DecidableEq, Repr

inductive Conduct where
  /-- (1): a false or misleading statement, document or certificate in a license
  application. -/
  | falseApplication
  /-- (2): presents a license, certificate or diploma "illegally or fraudulently
  obtained". -/
  | presentsIllegalCredential
  /-- (3): "fraud or deception in taking or passing an examination". -/
  | examFraud
  /-- (4): intemperate use that, "in the board's opinion, could endanger a
  patient's life". -/
  | intemperateUse (boardOpinionCouldEndanger : Bool)
  /-- (5). -/
  | dishonorable (listed : List Listed)
      (unprofessionalOrDishonorable likelyDeceiveOrDefraud likelyInjure : Bool)
  /-- (6): an advertising statement "false, misleading, or deceptive". -/
  | advertising (isFalse misleading deceptive : Bool)
  /-- (7). -/
  | superiority (claimsSuperiority readilyVerifiable : Bool)
  /-- (8): buys, sells, barters, uses or offers, "in or incident to an
  application". **A choice:** those words limit every verb and every document
  (`CaseLaw.tradeOutsideApplication`). -/
  | tradesCredential (inOrIncidentToApplication : Bool)
  /-- (9): "alters, with fraudulent intent". -/
  | altersCredential (fraudulentIntent : Bool)
  /-- (10)(A)–(C). -/
  | usesBadCredential (fraudulentlyPurchasedOrIssued counterfeited materiallyAltered : Bool)
  /-- (11): impersonates or acts as proxy in a required examination. -/
  | examProxy
  /-- (12), with (b). -/
  | subvertsExam (subvertsOrAttempts : Bool) (violates : List ExamSafeguard)
      (prescribedByBoardRule : Bool)
  /-- (13): "impersonates a physician or permits another to use the person's
  license". -/
  | impersonationOrLending
  /-- (14): employs, directly or indirectly, a person whose license "has been
  suspended, canceled, or revoked". -/
  | employsSuspended (licenseSuspendedCanceledOrRevoked : Bool)
  /-- (15)(A)–(B). -/
  | associates (licenseSuspendedCanceledOrRevoked convictedUnlawfulPractice : Bool)
  /-- (16): "a criminal abortion". -/
  | criminalAbortion (role : AbortionRole) (criminal : Bool)
  /-- (17): aids or abets practice by one "not licensed to practice medicine by
  the board". -/
  | aidsUnlicensed (theyPracticeMedicine theyAreLicensed : Bool)
  /-- (18). -/
  | lateAbortion (viableChild thirdTrimester necessaryToPreventDeath childSevereBrainImpairment
      womanLikelySevereDamage : Bool)
  /-- (19): the emergency exception is the event's `emergency`. -/
  | minorAbortion (unemancipated writtenConsent courtOrder : Bool)
  /-- (20): "otherwise performs an abortion on an unemancipated minor in
  violation of Chapter 33, Family Code". -/
  | minorAbortionOtherwise (unemancipated violatesChapter33 : Bool)
  /-- (21). -/
  | prohibitedMethod (doing : Doing) (violates : Subchapter)
  /-- (22): in complying with §§ 166.045 and 166.046, Health and Safety Code. -/
  | directiveTransfer (complyingWithProcedures reasonableEffort wilful : Bool)
  /-- (23), with the four exceptions of § 167A.002(a), Health and Safety Code. -/
  | pelvicExam (anesthetizedOrUnconscious withinScheduledScope informedConsent
      necessaryForDiagnosisOrTreatment evidenceCollection : Bool)
  /-- (24): "in violation of Section 161.702, Health and Safety Code"; the
  exceptions of § 161.703 are part of that finding. -/
  | genderProcedure (performs violates161702 : Bool)

/-- Do the words of the paragraph of § 164.052(a) reach the facts? The dates
(`Conduct.reachedOn`) and Subsection (d) (`emergencyPerformance`) are separate. -/
def Conduct.met (standing : Standing) (emergency : Judgments) : Conduct → Bool
  | .falseApplication | .presentsIllegalCredential | .examFraud | .examProxy
  | .impersonationOrLending => true
  | .intemperateUse opinion => opinion
  -- "unprofessional or dishonorable conduct that is likely to deceive or
  -- defraud the public, as provided by Section 164.053, or injure the public".
  -- § 164.053(a) "includes conduct in which a physician". **A choice:** the
  -- list applies to a physician only; anyone else needs the findings
  -- (`CaseLaw.listAppliesToPhysicianOnly`).
  | .dishonorable listed bad deceive injure =>
      (standing == .physician && listed.any Listed.met) || (bad && (deceive || injure))
  | .advertising f m d => f || m || d
  | .superiority claims verifiable => claims && !verifiable
  | .tradesCredential incident => incident
  | .altersCredential intent => intent
  | .usesBadCredential bought fake altered => bought || fake || altered
  | .subvertsExam direct violates byRule => direct || (!violates.isEmpty && byRule)
  | .employsSuspended s => s
  | .associates s c => s || c
  | .criminalAbortion role criminal => role != .none && criminal
  | .aidsUnlicensed practice licensed => practice && !licensed
  | .lateAbortion viable third death brain woman =>
      viable && third && !(death || brain || woman)
  -- "without the written consent of ... or without a court order". **A
  -- choice:** either one is enough (`consentOrOrder`). "unless the abortion is
  -- necessary due to a medical emergency", § 171.002(3): § 170A.002(b)(2).
  | .minorAbortion unemancipated consent order =>
      unemancipated && !(consent || order) && !s170A002b2 emergency
  | .minorAbortionOtherwise unemancipated violates => unemancipated && violates
  | .prohibitedMethod _ sub => sub != .other
  | .directiveTransfer complying effort wilful => complying && !effort && wilful
  | .pelvicExam under scope consent necessary evidence =>
      under && !(scope || consent || necessary || evidence)
  | .genderProcedure performs violates => performs && violates

/-- The first day of conduct the paragraph reaches, for those added since 2013;
`none` for the rest. (21): subchapter C from 29 October 2013; F and G for an
abortion on or after 1 September 2017. (23): an examination on or after 1
September 2021. (24): conduct on or after 1 September 2023. -/
def Conduct.since : Conduct → Option Day
  | .prohibitedMethod _ .c => some (date 2013 10 29)
  | .prohibitedMethod _ .f | .prohibitedMethod _ .g => some (date 2017 9 1)
  | .pelvicExam .. => some (date 2021 9 1)
  | .genderProcedure .. => some (date 2023 9 1)
  | _ => none

def Conduct.reachedOn (c : Conduct) (d : Day) : Bool := c.since.all (fun s => s ≤ d)

/-- Is an abortion performed (not merely attempted or aided)? For (d). -/
def Conduct.performsAbortion : Conduct → Bool
  | .criminalAbortion .performs _ => true
  | .lateAbortion .. | .minorAbortion .. | .minorAbortionOtherwise .. => true
  | .prohibitedMethod .performs _ | .prohibitedMethod .induces _ => true
  | _ => false

structure Event where
  standing : Standing
  /-- When the conduct occurred. -/
  day : Day
  conduct : Conduct
  /-- The judgments reasonably prudent physicians could reach about the woman,
  where the conduct is an abortion (`TxLaw.Rules.HS.Abortion`). -/
  emergency : Judgments := []
  /-- The conduct charged is itself the performance of an abortion, whatever
  paragraph it is charged under (an (a)(5) or § 164.053 item, say). It need not be
  set where the constructor says so (`Conduct.performsAbortion`). -/
  performanceOfAbortion : Bool := false
  /-- The abortion was performed in response to, that is because of, the medical
  emergency. That the condition existed does not show it: a physician may not
  have known of it. -/
  performedInResponse : Bool := false

/-- § 164.052(d), S.B. 31, in force 20 June 2025. -/
def dSince : Day := date 2025 6 20

/-- (d): "the performance of an abortion in response to a medical emergency
described by Section 170A.002(b)(2)". The condition must be one (b)(2)
describes, and the abortion must have been performed "in response to" it, that
is because of it (`performedInResponse`). A condition that merely existed, such
as one the physician did not know of, is not something the abortion responded
to. The answer is recorded in `CaseLaw.inResponseToEmergency_statute`.
**A choice:** it is tested by the day of the abortion
(`emergencyBarByAbortionDate`). -/
def emergencyPerformance (e : Event) : Bool :=
  (e.conduct.performsAbortion || e.performanceOfAbortion) && s170A002b2 e.emergency &&
  e.performedInResponse && decide (dSince ≤ e.day)

/-- (d): "the board may not take action against a physician regarding" such a
performance. It is read to reach any action regarding that abortion, on any
ground (`emergencyBarEveryGround`); `holds` and `mustRevoke` apply it. -/
def boardBarred (e : Event) : Bool := e.standing == .physician && emergencyPerformance e

/-- § 164.052(a), (d): did the person commit a prohibited practice? "This section
may not be construed to prohibit" an emergency performance, whoever the person
is. -/
def prohibitedPractice (e : Event) : Bool :=
  e.standing != .other && e.conduct.reachedOn e.day &&
  e.conduct.met e.standing e.emergency && !emergencyPerformance e

/-- A condition (b)(2) of § 170A.002 describes: a risk of impairment, not death. -/
private def impairmentRisk : Judgment :=
  { physicalCondition := true, fromPregnancy := true, lifeThreatening := true,
    riskOfDeath := false, riskOfImpairment := true }

private def lateWithoutListedException : Conduct := .lateAbortion true true false false false

#guard prohibitedPractice ⟨.physician, date 2026 1 5, .superiority true false, [], false, false⟩
#guard !prohibitedPractice ⟨.physician, date 2026 1 5, .superiority true true, [], false, false⟩
#guard !prohibitedPractice ⟨.other, date 2026 1 5, .falseApplication, [], false, false⟩
#guard prohibitedPractice ⟨.applicant, date 2026 1 5, .dishonorable [] true false true, [], false, false⟩
#guard !prohibitedPractice ⟨.applicant, date 2026 1 5, .dishonorable [.billingViolation] false false false, [], false, false⟩
#guard !prohibitedPractice ⟨.physician, date 2023 8 31, .genderProcedure true true, [], false, false⟩
#guard prohibitedPractice ⟨.physician, date 2023 9 1, .genderProcedure true true, [], false, false⟩
#guard !prohibitedPractice ⟨.physician, date 2021 8 31, .pelvicExam true false false false false, [], false, false⟩
#guard prohibitedPractice ⟨.physician, date 2021 9 1, .pelvicExam true false false false false, [], false, false⟩
#guard !prohibitedPractice ⟨.physician, date 2022 1 1, .pelvicExam true false true false false, [], false, false⟩
#guard !prohibitedPractice ⟨.applicant, date 2026 1 5, lateWithoutListedException, [impairmentRisk], false, true⟩
#guard boardBarred ⟨.physician, date 2026 1 5, lateWithoutListedException, [impairmentRisk], false, true⟩
#guard !boardBarred ⟨.applicant, date 2026 1 5, lateWithoutListedException, [impairmentRisk], false, true⟩
#guard prohibitedPractice ⟨.physician, date 2025 6 19, lateWithoutListedException, [impairmentRisk], false, true⟩
#guard !prohibitedPractice ⟨.physician, date 2025 6 20, lateWithoutListedException, [impairmentRisk], false, true⟩
#guard prohibitedPractice ⟨.physician, date 2026 1 5, .minorAbortion true false false, [], false, false⟩
#guard !prohibitedPractice ⟨.physician, date 2026 1 5, .minorAbortion true false true, [], false, false⟩
#guard !prohibitedPractice ⟨.physician, date 2017 8 31, .prohibitedMethod .attempts .g, [], false, false⟩
-- (d), "in response to": the condition existed, but the abortion was not
-- performed because of it. The practice is prohibited and nothing is barred.
#guard prohibitedPractice
  ⟨.physician, date 2026 1 5, lateWithoutListedException, [impairmentRisk], false, false⟩
#guard !boardBarred
  ⟨.physician, date 2026 1 5, lateWithoutListedException, [impairmentRisk], false, false⟩
-- (d), first clause: the same emergency abortion charged under (a)(5).
#guard prohibitedPractice
  ⟨.physician, date 2026 1 5, .dishonorable [.nontherapeutic true false] false false false,
   [impairmentRisk], false, true⟩
#guard !prohibitedPractice
  ⟨.physician, date 2026 1 5, .dishonorable [.nontherapeutic true false] false false false,
   [impairmentRisk], true, true⟩

/-! ### § 164.052(c): keeping the consent form -/

/-- (c): "until the later of the fifth anniversary of the date of the minor's
majority or the seventh anniversary of the date the physician received or
created the documentation". -/
def retentionAnniversary (majority received : Day) : Day :=
  (plusYears majority 5).later (plusYears received 7)

/-- The last day the form must be kept. **A choice:** through the anniversary,
and on past a weekend or holiday (Gov't Code § 311.014(b), "the last day of any
period"). -/
def retainThrough (holiday : Holidays) (majority received : Day) : Day :=
  (retentionAnniversary majority received).rollPast (fun d => isWeekend d || holiday d)

def mustRetain (holiday : Holidays) (majority received d : Day) : Bool :=
  decide (d ≤ retainThrough holiday majority received)

#guard retentionAnniversary (date 2026 5 4) (date 2025 1 15) == date 2032 1 15
#guard retentionAnniversary (date 2029 5 4) (date 2025 1 15) == date 2034 5 4
-- 15 January 2033 is a Saturday.
#guard retainThrough noHolidays (date 2026 5 4) (date 2026 1 15) == date 2033 1 17
#guard mustRetain noHolidays (date 2026 5 4) (date 2025 1 15) (date 2032 1 15)
#guard !mustRetain noHolidays (date 2026 5 4) (date 2025 1 15) (date 2032 1 16)

/-! ## § 164.051: grounds for denial or disciplinary action -/

/-- (a)(2): how the case ended. -/
inductive CaseEnd where
  | convicted | deferredAdjudication | deferredDisposition | other
  deriving DecidableEq, Repr

structure Offense where
  outcome : CaseEnd
  grade : Grade
  moralTurpitude : Bool := false
  deriving DecidableEq, Repr

/-- (a)(2): "(A) a felony; or (B) a misdemeanor involving moral turpitude". -/
def Offense.ground (o : Offense) : Bool :=
  o.outcome != .other && (o.grade.isFelony || o.moralTurpitude)

/-- (a)(3): "either as a principal, accessory, or accomplice". -/
inductive PartyRole where
  | principal | accessory | accomplice
  deriving DecidableEq, Repr

/-- (a)(3): "commits or attempts to commit a direct or indirect violation of a
rule adopted under this subtitle". Every combination counts. -/
structure RuleViolation where
  attemptOnly : Bool := false
  indirect : Bool := false
  role : PartyRole := .principal
  deriving DecidableEq, Repr

/-- (a)(4)(A)–(D). -/
inductive Impairment where
  | illness | drunkenness | excessiveUseOfSubstance | mentalOrPhysicalCondition
  deriving DecidableEq, Repr

/-- (a)(7)(A): what the action was based on. -/
inductive ActionBasis where
  | unprofessionalConduct | professionalIncompetence | other
  deriving DecidableEq, Repr

/-- (a)(7). -/
structure PeerAction where
  /-- Removal, suspension or discipline by peers in a professional medical
  association or society. -/
  byAssociation : Bool := false
  /-- Discipline "by a licensed hospital or medical staff of a hospital". -/
  byHospital : Bool := false
  basis : ActionBasis
  /-- "that was likely to harm the public". -/
  likelyToHarmPublic : Bool
  /-- (B): "appropriate and reasonably supported by evidence submitted to the
  board". -/
  appropriateAndSupported : Bool
  deriving DecidableEq, Repr

/-- (a)(7), on the board's findings (A) and (B). **A choice:** "likely to harm
the public" qualifies conduct and incompetence alike (`likelyToHarmBoth`). -/
def PeerAction.ground (p : PeerAction) : Bool :=
  (p.byAssociation || p.byHospital) && p.basis != .other && p.likelyToHarmPublic &&
  p.appropriateAndSupported

/-- (a)(9): a license now held. -/
structure HeldElsewhere where
  /-- "subject to disciplinary action by another state". -/
  actionByAnotherState : Bool := false
  /-- "or subject to disciplinary action by the uniformed services". -/
  actionByUniformedServices : Bool := false
  /-- Acts "prohibited under Section 164.052 or ... similar to acts described by
  this subsection". -/
  actsProhibitedOrSimilar : Bool
  deriving DecidableEq, Repr

def HeldElsewhere.ground (h : HeldElsewhere) : Bool :=
  (h.actionByAnotherState || h.actionByUniformedServices) && h.actsProhibitedOrSimilar

/-- (d), (e): another state's license that has been revoked. -/
structure Revocation where
  revoked : Day
  /-- "for a reason that would be grounds for the board to revoke a license to
  practice medicine in this state". -/
  groundsForRevocationHere : Bool
  /-- The abortion, where the revocation is over nothing but its performance. -/
  performance : Option Event := none

inductive Ground where
  | prohibitedPractice | conviction | ruleViolation | unable | unsoundMind
  | unacceptableManner | peerAction | liabilityClaims | otherJurisdiction
  deriving DecidableEq, Repr

structure Record where
  standing : Standing
  /-- When the Texas license was issued, for a physician. -/
  texasLicensed : Option Day := none
  events : List Event := []
  offenses : List Offense := []
  /-- (a)(3). -/
  ruleViolation : Option RuleViolation := none
  /-- (a)(4): "is unable to practice medicine with reasonable skill and safety
  to patients because of". -/
  unableBecause : Option Impairment := none
  /-- (a)(5): "found by a court judgment to be of unsound mind". -/
  judgmentOfUnsoundMind : Bool := false
  /-- (a)(6): "fails to practice medicine in an acceptable professional manner". -/
  failsAcceptableManner : Bool := false
  peerActions : List PeerAction := []
  /-- (a)(8): "repeated or recurring". -/
  repeatedClaims : Bool := false
  /-- (a)(8): "meritorious health care liability claims". -/
  meritoriousClaims : Bool := false
  /-- (a)(8): "in the board's opinion evidence professional incompetence likely
  to injure the public". -/
  boardOpinionIncompetence : Bool := false
  heldElsewhere : Option HeldElsewhere := none
  revocations : List Revocation := []
  /-- For each ground of (a) whose facts here are nothing but the performance of
  abortions, one pair for each of those abortions: action on such a ground is
  action "regarding" them (§ 164.052(d)). The event describes the abortion; its
  paragraph need not be met. A ground that also rests on other conduct is not
  listed. -/
  concerns : List (Ground × Event) := []

/-- (d): "the applicant held a license to practice medicine in another state
that has been revoked" for such a reason. -/
def mustRefuse (r : Record) : Bool :=
  r.standing == .applicant && r.revocations.any (·.groundsForRevocationHere)

/-- (e): "while holding the license under this subtitle, held a license ... in
another state that has been revoked" for such a reason. **A choice:** the other
license overlaps the Texas one when it is revoked on a later day than the Texas
license issued (`overlapOfLicenses`). No date limits how old the revocation is
(`revocationBeforeSubsectionE`). Revoking over an emergency abortion is action
against a physician regarding it (§ 164.052(d), `boardBarred`). -/
def mustRevoke (r : Record) : Bool :=
  r.standing == .physician &&
  r.texasLicensed.any (fun issued =>
    r.revocations.any (fun v => v.groundsForRevocationHere && decide (issued < v.revoked) &&
      !v.performance.any boardBarred))

/-- (a)(1)–(9): are the words of the ground met? (9) is "except as provided by
Subsections (d) and (e)": those reach a license that has been revoked, and
`boardPower` asks them first, so their duty displaces the discretion of (a). -/
def groundMet (r : Record) : Ground → Bool
  | .prohibitedPractice => r.events.any prohibitedPractice
  | .conviction => r.offenses.any Offense.ground
  | .ruleViolation => r.ruleViolation.isSome
  | .unable => r.unableBecause.isSome
  | .unsoundMind => r.judgmentOfUnsoundMind
  | .unacceptableManner => r.failsAcceptableManner
  | .peerAction => r.peerActions.any PeerAction.ground
  | .liabilityClaims => r.repeatedClaims && r.meritoriousClaims && r.boardOpinionIncompetence
  | .otherJurisdiction => r.heldElsewhere.any HeldElsewhere.ground

/-- § 164.052(d): is action on this ground barred? It is when the ground rests on
abortions alone and every one of them is barred. Ground (1) is not asked here:
`prohibitedPractice` already leaves out an emergency performance, event by event,
and other events may still support it. -/
def groundBarred (r : Record) (g : Ground) : Bool :=
  g != .prohibitedPractice && r.concerns.any (fun c => c.1 == g) &&
  r.concerns.all (fun c => c.1 != g || boardBarred c.2)

/-- May the board act on the ground: its words are met and (d) does not bar it. -/
def holds (r : Record) (g : Ground) : Bool := groundMet r g && !groundBarred r g

def Ground.all : List Ground :=
  [.prohibitedPractice, .conviction, .ruleViolation, .unable, .unsoundMind,
   .unacceptableManner, .peerAction, .liabilityClaims, .otherJurisdiction]

/-- What § 164.051 leaves the board: it "shall refuse" (d), "shall revoke" (e),
"may" act on a ground of (a), or has none here. -/
inductive BoardPower where
  | shallRefuse | shallRevoke | may | none
  deriving DecidableEq, Repr

def boardPower (r : Record) : BoardPower :=
  if mustRefuse r then .shallRefuse
  else if mustRevoke r then .shallRevoke
  else if Ground.all.any (holds r) then .may
  else .none

/-- (b): action by an association, society or hospital medical staff under
(a)(7) "does not constitute state action". -/
def peerActionIsStateAction (_ : PeerAction) : Bool := false

/-- (c): a certified copy of another state's record "is conclusive evidence of
that action", for action described by (a)(9) or (d). It names neither (e) nor the
uniformed services (`certifiedCopyUnderE`). -/
inductive ProvedUnder where
  | a9AnotherState | a9UniformedServices | d | e
  deriving DecidableEq, Repr

def certifiedCopyConclusive (certifiedCopy : Bool) : ProvedUnder → Bool
  | .a9AnotherState | .d => certifiedCopy
  | .a9UniformedServices | .e => false

#guard (Offense.mk .deferredDisposition .classB true).ground
#guard !(Offense.mk .convicted .classA false).ground
#guard (Offense.mk .deferredAdjudication .stateJail false).ground
#guard !(Offense.mk .other .first true).ground
#guard (PeerAction.mk false true .professionalIncompetence true true).ground
#guard !(PeerAction.mk true false .unprofessionalConduct true false).ground
#guard boardPower { standing := .applicant, revocations := [⟨date 2019 3 1, true, none⟩] } == .shallRefuse
#guard boardPower { standing := .physician, texasLicensed := some (date 2015 1 1),
                    revocations := [⟨date 2024 3 1, true, none⟩] } == .shallRevoke
#guard boardPower { standing := .physician, texasLicensed := some (date 2025 1 1),
                    revocations := [⟨date 2024 3 1, true, none⟩] } == .none
#guard boardPower { standing := .physician, heldElsewhere := some ⟨true, false, true⟩ } == .may
#guard boardPower { standing := .physician } == .none
#guard boardPower
  { standing := .physician, ruleViolation := some { attemptOnly := true, role := .accomplice } } == .may
#guard certifiedCopyConclusive true .d && !certifiedCopyConclusive true .e

private def emergencyLate : Event :=
  ⟨.physician, date 2026 1 5, lateWithoutListedException, [impairmentRisk], false, true⟩

#guard boardPower
  { standing := .physician, events := [emergencyLate], ruleViolation := some {},
    concerns := [(.ruleViolation, emergencyLate)] } == .none
#guard boardPower
  { standing := .physician, failsAcceptableManner := true,
    concerns := [(.unacceptableManner, emergencyLate)] } == .none
-- A rule violation that is not about the abortion is not barred.
#guard boardPower
  { standing := .physician, events := [emergencyLate], ruleViolation := some {} } == .may
#guard boardPower
  { standing := .physician, texasLicensed := some (date 2015 1 1),
    revocations := [⟨date 2026 3 1, true, some emergencyLate⟩] } == .none
-- A ground resting also on an abortion that (d) does not protect is not barred.
#guard boardPower
  { standing := .physician, failsAcceptableManner := true,
    concerns := [(.unacceptableManner, emergencyLate),
                 (.unacceptableManner, { emergencyLate with emergency := [] })] } == .may

/-! ## § 201.002: practice of chiropractic -/

/-- (c)(2): what is prescribed. A "dangerous drug" (§ 483.001, Health and Safety
Code) includes some devices. -/
inductive Prescribed where
  | controlledSubstance | dangerousDrug | otherPrescriptionDrug | nonPrescription
  deriving DecidableEq, Repr

structure Procedure where
  /-- (b)(1): "to diagnose, analyze, examine, or evaluate the biomechanical
  condition of the spine and musculoskeletal system". -/
  evaluatesBiomechanics : Bool := false
  /-- (b)(2): "to improve the subluxation complex or the biomechanics of the
  musculoskeletal system", adjustment and manipulation included. -/
  improvesBiomechanics : Bool := false
  /-- (a)(3): "making an incision into any tissue, cavity, or organ by any person
  or implement". -/
  makesIncision : Bool := false
  /-- (a)(3): "the use of a needle for the purpose of drawing blood for
  diagnostic testing". -/
  needleBloodDraw : Bool := false
  /-- (a)(4): described in the surgery section of the common procedure coding
  system. -/
  inCodingSurgerySection : Bool := false
  /-- (a)(3), (4) say "includes": incisive or surgical in the ordinary sense,
  though neither of the ways they name. -/
  otherwiseIncisiveOrSurgical : Bool := false
  prescribes : Option Prescribed := none
  /-- (c)(3): "x-ray therapy or therapy that exposes the body to radioactive
  materials". Diagnostic x-ray is not this. -/
  radiationTherapy : Bool := false
  deriving DecidableEq, Repr

/-- (a)(3), (4): an "incisive or surgical procedure". **A choice:** the carve-out
for a blood-draw needle holds even for a procedure the coding system lists as
surgery (`needleDrawInSurgerySection`). -/
def incisiveOrSurgical (p : Procedure) : Bool :=
  !p.needleBloodDraw &&
    (p.makesIncision || p.inCodingSurgerySection || p.otherwiseIncisiveOrSurgical)

/-- (c)(1)–(3): "The practice of chiropractic does not include". -/
def excluded (p : Procedure) : Bool :=
  incisiveOrSurgical p || p.prescribes.any (· != .nonPrescription) || p.radiationTherapy

/-- An act within the practice of chiropractic: one of the kinds of (b)(1) or
(2), and not one (c) takes out. -/
def withinChiropractic (p : Procedure) : Bool :=
  (p.evaluatesBiomechanics || p.improvesBiomechanics) && !excluded p

structure ChiropracticFacts where
  procedures : List Procedure := []
  /-- (b)(3): "represents to the public that the person is a chiropractor". -/
  representsAsChiropractor : Bool := false
  /-- (b)(4): uses "chiropractor," "chiropractic," "doctor of chiropractic,"
  "D.C.," or a derivative "in connection with the person's name". -/
  titleWithName : Bool := false
  /-- § 201.003(a)(1) reaches more: the term used in connection with the
  person's "name or practice". -/
  titleWithPractice : Bool := false
  deriving DecidableEq, Repr

/-- § 201.002(b): "if the person" does any of (1)–(4). -/
def practicesChiropractic (f : ChiropracticFacts) : Bool :=
  f.procedures.any withinChiropractic || f.representsAsChiropractor || f.titleWithName

/-- § 201.003(a): the credentials it lists. -/
inductive OtherCredential where
  | registeredNurse | vocationalNurse | spinalScreener | physicalTherapist | massageTherapist
  deriving DecidableEq, Repr

/-- § 201.003(a): the chapter "does not apply" to a listed person who neither
holds out as a chiropractor nor uses the terms, and practices "strictly within"
the person's own license. -/
def chapterExcepts (_ : OtherCredential) (f : ChiropracticFacts) (strictlyWithinOwnLicense : Bool) :
    Bool :=
  !(f.representsAsChiropractor || f.titleWithName || f.titleWithPractice) && strictlyWithinOwnLicense

/-- § 201.003(c): a student of a chiropractic college in this state, in clinical
practice that is (1) part of the curriculum and (2) supervised by a licensed
chiropractor or physician. "This section does not affect or prevent" that
practice. -/
structure Student where
  enrolledInTexasCollege : Bool
  partOfCurriculum : Bool
  supervisedByChiropractorOrPhysician : Bool
  deriving DecidableEq, Repr

def Student.protected (s : Student) : Bool :=
  s.enrolledInTexasCollege && s.partOfCurriculum && s.supervisedByChiropractorOrPhysician

/-- § 201.301: "A person may not practice chiropractic unless the person holds a
license issued by the board", with § 201.003. (b) "does not limit or affect the
rights and powers of a physician ... to practice medicine"; **a choice:** that
covers a physician's procedures, not holding out as a chiropractor
(`physicianUsingTitle`). **A choice:** (c) saves a student's clinical practice
from the license requirement, and no more: not holding out or using the title
(`studentSaving`). -/
def unlicensedChiropractic (f : ChiropracticFacts) (licensedChiropractor licensedPhysician : Bool)
    (other : Option (OtherCredential × Bool)) (student : Option Student) : Bool :=
  practicesChiropractic f && !licensedChiropractor &&
  !(other.any fun o => chapterExcepts o.1 f o.2) &&
  !((student.any Student.protected || licensedPhysician) &&
    !(f.representsAsChiropractor || f.titleWithName))

/-- § 151.052(a)(3): "strictly in the practice of chiropractic": every act done
is within it. -/
def strictlyChiropractic (done : List Procedure) : Bool := done.all withinChiropractic

private def adjustment : Procedure := { improvesBiomechanics := true }
private def anesthesiaManipulation : Procedure :=
  { improvesBiomechanics := true, inCodingSurgerySection := true }

#guard withinChiropractic adjustment
#guard !withinChiropractic anesthesiaManipulation
#guard !withinChiropractic { improvesBiomechanics := true, otherwiseIncisiveOrSurgical := true }
#guard !withinChiropractic { evaluatesBiomechanics := true, makesIncision := true }
#guard withinChiropractic { evaluatesBiomechanics := true, needleBloodDraw := true, makesIncision := true }
#guard !withinChiropractic { improvesBiomechanics := true, prescribes := some .dangerousDrug }
#guard withinChiropractic { improvesBiomechanics := true, prescribes := some .nonPrescription }
#guard !withinChiropractic { improvesBiomechanics := true, radiationTherapy := true }
#guard practicesChiropractic { titleWithName := true }
#guard !practicesChiropractic { titleWithPractice := true }
#guard unlicensedChiropractic { procedures := [adjustment] } false false none none
#guard !unlicensedChiropractic { procedures := [adjustment] } false false (some (.massageTherapist, true)) none
#guard !unlicensedChiropractic { procedures := [adjustment] } false true none none
#guard unlicensedChiropractic { titleWithName := true } false true none none
#guard !unlicensedChiropractic { procedures := [adjustment] } false false none (some ⟨true, true, true⟩)
#guard unlicensedChiropractic { procedures := [adjustment] } false false none (some ⟨true, false, true⟩)
#guard unlicensedChiropractic { representsAsChiropractor := true, titleWithName := true } false false none
  (some ⟨true, true, true⟩)

def cites : List (Code × String) :=
  [(.OC, "151.002"), (.OC, "151.052"), (.OC, "151.0521"), (.OC, "151.053"), (.OC, "151.054"),
   (.OC, "151.056"), (.OC, "155.001"),
   (.OC, "164.001"), (.OC, "164.002"), (.OC, "164.051"), (.OC, "164.052"), (.OC, "164.053"),
   (.OC, "164.054"), (.OC, "164.055"), (.OC, "164.0552"), (.OC, "164.057"), (.OC, "164.0571"), (.OC, "164.058"),
   (.OC, "164.059"), (.OC, "164.101"), (.OC, "201.002"), (.OC, "201.003"), (.OC, "201.301"),
   (.HS, "161.702"), (.HS, "161.703"), (.HS, "166.045"), (.HS, "166.046"), (.HS, "167A.002"),
   (.HS, "170A.002"), (.HS, "171.002"), (.HS, "481.002"), (.HS, "483.001"),
   (.FA, "33.003"), (.FA, "33.004"), (.GV, "311.014")]

#guard citesExist cites

/-! ## What the text guarantees -/

/-- **A healer who neither claims to be a physician nor is paid does not
practice medicine**, whatever is treated and however. -/
theorem free_and_unprofessed (s : Service) (h₁ : s.professesPhysician = false)
    (h₂ : s.chargesCompensation = false) : practicingMedicine s = false := by
  simp [practicingMedicine, h₁, h₂]

/-- **Listed conduct needs no separate finding** of likely deception or injury. -/
theorem listed_conduct_suffices (l : Listed) (h : l.met = true) (bad deceive injure : Bool)
    (d : Day) : prohibitedPractice
      ⟨.physician, d, .dishonorable [l] bad deceive injure, [], false, false⟩ = true := by
  simp [prohibitedPractice, Conduct.reachedOn, Conduct.since, Conduct.met, emergencyPerformance,
    Conduct.performsAbortion, h]

/-- **Treating intractable pain takes the prescription off the list**; it can
still be dishonorable conduct on findings. -/
theorem pain_exception_removes_listed_route (p : AbuserPrescription)
    (h : p.treatingIntractablePain = true) :
    (Listed.abuserPrescription p).met = false := by
  simp [Listed.met, AbuserPrescription.excepted, h]

example : prohibitedPractice ⟨.physician, date 2026 1 5, .dishonorable
    [.abuserPrescription { knownAbuser := true, day := date 2026 1 5, treatingIntractablePain := true }]
    true false true, [], false, false⟩ = true := by decide

/-- **A prohibited practice lets the board act** under § 164.051(a)(1). -/
theorem practice_is_a_ground (r : Record) (e : Event) (he : e ∈ r.events)
    (h : prohibitedPractice e = true) : boardPower r ≠ .none := by
  have m : groundMet r .prohibitedPractice = true := by
    simp only [groundMet, List.any_eq_true]; exact ⟨e, he, h⟩
  have g : holds r .prohibitedPractice = true := by simp [holds, groundBarred, m]
  have a : Ground.all.any (holds r) = true := by
    simp only [List.any_eq_true]; exact ⟨.prohibitedPractice, by decide, g⟩
  unfold boardPower
  cases mustRefuse r <;> cases mustRevoke r <;> simp [a]

/-- **An applicant revoked elsewhere for a revocable reason is never left to
discretion.** -/
theorem revoked_applicant_refused (r : Record) (h₁ : r.standing = .applicant) (v : Revocation)
    (hv : v ∈ r.revocations) (hg : v.groundsForRevocationHere = true) :
    boardPower r = .shallRefuse := by
  have : mustRefuse r = true := by
    simp only [mustRefuse, h₁, beq_self_eq_true, Bool.true_and, List.any_eq_true]
    exact ⟨v, hv, hg⟩
  simp [boardPower, this]

/-- **The late-abortion paragraph and (d) answer differently.** A risk of
impairment is none of (18)(A)–(C), so the paragraph's words are met, yet where
the abortion was performed in response to it, under (d) there is no prohibited
practice and the board may not act. -/
theorem late_abortion_two_answers :
    lateWithoutListedException.met .physician [impairmentRisk] = true ∧
    prohibitedPractice
      ⟨.physician, date 2026 1 5, lateWithoutListedException, [impairmentRisk], false, true⟩ = false ∧
    boardBarred
      ⟨.physician, date 2026 1 5, lateWithoutListedException, [impairmentRisk], false, true⟩ = true := by
  decide

/-- **An emergency performance is never a prohibited practice**, whatever
paragraph it is charged under. -/
theorem emergency_never_prohibited (e : Event) (h : emergencyPerformance e = true) :
    prohibitedPractice e = false := by
  simp [prohibitedPractice, h]

/-- **A ground that is only about barred abortions supports no action**, as (d)
is read here. -/
theorem barred_ground_does_not_hold (r : Record) (g : Ground) (e : Event)
    (hg : g ≠ .prohibitedPractice) (hc : (g, e) ∈ r.concerns)
    (hb : ∀ e', (g, e') ∈ r.concerns → boardBarred e' = true) : holds r g = false := by
  have : groundBarred r g = true := by
    simp only [groundBarred, Bool.and_eq_true, bne_iff_ne, List.any_eq_true, List.all_eq_true]
    refine ⟨⟨hg, (g, e), hc, by simp⟩, ?_⟩
    rintro ⟨g', e'⟩ hm
    by_cases h : g' = g
    · subst h; simp [hb e' hm]
    · simp [h]
  simp [holds, this]

/-- **The student saving is no license to use the title.** Without a license,
using it with one's name is unlicensed practice, student or not. -/
theorem title_needs_license (f : ChiropracticFacts) (h : f.titleWithName = true)
    (physician : Bool) (s : Option Student) :
    unlicensedChiropractic f false physician none s = true := by
  simp [unlicensedChiropractic, practicesChiropractic, h]

/-- **Holding out is enough to practice chiropractic**, but does not bring
surgery within it. -/
theorem title_does_not_widen_scope :
    practicesChiropractic { representsAsChiropractor := true, procedures := [anesthesiaManipulation] } = true ∧
    withinChiropractic anesthesiaManipulation = false := by decide

/-- **Nothing that makes an incision is chiropractic**, the blood-draw needle
apart. -/
theorem incision_is_not_chiropractic (p : Procedure) (h₁ : p.makesIncision = true)
    (h₂ : p.needleBloodDraw = false) : withinChiropractic p = false := by
  simp [withinChiropractic, excluded, incisiveOrSurgical, h₁, h₂]

/-- **The two name tests differ.** A massage therapist who uses "chiropractic"
for the practice but not with a name loses the exception of § 201.003(a), yet
does not meet § 201.002(b)(4). -/
theorem title_with_practice_only :
    chapterExcepts .massageTherapist { titleWithPractice := true } true = false ∧
    practicesChiropractic { titleWithPractice := true } = false := by decide

/-- **A chiropractor who steps outside chiropractic and charges for treating a
disease practices medicine without a license.** -/
theorem chiropractor_outside_scope :
    unlicensedPractice { act := .treatment, ailment := .physicalDisorder, chargesCompensation := true }
      false (some (.chiropractor (strictlyChiropractic [anesthesiaManipulation]))) false = true ∧
    unlicensedPractice { act := .treatment, ailment := .physicalDisorder, chargesCompensation := true }
      false (some (.chiropractor (strictlyChiropractic [adjustment]))) false = false := by
  decide

/-! ## Questions the text leaves open -/

namespace CaseLaw

/-- `unlicensedPractice`. -/
def otherActIsAnException : OpenQuestion where
  sections := [(.OC, "151.002"), (.OC, "155.001"), (.OC, "151.052")]
  question := "A diagnosis for pay is 'practicing medicine' under § 151.002(a)(13), and § 151.052 \
    does not list every licensed profession. Is an act that a person's own licensing Act authorizes \
    nonetheless unlicensed practice of medicine under § 155.001?"
  assumed := "No: an act the person's licensing Act authorizes is excepted from the prohibition."

def otherActIsAnException_ruling : Ruling otherActIsAnException where
  citation := "Tex. State Bd. of Exam'rs of Marriage & Family Therapists v. Tex. Med. Ass'n, \
    511 S.W.3d 28 (Tex. 2017)"
  opinion := 5286492
  court := .highest
  words := "we conclude that the Therapists Act provides a limited exception to the Medical \
    Practice Act’s prohibitions. In light of that exception, the Acts do not conflict"
  holding := "A marriage and family therapist's diagnostic assessment, authorized by the \
    therapists' own Act, is not prohibited by the Medical Practice Act (upholding a rule \
    against a challenge to its validity). Applying this to another licensing Act is this \
    file's extension."
  changed := false
  currency := "Decided 24 February 2017. § 151.002(a)(13) and § 155.001 have not changed since \
    (the later 2017 amendment of § 151.002 added subdivision (6-b)). The opinion rests on the \
    text of chapter 502, which this file does not read; whether another Act authorizes a given act \
    is an input."

/-- `PeerAction.ground`. -/
def likelyToHarmBoth : OpenQuestion where
  sections := [(.OC, "164.051")]
  question := "In § 164.051(a)(7)(A), 'based on unprofessional conduct or professional incompetence \
    that was likely to harm the public': must unprofessional conduct also have been likely to harm \
    the public, or only incompetence?"
  assumed := "Both must."

theorem likelyToHarmBoth_settled : Settled likelyToHarmBoth := sorry

/-- `Conduct.met`, (a)(19). -/
def consentOrOrder : OpenQuestion where
  sections := [(.OC, "164.052"), (.FA, "33.003")]
  question := "§ 164.052(a)(19) names an abortion 'without the written consent of' a parent, \
    conservator or guardian 'or without a court order'. Is it prohibited only when both are \
    lacking, or whenever either is?"
  assumed := "Only when both are lacking: consent or an order suffices."

def consentOrOrder_statute : StatuteAnswer consentOrOrder where
  citation := "Tex. Fam. Code § 33.003(i-3); Tex. Occ. Code § 164.052(a)(19)"
  code := .FA
  sect := "33.003"
  words := "The court shall enter an order authorizing the minor to consent to the performance of the \
    abortion without notification to and consent of a parent, managing conservator, or \
    guardian"
  holding := "§ 164.052(a)(19) refers to a court order 'as provided by Section 33.003 or 33.004, Family \
    Code'. That order authorizes the minor to consent without a parent's consent, so requiring \
    both would defeat it. For (a)(19), either the written consent or an order suffices; other \
    requirements of Family Code chapter 33 are separate."
  changed := false

/-- `boardBarred`: other grounds. -/
def emergencyBarEveryGround : OpenQuestion where
  sections := [(.OC, "164.052"), (.OC, "164.051")]
  question := "§ 164.052(d) says 'This section may not be construed to prohibit, and the board may \
    not take action against a physician regarding' an emergency abortion. Does the second clause \
    bar action on grounds outside § 164.052, such as § 164.051(a)(6)?"
  assumed := "Yes: its words are not limited to this section."

theorem emergencyBarEveryGround_settled : Settled emergencyBarEveryGround := sorry

/-- `emergencyPerformance`: which date. -/
def emergencyBarByAbortionDate : OpenQuestion where
  sections := [(.OC, "164.052")]
  question := "§ 164.052(d) took effect 20 June 2025 without a transition clause. Does it bar action \
    taken after that day regarding an abortion performed before it?"
  assumed := "No: it is applied to abortions performed on or after that day."

theorem emergencyBarByAbortionDate_settled : Settled emergencyBarByAbortionDate := sorry

/-- `retainThrough`. -/
def retentionLastDay : OpenQuestion where
  sections := [(.OC, "164.052"), (.GV, "311.014")]
  question := "§ 164.052(c) requires the consent form to be retained 'until' the later anniversary. \
    Is the anniversary day itself included, and does § 311.014(b) extend it past a weekend or \
    holiday?"
  assumed := "Included, and extended."

theorem retentionLastDay_settled : Settled retentionLastDay := sorry

/-- `certifiedCopyConclusive`. -/
def certifiedCopyUnderE : OpenQuestion where
  sections := [(.OC, "164.051")]
  question := "§ 164.051(c) makes a certified copy of another state's record conclusive for action \
    described by Subsection (a)(9) or (d). Is it also conclusive of the revocation under \
    Subsection (e), added in 2023?"
  assumed := "Not by this subsection: (e) is not named."

theorem certifiedCopyUnderE_settled : Settled certifiedCopyUnderE := sorry

/-- `mustRevoke`: old revocations. -/
def revocationBeforeSubsectionE : OpenQuestion where
  sections := [(.OC, "164.051")]
  question := "§ 164.051(e) took effect 1 September 2023 without a transition clause. Must the \
    board revoke for a revocation in another state that happened before that day?"
  assumed := "Yes: 'has been revoked' states no date."

theorem revocationBeforeSubsectionE_settled : Settled revocationBeforeSubsectionE := sorry

/-- `peerReviewCommittee`. -/
def publicGoverningBodyBylaws : OpenQuestion where
  sections := [(.OC, "151.002")]
  question := "§ 151.002(a)(8)(B) includes the governing body of a public hospital, authority or \
    district, 'but only' for certain evaluations. Must such a body also operate under approved \
    written bylaws?"
  assumed := "No: (B)(i) and (ii) are its whole test."

theorem publicGoverningBodyBylaws_settled : Settled publicGoverningBodyBylaws := sorry

/-- `incisiveOrSurgical`. -/
def needleDrawInSurgerySection : OpenQuestion where
  sections := [(.OC, "201.002")]
  question := "§ 201.002(a)(3) says the use of a needle to draw blood for testing is not an \
    'incisive or surgical procedure'; (a)(4) says 'surgical procedure' includes what the coding \
    system's surgery section describes. Which governs a blood draw listed there?"
  assumed := "(a)(3): the draw is not excluded from chiropractic."

theorem needleDrawInSurgerySection_settled : Settled needleDrawInSurgerySection := sorry

/-- `unlicensedChiropractic`. -/
def physicianUsingTitle : OpenQuestion where
  sections := [(.OC, "201.003"), (.OC, "201.002")]
  question := "§ 201.003(b) keeps chapter 201 from limiting 'the rights and powers of a physician' \
    to practice medicine. May a physician with no chiropractic license hold out as a chiropractor?"
  assumed := "No: the saving is of the practice of medicine, not of the chiropractor's title."

theorem physicianUsingTitle_settled : Settled physicianUsingTitle := sorry

/-- `representative`, (G). -/
def retainedByListedPerson : OpenQuestion where
  sections := [(.OC, "151.002")]
  question := "§ 151.002(a)(6)(G) includes an attorney retained 'by another person listed by this \
    subdivision'. Must that person qualify as a representative of this patient, condition and all, \
    or is it enough to be of a listed kind, such as the parent of an adult patient?"
  assumed := "The person must be a representative of this patient."

theorem retainedByListedPerson_settled : Settled retainedByListedPerson := sorry

/-- `peerReviewCommittee`: the opening words. -/
def publicGoverningBodyOpeningWords : OpenQuestion where
  sections := [(.OC, "151.002")]
  question := "May the governing body of a public hospital, authority or district qualify as a \
    medical peer review committee through the opening words of § 151.002(a)(8), as 'the governing \
    board of a health care entity', without meeting (B)(i) and (ii)?"
  assumed := "No: 'but only' in (B) limits it."

theorem publicGoverningBodyOpeningWords_settled : Settled publicGoverningBodyOpeningWords := sorry

/-- `AbuserPrescription.excepted`. -/
def afterNotice : OpenQuestion where
  sections := [(.OC, "164.053")]
  question := "§ 164.053(c)(1) applies 'after the physician notifies the board in writing'. Is a \
    prescription written on the day of the notice covered?"
  assumed := "No: only one written on a later day."

theorem afterNotice_settled : Settled afterNotice := sorry

/-- `Conduct.met`, (a)(5). -/
def listAppliesToPhysicianOnly : OpenQuestion where
  sections := [(.OC, "164.052"), (.OC, "164.053")]
  question := "§ 164.053(a) says the conduct of § 164.052(a)(5) 'includes conduct in which a \
    physician' does the listed things. Does the list also reach an applicant who is not a physician?"
  assumed := "No: an applicant needs the findings of (a)(5)."

theorem listAppliesToPhysicianOnly_settled : Settled listAppliesToPhysicianOnly := sorry

/-- `Conduct.met`, (a)(8). -/
def tradeOutsideApplication : OpenQuestion where
  sections := [(.OC, "164.052")]
  question := "In § 164.052(a)(8), does 'in or incident to an application to the board' limit every \
    purchase, sale, barter, use or offer of every document listed, or only some of them?"
  assumed := "Every one: a trade unconnected with an application is outside (a)(8)."

theorem tradeOutsideApplication_settled : Settled tradeOutsideApplication := sorry

/-- `emergencyPerformance`: "in response to". -/
def inResponseToEmergency : OpenQuestion where
  sections := [(.OC, "164.052"), (.HS, "170A.002")]
  question := "§ 164.052(d) protects an abortion performed 'in response to' a medical emergency. Is \
    it enough that the condition existed, or must the abortion have been performed because of it?"
  assumed := "The abortion must have been performed because of the emergency; first written as the \
    condition having existed being enough."

def inResponseToEmergency_statute : StatuteAnswer inResponseToEmergency where
  citation := "Tex. Occ. Code § 164.052(d)"
  code := .OC
  sect := "164.052"
  words := "the performance of an abortion in response to a medical emergency described by Section \
    170A.002(b)(2), Health and Safety Code."
  holding := "'In response to' requires that the abortion was performed because of the emergency. A \
    condition that merely existed, for instance one the physician did not know of, is not \
    something the abortion responded to."
  changed := true

/-- `mustRevoke`: the overlap of the two licenses. -/
def overlapOfLicenses : OpenQuestion where
  sections := [(.OC, "164.051")]
  question := "§ 164.051(e) reaches a license holder who, 'while holding the license under this \
    subtitle, held' another state's license that has been revoked. What shows the two were held at \
    once, and is a revocation on the day the Texas license issued enough?"
  assumed := "The other license was revoked on a later day than the Texas license issued."

theorem overlapOfLicenses_settled : Settled overlapOfLicenses := sorry

/-- `unlicensedChiropractic`: students. -/
def studentSaving : OpenQuestion where
  sections := [(.OC, "201.003"), (.OC, "201.301")]
  question := "§ 201.003(c) says 'This section does not affect or prevent' a supervised student's \
    clinical practice. Does that excuse the practice from the license requirement of § 201.301, and \
    does it also let the student hold out as a chiropractor or use the title?"
  assumed := "It excuses the clinical practice only, not holding out or using the title."

theorem studentSaving_settled : Settled studentSaving := sorry

end CaseLaw

end TxLaw.Rules.OC.MedicalPractice
