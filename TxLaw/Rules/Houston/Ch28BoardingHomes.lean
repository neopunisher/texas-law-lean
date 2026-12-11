import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article XIV: boarding homes

Written from the printed code (Supplement No. 92), §§ 28-451 to 28-471, as
rewritten by Ord. No. 2018-225: what a boarding home is and its fifteen
exemptions, the permit and its business-day deadlines, operating
requirements, revocation, variances for reasonable accommodation, appeals,
and the $500 daily fine.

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
inspection's certificate-of-occupancy branches (§ 28-467(a)), the variance
factors (§ 28-469(c), Bool inputs), and § 1-10(b)(6)'s offense list.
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
of hire"; (c) beds "at least six feet long and three feet wide"; (d) records
five years; (g)(1) exit training "within 24 hours"; (g)(3) twice a year. -/
def employeeStatementTimely (businessDays : Nat) : Bool := businessDays ≤ 10
def bedOk (lengthIn widthIn : Nat) : Bool := 72 ≤ lengthIn && 36 ≤ widthIn
def recordsOk (years : Nat) : Bool := 5 ≤ years
def trainingOk (hoursToExitTraining perYear : Nat) : Bool := hoursToExitTraining ≤ 24 && 2 ≤ perYear

/-! ## 4. Revocation and appeals: §§ 28-468 to 28-470 -/

/-- § 28-468(b)(2): "more than five violations ... in a one-year period". -/
def moreThanFiveInYear (days : List Nat) : Bool := windowHas 6 365 days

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
