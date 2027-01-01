import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 15.22, 14.04, 59.02 and 59.05

When a person is arrested, the warrantless arrest of a felon about to escape,
the forfeiture of contraband and the forfeiture hearing. The words are the
official text, current through the 89th Legislature, 2nd Called Session (2025).
Arts. 14.04 and 15.22 date from 1965, and the source notes of arts. 59.02 and
59.05 show no amendment of either after 2009, so no older version is given.

**Art. 15.22 (§ 1).** The whole article.

**Art. 14.04 (§ 2).** The whole article, with the limit art. 14.05 puts on
entering a residence to make an arrest without a warrant. What shows that the
offender is about to escape follows *Dowthitt v. State*: where the proof is only
what officers observed, an act showing intent to flee is needed, save in the
narrow circumstances of *West v. State*. The opinion calls the requirement a
general one; no exception but *West*'s is modelled.

**Art. 59.02 (§ 3).** Every subsection, (a) through (i).

**Art. 59.05 (§ 4).** Every subsection, (a) through (g). (a) and (b) send
pleading and trial to the civil rules, which are not modelled themselves.

**Not modelled.** The definition of contraband (art. 59.01(2)) is a finding,
apart from the distinction art. 59.02(i) needs; so are "owner" and "interest
holder" (art. 59.01(6), (4)). Seizure (art. 59.03), notice, parties and
venue outside a federal checkpoint (art. 59.04), disposition of what is
forfeited (art. 59.06), and chapter 59's special rules for some property. Other
grounds for arrest without a warrant (ch. 14; see `CR.AppealsArrestAndStrikes`
and `CR.BailArrestAndSearchWarrants`) and what follows an arrest (art. 14.06).
Taking a child into custody (Fam. Code § 52.01). The Fourth Amendment, Tex.
Const. art. I, § 9, and suppression of evidence (art. 38.23). Satisfactory
proof, a credible person, restraint, custody, good and valid bond, sufficient
surety, effective consent, family violence (Fam. Code § 71.004) and
"substantially equal" are findings. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.ArrestAndContrabandForfeiture

/-! ## 1. Article 15.22: when a person is arrested -/

/-- Who restrains or takes the person: "by an officer or person executing a
warrant of arrest, or by an officer or person arresting without a warrant". -/
inductive Actor where
  | executingWarrant
  | arrestingWithoutWarrant
  /-- Anyone doing neither. -/
  | other
  deriving DecidableEq, Repr

structure Encounter where
  /-- "actually placed under restraint". Restraint short of a full custodial
  arrest can be enough (`CaseLaw.fullCustodyRequired_ruling`). -/
  actuallyRestrained : Bool := false
  /-- "or taken into custody" -/
  takenIntoCustody : Bool := false
  /-- The restraint is only a temporary detention to investigate. **A choice:**
  such a detention is not yet an arrest (`CaseLaw.investigativeDetention`). -/
  onlyInvestigativeDetention : Bool := false
  actor : Actor := .arrestingWithoutWarrant
  deriving DecidableEq, Repr

/-- Art. 15.22: "A person is arrested when he has been actually placed under
restraint or taken into custody by an officer or person executing a warrant of
arrest, or by an officer or person arresting without a warrant." -/
def isArrested (e : Encounter) : Bool :=
  ((e.actuallyRestrained && !e.onlyInvestigativeDetention) || e.takenIntoCustody)
    && e.actor != .other

#guard isArrested { actuallyRestrained := true }
#guard isArrested { takenIntoCustody := true, actor := .executingWarrant }
#guard !isArrested {}
#guard !isArrested { actuallyRestrained := true, onlyInvestigativeDetention := true }
#guard !isArrested { actuallyRestrained := true, takenIntoCustody := true, actor := .other }

/-- **Without restraint or custody there is no arrest**, whoever acts: a
command or an attempt is not "actually" either. -/
theorem no_restraint_no_arrest (e : Encounter) (h₁ : e.actuallyRestrained = false)
    (h₂ : e.takenIntoCustody = false) : isArrested e = false := by
  simp [isArrested, h₁, h₂]

/-- **A warrant makes no difference to when the arrest happens.** -/
theorem warrant_irrelevant (e : Encounter) :
    isArrested { e with actor := .executingWarrant } =
      isArrested { e with actor := .arrestingWithoutWarrant } := rfl

/-! ## 2. Article 14.04: a felony, and an offender about to escape -/

/-- Who makes the arrest. Art. 14.04 empowers only "a peace officer", unlike
art. 14.01(a), which reaches "A peace officer or any other person". -/
inductive Arrester where
  | peaceOfficer
  | otherPerson
  deriving DecidableEq, Repr

/-- What bears on "that the offender is about to escape". -/
structure EscapeShowing where
  /-- The suspect has already fled. -/
  hasFled : Bool := false
  /-- He "otherwise evidences an intention to flee" by an act of his
  (*Dowthitt*). -/
  evidencedIntentToFlee : Bool := false
  /-- The circumstances would lead officers reasonably to believe that he
  would take flight if given the opportunity. Circumstances that negate an
  intent to escape count against this. -/
  wouldFleeIfAble : Bool := false
  /-- The proof of escape does not consist "solely of observations by law
  enforcement personnel". -/
  proofBeyondPoliceObservation : Bool := false
  /-- *West*: officers who reasonably believed that further investigation might
  be necessary to justify a warrant were undertaking it "lawfully and without
  impinging upon reasonable expectations of privacy". -/
  lawfulFurtherInvestigation : Bool := false
  /-- *West*: that investigation brought the information that, with what they
  already had, made probable cause, and it was "obtained in the presence of the
  suspect". -/
  causeObtainedInSuspectsPresence : Bool := false
  /-- He has only gone from one place to another. -/
  movedFromPlaceToPlace : Bool := false
  /-- The police have confronted him with their suspicions
  (`CaseLaw.confrontationEnough_ruling`). -/
  confrontedWithSuspicion : Bool := false
  deriving DecidableEq, Repr

/-- The narrow circumstances of *West*, in which the want of an act is excused
(`CaseLaw.overtActRequired_ruling`). -/
def westCircumstances (e : EscapeShowing) : Bool :=
  e.lawfulFurtherInvestigation && e.causeObtainedInSuspectsPresence && e.wouldFleeIfAble

/-- "that the offender is about to escape". He has fled, or an act of his shows
an intent to; or, without such an act, *West*'s circumstances are present
(`CaseLaw.overtActRequired_ruling`). **A choice:** where the proof is not only
police observation, a reasonable belief that he would flee if able is enough
without an act (`CaseLaw.actWhereOtherProof`). -/
def aboutToEscape (e : EscapeShowing) : Bool :=
  e.hasFled || e.evidencedIntentToFlee || westCircumstances e ||
    (e.proofBeyondPoliceObservation && e.wouldFleeIfAble)

structure Showing where
  arrester : Arrester := .peaceOfficer
  /-- "shown by satisfactory proof to a peace officer" -/
  satisfactoryProof : Bool
  /-- "upon the representation of a credible person". **A choice:** required
  even when the officer has seen some of it himself
  (`CaseLaw.officerOwnObservation`). -/
  crediblePersonRepresents : Bool
  /-- The grade of the offense shown to have been committed, if any. -/
  committed : Option Grade
  escape : EscapeShowing
  /-- "so that there is no time to procure a warrant". **A choice:** shown
  separately from the coming escape (`CaseLaw.noTimeSeparate`). -/
  noTimeForWarrant : Bool
  /-- The person arrested is "the offender", "the accused". -/
  isTheAccused : Bool := true
  deriving DecidableEq, Repr

/-- "that a felony has been committed" -/
def felonyCommitted (s : Showing) : Bool := s.committed.any Grade.isFelony

/-- Art. 14.04: "such peace officer may, without warrant, pursue and arrest the
accused." -/
def mayPursueAndArrest (s : Showing) : Bool :=
  s.arrester == .peaceOfficer && s.satisfactoryProof && s.crediblePersonRepresents &&
    felonyCommitted s && aboutToEscape s.escape && s.noTimeForWarrant && s.isTheAccused

/-- Art. 14.05: an officer arresting without a warrant "may not enter a
residence to make the arrest unless: (1) a person who resides in the residence
consents to the entry; or (2) exigent circumstances require" entry without
consent or warrant. -/
def mayEnterResidence (residentConsents exigentCircumstances : Bool) : Bool :=
  residentConsents || exigentCircumstances

/-- An arrest under art. 14.04 made by going into a residence. -/
def mayArrestInResidence (s : Showing) (residentConsents exigentCircumstances : Bool) : Bool :=
  mayPursueAndArrest s && mayEnterResidence residentConsents exigentCircumstances

/-- A witness names a burglar, who has run from the house. -/
def fledBurglar : Showing :=
  { satisfactoryProof := true, crediblePersonRepresents := true, committed := some .second,
    escape := { hasFled := true }, noTimeForWarrant := true }

#guard mayPursueAndArrest fledBurglar
#guard mayPursueAndArrest { fledBurglar with committed := some .stateJail }
#guard !mayPursueAndArrest { fledBurglar with committed := some .classA }
#guard !mayPursueAndArrest { fledBurglar with committed := none }
#guard !mayPursueAndArrest { fledBurglar with arrester := .otherPerson }
#guard !mayPursueAndArrest { fledBurglar with noTimeForWarrant := false }
#guard !mayPursueAndArrest { fledBurglar with
  escape := { movedFromPlaceToPlace := true, confrontedWithSuspicion := true } }
#guard !mayPursueAndArrest { fledBurglar with escape := { wouldFleeIfAble := true } }

/-- Facts like *West*'s: no act of the suspect. -/
private def likeWest : EscapeShowing :=
  { wouldFleeIfAble := true
    lawfulFurtherInvestigation := true
    causeObtainedInSuspectsPresence := true }

#guard mayPursueAndArrest { fledBurglar with escape := likeWest }
#guard !westCircumstances { likeWest with lawfulFurtherInvestigation := false }
#guard !westCircumstances { likeWest with causeObtainedInSuspectsPresence := false }
#guard !westCircumstances { likeWest with wouldFleeIfAble := false }
#guard aboutToEscape { wouldFleeIfAble := true, proofBeyondPoliceObservation := true }
#guard felonyCommitted fledBurglar
#guard aboutToEscape { evidencedIntentToFlee := true } && !aboutToEscape {}
#guard mayEnterResidence true false && mayEnterResidence false true
#guard !mayEnterResidence false false
#guard !mayArrestInResidence fledBurglar false false
#guard mayArrestInResidence fledBurglar false true

/-- **A misdemeanor never supports an arrest under art. 14.04.** -/
theorem misdemeanor_not_enough (s : Showing) (g : Grade) (h : s.committed = some g)
    (hg : g.isFelony = false) : mayPursueAndArrest s = false := by
  simp [mayPursueAndArrest, felonyCommitted, h, hg]

/-- **The model gives travel and confrontation no weight of their own.** That
is a property of the definition, not of the article: *Dowthitt* says neither is
enough by itself, and that discovery of pursuit is "a factor in the overall
picture". Whatever they add with other facts enters through the findings, such as
`EscapeShowing.wouldFleeIfAble`. -/
theorem travel_and_confrontation_idle (e : EscapeShowing) (a b : Bool) :
    aboutToEscape { e with movedFromPlaceToPlace := a, confrontedWithSuspicion := b } =
      aboutToEscape e := rfl

/-- **Police observation alone needs an act, or *West*.** With no flight and no
act showing an intent to flee, and *West*'s circumstances absent, what only the
officers observed does not show a coming escape. -/
theorem police_observation_needs_act (e : EscapeShowing)
    (hp : e.proofBeyondPoliceObservation = false) (hf : e.hasFled = false)
    (hi : e.evidencedIntentToFlee = false) (hw : westCircumstances e = false) :
    aboutToEscape e = false := by
  simp [aboutToEscape, hp, hf, hi, hw]

/-! ## 3. Article 59.02: forfeiture of contraband -/

/-! ### (a) and (i): what may be seized and forfeited -/

/-- Why the property is contraband, as far as (i) needs to know. Art.
59.01(2)(B)(v) is "a Class A misdemeanor under Subchapter B, Chapter 365,
Health and Safety Code, if the defendant has been previously convicted twice of
an offense under that subchapter". -/
inductive ContrabandBasis where
  | notContraband
  /-- Contraband only as defined by art. 59.01(2)(B)(v). -/
  | onlyUnderBv
  /-- Contraband under some other part of art. 59.01(2), whether or not (B)(v)
  reaches it too (`CaseLaw.litteringAndAnotherBasis`). -/
  | otherwise
  deriving DecidableEq, Repr

/-- (a): "Property that is contraband is subject to seizure and forfeiture
under this chapter", limited by (i): "The forfeiture provisions of this chapter
apply to contraband as defined by Article 59.01(2)(B)(v) of this code only in a
municipality with a population of 250,000 or more." `population` is that of the
municipality, and `none` outside one. -/
def subjectToForfeiture (basis : ContrabandBasis) (population : Option Nat) : Bool :=
  match basis with
  | .notContraband => false
  | .onlyUnderBv => population.any (250_000 ≤ ·)
  | .otherwise => true

#guard subjectToForfeiture .otherwise none
#guard !subjectToForfeiture .notContraband (some 2_000_000)
#guard subjectToForfeiture .onlyUnderBv (some 250_000)
#guard !subjectToForfeiture .onlyUnderBv (some 249_999)
#guard !subjectToForfeiture .onlyUnderBv none

/-! ### (b): replevy on bond -/

inductive PropertyKind where
  | money
  | negotiableInstrument
  | security
  /-- A digital currency, token or stablecoin. **A choice:** it is none of the
  three above (`CaseLaw.digitalAssetReplevy`). -/
  | digitalAsset
  | otherProperty
  deriving DecidableEq, Repr

inductive Claimant where
  | owner
  | interestHolder
  | neither
  deriving DecidableEq, Repr

structure Bond where
  goodAndValid : Bool := true
  sufficientSurety : Bool := true
  sum : Cents
  /-- (1): "on return of the property to the custody of the state on the day of
  hearing of the forfeiture proceedings" -/
  toReturnOnHearingDay : Bool := true
  /-- (2): "that the interest holder or owner of the property will abide by the
  decision that may be made in the cause" -/
  toAbideDecision : Bool := true
  deriving DecidableEq, Repr

structure Replevy where
  isContraband : Bool := true
  seizedUnderChapter : Bool := true
  kind : PropertyKind := .otherProperty
  /-- "property held as evidence in a criminal investigation or a pending
  criminal case" -/
  heldAsEvidence : Bool := false
  claimant : Claimant := .owner
  appraisedValue : Cents
  bond : Bond
  deriving DecidableEq, Repr

/-- (b): "other than property held as evidence in a criminal investigation or a
pending criminal case, money, a negotiable instrument, or a security" -/
def excludedFromReplevy (r : Replevy) : Bool :=
  r.heldAsEvidence || r.kind == .money || r.kind == .negotiableInstrument || r.kind == .security

/-- (b): "a good and valid bond with sufficient surety in a sum equal to the
appraised value", conditioned as (1) "and" (2) require. -/
def bondSuffices (b : Bond) (appraised : Cents) : Bool :=
  b.goodAndValid && b.sufficientSurety && b.sum == appraised && b.toReturnOnHearingDay &&
    b.toAbideDecision

/-- (b): the property "may be replevied by the owner or interest holder". -/
def mayReplevy (r : Replevy) : Bool :=
  r.isContraband && r.seizedUnderChapter && !excludedFromReplevy r && r.claimant != .neither &&
    bondSuffices r.bond r.appraisedValue

/-- (b): "The bond may be approved as to form and substance by the court after
the court gives notice of the bond to the authority holding the seized
property." -/
def courtMayApproveBond (noticeGivenToHolder : Bool) : Bool := noticeGivenToHolder

def truck : Replevy := { appraisedValue := 20_000_00, bond := { sum := 20_000_00 } }

#guard mayReplevy truck
#guard mayReplevy { truck with claimant := .interestHolder, kind := .digitalAsset }
#guard !mayReplevy { truck with kind := .money }
#guard !mayReplevy { truck with heldAsEvidence := true }
#guard !mayReplevy { truck with bond := { sum := 19_999_99 } }
#guard !mayReplevy { truck with bond := { sum := 20_000_00, toAbideDecision := false } }
#guard excludedFromReplevy { truck with kind := .security } && !excludedFromReplevy truck
#guard bondSuffices truck.bond truck.appraisedValue
#guard courtMayApproveBond true && !courtMayApproveBond false

/-- **Money is never replevied**, whatever the bond. -/
theorem money_not_replevied (r : Replevy) (h : r.kind = .money) : mayReplevy r = false := by
  simp [mayReplevy, excludedFromReplevy, h]

/-! ### (c): the innocent owner or interest holder -/

/-- The facts the owner or interest holder proves "by a preponderance of the
evidence". -/
structure InnocentOwnerClaim where
  realProperty : Bool := false
  /-- The day the interest was acquired. -/
  acquired : Day
  /-- The day it was perfected. -/
  perfected : Day
  /-- The last day of "the act or omission giving rise to forfeiture". -/
  actEnds : Day
  /-- The day the property was seized. -/
  seized : Day
  /-- The day "a lis pendens notice was filed under Article 59.04(g)", if one
  was. -/
  lisPendens : Option Day := none
  /-- The first day he knew of the act or omission or that it was likely to
  occur. -/
  knewFrom : Option Day := none
  /-- The first day he should reasonably have known either. -/
  shouldHaveKnownFrom : Option Day := none
  /-- (2)(A): "was, at the time that the interest in the property was acquired,
  an owner or interest holder for value" -/
  forValue : Bool := false
  /-- (2)(B): had "reasonable cause to believe that the property was
  contraband" -/
  reasonableCause : Bool := false
  /-- (2)(B): did "purposefully avoid learning that the property was
  contraband" -/
  avoidedLearning : Bool := false
  deriving DecidableEq, Repr

/-- The time knowledge is tested in (1): "at or before the time of acquiring
and perfecting the interest or, if the property is real property, at or before
the time of acquiring the ownership interest, security interest, or lien
interest". -/
def knowledgeTime (c : InnocentOwnerClaim) : Day :=
  if c.realProperty then c.acquired else c.acquired.later c.perfected

/-- (1): "did not know or should not reasonably have known of the act or
omission giving rise to the forfeiture or that it was likely to occur at or
before" time `t`. **A choice:** both are required, that he neither knew nor
should have known (`CaseLaw.knowledgeOr`). -/
def unaware (c : InnocentOwnerClaim) (t : Day) : Bool :=
  !c.knewFrom.any (· ≤ t) && !c.shouldHaveKnownFrom.any (· ≤ t)

/-- (c)(1): acquired and perfected "before or during the act or omission", or,
for real property, acquired "before a lis pendens notice was filed", in either
case without the knowledge. With no notice filed the acquisition is before
it. -/
def c1 (c : InnocentOwnerClaim) : Bool :=
  (decide (c.acquired.later c.perfected ≤ c.actEnds) ||
      (c.realProperty && c.lisPendens.all (c.acquired < ·))) &&
    unaware c (knowledgeTime c)

/-- (c)(2): acquired and perfected "after the act or omission giving rise to
the forfeiture, but before the seizure of the property", "and only if" (A) and
(B). **A choice:** both the acquiring and the perfecting come after the act
(`CaseLaw.perfectedAfterTheAct`). -/
def c2 (c : InnocentOwnerClaim) : Bool :=
  decide (c.actEnds < c.acquired.earlier c.perfected) &&
    decide (c.acquired.later c.perfected < c.seized) &&
    c.forValue && !c.reasonableCause && !c.avoidedLearning

/-- (c): the interest "may not be forfeited" if (1) "or" (2) is proved. -/
def protectedByC (c : InnocentOwnerClaim) : Bool := c1 c || c2 c

/-- A lien taken and perfected a year before the act. -/
def oldLien : InnocentOwnerClaim :=
  { acquired := date 2024 1 5, perfected := date 2024 1 10, actEnds := date 2025 3 1,
    seized := date 2025 3 2 }

#guard c1 oldLien && protectedByC oldLien
#guard knowledgeTime oldLien == date 2024 1 10
#guard !c1 { oldLien with knewFrom := some (date 2024 1 10) }
#guard c1 { oldLien with knewFrom := some (date 2024 1 11) }
#guard !c1 { oldLien with shouldHaveKnownFrom := some (date 2023 12 1) }
#guard unaware oldLien (date 2024 1 10)
#guard c1 { oldLien with acquired := date 2025 3 1, perfected := date 2025 3 1 }

/-- Bought after the act and before the seizure, for value. -/
def laterBuyer : InnocentOwnerClaim :=
  { acquired := date 2025 3 5, perfected := date 2025 3 5, actEnds := date 2025 3 1,
    seized := date 2025 3 9, forValue := true }

#guard !c1 laterBuyer && c2 laterBuyer && protectedByC laterBuyer
#guard !c2 { laterBuyer with forValue := false }
#guard !c2 { laterBuyer with reasonableCause := true }
#guard !c2 { laterBuyer with avoidedLearning := true }
#guard !c2 { laterBuyer with seized := date 2025 3 5 }

/-- **Acquired before the act and perfected after it**, an interest in
personal property fits neither (1) nor (2), however innocent its holder. -/
theorem late_perfection_unprotected (c : InnocentOwnerClaim) (h₁ : c.realProperty = false)
    (h₂ : c.acquired ≤ c.actEnds) (h₃ : c.actEnds < c.perfected) :
    protectedByC c = false := by
  have e₁ : ¬ c.acquired.later c.perfected ≤ c.actEnds := by
    simp only [Day.le_def, Day.lt_def, Day.later_n] at *; omega
  have e₂ : ¬ c.actEnds < c.acquired.earlier c.perfected := by
    simp only [Day.le_def, Day.lt_def, Day.earlier_n] at *; omega
  simp [protectedByC, c1, c2, h₁, e₁, e₂]

/-- **Real property acquired before the lis pendens needs no value**, even if
acquired after the act, when its holder was unaware. -/
theorem real_before_lis_pendens (c : InnocentOwnerClaim) (h₁ : c.realProperty = true)
    (h₂ : c.lisPendens.all (c.acquired < ·) = true) (h₃ : unaware c c.acquired = true) :
    protectedByC c = true := by
  simp [protectedByC, c1, knowledgeTime, h₁, h₂, h₃]

/-! ### (d): rights while the proceeding is pending -/

/-- (d): if "property is seized from the possession of an owner or interest
holder who asserts an ownership interest, security interest, or lien interest
in the property under applicable law", his "rights remain in effect during the
pendency of proceedings under this chapter as if possession of the property had
remained" with him. -/
def rightsRemainInEffect (seizedFromHisPossession ownerOrInterestHolder assertsInterest : Bool) :
    Bool :=
  seizedFromHisPossession && ownerOrInterestHolder && assertsInterest

#guard rightsRemainInEffect true true true
#guard !rightsRemainInEffect false true true && !rightsRemainInEffect true true false

/-! ### (e): orders preserving the property's value -/

structure Preservation where
  /-- "On motion by any party or on the motion of the court" -/
  motion : Bool
  /-- Notice under art. 59.04 "to all known owners and interest holders" -/
  allKnownNoticed : Bool
  /-- "after a hearing on the matter" -/
  heard : Bool
  /-- "until a final disposition of the property is made" -/
  finallyDisposed : Bool := false
  /-- A sale "is the only method by which the value of the property may be
  preserved until final disposition". -/
  saleOnlyMethod : Bool := false
  deriving DecidableEq, Repr

/-- (e): "the court may make appropriate orders to preserve and maintain the
value of the property". -/
def mayOrderPreservation (p : Preservation) : Bool :=
  p.motion && p.allKnownNoticed && p.heard && !p.finallyDisposed

/-- (e): "including the sale of the property if that is the only method". -/
def mayOrderSale (p : Preservation) : Bool := mayOrderPreservation p && p.saleOnlyMethod

def noticed : Preservation := { motion := true, allKnownNoticed := true, heard := true }

#guard mayOrderPreservation noticed && !mayOrderSale noticed
#guard mayOrderSale { noticed with saleOnlyMethod := true }
#guard !mayOrderPreservation { noticed with allKnownNoticed := false }

/-! ### (f): property seized by the Department of Criminal Justice -/

inductive Recipient where
  | state
  | departmentOfCriminalJustice
  deriving DecidableEq, Repr

/-- (f): contraband "seized by the Texas Department of Criminal Justice shall
be forfeited to the department under the same rules and conditions as for other
forfeitures". Other property goes "to the state" (art. 59.05(e)). -/
def recipient (seizedByDepartment : Bool) : Recipient :=
  if seizedByDepartment then .departmentOfCriminalJustice else .state

#guard recipient true == .departmentOfCriminalJustice && recipient false == .state

/-! ### (g): title insurance -/

/-- (g): an insured "may not assert a claim or cause of action on or because of
the policy" if it "is based on forfeiture under this chapter and, at or before
the time of acquiring" the real property, security interest or lien interest,
"the insured knew or reasonably should have known of the act or omission giving
rise to the forfeiture or that the act or omission was likely to occur". -/
def titleClaimBarred (basedOnForfeiture : Bool) (knewFrom shouldHaveKnownFrom : Option Day)
    (acquired : Day) : Bool :=
  basedOnForfeiture && (knewFrom.any (· ≤ acquired) || shouldHaveKnownFrom.any (· ≤ acquired))

#guard titleClaimBarred true (some (date 2025 1 1)) none (date 2025 1 1)
#guard !titleClaimBarred true (some (date 2025 1 2)) none (date 2025 1 1)
#guard !titleClaimBarred false (some (date 2024 1 1)) none (date 2025 1 1)

/-- **The tests of (c)(1) and (g) meet** for real property: an insured unaware
when he acquired it is not barred from claiming on the policy, and one who was
aware is. -/
theorem title_meets_innocence (c : InnocentOwnerClaim) :
    titleClaimBarred true c.knewFrom c.shouldHaveKnownFrom c.acquired = !unaware c c.acquired := by
  simp [titleClaimBarred, unaware, Bool.not_and]

/-! ### (h): stolen or unconsented-to contraband -/

/-- The facts the owner or interest holder proves "at the forfeiture hearing"
"by a preponderance of the evidence". -/
structure StolenClaim where
  /-- "a party to the offense giving rise to the forfeiture" -/
  partyToOffense : Bool := false
  /-- (A): "was stolen from the owner or interest holder before being used in
  the commission of the offense" -/
  stolenBeforeUse : Bool := false
  /-- (B)(i): purchased with "money stolen from the owner or interest holder" -/
  boughtWithStolenMoney : Bool := false
  /-- (B)(ii): purchased with "proceeds from the sale of property stolen from
  the owner or interest holder" -/
  boughtWithStolenPropertyProceeds : Bool := false
  /-- (C): "was used or intended to be used without the effective consent of the
  owner or interest holder in the commission of the offense" -/
  usedWithoutEffectiveConsent : Bool := false
  deriving DecidableEq, Repr

/-- The contraband is described by (1)(A), (B) or (C). -/
def describedByH1 (s : StolenClaim) : Bool :=
  s.stolenBeforeUse || s.boughtWithStolenMoney || s.boughtWithStolenPropertyProceeds ||
    s.usedWithoutEffectiveConsent

/-- (h)(1): the interest "may not be forfeited" if he "was not a party to the
offense" and the contraband is so described. -/
def protectedByH (s : StolenClaim) : Bool := !s.partyToOffense && describedByH1 s

/-- (h)(2): the state's attorney "shall notify the owner or interest holder as
provided by Article 59.04" given "a reasonable belief" that the property is
described by (1) "and" "a reasonable belief as to the identity of the rightful
owner or interest holder". -/
def mustNotify (believesDescribed believesIdentity : Bool) : Bool :=
  believesDescribed && believesIdentity

/-- (h)(3): the state's attorney "is not liable in an action for damages
resulting from an act or omission in the performance of the duties imposed by
Subdivision (2)". -/
def immuneFromDamages (inPerformanceOfH2Duties : Bool) : Bool := inPerformanceOfH2Duties

/-- Ways of complaining that the notice was not given. -/
inductive Remedy where
  | motionForNewTrial
  | billOfReview
  | actionForDamages
  | otherRemedy
  deriving DecidableEq, Repr

/-- (h)(4): "The exclusive remedy for failure" to give the notice "is
submission of that failure as a ground for new trial in a motion for new trial
or bill of review." -/
def remedyForNoNotice (r : Remedy) : Bool := r == .motionForNewTrial || r == .billOfReview

#guard protectedByH { stolenBeforeUse := true }
#guard protectedByH { boughtWithStolenMoney := true }
#guard protectedByH { boughtWithStolenPropertyProceeds := true }
#guard protectedByH { usedWithoutEffectiveConsent := true }
#guard !protectedByH { stolenBeforeUse := true, partyToOffense := true }
#guard !protectedByH {} && !describedByH1 {}
#guard mustNotify true true && !mustNotify true false && !mustNotify false true
#guard immuneFromDamages true && !immuneFromDamages false
#guard remedyForNoNotice .billOfReview && remedyForNoNotice .motionForNewTrial &&
  !remedyForNoNotice .actionForDamages

/-! ## 4. Article 59.05: the forfeiture hearing -/

/-! ### (a) and (b): a civil case -/

inductive RuleBody where
  | civil
  | criminal
  deriving DecidableEq, Repr

/-- (a): "All parties must comply with the rules of pleading as required in
civil suits." -/
def pleadingRules : RuleBody := .civil

/-- (b): all cases "shall proceed to trial in the same manner as in other civil
cases". -/
def trialManner : RuleBody := .civil

#guard pleadingRules == .civil && trialManner == .civil

/-- (b): "The state has the burden of proving by a preponderance of the
evidence that property is subject to forfeiture." The finding is whether the
state carried that burden; the lawfulness of the seizure is not asked
(`CaseLaw.seizureLawfulness`). -/
def stateCarriesBurden (provedByPreponderance : Bool) (basis : ContrabandBasis)
    (population : Option Nat) : Bool :=
  provedByPreponderance && subjectToForfeiture basis population

#guard stateCarriesBurden true .otherwise none && !stateCarriesBurden false .otherwise none

/-! ### (c): family violence -/

structure FamilyViolenceClaim where
  /-- The claimant is "the spouse of a person whose acts gave rise to the
  seizure". -/
  spouseOfActor : Bool
  /-- The property is "property belonging to the spouse"
  (`CaseLaw.familyViolenceReach`). -/
  belongsToSpouse : Bool
  /-- The acts gave rise "to the seizure of community property". -/
  communityPropertySeized : Bool
  /-- "an act of family violence, as defined by Section 71.004, Family Code" -/
  familyViolence : Bool
  /-- "because of" it "the spouse was unable to prevent the act giving rise to
  the seizure". -/
  unableToPreventBecauseOfIt : Bool
  deriving DecidableEq, Repr

/-- (c): the "affirmative defense to forfeiture". -/
def familyViolenceDefense (f : FamilyViolenceClaim) : Bool :=
  f.spouseOfActor && f.belongsToSpouse && f.communityPropertySeized && f.familyViolence &&
    f.unableToPreventBecauseOfIt

def batteredSpouse : FamilyViolenceClaim :=
  { spouseOfActor := true, belongsToSpouse := true, communityPropertySeized := true,
    familyViolence := true, unableToPreventBecauseOfIt := true }

#guard familyViolenceDefense batteredSpouse
#guard !familyViolenceDefense { batteredSpouse with communityPropertySeized := false }
#guard !familyViolenceDefense { batteredSpouse with unableToPreventBecauseOfIt := false }

/-! ### (d): no conviction needed; the effect of an acquittal -/

/-- What became of the underlying offense. -/
inductive Disposition where
  | finalConviction
  | noFinalConviction
  | dismissed
  | acquitted
  deriving DecidableEq, Repr

/-- (d): "A final conviction for an underlying offense is not a requirement for
forfeiture under this chapter." -/
def convictionRequired : Bool := false

/-- (d): the owner or interest holder "may present evidence of a dismissal or
acquittal of an underlying offense". -/
def mayPresentDisposition (d : Disposition) : Bool := d == .dismissed || d == .acquitted

/-- (d): "evidence of an acquittal raises a presumption that the property or
interest that is the subject of the hearing is nonforfeitable." A dismissal
raises none. -/
def presumedNonforfeitable (d : Disposition) : Bool := d == .acquitted

/-- (d): the presumption "can be rebutted by evidence that the owner or
interest holder knew or should have known that the property was contraband."
**A choice:** nothing else rebuts it (`CaseLaw.otherRebuttal`).
`knowledgeShown` is that the evidence persuades. -/
def presumptionStands (d : Disposition) (knowledgeShown : Bool) : Bool :=
  presumedNonforfeitable d && !knowledgeShown

#guard !convictionRequired
#guard mayPresentDisposition .dismissed && mayPresentDisposition .acquitted &&
  !mayPresentDisposition .finalConviction
#guard presumedNonforfeitable .acquitted && !presumedNonforfeitable .dismissed
#guard presumptionStands .acquitted false && !presumptionStands .acquitted true
#guard !presumptionStands .dismissed false

/-! ### Whether an interest may be forfeited -/

/-- One claimant's interest at the hearing, with the bars of arts. 59.02(c),
(h) and 59.05(c), (d). -/
structure Hearing where
  basis : ContrabandBasis := .otherwise
  population : Option Nat := none
  /-- The state proved its case "by a preponderance of the evidence". -/
  stateProved : Bool
  innocent : Option InnocentOwnerClaim := none
  stolen : Option StolenClaim := none
  violence : Option FamilyViolenceClaim := none
  disposition : Disposition := .noFinalConviction
  /-- Evidence that the claimant "knew or should have known that the property
  was contraband". -/
  knowledgeShown : Bool := false
  deriving DecidableEq, Repr

def interestForfeitable (h : Hearing) : Bool :=
  stateCarriesBurden h.stateProved h.basis h.population && !h.innocent.any protectedByC &&
    !h.stolen.any protectedByH && !h.violence.any familyViolenceDefense &&
    !presumptionStands h.disposition h.knowledgeShown

def proved : Hearing := { stateProved := true }

#guard interestForfeitable proved
#guard !interestForfeitable { proved with stateProved := false }
#guard !interestForfeitable { proved with innocent := some oldLien }
#guard !interestForfeitable { proved with stolen := some { stolenBeforeUse := true } }
#guard !interestForfeitable { proved with violence := some batteredSpouse }
#guard !interestForfeitable { proved with disposition := .acquitted }
#guard interestForfeitable { proved with disposition := .acquitted, knowledgeShown := true }

/-- **A conviction, none, and a dismissal come out alike.** -/
theorem no_conviction_needed (h : Hearing) :
    interestForfeitable { h with disposition := .finalConviction } =
        interestForfeitable { h with disposition := .noFinalConviction } ∧
      interestForfeitable { h with disposition := .dismissed } =
        interestForfeitable { h with disposition := .noFinalConviction } :=
  ⟨rfl, rfl⟩

/-- **Nothing is forfeited unless the state carries its burden**, whatever the
claimant shows or fails to show. -/
theorem state_must_prove (h : Hearing) (hs : h.stateProved = false) :
    interestForfeitable h = false := by
  simp [interestForfeitable, stateCarriesBurden, hs]

/-! ### (e): the order -/

/-- (e): "It is the intention of the legislature that asset forfeiture is
remedial in nature and not a form of punishment." -/
def intendedAsPunishment : Bool := false

inductive Order where
  /-- The court does not find the property subject to forfeiture: (e) orders
  nothing. -/
  | notForfeited
  /-- "released to the interest holder" -/
  | releaseToInterestHolder
  /-- "forfeit the property to the state, with the attorney representing the
  state as the agent for the state" -/
  | forfeitToState
  /-- Forfeited, "making necessary orders to protect the nonforfeitable interest
  of the interest holder". -/
  | forfeitProtectingInterest
  deriving DecidableEq, Repr

/-- The nonforfeitable interest of an "interest holder" (not of an owner:
`CaseLaw.protectedOwnerOrder`). -/
structure NonforfeitableInterest where
  value : Cents
  /-- The court finds `value` "substantially equal to the present value". -/
  substantiallyEqual : Bool := false
  deriving DecidableEq, Repr

/-- (e): release when the interest is "greater than or substantially equal to
the present value of the property"; otherwise forfeit, protecting it. **A
choice:** an amount that is neither is "substantially less"
(`CaseLaw.betweenEqualAndLess`). -/
def order (subject : Bool) (interest : Option NonforfeitableInterest) (presentValue : Cents) :
    Order :=
  if !subject then .notForfeited else
  match interest with
  | none => .forfeitToState
  | some i =>
    if presentValue ≤ i.value || i.substantiallyEqual then .releaseToInterestHolder
    else .forfeitProtectingInterest

#guard order true none 10_000_00 == .forfeitToState
#guard order true (some { value := 10_000_00 }) 10_000_00 == .releaseToInterestHolder
#guard order true (some { value := 12_000_00 }) 10_000_00 == .releaseToInterestHolder
#guard order true (some { value := 9_900_00, substantiallyEqual := true }) 10_000_00
  == .releaseToInterestHolder
#guard order true (some { value := 4_000_00 }) 10_000_00 == .forfeitProtectingInterest
#guard order false (some { value := 4_000_00 }) 10_000_00 == .notForfeited
#guard !intendedAsPunishment

/-- **A lien at least the property's value always releases it.** -/
theorem underwater_released (i : NonforfeitableInterest) (v : Cents) (h : v ≤ i.value) :
    order true (some i) v = .releaseToInterestHolder := by
  simp [order, h]

/-! ### (f): the clerk's costs -/

/-- (f): "On forfeiture to the state of an amount greater than $2,500, the
clerk" is "entitled to court costs in that proceeding as in other civil
proceedings unless the forfeiture violates federal requirements for
multijurisdictional task force cases authorized under Chapter 362, Local
Government Code." They are collected under art. 59.06(a) and (c). -/
def clerkGetsCosts (forfeited : Cents) (violatesTaskForceRequirements : Bool) : Bool :=
  decide (2_500_00 < forfeited) && !violatesTaskForceRequirements

#guard !clerkGetsCosts 2_500_00 false
#guard clerkGetsCosts 2_500_01 false
#guard !clerkGetsCosts 1_000_000_00 true

/-! ### (g): seizure at a federal checkpoint -/

structure Forum where
  /-- (1): "the county in which the seizure occurred" -/
  isCountyOfSeizure : Bool := false
  /-- (2): the county is "adjacent to the county in which the seizure
  occurred". -/
  adjacent : Bool := false
  /-- "both counties are in the same judicial district" -/
  sameDistrict : Bool := false
  /-- "with the consent of the owner, operator, or agent in charge of the
  property" -/
  consent : Bool := false
  deriving DecidableEq, Repr

/-- (g): may the notice be filed and the proceeding held there under this
subsection? It speaks only to property "seized at a federal checkpoint". -/
def checkpointForum (atFederalCheckpoint : Bool) (f : Forum) : Bool :=
  atFederalCheckpoint && (f.isCountyOfSeizure || (f.consent && f.adjacent && f.sameDistrict))

#guard checkpointForum true { isCountyOfSeizure := true }
#guard checkpointForum true { adjacent := true, sameDistrict := true, consent := true }
#guard !checkpointForum true { adjacent := true, sameDistrict := true }
#guard !checkpointForum true { adjacent := true, consent := true }
#guard !checkpointForum false { isCountyOfSeizure := true }

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.CR, "14.01"), (.CR, "14.04"), (.CR, "14.05"), (.CR, "15.22"), (.CR, "59.01"),
   (.CR, "59.02"), (.CR, "59.04"), (.CR, "59.05"), (.CR, "59.06"), (.FA, "71.004")]

#guard citesExist cites

/-! ## Questions for case law -/

namespace CaseLaw

/-- `isArrested`. -/
def fullCustodyRequired : OpenQuestion where
  sections := [(.CR, "15.22")]
  question := "Is a person arrested under art. 15.22 only by a full custodial arrest, or can a \
    lesser restriction on his liberty be an arrest?"
  assumed := "A lesser restraint can be: actual restraint suffices without custody (`isArrested`)."

def fullCustodyRequired_ruling : Ruling fullCustodyRequired where
  citation := "Azeez v. State, 248 S.W.3d 182, 191 (Tex. Crim. App. 2008)"
  opinion := 1382375
  court := .highest
  words := "We have construed this provision to mean that, at least as a matter of state law, a \
    restriction upon personal liberty that amounts to less than \"full custodial arrest\" may \
    nevertheless constitute an \"arrest.\""
  holding := "A restriction on liberty short of full custodial arrest may be an arrest."
  changed := false
  currency := "Art. 15.22 has not been amended since 1965."

/-- `Encounter.onlyInvestigativeDetention`. -/
def investigativeDetention : OpenQuestion where
  sections := [(.CR, "15.22")]
  question := "A temporary detention to investigate restrains a person. Has he then been \
    \"actually placed under restraint\" and so arrested?"
  assumed := "No: a detention only to investigate is not an arrest (`isArrested`)."

def investigativeDetention_ruling : Ruling investigativeDetention where
  citation := "State v. Sheppard, 271 S.W.3d 281, 290-91 (Tex. Crim. App. 2008)"
  opinion := 1764910
  court := .highest
  words := "The trial judge was mistaken in his belief that a temporary investigative detention equals \
    an arrest under federal or Texas search and seizure law"
  holding := "For search-and-seizure purposes, a temporary detention to investigate is not an arrest, \
    although it restrains the person. The Court did not draw that line from the words of art. \
    15.22; quoting Professor Dix, it said the article is of no help in telling a detention \
    from an arrest."
  changed := false
  currency := "Art. 15.22 is unchanged since 1965."

/-- `EscapeShowing.wouldFleeIfAble`. -/
def overtActRequired : OpenQuestion where
  sections := [(.CR, "14.04")]
  question := "Must the suspect do something showing an intent to flee before he is \"about to \
    escape\"?"
  assumed := "Where the proof of escape is only what officers observed, yes, unless West's \
    narrow circumstances are present: a lawful further investigation, probable cause completed \
    in the suspect's presence, and a reasonable belief that he would flee if able \
    (`aboutToEscape`, `westCircumstances`)."

def overtActRequired_ruling : Ruling overtActRequired where
  citation := "Dowthitt v. State, 931 S.W.2d 244, 259-60 (Tex. Crim. App. 1996)"
  opinion := 1777832
  court := .highest
  words := "When the proof of imminent escape consists solely of observations by law \
    enforcement personnel, we have generally required that those observations include evidence \
    of some act by the suspect tending to show an intent to escape."
  holding := "Generally yes, where the proof is only police observation. The want of an act was \
    excused in West v. State, 720 S.W.2d 511 (a plurality, which Dowthitt applies): officers \
    investigating lawfully, probable cause obtained in the suspect's presence, and a \
    reasonable belief that he would flee if able; circumstances that negate it count too."
  changed := true
  currency := "Art. 14.04 has not been amended since 1965."

/-- `EscapeShowing.proofBeyondPoliceObservation`. -/
def actWhereOtherProof : OpenQuestion where
  sections := [(.CR, "14.04")]
  question := "Where the proof of escape is not solely what officers observed, must there still \
    be an act of the suspect showing an intent to flee?"
  assumed := "No: a reasonable belief that he would flee if given the opportunity is enough \
    (`aboutToEscape`)."

theorem actWhereOtherProof_settled : Settled actWhereOtherProof := sorry

/-- `EscapeShowing.confrontedWithSuspicion`. -/
def confrontationEnough : OpenQuestion where
  sections := [(.CR, "14.04")]
  question := "Is a suspect \"about to escape\" once the police have confronted him with their \
    suspicions?"
  assumed := "Not for that reason alone (`aboutToEscape`)."

def confrontationEnough_ruling : Ruling confrontationEnough where
  citation := "Dowthitt v. State, 931 S.W.2d 244, 259 (Tex. Crim. App. 1996)"
  opinion := 1777832
  court := .highest
  words := "the escape requirement is not met merely because the police confront the suspect with \
    their suspicions."
  holding := "Confrontation alone is not satisfactory proof that the suspect is about to escape."
  changed := false
  currency := "Art. 14.04 has not been amended since 1965."

/-- `Showing.noTimeForWarrant`. -/
def noTimeSeparate : OpenQuestion where
  sections := [(.CR, "14.04")]
  question := "Must it be shown that there was no time to procure a warrant, or does that follow \
    from the offender's being about to escape?"
  assumed := "It must be shown as well (`mayPursueAndArrest`)."

theorem noTimeSeparate_settled : Settled noTimeSeparate := sorry

/-- `Showing.crediblePersonRepresents`. -/
def officerOwnObservation : OpenQuestion where
  sections := [(.CR, "14.04")]
  question := "May the officer's own observation take the place of \"the representation of a \
    credible person\"?"
  assumed := "No: a credible person's representation is required, though what shows the coming \
    escape may also be what the officer sees (`mayPursueAndArrest`)."

theorem officerOwnObservation_settled : Settled officerOwnObservation := sorry

/-- `unaware`. -/
def knowledgeOr : OpenQuestion where
  sections := [(.CR, "59.02")]
  question := "Art. 59.02(c)(1) says the holder \"did not know or should not reasonably have \
    known\". Is it enough to prove one of the two?"
  assumed := "No: he must neither have known nor reasonably have been bound to know (`unaware`)."

theorem knowledgeOr_settled : Settled knowledgeOr := sorry

/-- `late_perfection_unprotected`. -/
def perfectedAfterTheAct : OpenQuestion where
  sections := [(.CR, "59.02")]
  question := "Is an interest in personal property acquired before the act or omission but \
    perfected after it protected under art. 59.02(c)(1) or (2)?"
  assumed := "No: (1) needs both done by the end of the act and (2) needs both done after it \
    (`c1`, `c2`)."

theorem perfectedAfterTheAct_settled : Settled perfectedAfterTheAct := sorry

/-- `ContrabandBasis.otherwise`. -/
def litteringAndAnotherBasis : OpenQuestion where
  sections := [(.CR, "59.02"), (.CR, "59.01")]
  question := "Does the population limit of art. 59.02(i) reach property that is contraband under \
    art. 59.01(2)(B)(v) and under another provision as well?"
  assumed := "No: the other basis is not limited (`subjectToForfeiture`)."

theorem litteringAndAnotherBasis_settled : Settled litteringAndAnotherBasis := sorry

/-- `PropertyKind.digitalAsset`. -/
def digitalAssetReplevy : OpenQuestion where
  sections := [(.CR, "59.02")]
  question := "May a seized digital currency, token or stablecoin be replevied, or is it \"money, \
    a negotiable instrument, or a security\"?"
  assumed := "It may: it is none of the three (`excludedFromReplevy`)."

theorem digitalAssetReplevy_settled : Settled digitalAssetReplevy := sorry

/-- `stateCarriesBurden`. -/
def seizureLawfulness : OpenQuestion where
  sections := [(.CR, "59.02"), (.CR, "59.05")]
  question := "Does an unlawful seizure keep contraband from being forfeited?"
  assumed := "No: arts. 59.02(a) and 59.05(b) ask only that the property be shown to be subject \
    to forfeiture (`stateCarriesBurden`)."

def seizureLawfulness_ruling : Ruling seizureLawfulness where
  citation := "State v. One (1) 2004 Lincoln Navigator, 494 S.W.3d 690 (Tex. 2016)"
  opinion := 9824158
  court := .highest
  words := "we hold that Chapter 59 neither provides for exclusion of illegally obtained evidence nor \
    requires the state to prove lawful seizure as a prerequisite to commencing a forfeiture \
    proceeding. In addition to complying with the procedural requirements of article 59.04, \
    the state's only burden is proving by a preponderance of the evidence that the property is \
    subject to forfeiture, which includes proving probable cause as we have defined that term \
    in the civil-forfeiture context."
  holding := "No. Chapter 59 neither excludes illegally obtained evidence nor requires the State to \
    prove a lawful seizure before it begins a forfeiture. Besides following art. 59.04, the \
    State need only prove by a preponderance that the property is subject to forfeiture, which \
    includes probable cause as defined in civil-forfeiture cases."
  changed := false
  currency := "Arts. 59.02 (last 2009) and 59.05 (last 2003) are unchanged since the opinion. Arts. 59.03 \
    and 59.04 were amended in 2025 (ch. 1063); the holding on lawful seizure and the State's \
    burden rests mainly on art. 59.05(b)."

/-- `familyViolenceDefense`. -/
def familyViolenceReach : OpenQuestion where
  sections := [(.CR, "59.05")]
  question := "Does the family violence defense of art. 59.05(c) protect all property belonging \
    to the spouse, or only community property?"
  assumed := "Whatever belongs to the spouse, where the acts gave rise to a seizure of community \
    property (`familyViolenceDefense`)."

theorem familyViolenceReach_settled : Settled familyViolenceReach := sorry

/-- `presumptionStands`. -/
def otherRebuttal : OpenQuestion where
  sections := [(.CR, "59.05")]
  question := "May the presumption an acquittal raises under art. 59.05(d) be rebutted by \
    anything but evidence that the holder knew or should have known the property was contraband?"
  assumed := "No: the text names that evidence only (`presumptionStands`)."

theorem otherRebuttal_settled : Settled otherRebuttal := sorry

/-- `NonforfeitableInterest`. -/
def protectedOwnerOrder : OpenQuestion where
  sections := [(.CR, "59.05"), (.CR, "59.02")]
  question := "Art. 59.05(e) speaks of the nonforfeitable interest of an \"interest holder\". \
    Does its release or protective order serve an owner whose part interest art. 59.02 saves?"
  assumed := "No: (e)'s orders are for interest holders; the owner's interest is simply not \
    forfeitable (`order`, `interestForfeitable`)."

theorem protectedOwnerOrder_settled : Settled protectedOwnerOrder := sorry

/-- `order`. -/
def betweenEqualAndLess : OpenQuestion where
  sections := [(.CR, "59.05")]
  question := "What is ordered when the interest is below the property's value but neither \
    \"substantially equal\" to it nor \"substantially less\"?"
  assumed := "It is treated as substantially less: forfeit and protect the interest (`order`)."

theorem betweenEqualAndLess_settled : Settled betweenEqualAndLess := sorry

end CaseLaw

end TxLaw.Rules.CR.ArrestAndContrabandForfeiture
