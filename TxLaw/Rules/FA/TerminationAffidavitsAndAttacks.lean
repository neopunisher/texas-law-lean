import TxLaw.Rules.Core

/-!
# Family Code: alleged fathers, inability to care, relinquishment and attacks on the order

§§ 161.002, 161.003, 161.103, 161.207 and 161.211, from the official text,
current through 2025. Read with them: §§ 101.0015, 160.402, 160.404, 160.421,
161.1035 and 161.208, and Gov't Code § 311.014.

**Modelled.** The added ways to terminate an alleged father's rights and what a
court needs before it renders such an order (§ 161.002(a)–(f)); termination for
a parent's mental or emotional illness or deficiency (§ 161.003); how an
affidavit of voluntary relinquishment is signed, what it must and may not hold,
when it can be revoked and how (§§ 161.103, 161.1035); who is appointed
managing conservator (§§ 161.207, 161.208); the six-month bar and the limit on
attacks on an order based on an affidavit (§ 161.211), with the due-process
exception of *In re E.R.* for a complete failure of service and its limit for a
parent others have relied on.

**Not modelled.** The grounds of § 161.001 and the best-interest factors (see
`FA.TerminationOrder`, which also has the § 107.013 appointments); repealed
§ 161.002(c); the law for orders under § 161.002(b)(2) or (3) rendered before
2008; earlier versions of these sections and their transition clauses; the
other-state registry search (§ 160.421(b)) and § 161.109; the affidavit of waiver of
interest itself (§ 161.106); § 161.104 rights before appointment; whether a
relinquishment was in fact voluntary; bills of review, Rule 329 and the appeal
deadlines; constitutional limits other than the one noted at § 161.211.

Undefined words ("due diligence", "timely", "credible", "suitable", "reasonable
efforts") are findings a case supplies. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.TerminationAffidavitsAndAttacks

/-- The last day of a period, carried past a weekend or legal holiday
(Gov't Code § 311.014(b)). -/
def extended (holiday : Holidays) (d : Day) : Day := d.rollPast fun x => isWeekend x || holiday x

/-! ## § 161.002: the alleged biological father -/

/-- What § 101.0015 asks about a man. -/
structure Man where
  /-- "alleges himself to be, or is alleged to be, the genetic father or a
  possible genetic father" -/
  saidToBeGeneticFather : Bool := true
  paternityDetermined : Bool := false
  presumedFather : Bool := false
  rightsTerminatedOrDeclaredNone : Bool := false
  maleDonor : Bool := false
  deriving DecidableEq, Repr

/-- § 101.0015(a)–(b). -/
def isAllegedFather (m : Man) : Bool :=
  m.saidToBeGeneticFather && !m.paternityDetermined && !m.presumedFather &&
    !m.rightsTerminatedOrDeclaredNone && !m.maleDonor

#guard isAllegedFather {} && !isAllegedFather { presumedFather := true }

/-- How an admission of paternity is made. (b)(1) asks for no particular form
(`CaseLaw.admissionForm_ruling`). -/
inductive AdmissionForm where
  | chapter160Acknowledgment | informal
  deriving DecidableEq, Repr

/-- What the man filed. Whether a paper admits paternity at all is a finding:
one that does not is `nothing`. -/
inductive Response where
  | nothing
  | admission (form : AdmissionForm)
  | counterclaim
  deriving DecidableEq, Repr

/-- "an admission of paternity or a counterclaim for paternity under Chapter 160" -/
def Response.claimsPaternity : Response → Bool
  | .nothing => false
  | .admission _ => true
  | .counterclaim => true

/-- One attempt to serve citation personally at an address. -/
structure Attempt where
  tried : Bool := true
  succeeded : Bool := false
  deriving DecidableEq, Repr

/-- The facts about one alleged father. -/
structure Father where
  /-- What § 101.0015 asks about him: (b) speaks only of "an alleged father". -/
  man : Man := {}
  served : Bool := false
  response : Response := .nothing
  /-- "timely", which the section does not define. -/
  responseTimely : Bool := false
  /-- The day he registered with the paternity registry, if he did. -/
  registeredOn : Option Day := none
  identityKnown : Bool := true
  /-- The petitioner knows where he is and can find him. -/
  locationKnown : Bool := true
  /-- "after the exercise of due diligence by the petitioner" ((b)(2)), and
  "despite the due diligence of the petitioner" ((b)(4)). -/
  dueDiligence : Bool := false
  /-- "the address provided to the registry" -/
  registryAddress : Attempt := {}
  /-- "any other address for the alleged father known by the petitioner" -/
  otherKnownAddresses : List Attempt := []
  deriving DecidableEq, Repr

/-- § 160.402(a): "(1) before the birth of the child; or (2) not later than the
31st day after the date of the birth of the child." Gov't Code § 311.014(b)
carries a last day off a weekend or holiday. -/
def lastRegistrationDay (holiday : Holidays) (birth : Day) : Day := extended holiday (birth.plus 31)

/-- "registered with the paternity registry under Chapter 160". **A choice:**
only a timely registration counts; § 160.404 speaks of a man who "did not timely
register" (`CaseLaw.lateRegistration`). -/
def registered (holiday : Holidays) (birth : Day) (f : Father) : Bool :=
  match f.registeredOn with
  | some d => decide (d ≤ lastRegistrationDay holiday birth)
  | none => false

/-- "the child is over one year of age at the time the petition ... is filed":
filed after the first birthday. -/
def overOneYear (birth filed : Day) : Bool := decide (plusYears birth 1 < filed)

/-- "the child is under one year of age at the time the petition ... is filed":
filed before the first birthday. **A choice:** on the birthday itself the child
is neither over nor under one year (`CaseLaw.exactlyOneYear`). -/
def underOneYear (birth filed : Day) : Bool := decide (filed < plusYears birth 1)

/-- (b)(1): "timely filing an admission of paternity or a counterclaim for
paternity". -/
def claimedInTime (f : Father) : Bool := f.response.claimsPaternity && f.responseTimely

/-- (b)(1): "after being served with citation, he does not respond by timely
filing an admission of paternity or a counterclaim for paternity under Chapter
160". -/
def b1 (f : Father) : Bool := f.served && !claimedInTime f

/-- (b)(2)(A): "his identity and location are unknown". -/
def b2A (f : Father) : Bool := !f.identityKnown && !f.locationKnown

/-- (b)(2)(B): "his identity is known but he cannot be located". -/
def b2B (f : Father) : Bool := f.identityKnown && !f.locationKnown

/-- (b)(2): over one year old, unregistered, and after due diligence (A) or (B). -/
def b2 (holiday : Holidays) (birth filed : Day) (f : Father) : Bool :=
  overOneYear birth filed && !registered holiday birth f && f.dueDiligence && (b2A f || b2B f)

/-- (b)(3): under one year old and unregistered. No search for him is asked. -/
def b3 (holiday : Holidays) (birth filed : Day) (f : Father) : Bool :=
  underOneYear birth filed && !registered holiday birth f

/-- "the petitioner's attempt to personally serve citation at the address
provided to the registry and at any other address ... has been unsuccessful":
each was tried and none succeeded. -/
def serviceUnsuccessful (f : Father) : Bool :=
  (f.registryAddress :: f.otherKnownAddresses).all fun a => a.tried && !a.succeeded

/-- (b)(4): registered, and personal service failed despite due diligence. -/
def b4 (holiday : Holidays) (birth : Day) (f : Father) : Bool :=
  registered holiday birth f && serviceUnsuccessful f && f.dueDiligence

/-- The four subdivisions of (b). -/
inductive Ground where
  | notAnswering | overOneUnregistered | underOneUnregistered | registeredNotServed
  deriving DecidableEq, Repr

def groundApplies (holiday : Holidays) (birth filed : Day) (f : Father) : Ground → Bool
  | .notAnswering => b1 f
  | .overOneUnregistered => b2 holiday birth filed f
  | .underOneUnregistered => b3 holiday birth filed f
  | .registeredNotServed => b4 holiday birth f

/-- (c-1), first clause: an order "under Subsection (b)(2) or (3) rendered on or
after January 1, 2008, does not require personal service of citation or citation
by publication". `none`: the text says nothing about this order. -/
def c1ServiceNotRequired (g : Ground) (rendered : Day) : Option Bool :=
  if (g = .overOneUnregistered ∨ g = .underOneUnregistered) ∧ date 2008 1 1 ≤ rendered
  then some true else none

/-- (c-1), second clause: "and there is no requirement to identify or locate an
alleged father who has not registered with the paternity registry". `some false`:
no such requirement; `none`: the clause says nothing about this order. **A
choice:** it is read with the limits of the sentence it ends, an order under
(b)(2) or (3) rendered on or after January 1, 2008
(`CaseLaw.secondClauseOfC1`). **A choice:** it does not remove (b)(2)'s own "due
diligence" condition (`CaseLaw.diligenceDespiteC1`). -/
def c1MustIdentifyOrLocate (holiday : Holidays) (birth : Day) (g : Ground) (rendered : Day)
    (f : Father) : Option Bool :=
  if (c1ServiceNotRequired g rendered).isSome && !registered holiday birth f then some false
  else none

/-- (d): termination under (b)(4) "does not require service of citation by
publication". -/
def dPublicationRequired : Bool := false

/-- What the certificate of the registry search says, if there is one. -/
inductive SearchCertificate where
  | notInEvidence | noManRegistered | aManRegistered
  deriving DecidableEq, Repr

/-- § 160.421(a): the search may be requested "on or after the 32nd day after
the date of the birth of the child". -/
def firstSearchRequestDay (birth : Day) : Day := birth.plus 32

/-- (e): no order under (b)(2) or (3) without "a certificate ... indicating
that no man has registered the intent to claim paternity". -/
def eSatisfied (c : SearchCertificate) : Bool := c == .noManRegistered

/-- The record (f) asks for. -/
structure DiligenceRecord where
  swornAffidavitReviewed : Bool := false
  adLitemSubmittedEvidence : Bool := false
  adLitemEvidenceConsidered : Bool := false
  courtFoundDueDiligence : Bool := false
  orderHasSpecificFindings : Bool := false
  deriving DecidableEq, Repr

/-- (f), first sentence: "unless the court, after reviewing the petitioner's
sworn affidavit ... and considering any evidence submitted by the attorney ad
litem ..., has found that the petitioner exercised due diligence". -/
def fMayRender (r : DiligenceRecord) : Bool :=
  r.swornAffidavitReviewed && (!r.adLitemSubmittedEvidence || r.adLitemEvidenceConsidered) &&
    r.courtFoundDueDiligence

/-- (f), second sentence: "The order shall contain specific findings regarding
the exercise of due diligence". -/
def fOrderComplies (r : DiligenceRecord) : Bool := r.orderHasSpecificFindings

/-- What else stands between a ground of (b) and an order. -/
def mayRender (cert : SearchCertificate) (r : DiligenceRecord) : Ground → Bool
  | .notAnswering => true
  | .overOneUnregistered => eSatisfied cert
  | .underOneUnregistered => eSatisfied cert
  | .registeredNotServed => fMayRender r

/-- (a) with (b): the ordinary standards for ending parental rights apply,
"Except as otherwise provided by this section"; (b) adds that "The rights of an
alleged father may be terminated if", so its grounds reach only an alleged father
(§ 101.0015). `ordinaryStandardsMet` is the finding of a § 161.001 ground and
best interest by clear and convincing evidence. **A choice:** a ground of (b)
asks for no separate best-interest finding (`CaseLaw.bestInterestUnderB`).

**A choice:** a timely admission or counterclaim keeps a man out of every
subdivision of (b), although only (1) says so (`CaseLaw.claimUnderOtherGrounds`).
A man who commences a paternity proceeding before termination is owed notice
whether or not he registered (§ 160.402(b)(2)), and *In re O.R.M.* (El Paso
2018), speaking of (b)(1), said: "By filing an admission or counterclaim for
paternity, the alleged father is given the right to require the petitioner to
prove by clear and convincing evidence one of the predicate termination grounds
set forth in Section 161.001(1) and that termination is in the best interest of
the child." -/
def mayTerminateAlleged (holiday : Holidays) (birth filed : Day) (f : Father)
    (cert : SearchCertificate) (r : DiligenceRecord) (ordinaryStandardsMet : Bool) : Bool :=
  ordinaryStandardsMet ||
    (isAllegedFather f.man && !claimedInTime f &&
      [Ground.notAnswering, .overOneUnregistered, .underOneUnregistered, .registeredNotServed].any
        fun g => groundApplies holiday birth filed f g && mayRender cert r g)

/-- § 160.402(b): entitled to notice "regardless of whether he registers" if
"(1) a father-child relationship ... has been established" or "(2) the man
commences a proceeding to adjudicate his paternity before the court has
terminated his parental rights". -/
def entitledDespiteNonregistration (relationshipEstablished commencedBeforeTermination : Bool) :
    Bool :=
  relationshipEstablished || commencedBeforeTermination

/-- § 160.404: terminable "without notice as provided by Section 161.002 if the
man: (1) did not timely register ...; and (2) is not entitled to notice under
Section 160.402 or 161.002". -/
def terminableWithoutNotice (timelyRegistered entitled402 entitled161002 : Bool) : Bool :=
  !timelyRegistered && !(entitled402 || entitled161002)

/- Born 10 January 2025. -/
#guard b1 { served := true }
#guard !b1 { served := true, response := .admission .informal, responseTimely := true }
#guard b1 { served := true, response := .counterclaim, responseTimely := false }
#guard !b1 {}
#guard b2 noHolidays (date 2025 1 10) (date 2026 1 11) { locationKnown := false, dueDiligence := true }
#guard !b2 noHolidays (date 2025 1 10) (date 2026 1 11) { locationKnown := false }
#guard b2A { identityKnown := false, locationKnown := false } && b2B { locationKnown := false }
#guard b3 noHolidays (date 2025 1 10) (date 2026 1 9) {}
/- 10 February 2025 is the 31st day after birth: timely. The 11th is not. -/
#guard lastRegistrationDay noHolidays (date 2025 1 10) = date 2025 2 10
#guard registered noHolidays (date 2025 1 10) { registeredOn := some (date 2025 2 10) }
#guard !registered noHolidays (date 2025 1 10) { registeredOn := some (date 2025 2 11) }
#guard b4 noHolidays (date 2025 1 10)
  { registeredOn := some (date 2025 1 20), dueDiligence := true }
#guard !serviceUnsuccessful { otherKnownAddresses := [{ tried := false }] }
#guard c1ServiceNotRequired .underOneUnregistered (date 2008 1 1) = some true
#guard c1ServiceNotRequired .underOneUnregistered (date 2007 12 31) = none
#guard c1MustIdentifyOrLocate noHolidays (date 2025 1 10) .underOneUnregistered (date 2008 1 1) {}
  = some false
#guard c1MustIdentifyOrLocate noHolidays (date 2025 1 10) .underOneUnregistered (date 2007 12 31) {}
  = none
#guard c1MustIdentifyOrLocate noHolidays (date 2025 1 10) .notAnswering (date 2025 6 1) {} = none
#guard c1MustIdentifyOrLocate noHolidays (date 2025 1 10) .underOneUnregistered (date 2025 6 1)
  { registeredOn := some (date 2025 1 20) } = none
#guard claimedInTime { response := .counterclaim, responseTimely := true } &&
  !claimedInTime { response := .counterclaim }
#guard !dPublicationRequired
#guard firstSearchRequestDay (date 2025 1 10) = date 2025 2 11
#guard eSatisfied .noManRegistered && !eSatisfied .notInEvidence && !eSatisfied .aManRegistered
#guard fMayRender { swornAffidavitReviewed := true, courtFoundDueDiligence := true }
#guard !fMayRender
  { swornAffidavitReviewed := true, courtFoundDueDiligence := true, adLitemSubmittedEvidence := true }
#guard !fOrderComplies {}
#guard !mayTerminateAlleged noHolidays (date 2025 1 10) (date 2025 6 1) {} .notInEvidence {} false
#guard mayTerminateAlleged noHolidays (date 2025 1 10) (date 2025 6 1) {} .noManRegistered {} false
#guard !mayTerminateAlleged noHolidays (date 2025 1 10) (date 2025 6 1)
  { man := { presumedFather := true }, served := true } .noManRegistered {} false
#guard !mayTerminateAlleged noHolidays (date 2025 1 10) (date 2025 6 1)
  { served := true, response := .counterclaim, responseTimely := true } .noManRegistered {} false
#guard terminableWithoutNotice false false false && !terminableWithoutNotice false true false

/-! ## § 161.003: inability to care for the child -/

/-- How firmly a fact was found. -/
inductive Standard where
  | notFound | preponderance | clearAndConvincing
  deriving DecidableEq, Repr

/-- (a)(1): "a mental or emotional illness or a mental deficiency". -/
inductive Condition where
  | mentalIllness | emotionalIllness | mentalDeficiency
  deriving DecidableEq, Repr

/-- The department's place toward the child. -/
inductive DepartmentRole where
  | temporaryManagingConservator | soleManagingConservator | jointManagingConservator | none
  deriving DecidableEq, Repr

structure InabilitySuit where
  filedByDepartment : Bool := true
  filed : Day
  hearing : Day
  condition : Option Condition := none
  /-- (a)(1): the condition "renders the parent unable to provide for the
  physical, emotional, and mental needs of the child". -/
  rendersUnable : Standard := .notFound
  /-- (a)(2): it "will continue to render the parent unable ... until the 18th
  birthday of the child". -/
  willContinueTo18 : Standard := .notFound
  role : DepartmentRole := .none
  /-- (a)(3): since when the department has been "the temporary or sole managing
  conservator" without a break. Either capacity counts, so a change from one to
  the other does not start the time again. -/
  roleSince : Day
  /-- (a)(4): "reasonable efforts to return the child to the parent". -/
  reasonableEfforts : Standard := .notFound
  /-- (a)(5). -/
  bestInterest : Standard := .notFound
  deriving DecidableEq, Repr

/-- The standard for the findings of (a)(1), (4) and (5), for which the section
names none. **A choice:** clear and convincing, as § 161.206(a) asks of grounds
for termination (`CaseLaw.standardForOtherFindings`). -/
def met (s : Standard) : Bool := s == .clearAndConvincing

/-- (a)(1). -/
def a1 (s : InabilitySuit) : Bool := s.condition.isSome && met s.rendersUnable

/-- (a)(2): "proved by clear and convincing evidence". -/
def a2 (s : InabilitySuit) : Bool := s.willContinueTo18 == .clearAndConvincing

/-- (a)(3): "the temporary or sole managing conservator of the child of the
parent for at least six months preceding the date of the hearing". -/
def a3 (s : InabilitySuit) : Bool :=
  (s.role == .temporaryManagingConservator || s.role == .soleManagingConservator) &&
    decide (plusMonths s.roleSince 6 ≤ s.hearing)

/-- (c): "may not be held earlier than 180 days after the date on which the suit
was filed". -/
def cHearingAllowed (filed hearing : Day) : Bool := decide (filed.plus 180 ≤ hearing)

/-- (a), with "in a suit filed by the Department" and the hearing "held in
accordance with Subsection (c)". -/
def mayTerminateForInability (s : InabilitySuit) : Bool :=
  s.filedByDepartment && a1 s && a2 s && a3 s && met s.reasonableEfforts &&
    met s.bestInterest && cHearingAllowed s.filed s.hearing

/-- (b): "Immediately after the filing of a suit under this section, the court
shall appoint an attorney ad litem" for the parent. Neither indigence nor
opposition is asked. -/
def bMustAppointAdLitem (suitUnderThisSection _indigent _opposes : Bool) : Bool :=
  suitUnderThisSection

/-- (d): the appointed attorney stays "for the duration of the suit unless the
parent, with the permission of the court, retains another attorney". -/
def dAdLitemContinues (retainedAnother courtPermits : Bool) : Bool :=
  !(retainedAnother && courtPermits)

/-- A suit where everything is proved, heard 1 July 2027. -/
def proved : InabilitySuit :=
  { filed := date 2027 1 1, hearing := date 2027 7 1, condition := some .mentalIllness,
    rendersUnable := .clearAndConvincing, willContinueTo18 := .clearAndConvincing,
    role := .temporaryManagingConservator, roleSince := date 2027 1 1,
    reasonableEfforts := .clearAndConvincing, bestInterest := .clearAndConvincing }

#guard a1 proved && a2 proved && a3 proved && mayTerminateForInability proved
#guard !a1 { proved with condition := none }
#guard !a2 { proved with willContinueTo18 := .preponderance }
#guard !a3 { proved with role := .jointManagingConservator }
/- Temporary from 1 January, sole since May: `roleSince` is still 1 January. -/
#guard a3 { proved with role := .soleManagingConservator, roleSince := date 2027 1 1 }
#guard !a3 { proved with hearing := date 2027 6 30 }
#guard !met .preponderance
#guard !mayTerminateForInability { proved with filedByDepartment := false }
#guard cHearingAllowed (date 2027 1 1) (date 2027 6 30) &&
  !cHearingAllowed (date 2027 1 1) (date 2027 6 29)
#guard bMustAppointAdLitem true false false
#guard dAdLitemContinues true false && !dAdLitemContinues true true

/-! ## § 161.103: the affidavit of voluntary relinquishment -/

/-- (b)(12): whom the affidavit names to serve as managing conservator. -/
inductive Designee where
  | prospectiveAdoptiveParent | department | licensedAgency
  deriving DecidableEq, Repr

/-- (b)(9): what the affidavit says about revoking. -/
inductive Statement where
  | revocable
  | irrevocable
  | irrevocableFor (days : Nat)
  deriving DecidableEq, Repr

/-- (b)(7): "one of the following, as applicable". -/
inductive OtherParent where
  /-- (A): name and county of residence. -/
  | nameAndCounty
  /-- (B): rights terminated by death or court order. -/
  | rightsTerminated
  /-- (C): the child has no presumed father. -/
  | noPresumedFather
  deriving DecidableEq, Repr

structure Affidavit where
  /-- Whole hours from the birth to the signing; `none` if signed before birth. -/
  hoursAfterBirth : Option Nat
  /-- The day it was executed. -/
  executed : Day
  signedByThatParent : Bool := true
  /-- (a)(1): "whether or not a minor". -/
  parentIsMinor : Bool := false
  credibleWitnesses : Nat := 2
  verified : Bool := true
  /-- (b)(1): name, county of residence and age of the parent. -/
  parentNameCountyAge : Bool := true
  /-- (b)(2): name, age and birth date of the child. -/
  childNameAgeBirthDate : Bool := true
  /-- (b)(3): "if any". -/
  childHasGuardians : Bool := false
  guardiansListed : Bool := false
  /-- (b)(4): `some true` says the affiant "is" obligated to pay support,
  `some false` that he or she "is not". -/
  supportStatement : Option Bool := some false
  /-- (b)(5): "a full description and statement of value" of the child's property. -/
  childPropertyDescribed : Bool := true
  /-- (b)(6). -/
  allegesBestInterest : Bool := true
  /-- (b)(7). -/
  otherParent : Option OtherParent := some .nameAndCounty
  /-- (b)(8). -/
  informedOfRightsAndDuties : Bool := true
  /-- (b)(9). -/
  statement : Option Statement := some .revocable
  /-- (b)(10): the revocation statement "in boldfaced type". -/
  boldfaceRevocationStatement : Bool := true
  /-- (b)(11): name and address of the person a revocation goes to. -/
  revocationRecipient : Bool := true
  /-- (b)(12). -/
  designee : Option Designee := some .prospectiveAdoptiveParent
  designeeAddress : Bool := true
  departmentConsentedInWriting : Bool := false
  /-- (c)(1). -/
  waiverOfProcess : Bool := false
  /-- (c)(2). -/
  consentToPlacement : Bool := false
  /-- (d). -/
  copyProvidedAtSigning : Bool := true
  /-- (h): terms for limited post-termination contact, and whether they are a
  condition of the relinquishment. -/
  contactTerms : Bool := false
  contactIsCondition : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1): "signed after the birth of the child, but not before 48 hours after
the birth of the child, by the parent". -/
def signedInTime (a : Affidavit) : Bool :=
  a.signedByThatParent && a.hoursAfterBirth.any (48 ≤ ·)

/-- (a)(2): "witnessed by two credible persons". -/
def witnessed (a : Affidavit) : Bool := decide (2 ≤ a.credibleWitnesses)

/-- (a): all three. -/
def executedProperly (a : Affidavit) : Bool := signedInTime a && witnessed a && a.verified

/-- The affidavit "designates the Department of Family and Protective Services
or a licensed child-placing agency". -/
def designatesDepartmentOrAgency (a : Affidavit) : Bool :=
  a.designee == some .department || a.designee == some .licensedAgency

/-- "fails to state that the relinquishment is irrevocable for a stated time"
((f), § 161.1035). **A choice:** a stated time over 60 days, which (e) does not
allow, counts as failing to state one (`CaseLaw.periodOverSixty`). -/
def failsToStateTime (a : Affidavit) : Bool :=
  match a.statement with
  | some (.irrevocableFor n) => decide (60 < n)
  | _ => true

/-- The relinquishment is revocable as signed: what "if the relinquishment is
revocable" in (b)(10) and (11) asks. -/
def revocableWhenSigned (a : Affidavit) : Bool :=
  !designatesDepartmentOrAgency a && failsToStateTime a

/-- (b)(12), with "the Department ..., if the department has consented in
writing to the designation" and "the address of the person or agency". -/
def designationComplete (a : Affidavit) : Bool :=
  a.designee.isSome && a.designeeAddress &&
    (a.designee != some .department || a.departmentConsentedInWriting)

/-- (b): everything the affidavit "must contain". -/
def contentsComplete (a : Affidavit) : Bool :=
  a.parentNameCountyAge && a.childNameAgeBirthDate &&
  (!a.childHasGuardians || a.guardiansListed) && a.supportStatement.isSome &&
  a.childPropertyDescribed && a.allegesBestInterest && a.otherParent.isSome &&
  a.informedOfRightsAndDuties && a.statement.isSome &&
  (!revocableWhenSigned a || (a.boldfaceRevocationStatement && a.revocationRecipient)) &&
  designationComplete a

/-- (d): "A copy of the affidavit shall be provided to the parent at the time
the parent signs". -/
def dCopyGiven (a : Affidavit) : Bool := a.copyProvidedAtSigning

/-- (h): "may not contain terms for limited post-termination contact ... as a
condition of the relinquishment". -/
def hPermitted (a : Affidavit) : Bool := !(a.contactTerms && a.contactIsCondition)

/-- Whether the paper meets (a), (b) and (h). (c) only permits, and (d) is a
duty at signing. **A choice:** every item of (b) is required, with no rule of
substantial compliance (`CaseLaw.omittedContents`). -/
def complies (a : Affidavit) : Bool := executedProperly a && contentsComplete a && hPermitted a

/-- § 161.1035(1): "revocable only if the revocation is made before the 11th day
after the date the affidavit is executed", and (2): "irrevocable on or after the
11th day after the date the affidavit is executed". **A choice:** the last day is
the 10th, carried past a weekend or holiday (Gov't Code § 311.014(b)), although
after such a carry a revocation is allowed on a day (2) calls irrevocable
(`CaseLaw.revocationLastDayOnWeekend`). -/
def lastRevocationDay (holiday : Holidays) (executed : Day) : Day :=
  extended holiday (executed.plus 10)

/-- (e) and (f): may the relinquishment still be revoked on `day`?
* (e), first sentence: never, if the department or an agency is designated.
  **A choice:** this governs over (f) (`CaseLaw.agencyWithoutStatedTime`).
* (e), second sentence: irrevocable through a stated period of 60 days or less.
  **A choice:** revocable after it ends (`CaseLaw.afterStatedPeriod`).
* (f): otherwise as § 161.1035 provides. -/
def revocableOn (holiday : Holidays) (a : Affidavit) (day : Day) : Bool :=
  if designatesDepartmentOrAgency a then false
  else match a.statement with
    | some (.irrevocableFor n) =>
      if n ≤ 60 then decide (a.executed.plus n < day)
      else decide (day ≤ lastRevocationDay holiday a.executed)
    | _ => decide (day ≤ lastRevocationDay holiday a.executed)

/-- The statement revoking a relinquishment, and what was done with it. -/
structure Revocation where
  signedByParent : Bool := true
  credibleWitnesses : Nat := 2
  verified : Bool := true
  /-- The day a copy reached the person the affidavit names, if it did. -/
  deliveredOn : Option Day := none
  knowsSuitFiled : Bool := false
  filedWithClerk : Bool := false
  deriving DecidableEq, Repr

/-- (g), first sentence: "the parent must sign a statement witnessed by two
credible persons and verified". -/
def gStatementGood (r : Revocation) : Bool :=
  r.signedByParent && decide (2 ≤ r.credibleWitnesses) && r.verified

/-- (g): the relinquishment is revoked. **A choice:** the revocation is "made"
when a good statement is delivered as (g) says, and filing with the clerk is a
further duty, not a condition (`CaseLaw.deliveryAndFiling`). -/
def revoked (holiday : Holidays) (a : Affidavit) (r : Revocation) : Bool :=
  gStatementGood r && r.deliveredOn.any (revocableOn holiday a ·)

/-- (g), last sentence: a parent who knows a suit on the affidavit has been
filed "shall file a copy of the revocation with the clerk". -/
def gClerkDutyMet (r : Revocation) : Bool := !r.knowsSuitFiled || r.filedWithClerk

/-- Signed 48 hours after birth on Wednesday 3 March 2027. -/
def signed : Affidavit := { hoursAfterBirth := some 48, executed := date 2027 3 3 }

#guard signedInTime signed && !signedInTime { signed with hoursAfterBirth := some 47 } &&
  !signedInTime { signed with hoursAfterBirth := none }
#guard !witnessed { signed with credibleWitnesses := 1 }
#guard executedProperly signed && !executedProperly { signed with verified := false }
#guard designatesDepartmentOrAgency { signed with designee := some .licensedAgency } &&
  !designatesDepartmentOrAgency signed
#guard failsToStateTime { signed with statement := some .irrevocable } &&
  !failsToStateTime { signed with statement := some (.irrevocableFor 60) } &&
  failsToStateTime { signed with statement := some (.irrevocableFor 61) }
#guard revocableWhenSigned signed
#guard !designationComplete { signed with designee := some .department }
#guard contentsComplete signed && !contentsComplete { signed with otherParent := none } &&
  !contentsComplete { signed with childHasGuardians := true } &&
  !contentsComplete { signed with boldfaceRevocationStatement := false }
#guard contentsComplete
  { signed with
    designee := some .licensedAgency, boldfaceRevocationStatement := false,
    revocationRecipient := false }
#guard dCopyGiven signed
#guard hPermitted { signed with contactTerms := true } &&
  !hPermitted { signed with contactTerms := true, contactIsCondition := true }
#guard complies signed
/- The 10th day, 13 March 2027, is a Saturday: the last day is Monday the 15th. -/
#guard lastRevocationDay noHolidays (date 2027 3 3) = date 2027 3 15
#guard revocableOn noHolidays signed (date 2027 3 15) &&
  !revocableOn noHolidays signed (date 2027 3 16)
#guard gStatementGood {} && !gStatementGood { credibleWitnesses := 1 }
#guard revoked noHolidays signed { deliveredOn := some (date 2027 3 8) }
#guard !revoked noHolidays signed {}
#guard gClerkDutyMet {} && !gClerkDutyMet { knowsSuitFiled := true }

/-! ## § 161.207: the managing conservator -/

/-- One of the child's two possible parents, as the order finds them. -/
structure ParentState where
  living : Bool := true
  /-- Rights ended by an earlier order: no longer a "parent" (§ 101.024(a)). -/
  terminatedEarlier : Bool := false
  terminatedNow : Bool := false
  deriving DecidableEq, Repr

def isLivingParent (p : ParentState) : Bool := p.living && !p.terminatedEarlier

/-- (a): "with respect to both parents or to the only living parent": there is a
living parent, and each living parent's rights are ended. -/
def aApplies (mother father : ParentState) : Bool :=
  ([mother, father].filter isLivingParent).length != 0 &&
    ([mother, father].filter isLivingParent).all (·.terminatedNow)

/-- Who might be appointed. Agencies carry a number to tell them apart. -/
inductive Appointee where
  | person (age : Nat) (everMarried disabilitiesRemoved suitable competent : Bool)
  | department
  | licensedAgency (id : Nat)
  | other
  deriving DecidableEq, Repr

/-- (a): "a suitable, competent adult, the Department ..., or a licensed
child-placing agency". "Adult" is one who is not a minor (§ 101.003(a)). -/
def eligible : Appointee → Bool
  | .person age married removed suitable competent =>
    (decide (18 ≤ age) || married || removed) && suitable && competent
  | .department => true
  | .licensedAgency _ => true
  | .other => false

/-- A designation in an affidavit of relinquishment. -/
structure Designation where
  who : Appointee
  revoked : Bool := false
  irrevocable : Bool := false
  deriving DecidableEq, Repr

/-- (a), second sentence: "An agency designated managing conservator in an
unrevoked or irrevocable affidavit of relinquishment shall be appointed".
**A choice:** "agency" is a licensed child-placing agency, not the department
(`CaseLaw.departmentAsAgency`). -/
def mustBeAppointed (d : Designation) : Bool :=
  match d.who with
  | .licensedAgency _ => !d.revoked || d.irrevocable
  | _ => false

/-- (a): whether the section lets the court name `who`. `none`: the section does
not apply, because a living parent keeps his or her rights. -/
def mayAppoint (mother father : ParentState) (designations : List Designation)
    (who : Appointee) : Option Bool :=
  if aApplies mother father then
    some (eligible who &&
      ((designations.filter mustBeAppointed).isEmpty ||
        (designations.filter mustBeAppointed).any (·.who == who)))
  else none

/-- (b): the order of appointment "may refer to the docket number of the suit and
need not refer to the parties nor be accompanied by any other papers". -/
inductive FormObjection where
  | namesOnlyDocketNumber | omitsParties | noOtherPapers
  deriving DecidableEq, Repr

def bObjectionSustained : FormObjection → Bool
  | .namesOnlyDocketNumber => false
  | .omitsParties => false
  | .noOtherPapers => false

/-- § 161.208: in a suit by the department in which a parent "has not been
personally served", it may be permanent managing conservator only if the court
determines both (1) a diligent effort to locate the missing parent and a
relative, and (2) that a located relative had a reasonable opportunity to ask
for the appointment, or that the parent or a relative could not be located. -/
def departmentPermanentAllowed (departmentSuit parentNotPersonallyServed diligentEffort
    relativeHadOpportunity couldNotLocate : Bool) : Bool :=
  !(departmentSuit && parentNotPersonallyServed) ||
    (diligentEffort && (relativeHadOpportunity || couldNotLocate))

#guard isLivingParent {} && !isLivingParent { terminatedEarlier := true }
#guard aApplies { terminatedNow := true } { terminatedNow := true }
#guard aApplies { terminatedNow := true } { living := false }
#guard !aApplies { terminatedNow := true } {}
#guard eligible (.person 18 false false true true) && !eligible (.person 17 false false true true)
#guard mustBeAppointed { who := .licensedAgency 1 } &&
  !mustBeAppointed { who := .licensedAgency 1, revoked := true }
#guard mayAppoint { terminatedNow := true } { living := false } []
  (.person 40 false false true true) = some true
#guard mayAppoint { terminatedNow := true } { living := false } [{ who := .licensedAgency 1 }]
  .department = some false
#guard mayAppoint { terminatedNow := true } {} [] .department = none
#guard !bObjectionSustained .omitsParties
#guard !departmentPermanentAllowed true true true false false &&
  departmentPermanentAllowed true true true false true

/-! ## § 161.211: direct or collateral attack -/

/-- What the section asks about the person whose rights were terminated. -/
structure Terminated where
  personallyServed : Bool := false
  executedRelinquishment : Bool := false
  executedWaiverOfInterest : Bool := false
  /-- "whose rights have been terminated under Section 161.002(b)": the
  subdivision they were terminated under, if any. -/
  under161002b : Option Ground := none
  servedByPublication : Bool := false
  /-- There was no valid service at all, as where service by publication was
  invalid in *In re E.R.* -/
  completeFailureOfService : Bool := false
  /-- "after receiving actual notice of the judgment, she manifested an intention
  to treat the judgment as valid" (Restatement (Second) of Judgments § 66, as
  *In re E.R.* quotes it), as a parent may who "unreasonably stands mute". -/
  treatedAsValidAfterNotice : Bool := false
  /-- "granting relief would impair another person's substantial interest of
  reliance on the judgment" (the same). -/
  reliefWouldImpairReliance : Bool := false
  deriving DecidableEq, Repr

/-- (a): the four kinds of person it names. -/
def aCovers (p : Terminated) : Bool :=
  p.personallyServed || p.executedRelinquishment || p.executedWaiverOfInterest ||
    p.under161002b.isSome

/-- (b): "a person who is served by citation by publication". -/
def bCovers (p : Terminated) : Bool := p.servedByPublication

/-- "after the sixth month after the date the order was signed": the last day is
the same day six months on (Gov't Code § 311.014(c)), carried past a weekend or
holiday (§ 311.014(b)). -/
def lastAttackDay (holiday : Holidays) (orderSigned : Day) : Day :=
  extended holiday (plusMonths orderSigned 6)

/-- Which subdivisions of § 161.002(b) can be ordered though the man was never
served. (1) needs it: "after being served with citation". (2) and (3) "does not
require personal service of citation or citation by publication" (§ 161.002(c-1);
orders from 2008). **A choice:** (4) is counted with them: it rests on an attempt
at personal service that "has been unsuccessful", and needs no publication
(§ 161.002(d)) (`CaseLaw.unservedRegistrant`). -/
def bGroundNeedsNoService : Ground → Bool
  | .notAnswering => false
  | .overOneUnregistered => true
  | .underOneUnregistered => true
  | .registeredNotServed => true

/-- The orders that do not rest on service: one on a signed affidavit, or under a
subdivision of § 161.002(b) that can do without it. A waiver of interest waives
notice and service (§ 161.106(a)). **A choice:** one who signed a relinquishment
is counted too, although it need not hold a waiver of process (§ 161.103(c)(1))
(`CaseLaw.unservedAffiant`). -/
def needsNoService (p : Terminated) : Bool :=
  p.executedRelinquishment || p.executedWaiverOfInterest ||
    p.under161002b.any bGroundNeedsNoService

/-- *In re E.R.*: "A complete failure of service deprives a litigant of due process
and a trial court of personal jurisdiction", where the order rested on service.
The words of § 161.211 make no such exception. -/
def voidForNoService (p : Terminated) : Bool := p.completeFailureOfService && !needsNoService p

/-- The limit *In re E.R.* put on that exception: both parts of Restatement § 66.
**A choice:** when both are found relief is denied, although *Thompson v. Landry*
(Tex. 2025) recounts it as relief that "may not be available". -/
def relianceForecloses (p : Terminated) : Bool :=
  p.treatedAsValidAfterNotice && p.reliefWouldImpairReliance

/-- The attack comes too late: after the sixth month, on an order that (a) or (b)
covers; but for a complete failure of service only where the reliance limit
applies (`CaseLaw.defectiveService_ruling`). -/
def timeBarred (holiday : Holidays) (p : Terminated) (orderSigned attacked : Day) : Bool :=
  (if voidForNoService p then relianceForecloses p else aCovers p || bCovers p) &&
    decide (lastAttackDay holiday orderSigned < attacked)

/-- "collateral or direct attack": the section treats them alike. -/
inductive AttackKind where
  | direct | collateral
  deriving DecidableEq, Repr

/-- What the attack complains of. -/
inductive Issue where
  | fraudInExecution | duressInExecution | coercionInExecution
  | affidavitNotInForm | bestInterestEvidence | jurisdiction | other
  deriving DecidableEq, Repr

/-- (c): an attack on an order "based on an unrevoked affidavit of
relinquishment ... or affidavit of waiver of interest" is "limited to issues
relating to fraud, duress, or coercion in the execution of the affidavit". -/
def cAllows (basedOnUnrevokedAffidavit : Bool) (issue : Issue) : Bool :=
  !basedOnUnrevokedAffidavit ||
    match issue with
    | .fraudInExecution => true
    | .duressInExecution => true
    | .coercionInExecution => true
    | _ => false

/-- The attack gets past this section. It says nothing of whether it succeeds,
or of other bars. -/
def attackOpen (holiday : Holidays) (p : Terminated) (_kind : AttackKind)
    (basedOnUnrevokedAffidavit : Bool) (issue : Issue) (orderSigned attacked : Day) : Bool :=
  !timeBarred holiday p orderSigned attacked && cAllows basedOnUnrevokedAffidavit issue

#guard aCovers { under161002b := some .notAnswering } && !aCovers { servedByPublication := true }
#guard bCovers { servedByPublication := true }
/- Signed 15 January 2027: 15 July 2027, a Thursday, is the last day. -/
#guard lastAttackDay noHolidays (date 2027 1 15) = date 2027 7 15
#guard !timeBarred noHolidays { personallyServed := true } (date 2027 1 15) (date 2027 7 15) &&
  timeBarred noHolidays { personallyServed := true } (date 2027 1 15) (date 2027 7 16)
#guard !timeBarred noHolidays {} (date 2027 1 15) (date 2030 1 1)
#guard !timeBarred noHolidays { servedByPublication := true, completeFailureOfService := true }
  (date 2027 1 15) (date 2030 1 1)
/- Under (b)(2), (3) or (4) no service was owed; under (b)(1) it was. -/
#guard !needsNoService { under161002b := some .notAnswering } &&
  needsNoService { under161002b := some .overOneUnregistered } &&
  needsNoService { under161002b := some .underOneUnregistered } &&
  needsNoService { under161002b := some .registeredNotServed }
#guard timeBarred noHolidays
  { under161002b := some .underOneUnregistered, completeFailureOfService := true }
  (date 2027 1 15) (date 2030 1 1)
#guard timeBarred noHolidays { executedRelinquishment := true, completeFailureOfService := true }
  (date 2027 1 15) (date 2030 1 1)
#guard !timeBarred noHolidays
  { under161002b := some .notAnswering, completeFailureOfService := true }
  (date 2027 1 15) (date 2030 1 1)
/- The reliance limit takes both findings, and only after the six months. -/
#guard timeBarred noHolidays
  { servedByPublication := true, completeFailureOfService := true,
    treatedAsValidAfterNotice := true, reliefWouldImpairReliance := true }
  (date 2027 1 15) (date 2030 1 1)
#guard !timeBarred noHolidays
  { servedByPublication := true, completeFailureOfService := true,
    treatedAsValidAfterNotice := true }
  (date 2027 1 15) (date 2030 1 1)
#guard !timeBarred noHolidays
  { servedByPublication := true, completeFailureOfService := true,
    treatedAsValidAfterNotice := true, reliefWouldImpairReliance := true }
  (date 2027 1 15) (date 2027 7 15)
#guard cAllows true .duressInExecution && !cAllows true .jurisdiction && cAllows false .jurisdiction
#guard attackOpen noHolidays { executedRelinquishment := true } .collateral true .fraudInExecution
  (date 2027 1 15) (date 2027 3 1)

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.FA, "161.002"), (.FA, "161.003"), (.FA, "161.103"), (.FA, "161.207"), (.FA, "161.211"),
   (.FA, "161.001"), (.FA, "161.1035"), (.FA, "161.104"), (.FA, "161.106"), (.FA, "161.109"),
   (.FA, "161.206"), (.FA, "161.208"), (.FA, "101.0015"), (.FA, "101.003"), (.FA, "101.024"),
   (.FA, "160.402"), (.FA, "160.404"), (.FA, "160.421"), (.GV, "311.014")]

#guard citesExist cites

/-- **A father who was served and answers in time with a claim of paternity is
outside (b)(1)**, whatever the form of the admission. -/
theorem timely_admission_defeats_b1 (f : Father) (form : AdmissionForm)
    (h : f.response = .admission form) (t : f.responseTimely = true) : b1 f = false := by
  simp [b1, claimedInTime, Response.claimsPaternity, h, t]

/-- **(b)(2) and (b)(3) never both apply**: no child is over and under one year. -/
theorem b2_b3_exclusive (holiday : Holidays) (birth filed : Day) (f : Father) :
    ¬ (b2 holiday birth filed f = true ∧ b3 holiday birth filed f = true) := by
  intro ⟨h2, h3⟩
  simp only [b2, b3, overOneYear, underOneYear, Bool.and_eq_true, decide_eq_true_eq] at h2 h3
  have x := h2.1.1.1
  have y := h3.1
  rw [Day.lt_def] at x y
  omega

/-- **On the first birthday neither applies**: the text leaves that day out. -/
theorem birthday_is_neither (holiday : Holidays) (birth : Day) (f : Father) :
    b2 holiday birth (plusYears birth 1) f = false ∧
      b3 holiday birth (plusYears birth 1) f = false := by
  simp [b2, b3, overOneYear, underOneYear, Day.lt_def]

/-- **Over one year, a man the petitioner can find is outside (b)(2)**: he is
reached through (b)(1), (b)(4) or the ordinary standards. -/
theorem found_father_not_b2 (holiday : Holidays) (birth filed : Day) (f : Father)
    (h : f.locationKnown = true) : b2 holiday birth filed f = false := by
  simp [b2, b2A, b2B, h]

/-- **The words of (b)(3) reach a man who is owed notice**: served, and with a
timely counterclaim on file, he is still a man who "has not registered" a child
under one, though § 160.402(b)(2) entitles him to notice. On the reading assumed
the ground does not end his rights. -/
theorem b3_words_reach_man_owed_notice :
    let f : Father := { served := true, response := .counterclaim, responseTimely := true }
    b3 noHolidays (date 2027 1 6) (date 2027 3 1) f = true ∧
      entitledDespiteNonregistration false true = true ∧
      terminableWithoutNotice false (entitledDespiteNonregistration false true) false = false ∧
      mayTerminateAlleged noHolidays (date 2027 1 6) (date 2027 3 1) f .noManRegistered {} false
        = false := by
  decide

/-- **A timely claim of paternity leaves only the ordinary standards.** -/
theorem claim_leaves_ordinary_standards (holiday : Holidays) (birth filed : Day) (f : Father)
    (cert : SearchCertificate) (r : DiligenceRecord) (o : Bool) (h : claimedInTime f = true) :
    mayTerminateAlleged holiday birth filed f cert r o = o := by
  simp [mayTerminateAlleged, h]

/-- **So does not being an alleged father**, as a presumed father is not. -/
theorem not_alleged_only_ordinary (holiday : Holidays) (birth filed : Day) (f : Father)
    (cert : SearchCertificate) (r : DiligenceRecord) (o : Bool) (h : isAllegedFather f.man = false) :
    mayTerminateAlleged holiday birth filed f cert r o = o := by
  simp [mayTerminateAlleged, h]

/-- **(b)(3) and (b)(4) part on registration**: no man meets both. -/
theorem b3_b4_exclusive (holiday : Holidays) (birth filed : Day) (f : Father) :
    ¬ (b3 holiday birth filed f = true ∧ b4 holiday birth f = true) := by
  simp only [b3, b4, Bool.and_eq_true, Bool.not_eq_true']
  intro ⟨h3, h4⟩
  rw [h3.2] at h4
  exact absurd h4.1.1 (by decide)

/-- **The registry search can be requested while a man may still register**: born
6 January 2027, the 31st day is a Saturday, so he has until Monday the 8th of
February, and the search may be asked on Sunday the 7th. -/
theorem search_before_registration_closes :
    firstSearchRequestDay (date 2027 1 6) < lastRegistrationDay noHolidays (date 2027 1 6) := by
  decide

/-- **No order under (b)(2) or (3) without a clean certificate.** -/
theorem certificate_required (r : DiligenceRecord) (c : SearchCertificate) (h : c ≠ .noManRegistered) :
    mayRender c r .overOneUnregistered = false ∧ mayRender c r .underOneUnregistered = false := by
  cases c <;> simp_all [mayRender, eSatisfied]

/-- **A 180th-day hearing can be too early for the six months**: with the
department appointed the day it filed on 1 January 2027, 30 June satisfies (c)
but not (a)(3). -/
theorem hearing_day_180_too_early :
    cHearingAllowed proved.filed (date 2027 6 30) = true ∧
      a3 { proved with hearing := date 2027 6 30 } = false := by
  decide

/-- **Only the department can use § 161.003.** -/
theorem private_suit_cannot (s : InabilitySuit) (h : s.filedByDepartment = false) :
    mayTerminateForInability s = false := by
  simp [mayTerminateForInability, h]

/-- **A minor parent signs on the same terms as an adult**, and (c)'s waiver and
consent are optional. -/
theorem minority_and_options_do_not_matter (a : Affidavit) (m w c : Bool) :
    complies { a with parentIsMinor := m, waiverOfProcess := w, consentToPlacement := c } =
      complies a := rfl

/-- **An affidavit naming the department or an agency is never revocable.** -/
theorem agency_irrevocable (holiday : Holidays) (a : Affidavit) (day : Day)
    (h : designatesDepartmentOrAgency a = true) : revocableOn holiday a day = false := by
  simp [revocableOn, h]

/-- **(e) and (f) give two answers** for an affidavit that names the department
and states no period: (e) makes it irrevocable, while it is also one that (f)
says "is revocable as provided by Section 161.1035". -/
theorem e_and_f_both_reach :
    let a : Affidavit := { signed with designee := some .department, statement := some .irrevocable }
    designatesDepartmentOrAgency a = true ∧ failsToStateTime a = true := by
  decide

/-- **The bare word "irrevocable" does not make it so**: to an adoptive parent, it
can be revoked through the last day of the § 161.1035 window. -/
theorem bare_irrevocable_still_revocable :
    revocableOn noHolidays { signed with statement := some .irrevocable } (date 2027 3 8) = true := by
  decide

/-- **A stated period can leave the parent longer to revoke than none at all**:
irrevocable for 5 days is, on this reading, still revocable months later. -/
theorem short_period_opens_later :
    let a := { signed with statement := some (Statement.irrevocableFor 5) }
    revocableOn noHolidays a (date 2027 3 8) = false ∧
      revocableOn noHolidays a (date 2027 9 1) = true ∧
      revocableOn noHolidays signed (date 2027 9 1) = false := by
  decide

/-- **The roll-over and § 161.1035(2) give two answers**: executed 3 March 2027,
the 11th day after is Sunday the 14th, and (2) says the affidavit is "irrevocable
on or after" it; with the last day carried under § 311.014(b) it is still
revocable on Monday the 15th. -/
theorem rollover_against_irrevocable :
    signed.executed.plus 11 = date 2027 3 14 ∧ date 2027 3 14 ≤ date 2027 3 15 ∧
      revocableOn noHolidays signed (date 2027 3 15) = true := by
  decide

/-- **An unsigned, unwitnessed or unverified statement revokes nothing.** -/
theorem bad_statement_no_revocation (holiday : Holidays) (a : Affidavit) (r : Revocation)
    (h : gStatementGood r = false) : revoked holiday a r = false := by
  simp [revoked, h]

/-- **Two agencies in two unrevoked affidavits must each be appointed**, and the
section does not say which yields. -/
theorem two_agencies_both_mandatory :
    ([⟨.licensedAgency 1, false, false⟩, ⟨.licensedAgency 2, false, false⟩] :
      List Designation).all mustBeAppointed = true := by
  decide

/-- **No form objection under (b) succeeds.** -/
theorem form_objections_fail (o : FormObjection) : bObjectionSustained o = false := by
  cases o <;> rfl

/-- **Nothing is barred by time through the last day.** -/
theorem timely_not_barred (holiday : Holidays) (p : Terminated) (signedOn attacked : Day)
    (h : attacked ≤ lastAttackDay holiday signedOn) :
    timeBarred holiday p signedOn attacked = false := by
  have : ¬ lastAttackDay holiday signedOn < attacked := by
    rw [Day.lt_def]; rw [Day.le_def] at h; omega
  simp [timeBarred, this]

/-- **A complete failure of service is never cured by time alone**: without the
reliance findings the attack is open on any day. -/
theorem no_service_open_without_reliance (holiday : Holidays) (p : Terminated)
    (signedOn attacked : Day) (h : voidForNoService p = true) (r : relianceForecloses p = false) :
    timeBarred holiday p signedOn attacked = false := by
  simp [timeBarred, h, r]

/-- **Fraud does not extend the six months**: (c) narrows the grounds and gives
no more time. -/
theorem fraud_does_not_extend :
    attackOpen noHolidays { executedRelinquishment := true } .direct true .fraudInExecution
      (date 2027 1 15) (date 2027 7 16) = false := by
  decide

/-- **Direct and collateral attacks are treated alike.** -/
theorem kinds_alike (holiday : Holidays) (p : Terminated) (b : Bool) (i : Issue) (s t : Day) :
    attackOpen holiday p .direct b i s t = attackOpen holiday p .collateral b i s t := rfl

namespace CaseLaw

/-- `overOneYear`, `underOneYear`. -/
def exactlyOneYear : OpenQuestion where
  sections := [(.FA, "161.002")]
  question := "§ 161.002(b)(2) reaches a child 'over one year of age' when the petition is filed \
    and (b)(3) a child 'under one year of age'. Which, if either, reaches a petition filed on \
    the first birthday?"
  assumed := "Neither."

theorem exactlyOneYear_settled : Settled exactlyOneYear := sorry

/-- `registered`. -/
def lateRegistration : OpenQuestion where
  sections := [(.FA, "161.002"), (.FA, "160.402"), (.FA, "160.404")]
  question := "Has a man 'registered with the paternity registry under Chapter 160' for \
    § 161.002(b) if he registered after the time § 160.402(a) allows?"
  assumed := "No: only a timely registration counts."

theorem lateRegistration_settled : Settled lateRegistration := sorry

/-- `c1MustIdentifyOrLocate`, its reach. -/
def secondClauseOfC1 : OpenQuestion where
  sections := [(.FA, "161.002")]
  question := "§ 161.002(c-1) ends 'and there is no requirement to identify or locate an alleged \
    father who has not registered'. Does that clause carry the limits of the first, an order \
    under (b)(2) or (3) rendered on or after January 1, 2008?"
  assumed := "Yes."

theorem secondClauseOfC1_settled : Settled secondClauseOfC1 := sorry

/-- `c1MustIdentifyOrLocate`, against (b)(2). -/
def diligenceDespiteC1 : OpenQuestion where
  sections := [(.FA, "161.002")]
  question := "§ 161.002(c-1) says there is no requirement to identify or locate an \
    unregistered alleged father. Must the petitioner under (b)(2) still show due diligence?"
  assumed := "Yes: (b)(2) states it as a condition."

theorem diligenceDespiteC1_settled : Settled diligenceDespiteC1 := sorry

/-- `mayTerminateAlleged`. -/
def bestInterestUnderB : OpenQuestion where
  sections := [(.FA, "161.002"), (.FA, "161.001")]
  question := "Does termination of an alleged father's rights under a subdivision of \
    § 161.002(b) also require a finding that it is in the child's best interest?"
  assumed := "No: (b) states its own conditions."

theorem bestInterestUnderB_settled : Settled bestInterestUnderB := sorry

/-- `mayTerminateAlleged`, a claim of paternity. -/
def claimUnderOtherGrounds : OpenQuestion where
  sections := [(.FA, "161.002"), (.FA, "160.402"), (.FA, "160.404")]
  question := "§ 161.002(b)(1) alone speaks of an admission or counterclaim for paternity. May \
    the rights of an unregistered alleged father who timely files one still be terminated under \
    (b)(2) or (3), or of a registrant under (b)(4), without a § 161.001 ground?"
  assumed := "No: a timely claim leaves only the ordinary standards."

theorem claimUnderOtherGrounds_settled : Settled claimUnderOtherGrounds := sorry

/-- `b1`. -/
def admissionForm : OpenQuestion where
  sections := [(.FA, "161.002")]
  question := "Must an admission of paternity under § 161.002(b)(1) take a particular form, \
    such as the acknowledgment of paternity of Chapter 160?"
  assumed := "No."

def admissionForm_ruling : Ruling admissionForm where
  citation := "In re O.R.M., No. 08-18-00058-CV (Tex. App.—El Paso Sept. 26, 2018)"
  opinion := 4317079
  court := .appeals
  words := "Section 161.002(b)(1) requires only an “admission of paternity” and does not \
    require that an alleged biological father file a formal acknowledgment of paternity in \
    accordance with Section 160.302."
  holding := "No formal acknowledgment is needed. The admission must still be unequivocal: a \
    service-plan note speaking of 'my kids' was not one."
  changed := false
  currency := "§ 161.002 was last amended in 2015, before the opinion."

/-- `met`. -/
def standardForOtherFindings : OpenQuestion where
  sections := [(.FA, "161.003"), (.FA, "161.206")]
  question := "§ 161.003(a)(2) names clear and convincing evidence and the other subdivisions \
    name no standard. Must they too be found by clear and convincing evidence?"
  assumed := "Yes."

theorem standardForOtherFindings_settled : Settled standardForOtherFindings := sorry

/-- `witnessed`. -/
def disinterestedWitness : OpenQuestion where
  sections := [(.FA, "161.103")]
  question := "Must the witnesses of § 161.103(a)(2) be disinterested, so that a relative of \
    the affiant cannot be one?"
  assumed := "No: they need only be credible."

def disinterestedWitness_ruling : Ruling disinterestedWitness where
  citation := "In re Baby Boy R., 191 S.W.3d 916 (Tex. App.—Dallas 2006, pet. denied)"
  opinion := 1439878
  court := .appeals
  words := "the family code requires only that the witnesses be \"credible.”"
  holding := "A witness need only be credible; that she was the affiant's mother did not, \
    without more, disqualify her (footnote 1, an alternative ground; standing was not decided)."
  changed := false
  currency := "§ 161.103 was amended in 2007 and 2015; (a)(2) still reads 'witnessed by two \
    credible persons', the word the opinion turns on."

/-- `complies`. -/
def omittedContents : OpenQuestion where
  sections := [(.FA, "161.103")]
  question := "Does leaving out an item § 161.103(b) says the affidavit 'must contain' defeat \
    the affidavit, or is substantial compliance enough?"
  assumed := "It defeats it."

theorem omittedContents_settled : Settled omittedContents := sorry

/-- `lastRevocationDay`. -/
def revocationLastDayOnWeekend : OpenQuestion where
  sections := [(.FA, "161.1035"), (.FA, "161.103"), (.GV, "311.014")]
  question := "A revocation must be made 'before the 11th day' after execution \
    (§ 161.1035(1)), and the affidavit is 'irrevocable on or after the 11th day' (2). If the \
    10th day is a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) carry it to \
    the next business day?"
  assumed := "Yes."

theorem revocationLastDayOnWeekend_settled : Settled revocationLastDayOnWeekend := sorry

/-- `revocableOn`, a stated period. -/
def afterStatedPeriod : OpenQuestion where
  sections := [(.FA, "161.103"), (.FA, "161.1035")]
  question := "An affidavit is irrevocable for a stated period of 60 days or less. When the \
    period ends, is it revocable, and for how long?"
  assumed := "Revocable, with no time limit stated."

theorem afterStatedPeriod_settled : Settled afterStatedPeriod := sorry

/-- `failsToStateTime`. -/
def periodOverSixty : OpenQuestion where
  sections := [(.FA, "161.103"), (.FA, "161.1035")]
  question := "What is the effect of a stated period of irrevocability longer than 60 days?"
  assumed := "The period has no effect and the 11-day rule of § 161.1035 applies."

theorem periodOverSixty_settled : Settled periodOverSixty := sorry

/-- `revocableOn`, (e) against (f). -/
def agencyWithoutStatedTime : OpenQuestion where
  sections := [(.FA, "161.103"), (.FA, "161.1035")]
  question := "An affidavit names the department or an agency and states no period of \
    irrevocability. Is it irrevocable under § 161.103(e), or revocable for the § 161.1035 \
    window under (f)?"
  assumed := "Irrevocable."

theorem agencyWithoutStatedTime_settled : Settled agencyWithoutStatedTime := sorry

/-- `revoked`. -/
def deliveryAndFiling : OpenQuestion where
  sections := [(.FA, "161.103")]
  question := "Is a revocation effective when signed, only when a copy is delivered, or only \
    when also filed with the clerk by a parent who knows of the suit?"
  assumed := "On delivery; filing is not a condition."

theorem deliveryAndFiling_settled : Settled deliveryAndFiling := sorry

/-- `mustBeAppointed`. -/
def departmentAsAgency : OpenQuestion where
  sections := [(.FA, "161.207"), (.FA, "161.103")]
  question := "§ 161.207(a) requires appointment of 'an agency' designated in an unrevoked or \
    irrevocable affidavit. Is the Department of Family and Protective Services such an agency?"
  assumed := "No: only a licensed child-placing agency."

theorem departmentAsAgency_settled : Settled departmentAsAgency := sorry

/-- `timeBarred`. -/
def defectiveService : OpenQuestion where
  sections := [(.FA, "161.211")]
  question := "Does § 161.211 bar a late attack by a parent who was never validly served, such \
    as one served by publication without diligence?"
  assumed := "No, when there was a complete failure of service, unless after actual notice the \
    parent treated the order as valid and relief would impair another's substantial reliance \
    on it (`timeBarred`)."

def defectiveService_ruling : Ruling defectiveService where
  citation := "Thompson v. Landry, No. 23-0875 (Tex. May 9, 2025), stating the holding of In re \
    E.R., 385 S.W.3d 552 (Tex. 2012)"
  opinion := 11070319
  court := .highest
  words := "We held that service by publication was invalid in that case, and thus the \
    statutory six-month deadline to challenge the termination of parental rights did not bar \
    the parent’s collateral attack.… [A] party may not challenge an invalid default judgment \
    if, (1) after receiving actual notice of the judgment, she manifested an intention to treat \
    the judgment as valid; and (2) granting relief would impair another person’s substantial \
    interest of reliance on the judgment."
  holding := "The six months do not bar a parent who was not validly served; but such a parent may \
    not attack if, after actual notice, the parent manifested an intention to treat the order as \
    valid and relief would impair another's substantial reliance on it."
  changed := true
  currency := "§ 161.211 was last amended in 1999, before In re E.R. The Supreme Court restated \
    the holding in In the Interest of J.D.H. (2026). The text of In re E.R. itself was not on \
    disk and was not read."

/-- `bGroundNeedsNoService`, (b)(4). -/
def unservedRegistrant : OpenQuestion where
  sections := [(.FA, "161.002"), (.FA, "161.211")]
  question := "Termination under § 161.002(b)(4) follows an unsuccessful attempt at personal \
    service and needs no publication. Does the six-month bar of § 161.211(a) hold against such \
    a man, who was never served?"
  assumed := "Yes: (a) names § 161.002(b), and (b)(4) presupposes that service failed."

theorem unservedRegistrant_settled : Settled unservedRegistrant := sorry

/-- `needsNoService`, a relinquishment. -/
def unservedAffiant : OpenQuestion where
  sections := [(.FA, "161.211"), (.FA, "161.103")]
  question := "An affidavit of relinquishment may, but need not, waive process (§ 161.103(c)(1)). \
    Does the six-month bar of § 161.211(a) hold against a parent who signed one without that \
    waiver and was never served?"
  assumed := "Yes: (a) names one who has executed an affidavit of relinquishment."

theorem unservedAffiant_settled : Settled unservedAffiant := sorry

/-- `cAllows`. -/
def defectiveAffidavitAttack : OpenQuestion where
  sections := [(.FA, "161.211"), (.FA, "161.103")]
  question := "May an order based on an affidavit be attacked on the ground that the affidavit \
    did not meet § 161.103, outside fraud, duress or coercion?"
  assumed := "No: § 161.211(c) names the only issues."

def defectiveAffidavitAttack_ruling : Ruling defectiveAffidavitAttack where
  citation := "Moore v. Brown, 408 S.W.3d 423 (Tex. App.--Austin 2013)"
  opinion := 2957550
  court := .appeals
  words := "subsection (c)’s limitation of “direct or collateral attack[s] on an order terminating \
    parental rights based on an unrevoked affidavit of relinquishment of parental rights” to \
    “issues relating to fraud, duress, or coercion in the execution of the affidavit” \
    proscribes challenges based solely on a complaint that the affidavit violated one of \
    section 161.103’s requirements"
  holding := "An order based on an unrevoked affidavit cannot be attacked solely because the affidavit \
    did not meet § 161.103 (there, the 48-hour wait). In re D.S., No. 18-0908 (Tex. 2020), \
    approved Moore's reading that § 161.211(c) reaches complaints from procedural errors to \
    jurisdictional defects. In re K.S.L., 538 S.W.3d 107 (Tex. 2017), likewise reads it to bar \
    other grounds, on a best-interest sufficiency complaint."
  changed := false
  currency := "§ 161.211(c) has not changed since its 1999 amendment. § 161.103 was amended in 2007 and \
    2015, which does not affect the limit on grounds of attack in § 161.211(c)."

end CaseLaw

end TxLaw.Rules.FA.TerminationAffidavitsAndAttacks
