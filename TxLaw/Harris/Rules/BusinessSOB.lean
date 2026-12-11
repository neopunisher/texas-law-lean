import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 28, Subchapter 28F (part 1): Sexually Oriented Businesses

What the county's sexually oriented business regulations (Order of 8-6-1996,
as amended by the Orders of 10-09-2012 and 10-23-2018) say in their general
provisions and their Class 1 (business) permit rules: authority and purpose
(§ 1.1), who administers and enforces them (§ 1.2), where they apply (§ 1.3),
the general definitions (§ 1.4), the Class 1 application, inspections and
documents (§ 2.1), denial (§ 2.2), revocation and suspension (§ 2.3), appeals
to the hearing examiner and the district court (§§ 2.4–2.5), reapplication,
renewal and the permit's contents (§§ 2.6–2.8), display (§ 2.9), distance
restrictions (§ 2.10), conduct on the premises (§ 2.11), inspection (§ 2.12),
age (§ 2.13), prohibited conduct (§ 2.14), prohibited employment (§ 2.15) and
the human trafficking sign (printed as "2.6", history § 2.16). Class 2
(individual) permits and the venue-specific sections 3–9 are in a separate
block (`BusinessSOBVenues`).

Written from `data/derived/harris/text.jsonl` in the three passes of
`TxLaw.Rules.Theft`: types, the text clause by clause, statements and proofs.
Distances in feet, sign sizes in inches, periods and dates in days (calendar
dates as `yyyymmdd` numbers where the text names one), money in cents.

Findings stated as theorems rather than settled silently:
* § 2.9(d) says a display violation "may be grounds" for denial, revocation
  or suspension, but § 2.2(a)(1) says a permit "shall be denied" on any
  violation of any Section (`display_may_vs_shall`).
* § 2.12(e) makes excluding an inspector mandatory grounds only against "an
  Adult Motel's" Class 1 permit; for every other SOB the subsection names no
  permit sanction of its own (`inspection_sanction_only_adult_motels`).
* § 2.14 has no Class A misdemeanor clause, unlike its siblings, and § 2.16
  (the trafficking sign) has neither a penalty nor an injunction clause; § 1.2
  makes every violation of a Chapter 243 regulation a Class A misdemeanor
  anyway (`every_rule_is_class_a`).
* A revocation or suspension is final on the seventh day after posting
  (§ 2.3(b)) while a hearing may be requested until the thirtieth (§ 2.4(b))
  (`final_before_appeal_window_closes`).
* "Nudity" (§ 1.4) covers only the female breast, but "State of Nudity" /
  "Semi-Nude" covers any "areola of the breast", so a bare male chest is
  semi-nude but not nude (`bare_male_chest_semi_nude_not_nude`).
* § 2.10(b) forbids a location within 2,000 feet "from where two or more SOBs
  are located": one other SOB nearby is no bar (`one_neighbor_is_allowed`).
* § 2.10(d)'s grandfather clause can no longer be claimed: claims had to be
  filed by December 31, 2018 (`no_new_exemption_claims`).
* § 2.1 says failing to produce item (d)(9) (distance proof) denies "the
  distance exemption", but the sentence before denies the whole application
  for any missing item, so the narrower consequence never acts alone
  (`missing_distance_proof_denies_application`).
* § 2.15's offense list and look-back repeat § 2.2(a)(2) word for word, so an
  owner barred from a permit is also barred from working there
  (`employment_bar_is_denial_bar`).
* §§ 2.11 and 2.12 rely on "Adult Motel" "as defined in these regulations";
  the only definition is § 4.1, which begins "As used in this Subsection".
  `adultMotel` is an input here.
* The trafficking-sign provision is printed "Sec 2.6", the same number as the
  reapplication section; its history line says § 2.16. Both anchors are
  checked by `#guard` below.

Not modelled: the content of the hearing evidence, the interlocal common
operating procedure beyond who processes applications, and the state offenses
themselves (they are named by category). A reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BusinessSOB

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The enterprises § 1.4 names in "Sexually Oriented Business". -/
inductive Kind where
  | sexParlor | nudeStudio | modelingStudio | loveParlor | adultBookstore
  | adultMovieTheater | adultVideoArcade | adultMovieArcade | adultVideoStore
  | adultMotel
  /-- "other commercial enterprise". -/
  | other
  deriving DecidableEq, Repr

/-- A business, for the § 1.4 definition. -/
structure Enterprise where
  kind : Kind
  commercial : Bool := true
  /-- "the primary business of which is the offering of a service or the
  selling, renting, or exhibiting of devices or any other items intended to
  provide sexual stimulation or sexual gratification to the customer". -/
  primarySexual : Bool
  deriving DecidableEq, Repr

/-- The activities that make a person an "SOB Employee", § 1.4 (1)–(11). -/
inductive EmployeeActivity where
  | cashRegister | takesOrders | delivers | offersSexualService | doorAttendant
  | security
  /-- cook, chef, kitchen worker, restroom or parking attendant, house mom -/
  | support
  /-- dancer, entertainer or other service provider -/
  | entertainer
  | supervises | accountant
  | appliesClass2
  deriving DecidableEq, Repr

/-- The ties that make someone an "SOB Owner", § 1.4 (1)–(11). -/
structure OwnerTies where
  ownershipOrProfits : Bool := false
  partnerDirectorAgentOfficer : Bool := false
  /-- Percent of the outstanding shares of an owning entity held, in percent. -/
  sharePercent : Nat := 0
  assumedNameCertificate : Bool := false
  signsLease : Bool := false
  certificateOfOccupancy : Bool := false
  paysAdvertising : Bool := false
  signsAlarmPermit : Bool := false
  opensUtilities : Bool := false
  tabcLicense : Bool := false
  appliesClass1 : Bool := false
  deriving DecidableEq, Repr

/-- How a person relates to an SOB, for "SOB Customer". -/
structure Visit where
  paidAdmission : Bool := false
  purchasedOrPartook : Bool := false
  memberOnPremises : Bool := false
  deriving DecidableEq, Repr

/-- What is uncovered (less than fully opaque covering), for "Nude" and
"State of Nudity". -/
structure Exposure where
  genitals : Bool := false
  pubicArea : Bool := false
  buttocks : Bool := false
  anus : Bool := false
  /-- The breast below the top of the nipple. -/
  breastBelowNippleTop : Bool := false
  areola : Bool := false
  female : Bool
  deriving DecidableEq, Repr

/-- "Specified Anatomical Areas", § 1.4. -/
inductive AnatomicalArea where
  | genitalsPubic | buttock | areola
  deriving DecidableEq, Repr

/-- "Specified Sexual Activities", § 1.4 (1)–(4). -/
inductive SexualActivity where
  | fondling | sexActs | masturbation | excretoryInConnection
  deriving DecidableEq, Repr

/-- The offense categories of § 2.2(a)(2)(A)–(L) and § 2.15(a)(1)–(12). -/
inductive Offense where
  /-- Penal Code ch. 43: prostitution, obscenity, child pornography, ... -/
  | pc43
  /-- Penal Code ch. 20 -/
  | pc20
  /-- Penal Code ch. 21 -/
  | pc21
  /-- Penal Code ch. 22: sexual assault, aggravated sexual assault -/
  | pc22sexual
  /-- Penal Code ch. 25: incest, solicitation of a child, harboring a runaway -/
  | pc25
  /-- Penal Code ch. 47: gambling -/
  | pc47
  /-- Penal Code ch. 32: forgery, credit card abuse, commercial bribery -/
  | pc32
  /-- Health & Safety Code ch. 481, subch. D -/
  | hs481D
  /-- Penal Code ch. 34 -/
  | pc34
  /-- Local Government Code ch. 352, subch. B -/
  | lg352B
  /-- Occupations Code ch. 455 -/
  | oc455
  /-- attempt, conspiracy or solicitation to commit, or an out-of-state or
  federal equivalent -/
  | inchoateOrForeign
  deriving DecidableEq, Repr

/-- One offense in someone's record. "convicted of, entered a plea of nolo
contendere or guilty, received deferred adjudication, or ... currently
charged". Dates in days; `0` where there is no conviction or confinement. -/
structure Prior where
  offense : Offense
  felony : Bool
  violationDay : Nat
  convictionDay : Nat := 0
  releaseDay : Nat := 0
  deriving DecidableEq, Repr

/-- The 13 items a complete Class 1 application must be accompanied by,
§ 2.1(d)(1)–(13). -/
inductive Doc where
  | fireInspection | certificateOfOccupancy | floorplan | tabcLicense
  | assumedName | formativeDocuments | applicationFee | photoId
  | distanceProof | employeeList | class2Proof | leaseOrDeed | certification
  deriving DecidableEq, Repr

/-- All 13, in order. -/
def Doc.all : List Doc :=
  [.fireInspection, .certificateOfOccupancy, .floorplan, .tabcLicense,
   .assumedName, .formativeDocuments, .applicationFee, .photoId,
   .distanceProof, .employeeList, .class2Proof, .leaseOrDeed, .certification]

/-- The fee schedule § 2.1(b) has the Administrator provide: "the fees must be
based on the cost of processing the applications and investigating the
applicants" (Loc. Gov't Code § 243.009). No amount is in the text; it lives in
the SOB Permit Administrator's schedule. In cents. -/
structure FeeSchedule where
  application : Nat
  renewal : Nat
  deriving DecidableEq, Repr

/-- What § 2.2(a) asks about a Class 1 application. -/
structure Application where
  filedDay : Nat
  /-- (1) the proposed SOB violates or does not comply with the Regulations -/
  violation : Bool := false
  /-- (2) priors of the Applicant and of every officer, director, member,
  partner or participant required to be identified -/
  priors : List Prior := []
  /-- (3) misleading, false or withheld information -/
  misleading : Bool := false
  /-- (4) -/
  applicantAge : Nat
  /-- (5) days before filing that a Class 1 or 2 permit was denied, if any -/
  daysSinceDenial : Option Nat := none
  /-- (6) days before filing that a Class 1 or 2 permit was revoked, if any -/
  daysSinceRevocation : Option Nat := none
  /-- (7) delinquent in county taxes, fees, fines or penalties on an SOB -/
  delinquent : Bool := false
  /-- (8) -/
  feePaid : Bool := true
  /-- (9) days from the initial inspection to the end of the inspection process -/
  inspectionDays : Nat := 0
  /-- (10) days before filing of a Civ. Prac. & Rem. Code ch. 125 judgment
  against a business the Applicant operated, if any -/
  daysSinceCh125Judgment : Option Nat := none
  deriving DecidableEq, Repr

/-- What § 2.10 measures, "in a straight line from the nearest property line
upon which the SOB sits to the nearest property line" of the other use. -/
structure Site where
  /-- Distance to the nearest existing or planned school, place of worship,
  child care facility or residential neighborhood, if any. -/
  nearestSensitive : Option Nat := none
  /-- Distance to each other SOB. -/
  otherSOBs : List Nat := []
  deriving DecidableEq, Repr

/-- The § 2.10(d) grandfather facts. Dates as `yyyymmdd`. -/
structure History where
  /-- Since when the Applicant has continuously owned and operated the SOB at
  the same location and under the same name. -/
  operatingSince : Nat
  /-- When the application claiming the exemption was submitted. -/
  claimFiled : Nat
  /-- Changed name, owner, or added an owner after October 23, 2018. -/
  nameOrOwnerChanged : Bool := false
  /-- Permit suspended, revoked, denied renewal, or allowed to lapse. -/
  permitInterrupted : Bool := false
  deriving DecidableEq, Repr

/-- Where an application or permit stands, for whether the SOB may operate. -/
inductive Stage where
  | applicationPending
  | permitted
  | examinerAppealPending
  /-- District court appeal pending; `sobWonBeforeExaminer` records who won
  before the hearing examiner. -/
  | districtCourtPending (sobWonBeforeExaminer : Bool)
  | deniedOrRevoked
  | suspended
  deriving DecidableEq, Repr

/-- The adverse action under review, § 2.4. -/
inductive Action where
  | denial | suspension | revocation
  deriving DecidableEq, Repr

/-- What the hearing examiner may order, §§ 2.4(f)–(h). -/
inductive Order where
  | uphold | reverse
  /-- A suspension of this many days, shorter or longer. -/
  | suspend (days : Nat)
  deriving DecidableEq, Repr

/-- The operating rules of §§ 2.1 and 2.9–2.16, for their penalty clauses. -/
inductive Rule where
  | s2_1_permitRequired | s2_1_transfer | s2_9_display | s2_10_distance
  | s2_11_conduct | s2_12_inspection | s2_13_age | s2_14_prohibitedConduct
  | s2_15_employment | s2_16_traffickingSign
  deriving DecidableEq, Repr

/-- The permit sanction a subsection attaches. -/
inductive Sanction where
  /-- "shall result in mandatory denial or revocation" -/
  | mandatory
  /-- "may be grounds" -/
  | discretionary
  /-- the subsection names none of its own -/
  | unstated
  deriving DecidableEq, Repr

/-- Who the SOB Permit Administrator is, § 1.2(b), (e) and § 1.4. -/
inductive Administrator where
  | sheriff | sheriffAgent
  /-- The official a city with an interlocal agreement designates. -/
  | municipalDesignee
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 1.1: authority and purpose -/

/-- § 1.1: the Regulations rest on Loc. Gov't Code chs. 234 (massage parlors)
and 243 (SOBs) and "do not legalize anything prohibited under the Texas Penal
Code and any other law(s)". So a thing unlawful elsewhere stays unlawful
whatever these Regulations say. -/
def lawfulOverall (unlawfulElsewhere permittedHere : Bool) : Bool :=
  !unlawfulElsewhere && permittedHere

/-- § 1.1 also disclaims any limit on "the content of any communicative
material" or an adult's access to protected material: no rule here turns on
content. Recorded as a flag. -/
def regulatesContent : Bool := false

/-! ### § 1.2: administration and enforcement -/

/-- § 1.2(a): any law enforcement agency investigates; "All Peace Officers
certified by the State of Texas may enforce". -/
def mayEnforce (stateCertifiedPeaceOfficer : Bool) : Bool := stateCertifiedPeaceOfficer

/-- § 1.2(b), (e): the Administrator is the Sheriff (or agent) in
unincorporated Harris County, and a city's own designee where it has an
interlocal agreement and chose to designate one. -/
def administratorFor (inCityWithInterlocal designated : Bool) : Administrator :=
  if inCityWithInterlocal && designated then .municipalDesignee else .sheriff

/-- § 1.2(b): the Administrator's powers. -/
inductive Power where
  | investigate | deny | issue | attachConditions | suspend | revoke
  deriving DecidableEq, Repr

def Power.all : List Power := [.investigate, .deny, .issue, .attachConditions, .suspend, .revoke]

/-- § 1.2(b), (e): every Administrator, county or city, has all six powers. -/
def hasPower (_a : Administrator) (_p : Power) : Bool := true

/-- § 1.2(c) (Loc. Gov't Code § 243.010(b)): violating a regulation adopted
under ch. 243 is a Class A misdemeanor. -/
def classAMisdemeanor (_r : Rule) : Bool := true

/-- § 1.2(d) (§ 243.010(a)): the county may sue for an injunction. -/
def injunctionAvailable (_r : Rule) : Bool := true

/-! ### § 1.3: area -/

/-- § 1.3: SOB rules apply outside the corporate limits of a municipality
(§ 243.003(c)); massage parlor rules apply in the unincorporated area. §§ 1.2(e)
and 2.1(c) extend them into cities that adopt them by interlocal agreement;
`applies` reads the two together. -/
def applies (inCity interlocalAdopted : Bool) : Bool := !inCity || interlocalAdopted

/-! ### § 1.4: definitions -/

/-- § 1.4, "Sexually Oriented Business". Reading chosen: the trailing "the
primary business of which ..." qualifies every named kind (as in Loc. Gov't
Code § 243.002), so a named kind still needs the primary-business test. -/
def isSOB (e : Enterprise) : Bool := e.commercial && e.primarySexual

/-- The other reading: the named kinds are SOBs as such; only "other
commercial enterprise" needs the primary-business test. -/
def isSOBPerSe (e : Enterprise) : Bool :=
  e.commercial && (e.kind != .other || e.primarySexual)

/-- § 1.4, "SOB Customer" or "SOB Patron": (1) pays to enter, (2) enters and
buys or partakes, or (3) a member on the premises. -/
def isCustomer (v : Visit) : Bool := v.paidAdmission || v.purchasedOrPartook || v.memberOnPremises

/-- § 1.4, "SOB Employee": does "one or more" of activities (1)–(11). -/
def isEmployee (acts : List EmployeeActivity) : Bool := !acts.isEmpty

/-- § 1.4, "SOB Owner", (3): a shareholder holding "more than 10 percent". -/
def bigShareholder (pct : Nat) : Bool := 10 < pct

/-- § 1.4, "SOB Owner": any one of (1)–(11). -/
def isOwner (t : OwnerTies) : Bool :=
  t.ownershipOrProfits || t.partnerDirectorAgentOfficer || bigShareholder t.sharePercent ||
  t.assumedNameCertificate || t.signsLease || t.certificateOfOccupancy ||
  t.paysAdvertising || t.signsAlarmPermit || t.opensUtilities || t.tabcLicense ||
  t.appliesClass1

/-- § 1.4, "Child Care Facility": care of "children under 15 years of age". -/
def childCareAge (age : Nat) : Bool := age < 15

/-- § 1.4, "Nude" or "Nudity": genitals, pubic area or buttocks with less
than a fully opaque covering, or the female breast below the top of the
nipple. -/
def isNude (x : Exposure) : Bool :=
  x.genitals || x.pubicArea || x.buttocks || (x.female && x.breastBelowNippleTop)

/-- § 1.4, "State of Nudity" or "Semi-Nude": fails to cover "a human buttock,
anus, genitalia, and/or areola of the breast". -/
def isSemiNude (x : Exposure) : Bool :=
  x.buttocks || x.anus || x.genitals || x.areola

/-- § 1.4, "Specified Anatomical Areas": (4) "any combination of the
foregoing" adds nothing beyond a non-empty list of (1)–(3). -/
def showsSpecifiedArea (areas : List AnatomicalArea) : Bool := !areas.isEmpty

/-! ### § 2.1: Class 1 application -/

/-- § 2.1(a): an SOB may not operate "for any period of time" without a Class
1 permit; § 2.1(f): nor while the application is pending, until the permit
is "approved ... issued and displayed"; § 2.4(j), § 2.5(c): not while an
appeal to the examiner is pending, nor during a district court appeal unless
it won before the examiner. -/
def mayOperate : Stage → Bool
  | .permitted => true
  | .districtCourtPending won => won
  | _ => false

/-- § 2.1(a): "The Applicant(s) shall apply in person" and "shall be the
SOB's Owner(s)". -/
def properApplicant (inPerson : Bool) (t : OwnerTies) : Bool := inPerson && isOwner t

/-- § 2.1(d)(4), (5): the TABC license is required "if applicable" and the
assumed name certificate only "if the SOB will be operating under an assumed
name". -/
def required (sellsAlcohol assumedName : Bool) : List Doc :=
  Doc.all.filter fun d =>
    match d with
    | .tabcLicense => sellsAlcohol
    | .assumedName => assumedName
    | _ => true

/-- § 2.1(d), last paragraph: "shall be denied upon failure to produce all
documents and information required by Subsection 2.1(d)(1)-(13)"; § 2.1(a)
("Incomplete applications will result in denial"). -/
def complete (sellsAlcohol assumedName : Bool) (provided : List Doc) : Bool :=
  (required sellsAlcohol assumedName).all (· ∈ provided)

/-- § 2.1(d), last paragraph: failure to provide (d)(9) "will result in denial
of the distance exemption". -/
def distanceExemptionDenied (provided : List Doc) : Bool := Doc.distanceProof ∉ provided

/-- § 2.1(a): an incomplete application forfeits the (non-refundable)
application fee; § 2.1(d)(7) makes it non-refundable in every case. Refund in
cents. -/
def refund (_s : FeeSchedule) (_complete : Bool) : Nat := 0

/-- § 2.1(a): "up to three inspections". -/
def maxInspections : Nat := 3

/-- § 2.1(a): "90 days from the initial inspection to complete the inspection
process." -/
def inspectionWindow : Nat := 90

/-- § 2.1(a): the outcome of the inspections. `results` are the pass/fail of
each inspection in order; `days` the days from the initial inspection to the
last one. Approved when one of the first three passes within 90 days. -/
def inspectionApproved (results : List Bool) (days : Nat) : Bool :=
  (results.take maxInspections).any id && days ≤ inspectionWindow

/-- § 2.1(a): after the initial and the second inspection the Applicant is
told in writing what to correct: a correction letter follows each failed
inspection before the third. -/
def correctionLetters (results : List Bool) : Nat :=
  ((results.take 2).filter (! ·)).length

/-- § 2.1(e): a Class 1 permit "is not transferable, assignable, or
divisible"; if ownership changes "the SOB shall be deemed unpermitted". -/
def permittedAfter (ownershipChanged : Bool) (permitted : Bool) : Bool :=
  permitted && !ownershipChanged

/-- § 2.1(g) (Loc. Gov't Code § 243.0075): for a location not currently
licensed or permitted, the sign goes up "not later than the 60th day before
the date the application is filed". -/
def signPostedInTime (postedDay filedDay : Nat) : Bool := postedDay + 60 ≤ filedDay

/-- § 2.1(g): "at least 24 by 36 inches", lettering "at least two inches".
Choice: either orientation of the 24 by 36 is accepted. -/
def preFilingSignOk (w h letter : Nat) : Bool :=
  ((24 ≤ w && 36 ≤ h) || (36 ≤ w && 24 ≤ h)) && 2 ≤ letter

/-- § 2.1(g): the sign rule applies only to a location "not currently
licensed or permitted". -/
def needsPreFilingSign (locationPermitted : Bool) : Bool := !locationPermitted

/-! ### § 2.2: denial -/

/-- The latest of "the date of the violation, or of the conviction, or of the
date of release from confinement". -/
def Prior.lastDate (p : Prior) : Nat := max p.violationDay (max p.convictionDay p.releaseDay)

/-- § 2.2(a)(2) and § 2.15(a): two years for a misdemeanor, five for a felony.
Choice: a year is 365 days. -/
def Prior.lookback (p : Prior) : Nat := if p.felony then 5 * 365 else 2 * 365

/-- "less than two [five] years has elapsed". -/
def Prior.bars (p : Prior) (day : Nat) : Bool := day < p.lastDate + p.lookback

/-- § 2.2(a)(2). -/
def a2 (a : Application) : Bool := a.priors.any (·.bars a.filedDay)
/-- § 2.2(a)(4): "under 18 years of age". -/
def a4 (a : Application) : Bool := a.applicantAge < 18
/-- "within the 365 day period immediately preceding". Choice: day 365 is in. -/
def within365 : Option Nat → Bool
  | some d => d ≤ 365
  | none => false
/-- § 2.2(a)(9): inspection not completed within the 90 days of § 2.1. -/
def a9 (a : Application) : Bool := inspectionWindow < a.inspectionDays
/-- § 2.2(a)(10): a ch. 125 judgment "within five years immediately preceding".
Choice: five years is 5 × 365 days. -/
def a10 (a : Application) : Bool :=
  match a.daysSinceCh125Judgment with
  | some d => d ≤ 5 * 365
  | none => false

/-- § 2.2(a): "A Class 1 SOB Permit shall be denied upon a finding ... of any
of the following facts". -/
def denied (a : Application) : Bool :=
  a.violation || a2 a || a.misleading || a4 a || within365 a.daysSinceDenial ||
  within365 a.daysSinceRevocation || a.delinquent || !a.feePaid || a9 a || a10 a

/-- § 2.2(b): the denial letter is posted on an entrance door "within 30 days"
of being drafted. -/
def noticeDays : Nat := 30

def noticeTimely (draftedDay postedDay : Nat) : Bool := postedDay ≤ draftedDay + noticeDays

/-! ### § 2.3: revocation or suspension -/

/-- § 2.3(a): the Administrator may revoke or suspend for (1) a violation,
(2) misleading information, or (3) a permit that "should not have been issued". -/
def mayRevokeOrSuspend (violation misleading wronglyIssued : Bool) : Bool :=
  violation || misleading || wronglyIssued

/-- § 2.3(b): final "on the seventh day after the ... letter is posted". -/
def finalDays : Nat := 7

def finalOn (postedDay : Nat) : Nat := postedDay + finalDays

/-! ### § 2.4: appeal to the hearing examiner -/

/-- § 2.4(b): request in writing "within 30 days" of posting; otherwise the
right is waived. -/
def requestDays : Nat := 30

def hearingRequestTimely (postedDay receivedDay : Nat) : Bool :=
  receivedDay ≤ postedDay + requestDays

/-- § 2.4(a): the examiner "shall not have participated in any investigation". -/
def examinerQualified (participatedInInvestigation : Bool) : Bool := !participatedInInvestigation

/-- § 2.4(e): if the Applicant or Owner is not present in person, the permit
"shall be automatically denied or revoked". `none` means the examiner decides. -/
def automaticOutcome (presentInPerson : Bool) : Option Order :=
  if presentInPerson then none else some .uphold

/-- §§ 2.4(f)–(h): which orders the examiner may make. On a revocation the
examiner may reverse or substitute a suspension, except where "the specific
violation calls for mandatory revocation". -/
def orderAllowed : Action → Bool → Order → Bool
  | .denial, _, .uphold => true
  | .denial, _, .reverse => true
  | .denial, _, .suspend _ => false
  | .suspension, _, _ => true
  | .revocation, _, .uphold => true
  | .revocation, mandatory, _ => !mandatory

/-- § 2.4(i): the written order "within 30 days from the date of the ...
hearing". -/
def orderDays : Nat := 30

/-! ### § 2.5: district court -/

/-- § 2.5(a): petition "within 30 days after the date of the decision". -/
def districtCourtDays : Nat := 30

def petitionTimely (decisionDay filedDay : Nat) : Bool := filedDay ≤ decisionDay + districtCourtDays

/-! ### § 2.6: reapplication -/

/-- § 2.6(a): reapply "after the expiration of 365 days from the date of the
hearing examiner's ruling". -/
def mayReapply (daysSinceRuling : Nat) : Bool := 365 < daysSinceRuling

/-! ### §§ 2.7–2.8: renewal, term and contents -/

/-- § 2.8(a): "valid for 365 days". -/
def expiresOn (issuedDay : Nat) : Nat := issuedDay + 365

/-- § 2.7(a): renewal may be filed "starting 90 days before the expiration". -/
def inRenewalWindow (expiry day : Nat) : Bool := expiry ≤ day + 90 && day < expiry

/-- § 2.7(b): filed in the window, the old permit stays in effect until the
Administrator decides. -/
def inEffect (expiry day : Nat) (renewalFiledInWindow decided : Bool) : Bool :=
  day < expiry || (renewalFiledInWindow && !decided)

/-- § 2.8(c): what a Class 1 permit contains. -/
structure Permit where
  issued : Option Nat
  expires : Option Nat
  name : Option String
  kind : Option Kind
  address : Option String
  owners : List String
  /-- "what exemptions, if any": recorded even when empty. -/
  exemptionsStated : Bool
  signed : Bool
  deriving DecidableEq, Repr

def Permit.complete (p : Permit) : Bool :=
  p.issued.isSome && p.expires.isSome && p.name.isSome && p.kind.isSome &&
  p.address.isSome && !p.owners.isEmpty && p.exemptionsStated && p.signed

/-! ### § 2.9: display -/

/-- § 2.9(a): posted "conspicuously in plain sight in a common area
accessible to the public and patrons". -/
def displayOk (current conspicuous publicCommonArea : Bool) : Bool :=
  current && conspicuous && publicCommonArea

/-! ### § 2.10: distance -/

/-- § 2.10(a): "within 1,500 feet" of an existing or planned school, place of
worship, child care facility or residential neighborhood. Choice: exactly
1,500 feet is within. -/
def s2_10a (s : Site) : Bool :=
  match s.nearestSensitive with
  | some d => d ≤ 1500
  | none => false

/-- § 2.10(b): "within a distance of 2,000 feet from where two or more SOBs
are located". -/
def s2_10b (s : Site) : Bool := 2 ≤ (s.otherSOBs.filter (· ≤ 2000)).length

/-- § 2.10(d): exempt on proof of continuous operation "prior to October 23,
2018", no change of name or owner and no interruption, with the claim
"submitted on or before December 31, 2018". -/
def exempt (h : History) : Bool :=
  h.operatingSince < 20181023 && h.claimFiled ≤ 20181231 &&
  !h.nameOrOwnerChanged && !h.permitInterrupted

/-- § 2.10: the location is barred. -/
def distanceViolation (s : Site) (h : Option History) : Bool :=
  (s2_10a s || s2_10b s) && !(h.map exempt).getD false

/-! ### §§ 2.11–2.16: conduct on the premises -/

/-- § 2.11(a): no one may knowingly allow specified sexual activities or the
use of the § 7.1(a)(2) devices within the SOB; "does not apply to an 'Adult
Motel'". -/
def s2_11_violated (adultMotel knowinglyAllowed : Bool) : Bool :=
  !adultMotel && knowinglyAllowed

/-- § 2.12(a)–(b): a Class 1 permit is implied consent to inspection by Peace
Officers and Fire Safety Officials; excluding them is unlawful. -/
def s2_12_violated (excludedInspector : Bool) : Bool := excludedInspector

/-- § 2.13(a): nobody under 18 "on the premises ... during business hours". -/
def s2_13_violated (ages : List Nat) (businessHours : Bool) : Bool :=
  businessHours && ages.any (· < 18)

/-- § 2.14(b): three or more of the (a)(1)–(5) offenses on the premises
"within a period of 365 days". `days` are the days they occurred. -/
def s2_14_violated (days : List Nat) : Bool :=
  days.any fun d => 3 ≤ (days.filter fun e => d ≤ e && e < d + 365).length

/-- § 2.15(a): may not employ or contract with an individual whose record has
a barring prior. -/
def s2_15_violated (day : Nat) (workerPriors : List Prior) : Bool :=
  workerPriors.any (·.bars day)

/-- § 2.16 (printed "2.6"): the hotline number on the sign. -/
def hotline : String := "1(888) 373-7888"

/-- § 2.16(b): a sign "adjacent to each entrance, in each public restroom and
in any employee dressing room or breakroom". -/
def signsRequired (entrances publicRestrooms staffRooms : Nat) : Nat :=
  entrances + publicRestrooms + staffRooms

/-- § 2.16(b)–(c): at eye level, obtained from the Administrator. -/
def signOk (eyeLevel fromAdministrator : Bool) : Bool := eyeLevel && fromAdministrator

/-- The permit sanction each subsection names. -/
def sanction (adultMotel : Bool) : Rule → Sanction
  | .s2_1_permitRequired => .unstated
  | .s2_1_transfer => .unstated
  | .s2_9_display => .discretionary
  | .s2_10_distance => .mandatory
  | .s2_11_conduct => .mandatory
  | .s2_12_inspection => if adultMotel then .mandatory else .unstated
  | .s2_13_age => .mandatory
  | .s2_14_prohibitedConduct => .mandatory
  | .s2_15_employment => .mandatory
  | .s2_16_traffickingSign => .unstated

/-- Whether the subsection itself recites the § 243.010(b) Class A clause. -/
def recitesClassA : Rule → Bool
  | .s2_14_prohibitedConduct => false
  | .s2_16_traffickingSign => false
  | _ => true

/-! ## 3. Statements and proofs -/

/-- The two readings of "Sexually Oriented Business" part for a named kind
whose primary business is not sexual (say, a bookstore). -/
theorem sob_readings_differ :
    let e : Enterprise := { kind := .adultBookstore, primarySexual := false }
    isSOB e = false ∧ isSOBPerSe e = true := by decide

/-- The readings agree on "other commercial enterprise". -/
theorem sob_readings_agree_on_other (e : Enterprise) (h : e.kind = .other) :
    isSOB e = isSOBPerSe e := by
  cases e; simp_all [isSOB, isSOBPerSe]

/-- Exactly 10 percent of the shares does not make an owner; 11 does. -/
example : bigShareholder 10 = false ∧ bigShareholder 11 = true := by decide

/-- Anyone who applies for a Class 1 permit is an Owner, so § 2.1(a)'s "shall
be the SOB's Owner(s)" holds of every in-person applicant. -/
theorem applicant_is_owner (t : OwnerTies) (h : t.appliesClass1 = true) : isOwner t = true := by
  simp [isOwner, h]

/-- Anyone who applies for a Class 2 permit is an Employee. -/
theorem class2_applicant_is_employee : isEmployee [.appliesClass2] = true := rfl

/-- Finding: a bare male chest is "Semi-Nude" but not "Nude". -/
theorem bare_male_chest_semi_nude_not_nude :
    let x : Exposure := { areola := true, female := false }
    isSemiNude x = true ∧ isNude x = false := by decide

/-- An exposed anus alone is semi-nude but not nude (unless counted as the
buttocks). -/
example : isSemiNude { anus := true, female := true } = true ∧
    isNude { anus := true, female := true } = false := by decide

/-- § 2.1: an SOB never operates while its application is pending or an
examiner appeal is pending. -/
theorem no_operation_while_pending :
    mayOperate .applicationPending = false ∧ mayOperate .examinerAppealPending = false := by decide

/-- § 2.5(c): during a district court appeal it operates iff it won before the
examiner. -/
theorem district_appeal_operation (won : Bool) : mayOperate (.districtCourtPending won) = won := rfl

/-- All 13 items are required for a business that sells alcohol under an
assumed name. -/
theorem thirteen_items : (required true true).length = 13 := by decide

/-- Item (d)(9) is the distance proof, as § 2.1's cross-reference says. -/
theorem d9_is_distance_proof : Doc.all[8]? = some .distanceProof := rfl

/-- Finding: whoever lacks the distance proof loses the whole application, not
only the exemption. -/
theorem missing_distance_proof_denies_application (alc an : Bool) (provided : List Doc)
    (h : distanceExemptionDenied provided = true) : complete alc an provided = false := by
  simp only [distanceExemptionDenied, decide_eq_true_eq] at h
  cases alc <;> cases an <;>
    simp [complete, required, Doc.all, List.filter, h]

/-- The application fee is never refunded, whatever the schedule says. -/
theorem fee_never_refunded (s : FeeSchedule) (c : Bool) : refund s c = 0 := rfl

/-- A fourth inspection, even a passing one, does not save an application. -/
example : inspectionApproved [false, false, false, true] 60 = false := by decide

/-- Passing on the third inspection on day 90 is in time; on day 91 it is not. -/
example : inspectionApproved [false, false, true] 90 = true ∧
    inspectionApproved [false, false, true] 91 = false := by decide

/-- Two failed inspections before the third mean two correction letters. -/
example : correctionLetters [false, false, true] = 2 := by decide

/-- A change of ownership always ends the permit. -/
theorem ownership_change_unpermits (p : Bool) : permittedAfter true p = false := by
  cases p <;> rfl

/-- The pre-filing sign: posted 60 days before filing is in time, 59 is not. -/
example : signPostedInTime 0 60 = true ∧ signPostedInTime 1 60 = false := by decide

/-- The § 2.2 look-back: a felony released on day 100 bars a permit filed on
day 100 + 5·365 − 1 but not one filed a day later. -/
example : (Prior.bars { offense := .pc43, felony := true, violationDay := 0, convictionDay := 50, releaseDay := 100 } (100 + 5 * 365 - 1)) = true ∧
    (Prior.bars { offense := .pc43, felony := true, violationDay := 0, convictionDay := 50, releaseDay := 100 } (100 + 5 * 365)) = false := by
  decide

/-- Any barring prior denies the application. -/
theorem prior_denies (a : Application) (p : Prior) (hp : p ∈ a.priors)
    (hb : p.bars a.filedDay = true) : denied a = true := by
  have : a2 a = true := List.any_eq_true.mpr ⟨p, hp, hb⟩
  simp [denied, this]

/-- An applicant under 18 is always denied. -/
theorem minor_denied (a : Application) (h : a.applicantAge < 18) : denied a = true := by
  simp [denied, a4, h]

/-- Finding (§ 2.6 vs § 2.2(a)(5)–(6)): one who waits out § 2.6 is past the
§ 2.2 365-day bar too, since the examiner rules on or after the denial. -/
theorem reapply_clears_denial_bar (denialDay rulingDay filedDay : Nat)
    (hr : denialDay ≤ rulingDay) (h : mayReapply (filedDay - rulingDay) = true) :
    within365 (some (filedDay - denialDay)) = false := by
  simp [mayReapply, within365] at *; omega

/-- Finding: a revocation is final (day 7) long before the hearing request
window closes (day 30). -/
theorem final_before_appeal_window_closes (posted : Nat) :
    finalOn posted < posted + requestDays ∧ hearingRequestTimely posted (finalOn posted + 1) = true := by
  simp [finalOn, finalDays, requestDays, hearingRequestTimely]

/-- Absent in person, the adverse action stands. -/
theorem absent_loses : automaticOutcome false = some .uphold := rfl

/-- The examiner may not turn a denial into a suspension. -/
theorem no_suspension_for_denial (d : Nat) (m : Bool) : orderAllowed .denial m (.suspend d) = false := rfl

/-- A mandatory revocation can only be upheld. -/
theorem mandatory_revocation_upheld (o : Order) (h : orderAllowed .revocation true o = true) :
    o = .uphold := by
  cases o <;> simp_all [orderAllowed]

/-- A discretionary revocation may become a suspension of any length. -/
example (d : Nat) : orderAllowed .revocation false (.suspend d) = true := rfl

/-- Renewal: the window opens at day 275 of a permit issued on day 0. -/
example : inRenewalWindow (expiresOn 0) 275 = true ∧ inRenewalWindow (expiresOn 0) 274 = false := by
  decide

/-- Filed in the window, the old permit survives its expiry until decided. -/
theorem renewal_extends (expiry day : Nat) : inEffect expiry day true false = true := by
  simp [inEffect]

/-- Finding: § 2.10(b) is no bar with only one other SOB nearby. -/
theorem one_neighbor_is_allowed : s2_10b { otherSOBs := [10] } = false := by decide

example : s2_10b { otherSOBs := [10, 2000] } = true ∧ s2_10b { otherSOBs := [10, 2001] } = false := by
  decide

/-- Finding: no exemption claim filed after December 31, 2018 succeeds. -/
theorem no_new_exemption_claims (h : History) (hf : 20181231 < h.claimFiled) : exempt h = false := by
  simp [exempt]; omega

/-- A grandfathered SOB next to a school may stay. -/
example : distanceViolation { nearestSensitive := some 100 }
    (some { operatingSince := 19990101, claimFiled := 20181201 }) = false := by decide

/-- Without the exemption the same site is barred. -/
example : distanceViolation { nearestSensitive := some 100 } none = true := by decide

/-- § 2.11 does not reach an adult motel. -/
theorem adult_motel_outside_2_11 (k : Bool) : s2_11_violated true k = false := rfl

/-- § 2.14: three offenses within 365 days violate; spread over two years they
do not. -/
example : s2_14_violated [0, 100, 364] = true ∧ s2_14_violated [0, 200, 400] = false := by decide

/-- Fewer than three offenses never violate § 2.14. -/
theorem two_offenses_never (a b : Nat) : s2_14_violated [a, b] = false := by
  simp only [s2_14_violated, List.any_cons, List.any_nil, List.filter_cons, List.filter_nil]
  split <;> split <;> split <;> split <;> simp

/-- Finding: § 2.15's bar on employment is the § 2.2(a)(2) bar on owners, so
an owner-employee barred from one is barred from the other. -/
theorem employment_bar_is_denial_bar (a : Application) :
    s2_15_violated a.filedDay a.priors = a2 a := rfl

/-- Finding: display is discretionary in § 2.9(d) but any violation of these
Regulations mandates denial under § 2.2(a)(1). -/
theorem display_may_vs_shall (a : Application) (h : a.violation = true) :
    sanction false .s2_9_display = .discretionary ∧ denied a = true := by
  simp [sanction, denied, h]

/-- Finding: § 2.12 names a mandatory sanction only against an adult motel. -/
theorem inspection_sanction_only_adult_motels :
    sanction true .s2_12_inspection = .mandatory ∧ sanction false .s2_12_inspection = .unstated := by
  decide

/-- Finding: § 2.14 and § 2.16 do not recite the Class A clause, but § 1.2(c)
makes every rule a Class A misdemeanor and § 1.2(d) every rule enjoinable. -/
theorem every_rule_is_class_a :
    recitesClassA .s2_14_prohibitedConduct = false ∧ recitesClassA .s2_16_traffickingSign = false ∧
    ∀ r, classAMisdemeanor r = true ∧ injunctionAvailable r = true := by
  refine ⟨rfl, rfl, fun _ => ⟨rfl, rfl⟩⟩

/-- Every Administrator has every power, county or city. -/
theorem administrators_alike (a : Administrator) : Power.all.all (hasPower a) = true := rfl

/-- The Sheriff is the Administrator unless a city with an interlocal
agreement designates its own. -/
example : administratorFor false true = .sheriff ∧ administratorFor true true = .municipalDesignee := by
  decide

/-- Outside a city the Regulations always apply. -/
theorem applies_outside_cities (i : Bool) : applies false i = true := rfl

/-- Nothing here makes lawful what other law forbids. -/
theorem no_legalization (p : Bool) : lawfulOverall true p = false := rfl

/-- A shop with two entrances, one public restroom and one dressing room needs
four trafficking signs. -/
example : signsRequired 2 1 1 = 4 := rfl

/-- A sample permit with every § 2.8(c) item. -/
def samplePermit : Permit :=
  { issued := some 1, expires := some 366, name := some "X", kind := some Kind.adultMotel,
    address := some "1 Main", owners := ["A"], exemptionsStated := true, signed := true }

/-- It is complete; without the signature it is not. -/
example : samplePermit.complete = true ∧ ({ samplePermit with signed := false }).complete = false := by
  decide

/-! ## Citations -/

/-- County provisions encoded by this block. -/
def countyCites : List (Nat × String) :=
  [(28, "Sec_1.1_Authority_To_Regulate_SOB"),
   (28, "Sec_1.2_Administration_Of_SOB_Regulations"),
   (28, "Sec_1.3_Areas_Covered_By_SOB_Regulations"),
   (28, "Sec_1.4_General_Definitions_SOB"),
   (28, "Sec_2.1_Application_For_SOB_Permit"),
   (28, "Sec_2.2_Denial_Of_A_Class_1_SOB_Permit"),
   (28, "Sec_2.3_Revocation_Or_Suspension_Of_A_Class_1_SOB_Permit"),
   (28, "Sec_2.4_Class_1_SOB_Permit_Appeals"),
   (28, "Sec_2.5_District_Court_Appeals_For_Class_1_SOB_Permits"),
   (28, "Sec_2.6_Reapplication_For_A_Class_1_SOB_Permit"),
   (28, "Sec_2.7_Renewal_Of_A_Class_1_SOB_Permit"),
   (28, "Sec_2.8_Contents_Of_A_Class_1_SOB_Permit"),
   (28, "Sec_2.9_Class_1_SOB_Permit_Displayed"),
   (28, "Sec_2.10_Distance_Restrictions"),
   (28, "Sec_2.11_Conduct_Of_Employees,_Independent_Contractors,_And/Or_Customers"),
   (28, "Sec_2.12_Inspection_By_Law_Enforcement"),
   (28, "Sec_2.13_Age_Requirements"),
   (28, "Sec_2.14_Prohibited_Conduct"),
   (28, "Sec_2.15_Prohibited_Employment"),
   (28, "Sec_2.6_Posting_Human_Trafficking_Information")]

#guard countyCitesExist countyCites

/-- State sections the regulations rest on or cite. -/
def cites : List (Code × String) :=
  [(.LG, "243.002"), (.LG, "243.003"), (.LG, "243.0075"), (.LG, "243.009"),
   (.LG, "243.010"), (.PE, "37.02"), (.PE, "37.10"), (.PE, "20A.02"),
   (.PE, "43.25"), (.GV, "2001.174")]

#guard citesExist cites

end TxLaw.Harris.Rules.BusinessSOB
