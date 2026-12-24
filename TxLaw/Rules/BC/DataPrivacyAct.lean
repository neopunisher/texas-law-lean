import TxLaw.Rules.Core

/-!
# Business & Commerce Code ch. 541: the Texas Data Privacy and Security Act

Written from the official text as downloaded (current through 2025). Added by
H.B. 4 (88th Leg., 2023), in force 1 July 2024; § 541.055(e) (authorized
agents) in force 1 January 2025 (H.B. 4 § 7); the artificial-intelligence words
of § 541.104(a)(2) added 1 January 2026 (H.B. 149) and not modelled.

Three passes:

1. **Types** – the business, the data, a consumer's request, the attorney
   general's notice.
2. **The text, clause by clause** – §§ 541.001 (definitions that decide
   outcomes), .002–.004, .051–.055, .101–.103, .105–.107, .154–.156.
3. **Statements and proofs** – including the places where the text leaves the
   answer open.

Deadlines are counted in calendar days under Gov't Code § 311.014 (first day
excluded, a last day on a Saturday, Sunday or legal holiday moves to the next
day that is not); ch. 311 applies because the chapter was enacted by the 88th
Legislature (§ 311.002). Which days are legal holidays is a parameter (`off`).

The federal terms the chapter borrows (HIPAA "covered entity",
Gramm-Leach-Bliley, the SBA's "small business") are facts the user supplies.

Not modelled: the general controller duties of § 541.101(a) (collection limits,
data security) and (b)(1)–(3) (new purposes, unlawful discrimination,
retaliation) and (c); the contents of the privacy notice (§ 541.102(a)); the AG
complaint link owed on a denied appeal (§ 541.053(d)); the rule that a contract
waiving consumer rights is void (§ 541.054); processor duties and contracts
(§ 541.104); the opt-out technology rules (§ 541.055(f)); the contents of an
assessment (§ 541.105(b)); §§ 541.106(a), (d) on deidentified data; and the
exceptions for legal compliance, security, research, internal operations and
disclosure to another controller (§§ 541.201–.204), any of which can excuse
what a definition here would require. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.DataPrivacyAct

def cites : List (Code × String) :=
  [(.BC, "541.001"), (.BC, "541.002"), (.BC, "541.003"), (.BC, "541.004"), (.BC, "541.051"),
   (.BC, "541.052"), (.BC, "541.053"), (.BC, "541.055"), (.BC, "541.101"),
   (.BC, "541.102"), (.BC, "541.103"), (.BC, "541.105"), (.BC, "541.106"), (.BC, "541.107"),
   (.BC, "541.151"), (.BC, "541.154"), (.BC, "541.155"), (.BC, "541.156")]
#guard citesExist cites

/-- The day ch. 541 took effect. H.B. 4 § 7(a) -/
def effective : Day := date 2024 7 1
/-- The day § 541.055(e) took effect. H.B. 4 § 7(b) -/
def agentsEffective : Day := date 2025 1 1

/-! ## 1. Types -/

/-- What §§ 541.001(9), (16), (18), (30) and 541.002 ask about the person. -/
structure Business where
  /-- § 541.002(a)(1): "conducts business in this state". -/
  conductsBusinessInTexas : Bool := false
  /-- § 541.002(a)(1): "produces a product or service consumed by residents of this state". -/
  productConsumedByTexans : Bool := false
  /-- § 541.002(a)(2): "processes or engages in the sale of personal data". -/
  processesOrSellsPersonalData : Bool := true
  /-- § 541.002(a)(3): a small business "as defined by the United States Small
  Business Administration" (an external standard, supplied). -/
  sbaSmallBusiness : Bool := false
  /-- (b)(1), § 541.001(30): a department, board, agency or university system of state government. -/
  stateAgency : Bool := false
  /-- (b)(1) -/
  politicalSubdivision : Bool := false
  /-- (b)(2): "a financial institution or data subject to Title V, Gramm-Leach-Bliley Act". -/
  glbaFinancialInstitution : Bool := false
  /-- (b)(3): a HIPAA covered entity or business associate governed by 45 C.F.R. Parts 160 and 164. -/
  hipaaEntity : Bool := false
  /-- § 541.001(18)(A): a corporation under Business Organizations Code chs. 20 and 22. -/
  texasNonprofitCorporation : Bool := false
  /-- § 501(c) paragraph under which it is exempt from federal tax, if it is. (18)(B), (D) -/
  irc501c : Option Nat := none
  /-- § 541.001(18)(C): a political organization. -/
  politicalOrganization : Bool := false
  /-- § 541.001(18)(D)(ii): "described by Section 701.052(a), Insurance Code". -/
  describedByInsurance701052 : Bool := false
  /-- (b)(5) -/
  higherEducation : Bool := false
  /-- (b)(6): an electric utility, power generation company or retail electric provider. -/
  electricity : Bool := false
  deriving DecidableEq, Repr

/-- What the chapter's definitions ask about a piece of information and its use. -/
structure Data where
  /-- § 541.001(15), (19): linked or reasonably linkable to a readily identifiable individual. -/
  linkable : Bool := true
  /-- § 541.001(12): deidentified, "cannot reasonably be linked". -/
  deidentified : Bool := false
  /-- § 541.001(27): "lawfully made available through government records". -/
  fromGovernmentRecords : Bool := false
  /-- (27): the business has a reasonable basis to believe it is lawfully public
  through widely distributed media, by the consumer, or by a person the consumer told. -/
  reasonablyBelievedPublic : Bool := false
  /-- (27): "unless the consumer has restricted the information to a specific audience". -/
  restrictedAudience : Bool := false
  /-- (29)(A): reveals racial or ethnic origin, religious beliefs, mental or physical
  health diagnosis, sexuality, or citizenship or immigration status. -/
  revealsProtectedTrait : Bool := false
  /-- (3): generated by automatic measurement of biological characteristics
  (fingerprint, voiceprint, retina or iris, other unique pattern). -/
  biometricMeasurement : Bool := false
  /-- (3): "a physical or digital photograph" or "a video or audio recording", or data made from one. -/
  fromPhotoOrRecording : Bool := false
  /-- (3): "collected, used, or stored for health care treatment, payment, or
  operations" under HIPAA. -/
  forHipaaHealthCare : Bool := false
  /-- Genetic data. (29)(B) -/
  genetic : Bool := false
  /-- (29)(B): processed "for the purpose of uniquely identifying an individual". -/
  toUniquelyIdentify : Bool := false
  /-- Age of the individual the data was collected from ((29)(C): "collected
  from a known child"), if the controller actually knows it or wilfully
  disregards it. (5), (17) -/
  knownAge : Option Nat := none
  /-- (21): the data directly locates the individual within this many feet, if it locates at all. -/
  locatesWithinFeet : Option Nat := none
  /-- (21): content of communications, or utility-metering data. -/
  communicationContentOrMeter : Bool := false
  deriving DecidableEq, Repr

/-- Kinds of information § 541.003 takes out of the chapter, as facts about where
the information is and why. -/
structure Source where
  /-- (1)–(10): HIPAA protected health information, health records, human-subject
  research data and the other health categories. -/
  healthCategory : Bool := false
  /-- (11): activity "regulated by and authorized under the Fair Credit Reporting Act". -/
  fcraRegulated : Bool := false
  /-- (12): handled "in compliance with the Driver's Privacy Protection Act". -/
  dppaCompliant : Bool := false
  /-- (13): regulated by FERPA. -/
  ferpa : Bool := false
  /-- (14): handled in compliance with the Farm Credit Act. -/
  farmCredit : Bool := false
  /-- (15): about an applicant, employee, agent or contractor, "collected and used
  within the context of that role". -/
  workRole : Bool := false
  /-- (16): emergency contact information "used for emergency contact purposes". -/
  emergencyContactUse : Bool := false
  /-- (17): retained to administer benefits relating to a person under (15). -/
  benefitsAdministration : Bool := false
  /-- § 541.002(b)(2), not § 541.003: "data subject to Title V,
  Gramm-Leach-Bliley Act", whoever holds it. -/
  glbaData : Bool := false
  deriving DecidableEq, Repr

/-- The individual the data is about. § 541.001(7) -/
structure Individual where
  /-- "a resident of this state" -/
  texasResident : Bool := true
  /-- "acting only in an individual or household context" (not commercial or employment). -/
  householdContext : Bool := true
  deriving DecidableEq, Repr

/-- What a person did that is said to be consent. § 541.001(6) -/
structure Agreement where
  /-- "a clear affirmative act" -/
  affirmativeAct : Bool := true
  /-- "freely given" -/
  freelyGiven : Bool := true
  /-- "specific" -/
  specific : Bool := true
  /-- "informed" -/
  informed : Bool := true
  /-- "unambiguous" -/
  unambiguous : Bool := true
  /-- (A): acceptance of general terms of use describing processing "along with other, unrelated information". -/
  bundledTermsOfUse : Bool := false
  /-- (B): "hovering over, muting, pausing, or closing a given piece of content". -/
  hoverMutePauseClose : Bool := false
  /-- (C), (10): obtained through an interface subverting choice (a dark pattern). -/
  darkPattern : Bool := false
  deriving DecidableEq, Repr

/-- Who receives data a controller transfers. § 541.001(28) -/
inductive Recipient where
  | processor | providerOfRequestedProduct | affiliate | generalPublic | mergerAcquirer | otherThirdParty
  deriving DecidableEq, Repr

/-- A transfer of personal data by a controller. § 541.001(28) -/
structure Transfer where
  to_ : Recipient
  /-- "for monetary or other valuable consideration" -/
  forConsideration : Bool := true
  /-- (D)(i): the consumer intentionally made it public through a mass media channel. -/
  consumerPublished : Bool := false
  /-- (D)(ii): the consumer restricted it to a specific audience. -/
  restrictedAudience : Bool := false
  deriving DecidableEq, Repr

/-- The five consumer rights of § 541.051(b). -/
inductive Right where
  | confirmAccess | correct | delete | portableCopy
  | optOutTargetedAds | optOutSale | optOutProfiling
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 541.001(18): the four ways to be a "nonprofit organization". A 501(c)(4)
counts only if also described by Insurance Code § 701.052(a) (or incorporated
under chs. 20 and 22). -/
def nonprofit (b : Business) : Bool :=
  b.texasNonprofitCorporation
    || (match b.irc501c with | some n => [3, 6, 12, 19].contains n | none => false)
    || b.politicalOrganization
    || (b.irc501c == some 4 && b.describedByInsurance701052)

/-- § 541.002(b): the chapter does not apply to these. -/
def exemptEntity (b : Business) : Bool :=
  b.stateAgency || b.politicalSubdivision || b.glbaFinancialInstitution || b.hipaaEntity
    || nonprofit b || b.higherEducation || b.electricity

/-- § 541.002(a)(1)–(2): the reach of the chapter before the small-business clause. -/
def reaches (b : Business) : Bool :=
  (b.conductsBusinessInTexas || b.productConsumedByTexans) && b.processesOrSellsPersonalData
    && !exemptEntity b

/-- § 541.002(a)–(b): the chapter applies as a whole. -/
def applies (b : Business) : Bool := reaches b && !b.sbaSmallBusiness

/-- § 541.002(a)(3), § 541.107: a small business is outside the chapter "except to
the extent that Section 541.107 applies". -/
def smallBusinessRuleApplies (b : Business) : Bool := reaches b && b.sbaSmallBusiness

/-- § 541.001(7): "consumer". -/
def consumer (i : Individual) : Bool := i.texasResident && i.householdContext

/-- § 541.001(5): "Child" means younger than 13. -/
def knownChild (d : Data) : Bool := match d.knownAge with | some a => a < 13 | none => false

/-- § 541.001(3): biometric data, without photographs, recordings, or what is
held for HIPAA treatment, payment or operations. -/
def biometricData (d : Data) : Bool :=
  d.biometricMeasurement && !d.fromPhotoOrRecording && !d.forHipaaHealthCare

/-- § 541.001(21): "within a radius of 1,750 feet". -/
def preciseGeolocation (d : Data) : Bool :=
  (match d.locatesWithinFeet with | some r => r ≤ 1750 | none => false)
    && !d.communicationContentOrMeter

/-- § 541.001(27): "publicly available information". The "unless the consumer has
restricted" clause is read as limiting the reasonable-basis branch, not
government records (`CaseLaw.restrictedGovernmentRecord`). -/
def publiclyAvailable (d : Data) : Bool :=
  d.fromGovernmentRecords || (d.reasonablyBelievedPublic && !d.restrictedAudience)

/-- § 541.001(19): "personal data" "includ[es] sensitive data" and excludes
deidentified data and publicly available information. -/
def personalData (d : Data) : Bool := d.linkable && !d.deidentified && !publiclyAvailable d

/-- § 541.001(29): "a category of personal data", which "includes" (A)–(D). -/
def sensitiveData (d : Data) : Bool :=
  personalData d &&
    (d.revealsProtectedTrait
      || ((d.genetic || biometricData d) && d.toUniquelyIdentify)
      || knownChild d
      || preciseGeolocation d)

/-- § 541.003: "The following information is exempt from this chapter"; with
the GLBA data of § 541.002(b)(2). -/
def exemptInformation (s : Source) : Bool :=
  s.healthCategory || s.fcraRegulated || s.dppaCompliant || s.ferpa || s.farmCredit
    || s.workRole || s.emergencyContactUse || s.benefitsAdministration || s.glbaData

/-- Is this information, about this individual, held by this person, covered?
§§ 541.001–.004. `householdActivity` is § 541.004 ("purely personal or household activity"). -/
def covered (b : Business) (i : Individual) (d : Data) (s : Source)
    (householdActivity : Bool := false) : Bool :=
  applies b && consumer i && personalData d && !exemptInformation s && !householdActivity

/-- § 541.001(6): "consent". -/
def consent (a : Agreement) : Bool :=
  a.affirmativeAct && a.freelyGiven && a.specific && a.informed && a.unambiguous
    && !a.bundledTermsOfUse && !a.hoverMutePauseClose && !a.darkPattern

/-- § 541.001(28): "sale of personal data", with exclusions (A)–(E). -/
def sale (t : Transfer) : Bool :=
  t.forConsideration &&
    match t.to_ with
    | .processor | .providerOfRequestedProduct | .affiliate | .mergerAcquirer => false
    | .generalPublic => !(t.consumerPublished && !t.restrictedAudience)
    | .otherThirdParty => !(t.consumerPublished && !t.restrictedAudience)

/-! ### Requests (§§ 541.051–.055) -/

/-- The last day of a period of `n` days after `from_`, moved past Saturdays,
Sundays and the listed legal holidays. Gov't Code § 311.014(a)–(b) -/
def lastDay (from_ : Day) (n : Nat) (off : Holidays := noHolidays) : Day :=
  (from_.plus n).rollPast fun d => isWeekend d || off d

/-- What a controller did about an extension under § 541.052(b). -/
structure Extension where
  /-- The day the controller told the consumer of the extension. -/
  informedOn : Day
  /-- It gave "the reason for the extension". -/
  reasonGiven : Bool := true
  /-- A finding that the extension was "reasonably necessary, taking into account
  the complexity and number of the consumer's requests". -/
  complexityOrNumberWarrants : Bool := true
  deriving DecidableEq, Repr

/-- § 541.052(b): "may extend the response period once by an additional 45 days". -/
def validExtension (received : Day) (e : Extension) (off : Day → Bool := noHolidays) : Bool :=
  decide (e.informedOn ≤ lastDay received 45 off) && e.reasonGiven && e.complexityOrNumberWarrants

/-- § 541.052(b): the last day to respond. -/
def respondBy (received : Day) (ext : Option Extension := none)
    (off : Day → Bool := noHolidays) : Day :=
  match ext with
  | some e => if validExtension received e off then lastDay received 90 off else lastDay received 45 off
  | none => lastDay received 45 off

/-- § 541.052(c): the last day to tell the consumer why it declines. (c) has no extension. -/
def declineBy (received : Day) (off : Day → Bool := noHolidays) : Day := lastDay received 45 off

/-- § 541.052(d): information is free "at least twice annually per consumer",
but a request that is "manifestly unfounded, excessive, or repetitive" may be
charged a reasonable fee or declined (the controller must prove it is). The
second sentence is read as an exception to the first
(`CaseLaw.chargeForUnfoundedFreeRequest`). `false` from a third request on
means only that this subsection no longer guarantees it free. -/
def mustBeFree (requestNumberThisYear : Nat) (unfoundedExcessiveOrRepetitive : Bool) : Bool :=
  requestNumberThisYear ≤ 2 && !unfoundedExcessiveOrRepetitive

/-- § 541.052(e): no duty without authentication by commercially reasonable efforts. -/
def mustComply (authenticated : Bool) (b : Business) : Bool := applies b && authenticated

/-- § 541.052(f): for data "obtained ... from a source other than the
consumer", a deletion request is also complied with by keeping only a
suppression record, or by opting the consumer out. -/
def deletionOfSourcedDataSatisfied
    (fromAnotherSource keptOnlySuppressionRecord optedOutOfAllNonExemptUse : Bool) : Bool :=
  fromAnotherSource && (keptOnlySuppressionRecord || optedOutOfAllNonExemptUse)

/-- § 541.053(c): inform the consumer in writing "not later than the 60th day
after the date of receipt of the appeal". -/
def appealAnswerBy (received : Day) (off : Day → Bool := noHolidays) : Day := lastDay received 60 off

/-- § 541.055(a)–(d): how requests can be submitted. -/
structure Intake where
  /-- (a): the number of "secure and reliable methods". -/
  methods : Nat
  /-- (b): a new account is required to make a request. -/
  requiresNewAccount : Bool := false
  /-- (c): the controller "maintains an Internet website". -/
  hasWebsite : Bool := true
  /-- (c): the website has a request mechanism. -/
  websiteMechanism : Bool := true
  /-- (d): operates exclusively online with a direct relationship with the consumer. -/
  onlineOnlyDirect : Bool := false
  /-- (d): an e-mail address is provided for requests. -/
  emailProvided : Bool := false
  deriving DecidableEq, Repr

/-- § 541.055(a)–(d). -/
def intakeComplies (x : Intake) : Bool :=
  2 ≤ x.methods && !x.requiresNewAccount &&
    (!x.hasWebsite || x.websiteMechanism || (x.onlineOnlyDirect && x.emailProvided))

/-- A request made for the consumer by an authorized agent. § 541.055(e) -/
structure AgentRequest where
  on_ : Day
  right : Right
  /-- (1): communicated "in a clear and unambiguous manner". -/
  clear : Bool := true
  /-- (2): residency verifiable with commercially reasonable effort. -/
  residencyVerifiable : Bool := true
  /-- Identity and authority verifiable with commercially reasonable effort. -/
  authorityVerifiable : Bool := true
  /-- (3): the controller "possess[es] the ability to process the request". -/
  ableToProcess : Bool := true
  /-- (4): the controller processes similar requests under other states' laws. -/
  processesSimilarElsewhere : Bool := true
  deriving DecidableEq, Repr

/-- § 541.055(e): an agent may opt out "under Sections 541.051(b)(5)(A) and (B)"
(targeted advertising and sale), from 1 January 2025. -/
def mustHonorAgent (r : AgentRequest) : Bool :=
  decide (agentsEffective ≤ r.on_)
    && (r.right == .optOutTargetedAds || r.right == .optOutSale)
    && r.clear && r.residencyVerifiable && r.authorityVerifiable && r.ableToProcess
    && r.processesSimilarElsewhere

/-! ### Controller duties (§§ 541.101–.107) -/

/-- § 541.101(b)(4): processing sensitive data needs consent; a known child's data
must be processed under COPPA instead. § 541.106(c) lifts the duties of
§ 541.101 from pseudonymous data whose identifying key is kept separately and
out of the controller's reach (`keyWalledOff`). -/
def maySensitiveProcess (d : Data) (consented : Bool) (coppaCompliant : Bool := false)
    (keyWalledOff : Bool := false) : Bool :=
  if !sensitiveData d || keyWalledOff then true
  else if knownChild d then coppaCompliant
  else consented

/-- § 541.102(b): "NOTICE: We may sell your sensitive personal data." is required. -/
def sensitiveSaleNotice (sells : Bool) (d : Data) : Bool := sells && sensitiveData d

/-- § 541.102(c): "NOTICE: We may sell your biometric personal data." is required. -/
def biometricSaleNotice (sells : Bool) (d : Data) : Bool :=
  sells && personalData d && biometricData d

/-- § 541.103: a controller that sells data or processes it for targeted
advertising must disclose that and how to opt out. -/
def optOutDisclosureRequired (sells targetedAds : Bool) : Bool := sells || targetedAds

/-- § 541.105(a)(1)–(5): a data protection assessment is required. H.B. 4 § 4:
only for processing activities "generated after" July 1, 2024. -/
def assessmentRequired (activityGeneratedOn : Day)
    (targetedAds sells riskyProfiling sensitive heightenedRisk : Bool) : Bool :=
  decide (effective < activityGeneratedOn) &&
    (targetedAds || sells || riskyProfiling || sensitive || heightenedRisk)

/-- § 541.106(b)(3): no duty to answer a request for data the controller cannot
tie to the person, does not use to recognize them, and does not sell or disclose
(all three). -/
def excusedAsUnassociated (cannotAssociate doesNotUseToRecognize noSaleOrDisclosure : Bool) : Bool :=
  cannotAssociate && doesNotUseToRecognize && noSaleOrDisclosure

/-- § 541.106(c): for pseudonymous data whose identifying information is kept
separately **and** under controls that stop the controller reaching it
(`keyKeptSeparate` means both), rights (b)(1)–(4) do not apply. Opting out under
(b)(5) is not listed. -/
def rightAppliesToPseudonymous (keyKeptSeparate : Bool) : Right → Bool
  | .confirmAccess | .correct | .delete | .portableCopy => !keyKeptSeparate
  | .optOutTargetedAds | .optOutSale | .optOutProfiling => true

/-- § 541.107(a): a small business may not sell sensitive data "without receiving
prior consent from the consumer". Information the chapter exempts stays
exempt. -/
def smallBusinessViolation (b : Business) (d : Data) (sells priorConsent : Bool)
    (i : Individual := {}) (s : Source := {}) : Bool :=
  smallBusinessRuleApplies b && consumer i && !exemptInformation s && sells && sensitiveData d
    && !priorConsent

/-! ### Enforcement (§§ 541.151–.156) -/

/-- § 541.151: "The attorney general has exclusive authority to enforce this chapter." -/
inductive Plaintiff where
  | attorneyGeneral | consumerSelf | districtAttorney | city
  deriving DecidableEq, Repr

/-- §§ 541.151, 541.156: who may sue for a violation. -/
def maySue : Plaintiff → Bool
  | .attorneyGeneral => true
  | .consumerSelf | .districtAttorney | .city => false

/-- What the person did after the attorney general's notice. § 541.154 -/
structure Cure where
  /-- The day the identified violation was cured. -/
  curedOn : Option Day := none
  /-- (2): a written statement was provided to the attorney general. -/
  statementProvided : Bool := false
  /-- (2)(A): it says the violation was cured. -/
  saysCured : Bool := false
  /-- The consumer's contact information has been made available to the person. (2)(B) -/
  consumerContactAvailable : Bool := false
  /-- (2)(B): it says the consumer was notified. -/
  saysConsumerNotified : Bool := false
  /-- (2)(C): supporting documentation of the cure. -/
  documentation : Bool := false
  /-- Changes to internal policies were necessary. (2)(D) -/
  policyChangesNeeded : Bool := false
  /-- (2)(D): it says they were made. -/
  saysPoliciesChanged : Bool := false
  deriving DecidableEq, Repr

/-- § 541.154(2)(A)–(D): the statement has what it must. -/
def statementComplete (c : Cure) : Bool :=
  c.statementProvided && c.saysCured && (!c.consumerContactAvailable || c.saysConsumerNotified)
    && c.documentation && (!c.policyChangesNeeded || c.saysPoliciesChanged)

/-- § 541.154(1)–(2): cured "within the 30-day period" and a complete statement. -/
def cureBars (noticeOn : Day) (c : Cure) (off : Day → Bool := noHolidays) : Bool :=
  (match c.curedOn with | some d => decide (d ≤ lastDay noticeOn 30 off) | none => false)
    && statementComplete c

/-- §§ 541.154–.155: may the attorney general file on `filedOn`? Notice must go
"not later than the 30th day before bringing the action". A cure with its
statement bars the action, but § 541.155(a) also reaches a person who "breaches
a written statement" so given. A choice: filing opens on the last day of the
30-day cure period as Gov't Code § 311.014(b) extends it, not on a 30th day that
is a Saturday, Sunday or legal holiday, while the person may still cure
(`CaseLaw.filingInExtendedCurePeriod`). -/
def mayFile (noticeOn filedOn : Day) (c : Cure) (breachedStatement : Bool := false)
    (off : Day → Bool := noHolidays) : Bool :=
  decide (lastDay noticeOn 30 off ≤ filedOn) &&
    (!cureBars noticeOn c off || (c.statementProvided && breachedStatement))

/-- § 541.155(a): "not to exceed $7,500 for each violation", for violating "following
the cure period" or breaching the written statement. -/
def maxPenalty (violations : Nat) : Cents := violations * 7_500_00

/-! ## 3. Statements and proofs -/

/-- A small business is outside the chapter but not outside § 541.107. -/
theorem small_business_still_bound_by_107 :
    applies { conductsBusinessInTexas := true, sbaSmallBusiness := true } = false ∧
    smallBusinessViolation { conductsBusinessInTexas := true, sbaSmallBusiness := true }
      { revealsProtectedTrait := true } true false = true := by decide

/-- A 501(c)(4) exemption alone does not make a "nonprofit organization": the
body must also be described by Insurance Code § 701.052(a), or qualify another
way, as a Texas nonprofit corporation (chs. 20 and 22) does. A 501(c)(3) is
out. -/
theorem c4_is_covered_c3_is_not :
    applies { conductsBusinessInTexas := true, irc501c := some 4 } = true ∧
    applies { conductsBusinessInTexas := true, irc501c := some 4,
              texasNonprofitCorporation := true } = false ∧
    applies { conductsBusinessInTexas := true, irc501c := some 3 } = false := by decide

/-- An employee, or a sole trader buying for the business, is not a "consumer". -/
theorem work_contact_is_not_a_consumer :
    consumer { householdContext := false } = false := by decide

/-- A photograph of a face is not "biometric data", even if run to identify
someone; a fingerprint scan used to identify is sensitive data. -/
theorem photo_is_not_biometric :
    sensitiveData { biometricMeasurement := true, fromPhotoOrRecording := true,
                    toUniquelyIdentify := true } = false ∧
    sensitiveData { biometricMeasurement := true, toUniquelyIdentify := true } = true := by decide

/-- Biometric data not processed to identify anyone is not "sensitive data", yet
selling it still needs the biometric notice; biometric data used to identify
needs both notices. -/
theorem biometric_notices :
    sensitiveSaleNotice true { biometricMeasurement := true } = false ∧
    biometricSaleNotice true { biometricMeasurement := true } = true ∧
    sensitiveSaleNotice true { biometricMeasurement := true, toUniquelyIdentify := true } = true ∧
    biometricSaleNotice true { biometricMeasurement := true, toUniquelyIdentify := true } = true := by
  decide

/-- Two requests a year are free, unless manifestly unfounded, excessive or
repetitive. -/
theorem free_requests :
    mustBeFree 1 false = true ∧ mustBeFree 2 false = true ∧ mustBeFree 3 false = false ∧
    mustBeFree 1 true = false := by decide

/-- With a timely, reasoned extension a controller has 90 days to "respond"
under (b), but (c), which governs refusals, gives no extension: a refusal on day
60 is too late. Request received 3 March 2025. -/
theorem extension_does_not_reach_refusals :
    let r := date 2025 3 3
    let e : Extension := { informedOn := date 2025 3 20 }
    let day60 := date 2025 5 2
    decide (day60 ≤ respondBy r (some e)) = true ∧ decide (day60 ≤ declineBy r) = false := by
  decide

/-- The 45th day after 4 March 2025 is 18 April 2025, a Friday; after 5 March it
is a Saturday, so the period runs to Monday 21 April. -/
theorem weekend_moves_the_deadline :
    respondBy (date 2025 3 4) = date 2025 4 18 ∧ respondBy (date 2025 3 5) = date 2025 4 21 := by
  decide

/-- An authorized agent can opt a consumer out of sale and targeted advertising
but not out of profiling, and cannot ask for deletion. -/
theorem agent_cannot_opt_out_of_profiling :
    mustHonorAgent { on_ := date 2025 6 1, right := .optOutSale } = true ∧
    mustHonorAgent { on_ := date 2025 6 1, right := .optOutProfiling } = false ∧
    mustHonorAgent { on_ := date 2025 6 1, right := .delete } = false ∧
    mustHonorAgent { on_ := date 2024 8 1, right := .optOutSale } = false := by decide

/-- Cure in time with a full statement bars the action; a cure without the
statement does not, and nothing may be filed before the 30th day. -/
theorem cure_boundaries :
    let n := date 2025 3 3
    let full : Cure := { curedOn := some (date 2025 4 2), statementProvided := true,
                         saysCured := true, documentation := true }
    mayFile n (date 2025 5 1) full = false ∧
    mayFile n (date 2025 5 1) { curedOn := some (date 2025 4 2) } = true ∧
    mayFile n (date 2025 4 1) {} = false ∧
    mayFile n (date 2025 4 2) {} = true ∧
    cureBars n { full with curedOn := some (date 2025 4 3) } = false ∧
    mayFile n (date 2025 5 1) full true = true := by decide

/-- The 30th day after a notice of Thursday 6 March 2025 is Saturday 5 April, so
the cure period runs through Monday 7 April and filing does not open before
then. A legal holiday does the same: after a notice of 3 March the 30th day is
2 April, and if that is one (assumed) filing opens on 3 April. -/
theorem no_filing_inside_extended_cure_period :
    let n := date 2025 3 6
    let off : Day → Bool := fun d => d == date 2025 4 2
    mayFile n (date 2025 4 5) {} = false ∧
    mayFile n (date 2025 4 6) {} = false ∧
    mayFile n (date 2025 4 7) {} = true ∧
    mayFile (date 2025 3 3) (date 2025 4 2) {} false off = false ∧
    mayFile (date 2025 3 3) (date 2025 4 3) {} false off = true := by decide

/-- No consumer can sue. -/
theorem no_private_action : ∀ p, maySue p = true → p = .attorneyGeneral := by
  intro p h; cases p <;> simp [maySue] at h ⊢

/-- A radius of exactly 1,750 feet is precise; 1,751 is not. -/
theorem geolocation_boundary :
    preciseGeolocation { locatesWithinFeet := some 1750 } = true ∧
    preciseGeolocation { locatesWithinFeet := some 1751 } = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `publiclyAvailable`. -/
def restrictedGovernmentRecord : OpenQuestion where
  sections := [(.BC, "541.001")]
  question := "In § 541.001(27), does \"unless the consumer has restricted the information to a \
    specific audience\" also limit information made available through government records, or \
    only information reasonably believed to be public through media or the consumer?"
  assumed := "Only the second branch: a government record is publicly available whatever the \
    consumer's audience settings."

/-- `mustBeFree`, `free_requests`. -/
def chargeForUnfoundedFreeRequest : OpenQuestion where
  sections := [(.BC, "541.052")]
  question := "May a controller charge for a manifestly unfounded request that is one of the \
    two a year § 541.052(d) says are free of charge?"
  assumed := "Yes: the second sentence of (d) is read as an exception to the first."

/-- `respondBy`, `declineBy`, `extension_does_not_reach_refusals`. -/
def extensionAndRefusal : OpenQuestion where
  sections := [(.BC, "541.052")]
  question := "Does the 45-day extension of § 541.052(b) also extend the 45th-day limit for \
    telling the consumer why the controller declines under (c)?"
  assumed := "No: (c) states its own 45th day with no extension."

/-- `cureBars`. -/
def whenMustCureStatementArrive : OpenQuestion where
  sections := [(.BC, "541.154")]
  question := "Must the written statement of § 541.154(2) reach the attorney general within the \
    30-day cure period, or only before the action is filed?"
  assumed := "Not dated: the statement only has to exist; only the cure itself is tested \
    against the 30 days."

/-- `mayFile`, `no_filing_inside_extended_cure_period`. -/
def filingInExtendedCurePeriod : OpenQuestion where
  sections := [(.BC, "541.154")]
  question := "When the 30th day after the notice is a Saturday, Sunday or legal holiday, and \
    Gov't Code § 311.014(b) extends the cure period, may the attorney general file on or after \
    that 30th day but before the extended period ends?"
  assumed := "No: filing opens on the last day of the cure period (`mayFile`)."

theorem filingInExtendedCurePeriod_settled : Settled filingInExtendedCurePeriod := sorry
theorem restrictedGovernmentRecord_settled : Settled restrictedGovernmentRecord := sorry
theorem chargeForUnfoundedFreeRequest_settled : Settled chargeForUnfoundedFreeRequest := sorry
theorem extensionAndRefusal_settled : Settled extensionAndRefusal := sorry
theorem whenMustCureStatementArrive_settled : Settled whenMustCureStatementArrive := sorry

end CaseLaw

end TxLaw.Rules.BC.DataPrivacyAct
