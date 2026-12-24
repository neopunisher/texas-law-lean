import TxLaw.Rules.Core

/-!
# Transportation Code ch. 730: the Motor Vehicle Records Disclosure Act

Who may get personal information that a Texas agency holds because of a
driver's license, registration, title or ID card, what they may do with it,
and what happens to people who sell it. With Government Code § 552.130, which
sends public-information requests here. Written from the official text as
downloaded. S.B. 15 (effective June 18, 2021) added the sale and deletion
provisions and rewrote the § 730.007(a)(2) list, including the employer and
volunteer check in (N); H.B. 1893 (effective September 1, 2025) added only the
police-video license plate rules, § 730.007(h) and Gov't Code § 552.130(f).
Text of §§ 730.007 and 730.013 before June 18, 2021 is not modelled, so
`permittedUse` should not be asked about an earlier date.

The structure: nothing goes out (§ 730.004) unless § 730.005 (must), § 730.006
(must, with consent) or § 730.007 (may; and in one case must) says so. Those
three overlap without saying which governs:
* the same safety, theft and recall matters are "shall" in § 730.005 and "may"
  in § 730.007(a)(2)(B), where only three items may be released;
* § 730.007(b) limits what "under this section" may be released to those three
  items, while § 730.007(e), in the same section, requires release of "any
  requested personal information" to prevent identity theft.

Not modelled: the federal Driver's Privacy Protection Act (18 U.S.C. ch. 123),
which this chapter implements and which has its own penalties and damages;
agency rules; fees (§ 730.011) and conditions (§ 730.012); § 730.007(a-1), (f),
(g); which days are legal holidays (`deleteByOn` takes them);
§ 730.013(c-2), the duty to tell each recipient that it may not pass the
information to anyone unauthorized; § 730.0121, the deletion rules agencies
must adopt. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.MotorVehicleRecords
open TxLaw.Rules

def cites : List (Code × String) :=
  [(.TN, "730.003"), (.TN, "730.004"), (.TN, "730.005"), (.TN, "730.006"),
   (.TN, "730.007"), (.TN, "730.010"), (.TN, "730.0121"), (.TN, "730.0122"),
   (.TN, "730.0123"), (.TN, "730.013"), (.TN, "730.014"), (.TN, "730.015"),
   (.TN, "730.016"), (.TN, "1.002"), (.GV, "311.005"), (.GV, "311.014"), (.GV, "552.130")]
#guard citesExist cites

/-- S.B. 15: the sale prohibition, civil suit and deletion duty. -/
def saleRulesFrom : Day := date 2021 6 18
/-- S.B. 15 § 8: the present § 730.007(a)(2) list, with (N). -/
def employerCheckFrom : Day := date 2021 6 18
/-- H.B. 1893: the police-video license plate rules. -/
def videoPlateRuleFrom : Day := date 2025 9 1

/-! ## § 730.003: what is covered -/

/-- "a record that pertains to a motor vehicle operator's or driver's license
or permit, motor vehicle registration, motor vehicle title, or identification
document". -/
inductive Subject where
  | operatorsLicense | registration | title | identificationDocument | other
  deriving DecidableEq, Repr

structure VehicleRecord where
  subject : Subject
  /-- Issued "by an agency of this state or a local agency authorized to issue
  an identification document". -/
  texasIssued : Bool := true
  /-- (4)(A). -/
  motorCarrier : Bool := false
  /-- (4)(B). -/
  collisionReport : Bool := false
  deriving Repr

def isMotorVehicleRecord (r : VehicleRecord) : Bool :=
  r.subject != .other && r.texasIssued && !r.motorCarrier && !r.collisionReport

/-- The items § 730.003(6) speaks of. -/
inductive Datum where
  | photograph | ssn | dateOfBirth | driverId | name | address | zipCode
  | email | telephone | medical
  /-- "vehicle collisions, driving or equipment-related violations, or driver's
  license or registration status". -/
  | collisionHistory | violation | status
  /-- § 730.010. -/
  | thumbOrFingerImage
  deriving DecidableEq, Repr

def personalInformation : Datum → Bool
  | .zipCode | .collisionHistory | .violation | .status => false
  | _ => true

/-! ## Who asks, and for what -/

/-- The matters named in § 730.005 and § 730.007(a)(2)(B). -/
inductive Matter where
  | safety | theft | emissions | recalls
  /-- "performance monitoring" of vehicles or dealers. -/
  | performanceMonitoring
  /-- Of parts: in § 730.007 only. -/
  | partsMonitoring
  /-- Removal of nonowner records from a manufacturer's original owner records.
  `forListedLaw`: done "to carry out the purposes of" a law of § 730.005(6)(A)–(E),
  which § 730.005 asks and § 730.007(a)(2)(B)(v) does not. -/
  | nonownerRecordRemoval (forListedLaw : Bool)
  /-- Under Family Code ch. 231. -/
  | childSupport
  /-- By the Texas Workforce Commission under Labor Code Title 4. -/
  | workforceEnforcement
  /-- Or the administration of elections, "by the secretary of state". -/
  | voterRegistration
  deriving DecidableEq, Repr

/-- The use the requestor has in mind. -/
inductive Use where
  | governmentFunction                          -- (a)(2)(A)
  | vehicleMatter (m : Matter)                  -- § 730.005, (a)(2)(B)
  /-- (C); `solelyToRecover`: to correct "for the sole purpose of preventing
  fraud by, pursuing a legal remedy against, or recovering on a debt or
  security interest against the individual". -/
  | verifyAndCorrect (legitimateBusiness solelyToRecover : Bool)
  | proceeding                                  -- (D)
  | research (publishesRedisclosesOrContacts : Bool)   -- (E)
  /-- (F): by an insurer, insurance support organization or self-insured
  entity or its agent, for claims, antifraud, rating or underwriting. -/
  | insurance
  | towNotice                                   -- (G)
  | licensedInvestigator (licensed permittedPurpose : Bool)  -- (H)
  /-- (I): by an employer, or its agent or insurer, about a holder of a
  commercial driver's license. -/
  | commercialDriverEmployer
  | tollProject                                 -- (J)
  /-- (K): by a consumer reporting agency, for a purpose the Fair Credit
  Reporting Act permits. -/
  | consumerReport
  /-- (L): by a motor vehicle manufacturer, dealership or distributor, or its
  agent or service provider, for market research. -/
  | marketResearch
  | dealerOrRegulated (holdsListedLicense : Bool)      -- (M)
  /-- (N): the person "is employed by, works under a contract with, or
  volunteers for" the requestor. -/
  | checkOwnWorker (worksForRequestor : Bool)
  | preventIdentityTheftOrFraud                 -- (d)
  | marketing
  deriving DecidableEq, Repr

/-- Those § 730.007(c) names. -/
inductive PhotoRecipient where
  /-- (1)(A): "a law enforcement agency, the Texas Department of Motor Vehicles,
  a county tax assessor-collector, or a criminal justice agency", and whether
  "for an official purpose". -/
  | lawEnforcementOrDmvOrAssessor (officialPurpose : Bool)
  /-- (1)(B), (C): a state agency investigating an alleged violation concerning
  Human Resources Code ch. 31 or 33 benefits, or under Labor Code Title 4. -/
  | stateBenefitOrLaborInvestigator
  /-- (2): a court compelling production by subpoena. -/
  | courtSubpoena
  | anyoneElse
  deriving DecidableEq, Repr

structure Requestor where
  /-- § 730.007(a)(1), (d)(1): name, address and any proof the agency requires. -/
  identified : Bool := true
  isSubject : Bool := false
  hasWrittenConsent : Bool := false
  /-- A human being. -/
  naturalPerson : Bool := false
  /-- A business "licensed by, registered with, or subject to regulatory
  oversight by a government agency" (a-2). -/
  regulatedBusiness : Bool := false
  /-- § 730.016(a): convicted of an offense under the chapter, or found to have
  broken an agency rule on release. -/
  ineligible : Bool := false
  /-- § 730.005(5): a motor vehicle manufacturer (the only monitor of
  performance that clause names). -/
  manufacturer : Bool := false
  /-- § 730.007(c): which of those it names is after a photographic image. -/
  photoRecipient : PhotoRecipient := .anyoneElse
  /-- § 730.013(c-1): "receives personal information under Subsection (b)", that
  is, from an authorized recipient who rediscloses it, not from an agency. -/
  receivedUnderB : Bool := false
  deriving Repr

/-! ## §§ 730.005–730.007, 730.010: must, may, may not -/

/-- § 730.005: "shall be disclosed for use in connection with any matter of".
It limits no item and, except in (5) ("performance monitoring of motor vehicles
or motor vehicle dealers by a motor vehicle manufacturer"), asks nothing about
who the requestor is. (6), removal of nonowner records, counts only "to carry out
the purposes of" the laws it lists. (8) is Texas Workforce Commission
enforcement, (9) voter registration and elections "by the secretary of state". -/
def required005 (r : Requestor) : Use → Bool
  | .vehicleMatter .partsMonitoring => false
  | .vehicleMatter .performanceMonitoring => r.manufacturer
  | .vehicleMatter (.nonownerRecordRemoval forListedLaw) => forListedLaw
  | .vehicleMatter _ => true
  | _ => false

/-- § 730.006: "shall be disclosed to a requestor who" is the subject or has
the subject's written consent. -/
def required006 (r : Requestor) : Bool := r.isSubject || r.hasWrittenConsent

/-- § 730.007(a)(2)(B) lists some of the § 730.005 matters, with parts monitoring.
Child support enforcement under ch. 231, Workforce Commission enforcement and the
secretary of state's election work are not in (B), but each is a government
agency, or one acting for it, "carrying out its functions", which is (A). -/
def matterPermitted : Matter → Bool
  | .safety | .theft | .recalls | .performanceMonitoring | .partsMonitoring
  | .nonownerRecordRemoval _ => true
  | .childSupport | .workforceEnforcement | .voterRegistration => true
  | .emissions => false

/-- § 730.007(a)(2)(A)–(N) as amended effective June 18, 2021, with (a-2). The
date only switches (N) off; the rest of the earlier list is not modelled. -/
def permittedUse (d : Day) (r : Requestor) : Use → Bool
  | .governmentFunction => true
  | .vehicleMatter m => matterPermitted m
  | .verifyAndCorrect legit sole =>
      legit && sole && !(r.naturalPerson && !r.regulatedBusiness)
  | .proceeding => true
  | .research misuse => !misuse
  | .insurance => true
  | .towNotice => true
  | .licensedInvestigator licensed purpose => licensed && purpose
  | .commercialDriverEmployer => true
  | .tollProject => true
  | .consumerReport => true
  | .marketResearch => true
  | .dealerOrRegulated licensed => licensed
  | .checkOwnWorker works => decide (employerCheckFrom ≤ d) && works
  | .preventIdentityTheftOrFraud => false   -- not in (a); it is (d)
  | .marketing => false

/-- (b): "The only personal information an agency may release under this
section". -/
def releasableUnder007 (i : Datum) : Bool :=
  i == .name || i == .address || i == .dateOfBirth || i == .driverId

/-- (d)–(e): "shall" release "any requested personal information", once the
agency determines the intent is only that. -/
def required007e (r : Requestor) (u : Use) (agencySatisfied : Bool) : Bool :=
  u == .preventIdentityTheftOrFraud && r.identified && !r.ineligible && agencySatisfied

/-- Must the agency disclose item `i`? Not a thumb or finger image:
"Notwithstanding any other provision of this chapter", § 730.010 lets it be
disclosed "only if disclosure is expressly authorized by law" (no such law is
modelled). -/
def mustDisclose (r : Requestor) (u : Use) (i : Datum) (satisfied : Bool := true) : Bool :=
  personalInformation i && i != .thumbOrFingerImage &&
  (required005 r u || required006 r || required007e r u satisfied)

/-- The discretionary release of § 730.007(a), (b). § 730.016(a)(1) takes it
away from an ineligible person. -/
def mayDiscloseUnder007 (d : Day) (r : Requestor) (u : Use) (i : Datum) : Bool :=
  r.identified && !r.ineligible && permittedUse d r u && releasableUnder007 i

/-- § 730.007(c): "This section does not" prohibit disclosing a photograph to
those (1) names, or prevent a court from compelling it by subpoena (2). -/
def photoNotProhibited : PhotoRecipient → Bool
  | .lawEnforcementOrDmvOrAssessor official => official
  | .stateBenefitOrLaborInvestigator => true
  | .courtSubpoena => true
  | .anyoneElse => false

/-- § 730.004: otherwise "an agency may not disclose". **A choice:** (c) is an
exception to that prohibition too, for the photograph and recipient it names,
whatever the use and without the conditions of (a) and the three items of (b).
§ 730.004 excepts only what §§ 730.005–730.007 provide, so on the other reading
(c) would leave the photograph prohibited all the same. See
`photo_exception_reaches_004`. -/
def agencyMayNot (d : Day) (r : Requestor) (u : Use) (i : Datum) (satisfied : Bool := true) : Bool :=
  personalInformation i && !mustDisclose r u i satisfied && !mayDiscloseUnder007 d r u i &&
    !(i == .photograph && photoNotProhibited r.photoRecipient)

/-! ## Government Code § 552.130: public-information requests -/

/-- (a): excepted if it relates to a license, title, registration or ID issued
by "this state or another state or country"; (b): released only as ch. 730
allows; (f), from September 1, 2025: a license plate caught in a
law-enforcement video "is not confidential under this section or Chapter 730".
Other exceptions may still be asserted. -/
def excepted552_130 (d : Day) (relatesToLicenseTitleOrId plateInPoliceVideo : Bool) : Bool :=
  relatesToLicenseTitleOrId && !(decide (videoPlateRuleFrom ≤ d) && plateInPoliceVideo)

/-- § 730.007(h): a law enforcement agency "may release a video recording" it
holds that shows a plate, on a public-information request, and "is not required
to redact" it. -/
def plateNeedNotBeRedacted (d : Day) (lawEnforcementVideo publicInformationRequest : Bool) : Bool :=
  decide (videoPlateRuleFrom ≤ d) && lawEnforcementVideo && publicInformationRequest

/-! ## What the recipient may do -/

/-- § 730.003(1-a): "a person who is permitted to receive and use personal
information from an agency in a manner authorized by this chapter", asked for the
use `u`: under § 730.005 or § 730.006, or under § 730.007, which § 730.016(a)(1)
closes to an ineligible person. -/
def authorizedRecipient (d : Day) (p : Requestor) (u : Use) : Bool :=
  required005 p u || required006 p ||
    (!p.ineligible && (permittedUse d p u || u == .preventIdentityTheftOrFraud))

/-- § 730.013(a), (b): a recipient `r` may pass information on only for a use
§ 730.007 permits, and never in the format the agency sent it; § 730.016(a)(3)
stops an ineligible `r` altogether. The limit of § 730.007(a-2) is on who the
information goes to, so it is asked of `onward`. (c-1): one who received it under
(b) may not pass it "to a person who is not an authorized recipient". **A
choice:** (a) and (b), which speak of "an authorized recipient", bind that person
too, so (c-1) adds to them. See `secondHandRedisclosure`. -/
def mayRedisclose (d : Day) (r : Requestor) (identicalFormat : Bool) (forUse : Use)
    (onward : Requestor := {}) : Bool :=
  !identicalFormat && !r.ineligible &&
  (permittedUse d onward forUse || forUse == .preventIdentityTheftOrFraud) &&
  (!r.receivedUnderB || authorizedRecipient d onward forUse)

/-- (c): records of whom it was given to and why, for "not less than five
years". -/
def recordKeptLongEnough (years : Nat) : Bool := 5 ≤ years

/-- §§ 730.0122(b), 730.013(d), 730.016(c): "a misdemeanor punishable by a fine
not to exceed $100,000". No jail term is stated. -/
def maxFine : Cents := 100_000_00

/-- § 730.0122(a): selling to someone who is not an authorized recipient. -/
def unlawfulSale (d : Day) (sold buyerAuthorized : Bool) : Bool :=
  decide (saleRulesFrom ≤ d) && sold && !buyerAuthorized

/-- § 730.0123(a): actual damages, topped up to $2,500 if smaller, plus court
costs. -/
def civilRecovery (actual courtCosts : Cents) : Cents := max actual 2_500_00 + courtCosts

/-- (b): an injunction is available when the disclosure was "for compensation". -/
def mayEnjoin (disclosedForCompensation buyerAuthorized : Bool) : Bool :=
  disclosedForCompensation && !buyerAuthorized

/-- § 730.015: "misrepresents the person's identity or ... makes a false
statement to the agency on an application" is a Class A misdemeanor. -/
def falseRequest (misrepresentsIdentity falseStatementOnApplication : Bool) : Option Grade :=
  if misrepresentsIdentity || falseStatementOnApplication then some .classA else none

/-- § 730.016(b): what counts as a conviction. -/
def countsAsConviction (sentenced probationOrDeferredAdjudication deferredDisposition : Bool) : Bool :=
  sentenced || probationOrDeferredAdjudication || deferredDisposition

/-- § 730.016(a)(2): delete everything received "not later than one year after
the date of conviction or the court's final determination". A year is 12 months
(Gov't Code § 311.005(12)), counted as § 311.014(c) counts them: Core's
`plusYears`, so a year from 29 February ends on 28 February. -/
def deleteBy (determined : Day) : Day := plusYears determined 1

/-- `deleteBy` with Gov't Code § 311.014(b) (made applicable by Transp. Code
§ 1.002): a last day that is a Saturday, Sunday or legal holiday carries the
period to the next day that is not. `holiday` marks the legal holidays. -/
def deleteByOn (holiday : Holidays) (determined : Day) : Day :=
  (deleteBy determined).rollPast fun d => isWeekend d || holiday d

theorem deleteBy_le_deleteByOn (holiday : Holidays) (determined : Day) :
    deleteBy determined ≤ deleteByOn holiday determined :=
  LawCore.Day.le_rollPast _ _ _

/-! ## § 730.014(c): bulk contracts -/

structure BulkContract where
  /-- Performance bond the contract requires. -/
  bond : Option Cents
  /-- General liability and cyber-threat coverage required. -/
  insurance : Cents
  /-- (c)(3)(B): the coverage is "reasonably related to the risks associated
  with unauthorized access and use of the records". -/
  coverageFitsRisk : Bool
  barsWarrantyTelemarketing : Bool
  breachNoticeHours : Nat
  bindsThirdPartiesToLaw : Bool
  requiresSecurityMeasures : Bool
  annualThirdPartyReport : Bool
  /-- (d): between government agencies. -/
  betweenGovernments : Bool := false
  deriving Repr

/-- (c)(1) caps the bond ("not more than $1 million"); (c)(3) floors the
insurance ("at least $3 million"). -/
def contractComplies (c : BulkContract) : Bool :=
  (c.betweenGovernments ||
    (c.bond.any (fun b => b ≤ 1_000_000_00) && decide (3_000_000_00 ≤ c.insurance) &&
      c.coverageFitsRisk)) &&
  c.barsWarrantyTelemarketing && c.breachNoticeHours ≤ 48 &&
  c.bindsThirdPartiesToLaw && c.requiresSecurityMeasures && c.annualThirdPartyReport

/-- (e): at least two monitoring records seeded into any bulk release. -/
def seededEnough (seedRecords : Nat) : Bool := 2 ≤ seedRecords

/-! ## What the text does -/

private def today : Day := date 2026 1 5

/-- A marketer gets nothing; a zip code is not personal information at all. -/
theorem marketing_refused_zip_free :
    agencyMayNot today {} .marketing .address = true ∧
    agencyMayNot today {} .marketing .zipCode = false := by decide

/-- One safety request: § 730.005 says the e-mail address "shall be
disclosed"; § 730.007 does not let it be released at all. -/
theorem safety_matter_double :
    mustDisclose {} (.vehicleMatter .safety) .email = true ∧
    mayDiscloseUnder007 today {} (.vehicleMatter .safety) .email = false := by decide

/-- Identity-theft prevention: (e) compels what (b) says may not be released. -/
theorem fraud_prevention_double :
    mustDisclose {} .preventIdentityTheftOrFraud .ssn = true ∧
    releasableUnder007 .ssn = false := by decide

/-- A private individual chasing a debt is outside (a)(2)(C) by (a-2); the
same individual in litigation is within (D). -/
theorem private_creditor :
    mayDiscloseUnder007 today { naturalPerson := true } (.verifyAndCorrect true true) .address = false ∧
    mayDiscloseUnder007 today { naturalPerson := true } .proceeding .address = true := by decide

/-- The employer and volunteer check dates from S.B. 15, June 18, 2021. -/
theorem volunteer_check_dated :
    permittedUse (date 2021 6 17) {} (.checkOwnWorker true) = false ∧
    permittedUse (date 2021 6 18) {} (.checkOwnWorker true) = true := by decide

/-- A plate in a police video stops being confidential on September 1, 2025. -/
theorem video_plate_dated :
    excepted552_130 (date 2025 8 31) true true = true ∧
    excepted552_130 (date 2025 9 1) true true = false := by decide

/-- Performance monitoring: a manufacturer is entitled to the e-mail address;
anyone else has only the discretionary route, which excludes it. -/
theorem monitoring_by_manufacturer :
    mustDisclose { manufacturer := true } (.vehicleMatter .performanceMonitoring) .email = true ∧
    mustDisclose {} (.vehicleMatter .performanceMonitoring) .email = false := by decide

/-- (a-2) follows the information: a regulated business may not pass an address
to an unregulated individual to chase a debt. -/
theorem onward_to_private_creditor :
    mayRedisclose today { regulatedBusiness := true } false (.verifyAndCorrect true true)
      { naturalPerson := true } = false ∧
    mayRedisclose today { regulatedBusiness := true } false (.verifyAndCorrect true true)
      { regulatedBusiness := true } = true := by decide

/-- § 730.016 removes only the § 730.007 route: a person convicted under the
chapter must still be given information under § 730.005. -/
theorem convicted_still_gets_safety :
    mayDiscloseUnder007 today { ineligible := true } .insurance .name = false ∧
    mustDisclose { ineligible := true } (.vehicleMatter .theft) .name = true := by decide

/-- § 730.013(b) allows onward disclosure only for § 730.007 uses, so
information lawfully obtained under § 730.005 for an emissions matter cannot be
passed on for it (unless the use is a government agency's function,
`.governmentFunction`), nor can the subject pass on their own record for any
unlisted use. -/
theorem onward_use_narrower_than_receipt :
    required005 {} (.vehicleMatter .emissions) = true ∧
    mayRedisclose today {} false (.vehicleMatter .emissions) = false ∧
    required006 { isSubject := true } = true ∧
    mayRedisclose today { isSubject := true } false .marketing = false := by decide

/-- The secretary of state's voter registration work is a government agency's
function, so a recipient may pass a name and address on for it. -/
theorem onward_for_elections :
    mayRedisclose today {} false (.vehicleMatter .voterRegistration) = true ∧
    mayRedisclose today {} false (.vehicleMatter .workforceEnforcement) = true ∧
    mayRedisclose today {} false (.vehicleMatter .childSupport) = true := by decide

/-- (c-1): one who got the information from a recipient may not pass it to a
person convicted under the chapter for an insurance use, though may to one who is
still an authorized recipient. -/
theorem second_hand_only_to_authorized :
    mayRedisclose today { receivedUnderB := true } false .insurance { ineligible := true }
      = false ∧
    mayRedisclose today { receivedUnderB := true } false .insurance = true := by decide

/-- § 730.007(c): a police department may be given a driver's photograph for an
official purpose, which (b) alone would forbid; not otherwise, and no other
item. -/
theorem photo_exception_reaches_004 :
    agencyMayNot today { photoRecipient := .lawEnforcementOrDmvOrAssessor true }
      .governmentFunction .photograph = false ∧
    agencyMayNot today { photoRecipient := .lawEnforcementOrDmvOrAssessor false }
      .governmentFunction .photograph = true ∧
    agencyMayNot today {} .governmentFunction .photograph = true ∧
    agencyMayNot today { photoRecipient := .lawEnforcementOrDmvOrAssessor true }
      .governmentFunction .ssn = true := by decide

/-- Removing nonowner records is mandatory disclosure only for the laws
§ 730.005(6) lists; for any other reason it is only permitted, and only three items. -/
theorem nonowner_removal_purpose :
    mustDisclose {} (.vehicleMatter (.nonownerRecordRemoval true)) .email = true ∧
    mustDisclose {} (.vehicleMatter (.nonownerRecordRemoval false)) .email = false ∧
    mayDiscloseUnder007 today {} (.vehicleMatter (.nonownerRecordRemoval false)) .address = true
      := by decide

/-- The $2,500 floor, and costs on top. -/
theorem recovery :
    civilRecovery 0 40_000 = 2_900_00 ∧ civilRecovery 2_500_00 0 = 2_500_00 ∧
    civilRecovery 9_000_00 0 = 9_000_00 := by decide

theorem sale_before_the_act :
    unlawfulSale (date 2021 6 17) true false = false ∧
    unlawfulSale (date 2021 6 18) true false = true ∧
    unlawfulSale today true true = false := by decide

theorem deletion_deadline : deleteBy (date 2026 3 10) = date 2027 3 10 := by decide

/-- A conviction on Friday 13 March 2026: the year ends on Saturday 13 March
2027, so deletion on Monday the 15th is in time. -/
example : deleteBy (date 2026 3 13) = date 2027 3 13 ∧
    deleteByOn noHolidays (date 2026 3 13) = date 2027 3 15 := by decide

/-! ## Open questions -/

namespace CaseLaw

def shallAndMayOverlap : OpenQuestion where
  sections := [(.TN, "730.005"), (.TN, "730.007")]
  question := "For a safety, theft or recall matter, must the agency disclose all personal information to any requestor under § 730.005, or may it disclose only name, address, birth date and license number, to an identified requestor, under § 730.007(a), (b)?"
  assumed := "§ 730.005 governs: it is mandatory and unqualified."

theorem shallAndMayOverlap_settled : Settled shallAndMayOverlap := sorry

def fraudPreventionScope : OpenQuestion where
  sections := [(.TN, "730.007")]
  question := "Does 'any requested personal information' in § 730.007(e) override the three-item limit of § 730.007(b)?"
  assumed := "Yes."

theorem fraudPreventionScope_settled : Settled fraudPreventionScope := sorry

def redisclosureByTheSubject : OpenQuestion where
  sections := [(.TN, "730.003"), (.TN, "730.013")]
  question := "Is a person who receives their own information an 'authorized recipient' bound by § 730.013(b)'s limit on redisclosure?"
  assumed := "Yes, on the words of § 730.003(1-a)."

theorem redisclosureByTheSubject_settled : Settled redisclosureByTheSubject := sorry

/-- `agencyMayNot`, `photo_exception_reaches_004`. -/
def photoExceptionReach : OpenQuestion where
  sections := [(.TN, "730.004"), (.TN, "730.007")]
  question := "§ 730.007(c) says § 730.007 does not prohibit disclosing a photograph to a law enforcement agency and others, but § 730.004 forbids any disclosure except as §§ 730.005-730.007 provide, and § 730.007(b) lists no photograph. May the agency disclose a photograph to a recipient (c) names?"
  assumed := "Yes: (c) excepts that disclosure from the prohibition, without the conditions of § 730.007(a) and (b)."

theorem photoExceptionReach_settled : Settled photoExceptionReach := sorry

/-- `mayRedisclose` with `receivedUnderB`. -/
def secondHandRedisclosure : OpenQuestion where
  sections := [(.TN, "730.003"), (.TN, "730.013")]
  question := "Is a person who receives personal information from an authorized recipient under § 730.013(b), not from an agency, bound by the limits of § 730.013(a) and (b) on format and use, or only by the limit of (c-1) on who may receive it?"
  assumed := "By all three."

theorem secondHandRedisclosure_settled : Settled secondHandRedisclosure := sorry

end CaseLaw

end TxLaw.Rules.TN.MotorVehicleRecords
