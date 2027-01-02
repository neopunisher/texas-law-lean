import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code §§ 64.001, 65.011, 65.023, 75.002 and 101.060:
receivers, injunctions, recreational use of land, and traffic devices

From the official text, current through 2025.

**Modelled.**
* § 64.001(a)–(d): when a court may appoint a receiver, with the bar of § 64.002
  on appointment at the entity's or individual's own petition.
* § 65.011(1)–(5): the grounds for a writ of injunction.
* § 65.023(a)–(b): where the writ is tried.
* § 75.002(a)–(i): what an owner, lessee or occupant of land owes a trespasser
  or a person let in for recreation, with "agricultural land" and "recreation"
  (§ 75.001), the conditions on which chapter 75 applies at all
  (§ 75.003(c), (h), using the insurance amounts of § 75.004(a)–(b)) and the
  liability it leaves for deliberate, wilful or malicious injury (§ 75.003(a)).
  The trespasser rule of § 75.007(b) is given only to compare it.
* § 101.060(a)–(c): which claims about traffic and road signs, signals and
  warning devices the Tort Claims Act does not reach.

**Transition clauses.**
* § 64.001(a): the single-source continuum contractor ground took effect
  May 19, 2025 (S.B. 2034). The attorney general's ground (S.B. 17) took effect
  September 1, 2025 and, by § 6 of that Act, reaches only a purchase or
  acquisition of an interest in real property on or after that day. Both are
  numbered (a)(6).
* § 65.023(a): H.B. 40 (2025) added the business court division. By § 72 of that
  Act its changes "apply only to civil actions commenced on or after
  September 1, 2024". It also changed "either party" to "an enjoined party",
  read here as the same thing.

**Not modelled.** The rest of chapter 64 (the receiver's qualifications, powers,
venue of a corporate receivership, mineral receiverships) and the rules of
equity (§ 64.004). The limits on particular injunctions (§§ 65.012–65.016),
the bond, affidavit and damages provisions, and the equitable elements apart
from irreparable injury. Chapter 75's livestock, electric utility and other
special sections (§§ 75.0021–75.0025, 75.006), its damages caps (§ 75.004, used
here only for the insurance amounts), attractive nuisance (§ 75.003(b)) and the
child exception to the trespasser rule (§ 75.007(c)). Whether the Tort Claims
Act otherwise waives immunity (§§ 101.021–.022, see
`TxLaw.Rules.CP.CommonClaims`) and the discretionary powers exclusion
(§ 101.056). Earlier versions of §§ 75.002 and 65.011. What is probable, in
danger, irreparable, grossly negligent or a reasonable time is a finding.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.InjunctionsReceiversAndLandowners

/-- A Texas county, by name. -/
abbrev County := String

/-! ## 1. § 64.001: appointment of a receiver -/

/-- (a)(5): "a corporation that is insolvent, is in imminent danger of
insolvency, has been dissolved, or has forfeited its corporate rights". -/
inductive CorpCondition where
  | insolvent | imminentDangerOfInsolvency | dissolved | forfeitedCorporateRights
  deriving DecidableEq, Repr

/-- (b), (c)(1): "in danger of being lost, removed, or materially injured". -/
inductive Danger where
  | lost | removed | materiallyInjured
  deriving DecidableEq, Repr

/-- (b): "on the application of the plaintiff in the action or another party". -/
inductive Applicant where
  | plaintiff | otherParty | notAParty
  deriving DecidableEq, Repr

/-- Whose receivership it would be, for § 64.002. -/
inductive Subject where
  | corporation | partnership | individual | other
  deriving DecidableEq, Repr

structure Petition where
  subject : Subject := .other
  /-- The petition is that of "the same corporation, partnership, or
  individual". A stockholder's petition (§ 64.002(b)) is not. -/
  bySubject : Bool := false
  /-- A partnership receivership "in an action arising between partners". -/
  betweenPartners : Bool := false
  /-- A receiver "over all or part of the marital estate in a suit filed under
  Title 1 or 5, Family Code". -/
  maritalEstateTitle1or5 : Bool := false
  deriving DecidableEq, Repr

/-- § 64.002(a)–(c): "A court may not appoint a receiver for a corporation,
partnership, or individual on the petition of the same corporation,
partnership, or individual", save what (c) does not prohibit. -/
def s64_002_bars (p : Petition) : Bool :=
  p.bySubject && p.subject != .other &&
    !(p.subject == .partnership && p.betweenPartners) && !p.maritalEstateTitle1or5

structure ReceiverApplication where
  /-- The day of the appointment. -/
  asOf : Day
  /-- "A court of competent jurisdiction". -/
  competentCourt : Bool := true
  /-- (a)(1): "an action by a vendor to vacate a fraudulent purchase of property". -/
  vendorToVacateFraud : Bool := false
  /-- (a)(2): "an action by a creditor to subject any property or fund to the
  creditor's claim". -/
  creditorToSubjectProperty : Bool := false
  /-- (a)(3): "an action between partners or others jointly owning or interested
  in any property or fund". -/
  jointOwnersOrInterested : Bool := false
  /-- (a)(4): "an action by a mortgagee for the foreclosure of the mortgage and
  sale of the mortgaged property". -/
  mortgageeForeclosure : Bool := false
  /-- (a)(5): the receiver is for a corporation in one of these conditions. -/
  corporation : Option CorpCondition := none
  /-- (a)(6), S.B. 2034: "for a single-source continuum contractor as provided by
  Subchapter B-2, Chapter 264, Family Code". -/
  singleSourceContractor : Bool := false
  /-- (a)(6), S.B. 17: "an action by the attorney general under Subchapter H,
  Chapter 5, Property Code": the day the interest in real property was purchased
  or acquired. -/
  attorneyGeneralOverAcquisition : Option Day := none
  /-- (a)(7): "any other case in which a receiver may be appointed under the
  rules of equity". -/
  equityWouldAppoint : Bool := false
  applicant : Applicant := .plaintiff
  /-- "a probable interest in or right to the property or fund". (b) -/
  probableInterest : Bool := false
  /-- The danger to the property or fund (the mortgaged property under (a)(4)). -/
  danger : Option Danger := none
  /-- (c)(2): "the condition of the mortgage has not been performed". -/
  conditionNotPerformed : Bool := false
  /-- (c)(2): "the property is probably insufficient to discharge the mortgage debt". -/
  probablyInsufficient : Bool := false
  petition : Petition := {}
  deriving Repr

/-- (b), for (a)(1)–(3): an application by the plaintiff or another party, who
"must have a probable interest in or right to the property or fund, and the
property or fund must be in danger". -/
def s64_001b (a : ReceiverApplication) : Bool :=
  a.applicant != .notAParty && a.probableInterest && a.danger.isSome

/-- (c), for (a)(4): "only if" the property is in danger, "or" the condition is
not performed "and" the property is probably insufficient. -/
def s64_001c (a : ReceiverApplication) : Bool :=
  a.danger.isSome || (a.conditionNotPerformed && a.probablyInsufficient)

def s64_001a1 (a : ReceiverApplication) : Bool := a.vendorToVacateFraud && s64_001b a
def s64_001a2 (a : ReceiverApplication) : Bool := a.creditorToSubjectProperty && s64_001b a
def s64_001a3 (a : ReceiverApplication) : Bool := a.jointOwnersOrInterested && s64_001b a
def s64_001a4 (a : ReceiverApplication) : Bool := a.mortgageeForeclosure && s64_001c a
def s64_001a5 (a : ReceiverApplication) : Bool := a.corporation.isSome

/-- The first (a)(6), effective May 19, 2025. -/
def s64_001a6_contractor (a : ReceiverApplication) : Bool :=
  a.singleSourceContractor && date 2025 5 19 ≤ a.asOf

/-- The other (a)(6), effective September 1, 2025. S.B. 17 § 6: "The changes in
law made by this Act apply only to the purchase or acquisition of an interest in
real property on or after the effective date of this Act." -/
def s64_001a6_attorneyGeneral (a : ReceiverApplication) : Bool :=
  date 2025 9 1 ≤ a.asOf && a.attorneyGeneralOverAcquisition.any fun d => decide (date 2025 9 1 ≤ d)

/-- An action of a kind (1)–(4) names, whether or not what (b) or (c) asks is
there. -/
def listedWithCondition (a : ReceiverApplication) : Bool :=
  a.vendorToVacateFraud || a.creditorToSubjectProperty || a.jointOwnersOrInterested ||
    a.mortgageeForeclosure

/-- (a)(7): "in any other case in which a receiver may be appointed under the
rules of equity".

A choice: an "other" case is not one of the actions of (1)–(4), so equity does
not appoint where such an action fails (b) or (c)
(`CaseLaw.equityInListedCase`). (5) and (6) set no further condition, so nothing
turns on it for them. -/
def s64_001a7 (a : ReceiverApplication) : Bool := a.equityWouldAppoint && !listedWithCondition a

/-- (a): does one of (1)–(7) reach the case? -/
def s64_001a (a : ReceiverApplication) : Bool :=
  s64_001a1 a || s64_001a2 a || s64_001a3 a || s64_001a4 a || s64_001a5 a ||
    s64_001a6_contractor a || s64_001a6_attorneyGeneral a || s64_001a7 a

/-- (a) with § 64.002: "may appoint". The court is not required to. -/
def mayAppointReceiver (a : ReceiverApplication) : Bool :=
  a.competentCourt && s64_001a a && !s64_002_bars a.petition

/-! ### (d): a receiver for a missing person -/

/-- (d): "A court having family law jurisdiction or a probate court". -/
inductive MissingCourt where
  | familyLawJurisdiction | probate | other
  deriving DecidableEq, Repr

inductive Initiative where
  | courtsOwnMotion | interestedParty | other
  deriving DecidableEq, Repr

structure MissingPersonApplication where
  court : MissingCourt
  courtCounty : County
  /-- A "missing person, as defined by Article 63.001, Code of Criminal
  Procedure". -/
  isMissingPerson : Bool := true
  residentOfState : Bool := true
  residenceCounty : County := ""
  /-- The county "in which the majority of the property of a missing person's
  estate is located". -/
  majorityPropertyCounty : County := ""
  initiative : Initiative := .interestedParty
  /-- (d)(1): "in danger of injury, loss, or waste". -/
  estateInDanger : Bool
  /-- (d)(2): "in need of a representative". -/
  needsRepresentative : Bool
  deriving Repr

/-- The county (d) names: residence, or for a nonresident the property. -/
def s64_001d_county (m : MissingPersonApplication) : County :=
  if m.residentOfState then m.residenceCounty else m.majorityPropertyCounty

/-- (d). **A choice:** "located in the county in which" qualifies both the court
having family law jurisdiction and the probate court
(`CaseLaw.familyCourtCounty`). -/
def s64_001d (m : MissingPersonApplication) : Bool :=
  m.court != .other && m.courtCounty == s64_001d_county m && m.isMissingPerson &&
    m.initiative != .other && m.estateInDanger && m.needsRepresentative

/-! ## 2. § 65.011: grounds for a writ of injunction -/

/-- (2): "performs or is about to perform or is procuring or allowing the
performance of an act". -/
inductive ActConduct where
  | performs | aboutToPerform | procuring | allowing
  deriving DecidableEq, Repr

/-- What irreparable injury threatens, for (5). -/
inductive Threatened where
  | realProperty | personalProperty | somethingElse
  deriving DecidableEq, Repr

structure InjunctionApplication where
  /-- (1): "the applicant is entitled to the relief demanded". -/
  entitledToReliefDemanded : Bool := false
  /-- (1): "all or part of the relief requires the restraint of some act
  prejudicial to the applicant". -/
  reliefRequiresRestraint : Bool := false
  /-- Irreparable injury as equity asks it, which courts require under (1). -/
  irreparableInjury : Bool := false
  /-- (2): what the party is doing about the act, if anything. -/
  conduct : Option ActConduct := none
  /-- (2): "relating to the subject of pending litigation". -/
  relatesToPendingLitigation : Bool := false
  /-- (2): "in violation of the rights of the applicant". -/
  violatesApplicantsRights : Bool := false
  /-- (2): the act "would tend to render the judgment in that litigation
  ineffectual". -/
  wouldRenderJudgmentIneffectual : Bool := false
  /-- (3): "entitled to a writ of injunction under the principles of equity and
  the statutes of this state relating to injunctions". -/
  entitledUnderEquityAndStatutes : Bool := false
  /-- (4): "a cloud would be placed on the title of real property". -/
  cloudWouldBePlaced : Bool := false
  /-- (4): the property is "being sold under an execution". -/
  soldUnderExecution : Bool := false
  /-- (4): the party the execution is against has "no interest in the real
  property subject to execution at the time of sale". -/
  debtorHasNoInterestAtSale : Bool := false
  /-- (5): what "irreparable injury" is threatened to. -/
  irreparableThreatTo : Option Threatened := none
  /-- There is a remedy at law. -/
  remedyAtLaw : Bool := false
  deriving DecidableEq, Repr

/-- (1). The words ask for no irreparable injury; the Supreme Court reads the
equitable requirement back in (*Town of Palm Valley v. Johnson*, 2001;
`CaseLaw.irreparableInjuryUnderOne_ruling`). -/
def s65_011_1 (a : InjunctionApplication) : Bool :=
  a.entitledToReliefDemanded && a.reliefRequiresRestraint && a.irreparableInjury

/-- (2). -/
def s65_011_2 (a : InjunctionApplication) : Bool :=
  a.conduct.isSome && a.relatesToPendingLitigation && a.violatesApplicantsRights &&
    a.wouldRenderJudgmentIneffectual

/-- (3). -/
def s65_011_3 (a : InjunctionApplication) : Bool := a.entitledUnderEquityAndStatutes

/-- (4), "irrespective of any remedy at law". -/
def s65_011_4 (a : InjunctionApplication) : Bool :=
  a.cloudWouldBePlaced && a.soldUnderExecution && a.debtorHasNoInterestAtSale

/-- (5): "irreparable injury to real or personal property is threatened,
irrespective of any remedy at law". -/
def s65_011_5 (a : InjunctionApplication) : Bool :=
  a.irreparableThreatTo == some .realProperty || a.irreparableThreatTo == some .personalProperty

/-- "A writ of injunction may be granted if" (1), (2), (3), (4) "or" (5). -/
def mayGrantInjunction (a : InjunctionApplication) : Bool :=
  s65_011_1 a || s65_011_2 a || s65_011_3 a || s65_011_4 a || s65_011_5 a

/-! ## 3. § 65.023: place for trial -/

inductive CourtKind where
  | district | countyCourt | businessCourtDivision | other
  deriving DecidableEq, Repr

structure TrialCourt where
  county : County
  kind : CourtKind
  /-- Which court of that kind, where (b) needs the very court. -/
  name : String := ""
  deriving DecidableEq, Repr

structure Enjoined where
  /-- "a resident of this state". -/
  resident : Bool := true
  /-- "the county in which the party is domiciled". -/
  domicile : County
  deriving DecidableEq, Repr

structure Writ where
  enjoined : List Enjoined
  /-- For a writ "to stay proceedings in a suit or execution on a judgment": the
  court "in which the suit is pending or the judgment was rendered". -/
  stayedCourt : Option TrialCourt := none
  /-- The relief sought in the suit is purely or primarily injunctive. -/
  primarilyInjunctive : Bool := true
  /-- The day the civil action was commenced. -/
  commenced : Day
  deriving Repr

/-- H.B. 40 § 72: the business court division is open to actions "commenced on
or after September 1, 2024". -/
def businessDivisionAvailable (w : Writ) : Bool := date 2024 9 1 ≤ w.commenced

/-- The domicile counties of the enjoined parties who reside in Texas. -/
def domicileCounties (w : Writ) : List County :=
  (w.enjoined.filter (·.resident)).map (·.domicile)

/-- (a): "a district or county court in the county in which the party is
domiciled, or in the business court division of the county"; with more than one
party, "a county in which an enjoined party is domiciled". -/
def s65_023a (w : Writ) (c : TrialCourt) : Bool :=
  (domicileCounties w).contains c.county &&
    (c.kind == .district || c.kind == .countyCourt ||
      (c.kind == .businessCourtDivision && businessDivisionAvailable w))

/-- Is `c` a proper court under § 65.023? `none` where the section says nothing:
no enjoined party resides here, or the injunction is only ancillary
(`CaseLaw.ancillaryInjunction_ruling`). A writ to stay goes under (b), whatever
anyone's residence. -/
def properCourt (w : Writ) (c : TrialCourt) : Option Bool :=
  match w.stayedCourt with
  | some s => some (c == s)
  | none =>
    if w.primarilyInjunctive && !(domicileCounties w).isEmpty then some (s65_023a w c) else none

/-! ## 4. § 75.002: land used for recreation -/

/-- § 75.001(1): "land that is located in this state and that is suitable for"
(A), (B) "or" (C). -/
structure Land where
  inTexas : Bool := true
  /-- (A): plants and fruits, fibers, floriculture, viticulture, horticulture or
  planting seed. -/
  suitableForPlants : Bool := false
  /-- (B): forestry and growing trees. -/
  suitableForForestry : Bool := false
  /-- (C): "domestic or native farm or ranch animals kept for use or profit". -/
  suitableForAnimals : Bool := false
  deriving DecidableEq, Repr

/-- § 75.001(1). -/
def isAgricultural (l : Land) : Bool :=
  l.inTexas && (l.suitableForPlants || l.suitableForForestry || l.suitableForAnimals)

/-- The liability insurance in effect: § 75.004(a)–(b). -/
structure Insurance where
  perPerson : Cents := 0
  perOccurrenceInjury : Cents := 0
  perOccurrenceProperty : Cents := 0
  /-- "a combined single limit", per occurrence. -/
  combinedSingle : Option Cents := none
  deriving DecidableEq, Repr

/-- The owner, lessee or occupant. -/
structure Owner where
  land : Land
  /-- A "Governmental unit" as § 101.001 defines it. -/
  governmental : Bool := false
  chargesForEntry : Bool := false
  /-- Charges "collected in the previous calendar year for all recreational use
  of the entire premises". -/
  priorYearCharges : Cents := 0
  /-- "ad valorem taxes imposed on the premises for the previous calendar year". -/
  priorYearTaxes : Cents := 0
  insurance : Option Insurance := none
  deriving DecidableEq, Repr

/-- § 75.003(c)(3), "equal to or greater than" the amounts of § 75.004(a):
$500,000 a person, $1 million and $100,000 an occurrence; on agricultural land a
$1 million combined single limit will do (§ 75.004(b)). -/
def insured (o : Owner) : Bool :=
  o.insurance.any fun i =>
    (50000000 ≤ i.perPerson && 100000000 ≤ i.perOccurrenceInjury &&
      10000000 ≤ i.perOccurrenceProperty) ||
    (isAgricultural o.land && i.combinedSingle.any (fun c => decide (100000000 ≤ c)))

/-- § 75.001(3) and § 75.002(e). -/
inductive Activity where
  | hunting | fishing | swimming | boating | camping | picnicking | hiking
  /-- (H), off-road motorcycling and driving and off-highway vehicles included. -/
  | pleasureDriving
  | natureStudy | caveExploration | waterSports
  | bicycling | discGolf | dogWalking | radioControlFlying | rockClimbing
  /-- (L), or the open words "an activity such as": whether it is "associated
  with enjoying nature or the outdoors" is a finding. (A plurality, not a
  majority, said watching a soccer game is not: *Univ. of Tex. at Arlington v.
  Williams*, Tex. 2015.) -/
  | unlisted (enjoysNatureOrOutdoors : Bool)
  /-- (e)(1): "hockey and in-line hockey". -/
  | hockey
  /-- (e)(2): skating of each kind, skateboarding and roller-blading. -/
  | skating
  /-- (e)(3). -/
  | soapBoxDerby
  /-- (e)(4). -/
  | paintball
  deriving DecidableEq, Repr

/-- (e)(1)–(4). -/
def Activity.governmentPremisesOnly : Activity → Bool
  | .hockey | .skating | .soapBoxDerby | .paintball => true
  | _ => false

structure Visit where
  /-- "enters the land of another without any legal right, express or implied"
  (§ 75.007(a)). -/
  trespasser : Bool := false
  /-- The owner "gives permission". It may be implied (*Stephen F. Austin State
  Univ. v. Flynn*, Tex. 2007). -/
  permitted : Bool := false
  /-- The owner "invites another to enter". (b) and § 75.003(h). -/
  invited : Bool := false
  /-- The person is a "social guest" (§ 75.003(h)). -/
  socialGuest : Bool := false
  /-- The owner did not charge this person for entry "because" he came as an
  invited social guest (§ 75.003(h)). -/
  notChargedAsSocialGuest : Bool := false
  /-- What the person entered to do, and did. -/
  activity : Activity
  /-- The person entered and "engages in recreation on those premises". (f) -/
  engaged : Bool := true
  /-- The premises are "owned, operated, or maintained by a governmental unit". -/
  governmentPremises : Bool := false
  /-- They are so "for the purposes of those activities". (e) -/
  forThatPurpose : Bool := false
  /-- The injury occurred "outside the boundaries of the real property". (i) -/
  injuryOutsideBoundaries : Bool := false
  /-- It was "caused by" radio control flying "that originates within the
  boundaries". (i) -/
  causedByRadioControlFromWithin : Bool := false
  deriving DecidableEq, Repr

/-- (e): "recreation" has its § 75.001 meaning, and takes in (e)(1)–(4) "only
if" on a governmental unit's premises kept for those activities. -/
def s75_002e (v : Visit) : Bool :=
  match v.activity with
  | .unlisted enjoys => enjoys
  | a => !a.governmentPremisesOnly || (v.governmentPremises && v.forThatPurpose)

/-- § 75.003(h): "In the case of agricultural land", one who "does not charge for
entry to the premises because the individuals entering the premises for
recreation are invited social guests satisfies the requirement of Subsection
(c)(1)".

A choice: it is asked of the visitor who was hurt, so an owner who charges others
for entry still meets (c)(1) as to a guest let in free for that reason
(`CaseLaw.socialGuestOfChargingOwner`). -/
def s75_003h (o : Owner) (v : Visit) : Bool :=
  isAgricultural o.land && v.invited && v.socialGuest && v.notChargedAsSocialGuest && s75_002e v

/-- § 75.003(c), (e), (h): the chapter applies to a governmental unit, and to
anyone else who does not charge ((1), or (h) as to a social guest), whose charges
are "not more than 20 times" the taxes, or who is insured. -/
def chapterApplies (o : Owner) (v : Visit) : Bool :=
  o.governmental || !o.chargesForEntry || s75_003h o v ||
    o.priorYearCharges ≤ 20 * o.priorYearTaxes || insured o

/-- (a): agricultural land and a trespasser, recreation or not. No duty of care,
and no liability "except for wilful or wanton acts or gross negligence". -/
def s75_002a (o : Owner) (v : Visit) : Bool := isAgricultural o.land && v.trespasser

/-- (b): agricultural land, permission or invitation, for recreation. -/
def s75_002b (o : Owner) (v : Visit) : Bool :=
  isAgricultural o.land && (v.permitted || v.invited) && s75_002e v

/-- (c): "real property other than agricultural land", and permission.
**A choice:** (c) does not say "or invites", so an invitation counts only if it
is also permission (`CaseLaw.invitationOnOtherLand`). -/
def s75_002c (o : Owner) (v : Visit) : Bool :=
  !isAgricultural o.land && v.permitted && s75_002e v

/-- What the owner did. -/
structure Conduct where
  wilful : Bool := false
  wanton : Bool := false
  /-- Gross negligence, of conditions as well as activities
  (`CaseLaw.grossNegligenceReachesConditions_ruling`). -/
  grossNegligence : Bool := false
  /-- "deliberate, wilful, or malicious injury" (§ 75.003(a)). -/
  deliberateOrMaliciousInjury : Bool := false
  /-- "has acted with malicious intent". (d) -/
  maliciousIntent : Bool := false
  /-- "or in bad faith". (d) -/
  badFaith : Bool := false
  deriving DecidableEq, Repr

/-- What even a trespasser may recover for: "wilful or wanton acts or gross
negligence" ((a)(2); § 75.007(b)). -/
def trespasserExceptions (k : Conduct) : Bool := k.wilful || k.wanton || k.grossNegligence

/-- (d): "Subsections (a), (b), and (c) shall not limit the liability" of one
"who has been grossly negligent or has acted with malicious intent or in bad
faith". -/
def s75_002d (k : Conduct) : Bool := k.grossNegligence || k.maliciousIntent || k.badFaith

/-- (f): a person enters a governmental unit's premises and engages in
recreation; the unit owes no more than to a trespasser, permission or not. -/
def s75_002f (o : Owner) (v : Visit) : Bool :=
  o.governmental && v.governmentPremises && v.engaged && s75_002e v

/-- (i): (b) and (c) do not touch an injury outside the boundaries caused by
radio control flying that originates within them. -/
def s75_002i (v : Visit) : Bool := v.injuryOutsideBoundaries && v.causedByRadioControlFromWithin

/-- (a)–(c), where the chapter applies and (i) does not take (b) and (c) away. -/
def limitedByAToC (o : Owner) (v : Visit) : Bool :=
  chapterApplies o v && (s75_002a o v || ((s75_002b o v || s75_002c o v) && !s75_002i v))

/-- Does the chapter defeat a claim for the visitor's injury on this conduct? A
claim it does not defeat still has to be made out: "This chapter does not create
any liability" (§ 75.003(d)). **A choice:** (d) names (a), (b) and (c) only, so
malicious intent or bad faith does not lift (f) (`CaseLaw.badFaithUnderF`). -/
def chapterBars (o : Owner) (v : Visit) (k : Conduct) : Bool :=
  (limitedByAToC o v &&
      !(trespasserExceptions k || s75_002d k || k.deliberateOrMaliciousInjury)) ||
    (s75_002f o v && !(trespasserExceptions k || k.deliberateOrMaliciousInjury))

/-- (b)(3), (c)(3): by giving permission the owner does not "assume
responsibility or incur liability for any injury to any individual or property
caused by any act of the person" permitted. (d) still applies, and so does
§ 75.003(a): the chapter relieves no one of liability "for deliberate, wilful, or
malicious injury". -/
def s75_002bc3 (o : Owner) (v : Visit) (k : Conduct) (causedByVisitorsAct : Bool) : Bool :=
  chapterApplies o v && (s75_002b o v || s75_002c o v) && !s75_002i v && causedByVisitorsAct &&
    !(s75_002d k || k.wilful || k.deliberateOrMaliciousInjury)

/-- (g): a governmental unit's premises "on which the recreational activities
described in Subsections (e)(1)-(4) are conducted" must have a sign. -/
def s75_002g_required (governmentPremises : Bool) (conducted : List Activity) : Bool :=
  governmentPremises && conducted.any Activity.governmentPremisesOnly

/-- (g): the warning the sign "shall contain". -/
def warningLanguage : String :=
  "WARNING TEXAS LAW (CHAPTER 75, CIVIL PRACTICE AND REMEDIES CODE) LIMITS THE LIABILITY OF A \
   GOVERNMENTAL UNIT FOR DAMAGES ARISING DIRECTLY FROM HOCKEY, IN-LINE HOCKEY, SKATING, IN-LINE \
   SKATING, ROLLER-SKATING, SKATEBOARDING, ROLLER-BLADING, PAINTBALL USE, OR SOAP BOX DERBY USE \
   ON PREMISES THAT THE GOVERNMENTAL UNIT OWNS, OPERATES, OR MAINTAINS FOR THAT PURPOSE."

structure Sign where
  posted : Bool
  maintained : Bool
  clearlyReadable : Bool
  clearlyVisibleLocation : Bool
  onOrNearPremises : Bool
  /-- It contains the `warningLanguage`. -/
  containsWarning : Bool
  deriving DecidableEq, Repr

/-- (g): "post and maintain a clearly readable sign in a clearly visible
location on or near the premises", containing the warning. -/
def s75_002g_met (s : Sign) : Bool :=
  s.posted && s.maintained && s.clearlyReadable && s.clearlyVisibleLocation &&
    s.onOrNearPremises && s.containsWarning

/-- (h): may there be liability "for trespass as a result of migration or
transport of any air contaminant"? For one "other than odor, only upon a showing
of actual and substantial damages". **A choice:** applied to every owner,
lessee or occupant "in this state", without the conditions of § 75.003(c)
(`CaseLaw.airContaminantAndCharges`). -/
def s75_002h_allows (odor actualDamages substantialDamages : Bool) : Bool :=
  odor || (actualDamages && substantialDamages)

/-- § 75.007(b), on any land and whatever the owner charges: a trespasser
recovers only for injury done "wilfully, wantonly, or through gross negligence"
(with § 75.003(a)). The child exception of (c) is not modelled. -/
def s75_007b_bars (v : Visit) (k : Conduct) : Bool :=
  v.trespasser && !(trespasserExceptions k || k.deliberateOrMaliciousInjury)

/-! ## 5. § 101.060: traffic and road control devices -/

/-- (a)(2): "the absence, condition, or malfunction". An absence here is that of
a device that had been in place; one never placed is (a)(1)'s
(`s101_060a2`). -/
inductive Defect where
  | absence | condition | malfunction
  deriving DecidableEq, Repr

structure DeviceClaim where
  /-- (b): a device "used in connection with hazards normally connected with the
  use of the roadway". -/
  normalRoadwayHazard : Bool := true
  /-- (c): the claim is on "the duty to warn of special defects such as
  excavations or roadway obstructions". -/
  specialDefectWarning : Bool := false
  /-- (a)(1): where the claim arises from "the failure of a governmental unit
  initially to place" the device, whether that failure "is a result of
  discretionary action". `none` if it arises from no such failure. *City of
  Grapevine v. Sipes*, 195 S.W.3d 689 (Tex. 2006), treats when a first
  installation is made as discretionary too, as well as whether. -/
  initialFailureDiscretionary : Option Bool := none
  defect : Option Defect := none
  /-- (a)(3): "the removal or destruction of" the device "by a third person". -/
  removedByThirdPerson : Bool := false
  /-- The day the responsible unit had notice short of actual notice, if any. -/
  otherNotice : Option Day := none
  /-- The day it had actual notice. -/
  actualNotice : Option Day := none
  /-- The day the unit corrected the matter, if it did. -/
  corrected : Option Day := none
  /-- The finding: how many days after notice were "a reasonable time". -/
  reasonableDays : Nat
  /-- The day of the injury. -/
  injury : Day
  deriving Repr

/-- The first notice of either kind. -/
def noticeGiven (c : DeviceClaim) : Option Day :=
  match c.otherNotice, c.actualNotice with
  | some a, some b => some (a.earlier b)
  | some a, none => some a
  | none, b => b

/-- "not corrected ... within a reasonable time after" a notice given on `n`.
**A choice:** the reasonable time, counted from the notice, must also have run
before the injury (`CaseLaw.timeRunBeforeInjury`). Correction on its last day is
within it. -/
def notCorrectedInTime (c : DeviceClaim) (n : Option Day) : Bool :=
  n.any fun d =>
    decide (d.plus c.reasonableDays < c.injury) &&
      c.corrected.all fun k => decide (d.plus c.reasonableDays < k)

/-- (a)(1). -/
def s101_060a1 (c : DeviceClaim) : Bool := c.initialFailureDiscretionary == some true

/-- (a)(2), excluded "unless" not corrected within a reasonable time "after
notice". **A choice:** notice short of actual notice counts
(`CaseLaw.noticeKind`).

**A choice:** "absence" requires a prior presence, so (a)(2) does not reach a
device never placed, a claim for which is (a)(1)'s
(`CaseLaw.neverPlacedAsAbsence`). So held *City of Grapevine v. Sipes*, 195
S.W.3d 689 (Tex. 2006). -/
def s101_060a2 (c : DeviceClaim) : Bool :=
  c.defect.any (fun d => d != .absence || c.initialFailureDiscretionary.isNone) &&
    !notCorrectedInTime c (noticeGiven c)

/-- (a)(3), excluded "unless" not corrected within a reasonable time "after
actual notice". -/
def s101_060a3 (c : DeviceClaim) : Bool :=
  c.removedByThirdPerson && !notCorrectedInTime c c.actualNotice

/-- Does "This chapter does not apply" to the claim? By (b) the devices are
those for normal roadway hazards, and by (c) the section leaves special defects
alone. A claim that arises from any of (a)(1)–(3) is out. -/
def excludedBy101_060 (c : DeviceClaim) : Bool :=
  c.normalRoadwayHazard && !c.specialDefectWarning &&
    (s101_060a1 c || s101_060a2 c || s101_060a3 c)

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.CP, "64.001"), (.CP, "64.002"), (.CP, "64.004"), (.CP, "65.001"), (.CP, "65.011"),
   (.CP, "65.023"), (.CP, "75.001"), (.CP, "75.002"), (.CP, "75.003"), (.CP, "75.004"),
   (.CP, "75.007"), (.CP, "101.001"), (.CP, "101.022"), (.CP, "101.060")]

#guard citesExist cites

/-- **Nobody gets a receiver on its own petition**, on any ground of § 64.001(a),
outside what § 64.002(c) saves. -/
theorem own_petition_barred (a : ReceiverApplication) (h : s64_002_bars a.petition = true) :
    mayAppointReceiver a = false := by simp [mayAppointReceiver, h]

/-- **In a case (1)–(4) do not name, equity is enough.** -/
theorem equity_reaches_other_cases (a : ReceiverApplication) (hc : a.competentCourt = true)
    (he : a.equityWouldAppoint = true) (hl : listedWithCondition a = false)
    (hp : s64_002_bars a.petition = false) : mayAppointReceiver a = true := by
  simp [mayAppointReceiver, s64_001a, s64_001a7, hc, he, hl, hp]

/-- **A mortgagee who meets neither (c)(1) nor (c)(2), with no other ground of
(1)–(6), gets no receiver**, whatever equity would do. -/
theorem mortgagee_needs_c (a : ReceiverApplication) (hm : a.mortgageeForeclosure = true)
    (hc : s64_001c a = false) (h1 : a.vendorToVacateFraud = false)
    (h2 : a.creditorToSubjectProperty = false) (h3 : a.jointOwnersOrInterested = false)
    (h5 : a.corporation = none) (h6 : a.singleSourceContractor = false)
    (h6' : a.attorneyGeneralOverAcquisition = none) : mayAppointReceiver a = false := by
  simp [mayAppointReceiver, s64_001a, s64_001a1, s64_001a2, s64_001a3, s64_001a4, s64_001a5,
    s64_001a6_contractor, s64_001a6_attorneyGeneral, s64_001a7, listedWithCondition, hm, hc, h1,
    h2, h3, h5, h6, h6']

/-- **(4) and (5) do not look at the remedy at law.** -/
theorem remedy_irrelevant (a : InjunctionApplication) (r : Bool) :
    s65_011_4 { a with remedyAtLaw := r } = s65_011_4 a ∧
    s65_011_5 { a with remedyAtLaw := r } = s65_011_5 a := ⟨rfl, rfl⟩

/-- **Each ground suffices alone**; (5) for one. -/
theorem property_threat_suffices (a : InjunctionApplication)
    (h : a.irreparableThreatTo = some .realProperty) : mayGrantInjunction a = true := by
  simp [mayGrantInjunction, s65_011_5, h]

/-- **A writ to stay goes to one court only**, wherever anyone is domiciled. -/
theorem stay_court_only (w : Writ) (s c : TrialCourt) (h : w.stayedCourt = some s) :
    properCourt w c = some (decide (c = s)) := by
  simp only [properCourt, h, Option.some.injEq]
  exact Bool.beq_eq_decide_eq c s

/-- **No land is under both (b) and (c).** -/
theorem b_and_c_disjoint (o : Owner) (v : Visit) :
    (s75_002b o v && s75_002c o v) = false := by
  unfold s75_002b s75_002c; cases isAgricultural o.land <;> simp

/-- **The chapter never shields gross negligence.** -/
theorem gross_negligence_never_barred (o : Owner) (v : Visit) (k : Conduct)
    (h : k.grossNegligence = true) : chapterBars o v k = false := by
  simp [chapterBars, trespasserExceptions, h]

/-- **Nor deliberate or malicious injury**, by either route (§ 75.003(a)). -/
theorem deliberate_injury_never_shielded (o : Owner) (v : Visit) (k : Conduct) (act : Bool)
    (h : k.deliberateOrMaliciousInjury = true) :
    chapterBars o v k = false ∧ s75_002bc3 o v k act = false := by
  simp [chapterBars, s75_002bc3, h]

/-- **Where § 75.003(c) is not met the chapter bars nothing.** -/
theorem outside_chapter (o : Owner) (v : Visit) (k : Conduct) (h : chapterApplies o v = false) :
    chapterBars o v k = false := by
  have hg : o.governmental = false := by
    cases hg : o.governmental
    · rfl
    · simp [chapterApplies, hg] at h
  simp [chapterBars, limitedByAToC, s75_002f, h, hg]

/-- **A third person's removal is governed by (a)(3)**: (a)(2), with its wider
notice, never excludes a claim that (a)(3) would let through. -/
theorem removal_governed_by_a3 (c : DeviceClaim) (hr : c.removedByThirdPerson = true)
    (hi : c.initialFailureDiscretionary = none) :
    excludedBy101_060 c =
      (c.normalRoadwayHazard && !c.specialDefectWarning && s101_060a3 c) := by
  have key : s101_060a2 c = true → s101_060a3 c = true := by
    intro h
    simp only [s101_060a2, Bool.and_eq_true, Bool.not_eq_true'] at h
    simp only [s101_060a3, hr, Bool.true_and, Bool.not_eq_true']
    cases ha : c.actualNotice with
    | none => rfl
    | some b =>
      cases hb : notCorrectedInTime c (some b) with
      | false => rfl
      | true =>
        have : notCorrectedInTime c (noticeGiven c) = true := by
          unfold noticeGiven
          rw [ha]
          cases c.otherNotice with
          | none => exact hb
          | some a =>
            have hle : (a.earlier b).n ≤ b.n := by rw [Day.earlier_n]; omega
            revert hb
            simp only [notCorrectedInTime, Option.any_some, Bool.and_eq_true, decide_eq_true_eq]
            rintro ⟨h1, h2⟩
            refine ⟨?_, ?_⟩
            · simp only [Day.lt_def, Day.plus] at h1 ⊢; omega
            · cases hk : c.corrected with
              | none => rfl
              | some k =>
                rw [hk] at h2
                simp only [Option.all_some, decide_eq_true_eq, Day.lt_def, Day.plus] at h2 ⊢
                omega
        rw [this] at h
        exact absurd h.2 (by decide)
  have h1 : s101_060a1 c = false := by simp [s101_060a1, hi]
  unfold excludedBy101_060
  rw [h1]
  cases h2 : s101_060a2 c
  · simp
  · simp [key h2]

/-- **A device never placed, and not by discretion, is not excluded by this
section**, absent a third person's removal. -/
theorem never_placed_not_excluded (c : DeviceClaim)
    (hi : c.initialFailureDiscretionary = some false) (hd : c.defect = some .absence)
    (hr : c.removedByThirdPerson = false) : excludedBy101_060 c = false := by
  simp [excludedBy101_060, s101_060a1, s101_060a2, s101_060a3, hi, hd, hr]

/-- **A special defect is never excluded by this section.** -/
theorem special_defect_not_excluded (c : DeviceClaim) (h : c.specialDefectWarning = true) :
    excludedBy101_060 c = false := by simp [excludedBy101_060, h]

/-! ## Worked examples -/

def creditor : ReceiverApplication :=
  { asOf := date 2026 3 1, creditorToSubjectProperty := true, probableInterest := true,
    danger := some .removed }

#guard mayAppointReceiver creditor
#guard !mayAppointReceiver { creditor with danger := none }
#guard !mayAppointReceiver { creditor with probableInterest := false }
#guard !mayAppointReceiver { creditor with applicant := .notAParty }
#guard !mayAppointReceiver { creditor with competentCourt := false }

def mortgagee : ReceiverApplication :=
  { asOf := date 2026 3 1, mortgageeForeclosure := true, conditionNotPerformed := true }

#guard !mayAppointReceiver mortgagee  -- default alone is not enough
#guard mayAppointReceiver { mortgagee with probablyInsufficient := true }
#guard mayAppointReceiver { mortgagee with danger := some .lost }
#guard !mayAppointReceiver { mortgagee with equityWouldAppoint := true }
#guard mayAppointReceiver { asOf := date 2026 3 1, equityWouldAppoint := true }
#guard mayAppointReceiver { asOf := date 2026 3 1, corporation := some .dissolved }
#guard !mayAppointReceiver { asOf := date 2026 3 1, corporation := some .insolvent,
                             petition := { subject := .corporation, bySubject := true } }
#guard mayAppointReceiver { asOf := date 2026 3 1, corporation := some .insolvent,
                            petition := { subject := .corporation } }  -- a stockholder's
def spousePetition : Petition :=
  { subject := .individual, bySubject := true, maritalEstateTitle1or5 := true }

#guard mayAppointReceiver
  { asOf := date 2026 3 1, equityWouldAppoint := true, petition := spousePetition }
#guard s64_001a6_contractor { asOf := date 2025 5 19, singleSourceContractor := true }
#guard !s64_001a6_contractor { asOf := date 2025 5 18, singleSourceContractor := true }
#guard s64_001a6_attorneyGeneral
  { asOf := date 2026 1 5, attorneyGeneralOverAcquisition := some (date 2025 9 1) }
#guard !s64_001a6_attorneyGeneral
  { asOf := date 2026 1 5, attorneyGeneralOverAcquisition := some (date 2025 8 31) }

def missing : MissingPersonApplication :=
  { court := .probate, courtCounty := "Bexar", residenceCounty := "Bexar",
    estateInDanger := true, needsRepresentative := true }

#guard s64_001d missing
#guard !s64_001d { missing with needsRepresentative := false }
#guard !s64_001d { missing with residentOfState := false, majorityPropertyCounty := "Travis" }

/-- (1) without irreparable injury: nothing. -/
def restraint : InjunctionApplication :=
  { entitledToReliefDemanded := true, reliefRequiresRestraint := true }

#guard !mayGrantInjunction restraint
#guard mayGrantInjunction { restraint with irreparableInjury := true }
#guard mayGrantInjunction
  { conduct := some .allowing, relatesToPendingLitigation := true,
    violatesApplicantsRights := true, wouldRenderJudgmentIneffectual := true }
#guard !mayGrantInjunction
  { conduct := some .performs, relatesToPendingLitigation := true,
    violatesApplicantsRights := true }
#guard mayGrantInjunction { entitledUnderEquityAndStatutes := true }
#guard mayGrantInjunction
  { cloudWouldBePlaced := true, soldUnderExecution := true, debtorHasNoInterestAtSale := true,
    remedyAtLaw := true }
#guard !mayGrantInjunction { irreparableThreatTo := some .somethingElse }

def twoDefendants : Writ :=
  { enjoined := [{ domicile := "El Paso" }, { domicile := "Travis" }], commenced := date 2025 8 8 }

#guard properCourt twoDefendants { county := "El Paso", kind := .district } == some true
#guard properCourt twoDefendants { county := "Travis", kind := .countyCourt } == some true
#guard properCourt twoDefendants { county := "Tarrant", kind := .district } == some false
#guard properCourt twoDefendants { county := "Travis", kind := .businessCourtDivision } == some true
#guard properCourt { twoDefendants with commenced := date 2024 8 31 }
  { county := "Travis", kind := .businessCourtDivision } == some false
#guard properCourt { twoDefendants with primarilyInjunctive := false }
  { county := "El Paso", kind := .district } == none
#guard properCourt { twoDefendants with enjoined := [{ resident := false, domicile := "" }] }
  { county := "El Paso", kind := .district } == none
#guard properCourt
  { twoDefendants with stayedCourt := some { county := "Harris", kind := .district, name := "11th" } }
  { county := "El Paso", kind := .district } == some false

def ranch : Owner := { land := { suitableForAnimals := true } }
def lot : Owner := { land := {} }
def guest : Visit := { permitted := true, activity := .hunting }
def intruder : Visit := { trespasser := true, activity := .hiking }
def negligent : Conduct := {}

#guard chapterBars ranch guest negligent
#guard chapterBars lot guest negligent
#guard chapterBars ranch intruder negligent
#guard !chapterBars lot intruder negligent  -- (a) is about agricultural land only
#guard s75_007b_bars intruder negligent     -- but § 75.007(b) reaches all land
#guard !chapterBars ranch guest { badFaith := true }
#guard !chapterBars ranch intruder { wanton := true }
/-- An invitee is covered on a ranch, and on other land only if permitted. -/
example : chapterBars ranch { invited := true, activity := .fishing } negligent = true ∧
    chapterBars lot { invited := true, activity := .fishing } negligent = false := by decide
-- Charges at exactly 20 times the taxes are "not more than 20 times".
#guard chapterApplies
  { ranch with chargesForEntry := true, priorYearCharges := 2000000, priorYearTaxes := 100000 }
  guest
#guard !chapterApplies
  { ranch with chargesForEntry := true, priorYearCharges := 2000001, priorYearTaxes := 100000 }
  guest
#guard chapterApplies
  { ranch with chargesForEntry := true, priorYearCharges := 2000001,
               insurance := some { combinedSingle := some 100000000 } }
  guest
#guard !chapterApplies
  { lot with chargesForEntry := true, priorYearCharges := 1,
             insurance := some { combinedSingle := some 100000000 } }
  guest
def fullCover : Insurance :=
  { perPerson := 50000000, perOccurrenceInjury := 100000000, perOccurrenceProperty := 10000000 }

#guard chapterApplies
  { lot with chargesForEntry := true, priorYearCharges := 1, insurance := some fullCover } guest

/-- A ranch whose charges are far over 20 times its taxes, and uninsured. -/
def payRanch : Owner :=
  { ranch with chargesForEntry := true, priorYearCharges := 9000000, priorYearTaxes := 1 }
/-- One it let in free as an invited social guest. -/
def socialVisit : Visit :=
  { invited := true, socialGuest := true, notChargedAsSocialGuest := true, activity := .fishing }

-- (h): met as to the social guest, on agricultural land only
#guard s75_003h payRanch socialVisit && chapterBars payRanch socialVisit negligent
#guard !chapterBars payRanch { socialVisit with notChargedAsSocialGuest := false } negligent
#guard !chapterBars payRanch { invited := true, activity := .fishing } negligent
#guard !chapterApplies { payRanch with land := {} } socialVisit

/-- Skating counts only on a governmental unit's premises kept for it. -/
example : s75_002e { activity := .skating } = false ∧
    s75_002e { activity := .skating, governmentPremises := true, forThatPurpose := true } = true ∧
    s75_002e { activity := .unlisted false } = false := by decide

def cityRink : Owner := { land := {}, governmental := true }
def skater : Visit :=
  { activity := .skating, governmentPremises := true, forThatPurpose := true, permitted := true }

#guard chapterBars cityRink skater negligent
#guard chapterBars cityRink { skater with permitted := false } negligent  -- (f)
-- (d) lifts (c), but (f) still stands.
#guard chapterBars cityRink skater { badFaith := true }
#guard s75_002g_required true [.skating] && !s75_002g_required true [.fishing]
#guard !s75_002g_met ⟨true, true, true, true, true, false⟩
#guard s75_002bc3 ranch guest negligent true && !s75_002bc3 ranch guest { badFaith := true } true
#guard !s75_002bc3 ranch guest { deliberateOrMaliciousInjury := true } true
#guard !s75_002bc3 ranch guest { wilful := true } true
#guard chapterBars lot { permitted := true, activity := .radioControlFlying } negligent
#guard !chapterBars lot
  { permitted := true, activity := .radioControlFlying, injuryOutsideBoundaries := true,
    causedByRadioControlFromWithin := true } negligent
#guard s75_002h_allows true false false && !s75_002h_allows false true false

/-- **A trespasser hurt through bad faith alone**: § 75.002(d) says (a) does not
limit the owner's liability, while § 75.007(b) still allows none. -/
theorem bad_faith_trespasser_two_answers :
    chapterBars ranch intruder { badFaith := true } = false ∧
    s75_007b_bars intruder { badFaith := true } = true := by decide

/-- A sign reported down on 1 March, with ten days found reasonable. -/
def downedSign : DeviceClaim :=
  { defect := some .absence, removedByThirdPerson := true, actualNotice := some (date 2026 3 1),
    reasonableDays := 10, injury := date 2026 3 12 }

#guard !excludedBy101_060 downedSign
#guard excludedBy101_060 { downedSign with injury := date 2026 3 11 }      -- time not yet run
#guard excludedBy101_060 { downedSign with corrected := some (date 2026 3 11) }
#guard !excludedBy101_060 { downedSign with corrected := some (date 2026 3 12),
                                            injury := date 2026 3 12 }
#guard excludedBy101_060 { downedSign with actualNotice := none,
                                           otherNotice := some (date 2026 1 1) }  -- (a)(3)
#guard !excludedBy101_060 { downedSign with actualNotice := none, removedByThirdPerson := false,
                                            otherNotice := some (date 2026 1 1) }
#guard excludedBy101_060 { initialFailureDiscretionary := some true, reasonableDays := 10,
                           injury := date 2026 3 1 }
#guard !excludedBy101_060 { initialFailureDiscretionary := some false, reasonableDays := 10,
                            injury := date 2026 3 1 }
#guard !excludedBy101_060 { downedSign with injury := date 2026 3 2, normalRoadwayHazard := false }

/-- A sign never placed, and not by discretion: neither (a)(1) nor (a)(2). -/
def neverPlaced : DeviceClaim :=
  { initialFailureDiscretionary := some false, defect := some .absence, reasonableDays := 10,
    injury := date 2026 3 1 }

#guard !excludedBy101_060 neverPlaced
#guard excludedBy101_060 { neverPlaced with initialFailureDiscretionary := some true }
-- a sign that had been there and is gone is "absent"
#guard excludedBy101_060 { neverPlaced with initialFailureDiscretionary := none }

namespace CaseLaw

/-- `s65_011_1`. -/
def irreparableInjuryUnderOne : OpenQuestion where
  sections := [(.CP, "65.011"), (.CP, "65.001")]
  question := "§ 65.011(1) lets a writ issue where the applicant is entitled to the relief \
    demanded and it requires restraint of a prejudicial act. Must irreparable injury, which (1) \
    does not mention, still be shown?"
  assumed := "Yes (`s65_011_1`)."

def irreparableInjuryUnderOne_ruling : Ruling irreparableInjuryUnderOne where
  citation := "Sonwalkar v. St. Luke's Sugar Land P'ship, L.L.P., 394 S.W.3d 186 (Tex. \
    App.—Houston [1st Dist.] 2012) (following Town of Palm Valley v. Johnson, 87 S.W.3d 110, \
    111 (Tex. 2001) (per curiam))"
  opinion := 5112805
  court := .appeals
  words := "We conclude that this provision is more comparable to Section 65.011(1) of the Civil \
    Practice and Remedies Code, which the Supreme Court held in Town of Palm Valley v. Johnson \
    does not supersede the irreparable injury requirement despite its general authorization of \
    injunctive relief to restrain “some act prejudicial to the applicant.”"
  holding := "Yes. § 65.011(1) does not replace the equitable requirement of irreparable injury."
  changed := false
  currency := "§ 65.011 has not been amended since 1987."

/-- `properCourt`. -/
def ancillaryInjunction : OpenQuestion where
  sections := [(.CP, "65.023")]
  question := "§ 65.023(a) says a writ of injunction against a resident shall be tried in the \
    county of domicile. Does it govern a suit in which the injunction is only ancillary to other \
    relief?"
  assumed := "No: it applies only where the relief sought is purely or primarily injunctive \
    (`properCourt`)."

def ancillaryInjunction_ruling : Ruling ancillaryInjunction where
  citation := "In re Powered by People, No. 15-25-00140-CV, slip op. at 16 (Tex. App.—15th \
    Dist. Sept. 8, 2026, orig. proceeding) (following Ex parte Coffee, 328 S.W.2d 283, 287 \
    (Tex. 1959))"
  opinion := 11440732
  court := .appeals
  words := "Texas courts for at least 60 years have held this mandatory venue provision applies \
    only to suits “in which the relief sought is purely or primarily injunctive.”"
  holding := "No. Mandatory venue under § 65.023(a) reaches only a suit whose dominant purpose \
    is injunctive relief."
  changed := false
  currency := "The opinion applies § 65.023(a) to a suit filed in August 2025; the 2025 \
    amendment (business court divisions, 'an enjoined party') does not touch the point. The \
    opinion is of September 2026; rehearing and review were not checked."

/-- `Conduct.grossNegligence`. -/
def grossNegligenceReachesConditions : OpenQuestion where
  sections := [(.CP, "75.002")]
  question := "Does § 75.002(d)'s exception for gross negligence reach a dangerous condition of \
    the premises, or only the owner's contemporaneous activities (a trespasser being owed no \
    duty as to conditions)?"
  assumed := "It reaches conditions too (`s75_002d`)."

def grossNegligenceReachesConditions_ruling : Ruling grossNegligenceReachesConditions where
  citation := "State v. Shumake, 199 S.W.3d 279, 286-87 (Tex. 2006)"
  opinion := 894744
  court := .highest
  words := "we conclude that section 75.002(d) permits a premises defect claim for gross \
    negligence."
  holding := "Conditions too. The owner need not warn of obvious or inherent natural dangers, \
    but can be liable for gross negligence in creating a condition the user would not reasonably \
    expect (at 288)."
  changed := false
  currency := "§ 75.002(d) still reads as the opinion quotes it."

/-- `s64_001a7`. *Mueller v. Beamalloy, Inc.*, 994 S.W.2d 855, 861 (Tex.
App.—Houston [1st Dist.] 1999), is cited for the reading assumed; its text is not
among the candidate opinions on disk, so the stub stays. -/
def equityInListedCase : OpenQuestion where
  sections := [(.CP, "64.001")]
  question := "§ 64.001(a)(7) reaches 'any other case' in which equity would appoint a receiver. \
    May equity appoint in an action of a kind (a)(1)-(4) names that fails (b) or (c)?"
  assumed := "No: such an action is not an 'other' case (`s64_001a7`)."

theorem equityInListedCase_settled : Settled equityInListedCase := sorry

/-- `s75_003h`. -/
def socialGuestOfChargingOwner : OpenQuestion where
  sections := [(.CP, "75.003")]
  question := "§ 75.003(h) says an owner of agricultural land who does not charge because those \
    entering are invited social guests satisfies (c)(1). Does it serve an owner who charges others \
    for entry, as to a guest let in free?"
  assumed := "Yes, as to that guest (`s75_003h`)."

theorem socialGuestOfChargingOwner_settled : Settled socialGuestOfChargingOwner := sorry

/-- `s75_002c`. -/
def invitationOnOtherLand : OpenQuestion where
  sections := [(.CP, "75.002")]
  question := "§ 75.002(b) (agricultural land) reaches one who 'gives permission to another or \
    invites another'; (c) (other land) says only 'gives permission'. Is an invited person on \
    other land within (c)?"
  assumed := "Only if the invitation is also permission (`s75_002c`)."

theorem invitationOnOtherLand_settled : Settled invitationOnOtherLand := sorry

/-- `bad_faith_trespasser_two_answers`. -/
def badFaithTrespasser : OpenQuestion where
  sections := [(.CP, "75.002"), (.CP, "75.007")]
  question := "§ 75.002(d) says (a) does not limit liability for bad faith; § 75.007(b) gives a \
    trespasser only wilful, wanton or grossly negligent injury, and (e) says § 75.007 does not \
    affect § 75.002. Which governs bad faith toward a trespasser?"
  assumed := "Neither is computed over the other: `chapterBars` gives § 75.002 and \
    `s75_007b_bars` § 75.007(b)."

theorem badFaithTrespasser_settled : Settled badFaithTrespasser := sorry

/-- `chapterBars`. -/
def badFaithUnderF : OpenQuestion where
  sections := [(.CP, "75.002")]
  question := "§ 75.002(d) names (a), (b) and (c), not (f). Does a governmental unit's malicious \
    intent or bad faith escape the trespasser standard of (f)?"
  assumed := "No (`chapterBars`)."

theorem badFaithUnderF_settled : Settled badFaithUnderF := sorry

/-- `s75_002g_met`. -/
def signNotPosted : OpenQuestion where
  sections := [(.CP, "75.002")]
  question := "§ 75.002(g) requires a warning sign and states no consequence. Does a \
    governmental unit that posted none keep the limit of (f)?"
  assumed := "Yes (`chapterBars` does not ask about the sign)."

theorem signNotPosted_settled : Settled signNotPosted := sorry

/-- `s75_002h_allows`. -/
def airContaminantAndCharges : OpenQuestion where
  sections := [(.CP, "75.002"), (.CP, "75.003")]
  question := "§ 75.003(c) says the chapter applies only to an owner who does not charge, \
    charges little or is insured. Does § 75.002(h), on air contaminant trespass, depend on that?"
  assumed := "No (`s75_002h_allows`)."

theorem airContaminantAndCharges_settled : Settled airContaminantAndCharges := sorry

/-- `s101_060a2`. -/
def noticeKind : OpenQuestion where
  sections := [(.CP, "101.060")]
  question := "§ 101.060(a)(2) says 'after notice', (a)(3) 'after actual notice'. Is notice \
    short of actual notice enough under (a)(2)?"
  assumed := "Yes (`noticeGiven`)."

theorem noticeKind_settled : Settled noticeKind := sorry

/-- `notCorrectedInTime`. -/
def timeRunBeforeInjury : OpenQuestion where
  sections := [(.CP, "101.060")]
  question := "§ 101.060(a)(2)-(3) restore liability when the unit does not correct within a \
    reasonable time after notice. Must that time have run before the injury?"
  assumed := "Yes (`notCorrectedInTime`)."

theorem timeRunBeforeInjury_settled : Settled timeRunBeforeInjury := sorry

/-- `s101_060a2`. *City of Grapevine v. Sipes*, 195 S.W.3d 689 (Tex. 2006),
answers it as assumed ("absence" requires a prior presence); its text is not
among the candidate opinions on disk, so the stub stays. -/
def neverPlacedAsAbsence : OpenQuestion where
  sections := [(.CP, "101.060")]
  question := "Where a unit's failure initially to place a sign was not discretionary, is the \
    claim also one from the sign's 'absence' under § 101.060(a)(2), needing notice and a \
    reasonable time?"
  assumed := "No: an 'absence' is of a sign that had been in place (`s101_060a2`)."

theorem neverPlacedAsAbsence_settled : Settled neverPlacedAsAbsence := sorry

/-- `s64_001d`. -/
def familyCourtCounty : OpenQuestion where
  sections := [(.CP, "64.001")]
  question := "In § 64.001(d), does 'located in the county in which ... a missing person \
    resides' qualify the court having family law jurisdiction as well as the probate court?"
  assumed := "Yes, both (`s64_001d`)."

theorem familyCourtCounty_settled : Settled familyCourtCounty := sorry

end CaseLaw

end TxLaw.Rules.CP.InjunctionsReceiversAndLandowners
