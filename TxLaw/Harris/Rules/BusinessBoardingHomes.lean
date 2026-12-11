import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 28, Subchapter 28A: Boarding Home Regulations

The Boarding Home Regulations for Unincorporated Harris County (Order of
1-26-2021, amended 9-14-2021 and 9-19-2023), Sections 1–6: who administers
them and where they apply (§§ 1.2–1.3), the definitions (§ 1.4), the Class 1
facility permit (§§ 2.1–2.7), the Class 2 owner/employee permit
(§§ 3.1–3.7), operating rules (§§ 4.1–4.6), penalties (§ 5.1) and the
cumulative-effect clause (§ 6.2). Appendix A (the Texas Boarding House Model
Standards) is a separate block. Written from `data/derived/harris/text.jsonl`
in the three passes of `TxLaw.Rules.Theft`:

1. **Types** – the facts the regulations ask about.
2. **The text, clause by clause** – each test named after its subsection.
3. **Statements and proofs** – what follows, including gaps and conflicts.

Money is in cents, periods in days (day numbers count from any fixed day),
share holdings in basis points.

Subsection letters are not printed in the source; where the text cites one
("Subsection 2.2(d)") the letter is recovered by counting paragraphs, and
that reading is named in the doc comment.

Findings stated as theorems rather than settled silently:
* § 2.2(d) limits theft and forgery to felonies, but § 2.2(f) bars anyone
  convicted of any offense under Penal Code chs. 31 or 32, so the felony
  limit does nothing (`theft_felony_limit_ineffective`,
  `forgery_felony_limit_ineffective`). § 2.2(e) is wholly inside § 2.2(f)
  (`listE_sub_listF`). Only an offense under H&S § 260.0051 (and an
  out-of-state analogue) is in (d) without being in (f)
  (`hs_260_0051_only_in_D`).
* § 3.2 copies § 2.2, but in § 3.2 the offense list is (a), and its (b)
  still says "not listed in subsection (d)", which in § 3.2 is the catch-all
  list containing every theft and every Class A or higher offense; so § 3.2(b)
  read literally reaches nobody (`rule32b_empty`).
* § 3.1 says a Class 2 application is denied for failure to produce "all
  documents and information required by Subsection 3.1(e)(1)-(4)", but
  counted, § 3.1(e) is "The Applicant shall be a Boarding Home Owner and/or
  Employee"; the four-item document list is § 3.1(i) (`s3_1_docs` uses the
  list).
* § 4.5 requires a Volunteer to hold a Class 2 permit, but § 3.1 says the
  Applicant "shall be a Boarding Home Owner and/or Employee", and a Volunteer
  is by definition neither paid nor an Employee; a Volunteer cannot comply
  (`volunteer_cannot_comply`).
* § 2.2(b) says a renewal "shall be denied" for unpaid fines; § 2.6 says it
  "may be denied" (`unpaid_fines_conflict`).
* § 2.3: a Class 1 revocation or suspension becomes final seven days after
  the letter is *posted on the door*, though notice is given by certified
  mail; with no posting it never becomes final (`no_posting_never_final`).
  § 2.4's five-day request clock runs from finality, after the home may
  already have been closed (`closure_before_appeal_deadline`); and for a
  denial the clock has no starting point (`denial_appeal_deadline_unstated`).
* § 3.3 fixes when a Class 2 *suspension* becomes final (third day after the
  letter is sent) but not a *revocation* (`class2_revocation_finality_unstated`).
* § 3.5 lets a revoked holder reapply after 180 days, but § 3.2 lets the
  application be denied for a revocation within the preceding year
  (`reapply_may_still_be_denied`).
* § 5.1 cites H&S § 769.003, as do §§ 2.2 and 3.2 ("769.003(c)"); the corpus
  has no such section (checked by `#guard` below).

Not modelled: the content of Appendix A (its own block), the fee amounts
(set by the Administrator: parameters), what a "reasonable time" or
"deplorable conditions" is. A reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BusinessBoardingHomes

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Officials the regulations name. -/
inductive Official where
  /-- The Harris County Sheriff, the Boarding Home Permit Administrator (§ 1.2). -/
  | sheriff
  | peaceOfficer
  /-- The Fire Marshal or designee (§ 1.4 "Fire Safety Official"). -/
  | fireSafety
  /-- The County Engineer and Engineering Department employees (§ 1.4). -/
  | engineering
  /-- Public Health Services, Local Health Authority or designee (§ 1.4). -/
  | publicHealth
  | other
  deriving DecidableEq, Repr

/-- What the Administrator does with permits (§ 1.2). -/
inductive Power where
  | process | issue | investigate | suspend | revoke | deny
  deriving DecidableEq, Repr

/-- Where a boarding home is (§ 1.3). -/
structure Location where
  /-- Inside the corporate limits of a municipality. -/
  inMunicipality : Bool
  /-- The municipality has an interlocal agreement with the county adopting
  these Regulations (§ 1.3(b)). -/
  interlocal : Bool := false
  deriving DecidableEq, Repr

/-- The services in the § 1.4 "Boarding Home" definition. -/
inductive Service where
  | communityMeals | lightHousework | mealPreparation | transportation
  | groceryShopping | moneyManagement | laundry | medicationAssistance
  deriving DecidableEq, Repr

/-- What an establishment does, for § 1.4 "Boarding Home". -/
structure Establishment where
  /-- Persons with disabilities or elderly persons lodged who are unrelated
  to the owner by blood or marriage. -/
  unrelatedLodgers : Nat
  services : List Service
  /-- Provides personal care services (H&S § 247.002). -/
  personalCare : Bool
  deriving DecidableEq, Repr

/-- Acts with a resident's medication. -/
inductive MedAct where
  | remind | openContainer | placeInHand | refillReminder
  /-- Administering medication: personal care under § 2.3(a)(5). -/
  | administer
  deriving DecidableEq, Repr

/-- The personal care services named in § 2.3(a)(5). -/
inductive CareAct where
  | feeding | changingClothing | bathing | administeringMedication | medicalDevices
  deriving DecidableEq, Repr

/-- The ten ties that make someone a "Boarding Home Owner" (§ 1.4). -/
structure OwnerTies where
  ownershipOrProfits : Bool := false
  partnerDirectorAgentOfficer : Bool := false
  /-- Share of the outstanding shares of an owning entity, in basis points. -/
  shareBasisPoints : Nat := 0
  assumedNameCertificate : Bool := false
  leaseOrRealProperty : Bool := false
  certificateOfCompliance : Bool := false
  alarmPermit : Bool := false
  utilityAccount : Bool := false
  foodPreparationLicense : Bool := false
  appliedForClass1 : Bool := false
  deriving DecidableEq, Repr

/-- A person who does work at a boarding home (§ 1.4). -/
structure Worker where
  providesServices : Bool := true
  /-- Paid as employee, temporary, contract consultant, 1099 contractor, etc. -/
  paid : Bool
  resident : Bool := false
  closeContact : Bool := true
  owner : Bool := false
  deriving DecidableEq, Repr

/-- Grade of an offense. -/
inductive Grade where
  | classC | classB | classA | stateJail | felony
  deriving DecidableEq, Repr

def Grade.rank : Grade → Nat
  | .classC => 0 | .classB => 1 | .classA => 2 | .stateJail => 3 | .felony => 4

/-- "Class A misdemeanor or felony" or higher. -/
def Grade.atLeastA (g : Grade) : Bool := 2 ≤ g.rank

/-- Which law a conviction is under. -/
inductive Law where
  | penal | healthSafety
  /-- Another state, federal law or the UCMJ. -/
  | otherJurisdiction
  deriving DecidableEq, Repr

/-- A conviction. `chapter` is the Penal Code chapter containing `sec`
(e.g. "21" for "21.08"); for H&S only `sec` matters. -/
structure Conviction where
  law : Law := .penal
  chapter : String := ""
  sec : String := ""
  grade : Grade
  /-- For `otherJurisdiction`: elements "substantially similar" to an
  offense in the § 2.2(d) list. -/
  similarToListD : Bool := false
  deriving DecidableEq, Repr

/-- Adverse actions on a permit. -/
inductive Action where
  | deny | revoke | suspend
  deriving DecidableEq, Repr

/-- What a hearing examiner may order. -/
inductive Ruling where
  | uphold | reverse
  /-- A shorter or longer suspension, in days. -/
  | modifySuspension (days : Nat)
  /-- A revocation changed to a suspension (§ 3.4 only). -/
  | revocationToSuspension (days : Nat)
  deriving DecidableEq, Repr

/-- Who is applying for a Class 2 permit (§ 3.1). -/
inductive Role where
  | owner | employee | volunteer | resident
  deriving DecidableEq, Repr

/-- Fees the Administrator sets (§§ 2.1, 3.1). The text gives no amounts:
"The Boarding Home Permit Administrator will provide the permit fee
schedule". In cents. -/
structure FeeSchedule where
  class1Application : Nat
  class2Application : Nat
  /-- State or federal criminal-history fees passed through (§ 2.2(c)). -/
  criminalHistoryPassThrough : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 1.2 Administration -/

/-- § 1.2: the Sheriff (or authorized agent) is the Administrator. -/
def permitAdministrator : Official := .sheriff

/-- § 1.2: "process, issue, investigate, suspend, revoke, and/or deny". -/
def adminPowers : List Power := [.process, .issue, .investigate, .suspend, .revoke, .deny]

/-! ### § 1.3 Areas covered -/

/-- § 1.3(a)–(b): outside municipalities, and inside one that has adopted
the Regulations by interlocal agreement. -/
def covered (l : Location) : Bool := !l.inMunicipality || l.interlocal

/-- § 1.3(b), § 2.1: an interlocal municipality "must agree to use the
Harris County Boarding Home Permit Office and Administrator". -/
def usesCountyPermitOffice (l : Location) : Bool := covered l

/-! ### § 1.4 Definitions -/

/-- § 1.4 "Boarding Home": lodging for "three or more" unrelated persons with
disabilities or elderly persons, at least one listed service, and no personal
care services. -/
def isBoardingHome (e : Establishment) : Bool :=
  3 ≤ e.unrelatedLodgers && !e.services.isEmpty && !e.personalCare

/-- § 1.4 "Assistance with Self-Administration of Medication": reminding,
opening, placing in hand or on a clean surface, refill reminders. -/
def isAssistance : MedAct → Bool
  | .administer => false
  | _ => true

/-- § 1.4 "Boarding Home Owner": any one of the ten ties; a shareholder
counts if it holds "more than ten percent". -/
def isOwner (t : OwnerTies) : Bool :=
  t.ownershipOrProfits || t.partnerDirectorAgentOfficer || 1000 < t.shareBasisPoints ||
  t.assumedNameCertificate || t.leaseOrRealProperty || t.certificateOfCompliance ||
  t.alarmPermit || t.utilityAccount || t.foodPreparationLicense || t.appliedForClass1

/-- § 1.4 "Boarding Home Employee": provides work or services and is paid in
any designation. -/
def isEmployee (w : Worker) : Bool := w.providesServices && w.paid

/-- § 1.4 "Volunteer": not a resident, not paid, close contact, provides services. -/
def isVolunteer (w : Worker) : Bool :=
  !w.resident && !w.paid && w.closeContact && w.providesServices

/-- § 1.4 (end of "Boarding Home Employee") and § 3.1(b): "A resident of a
Boarding Home cannot hold a Class 2 permit." -/
def residentMayHoldClass2 : Bool := false

/-! ### § 2.1 Class 1 application -/

/-- § 2.1, the accompanying documents. Ages are in days on the application
date. -/
structure Class1Application where
  fireReportAge : Nat
  occupancyCertificateAge : Nat
  engineerCertificate : Bool
  /-- Needed only when operating under an assumed name. -/
  assumedName : Bool := false
  assumedNameCertificate : Bool := false
  formativeDocuments : Bool
  feePaid : Bool
  applicantPhotoId : Bool
  employeeListWithIds : Bool
  class2Applied : Bool
  leaseOrTitle : Bool
  perjuryCertification : Bool
  reportingStatement : Bool
  /-- § 2.1: "The Applicant(s) shall be the Boarding Home's Owner(s)." -/
  applicantIsOwner : Bool
  deriving DecidableEq, Repr

/-- § 2.1: fire inspection report and occupancy certificate "within 90 days
prior to making application". -/
def fresh (age : Nat) : Bool := age ≤ 90

/-- § 2.1: a complete application. -/
def class1Complete (a : Class1Application) : Bool :=
  fresh a.fireReportAge && fresh a.occupancyCertificateAge && a.engineerCertificate &&
  (!a.assumedName || a.assumedNameCertificate) && a.formativeDocuments && a.feePaid &&
  a.applicantPhotoId && a.employeeListWithIds && a.class2Applied && a.leaseOrTitle &&
  a.perjuryCertification && a.reportingStatement && a.applicantIsOwner

/-- § 2.1: "Incomplete applications will result in denial of the application
and forfeiture of the application fee": the refund is nothing. -/
def refundOnIncomplete (_fees : FeeSchedule) : Nat := 0

/-- The state of the § 2.1 inspection process. -/
structure Inspections where
  /-- Inspections done (each application "allows for three"). -/
  count : Nat
  /-- The latest inspection passed. -/
  passed : Bool
  /-- Days since the first inspection. -/
  daysSinceFirst : Nat
  backgroundChecksPassed : Bool
  trainingDone : Bool
  /-- "The Applicant(s) must be present in person during any inspection." -/
  applicantPresent : Bool := true
  deriving DecidableEq, Repr

inductive Decision where
  | approve | deny | pending
  deriving DecidableEq, Repr

/-- § 2.1: approve when the home passes inspection (within three, within
90 days of the first), background checks pass and training is complete;
deny after a third failed inspection or after 90 days. -/
def inspectionDecision (i : Inspections) : Decision :=
  if 90 < i.daysSinceFirst then .deny
  else if i.passed && i.count ≤ 3 && i.applicantPresent then
    if i.backgroundChecksPassed && i.trainingDone then .approve else .pending
  else if 3 ≤ i.count then .deny
  else .pending

/-- § 2.1 (capitals): a home may operate only once the permit is approved,
issued and displayed; not while an application (or § 2.4 appeal) is pending. -/
def mayOperate (issued displayed appealPending : Bool) : Bool :=
  issued && displayed && !appealPending

/-- § 2.1: the permit is "not transferable, assignable, or divisible". -/
def class1Transferable : Bool := false

/-- § 2.1: before an ownership change "the new Owner(s) must apply and
receive" a permit. -/
def ownershipChangeOk (newOwnerPermitDay changeDay : Option Nat) : Bool :=
  match newOwnerPermitDay, changeDay with
  | some p, some c => p ≤ c
  | none, some _ => false
  | _, none => true

/-! ### § 2.2 / § 3.2 criminal history -/

def dChapters : List String := ["19", "20"]
def dSections : List String :=
  ["21.02", "21.11", "22.011", "22.02", "22.04", "22.041", "22.08", "25.031", "25.08",
   "28.02", "29.02", "29.03", "21.08", "21.12", "21.15", "22.05", "22.021", "22.07",
   "32.31", "33.021", "34.02", "35A.02", "42.09", "30.02"]

/-- § 2.2(d) = § 3.2(a): the disqualifying list. Forgery (§ 32.21) and theft
(ch. 31) only "punishable as a felony". -/
def listD (c : Conviction) : Bool :=
  match c.law with
  | .penal => dChapters.contains c.chapter || dSections.contains c.sec ||
      (c.sec == "32.21" && c.grade == .felony) || (c.chapter == "31" && c.grade == .felony)
  | .healthSafety => c.sec == "260.0051"
  | .otherJurisdiction => c.similarToListD

def fChapters : List String :=
  ["19", "20", "20A", "21", "22", "25", "28", "29", "30", "31", "32", "33", "33A",
   "34", "35", "35A", "71"]
def fSections : List String := ["48.015", "48.02", "48.03", "48.04"]

/-- § 2.2(f) = § 3.2(d): the employment/volunteer bar, ending with "any
other offense punishable as a Class A misdemeanor or felony". -/
def listF (c : Conviction) : Bool :=
  (c.law == .penal && (fChapters.contains c.chapter || fSections.contains c.sec)) ||
  c.grade.atLeastA

/-- § 2.2(e): "any theft, Class A misdemeanor, or higher offense not listed
in subsection (d)" (in § 2.2, (d) is `listD`). -/
def listE (c : Conviction) : Bool :=
  ((c.law == .penal && c.chapter == "31") || c.grade.atLeastA) && !listD c

/-- § 3.2(b) as written: the same words, but in § 3.2 "subsection (d)" is
the catch-all list `listF`. -/
def listE32 (c : Conviction) : Bool :=
  ((c.law == .penal && c.chapter == "31") || c.grade.atLeastA) && !listF c

/-- § 2.2(a), (d)–(f): a conviction that bars a person from owning or working. -/
def barred (c : Conviction) : Bool := listD c || listE c || listF c

/-- § 2.2(a): a Class 1 permit "shall be initially denied or denied for
renewal" if the owner/operator has such a conviction. -/
def ownerDisqualified (cs : List Conviction) : Bool := cs.any barred

/-- § 2.2(a): an employee with such a conviction: the permit "may be denied,
suspended, revoked, or denied renewal", "based on the facts". -/
def employeeMayCostPermit (employeeConvictions : List Conviction) : Bool :=
  employeeConvictions.any barred

/-- § 2.2(g) / § 3.2(c): a background check "completed within the past two
years, and is repeated every year thereafter". Ages in days. Choice: a year
is 365 days. -/
def backgroundCurrent (ageWhenStarted daysSinceLatest : Nat) : Bool :=
  ageWhenStarted ≤ 2 * 365 && daysSinceLatest ≤ 365

/-- § 2.2(g): the owner "will immediately discharge" a barred employee or
volunteer. -/
def mustDischarge (cs : List Conviction) : Bool := cs.any barred

/-- § 2.2(c): the owner pays the state/federal criminal-history fees "in
addition to the permit fee". -/
def class1Cost (f : FeeSchedule) : Nat := f.class1Application + f.criminalHistoryPassThrough

/-- How strongly a ground leads to denial. -/
inductive Force where
  | mustDeny | mayDeny | none
  deriving DecidableEq, Repr

/-- § 2.2(b): unpaid fines without an approved payment plan: "shall be
denied", initial or renewal. -/
def finesForce22 (unpaidNoPlan : Bool) : Force := if unpaidNoPlan then .mustDeny else .none

/-- § 2.6(c): renewal "may be denied" for unpaid fines. -/
def finesForce26 (unpaidNoPlan : Bool) : Force := if unpaidNoPlan then .mayDeny else .none

/-! ### § 2.3 Class 1 revocation or suspension -/

/-- § 2.3(a)'s grounds; the list is "not limited to" them. -/
inductive Class1Ground where
  | standardsViolation | misleadingApplication | shouldNotHaveIssued
  | infestationOrDeplorable
  /-- Personal care services without the required state licenses. -/
  | personalCare (act : CareAct) (licensed : Bool)
  | otherViolation
  deriving DecidableEq, Repr

/-- § 2.3(a): the Administrator "may revoke or suspend" on any ground. -/
def class1MayRevoke : Class1Ground → Bool
  | .personalCare _ licensed => !licensed
  | _ => true

/-- § 2.3(b): final "on the seventh day after the revocation or suspension
letter is posted on an entrance door". -/
def class1FinalDay (postedDay : Option Nat) : Option Nat := postedDay.map (· + 7)

/-- § 2.3(b): "After the required 7-day notice ... may immediately close". -/
def mayClose (postedDay : Option Nat) (today : Nat) : Bool :=
  match class1FinalDay postedDay with
  | some f => f ≤ today
  | none => false

/-- § 2.3(d): residents of an unpermitted home in unsafe or unsanitary
conditions may be rehoused "without any notice period". -/
def mayRehouseNow (permitted unsafeConditions : Bool) : Bool := !permitted && unsafeConditions

/-! ### § 2.4 / § 3.4 appeals -/

/-- § 2.4(c): request "no later than five days from the date the boarding
home permit revocation or suspension became final". For a denial the text
gives no start. -/
def class1RequestDeadline (a : Action) (postedDay : Option Nat) : Option Nat :=
  match a with
  | .deny => none
  | _ => (class1FinalDay postedDay).map (· + 5)

/-- § 3.3: notice "within five days from the date on which the ... letter was
drafted". -/
def class2NoticeTimely (drafted sent : Nat) : Bool := sent ≤ drafted + 5

/-- § 3.3: "A suspension ... shall become final on the third day after the
suspension letter is emailed or mailed". Nothing says when a revocation or
denial does. -/
def class2FinalDay (a : Action) (sent : Nat) : Option Nat :=
  match a with
  | .suspend => some (sent + 3)
  | _ => none

/-- § 3.4(c): request "within five days from the date when the ... letter was
transmitted". -/
def class2RequestDeadline (sent : Nat) : Nat := sent + 5

/-- §§ 2.4(c), 3.4(c): a late request waives the hearing. -/
def hearingWaived (deadline requestDay : Nat) : Bool := deadline < requestDay

/-- § 2.4(g)–(h): the examiner may uphold or reverse a denial or
revocation, and uphold, reverse or modify (shorter or longer) a suspension. -/
def examinerMay1 : Action → Ruling → Bool
  | .deny, .uphold | .deny, .reverse => true
  | .revoke, .uphold | .revoke, .reverse => true
  | .suspend, .uphold | .suspend, .reverse | .suspend, .modifySuspension _ => true
  | _, _ => false

/-- § 3.4(g)–(i): as § 2.4, plus a revocation may be modified or changed to a
suspension, unless the violation "calls for mandatory revocation". -/
def examinerMay2 (mandatoryRevocation : Bool) : Action → Ruling → Bool
  | .revoke, .reverse => !mandatoryRevocation
  | .revoke, .revocationToSuspension _ => !mandatoryRevocation
  | .revoke, .modifySuspension _ => false
  | a, r => examinerMay1 a r

/-- §§ 2.4(f), 3.4(f): if the applicant or owner is not present in person,
the adverse action stands ("automatically denied, revoked, or suspended";
"automatically upheld"). -/
def hearingResult (present : Bool) (ruling : Ruling) : Ruling :=
  if present then ruling else .uphold

/-- §§ 2.4(j), 3.4(k): written order "within five business days" of the hearing. -/
def orderTimely (businessDaysAfterHearing : Nat) : Bool := businessDaysAfterHearing ≤ 5

/-- §§ 2.4(b), 3.4(a): the examiner "shall not have participated in any
investigation". -/
def examinerQualified (participatedInInvestigation : Bool) : Bool := !participatedInInvestigation

/-- § 3.4(b): no work at any boarding home while an appeal is pending; with
§ 3.1, none while an application is pending either. -/
def mayWork (class2Issued appealPending : Bool) : Bool := class2Issued && !appealPending

/-! ### §§ 2.5, 3.5 reapplication -/

/-- § 2.5(a) "after the expiration of 180 days"; § 3.5 "after 180 days" from
the examiner's ruling. Choice: from day `ruling + 180` on. § 2.5(c): after an
immediate closure the owner "may be barred" (`barred`). -/
def mayReapply (barred : Bool) (ruling day : Nat) : Bool := !barred && ruling + 180 ≤ day

/-! ### §§ 2.6, 3.6 renewal; §§ 2.7, 3.7 contents -/

/-- §§ 2.7(a), 3.7(a): "valid for one year". Choice: 365 days. -/
def expires (issued : Nat) : Nat := issued + 365

/-- §§ 2.6(a), 3.6(a): renewal "starting 90 days before the expiration". -/
def inRenewalWindow (expiry filed : Nat) : Bool := expiry ≤ filed + 90 && filed < expiry

/-- §§ 2.6(b), 3.6(b): filed in the window, the old permit "will remain in
effect until" the Administrator decides (`decided`, a day). -/
def inEffect (issued : Nat) (renewalFiled : Option Nat) (decided today : Nat) : Bool :=
  today < expires issued ||
  match renewalFiled with
  | some f => inRenewalWindow (expires issued) f && today < decided
  | none => false

/-- § 2.7(c): what a Class 1 permit shows. -/
inductive Class1Field where
  | issued | expires | homeName | address | ownerNames | ownershipType
  | emergencyContact | residentCapacity | administratorSignature
  deriving DecidableEq, Repr

def class1Fields : List Class1Field :=
  [.issued, .expires, .homeName, .address, .ownerNames, .ownershipType,
   .emergencyContact, .residentCapacity, .administratorSignature]

/-- § 3.7(c): what a Class 2 permit shows. -/
inductive Class2Field where
  | issued | expires | holderName | colorPhoto | homesPermitted | emergencyContact
  | administratorSignature
  deriving DecidableEq, Repr

def class2Fields : List Class2Field :=
  [.issued, .expires, .holderName, .colorPhoto, .homesPermitted, .emergencyContact,
   .administratorSignature]

/-- §§ 2.7(d), 3.7(d): the Administrator keeps a signed copy. -/
def administratorKeepsCopy : Bool := true

/-! ### § 3.1 Class 2 application -/

/-- § 3.1: a Class 2 application. -/
structure Class2Application where
  role : Role
  photoId : Bool
  socialSecurityCard : Bool
  /-- Certification of no § 2.2(d)–(f) offense. -/
  noOffenseCertification : Bool
  /-- Mailing address, e-mail and 24/7 phone. -/
  contacts : Bool
  /-- § 3.2: signed statement on the duty to report. -/
  reportingStatement : Bool
  /-- The facility already holds a Class 1 permit. -/
  facilityHasClass1 : Bool
  convictions : List Conviction := []
  deriving DecidableEq, Repr

/-- § 3.1 document list (counted, § 3.1(i)(1)–(4); the text cites "3.1(e)"). -/
def s3_1_docs (a : Class2Application) : Bool :=
  a.photoId && a.socialSecurityCard && a.noOffenseCertification && a.contacts

/-- § 3.1(e): "The Applicant shall be a Boarding Home Owner and/or Employee";
§ 3.1(b): never a resident. -/
def eligibleRole : Role → Bool
  | .owner | .employee => true
  | _ => false

/-- § 3.1 and § 3.2(a)–(d): a Class 2 permit may be issued only with all
documents, an eligible applicant, a facility already permitted ("shall not be
issued until the owner/operator has obtained the Class 1"), and no barring
conviction. -/
def mayIssueClass2 (a : Class2Application) : Bool :=
  s3_1_docs a && a.reportingStatement && eligibleRole a.role && a.facilityHasClass1 &&
  !a.convictions.any barred

/-- § 3.2(f): the discretionary denial grounds. -/
structure Class2Discretion where
  misleading : Bool := false
  age : Nat
  /-- Days from a Class 1 or 2 revocation to this filing, if any. -/
  daysSinceRevocation : Option Nat := none
  feeUnpaid : Bool := false
  finesUnpaidNoPlan : Bool := false
  deriving DecidableEq, Repr

/-- § 3.2(f): "may result in the denial". "Within a one-year period
immediately preceding": choice, 365 days inclusive. -/
def class2MayDeny (d : Class2Discretion) : Bool :=
  d.misleading || d.age < 18 ||
  (match d.daysSinceRevocation with | some n => n ≤ 365 | none => false) ||
  d.feeUnpaid || d.finesUnpaidNoPlan

/-- § 3.2 (last) and § 5.1: a building owner who leases to a boarding home
operator, has actual knowledge of abuse, neglect or exploitation, and fails to
report to DFPS commits a Class A misdemeanor (H&S § 260.0091). -/
def landlordOffense (leasesToOperator knows reported : Bool) : Option Grade :=
  if leasesToOperator && knows && !reported then some .classA else none

/-- § 3.1: Class 2 permits are not transferable. -/
def class2Transferable : Bool := false

/-! ### § 3.3 Class 2 revocation or suspension -/

/-- § 3.3(a)'s grounds. -/
inductive Class2Ground where
  | violation | notDisplayed | criminalCharge (convicted : Bool)
  | noPermitForLocation | misleading | shouldNotHaveIssued
  deriving DecidableEq, Repr

/-- § 3.3(a)(3): a pending listed case means suspension; a conviction means
revocation ("shall"). Other grounds: revocation or suspension "may" follow
(`none` = no mandatory action). -/
def class2Mandatory : Class2Ground → Option Action
  | .criminalCharge false => some .suspend
  | .criminalCharge true => some .revoke
  | _ => none

/-- § 3.3(a)(2): the holder must display the permit "on his/her person at
all times while on the premises". -/
def displayOk (onPremises wearing : Bool) : Bool := !onPremises || wearing

/-! ### § 4 operations -/

/-- § 4.1: after notice of amended Standards, an owner closing instead of
complying must say so "within five days of receipt". -/
def closingNoticeTimely (received told : Nat) : Bool := told ≤ received + 5

/-- § 4.1: then "thirty days" to arrange transfers and cease operations,
counted from the Administrator's notice. -/
def ceaseBy (administratorNotice : Nat) : Nat := administratorNotice + 30

/-- § 4.2, § 4.5: operating without a Class 1, or employing (or having work
done by an Owner, Employee or Volunteer) without a Class 2, is a violation. -/
def s4_2_violation (operates hasClass1 : Bool) (workersWithoutClass2 : Nat) : Bool :=
  (operates && !hasClass1) || 0 < workersWithoutClass2

/-- § 4.5: who needs a Class 2 permit to provide work or service. -/
def needsClass2 (w : Worker) : Bool := w.owner || isEmployee w || isVolunteer w

/-- § 4.3: what must be posted in a common area. -/
structure Postings where
  permit : Bool
  complaintSign : Bool
  reportsAvailableNotice : Bool
  inspectionSummary : Bool
  /-- Nearest public health agency and an advocacy organization. -/
  contactsNotice : Bool
  deriving DecidableEq, Repr

/-- § 4.3: all five; a violation "may be grounds for denial, revocation, or
suspension". -/
def postingsComply (p : Postings) : Bool :=
  p.permit && p.complaintSign && p.reportsAvailableNotice && p.inspectionSummary && p.contactsNotice

/-- § 4.4(a): eviction needs 30 days' notice, unless there is an immediate
need or the resident or guardian chooses to move. -/
def evictionOk (noticeDays : Nat) (immediateNeed residentChooses : Bool) : Bool :=
  30 ≤ noticeDays || immediateNeed || residentChooses

/-- § 4.4(a): rent "prorated for the number of days lived", all other funds
returned. Money in cents. Choice: the home keeps the prorated rent rounded
down. -/
def refund (rentPaid periodDays daysLived otherFunds : Nat) : Nat :=
  rentPaid - rentPaid * daysLived / periodDays + otherFunds

/-- § 4.4(b): the owner, or a Class 2 holder, available 24/7; residents never
serve. -/
def coverageOk (ownerAvailable class2PartyAvailable residentServing : Bool) : Bool :=
  (ownerAvailable || class2PartyAvailable) && !residentServing

/-- § 4.6: who may inspect and enter "at reasonable times". -/
def mayInspect (o : Official) (reasonableTime : Bool) : Bool :=
  reasonableTime &&
  match o with
  | .peaceOfficer | .fireSafety | .engineering | .publicHealth | .sheriff => true
  | .other => false

/-- § 4.6(b): excluding such an inspector is a violation. -/
def exclusionViolation (o : Official) (excluded : Bool) : Bool := excluded && mayInspect o true

/-! ### § 5.1 penalties; § 6.2 cumulative effect -/

/-- § 5.1(a): operating without a permit is a Class B misdemeanor (H&S
§ 260.0051). -/
def operatingWithoutPermitGrade : Grade := .classB

/-- § 5.1(c): "$1,000 per violation", each day a separate violation. Cents. -/
def finePerViolation : Nat := 1_000_00

def fine (violations days : Nat) : Nat := finePerViolation * violations * days

/-- § 5.1(e): hiring or keeping someone convicted under the listed chapters
or of a Class A or higher offense "may be a class A misdemeanor"; same list
as `listF`. -/
def hiringOffense (c : Conviction) (hiresOrKeeps : Bool) : Bool := hiresOrKeeps && listF c

/-- § 6.2: authority under these Regulations "does not limit" other authority. -/
def limitsOtherAuthority : Bool := false

/-! ## 3. Statements and proofs -/

theorem administrator_is_sheriff : permitAdministrator = .sheriff := rfl

theorem unincorporated_covered (l : Location) (h : l.inMunicipality = false) :
    covered l = true := by simp [covered, h]

theorem city_without_agreement_not_covered :
    covered { inMunicipality := true, interlocal := false } = false := rfl

/-- Providing personal care takes an establishment out of the definition;
§ 2.3(a)(5) treats it as a ground for revoking a boarding home's permit. -/
theorem personal_care_not_boarding_home (e : Establishment) (h : e.personalCare = true) :
    isBoardingHome e = false := by simp [isBoardingHome, h]

theorem two_lodgers_not_boarding_home (e : Establishment) (h : e.unrelatedLodgers < 3) :
    isBoardingHome e = false := by
  simp [isBoardingHome]; intro h'; omega

/-- Administering medication is not "assistance" (§ 1.4) but personal care
(§ 2.3(a)(5)). -/
theorem administering_not_assistance : isAssistance .administer = false := rfl

theorem ten_percent_not_owner : isOwner { shareBasisPoints := 1000 } = false := rfl
theorem over_ten_percent_owner : isOwner { shareBasisPoints := 1001 } = true := rfl

theorem volunteer_not_employee (w : Worker) (h : isVolunteer w = true) :
    isEmployee w = false := by
  cases w; simp_all [isVolunteer, isEmployee]

/-- § 2.1: no approval after 90 days from the first inspection. -/
theorem no_approval_after_90 (i : Inspections) (h : 90 < i.daysSinceFirst) :
    inspectionDecision i = .deny := by simp [inspectionDecision, h]

/-- § 2.1: a third failed inspection ends the application. -/
theorem third_failure_denies (i : Inspections) (h1 : i.passed = false) (h2 : 3 ≤ i.count) :
    inspectionDecision i = .deny := by
  unfold inspectionDecision; split <;> simp_all

theorem pending_cannot_operate (d : Bool) : mayOperate false d false = false := rfl
theorem appeal_cannot_operate (i d : Bool) : mayOperate i d true = false := by
  simp [mayOperate]

/-- Ch. 31 any grade bars an employee though § 2.2(d) names theft only as a felony. -/
theorem theft_felony_limit_ineffective (c : Conviction) (h1 : c.law = .penal)
    (h2 : c.chapter = "31") : barred c = true := by
  simp [barred, listF, h1, h2, fChapters]

theorem forgery_felony_limit_ineffective (c : Conviction) (h1 : c.law = .penal)
    (h2 : c.chapter = "32") : barred c = true := by
  simp [barred, listF, h1, h2, fChapters]

/-- Class C theft is outside (d) yet barred by (f). -/
example : listD { chapter := "31", sec := "31.03", grade := .classC } = false := by decide
example : barred { chapter := "31", sec := "31.03", grade := .classC } = true := by decide

/-- Every Class A or higher offense is in (f). -/
theorem atLeastA_in_F (c : Conviction) (h : c.grade.atLeastA = true) : listF c = true := by
  simp [listF, h]

/-- § 2.2(e) adds nothing to § 2.2(f). -/
theorem listE_sub_listF (c : Conviction) (h : listE c = true) : listF c = true := by
  simp only [listE, Bool.and_eq_true, Bool.or_eq_true] at h
  simp only [listF, Bool.or_eq_true, Bool.and_eq_true]
  rcases h.1 with ⟨h1, h2⟩ | h1
  · left; refine ⟨h1, Or.inl ?_⟩; simp at h2; simp [h2, fChapters]
  · right; exact h1

/-- § 3.2(b) as written ("not listed in subsection (d)", meaning § 3.2's
catch-all list) reaches nobody. -/
theorem rule32b_empty (c : Conviction) : listE32 c = false := by
  unfold listE32
  cases hF : listF c
  · simp only [listF, Bool.or_eq_false_iff] at hF
    have hA := hF.2
    cases hl : c.law <;> simp_all [fChapters]
  · simp

/-- An H&S § 260.0051 conviction (operating without a permit, Class B by
§ 5.1) is in (d) but not (f). -/
theorem hs_260_0051_only_in_D :
    let c : Conviction := { law := .healthSafety, sec := "260.0051", grade := .classB }
    listD c = true ∧ listF c = false := by decide

/-- Indecent exposure (§ 21.08, a Class B offense) disqualifies an owner. -/
theorem indecent_exposure_disqualifies :
    ownerDisqualified [{ chapter := "21", sec := "21.08", grade := .classB }] = true := by decide

theorem unpaid_fines_conflict :
    finesForce22 true = .mustDeny ∧ finesForce26 true = .mayDeny := ⟨rfl, rfl⟩

theorem incomplete_forfeits (f : FeeSchedule) : refundOnIncomplete f = 0 := rfl

/-- With no posting on the door, a Class 1 revocation never becomes final and
the home may not be closed under § 2.3(b). -/
theorem no_posting_never_final (today : Nat) : mayClose none today = false := rfl

/-- The home may be closed on day `p + 7`; the hearing request is due as late
as `p + 12`. -/
theorem closure_before_appeal_deadline (p : Nat) :
    mayClose (some p) (p + 7) = true ∧ class1RequestDeadline .revoke (some p) = some (p + 12) := by
  simp [mayClose, class1FinalDay, class1RequestDeadline]

theorem denial_appeal_deadline_unstated (p : Option Nat) :
    class1RequestDeadline .deny p = none := rfl

theorem class2_revocation_finality_unstated (s : Nat) : class2FinalDay .revoke s = none := rfl

/-- A Class 2 suspension is final before the request deadline. -/
theorem class2_suspension_final_before_deadline (s : Nat) :
    ∃ f, class2FinalDay .suspend s = some f ∧ f < class2RequestDeadline s :=
  ⟨s + 3, rfl, by simp [class2RequestDeadline]⟩

/-- The Class 1 examiner cannot turn a revocation into a suspension; the
Class 2 examiner can, unless revocation is mandatory. -/
theorem examiner_powers_differ :
    examinerMay1 .revoke (.revocationToSuspension 30) = false ∧
    examinerMay2 false .revoke (.revocationToSuspension 30) = true ∧
    examinerMay2 true .revoke (.revocationToSuspension 30) = false := ⟨rfl, rfl, rfl⟩

/-- A conviction makes revocation mandatory, so the examiner cannot reverse it. -/
theorem conviction_revocation_stands :
    class2Mandatory (.criminalCharge true) = some .revoke ∧
    examinerMay2 true .revoke .reverse = false := ⟨rfl, rfl⟩

theorem absent_upheld (r : Ruling) : hearingResult false r = .uphold := rfl

/-- Reapplication after 180 days is allowed, but a revocation within the
preceding year may still sink it. -/
theorem reapply_may_still_be_denied (r : Nat) :
    mayReapply false r (r + 180) = true ∧
    class2MayDeny { age := 30, daysSinceRevocation := some 180 } = true := by
  simp [mayReapply, class2MayDeny]

/-- A renewal filed on time keeps the permit in effect past its expiry until
the decision. -/
theorem timely_renewal_carries_over (issued decided : Nat) (h : issued + 365 < decided) :
    inEffect issued (some (issued + 300)) decided (issued + 365) = true := by
  simp [inEffect, inRenewalWindow, expires]; omega

theorem late_renewal_lapses (issued decided : Nat) :
    inEffect issued (some (issued + 365)) decided (issued + 365) = false := by
  simp [inEffect, inRenewalWindow, expires]

theorem class1_nine_fields : class1Fields.length = 9 := rfl
theorem class2_seven_fields : class2Fields.length = 7 := rfl

theorem resident_cannot_get_class2 (a : Class2Application) (h : a.role = .resident) :
    mayIssueClass2 a = false := by simp [mayIssueClass2, eligibleRole, h]

theorem no_class2_before_class1 (a : Class2Application) (h : a.facilityHasClass1 = false) :
    mayIssueClass2 a = false := by simp [mayIssueClass2, h]

/-- § 4.5 requires a Volunteer to hold a Class 2 permit; § 3.1 lets only
Owners and Employees apply. -/
theorem volunteer_cannot_comply (w : Worker) (a : Class2Application)
    (hw : isVolunteer w = true) (ha : a.role = .volunteer) :
    needsClass2 w = true ∧ mayIssueClass2 a = false := by
  constructor
  · simp [needsClass2, hw]
  · simp [mayIssueClass2, eligibleRole, ha]

theorem refund_at_least_other_funds (r p d o : Nat) : o ≤ refund r p d o := by
  simp [refund]

theorem refund_at_most_paid (r p d o : Nat) : refund r p d o ≤ r + o := by
  simp [refund]

/-- A resident who lived 10 of 30 days on $900 rent gets $600 back. -/
example : refund 900_00 30 10 0 = 600_00 := rfl

theorem fine_ten_days : fine 1 10 = 10_000_00 := rfl

theorem fine_daily (v d : Nat) : fine v (d + 1) = fine v d + finePerViolation * v := by
  simp [fine, Nat.mul_succ]

theorem resident_never_covers (o c : Bool) : coverageOk o c true = false := by
  simp [coverageOk]

theorem eviction_short_notice : evictionOk 29 false false = false := rfl

theorem excluding_peace_officer_violation : exclusionViolation .peaceOfficer true = true := rfl

/-- Example: a completed Class 1 application with a 100-day-old fire report
is incomplete. -/
example : class1Complete
    { fireReportAge := 100, occupancyCertificateAge := 10, engineerCertificate := true,
      formativeDocuments := true, feePaid := true, applicantPhotoId := true,
      employeeListWithIds := true, class2Applied := true, leaseOrTitle := true,
      perjuryCertification := true, reportingStatement := true,
      applicantIsOwner := true } = false := rfl

/-! ## Citations -/

/-- Provisions of ch. 28 this block encodes. -/
def countyCites : List (Nat × String) :=
  [(28, "1.2_Administration"),
   (28, "1.3_Areas_Covered_By_These_Regulations"),
   (28, "1.4_General_Definitions"),
   (28, "2.1_Application"),
   (28, "2.2_Denial_Of_Class_1_Boarding_Home_Permit"),
   (28, "2.3_Revocation_Or_Suspension_Of_A_Class_1_Boarding_Home_Permit"),
   (28, "2.4_Class_1_Boarding_Home_Permit_Appeals"),
   (28, "2.5_Reapplication_For_A_Class_1_Boarding_Home_Permit"),
   (28, "2.6_Renewal_Of_A_Class_1_Boarding_Home_Permit"),
   (28, "2.7_Contents_Of_A_Class_1_Boarding_Home_Permit"),
   (28, "3.1_Application"),
   (28, "3.2_Denial_Of_A_Class_2_Boarding_Home_Permit"),
   (28, "3.3_Revocation_Or_Suspension_Of_A_Class_2_Boarding_Home_Permit."),
   (28, "3.4_Class_2_Boarding_Home_Permit_Appeals."),
   (28, "3.5_Reapplication_For_A_Class_2_Boarding_Home_Permit"),
   (28, "3.6_Renewal_Of_A_Class_2_Boarding_Home_Permit"),
   (28, "3.7_Contents_Of_A_Class_2_Boarding_Home_Permit"),
   (28, "4.1_Compliance_With_The_Texas_Boarding_House_Model_Standards_Is_Mandatory"),
   (28, "4.2_Class_1_Boarding_Home_Permit_Required"),
   (28, "4.3_Class_1_Boarding_Home_Permit_And_Required_Documents_Displayed"),
   (28, "4.4_Class_1_Permit_Holders_Responsibilities_To_Residents"),
   (28, "4.5_Class_2_Boarding_Home_Permit_Required"),
   (28, "4.6_Inspection_By_Law_Enforcement_And_Other_Public_Officials"),
   (28, "5.1_Penalties_For_Violations_Of_These_Regulations"),
   (28, "6.2_Cumulative_Effect")]

#guard countyCitesExist countyCites

/-- State sections the regulations rest on or cite. -/
def cites : List (Code × String) :=
  [(.HS, "260.004"), (.HS, "260.005"), (.HS, "260.0051"), (.HS, "260.007"),
   (.HS, "260.008"), (.HS, "260.009"), (.HS, "260.0091"), (.HS, "247.002"),
   (.HR, "48.052"), (.PE, "38.172"), (.PE, "37.02"), (.PE, "37.10"), (.GV, "791.001")]

#guard citesExist cites

-- §§ 2.2, 3.2 and 5.1 cite "Texas Health and Safety Code 769.003(c)"; the
-- corpus has no H&S § 769.003.
#guard !citesExist [(.HS, "769.003")]

end TxLaw.Harris.Rules.BusinessBoardingHomes
