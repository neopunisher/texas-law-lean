import TxLaw.Invalid

/-!
# Civ. Prac. & Rem. Code §§ 129B.001–129B.006: age verification for sexual material

The law often called Texas's "porn ban". It bans no website and no viewing by
adults: it requires some commercial websites, and since September 2025 some
artificial intelligence tools, to check that a visitor is 18 or older, not to
keep the visitor's identifying information, and (for the websites) to post
warnings. Since September 2025 it also requires some of those tools to ensure
that a person used as a source for artificial material is an adult who
consented (§ 129B.0045). The Attorney General enforces it by civil suit. It
creates no crime.

| Words | What they ask | Court holding |
|---|---|---|
| § 129B.002(a) | sites "more than one-third" harmful to minors verify age | upheld against a facial challenge (U.S. 2025) |
| § 129B.002(a-1), (a-2) | artificial-material tools verify age, unless limited | none found (added 2025) |
| § 129B.002(b) | verifiers retain no identifying information | none found |
| § 129B.003 | which verification methods count | ID and transactional data upheld (U.S. 2025) |
| § 129B.004 | health warnings and a helpline notice | enforcement enjoined (5th Cir. 2024) |
| § 129B.0045 | source of artificial material is an adult and consented | none found (added 2025) |
| §§ 129B.005–.006 | exemptions; civil penalty and injunction | — |

**Court history** (read from the opinions, 2026-12-11). *Free Speech Coalition
v. Colmenero*, No. 1:23-cv-917 (W.D. Tex. Aug. 31, 2023), preliminarily
enjoined the Attorney General from enforcing any provision of H.B. 1181. The
Fifth Circuit administratively stayed that order on 19 September 2023 and later
stayed it pending appeal. *Free Speech Coalition v. Paxton*, 95 F.4th 263 (5th
Cir. 2024), decided 7 March 2024, vacated the injunction as to age
verification, affirmed it as to the health warnings, and held that 47 U.S.C.
§ 230 does not preempt H.B. 1181. The Supreme Court (606 U.S. 461, 27 June
2025) reviewed only the age-verification requirement, applied intermediate
scrutiny, and affirmed. So the district court's order barred enforcement of
age verification too from 1 September 2023, when the Act took effect, until the
19 September stay (`verificationOrderInForceOn`).

No order dissolving the warnings injunction and no final judgment was found on
2026-12-11. The district court docket itself could not be fetched (HTTP 403).
Search-result excerpts of it show voluntary dismissals by some plaintiffs
(August 2025), an amended complaint (October 2025) and a motion to dismiss, so
check the docket before relying on the warnings holding. The Attorney General
has also sued under the chapter (for example *State v. Aylo*, Travis County,
petition of February 2024, pleading §§ 129B.002–.004); that suit's course was
not researched and nothing in it is treated as a holding.

**Texts.** Current text from the corpus. The 2023 text from the enrolled H.B.
1181 (88th Leg.) and the changes from the enrolled H.B. 581 (89th Leg.), both
under `data/raw/session-laws`. The corpus drops the helpline notice quoted in
§ 129B.004(2); it is in `data/raw/html/CP/cp.129b.htm` and H.B. 1181.

**Findings.** Whether material appeals to the prurient interest, is patently
offensive with respect to minors and lacks serious value for minors are
findings a factfinder makes; they are inputs here.

**Not modelled.** The one-third arithmetic on real website content (the caller
counts); the court's choice of a penalty amount under § 129B.006(c), whose
factors are listed; the Attorney General's "reasonable and necessary attorney's
fees and costs" (§ 129B.006(d)); § 230; other states' visitors; § 129B.005(a)'s
direction
that the chapter not be construed to affect the rights of a news-gathering
organization (only its definition is given); Penal Code §§ 43.21–43.26,
which punish obscenity and child pornography; Business & Commerce Code ch. 509
(the SCOPE Act). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.AgeVerification

def cites : List (Code × String) :=
  [(.CP, "129B.001"), (.CP, "129B.002"), (.CP, "129B.003"), (.CP, "129B.004"),
   (.CP, "129B.0045"), (.CP, "129B.005"), (.CP, "129B.006")]
#guard citesExist cites

/-- The sections whose changes the dated rules (the `...On` definitions)
account for. H.B. 581's addition to § 129B.005(b), "or artificial sexual
material harmful to minors", changes no result: such material is already
sexual material harmful to minors (§ 129B.001(1)). -/
def versioned : List (Code × String) := cites

/-! ## Versions -/

/-- The two texts of the chapter. -/
inductive Version where
  /-- H.B. 1181 (2023), from 1 September 2023. -/
  | hb1181
  /-- As amended by H.B. 581 (2025), from 1 September 2025. -/
  | hb581
  deriving DecidableEq, Repr

/-- The day each text took effect. -/
def Version.since : Version → Day
  | .hb1181 => date 2023 9 1
  | .hb581 => date 2025 9 1

/-- The text in force on `d`; `none` before the chapter existed. -/
def versionOn (d : Day) : Option Version := inForceOn Version.since [.hb1181, .hb581] d

example : versionOn (date 2023 8 31) = none := by decide
example : versionOn (date 2023 9 1) = some .hb1181 := by decide
example : versionOn (date 2025 8 31) = some .hb1181 := by decide
example : versionOn (date 2025 9 1) = some .hb581 := by decide

/-! ## § 129B.001: definitions -/

/-- The kinds of actor § 129B.001(1-a) lists, and two it does not. -/
inductive EntityForm where
  | corporation | limitedLiabilityCompany | partnership | limitedPartnership
  | soleProprietorship
  /-- "other legally recognized business entity" -/
  | otherBusinessEntity
  /-- A person not doing business, as a sole proprietorship or otherwise. -/
  | individualNotInBusiness
  /-- Not a business entity, such as a government body. -/
  | notABusinessEntity
  deriving DecidableEq, Repr

/-- § 129B.001(1-a): "Commercial entity" includes a corporation, limited
liability company, partnership, limited partnership, sole proprietorship, or
other legally recognized business entity. "Includes" enlarges and does not
limit (Gov't Code § 311.005(13)), so the list is not closed: `false` here rests
on the reading in `CaseLaw.listsNotClosed`. -/
def commercialEntity : EntityForm → Bool
  | .individualNotInBusiness | .notABusinessEntity => false
  | _ => true

/-- § 129B.001(3): "an individual younger than 18 years of age". -/
def isMinor (age : Nat) : Bool := age < 18

/-- What material exploits, is devoted to, or principally consists of
depictions of. § 129B.001(6)(B) -/
inductive Subject where
  /-- "a person's pubic hair, anus, or genitals" (i) -/
  | pubicHairAnusOrGenitals
  /-- "or the nipple of the female breast" (i) -/
  | femaleNipple
  /-- "touching, caressing, or fondling of nipples, breasts, buttocks, anuses,
  or genitals" (ii) -/
  | touching
  /-- "sexual intercourse, masturbation, sodomy, bestiality, oral copulation,
  flagellation, excretory functions, exhibitions, or any other sexual act" (iii) -/
  | sexualAct
  /-- A male nipple, not being touched. (i) names only the female breast. -/
  | maleNipple
  /-- Anything else, such as violence. -/
  | somethingElse
  deriving DecidableEq, Repr

/-- § 129B.001(6)(B)(i)–(iii). -/
def listedSubject : Subject → Bool
  | .maleNipple | .somethingElse => false
  | _ => true

/-- What §§ 129B.001(1) and (6) ask about material. -/
structure Material where
  /-- (6)(A), a finding: "the average person applying contemporary community
  standards would find, taking the material as a whole and with respect to
  minors, is designed to appeal to or pander to the prurient interest". -/
  appealsToPrurientInterest : Bool
  /-- (6)(B), a finding: the manner is "patently offensive with respect to
  minors". -/
  patentlyOffensive : Bool
  /-- (6)(B): the matters it "exploits, is devoted to, or principally consists
  of descriptions of actual, simulated, or animated displays or depictions of". -/
  subjects : List Subject
  /-- (6)(C), a finding: "taken as a whole, lacks serious literary, artistic,
  political, or scientific value for minors". -/
  lacksSeriousValueForMinors : Bool
  /-- (1): "computer-generated" material "produced, adapted, or modified using
  an artificial intelligence application or other computer software". -/
  computerGenerated : Bool := false
  /-- (1): "a person is recognizable as an actual person by the person's face,
  likeness, or other distinguishing characteristic". -/
  recognizableActualPerson : Bool := false
  deriving DecidableEq, Repr

/-- § 129B.001(6): "Sexual material harmful to minors" "includes any material
that" meets (A), (B) and (C). The three are treated as the whole test
(`CaseLaw.listsNotClosed`). -/
def harmfulToMinors (m : Material) : Bool :=
  m.appealsToPrurientInterest && m.patentlyOffensive && m.subjects.any listedSubject
    && m.lacksSeriousValueForMinors

/-- § 129B.001(1): "Artificial sexual material harmful to minors". -/
def artificialHarmfulToMinors (m : Material) : Bool :=
  harmfulToMinors m && m.computerGenerated && m.recognizableActualPerson

/-- A wholly invented person is not "recognizable as an actual person". -/
theorem artificial_needs_actual_person (m : Material) (h : m.recognizableActualPerson = false) :
    artificialHarmfulToMinors m = false := by
  simp [artificialHarmfulToMinors, h]

/-- Where a news-gathering employee works. § 129B.001(4) -/
inductive NewsEmployer where
  /-- "a newspaper, news publication, or news source ... of current news and
  public interest" (A) -/
  | newspaperOrNewsSource
  /-- (B) -/
  | radioOrTelevisionStation
  | cableTelevisionOperator
  | wireService
  | somethingElse
  deriving DecidableEq, Repr

structure NewsEmployee where
  employer : NewsEmployer
  /-- "acting within the course and scope of that employment" -/
  actingWithinScope : Bool
  /-- "can provide documentation of that employment" -/
  canDocumentEmployment : Bool
  deriving DecidableEq, Repr

/-- § 129B.001(4): the "News-gathering organization" definition, which lists
employees. It "includes" them; whom else it takes in is not said. -/
def newsGatheringOrganization (e : NewsEmployee) : Bool :=
  e.employer != .somethingElse && e.actingWithinScope && e.canDocumentEmployment

/-! ## § 129B.005: applicability -/

/-- Who only carries the content. § 129B.005(b) -/
inductive AccessRole where
  | internetServiceProvider
  /-- "its affiliates or subsidiaries" -/
  | ispAffiliateOrSubsidiary
  | searchEngine
  | cloudServiceProvider
  | somethingElse
  deriving DecidableEq, Repr

structure Access where
  role : AccessRole
  /-- The claim against it is "solely for providing access or connection to or
  from a website or other information or content on the Internet" or on a
  system "not under that provider's control". -/
  solelyProvidesAccess : Bool
  /-- It is "responsible for the creation of the content". -/
  responsibleForCreation : Bool
  deriving DecidableEq, Repr

/-- § 129B.005(b): may not be held to have violated the chapter. -/
def s129B005b (a : Access) : Bool :=
  a.role != .somethingElse && a.solelyProvidesAccess && !a.responsibleForCreation

/-! ## § 129B.002(a): which websites -/

/-- What § 129B.002(a) asks about a publisher and its website. -/
structure Site where
  entity : EntityForm
  /-- "publishes or distributes": makes information available on a publicly
  available website (§ 129B.001(5)), or issues, sells, gives, provides,
  delivers, transfers, transmutes, circulates or disseminates it
  (§ 129B.001(2)). -/
  publishesOrDistributes : Bool
  /-- A finding of mental state: "knowingly and intentionally". -/
  knowingAndIntentional : Bool
  /-- "on an Internet website, including a social media platform". -/
  onInternetWebsite : Bool := true
  /-- How much of the material is sexual material harmful to minors. -/
  harmfulUnits : Nat
  /-- All the material, counted in the same units. The statute names no unit. -/
  totalUnits : Nat
  /-- § 129B.005(a), a finding: "a bona fide news or public interest broadcast,
  website video, report, or event". -/
  bonaFideNewsOrPublicInterest : Bool := false
  /-- Set when the entity's only part is as a § 129B.005(b) provider. -/
  access : Option Access := none
  deriving DecidableEq, Repr

/-- "more than one-third of which is sexual material harmful to minors". -/
def moreThanOneThird (s : Site) : Bool := s.totalUnits < 3 * s.harmfulUnits

/-- § 129B.005(a)–(b). -/
def siteExempt (s : Site) : Bool :=
  s.bonaFideNewsOrPublicInterest || s.access.any s129B005b

/-- § 129B.002(a): the website "shall use reasonable age verification methods". -/
def s129B002a (s : Site) : Bool :=
  commercialEntity s.entity && s.publishesOrDistributes && s.knowingAndIntentional
    && s.onInternetWebsite && moreThanOneThird s && !siteExempt s

/-- "More than": a site exactly one third harmful material is not reached. -/
theorem exactly_one_third_not_covered (s : Site) (h : s.totalUnits = 3 * s.harmfulUnits) :
    s129B002a s = false := by
  have : moreThanOneThird s = false := by
    simp [moreThanOneThird]; omega
  simp [s129B002a, this]

/-- The share is of the whole, so enough other material takes any site out of
(a), with the harmful material unchanged. -/
theorem enough_other_material_escapes (s : Site) :
    ∃ k, s129B002a { s with totalUnits := s.totalUnits + k } = false := by
  refine ⟨3 * s.harmfulUnits, ?_⟩
  have : moreThanOneThird { s with totalUnits := s.totalUnits + 3 * s.harmfulUnits } = false := by
    simp [moreThanOneThird]
  simp [s129B002a, this]

/-! ## § 129B.002(a-1), (a-2): artificial intelligence tools -/

/-- The "technological tools" (a-2)(2) names. The list follows "such as", so it
is not exhaustive. -/
inductive Safeguard where
  | trainingToIdentifySexualMaterial
  | effectiveReportingTools
  | filteringLikelySexualMaterial
  | filteringAIContentBeforeShown
  | filteringTrainingDataset
  | otherTechnologicalTool
  deriving DecidableEq, Repr

/-- What §§ 129B.002(a-1)–(a-2) and 129B.0045 ask about a tool. -/
structure Tool where
  entity : EntityForm
  /-- "operates an Internet website with a publicly accessible tool". -/
  websiteWithPublicTool : Bool
  /-- "otherwise makes publicly available an application". -/
  publiclyAvailableApplication : Bool
  /-- The tool can create sexual material harmful to minors, of anyone or no one. -/
  canCreateHarmful : Bool
  /-- It can create *artificial* such material: an actual person is
  recognizable (§ 129B.001(1)). -/
  canCreateArtificial : Bool
  /-- (a-2)(1): terms or use policies prohibit "the generation of artificial
  sexual material harmful to minors". -/
  termsProhibitArtificial : Bool := false
  /-- (a-2)(1): they "must be acknowledged before a user is granted access". -/
  acknowledgedBeforeAccess : Bool := false
  /-- (a-2)(2): the "affirmative steps to limit the creation" actually taken. -/
  safeguards : List Safeguard := []
  /-- Set when the entity's only part is as a § 129B.005(b) provider. -/
  access : Option Access := none
  deriving DecidableEq, Repr

/-- § 129B.002(a-1), the tools described. The website limb says "artificial
sexual material"; the application limb says "an application for creating sexual
material harmful to minors", without "artificial". -/
def toolDescribed (t : Tool) : Bool :=
  (t.websiteWithPublicTool && t.canCreateArtificial)
    || (t.publiclyAvailableApplication && (t.canCreateHarmful || t.canCreateArtificial))

/-- § 129B.002(a-2): (1) the prohibition and (2) the affirmative steps. -/
def s129B002a2 (t : Tool) : Bool :=
  t.termsProhibitArtificial && t.acknowledgedBeforeAccess && !t.safeguards.isEmpty

/-- § 129B.005(b) for a tool. § 129B.005(a) excepts a "broadcast, website video,
report, or event", none of which is a tool. -/
def toolExempt (t : Tool) : Bool := t.access.any s129B005b

/-- § 129B.002(a-1), with its exception. No one-third share and no "knowingly
and intentionally". -/
def s129B002a1 (t : Tool) : Bool :=
  commercialEntity t.entity && toolDescribed t && !s129B002a2 t && !toolExempt t

/-- Does the website have to verify age on `d`? (a) reads the same in both texts. -/
def siteMustVerifyOn (d : Day) (s : Site) : Option Bool :=
  (versionOn d).map fun _ => s129B002a s

/-- Does the tool have to verify age on `d`? Subsection (a-1) dates from 2025. -/
def toolMustVerifyOn (d : Day) (t : Tool) : Option Bool :=
  (versionOn d).map fun
    | .hb1181 => false
    | .hb581 => s129B002a1 t

/-- A website that draws only invented people, and nothing more. -/
def inventedPeopleSite : Tool :=
  { entity := .corporation
    websiteWithPublicTool := true
    publiclyAvailableApplication := false
    canCreateHarmful := true
    canCreateArtificial := false }

/-- The same generator offered as an application. -/
def inventedPeopleApp : Tool :=
  { inventedPeopleSite with websiteWithPublicTool := false, publiclyAvailableApplication := true }

/-- The website is not reached: the website limb asks for artificial material. -/
example : s129B002a1 inventedPeopleSite = false := by decide

/-- The application is reached by the second limb, though its output is not
"artificial" material as defined, and § 129B.0045 does not reach it. -/
example : s129B002a1 inventedPeopleApp = true := by decide

/-- (a-2) asks only for a prohibition of *artificial* material, so the
application may leave invented-person material open and still be excepted. -/
example :
    s129B002a1 { inventedPeopleApp with
      termsProhibitArtificial := true
      acknowledgedBeforeAccess := true
      safeguards := [.effectiveReportingTools] } = false := by decide

/-! ## § 129B.003: reasonable age verification methods -/

/-- What a "transactional data" method relies on. § 129B.001(7): a record that
"documents an exchange, agreement, or transfer", including "records from
mortgage, education, and employment entities". -/
inductive TransactionSource where
  | mortgageRecords | educationRecords | employmentRecords
  | otherExchangeRecords
  /-- Not a record of any exchange, agreement or transfer. -/
  | notTransactional
  deriving DecidableEq, Repr

/-- One way a visitor can be let through. -/
inductive Method where
  /-- (b)(1): "information stored on a digital network that may be accessed by a
  commercial entity and that serves as proof of the identity of an individual"
  (§ 129B.003(a)). The Supreme Court noted the State's concession that Texas had
  no state-issued digital identification, and assumed no other qualified. -/
  | digitalIdentification
  /-- (b)(2)(A): a commercial age verification system using government-issued
  identification. -/
  | systemGovernmentID
  /-- (b)(2)(B): a system using "a commercially reasonable method that relies on
  public or private transactional data". Commercial reasonableness is a finding. -/
  | systemTransactionalData (source : TransactionSource) (commerciallyReasonable : Bool)
  /-- A button or a typed birth date. -/
  | selfDeclaration
  /-- Estimating age from a face, with no identification or records. (b) does
  not name it. In the Supreme Court the parties disputed whether the statute
  allows "newer biometric methods of age verification, like face scans"; Texas
  said it does, and the Court did not decide (606 U.S. 461, footnote 14).
  See `CaseLaw.biometricMethods`. -/
  | facialAgeEstimation
  | somethingElse
  deriving DecidableEq, Repr

/-- § 129B.003(b): is this one of the listed methods? -/
def reasonableMethod : Method → Bool
  | .digitalIdentification | .systemGovernmentID => true
  | .systemTransactionalData source reasonable => source != .notTransactional && reasonable
  | _ => false

/-- What stands between a visitor and the material or tool. -/
structure Gate where
  /-- Every way through that is open to a visitor; empty when there is no check. -/
  routes : List Method
  /-- The age, in completed years, from which the check lets a person through:
  whoever it shows to be younger, or cannot show to be that old, is kept out.
  0 if it keeps no one out. -/
  admitsFromAge : Nat
  deriving DecidableEq, Repr

/-- § 129B.002(a), (a-1): the methods are used "to verify that an individual
attempting to access the material is 18 years of age or older". -/
def Gate.refusesUnder18 (g : Gate) : Bool := 18 ≤ g.admitsFromAge

/-- The entity "shall require an individual to" do (b)(1) or (b)(2), and verify
that the individual is 18 or older. One unlisted way through means the
individual is not required to use a listed one. -/
def complies (g : Gate) : Bool :=
  !g.routes.isEmpty && g.routes.all reasonableMethod && g.refusesUnder18

/-- **The age the check is set to matters.** Government identification checked
for 17 does not verify that the individual "is 18 years of age or older";
checked for 18, or for 21, it does. -/
example : complies { routes := [.systemGovernmentID], admitsFromAge := 17 } = false ∧
    complies { routes := [.systemGovernmentID], admitsFromAge := 18 } = true ∧
    complies { routes := [.systemGovernmentID], admitsFromAge := 21 } = true := by decide

/-- A self-declaration route defeats the gate, whatever else is offered. -/
theorem self_declaration_never_complies (g : Gate) (h : Method.selfDeclaration ∈ g.routes) :
    complies g = false := by
  have : g.routes.all reasonableMethod = false := by
    rw [List.all_eq_false]; exact ⟨_, h, by decide⟩
  simp [complies, this]

/-- Likewise facial age estimation, **on the assumed reading** that it is not
one of the listed methods (`CaseLaw.biometricMethods`; Texas has read the
statute the other way). -/
theorem facial_estimation_does_not_comply_as_assumed (g : Gate) (h : Method.facialAgeEstimation ∈ g.routes) :
    complies g = false := by
  have : g.routes.all reasonableMethod = false := by
    rw [List.all_eq_false]; exact ⟨_, h, by decide⟩
  simp [complies, this]

/-- Whom § 129B.003(b) itself tells to require a method. As enacted in 2023 it
spoke to any commercial entity "that knowingly and intentionally publishes or
distributes material on an Internet website", with no one-third share; H.B. 581
replaced those words with "required to use reasonable age verification methods
under Section 129B.002". -/
def s129B003bSite : Version → Site → Bool
  | .hb1181, s => commercialEntity s.entity && s.publishesOrDistributes && s.knowingAndIntentional
      && s.onInternetWebsite && !siteExempt s
  | .hb581, s => s129B002a s

/-- § 129B.003(b)'s own reach on `d`. -/
def s129B003bSiteOn (d : Day) (s : Site) : Option Bool :=
  (versionOn d).map (s129B003bSite · s)

/-- **A double answer in the 2023 text.** A website with no sexual material at
all was outside § 129B.002(a) and within the words of § 129B.003(b). -/
example :
    let shop : Site := { entity := .corporation, publishesOrDistributes := true,
                         knowingAndIntentional := true, harmfulUnits := 0, totalUnits := 100 }
    s129B002a shop = false ∧ s129B003bSite .hb1181 shop = true ∧
      s129B003bSite .hb581 shop = false := by decide

/-- Is the website operating in violation of the verification requirement on `d`? -/
def siteViolatesOn (d : Day) (s : Site) (g : Gate) : Option Bool :=
  (siteMustVerifyOn d s).map fun must => must && !complies g

/-- The same for a tool. -/
def toolViolatesOn (d : Day) (t : Tool) (g : Gate) : Option Bool :=
  (toolMustVerifyOn d t).map fun must => must && !complies g

/-! ## § 129B.002(b): no retention -/

/-- Who performed the verification. -/
inductive Verifier where
  | theEntity
  /-- "a third party that performs the age verification" -/
  | thirdParty
  /-- Someone who did not perform the required verification, though it holds
  the information. Anyone outside the entity who did perform it is a
  `thirdParty`. -/
  | someoneElse
  deriving DecidableEq, Repr

structure Retention where
  verifier : Verifier
  /-- Keeps "any identifying information of the individual". The chapter does
  not define the term or give any period or exception. -/
  retainsIdentifyingInformation : Bool
  /-- Instances of retention, for § 129B.006(b)(2). -/
  instances : Nat := 1
  deriving DecidableEq, Repr

/-- § 129B.002(b), for a website's required verification. -/
def s129B002bSite (s : Site) (r : Retention) : Bool :=
  s129B002a s && r.verifier != .someoneElse && r.retainsIdentifyingInformation

/-- § 129B.002(b), for a tool's: "or (a-1)" was added in 2025. -/
def s129B002bTool (t : Tool) (r : Retention) : Bool :=
  s129B002a1 t && r.verifier != .someoneElse && r.retainsIdentifyingInformation

/-- **A gap.** (b) binds verification "required by" (a). A site that is not
covered and verifies age anyway is not forbidden by this chapter to keep what
it collects. -/
theorem voluntary_verification_not_reached (s : Site) (r : Retention) (h : s129B002a s = false) :
    s129B002bSite s r = false := by
  simp [s129B002bSite, h]

/-! ## The district court's order, before the appeal -/

/-- Was the district court's preliminary injunction of 31 August 2023, against
enforcing "any provision of H.B. 1181", operating on `d` as to age
verification? It was administratively stayed on 19 September 2023, stayed
pending appeal, and vacated as to age verification on 7 March 2024. Whether
violations in the days before the stay can be pursued afterwards is
`CaseLaw.beforeTheStay`. -/
def verificationOrderInForceOn (d : Day) : Bool :=
  date 2023 8 31 ≤ d && d < date 2023 9 19

example : verificationOrderInForceOn (date 2023 9 1) = true := by decide
example : verificationOrderInForceOn (date 2023 9 19) = false := by decide
example : verificationOrderInForceOn (date 2025 9 1) = false := by decide

/-! ## § 129B.004: health warnings

Words still in the code, enforcement enjoined. -/

/-- The notices a site shows. Sizes are the smallest point size at which all the
required text appears; 0 if any of it is missing. -/
structure Notices where
  /-- The three "TEXAS HEALTH AND HUMAN SERVICES WARNING" notices on the
  landing page. (1) -/
  landingPagePoint : Nat
  /-- The same across "all advertisements for that Internet website"; `none` if
  there are no advertisements. (1) -/
  advertisementPoint : Option Nat := none
  /-- The "U.S. SUBSTANCE ABUSE AND MENTAL HEALTH SERVICES ADMINISTRATION
  HELPLINE" notice (1-800-662-HELP) at the bottom of every page. (2) -/
  everyPagePoint : Nat
  deriving DecidableEq, Repr

/-- § 129B.004(1): "in 14-point font or larger". -/
def s129B004_1 (n : Notices) : Bool :=
  14 ≤ n.landingPagePoint && n.advertisementPoint.all (14 ≤ ·)

/-- § 129B.004(2). -/
def s129B004_2 (n : Notices) : Bool := 14 ≤ n.everyPagePoint

/-- *Free Speech Coalition v. Paxton* (5th Cir. 2024): the health warnings. A
preliminary injunction, not a final judgment: the holding is that the
plaintiffs were likely to succeed. It is recorded as `facial` because the
challenge was facial and the order enjoins the Attorney General, the only
enforcer, generally. -/
def fscWarnings : Invalidation where
  target := (.CP, "129B.004")
  provision := ""
  citation := "Free Speech Coalition, Inc. v. Paxton, 95 F.4th 263 (5th Cir. 2024)"
  court := .federal
  decided := date 2024 3 7
  facial := true
  words := "Thus, Texas fails the fourth prong of Central Hudson, making the health warnings \
    unconstitutionally compelled commercial speech."
  holding := "Preliminary injunction against enforcing the health warnings affirmed: they \
    compel commercial speech in violation of the First Amendment. The Supreme Court did not \
    review this part; no order lifting it was found on 2026-12-11."

/-- Do the words of § 129B.004 reach a failure here on `d`? The duty is laid on
sites required to verify under § 129B.002(a), not on (a-1) tools. -/
def warningsTextViolatedOn (d : Day) (s : Site) (n : Notices) : Option Bool :=
  (versionOn d).map fun _ => s129B002a s && !(s129B004_1 n && s129B004_2 n)

/-- May the failure be enforced, as things now stand? The words, less the
injunction. See `CaseLaw.warningsWhileStayed` for the months the district
court's order was stayed. -/
def warningsEnforceableOn (d : Day) (s : Site) (n : Notices) : Option Bool :=
  (warningsTextViolatedOn d s n).map fun t => t && !(barred [fscWarnings] (.CP, "129B.004") d)

theorem warnings_never_enforceable (d : Day) (s : Site) (n : Notices) :
    warningsEnforceableOn d s n ≠ some true := by
  have h : barred [fscWarnings] (.CP, "129B.004") d = true := by
    simp [barred, fscWarnings, Invalidation.bars]
  cases hv : warningsTextViolatedOn d s n <;> simp [warningsEnforceableOn, hv, h]

/-! ## § 129B.0045: the source of artificial material -/

/-- "an individual used as a source for the material". -/
structure Source where
  /-- Age in years. -/
  age : Nat
  /-- "has consented to the use of the individual's face ..." -/
  consentedFace : Bool
  /-- "... and body as a source for the material". -/
  consentedBody : Bool
  deriving DecidableEq, Repr

/-- § 129B.0045(a)(1)–(2). -/
def sourcePermitted (p : Source) : Bool := !isMinor p.age && p.consentedFace && p.consentedBody

/-- § 129B.0045(a)–(b): the tools that must ensure it. Both limbs say
"artificial"; a tool described by § 129B.002(a-2) is excepted. -/
def sourceDutyReaches (t : Tool) : Bool :=
  commercialEntity t.entity && (t.websiteWithPublicTool || t.publiclyAvailableApplication)
    && t.canCreateArtificial && !s129B002a2 t && !toolExempt t

/-- Is using this person as a source a violation on `d`? § 129B.0045 dates from 2025. -/
def sourceViolationOn (d : Day) (t : Tool) (p : Source) : Option Bool :=
  (versionOn d).map fun
    | .hb1181 => false
    | .hb581 => sourceDutyReaches t && !sourcePermitted p

/-- A tool with the (a-2) prohibition and one safeguard owes nothing under
§ 129B.0045, whoever is in fact depicted. -/
theorem a2_tool_owes_no_source_duty (t : Tool) (h : s129B002a2 t = true) :
    sourceDutyReaches t = false := by
  simp [sourceDutyReaches, h]

/-! ## § 129B.006: civil penalty and injunction -/

/-- What § 129B.006(a) asks of a suit. -/
structure Suit where
  /-- Only "the attorney general may bring an action". -/
  broughtByAttorneyGeneral : Bool
  /-- "believes that an entity is knowingly violating or has knowingly violated
  this chapter". -/
  believesKnowingViolation : Bool
  inPublicInterest : Bool
  /-- The county of the district court. -/
  county : String
  /-- The Texas county of the entity's principal place of business; `none` if it
  is not in Texas. -/
  principalPlaceCounty : Option String := none
  deriving DecidableEq, Repr

/-- § 129B.006(a): who may sue, on what, and where. -/
def s129B006a (x : Suit) : Bool :=
  x.broughtByAttorneyGeneral && x.believesKnowingViolation && x.inPublicInterest
    && (x.county == "Travis" || x.principalPlaceCounty == some x.county)

/-- The chapter gives no one but the Attorney General an action. -/
theorem no_private_action (x : Suit) (h : x.broughtByAttorneyGeneral = false) :
    s129B006a x = false := by
  simp [s129B006a, h]

/-- The sections whose violation § 129B.006(b) gives a civil penalty for.
§ 129B.004 is in neither text; a suit to enjoin, under (a), reaches "this
chapter". -/
def penalizedSections : Version → List String
  | .hb1181 => ["129B.002", "129B.003"]
  | .hb581 => ["129B.002", "129B.003", "129B.0045"]

theorem warnings_carry_no_civil_penalty (v : Version) : "129B.004" ∉ penalizedSections v := by
  cases v <;> decide

/-- What § 129B.006(b) counts. -/
structure PenaltyFacts where
  /-- Days the entity operated the website or made the application available "in
  violation of the age verification requirements". (b)(1) -/
  daysInViolation : Nat
  /-- "$10,000 per instance when the entity retains identifying information".
  (b)(2) The entity is the one being penalized; on a vendor's copies see
  `CaseLaw.vendorRetentionPenalty`. -/
  retentionInstances : Nat := 0
  /-- Minors who accessed harmful material "because of the entity's violation of
  the age verification requirements". (b)(3) -/
  minorsAccessed : Nat := 0
  deriving DecidableEq, Repr

/-- The most the civil penalty may be: "not more than the total, if applicable",
of (1) $10,000 per day, (2) $10,000 per instance, and (3) "an additional amount
of not more than $250,000" if one or more minors accessed.

**A gap.** None of (b)(1)–(3) counts a source who did not consent or was a
minor, so a violation of § 129B.0045 alone adds nothing here, although (b) names
that section. See `CaseLaw.sourceViolationPenalty`. -/
def penaltyCeiling (p : PenaltyFacts) : Cents :=
  p.daysInViolation * 10_000_00 + p.retentionInstances * 10_000_00
    + (if 0 < p.minorsAccessed then 250_000_00 else 0)

/-- The (b)(3) amount is for "one or more minors": it does not grow with their
number. -/
theorem minors_do_not_multiply (p : PenaltyFacts) (n : Nat) :
    penaltyCeiling { p with minorsAccessed := n + 1 }
      = penaltyCeiling { p with minorsAccessed := 1 } := by
  simp [penaltyCeiling]

/-- A day without verification, with a minor getting through. -/
example : penaltyCeiling { daysInViolation := 1, minorsAccessed := 3 } = 260_000_00 := by decide

/-- § 129B.006(c): what the amount "shall be based on". The statute gives no
weights. -/
def penaltyFactors : List String :=
  ["the seriousness of the violation, including the nature, circumstances, extent, and gravity",
   "the history of previous violations",
   "the amount necessary to deter a future violation",
   "the economic effect of a penalty on the entity",
   "the entity's knowledge that the act constituted a violation",
   "any other matter that justice may require"]

/-! ## Open questions -/

namespace CaseLaw

def oneThirdMeasure : OpenQuestion where
  sections := [(.CP, "129B.002")]
  question := "In what units is 'more than one-third' counted (files, pages, minutes, bytes), and \
    does the share measure the website or the material the entity publishes?"
  assumed := "One count of the website's material, in units the caller chooses (`moreThanOneThird`)."

/-- *Free Speech Coalition v. Paxton* (U.S. 2025), footnote 7, leaves this open. -/
def wholeSite : OpenQuestion where
  sections := [(.CP, "129B.002")]
  question := "Must a covered website verify age for all its content, or may it verify only for \
    the sexual material harmful to minors?"
  assumed := "One gate for the website as a whole (`Gate`)."

/-- The same footnote leaves this open too. -/
def whichMinors : OpenQuestion where
  sections := [(.CP, "129B.001")]
  question := "Must material be harmful to all minors, including 17-year-olds, or only to some \
    minor, however young?"
  assumed := "Neither: the findings of § 129B.001(6) are inputs (`Material`)."

def inHouseSystem : OpenQuestion where
  sections := [(.CP, "129B.003")]
  question := "Is a website's own check of government identification or transactional data a \
    'commercial age verification system'?"
  assumed := "Yes, as the Supreme Court's description that the entity may verify itself suggests \
    (`systemGovernmentID` asks nothing about who runs it)."

def toolForCreating : OpenQuestion where
  sections := [(.CP, "129B.002"), (.CP, "129B.0045")]
  question := "Is a general-purpose image or video generator a tool or application 'for creating' \
    the material because it can be made to?"
  assumed := "Yes: capability counts (`Tool.canCreateHarmful`, `Tool.canCreateArtificial`)."

def warningsWhileStayed : OpenQuestion where
  sections := [(.CP, "129B.004"), (.CP, "129B.006")]
  question := "May the Attorney General seek relief for missing warnings during the months the \
    order enjoining them was stayed (from 19 September 2023 until the Fifth Circuit's ruling took \
    effect)? A petition filed in February 2024 pleaded the warnings."
  assumed := "Not recorded as possible: `warningsEnforceableOn` applies the injunction to every day."

def beforeTheStay : OpenQuestion where
  sections := [(.CP, "129B.002"), (.CP, "129B.006")]
  question := "May penalties be recovered for missing age verification from 1 to 18 September \
    2023, while the district court's order, later vacated as to age verification, was in force?"
  assumed := "Not decided by any definition: the rules say what the words required, and \
    `verificationOrderInForceOn` records the order."

/-- The order names only the Attorney General and is not limited by its words to
the plaintiffs, except on § 230. -/
def warningsForNonParties : OpenQuestion where
  sections := [(.CP, "129B.004")]
  question := "Does the preliminary injunction against the health warnings protect a business that \
    is not (or is no longer) a plaintiff in that suit?"
  assumed := "Yes: `fscWarnings` is recorded as `facial`, barring enforcement against every site."

/-- *Free Speech Coalition v. Paxton* (U.S. 2025), footnote 14, leaves this open. -/
def biometricMethods : OpenQuestion where
  sections := [(.CP, "129B.003")]
  question := "Does § 129B.003(b) allow biometric methods such as face scans? Texas told the \
    Supreme Court it does; the plaintiffs said it does not."
  assumed := "No: (b) names only digital identification and commercial systems using government \
    identification or transactional data (`reasonableMethod`)."

def sourceViolationPenalty : OpenQuestion where
  sections := [(.CP, "129B.0045"), (.CP, "129B.006")]
  question := "Is the source age and consent rule of § 129B.0045 one of 'the age verification \
    requirements' that § 129B.006(b)(1) and (3) price, so that violating it carries a penalty?"
  assumed := "No: the days and minors counted are those of §§ 129B.002–.003 (`penaltyCeiling`)."

def listsNotClosed : OpenQuestion where
  sections := [(.CP, "129B.001")]
  question := "§ 129B.001(1-a), (4) and (6) each say 'includes', which Gov't Code § 311.005(13) \
    makes a term of enlargement. What outside the listed items is a 'commercial entity' (a \
    government body, a person not doing business), a 'news-gathering organization', or 'sexual \
    material harmful to minors'?"
  assumed := "Nothing: `commercialEntity`, `newsGatheringOrganization` and `harmfulToMinors` answer \
    yes only for what is listed."

def vendorRetentionPenalty : OpenQuestion where
  sections := [(.CP, "129B.002"), (.CP, "129B.006")]
  question := "§ 129B.006(b)(2) sets the amount for instances 'when the entity retains identifying \
    information'. Do copies kept by a website's verification vendor count against the website, or \
    only against the vendor?"
  assumed := "Not decided by any definition: `penaltyCeiling` adds whatever count the caller \
    attributes to the entity (`PenaltyFacts.retentionInstances`)."

def texasVisitors : OpenQuestion where
  sections := [(.CP, "129B.002")]
  question := "The chapter states no territorial limit. Which visitors must be verified, and does \
    a site that refuses every connection from Texas owe anything?"
  assumed := "The definitions do not ask where anyone is: `Gate.routes` are the ways through open \
    to the visitors the chapter reaches."

theorem oneThirdMeasure_settled : Settled oneThirdMeasure := sorry
theorem wholeSite_settled : Settled wholeSite := sorry
theorem whichMinors_settled : Settled whichMinors := sorry
theorem inHouseSystem_settled : Settled inHouseSystem := sorry
theorem toolForCreating_settled : Settled toolForCreating := sorry
theorem warningsWhileStayed_settled : Settled warningsWhileStayed := sorry
theorem beforeTheStay_settled : Settled beforeTheStay := sorry
theorem warningsForNonParties_settled : Settled warningsForNonParties := sorry
theorem biometricMethods_settled : Settled biometricMethods := sorry
theorem sourceViolationPenalty_settled : Settled sourceViolationPenalty := sorry
theorem listsNotClosed_settled : Settled listsNotClosed := sorry
theorem vendorRetentionPenalty_settled : Settled vendorRetentionPenalty := sorry
theorem texasVisitors_settled : Settled texasVisitors := sorry

end CaseLaw

end TxLaw.Rules.CP.AgeVerification
