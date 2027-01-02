import TxLaw.Rules.Core

/-!
# Genetic information: Occupations Code ch. 58, Labor Code ch. 21 subch. H, Insurance Code ch. 546

Three parallel statutes on the same subject, written from the official text:

* **Occupations Code ch. 58** (2003): licensing authorities may not act on a
  refusal to be tested; anyone who holds genetic information must keep it
  confidential; a civil penalty of up to $10,000.
* **Labor Code §§ 21.401–21.405** (1997, amended 2001 and 2003): employers,
  labor organizations and employment agencies may not discriminate on genetic
  information or on a refusal to be tested; the same confidentiality, test
  result and sample rules.
* **Insurance Code ch. 546** (2003, in force 2005): health benefit plan issuers
  may test only with notice and written informed consent, and may not use
  genetic information or a refusal against eligibility or coverage.

The three do not define their words alike, and the differences decide cases:

* Under OC 58 and LA 21, "genetic information" includes what is derived from a
  *family health history*; under IN 546 it does not (`family_history_not_covered_by_insurance`).
* Under IN 546 a genetic test looks for a "predisposition"; under the others for
  a "statistically increased risk". All three reach only a *presymptomatic* test.

**Gaps in the words**, stated as theorems:

* OC § 58.051 forbids licensing action based on a *refusal*; it says nothing of
  action based on the *results* of a test.
* LA § 21.402 reaches refusal to submit to a genetic test, not refusal to give a
  family health history (OC § 58.051 names both).
* OC § 58.103(b) and LA § 21.4031(b) join three research conditions with "and",
  so de-identified research information not being given to the health department
  is not excepted.

**Two answers.** IN § 546.103(a) lets genetic information be disclosed under a
court order without authorization; § 546.102(c) forbids an *issuer* to
redisclose except as authorized or as § 546.103(b) allows, naming no exception
for (a).

**Not modelled.** Federal law (the Genetic Information Nondiscrimination Act and
HIPAA), which may forbid what these chapters leave open; the complaint and suit
procedure of LA ch. 21 (see `TxLaw.Rules.LA.EmploymentDiscriminationRemedies`);
the newborn screening program of Health and Safety Code § 33.011; the Texas
Genomic Act (Health and Safety Code ch. 174, 2025); § 546.051(b)'s election to be
told the results and the delivery and interpretation that follow; the DNA
database of Government Code ch. 411 (`TxLaw.Rules.CR.DnaTesting`). Ch. 503A of
the Business and Commerce Code is in `TxLaw.Rules.BC.GeneticTesting`. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.OC.GeneticInformation

def cites : List (Code × String) :=
  [(.OC, "58.001"), (.OC, "58.051"), (.OC, "58.052"), (.OC, "58.101"), (.OC, "58.102"),
   (.OC, "58.103"), (.OC, "58.104"), (.OC, "58.105"),
   (.LA, "21.002"), (.LA, "21.401"), (.LA, "21.402"), (.LA, "21.403"), (.LA, "21.4031"),
   (.LA, "21.4032"), (.LA, "21.404"), (.LA, "21.405"),
   (.IN, "546.001"), (.IN, "546.002"), (.IN, "546.003"), (.IN, "546.051"), (.IN, "546.052"),
   (.IN, "546.053"), (.IN, "546.054"), (.IN, "546.101"), (.IN, "546.102"), (.IN, "546.103"),
   (.IN, "546.104"), (.IN, "546.151"), (.IN, "546.152")]

#guard citesExist cites

/-- Which of the three statutes speaks. -/
inductive Regime where
  /-- Occupations Code ch. 58. -/
  | occupations
  /-- Labor Code ch. 21 subch. H. -/
  | employment
  /-- Insurance Code ch. 546. -/
  | healthPlan
  deriving DecidableEq, Repr

/-! ## 1. Definitions: genetic test and genetic information -/

/-- A laboratory test, as the three definitions see it. -/
structure Test where
  /-- A "presymptomatic laboratory test". -/
  presymptomatic : Bool := true
  /-- "analyzes the individual's DNA, RNA, proteins, or chromosomes" -/
  analyzesGenesProteinsOrChromosomes : Bool := true
  /-- Performed "to identify any genetic variation, composition, or alteration". -/
  seeksGeneticVariation : Bool := true
  /-- The variation sought is associated with a statistically increased risk of
  a clinically recognized disease, or of carrying one. OC 58.001(5)(B), LA 21.401(5)(B) -/
  statisticallyIncreasedRisk : Bool := false
  /-- The variation sought is associated with a predisposition for such a
  disease, or for carrying one. IN 546.001(4)(B) -/
  predisposition : Bool := false
  /-- "a routine physical examination or a routine test performed as part of a
  physical examination". IN 546.001(4) -/
  routinePhysical : Bool := false
  /-- "a test to determine drug use". IN 546.001(4) -/
  drugTest : Bool := false
  /-- A test for the human immunodeficiency virus. IN 546.001(4) -/
  hivTest : Bool := false
  deriving DecidableEq, Repr

/-- "Genetic test" under each statute. A blood, cholesterol, urine or physical
test "used for a purpose other than determining a genetic ... variation" is not
one: that is `seeksGeneticVariation := false`. -/
def geneticTest (r : Regime) (t : Test) : Bool :=
  t.presymptomatic && t.analyzesGenesProteinsOrChromosomes && t.seeksGeneticVariation &&
    match r with
    | .occupations | .employment => t.statisticallyIncreasedRisk
    | .healthPlan => t.predisposition && !t.routinePhysical && !t.drugTest && !t.hivTest

/-- A test of someone already showing symptoms is not a "genetic test" under any
of the three. What it shows about a genetic characteristic can still be "genetic
information" (`geneticInformation`; OC § 58.001(3)(B) says symptoms do not
matter to what a genetic characteristic is). -/
theorem symptomatic_is_no_genetic_test (r : Regime) (t : Test) (h : t.presymptomatic = false) :
    geneticTest r t = false := by
  simp [geneticTest, h]

/-- Where a piece of information about an individual came from. -/
structure Info where
  /-- "obtained from or based on a scientific or medical determination of the
  presence or absence in an individual of a genetic characteristic" -/
  fromDetermination : Bool := false
  /-- "derived from the results of a genetic test performed on" the individual. -/
  fromTestResult : Bool := false
  /-- Derived from "a family health history obtained from" the individual, one
  "taken by a physician or genetic professional". OC 58.001(2), (4)(B) -/
  fromFamilyHistory : Bool := false
  deriving DecidableEq, Repr

/-- "Genetic information" under each statute. -/
def geneticInformation (r : Regime) (i : Info) : Bool :=
  i.fromDetermination || i.fromTestResult ||
    match r with
    | .occupations | .employment => i.fromFamilyHistory
    | .healthPlan => false

/-- A family health history alone is genetic information for a licensing board
or an employer, and not for a health plan under ch. 546. -/
theorem family_history_not_covered_by_insurance :
    geneticInformation .employment { fromFamilyHistory := true } = true ∧
    geneticInformation .healthPlan { fromFamilyHistory := true } = false := by decide

/-! ## 2. Occupations Code § 58.051: licensing -/

/-- What an applicant or license holder refused. § 58.051(1)–(4) -/
inductive Refusal where
  | submitToTest
  | submitFamilyHistory
  | discloseWhetherTested
  | discloseResults
  deriving DecidableEq, Repr

/-- What a licensing authority does. § 58.051 -/
inductive LicenseAction where
  | denyApplication | suspend | revoke | refuseRenewal | otherDiscipline
  deriving DecidableEq, Repr

/-- The ground of a licensing authority's action. -/
inductive Ground where
  | refusal (r : Refusal)
  /-- What a genetic test showed. § 58.051 does not name it. -/
  | testResults
  | other
  deriving DecidableEq, Repr

/-- § 58.051: is this action forbidden? Every listed action, when "based on the
refusal". -/
def licensingForbidden (_ : LicenseAction) : Ground → Bool
  | .refusal _ => true
  | .testResults | .other => false

/-- **A gap**: action based on a test's results is not forbidden by § 58.051. -/
theorem results_not_reached (a : LicenseAction) : licensingForbidden a .testResults = false := rfl

/-! ## 3. Labor Code § 21.402: employment -/

/-- What Labor Code § 21.002(8) asks to make someone an "employer". -/
structure EmployerFacts where
  /-- "engaged in an industry affecting commerce" -/
  affectsCommerce : Bool := true
  /-- Calendar weeks, in the current or the preceding calendar year, in which
  there were 15 or more employees each working day (the larger of the two). -/
  weeksWith15 : Nat := 0
  /-- "an agent of" such a person. (8)(B) -/
  agentOfEmployer : Bool := false
  /-- "an individual elected to public office". (8)(C) -/
  electedOfficial : Bool := false
  /-- "a county, municipality, state agency, or state instrumentality,
  regardless of the number of individuals employed". (8)(D) -/
  publicBody : Bool := false
  deriving DecidableEq, Repr

/-- § 21.002(8). -/
def employer (e : EmployerFacts) : Bool :=
  (e.affectsCommerce && decide (20 ≤ e.weeksWith15)) || e.agentOfEmployer ||
    e.electedOfficial || e.publicBody

example : employer { weeksWith15 := 20 } = true := by decide
example : employer { weeksWith15 := 19 } = false := by decide
example : employer { publicBody := true } = true := by decide

/-- Who acts. -/
inductive Actor where
  | employer (e : EmployerFacts)
  | laborOrganization
  | employmentAgency
  | other
  deriving DecidableEq, Repr

/-- § 21.402(a)–(c): the acts named for each actor, and (d) limiting,
segregating or classifying. -/
inductive Act where
  /-- "fails or refuses to hire, discharges". (a) -/
  | hireOrDischarge
  /-- Discriminates "with respect to compensation or the terms, conditions, or
  privileges of employment". (a) -/
  | terms
  /-- "excludes or expels from membership or otherwise discriminates". (b) -/
  | membership
  /-- "classifies or refers for employment, fails or refuses to refer". (c) -/
  | referral
  /-- "limits, segregates, or classifies ... in a way that would deprive or tend
  to deprive" of opportunities or adversely affect status. (d) -/
  | limitOrClassify
  deriving DecidableEq, Repr

/-- The basis of the act. -/
inductive Basis where
  /-- "on the basis of genetic information concerning the individual" -/
  | geneticInformation
  /-- "because of the refusal of the individual to submit to a genetic test" -/
  | refusedTest
  /-- A refusal to give a family health history: not named in § 21.402. -/
  | refusedFamilyHistory
  | other
  deriving DecidableEq, Repr

/-- Is the act one § 21.402 names for this actor? A labor organization (b) and
an employment agency (c) are also reached for anything by which they "otherwise
discriminate" against an individual; an employer's catch-all (a) is tied to
"compensation or the terms, conditions, or privileges of employment". -/
def actNamed : Actor → Act → Bool
  | .employer e, a => employer e && (a == .hireOrDischarge || a == .terms || a == .limitOrClassify)
  | .laborOrganization, _ => true
  | .employmentAgency, _ => true
  | .other, _ => false

def namedBasis : Basis → Bool
  | .geneticInformation | .refusedTest => true
  | .refusedFamilyHistory | .other => false

/-- § 21.402: is this an unlawful employment practice? -/
def unlawfulEmploymentPractice (who : Actor) (a : Act) (b : Basis) : Bool :=
  actNamed who a && namedBasis b

/-- **A gap**: refusing to give a family health history is not a protected
refusal under § 21.402. -/
theorem family_history_refusal_not_protected (who : Actor) (a : Act) :
    unlawfulEmploymentPractice who a .refusedFamilyHistory = false := by
  simp [unlawfulEmploymentPractice, namedBasis]

/-- A person who did not have 15 or more employees in 20 or more weeks, and is
not an agent, an elected official or a public body, is not reached as an
"employer". The theorem says nothing of the same person as a labor organization
or employment agency, for which § 21.002(9)–(10) set no headcount. -/
theorem small_employer_not_reached (e : EmployerFacts) (a : Act) (b : Basis)
    (weeks : e.weeksWith15 < 20) (agent : e.agentOfEmployer = false)
    (official : e.electedOfficial = false) (body : e.publicBody = false) :
    unlawfulEmploymentPractice (.employer e) a b = false := by
  have : employer e = false := by
    simp [employer, agent, official, body, Nat.not_le.mpr weeks]
  simp [unlawfulEmploymentPractice, actNamed, this]

example (a : Act) (b : Basis) :
    unlawfulEmploymentPractice (.employer { weeksWith15 := 19 }) a b = false :=
  small_employer_not_reached _ a b (by decide) rfl rfl rfl

/-! ## 4. Confidentiality and disclosure -/

/-- A written authorization and what it contains. The first three are all
OC § 58.104 and LA § 21.4032 ask; IN § 546.104 asks all eight. -/
structure Authorization where
  written : Bool := false
  /-- "a description of the information to be disclosed" -/
  describesInformation : Bool := false
  /-- "the name of the person to whom the disclosure is made" (IN: identifies
  or describes the recipients) -/
  namesRecipient : Bool := false
  /-- "the purpose for the disclosure" -/
  statesPurpose : Bool := false
  /-- "written in plain language". IN 546.104(1) -/
  plainLanguage : Bool := false
  /-- "is dated". IN 546.104(2) -/
  dated : Bool := false
  /-- Identifies "each person authorized to disclose" to the issuer. IN 546.104(4) -/
  namesDiscloser : Bool := false
  /-- Signed by the individual or legal representative. IN 546.104(7) -/
  signed : Bool := false
  /-- The disclosure "is made to claim proceeds of an affected life insurance
  policy", so the claimant must sign too. IN 546.104(7) -/
  forLifeProceeds : Bool := false
  claimantSigned : Bool := false
  /-- Advises that the authorized representative may have a copy. IN 546.104(8) -/
  advisesOfCopy : Bool := false
  deriving DecidableEq, Repr

/-- Is the authorization good under the statute? -/
def authorizationValid (r : Regime) (a : Authorization) : Bool :=
  a.describesInformation && a.namesRecipient && a.statesPurpose &&
    match r with
    | .occupations | .employment => a.written
    | .healthPlan => a.written && a.plainLanguage && a.dated && a.namesDiscloser && a.signed &&
        (!a.forLifeProceeds || a.claimantSigned) && a.advisesOfCopy

/-- A court's or law's reason to disclose without authorization, common to
OC 58.103(a), LA 21.4031(a) and IN 546.103(a). -/
inductive Exception where
  /-- Authorized under a criminal law relating to identification of individuals,
  or a criminal or juvenile proceeding, inquest or child fatality review. (a)(1) -/
  | criminalLaw
  /-- "required under a specific order of a state or federal court". (a)(2) -/
  | courtOrder
  /-- "for the purpose of establishing paternity". (a)(3) -/
  | paternity
  /-- About a decedent, to blood relatives, for medical diagnosis. (a)(4) -/
  | decedentRelatives
  /-- "made to identify a decedent". (a)(5) -/
  | identifyDecedent
  deriving DecidableEq, Repr

/-- The research route of OC 58.103(b) and LA 21.4031(b). -/
structure Research where
  /-- From a study whose consent and use follow national human-subject standards. (b)(1) -/
  fromStudyUnderNationalStandards : Bool := false
  /-- "does not identify a specific individual". (b)(2) -/
  identifiesIndividual : Bool := true
  /-- "provided to the Texas Department of Health to comply with Chapter 87". (b)(3) -/
  toHealthDepartmentForCh87 : Bool := false
  deriving DecidableEq, Repr

/-- (b), read as written: (1) "and" (2) "and" (3). -/
def researchException (r : Research) : Bool :=
  r.fromStudyUnderNationalStandards && !r.identifiesIndividual && r.toHealthDepartmentForCh87

/-- The same three read as alternatives, the other possible reading. -/
def researchExceptionAlternative (r : Research) : Bool :=
  r.fromStudyUnderNationalStandards || !r.identifiesIndividual || r.toHealthDepartmentForCh87

/-- **A gap**: de-identified information from a proper study, not going to the
health department, fits (b)(1) and (b)(2) and is still not excepted. -/
theorem deidentified_research_not_excepted :
    ∃ r : Research, r.fromStudyUnderNationalStandards = true ∧ r.identifiesIndividual = false ∧
      researchException r = false ∧ researchExceptionAlternative r = true :=
  ⟨{ fromStudyUnderNationalStandards := true, identifiesIndividual := false }, rfl, rfl, rfl, rfl⟩

/-- One disclosure of genetic information by someone who holds it. -/
structure Disclosure where
  authorization : Option Authorization := none
  exception : Option Exception := none
  research : Research := {}
  deriving DecidableEq, Repr

/-- May the holder disclose (OC 58.102–58.104; LA 21.403–21.4032; IN
546.102–546.104)? The research route is not in IN 546; its issuer redisclosure
rules are `issuerMayRedisclose`. -/
def mayDisclose (r : Regime) (d : Disclosure) : Bool :=
  (match d.authorization with | some a => authorizationValid r a | none => false) ||
  d.exception.isSome ||
  (match r with
    | .occupations | .employment => researchException d.research
    | .healthPlan => false)

/-- A consent that names what, to whom and why, but is not written. -/
def oralConsent : Authorization :=
  { describesInformation := true, namesRecipient := true, statesPurpose := true }

/-- Consent that is not written authorizes nothing, under any of the three,
whatever else it contains. -/
theorem oral_consent_authorizes_nothing (r : Regime) (a : Authorization)
    (unwritten : a.written = false) :
    mayDisclose r { authorization := some a } = false := by
  cases r <;> simp [mayDisclose, authorizationValid, researchException, unwritten]

/-- Everything IN § 546.104 asks, in writing. -/
def fullAuthorization : Authorization :=
  { oralConsent with
    written := true, plainLanguage := true, dated := true, namesDiscloser := true,
    signed := true, advisesOfCopy := true }

#guard mayDisclose .healthPlan { authorization := some fullAuthorization }
example : mayDisclose .healthPlan
    { authorization := some { fullAuthorization with written := false } } = false :=
  oral_consent_authorizes_nothing _ _ rfl

/-- § 546.103(b): a health plan issuer's own routes to redisclose. -/
inductive IssuerPurpose where
  /-- Actuarial or research studies, with no one identifiable and identifying
  materials returned or destroyed. (b)(1) -/
  | study (identifiable : Bool) (materialsReturnedOrDestroyed : Bool)
  /-- To the insurance department to enforce the chapter. (b)(2) -/
  | toDepartment
  /-- Purchase, transfer, merger or sale of an insurance business, or
  reinsurance. (b)(3) -/
  | businessDecision
  | other
  deriving DecidableEq, Repr

/-- § 546.103(b)–(c): the redisclosure must also "contain only information
reasonably necessary". -/
def issuerException (p : IssuerPurpose) (onlyNecessary : Bool) : Bool :=
  onlyNecessary &&
    match p with
    | .study identifiable returned => !identifiable && returned
    | .toDepartment | .businessDecision => true
    | .other => false

/-- § 546.102(c), second sentence: an issuer's redisclosure is allowed if it is
consistent with the individual's authorization, or within § 546.103(b). -/
def issuerMayRedisclose (consistentWithAuthorization : Bool) (p : IssuerPurpose)
    (onlyNecessary : Bool) : Bool :=
  consistentWithAuthorization || issuerException p onlyNecessary

/-- **Two answers** for an issuer under a court order and no authorization:
§ 546.103(a)(2) says the information "may be disclosed", § 546.102(c) that the
issuer "may not redisclose". -/
theorem court_order_two_answers :
    mayDisclose .healthPlan { exception := some .courtOrder } = true ∧
    issuerMayRedisclose false .other true = false := by decide

/-- OC § 58.105(a) ("not to exceed $10,000") and LA § 21.403(e) ("not more than
$10,000"): a civil penalty the attorney general may recover with fees and costs.
IN ch. 546 sets no such penalty of its own (see `insuranceRemedies`); OC
§§ 58.102–58.105 speak of any "person", so a plan issuer may still face the OC
penalty. Neither section says "for each violation". -/
def maxCivilPenalty : Regime → Option Cents
  | .occupations | .employment => some 10_000_00
  | .healthPlan => none

/-- IN §§ 546.151–546.152: what the commissioner may do. -/
def insuranceRemedies (refusedToComplyWithOrder : Bool) : List String :=
  ["cease and desist order (546.151(a))", "administrative penalty under ch. 84 (546.152)"] ++
  (if refusedToComplyWithOrder then
    ["revoke or suspend the certificate of authority (546.151(b))"] else [])

/-! ## 5. Results and samples -/

/-- OC § 58.101, LA § 21.404, IN § 546.101: on written request, the entity that
performed the test discloses the results to the individual or a physician the
individual designates. -/
def mustGiveResults (writtenRequest : Bool) (toIndividualOrDesignatedPhysician : Bool) : Bool :=
  writtenRequest && toIndividualOrDesignatedPhysician

/-- Why a genetic sample might still be kept. The same four exceptions appear in
OC § 58.052, LA § 21.405 and IN § 546.054. -/
structure Sample where
  /-- The purpose it was obtained for has been accomplished. -/
  purposeAccomplished : Bool
  /-- "retained under a court order". (1) -/
  courtOrder : Bool := false
  /-- The individual authorizes retention "for medical treatment or scientific research". (2) -/
  individualAuthorizes : Bool := false
  /-- Obtained for research cleared by an institutional review board. (3) -/
  irbClearedResearch : Bool := false
  /-- Retention is required by the board for a specific project, or authorized
  by the participant with board approval. (3)(A)–(B) -/
  irbRequiresOrApprovedAuthorization : Bool := false
  /-- A newborn screening test under Health and Safety Code § 33.011, performed
  by the department or a laboratory it approved. (4) -/
  stateScreening : Bool := false
  deriving DecidableEq, Repr

/-- Must the sample be destroyed promptly? -/
def mustDestroyPromptly (s : Sample) : Bool :=
  s.purposeAccomplished && !(s.courtOrder || s.individualAuthorizes ||
    (s.irbClearedResearch && s.irbRequiresOrApprovedAuthorization) || s.stateScreening)

/-! ## 6. Insurance Code ch. 546: health benefit plans -/

/-- The plan, for §§ 546.002 and 546.003. -/
structure Plan where
  /-- "provides benefits for medical or surgical expenses incurred as a result
  of a health condition, accident, or sickness", § 546.002(1), "including" the
  plans of the entities (1)(A)–(B) list. -/
  providesMedicalBenefits : Bool := true
  /-- A health benefit plan "offered by an approved nonprofit health corporation
  that holds a certificate of authority under Chapter 844". § 546.002(2) -/
  offeredByApprovedNonprofit : Bool := false
  /-- Coverage "only for a specified disease". 546.003(1)(A) -/
  specifiedDiseaseOnly : Bool := false
  accidentalDeathOnly : Bool := false
  /-- Wages or payments in lieu of wages. (1)(C) -/
  disabilityIncome : Bool := false
  liabilitySupplement : Bool := false
  medicareSupplement : Bool := false
  workersCompensation : Bool := false
  autoMedicalPayments : Bool := false
  longTermCare : Bool := false
  /-- The commissioner determines the long-term care policy is so comprehensive
  that it is a health benefit plan. (5) -/
  commissionerDeterminesComprehensive : Bool := false
  deriving DecidableEq, Repr

/-- Does ch. 546 apply to the plan? A life insurance policy that pays no medical
or surgical benefits is outside § 546.002(1). -/
def planCovered (p : Plan) : Bool :=
  (p.providesMedicalBenefits || p.offeredByApprovedNonprofit) &&
    !(p.specifiedDiseaseOnly || p.accidentalDeathOnly || p.disabilityIncome ||
      p.liabilitySupplement || p.medicareSupplement || p.workersCompensation ||
      p.autoMedicalPayments || (p.longTermCare && !p.commissionerDeterminesComprehensive))

/-- What an issuer may do with genetic information or a refusal. § 546.052 -/
inductive Adverse where
  | reject | deny | limit | cancel | refuseRenewal | raisePremium | otherAdverseEffect
  deriving DecidableEq, Repr

/-- § 546.052: forbidden when the ground is genetic information (as ch. 546
defines it) or a refusal to submit to a genetic test. -/
def insurerForbidden (p : Plan) (_ : Adverse) (usedInfo : Info) (refusedTest : Bool) : Bool :=
  planCovered p && (geneticInformation .healthPlan usedInfo || refusedTest)

/-- **A gap**: ch. 546 does not stop a plan from rating on a family health history. -/
theorem premium_on_family_history_not_forbidden (p : Plan) :
    insurerForbidden p .raisePremium { fromFamilyHistory := true } false = false := by
  simp [insurerForbidden, geneticInformation]

/-- § 546.051(a): before a genetic test in connection with an application. -/
structure TestRequest where
  notifiedRequired : Bool := false
  disclosedUse : Bool := false
  writtenInformedConsent : Bool := false
  /-- The test is asked for in order to use it against eligibility or coverage:
  (a) reaches only a request "for a purpose not prohibited under Section
  546.052". -/
  toUseAgainstCoverage : Bool := false
  /-- The results are used "to induce the purchase of coverage". (c) -/
  usedToInducePurchase : Bool := false
  deriving DecidableEq, Repr

def testingLawful (t : TestRequest) : Bool :=
  t.notifiedRequired && t.disclosedUse && t.writtenInformedConsent &&
    !t.toUseAgainstCoverage && !t.usedToInducePurchase

/-- Notice and written consent do not make lawful a test asked for in order to
use it against coverage. -/
theorem consent_does_not_cure_prohibited_purpose :
    testingLawful
      { notifiedRequired := true, disclosedUse := true, writtenInformedConsent := true,
        toUseAgainstCoverage := true } = false := rfl

/-- § 546.053(b): testing of a child in utero and abortion. "Coerce" means to
restrain or dominate a woman's free will by force or by threat against her
coverage (a). -/
def pregnancyViolation (requiredInUteroTestAsCondition womanConsented
    usedGeneticInfoToCoerceAbortion : Bool) : Bool :=
  (requiredInUteroTestAsCondition && !womanConsented) || usedGeneticInfoToCoerceAbortion

/-! ## 7. Open questions -/

namespace CaseLaw

def researchConditionsConjunctive : OpenQuestion where
  sections := [(.OC, "58.103"), (.LA, "21.4031")]
  question := "Must research information meet all three conditions of subsection (b) to be \
    disclosed without authorization, so that de-identified information not being given to the \
    health department is not excepted?"
  assumed := "Yes: the three are joined by \"and\" (`researchException`)."

def researchConditionsConjunctive_statute : StatuteAnswer researchConditionsConjunctive where
  citation := "Tex. Occ. Code § 58.103(b); Tex. Lab. Code § 21.4031(b)"
  code := .OC
  sect := "58.103"
  words := "the information does not identify a specific individual; and"
  holding := "Conditions (1), (2) and (3) are joined by 'and', so all three are required. De-identified \
    study information that is not being provided to the health department to comply with \
    Chapter 87 does not come within this exception. The Labor Code text is the same."
  changed := false

def issuerRedisclosureUnderCourtOrder : OpenQuestion where
  sections := [(.IN, "546.102"), (.IN, "546.103")]
  question := "May a health benefit plan issuer redisclose genetic information under a court \
    order without the individual's authorization, when § 546.102(c) excepts only § 546.103(b)?"
  assumed := "Not decided by the block: `mayDisclose` says yes, `issuerMayRedisclose` says no."

theorem issuerRedisclosureUnderCourtOrder_settled : Settled issuerRedisclosureUnderCourtOrder :=
  sorry

end CaseLaw

end TxLaw.Rules.OC.GeneticInformation
