import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article XIV: boarding homes

Written from the printed code (Supplement No. 92), §§ 28-451 to 28-471, as
rewritten by Ord. No. 2018-225: what a boarding home is and its fifteen
exemptions, the permit and its business-day deadlines, operating
requirements, revocation, appeals, and the $500 daily fine.

What the text leaves open, each stated as a theorem:

* **§ 28-463(a)(11) refers to "the owner of the real property in item (8)"**;
  item (8) is a foreign limited partnership's certificate, and the real
  property's ownership is item (10) (`item_eight_is_not_property`).
* **No deadline for the director.** A renewal may be filed "not more than 90
  days prior" to expiry (§ 28-461(e)) and § 28-465 sets no time for the
  director's review; a timely renewal can lapse (`renewal_may_lapse`).
* **A dead state citation.** Exemption (6)d. names Government Code § 534.152,
  which is not in the Government Code as compiled here (`CaseLaw.gv534`).
* **§ 28-464 speaks of "the registration"** of a boarding home, the former
  article's term; read as the permit.

Not modelled: the application's documents (§ 28-463), rules (§ 28-455), the
inspection's certificate-of-occupancy branches (§ 28-467(a)), entry,
identification and records access at inspection (§ 28-467(b), (c)), notices and
address changes (§ 28-456), the fees (§ 28-462), variances for reasonable
accommodation and their factors (§ 28-469), and § 1-10(b)(6)'s offense list.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28BoardingHomes

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state definitions §§ 28-451 and 28-454 rely on. -/
def cites : List (Code × String) :=
  [(.HS, "247.002"), (.HS, "242.003"), (.TX, "156.001"), (.TX, "11.18"), (.HR, "42.002"),
   (.HR, "51.002"), (.HR, "48.052")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-451", "28-453", "28-454", "28-457", "28-461", "28-463",
   "28-464", "28-465", "28-466", "28-468", "28-470"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions and exemptions: §§ 28-451 to 28-454 -/

/-- § 28-451 "Elderly person": "65 years of age or older". -/
def isElderly (age : Nat) : Bool := 65 ≤ age

/-- § 28-451 "Person with a disability": a substantial impairment, and 18 or
older or emancipated. -/
def isDisabledPerson (impaired : Bool) (age : Nat) (emancipated : Bool) : Bool :=
  impaired && (18 ≤ age || emancipated)

/-- A resident: age, impairment, emancipation, relation to the owner. -/
structure Resident where
  age : Nat
  impaired : Bool
  emancipated : Bool
  relatedToOwner : Bool

def Resident.qualifies (r : Resident) : Bool :=
  !r.relatedToOwner && (isElderly r.age || isDisabledPerson r.impaired r.age r.emancipated)

/-- The § 28-454 exemptions, by item. -/
inductive Exemption where
  | homeHealthHS142 | nursingHS242 | continuingCareHS246 | assistedLivingHS247 | icfHS252
  | waiverServices | prayerHealing | statePersonalCare | hotelTX156 | retirementTX11_18
  | religiousOrder | childCareHR42 | familyViolenceHR51 | fraternity | multifamily10_152
  deriving DecidableEq, Repr

/-- § 28-451 "Boarding home": lodging for "three or more persons with
disabilities or elderly persons who are unrelated to the owner", with the
listed services but no "personal care services"; § 28-454 exemptions out. -/
def isBoardingHome (residents : List Resident) (services personalCare : Bool)
    (exemptions : List Exemption) : Bool :=
  3 ≤ (residents.filter Resident.qualifies).length && services && !personalCare && exemptions.isEmpty

/-- § 28-453: registered homes comply "by October 1, 2019". -/
def complianceDeadline : Day := date 2019 10 1

/-! ## 2. Permit: §§ 28-461 to 28-465 -/

/-- § 28-461(a): a permit is required; § 28-457 the fine of "$500.00", each day separate. -/
def operatingOffense (boardingHome permit : Bool) : Bool := boardingHome && !permit
def fine28_457 : Cents := dollars 500
def fineForDays (days : Nat) : Cents := perDay fine28_457 days

/-- § 28-461(c): a new application "within ten business days" of an ownership
change; (e) renewal "not more than 90 days prior to the expiration date". -/
def ownershipChangeTimely (businessDays : Nat) : Bool := businessDays ≤ 10
def renewalTimely (daysBefore : Nat) : Bool := daysBefore ≤ 90

/-- § 28-465(a-1): posted online "within five business days". -/
def postingTimely (businessDays : Nat) : Bool := businessDays ≤ 5

/-- § 28-465(b), (c): deny on a § 1-10(b)(6) conviction (appeal under § 1-9,
no cure), false information, or noncompliance (ten business days to cure). -/
inductive Outcome where
  | approve | returnApp | denyConviction | denyCurable
  deriving DecidableEq, Repr

def review (incorrectInfo conviction falseInfo compliant : Bool) : Outcome :=
  if conviction then .denyConviction
  else if falseInfo || !compliant then .denyCurable
  else if incorrectInfo then .returnApp
  else .approve

def cureTimely (businessDays : Nat) : Bool := businessDays ≤ 10

/-- § 28-464: the director researches each owner's and operator's criminal
history; the permit "may be denied, revoked, or denied for renewal" if "(1) the
owner or operator has been convicted" of a § 1-10(b)(6) offense, or "(2) the
owner, operator, or boarding home facility has any employee" so convicted.
(The employee ground is not in § 28-465(b)(2)a., which § 28-464 cites for it.) -/
def criminalHistoryGround (ownerOrOperatorConvicted employeeConvicted : Bool) : Bool :=
  ownerOrOperatorConvicted || employeeConvicted

/-- § 28-465: the review period. None is stated. -/
def reviewDeadline : Option Nat := none

/-! ## 3. Operating requirements: § 28-466 -/

/-- § 28-466(b): employee statements to the director "within ten business days
of hire"; (c) beds "at least six feet long and three feet wide"; (g)(1) exit
training "within 24 hours"; (g)(3) twice a year. -/
def employeeStatementTimely (businessDays : Nat) : Bool := businessDays ≤ 10
def bedOk (lengthIn widthIn : Nat) : Bool := 72 ≤ lengthIn && 36 ≤ widthIn
def trainingOk (hoursToExitTraining perYear : Nat) : Bool := hoursToExitTraining ≤ 24 && 2 ≤ perYear

/-- § 28-466(d): the two kinds of record. -/
inductive RecordKind where
  | employeeOrResident | other
  deriving DecidableEq, Repr

/-- § 28-466(d): "information relating to employees or residents" is kept "at
least five years after the employee or resident ceases to be employed by or
reside at the boarding home"; "all other information" for "as long as the
boarding home is in operation and two years after it ceases to operate".
`yearsKeptAfter`: whole years the record was kept after that event (the person
leaving, or the home ceasing to operate). -/
def recordsOk (k : RecordKind) (yearsKeptAfter : Nat) : Bool :=
  match k with
  | .employeeOrResident => 5 ≤ yearsKeptAfter
  | .other => 2 ≤ yearsKeptAfter

/-- A closed home's other records kept two years are enough; a former
resident's are not. -/
example : recordsOk .other 2 = true ∧ recordsOk .employeeOrResident 2 = false := by decide

/-- § 28-466(a), (b), (c), (e), (f) and (g): the other operating facts. -/
structure Operations where
  /-- (a)(1) the permit posted in a public area -/
  permitPosted : Bool
  /-- (a)(2) Human Resources Code § 102.003 posted, easily read -/
  hr102003Posted : Bool
  /-- (a)(3) the Department of Family and Protective Services number posted -/
  dfpsPhonePosted : Bool
  /-- (b) every employee has signed the statement -/
  employeeStatementsSigned : Bool
  /-- (c) a separate framed bed for each resident, 24 hours a day -/
  framedBedEachResident : Bool
  /-- (c) supportive springs and a clean supportive mattress -/
  springsAndCleanMattress : Bool
  /-- (e) a death or criminal activity on the premises that the Houston Police
  Department was not immediately told of -/
  deathOrCrimeUnreported : Bool
  /-- (f) a current file of inspection reports, signed by the inspector and dated -/
  signedDatedInspectionFile : Bool
  /-- (f) a report with an outstanding issue requiring corrective action -/
  openCorrectiveIssue : Bool
  /-- (g)(1) a written fire and evacuation plan naming two points of entry and egress -/
  writtenFirePlan : Bool
  /-- (g)(1), (3) the training documented -/
  trainingDocumented : Bool
  /-- (g)(2) an evacuation plan posted in a common area -/
  evacuationPlanPosted : Bool
  /-- (g)(4) flammables, gasoline and compressed gas equipment outside the living area -/
  flammablesOutsideLivingArea : Bool
  /-- (g)(5) a sufficient number of accessible fire extinguishers -/
  enoughExtinguishers : Bool
  /-- (g)(5) inspected annually, and recharged when needed, by a licensed person -/
  extinguishersServiced : Bool
  /-- (g)(6) an operable smoke alarm in each sleeping area, kitchen and laundry area -/
  smokeAlarms : Bool
  /-- (g)(6) "if any gas utility is provided" -/
  gasProvided : Bool
  /-- (g)(6) a carbon monoxide detector in each of the same areas -/
  coDetectors : Bool
  hearingImpairedResident : Bool
  visualSmokeAlarm : Bool
  /-- (g)(7) labeled first aid supplies readily accessible, residents told where -/
  firstAidReadyAndKnown : Bool

def operationsOk (o : Operations) : Bool :=
  o.permitPosted && o.hr102003Posted && o.dfpsPhonePosted && o.employeeStatementsSigned &&
  o.framedBedEachResident && o.springsAndCleanMattress && !o.deathOrCrimeUnreported &&
  o.signedDatedInspectionFile && !o.openCorrectiveIssue && o.writtenFirePlan &&
  o.trainingDocumented && o.evacuationPlanPosted && o.flammablesOutsideLivingArea &&
  o.enoughExtinguishers && o.extinguishersServiced && o.smokeAlarms &&
  (!o.gasProvided || o.coDetectors) && (!o.hearingImpairedResident || o.visualSmokeAlarm) &&
  o.firstAidReadyAndKnown

/-- A home that meets every item, with no gas and no hearing-impaired resident. -/
def compliantOperations : Operations :=
  { permitPosted := true, hr102003Posted := true, dfpsPhonePosted := true,
    employeeStatementsSigned := true, framedBedEachResident := true, springsAndCleanMattress := true,
    deathOrCrimeUnreported := false, signedDatedInspectionFile := true, openCorrectiveIssue := false,
    writtenFirePlan := true, trainingDocumented := true, evacuationPlanPosted := true,
    flammablesOutsideLivingArea := true, enoughExtinguishers := true, extinguishersServiced := true,
    smokeAlarms := true, gasProvided := false, coDetectors := false, hearingImpairedResident := false,
    visualSmokeAlarm := false, firstAidReadyAndKnown := true }

/-- No smoke alarms, an unreported death, or gas without a detector: not in compliance. -/
example : operationsOk compliantOperations = true ∧
    operationsOk { compliantOperations with smokeAlarms := false } = false ∧
    operationsOk { compliantOperations with deathOrCrimeUnreported := true } = false ∧
    operationsOk { compliantOperations with gasProvided := true } = false := by decide

/-! ## 4. Revocation and appeals: §§ 28-468 to 28-470 -/

/-- § 28-468(b)(2): "received notice of more than five violations of this Code,
including the Fire Code or Construction Code, in a one-year period". A year is
a calendar year (§ 1-2 "Year, month"). One day per violation noticed. -/
def moreThanFiveInYear (days : List Day) : Bool :=
  days.any fun s => 6 ≤ (days.filter fun d => s.n ≤ d.n && d.n < (plusYears s 1).n).length

/-- Six violations from 1 January to 31 December 2028, a leap year, are in one year. -/
example : moreThanFiveInYear [date 2028 1 1, date 2028 3 1, date 2028 5 1, date 2028 7 1,
      date 2028 9 1, date 2028 12 31] = true ∧
    moreThanFiveInYear [date 2028 1 1, date 2028 3 1, date 2028 5 1, date 2028 7 1,
      date 2028 9 1, date 2029 1 1] = false := by decide

/-- § 28-468(a) and (b): what each revocation ground asks. -/
structure RevocationFacts where
  /-- (a)(1) convicted of a § 1-10(b)(6) offense -/
  ownerOrOperatorConvicted : Bool
  /-- (a)(2) any employee so convicted -/
  employeeConvicted : Bool
  /-- (b)(1) not in compliance with Health and Safety Code chapter 260 -/
  chapter260Noncompliance : Bool
  /-- (b)(2) the days of the noticed violations -/
  noticedViolations : List Day
  /-- (b)(3) application information "materially false or incorrect" -/
  applicationMateriallyFalse : Bool
  /-- (b)(4) "obtained or issued as a result of error" -/
  issuedByError : Bool
  /-- (b)(5) fraud, misrepresentation, concealment or a falsified application -/
  obtainedByFraud : Bool
  /-- (b)(6) a fact that would be a basis to deny issuance or renewal -/
  groundForDenialExists : Bool

/-- § 28-468: the permit "may be revoked". -/
def mayRevoke (f : RevocationFacts) : Bool :=
  criminalHistoryGround f.ownerOrOperatorConvicted f.employeeConvicted ||
  f.chapter260Noncompliance || moreThanFiveInYear f.noticedViolations ||
  f.applicationMateriallyFalse || f.issuedByError || f.obtainedByFraud || f.groundForDenialExists

/-- A permit obtained by fraud is revocable; with no ground it is not. -/
example : mayRevoke ⟨false, false, false, [], false, false, true, false⟩ = true ∧
    mayRevoke ⟨false, false, false, [], false, false, false, false⟩ = false := by decide

/-- § 28-470: appeal "within ten business days"; final "on the eleventh
business day"; hearing "within 20 business days", "no longer than eight
hours"; decision "not more than 30 business days" after. -/
def appealTimely (businessDays : Nat) : Bool := businessDays ≤ 10
def finalOnBusinessDay : Nat := 11
def hearingOk (businessDays hours : Nat) : Bool := businessDays ≤ 20 && hours ≤ 8

/-- § 28-463's items as numbered. -/
def item463 : Nat → String
  | 8 => "foreign limited partnership certificate"
  | 9 => "address and legal description"
  | 10 => "proof of ownership of the real property"
  | 11 => "lease or other right to use the property"
  | _ => "other"

/-- § 28-463(a)(11): "the owner of the real property in item (8)". -/
def item11Ref : Nat := 8

/-! ## 5. Statements and proofs -/

theorem item_eight_is_not_property :
    item463 item11Ref = "foreign limited partnership certificate" ∧
    item463 10 = "proof of ownership of the real property" := by decide

theorem renewal_may_lapse : renewalTimely 1 = true ∧ reviewDeadline = none := by decide

/-- Two elderly residents and a 40-year-old without a disability: not a boarding home. -/
example :
    isBoardingHome [⟨70, false, false, false⟩, ⟨66, false, false, false⟩, ⟨40, false, false, false⟩]
      true false [] = false ∧
    isBoardingHome [⟨70, false, false, false⟩, ⟨66, false, false, false⟩, ⟨40, true, false, false⟩]
      true false [] = true := by decide

/-- A 17-year-old with a disability counts only if emancipated. -/
example : isDisabledPerson true 17 false = false ∧ isDisabledPerson true 17 true = true := by decide

/-- Personal care services take a home out of the article (into Health and
Safety Code chapter 247). -/
theorem personal_care_outside (rs : List Resident) (s : Bool) (e : List Exemption) :
    isBoardingHome rs s true e = false := by simp [isBoardingHome]

/-- A conviction denial cannot be cured; a compliance denial can. -/
example : review false true false true = .denyConviction ∧ review false false false false = .denyCurable := by
  decide

/-- Ten days unpermitted: $5,000. -/
example : fineForDays 10 = dollars 5_000 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def gv534 : OpenQuestion where
  sections := [(.HS, "247.002")]
  question := "Houston Code §§ 28-454(6)d. and 28-603(8)d. exempt services under Government \
    Code § 534.152, which is not in the current Government Code. Does the exemption follow \
    the program's successor provision?"
  assumed := "The exemption is modelled as an input (`Exemption.waiverServices`)."

theorem gv534_settled : Settled gv534 := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28BoardingHomes
