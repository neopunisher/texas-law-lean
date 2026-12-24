import TxLaw.Rules.BC.DataPrivacyAct

/-!
# Business & Commerce Code ch. 510 (enacted as ch. 509): data brokers

Written from the official text as downloaded (current through 2025). The
chapter was enacted as Chapter 509 by S.B. 2105 (88th Leg., 2023) and
redesignated as **Chapter 510** by H.B. 1620 § 22.001(3) (89th Leg., 2025).
Chapter 509 is now the unrelated digital-services act (H.B. 18), which this
file does not model.

Three passes:

1. **Types** – the business's revenue, the data, its website, its registration.
2. **The text, clause by clause** – §§ 510.001–.009.
3. **Statements and proofs** – who was outside the chapter before 2025, the
   penalty floor meeting its ceiling, and what a violation does not reach.

**Dated rules.** S.B. 2121 (1 September 2025) struck "principal source of
revenue" from the definition of "data broker" and added "directly" to
§ 510.003(a); S.B. 1343 (same day) added a fourth item to the website notice
and item (2-a) to the registration statement. S.B. 2105 § 3 applies the chapter
to processing on or after 1 December 2023.

Not modelled: the Secretary of State's rules; the required notice language; the
public registry's contents (§ 510.006) beyond its source. This is a reading
aid, not legal advice.
-/

namespace TxLaw.Rules.BC.DataBrokers

def cites : List (Code × String) :=
  [(.BC, "510.001"), (.BC, "510.002"), (.BC, "510.003"), (.BC, "510.004"), (.BC, "510.005"),
   (.BC, "510.006"), (.BC, "510.007"), (.BC, "510.008"), (.BC, "510.009")]
#guard citesExist cites

/-! ## 1. Types -/

/-- What §§ 510.001(4) and 510.003 ask about a business, for one 12-month period. -/
structure Business where
  /-- § 510.001(4): it "collects, processes, or transfers personal data that [it]
  did not collect directly from the individual". -/
  handlesIndirectData : Bool := true
  /-- All revenue in the 12 months. -/
  totalRevenue : Cents
  /-- Revenue "directly from processing or transferring personal data not
  collected by the data broker directly from the individuals". -/
  indirectDataRevenue : Cents
  /-- How many individuals' indirectly collected data that revenue came from. -/
  individuals : Nat := 0
  /-- Before 1 September 2025, § 509.001(4): the business's "principal source of
  revenue" was that data. -/
  indirectDataIsPrincipalSource : Bool := false
  /-- § 510.003(b)(1): a service provider, acting for another. -/
  serviceProvider : Bool := false
  /-- (b)(2): collects only from a commonly owned or controlled entity, where a
  reasonable consumer would expect sharing. -/
  affiliatedSharingExpected : Bool := false
  /-- (b)(3) -/
  governmentalEntity : Bool := false
  /-- (b)(4): a congressionally designated missing and exploited children clearinghouse. -/
  missingChildrenClearinghouse : Bool := false
  /-- (b)(5): the activity is consumer reporting regulated by the Fair Credit
  Reporting Act. -/
  onlyFcraActivity : Bool := false
  /-- (b)(6): a financial institution subject to Gramm-Leach-Bliley. -/
  glbaFinancialInstitution : Bool := false
  deriving DecidableEq, Repr

/-- The categories of § 510.001(15)(A)–(P) "sensitive data", and the rest. -/
inductive Category where
  /-- (A): "a government-issued identifier not required by law to be available
  publicly": social security, passport, driver's license number and the like. -/
  | governmentIdentifier
  /-- (B) -/
  | health
  /-- (C): account, card, income or balance information. -/
  | financial
  /-- (C): "except the last four digits of a debit or credit card number". -/
  | lastFourCardDigits
  /-- (D), (E) -/
  | biometric | genetic
  /-- (F) -/
  | preciseGeolocation
  /-- (G), (H) -/
  | privateCommunication | loginCredential
  /-- (I), (J), (K) -/
  | sexualBehavior | privateDeviceContent | nudeImage
  /-- (L), (M), (N), (O) -/
  | videoRequests | knownChild | raceReligionOrUnion | crossSiteActivity
  /-- (P): "information collected, processed, or transferred for the purpose of
  identifying information described by this subdivision". -/
  | collectedToIdentifySensitive
  | other
  deriving DecidableEq, Repr

/-- What § 510.002 asks about a set of data. -/
structure Data where
  category : Category := .other
  /-- (a), § 510.001(9): the data is from "a natural person residing in this state". -/
  fromTexasResident : Bool := true
  /-- (b)(1): deidentified. -/
  deidentified : Bool := false
  /-- (b)(1)(A): "reasonable technical measures" against identification. -/
  technicalMeasures : Bool := false
  /-- (b)(1)(B): a public commitment to keep it deidentified and not to reidentify it. -/
  publicCommitment : Bool := false
  /-- (b)(1)(C): recipients are bound by contract, and must bind later recipients. -/
  recipientsBound : Bool := false
  /-- (b)(2), § 510.001(7) -/
  employeeData : Bool := false
  /-- (b)(3), § 510.001(14) -/
  publiclyAvailable : Bool := false
  /-- (b)(4): an inference "made exclusively from multiple independent sources of
  publicly available information". -/
  inferenceFromPublicSources : Bool := false
  /-- (b)(5) -/
  glbaData : Bool := false
  deriving DecidableEq, Repr

/-- The texts before and after 1 September 2025. -/
inductive Version where
  | v2023 | v2025
  deriving DecidableEq, Repr

/-- The day S.B. 2121 and S.B. 1343 took effect. -/
def amended : Day := date 2025 9 1
/-- S.B. 2105 § 3: the chapter reaches processing on or after this day. -/
def appliesFrom : Day := date 2023 12 1

/-- The version in force on day `d`; `none` before 1 December 2023. -/
def versionOn (d : Day) : Option Version :=
  if amended ≤ d then some .v2025 else if appliesFrom ≤ d then some .v2023 else none

/-- § 510.004: the website or app notice. -/
structure WebsiteNotice where
  /-- (1): says the entity is a data broker. -/
  saysDataBroker : Bool := true
  /-- (2): clear, not misleading, readily accessible including to people with disabilities. -/
  clearAndAccessible : Bool := true
  /-- (3): the Secretary of State's language. -/
  ruleLanguage : Bool := true
  /-- (4), from 1 September 2025: how to exercise rights under ch. 541. -/
  howToExerciseRights : Bool := true
  /-- "a conspicuous notice" -/
  conspicuous : Bool := true
  deriving DecidableEq, Repr

/-- § 510.005(b): the registration statement's items. -/
structure Registration where
  /-- (1) -/
  legalName : Bool := true
  /-- (2) -/
  contactDetails : Bool := true
  /-- (2-a), from 1 September 2025: a link to instructions for exercising rights. -/
  rightsLink : Bool := true
  /-- (3) -/
  dataCategories : Bool := true
  /-- (4) -/
  credentialingStatement : Bool := true
  /-- The broker actually knows it holds data of a known child. (5) -/
  knowsItHoldsChildData : Bool := false
  /-- (5)(A)–(B) -/
  childStatements : Bool := false
  /-- (6): the number of breaches last year and, if known, consumers affected. -/
  breachCount : Bool := true
  /-- The $300 fee was paid. (a) -/
  feePaid : Bool := true
  deriving DecidableEq, Repr

/-- § 510.007(c)(1)–(12): the comprehensive information security program. -/
structure SecurityProgram where
  written : Bool := true
  /-- (b)(1)–(4): safeguards "appropriate for" the broker's size, scope and type
  of business, its resources, the amount of data and the need for security. -/
  appropriateToBroker : Bool := true
  consistentSafeguards : Bool := true
  designatedEmployees : Bool := true
  riskAssessment : Bool := true
  offPremisesPolicies : Bool := true
  discipline : Bool := true
  terminatedAccessBlocked : Bool := true
  vendorSupervision : Bool := true
  physicalRestrictions : Bool := true
  regularMonitoring : Bool := true
  /-- (10)(A)–(B): reviewed at least annually and on material change. -/
  annualAndChangeReview : Bool := true
  incidentDocumentation : Bool := true
  /-- (12): the computer-system protocols, "to the extent technically feasible",
  or ones providing a higher degree of security. -/
  computerProtocols : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 510.001(2): "Child" means younger than 13. -/
def child (age : Nat) : Bool := age < 13

/-- § 510.001(12): street-level location "in a range of not more than 1,850
feet". Out: location "identifiable or derived solely from the visual content of
a legally obtained image". An image that was not legally obtained takes nothing
out. -/
def preciseGeolocation (withinFeet : Nat) (fromImageContentOnly : Bool := false)
    (imageLegallyObtained : Bool := true) : Bool :=
  withinFeet ≤ 1850 && !(fromImageContentOnly && imageLegallyObtained)

/-- § 510.001(15): is the category "sensitive data"? -/
def sensitive : Category → Bool
  | .lastFourCardDigits | .other => false
  | _ => true

/-- § 510.002(b)(1): deidentified data leaves the chapter only if the broker does
all of (A), (B) and (C). -/
def deidentifiedExempt (d : Data) : Bool :=
  d.deidentified && d.technicalMeasures && d.publicCommitment && d.recipientsBound

/-- § 510.002: does the chapter apply to this data? (a): "personal data from an
individual"; (b): except these. -/
def coveredData (d : Data) : Bool :=
  d.fromTexasResident && !(deidentifiedExempt d || d.employeeData || d.publiclyAvailable
    || (d.inferenceFromPublicSources && !sensitive d.category) || d.glbaData)

/-- § 510.001(4) "data broker": from 1 September 2025 any business handling data
it did not collect from the individual; before, one whose principal source of
revenue was that data. -/
def dataBroker (v : Version) (b : Business) : Bool :=
  b.handlesIndirectData && (v == .v2025 || b.indirectDataIsPrincipalSource)

/-- § 510.003(a)(1): "more than 50 percent of the data broker's revenue". -/
def majorityRevenue (b : Business) : Bool := b.totalRevenue < 2 * b.indirectDataRevenue

/-- § 510.003(a)(2): revenue from the data "of more than 50,000 individuals". -/
def manyIndividuals (b : Business) : Bool := 0 < b.indirectDataRevenue && 50_000 < b.individuals

/-- § 510.003(b): the excluded. -/
def excluded (b : Business) : Bool :=
  b.serviceProvider || b.affiliatedSharingExpected || b.governmentalEntity
    || b.missingChildrenClearinghouse || b.onlyFcraActivity || b.glbaFinancialInstitution

/-- §§ 510.001(4), 510.003: does the chapter apply to this business? -/
def covered (v : Version) (b : Business) : Bool :=
  dataBroker v b && (majorityRevenue b || manyIndividuals b) && !excluded b

/-- `covered` under the text in force on day `d`. -/
def coveredOn (d : Day) (b : Business) : Option Bool := (versionOn d).map (covered · b)

/-- § 510.004: does the notice comply, under version `v`? -/
def noticeComplies (v : Version) (n : WebsiteNotice) : Bool :=
  n.conspicuous && n.saysDataBroker && n.clearAndAccessible && n.ruleLanguage
    && (v == .v2023 || n.howToExerciseRights)

/-- § 510.005(a): the registration fee, and the renewal fee of (d). -/
def registrationFee : Cents := 300_00

/-- § 510.005(a)–(b): is the registration statement complete, under version `v`? -/
def registrationComplete (v : Version) (r : Registration) : Bool :=
  r.legalName && r.contactDetails && (v == .v2023 || r.rightsLink) && r.dataCategories
    && r.credentialingStatement && (!r.knowsItHoldsChildData || r.childStatements)
    && r.breachCount && r.feePaid

/-- § 510.007(b)–(c): does the program have every required element? -/
def programComplies (p : SecurityProgram) : Bool :=
  p.written && p.appropriateToBroker && p.consistentSafeguards && p.designatedEmployees && p.riskAssessment
    && p.offPremisesPolicies && p.discipline && p.terminatedAccessBlocked && p.vendorSupervision
    && p.physicalRestrictions && p.regularMonitoring && p.annualAndChangeReview
    && p.incidentDocumentation && p.computerProtocols

/-- § 510.008(b)(2): "may not exceed $10,000 ... in a 12-month period". -/
def penaltyCap : Cents := 10_000_00

/-- § 510.008(b)(1), "subject to Subdivision (2)": the least penalty for `days`
in violation of § 510.004 or 510.005 and `unpaidYears` of fees. -/
def minimumPenalty (days unpaidYears : Nat) : Cents :=
  min (days * 100_00 + unpaidYears * registrationFee) penaltyCap

/-- §§ 510.008, 510.009: which sections carry the civil penalty. -/
def civilPenaltyReaches : String → Bool
  | "510.004" | "510.005" => true
  | _ => false

/-- § 510.009: only a violation of § 510.007 is made a deceptive trade practice. -/
def deceptiveTradePractice : String → Bool
  | "510.007" => true
  | _ => false

/-! ## 3. Statements and proofs -/

/-- **A side business, before and after.** $1,000,000 of $10,000,000 in revenue
from 60,000 people's bought data: not a "data broker" at all until 1 September
2025, although § 509.003(a)(2) already named that case; covered from that day. -/
theorem sb2121_reaches_side_businesses :
    let b : Business := { totalRevenue := 10_000_000_00, indirectDataRevenue := 1_000_000_00,
                          individuals := 60_000 }
    coveredOn (date 2025 8 31) b = some false ∧ coveredOn (date 2025 9 1) b = some true := by decide

/-- Exactly half the revenue and exactly 50,000 people is outside § 510.003(a). -/
theorem thresholds_are_strict :
    covered .v2025 { totalRevenue := 200_00, indirectDataRevenue := 100_00, individuals := 50_000 }
      = false ∧
    covered .v2025 { totalRevenue := 200_00, indirectDataRevenue := 100_01 } = true := by decide

/-- After 97 days unregistered with one year's fee unpaid, the least the statute
allows is also the most: exactly $10,000. -/
theorem floor_meets_cap :
    minimumPenalty 96 1 = 9_900_00 ∧ minimumPenalty 97 1 = penaltyCap ∧
    minimumPenalty 3650 10 = penaltyCap := by decide

/-- No civil penalty attaches to having no security program; it is a deceptive
trade practice instead. Failing to register is the reverse. -/
theorem penalties_do_not_overlap :
    civilPenaltyReaches "510.007" = false ∧ deceptiveTradePractice "510.007" = true ∧
    civilPenaltyReaches "510.005" = true ∧ deceptiveTradePractice "510.005" = false := by decide

/-- An inference from public sources stays out unless it reveals something sensitive. -/
theorem sensitive_inference_comes_back_in :
    coveredData { inferenceFromPublicSources := true } = false ∧
    coveredData { inferenceFromPublicSources := true, category := .health } = true := by decide

/-- **Two radii.** A location known to within 1,800 feet is "precise geolocation
data" for a data broker and not for a controller under ch. 541 (1,750 feet). -/
theorem two_definitions_of_precise :
    preciseGeolocation 1800 = true ∧
    DataPrivacyAct.preciseGeolocation { locatesWithinFeet := some 1800 } = false := by decide

/-- A location read from nothing but a picture is outside § 510.001(12) only if
the picture was legally obtained. -/
theorem stolen_photo_location_still_precise :
    preciseGeolocation 500 true = false ∧ preciseGeolocation 500 true false = true := by decide

/-- **The definition and the exception differ.** § 510.001(11) says "personal
data" does not include deidentified data at all; § 510.002(b)(1) takes
deidentified data out only if the broker does three things. `coveredData`
follows § 510.002. -/
theorem deidentified_without_safeguards :
    coveredData { deidentified := true } = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `coveredData`, `deidentified_without_safeguards`. -/
def deidentifiedWithoutSafeguards : OpenQuestion where
  sections := [(.BC, "510.001"), (.BC, "510.002")]
  question := "Is deidentified data whose broker has not done what § 510.002(b)(1) asks inside \
    the chapter, when § 510.001(11) says \"personal data\", which the chapter applies to, does \
    not include deidentified data?"
  assumed := "Yes: otherwise the conditions of § 510.002(b)(1) would do nothing."

/-- `dataBroker`, `manyIndividuals`. -/
def publiclyAvailableAloneMakesBroker : OpenQuestion where
  sections := [(.BC, "510.001"), (.BC, "510.002"), (.BC, "510.003")]
  question := "Do revenue and individuals counted under § 510.003(a) include publicly available \
    information, which § 510.002(b)(3) takes out of the chapter and § 510.001(11) out of \
    \"personal data\"?"
  assumed := "No: the `indirectDataRevenue` and `individuals` facts count only personal data."

/-- `covered`. -/
def pre2025Individuals : OpenQuestion where
  sections := [(.BC, "510.001"), (.BC, "510.003")]
  question := "Before 1 September 2025, could a business whose principal source of revenue was \
    something else be a \"data broker\" through the 50,000-individual test alone?"
  assumed := "No: the definition is a condition before § 509.003(a) is reached."

theorem publiclyAvailableAloneMakesBroker_settled : Settled publiclyAvailableAloneMakesBroker :=
  sorry
theorem pre2025Individuals_settled : Settled pre2025Individuals := sorry
theorem deidentifiedWithoutSafeguards_settled : Settled deidentifiedWithoutSafeguards := sorry

end CaseLaw

/-- The sections whose amendments the dated rules account for. -/
def versioned : List (Code × String) :=
  [(.BC, "510.001"), (.BC, "510.003"), (.BC, "510.004"), (.BC, "510.005")]

end TxLaw.Rules.BC.DataBrokers
