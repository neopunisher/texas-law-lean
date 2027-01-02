import TxLaw.Rules.Core

/-!
# Penal Code §§ 71.01, 38.10, 32.46, 12.45 and 36.02: combinations and gangs, bail
jumping, securing execution of a document, admitting an unadjudicated offense,
bribery

With § 71.03(4), on a change in a combination, and §§ 32.02 and 32.03, on value
and aggregation.

From the official text as downloaded (current through the 89th Legislature, 2nd
Called Session, 2025).

**Modelled.**
* § 71.01(a)–(e): "combination", "conspires to commit", "profits", "criminal
  street gang" and "foreign terrorist organization"; and § 71.03(4).
* § 38.10(a)–(f): bail jumping and failure to appear, its two defenses and three
  grades, and the Transportation Code exception *Azeez* reads in.
* § 32.46(a)–(e): both ways of committing the offense, the value ladder, the
  increase, "deception" (§ 31.01(1)), "document", "effective consent" and the
  Attorney General's concurrent jurisdiction.
* § 32.02(a)–(d): the value of property, a service or a document, the deemed
  value and the deduction; § 32.03: aggregating amounts obtained.
* § 12.45(a)–(c): admitting an unadjudicated offense, and the bar that follows.
* § 36.02(a)–(e): bribery, with "benefit" (§ 36.01(3)) and "political
  contribution" (Election Code § 251.001).

**Dates and older texts.**
* § 71.01(e) is new with S.B. 1900 (88th Leg.), which applies only where no
  element of the offense occurred before September 1, 2023 (§§ 24, 25).
* § 32.46(a) was rewritten by S.B. 109 (87th Leg.): "by deception" became
  "without that person's effective consent", and (d)(3) was added. The old
  words govern an offense if any element occurred before September 1, 2021
  (§§ 8, 9). Both texts are here (`Text3246`).
* The present value ladder is from H.B. 1396 (84th Leg.) and reaches an offense
  with no element before September 1, 2015 (§§ 30, 31). Earlier offenses are not
  graded here (`offenses3246` answers `none`).
* H.B. 1396 also amended § 32.02, so the same day governs it.
* §§ 12.45, 32.03, 36.02, 38.10 and 71.03 were last amended effective September
  1, 1994.

**Not modelled.** The offenses and punishments of §§ 71.02–71.028, § 71.03(1)–(3)
and the defense of § 71.05; whether a release was
lawful and what "custody" is (§ 38.01(1): a finding); punishment ranges (see
`TxLaw.Rules.Core`); who bears which burden on a defense or exception (§§ 2.02,
2.03: a defense or exception here is one the State has not disproved); § 32.46
value ladders before 2015 and § 12.46 and other enhancements; whether a person
is a "public servant" (§ 1.07(a)(41)) or "party official" (§ 36.01(2)), given as
the capacity in which the discretion would be used; what is reported "in
accordance with Chapter 305, Government Code"; and the gift offenses of
§§ 36.08–36.10, whose exceptions in § 36.10 do not reach bribery.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.CombinationsBailJumpingAndDocuments

/-! ## 1. § 71.01: definitions "In this chapter" -/

/-! ### (a) Combination -/

/-- One person said to belong to a combination. -/
structure Participant where
  /-- "collaborate in carrying on criminal activities" -/
  collaborates : Bool := true
  /-- Intends to work with the others "in a continuing course of criminal
  activities" (*Nguyen*, as quoted in *Hart*: `CaseLaw.continuingCourse_ruling`). -/
  continuingCourse : Bool := true
  /-- (a)(1): knows the others' identities. -/
  knowsOthers : Bool := true
  /-- (a)(2): joined or left while the combination went on. -/
  membershipChanged : Bool := false
  /-- (a)(3): stands "in a wholesaler-retailer or other arm's-length
  relationship in illicit distribution operations". -/
  armsLength : Bool := false
  deriving DecidableEq, Repr

def Participant.counts (p : Participant) : Bool := p.collaborates && p.continuingCourse

/-- § 71.01(a): "three or more persons who collaborate in carrying on criminal
activities, although: (1) participants may not know each other's identity; (2)
membership in the combination may change from time to time; and (3)
participants may stand in a wholesaler-retailer or other arm's-length
relationship in illicit distribution operations." `ps` is those who collaborate
at one time.

**A choice:** the three are counted at one time, not added up over the life of
the group: § 71.03(4) speaks of "the initial combination of three or more
persons" being formed, after which its number may change
(`CaseLaw.threeAtOnce`). -/
def isCombination (ps : List Participant) : Bool := 3 ≤ (ps.filter Participant.counts).length

def dealer : Participant := {}

#guard isCombination [dealer, dealer, dealer]
#guard !isCombination [dealer, dealer]
#guard isCombination [dealer, { knowsOthers := false }, { armsLength := true, membershipChanged := true }]
-- Three people in one episode, with no continuing course: no combination.
#guard !isCombination [dealer, dealer, { continuingCourse := false }]

/-- Was "the initial combination of three or more persons" ever formed? `times`
lists who was collaborating at each stage of the group's history. -/
def initialFormed (times : List (List Participant)) : Bool := times.any isCombination

#guard initialFormed [[dealer, dealer], [dealer, dealer, dealer], [dealer, dealer]]
-- A and B, then A and C: three took part, but never three at once.
#guard !initialFormed [[dealer, dealer], [dealer, dealer]]

/-- § 71.03(4): "It is no defense to prosecution under Section 71.02 that: ...
once the initial combination of three or more persons is formed there is a change
in the number or identity of persons in the combination as long as two or more
persons remain in the combination and are involved in a continuing course of
conduct constituting an offense under this chapter." True when a change in the
group gives no defense. `remainingAndInvolved` counts those who remain and are
so involved. -/
def s71_03_4 (times : List (List Participant)) (remainingAndInvolved : Nat) : Bool :=
  initialFormed times && 2 ≤ remainingAndInvolved

#guard s71_03_4 [[dealer, dealer, dealer], [dealer, dealer]] 2
#guard !s71_03_4 [[dealer, dealer, dealer], [dealer]] 1
#guard !s71_03_4 [[dealer, dealer], [dealer, dealer]] 2

/-! ### (b) Conspires to commit -/

/-- "An agreement constituting conspiring to commit may be inferred from the
acts of the parties." -/
inductive AgreementProof where
  | express | inferredFromActs
  deriving DecidableEq, Repr

structure Conspiracy where
  /-- How many other persons the person agreed with. -/
  agreedWith : Nat
  /-- How the agreement is shown, if it is. -/
  agreement : Option AgreementProof
  /-- What was agreed is that "they or one or more of them engage in conduct
  that would constitute the offense". -/
  conductWouldBeOffense : Bool := true
  /-- The person performed an overt act in pursuance of the agreement. -/
  actorOvertAct : Bool
  /-- How many of the others performed one. -/
  othersWithOvertAct : Nat
  deriving DecidableEq, Repr

/-- The words of (b) before the overt act. -/
def Conspiracy.agreed (c : Conspiracy) : Bool :=
  1 ≤ c.agreedWith && c.agreement.isSome && c.conductWouldBeOffense

/-- § 71.01(b): "a person agrees with one or more persons that they or one or
more of them engage in conduct that would constitute the offense and that
person and one or more of them perform an overt act in pursuance of the
agreement."

**A choice:** "that person and one or more of them" is read as written: the
person's own overt act and another's are both needed
(`CaseLaw.overtActByBoth`). § 15.02(a)(2) says "he or one or more of them". -/
def conspiresToCommit (c : Conspiracy) : Bool :=
  c.agreed && c.actorOvertAct && 1 ≤ c.othersWithOvertAct

/-- The other reading, in the words of § 15.02(a)(2). -/
def conspiresEitherActs (c : Conspiracy) : Bool :=
  c.agreed && (c.actorOvertAct || 1 ≤ c.othersWithOvertAct)

def lookoutPlan : Conspiracy :=
  { agreedWith := 2, agreement := some .inferredFromActs, actorOvertAct := true, othersWithOvertAct := 1 }

#guard conspiresToCommit lookoutPlan
#guard !conspiresToCommit { lookoutPlan with agreement := none }
#guard !conspiresToCommit { lookoutPlan with agreedWith := 0 }
#guard !conspiresToCommit { lookoutPlan with actorOvertAct := false }
#guard conspiresEitherActs { lookoutPlan with actorOvertAct := false }

/-! ### (c) Profits -/

/-- "property constituting or derived from any proceeds" -/
inductive ProceedsRelation where
  | constitutes | derivedFrom
  deriving DecidableEq, Repr

/-- "obtained, directly or indirectly" -/
inductive Obtained where
  | directly | indirectly
  deriving DecidableEq, Repr

structure Property71 where
  /-- `none`: neither proceeds nor derived from them. -/
  relation : Option ProceedsRelation
  obtained : Obtained := .directly
  /-- The proceeds came "from an offense listed in Section 71.02" (the list is
  in § 71.02(a); a finding here). -/
  fromListedOffense : Bool
  deriving DecidableEq, Repr

/-- § 71.01(c): "property constituting or derived from any proceeds obtained,
directly or indirectly, from an offense listed in Section 71.02." -/
def isProfits (p : Property71) : Bool := p.relation.isSome && p.fromListedOffense

#guard isProfits { relation := some .derivedFrom, obtained := .indirectly, fromListedOffense := true }
#guard !isProfits { relation := some .constitutes, fromListedOffense := false }
#guard !isProfits { relation := none, fromListedOffense := true }

/-! ### (d) Criminal street gang -/

/-- How a person associates "in the commission of criminal activities". -/
inductive Association where
  | continuously | regularly | occasionally | never
  deriving DecidableEq, Repr

/-- "who continuously or regularly associate" -/
def Association.suffices : Association → Bool
  | .continuously | .regularly => true
  | .occasionally | .never => false

structure Group where
  /-- "a common identifying sign or symbol" -/
  commonSignOrSymbol : Bool := false
  /-- "an identifiable leadership" -/
  identifiableLeadership : Bool := false
  /-- Each person's association in the commission of criminal activities. -/
  members : List Association
  deriving DecidableEq, Repr

/-- § 71.01(d): "three or more persons having a common identifying sign or
symbol or an identifiable leadership who continuously or regularly associate in
the commission of criminal activities." -/
def isStreetGang (g : Group) : Bool :=
  (g.commonSignOrSymbol || g.identifiableLeadership) &&
    3 ≤ (g.members.filter Association.suffices).length

/-- Is the `i`th person a member of a criminal street gang? § 71.01 defines the
gang, not the member. **A choice:** a member is one of those the definition
counts, who himself continuously or regularly associates
(`CaseLaw.gangMember`). -/
def isGangMember (g : Group) (i : Nat) : Bool :=
  isStreetGang g && (g.members[i]?).any Association.suffices

def crew : Group :=
  { commonSignOrSymbol := true, members := [.regularly, .continuously, .regularly, .occasionally] }

#guard isStreetGang crew
#guard isStreetGang { crew with commonSignOrSymbol := false, identifiableLeadership := true }
#guard !isStreetGang { crew with commonSignOrSymbol := false }
#guard !isStreetGang { crew with members := [.regularly, .regularly, .occasionally] }
#guard isGangMember crew 0 && !isGangMember crew 3 && !isGangMember crew 4

/-! ### (e) Foreign terrorist organization (from September 1, 2023) -/

/-- "operating as an organization at least partially outside the United States" -/
inductive Operates where
  | onlyWithinUS | partlyOutsideUS | whollyOutsideUS
  deriving DecidableEq, Repr

structure Organization where
  persons : Nat
  operatesAsOrganization : Bool := true
  operates : Operates
  engagesInCriminalActivity : Bool := true
  /-- "threaten the security of this state" -/
  threatensState : Bool := false
  /-- "or its residents" -/
  threatensResidents : Bool := false
  /-- "including but not limited to a drug cartel" -/
  drugCartel : Bool := false
  deriving DecidableEq, Repr

/-- § 71.01(e): "three or more persons operating as an organization at least
partially outside the United States who engage in criminal activity and
threaten the security of this state or its residents, including but not limited
to a drug cartel." `firstElement` is the day the first element of the offense
occurred: S.B. 1900 § 24.

**A choice:** "including ... a drug cartel" gives an example; a cartel must
still meet every element (`CaseLaw.drugCartel`). -/
def isForeignTerroristOrganization (firstElement : Day) (o : Organization) : Bool :=
  date 2023 9 1 ≤ firstElement && 3 ≤ o.persons && o.operatesAsOrganization &&
    o.operates != .onlyWithinUS && o.engagesInCriminalActivity &&
    (o.threatensState || o.threatensResidents)

def cartel : Organization :=
  { persons := 40, operates := .partlyOutsideUS, threatensResidents := true, drugCartel := true }

#guard isForeignTerroristOrganization (date 2023 9 1) cartel
#guard !isForeignTerroristOrganization (date 2023 8 31) cartel
#guard !isForeignTerroristOrganization (date 2026 1 5) { cartel with operates := .onlyWithinUS }
#guard !isForeignTerroristOrganization (date 2026 1 5) { cartel with persons := 2 }
#guard !isForeignTerroristOrganization (date 2026 1 5) { cartel with threatensResidents := false }

/-! ## 2. § 38.10: bail jumping and failure to appear -/

/-- (b): what the appearance was "incident to". -/
inductive AppearanceIncidentTo where
  | communitySupervision | parole | intermittentSentence
  deriving DecidableEq, Repr

structure Appearance where
  /-- "A person lawfully released from custody" -/
  lawfullyReleased : Bool := true
  /-- "with or without bail" -/
  bail : Bool := true
  /-- "on condition that he subsequently appear" -/
  conditionToAppear : Bool := true
  /-- "fails to appear in accordance with the terms of his release" -/
  failedToAppear : Bool := true
  /-- The mental state of the failure; `none` if none is shown. -/
  mental : Option Culpability := some .knowing
  incidentTo : Option AppearanceIncidentTo := none
  /-- (c): "a reasonable excuse for his failure to appear" -/
  reasonableExcuse : Bool := false
  /-- "the offense for which the actor's appearance was required", by its
  classification. `classC` is an offense "punishable by fine only" (§§ 12.23,
  12.41(3)). -/
  requiredFor : Grade
  /-- The release was on a written promise to appear under Transportation Code
  ch. 543, on arrest for an offense under Title 7, Subtitle C (*Azeez*,
  `CaseLaw.trafficPromise_ruling`). -/
  trafficPromise : Bool := false
  deriving DecidableEq, Repr

/-- § 38.10(a): "A person lawfully released from custody, with or without bail,
on condition that he subsequently appear commits an offense if he intentionally
or knowingly fails to appear in accordance with the terms of his release." -/
def elements3810 (a : Appearance) : Bool :=
  a.lawfullyReleased && a.conditionToAppear && a.failedToAppear &&
    a.mental.any (·.proves .knowing)

/-- (b): "It is a defense to prosecution under this section that the appearance
was incident to community supervision, parole, or an intermittent sentence." -/
def defense3810b (a : Appearance) : Bool := a.incidentTo.isSome

/-- (c): "It is a defense to prosecution under this section that the actor had a
reasonable excuse for his failure to appear in accordance with the terms of his
release." -/
def defense3810c (a : Appearance) : Bool := a.reasonableExcuse

/-- (e): "an offense under this section is a Class C misdemeanor if the offense
for which the actor's appearance was required is punishable by fine only." -/
def s3810e (a : Appearance) : Bool := a.requiredFor == .classC

/-- (f): "a felony of the third degree if the offense for which the actor's
appearance was required is classified as a felony." -/
def s3810f (a : Appearance) : Bool := a.requiredFor.isFelony

/-- (d): "Except as provided in Subsections (e) and (f), an offense under this
section is a Class A misdemeanor."

**A choice:** `requiredFor` is the offense as classified when the appearance was
required, whatever is later charged or proved of it
(`CaseLaw.chargeReducedAfterFailure`). -/
def grade3810 (a : Appearance) : Grade :=
  if s3810e a then .classC else if s3810f a then .third else .classA

/-- The grade of the § 38.10 offense, or `none` where there is no prosecution
under it: an element is missing, a defense stands, or the Transportation Code
offense (§ 543.009(b)) must be used instead (*Azeez*). -/
def bailJumping (a : Appearance) : Option Grade :=
  if elements3810 a && !defense3810b a && !defense3810c a && !a.trafficPromise then
    some (grade3810 a)
  else none

def missedFelony : Appearance := { requiredFor := .second }

#guard bailJumping missedFelony == some .third
#guard bailJumping { requiredFor := .stateJail } == some .third
#guard bailJumping { requiredFor := .classB } == some .classA
#guard bailJumping { requiredFor := .classC } == some .classC
#guard bailJumping { missedFelony with bail := false, mental := some .intentional } == some .third
#guard bailJumping { missedFelony with mental := some .reckless } == none
#guard bailJumping { missedFelony with reasonableExcuse := true } == none
#guard bailJumping { missedFelony with incidentTo := some .parole } == none
#guard bailJumping { missedFelony with conditionToAppear := false } == none
#guard bailJumping { requiredFor := .classC, trafficPromise := true } == none

/-! ## 3. § 32.46: fraudulent securing of document execution -/

/-! ### (d)(1) Deception, "the meaning assigned by Section 31.01" -/

/-- § 31.01(1)(A)–(E). -/
inductive Deception where
  /-- (A): "creating or confirming by words or conduct a false impression of law
  or fact that is likely to affect the judgment of another in the transaction,
  and that the actor does not believe to be true". -/
  | falseImpression (likelyToAffect believesTrue : Bool)
  /-- (B): "failing to correct" such an impression "that the actor previously
  created or confirmed by words or conduct, and that the actor does not now
  believe to be true". -/
  | failureToCorrect (likelyToAffect actorCreatedIt believesTrueNow : Bool)
  /-- (C): "preventing another from acquiring information likely to affect his
  judgment in the transaction". -/
  | preventingInformation (likelyToAffect : Bool)
  /-- (D): "selling or otherwise transferring or encumbering property without
  disclosing a lien, security interest, adverse claim, or other legal
  impediment", valid or not, of record or not. -/
  | undisclosedImpediment
  /-- (E): "promising performance that is likely to affect the judgment of
  another in the transaction and that the actor does not intend to perform or
  knows will not be performed, except that failure to perform the promise in
  issue without other evidence of intent or knowledge is not sufficient proof". -/
  | promise (likelyToAffect meantNotToPerform otherEvidence : Bool)
  deriving DecidableEq, Repr

def Deception.qualifies : Deception → Bool
  | .falseImpression likely believes => likely && !believes
  | .failureToCorrect likely created believes => likely && created && !believes
  | .preventingInformation likely => likely
  | .undisclosedImpediment => true
  | .promise likely meant other => likely && meant && other

#guard (Deception.falseImpression true false).qualifies && !(Deception.falseImpression true true).qualifies
#guard !(Deception.failureToCorrect true false false).qualifies
#guard !(Deception.promise true true false).qualifies && (Deception.promise true true true).qualifies
#guard Deception.undisclosedImpediment.qualifies && !(Deception.preventingInformation false).qualifies

/-! ### (d)(2) Document -/

/-- What was signed, executed, filed or recorded. -/
structure DocumentForm where
  /-- A document in the ordinary sense, which (d)(2), saying "includes", leaves
  one. A finding. -/
  ordinaryDocument : Bool := true
  /-- "electronically stored data or other information" -/
  storedInformation : Bool := false
  /-- "that is retrievable in a readable, perceivable form" -/
  retrievableReadably : Bool := false
  deriving DecidableEq, Repr

/-- § 32.46(d)(2): "'Document' includes electronically stored data or other
information that is retrievable in a readable, perceivable form." -/
def DocumentForm.isDocument (f : DocumentForm) : Bool :=
  f.ordinaryDocument || (f.storedInformation && f.retrievableReadably)

#guard ({} : DocumentForm).isDocument
#guard ({ ordinaryDocument := false, storedInformation := true,
          retrievableReadably := true } : DocumentForm).isDocument
#guard !({ ordinaryDocument := false, storedInformation := true } : DocumentForm).isDocument

/-! ### (d)(3) Effective consent -/

inductive Impairment where
  | youth | mentalDiseaseOrDefect | intoxication
  deriving DecidableEq, Repr

structure Consent where
  /-- The person, or one "legally authorized to act for the owner", assented. -/
  assented : Bool := true
  /-- What the assent was induced by, if anything is claimed to be deception. -/
  deception : Option Deception := none
  /-- (A): "induced by ... coercion" -/
  coercion : Bool := false
  /-- (B): by reason of this, "known by the actor to be unable to make
  reasonable property dispositions". -/
  knownUnable : Option Impairment := none
  /-- (C): by reason of advanced age, "known by the actor to have a diminished
  capacity to make informed and rational decisions". No fixed age. -/
  knownDiminishedByAge : Bool := false
  deriving DecidableEq, Repr

def Consent.deceived (c : Consent) : Bool := c.deception.any Deception.qualifies

/-- § 32.46(d)(3): consent, and not "(A) induced by deception or coercion; (B)
given by a person who by reason of youth, mental disease or defect, or
intoxication is known by the actor to be unable to make reasonable property
dispositions; or (C) given by a person who by reason of advanced age is known
by the actor to have a diminished capacity". -/
def Consent.effective (c : Consent) : Bool :=
  c.assented && !c.deceived && !c.coercion && c.knownUnable.isNone && !c.knownDiminishedByAge

#guard ({} : Consent).effective
#guard !({ deception := some (.falseImpression true false) } : Consent).effective
#guard ({ deception := some (.falseImpression false false) } : Consent).effective
#guard !({ knownUnable := some .intoxication } : Consent).effective
#guard !({ knownDiminishedByAge := true } : Consent).effective
#guard !({ assented := false } : Consent).effective

/-! ### (a) The offense -/

/-- "with the intent to defraud or harm any person" -/
inductive Intent where
  | defraud | harm
  deriving DecidableEq, Repr

/-- What the other person was caused to do with the document. -/
inductive OthersAct where
  | signed
  | executed
  /-- Only received or recorded what the actor filed (*Liverman*,
  `CaseLaw.clerkFiling_ruling`). -/
  | receivedActorsFiling
  | nothing
  deriving DecidableEq, Repr

/-- "sign or execute" -/
def OthersAct.signsOrExecutes : OthersAct → Bool
  | .signed | .executed => true
  | .receivedActorsFiling | .nothing => false

/-! ### § 32.02: value -/

/-- What the document affects, "property or service or the pecuniary interest of
any person", with the figures § 32.02 values it by. A figure of `none` is one
that cannot be ascertained. -/
inductive Affects where
  /-- Property other than a document valued under (b). (a)(1): "the fair market
  value of the property or service at the time and place of the offense";
  (a)(2): "the cost of replacing the property within a reasonable time after the
  offense". -/
  | property (fairMarket replacement : Option Cents)
  /-- A service: (a)(1) only, as (a)(2) speaks of "the property". -/
  | service (fairMarket : Option Cents)
  /-- A document that "constitutes evidence of a debt". `market`: its "readily
  ascertainable market value", if it has one; `collectible`: "the amount due and
  collectible at maturity"; `satisfied`: "any part that has been satisfied". -/
  | evidenceOfDebt (market collectible : Option Cents) (satisfied : Cents)
  /-- Any other document: "the greatest amount of economic loss that the owner
  might reasonably suffer by virtue of loss of the document". -/
  | otherDocument (market greatestLoss : Option Cents)
  /-- A "pecuniary interest", which § 32.02 does not name. **A choice:** the
  figure as found (`CaseLaw.whatValue`). -/
  | pecuniaryInterest (found : Cents)
  deriving DecidableEq, Repr

/-- § 32.02(a)–(b): the figure, if these ascertain one. -/
def Affects.ascertained : Affects → Option Cents
  | .property market replacement => market.or replacement
  | .service market => market
  | .evidenceOfDebt market collectible satisfied => market.or (collectible.map (· - satisfied))
  | .otherDocument market loss => market.or loss
  | .pecuniaryInterest found => some found

/-- § 32.02(c): "deemed to have a value of $750 or more but less than $2,500".
Every figure in that range grades one offense alike (`deemed_is_class_A`), so $750
stands for it. **A choice:** it is also the figure (d)'s deduction is taken from,
and the one § 32.03 adds up, where the place in the range can change the result
(`CaseLaw.deductionFromDeemed`). -/
def deemedValue : Cents := 750_00

/-- (d) speaks of "the property or service". -/
def Affects.deductible : Affects → Bool
  | .pecuniaryInterest _ => false
  | _ => true

/-- § 32.02: the value, after (c) and (d). `proven` is what the actor proved by a
preponderance: "the amount of the consideration or the value of the interest" he
gave or had in "the property or service stolen". **A choice:** it is deducted
under § 32.46 although nothing need be stolen (`CaseLaw.deductionNothingStolen`). -/
def Affects.value (a : Affects) (proven : Cents) : Cents :=
  a.ascertained.getD deemedValue - (if a.deductible then proven else 0)

#guard (Affects.property (some 900_00) (some 5_000_00)).value 0 == 900_00
#guard (Affects.property none (some 5_000_00)).value 0 == 5_000_00
#guard (Affects.service none).value 0 == 750_00
#guard (Affects.evidenceOfDebt none (some 10_000_00) 8_000_00).value 0 == 2_000_00
#guard (Affects.evidenceOfDebt (some 1_000_00) (some 10_000_00) 0).value 0 == 1_000_00
#guard (Affects.otherDocument none (some 40_00)).value 0 == 40_00
#guard (Affects.otherDocument none none).value 0 == 750_00
#guard (Affects.property (some 900_00) none).value 200_00 == 700_00
#guard (Affects.property none none).value 100_00 == 650_00
#guard (Affects.pecuniaryInterest 900_00).value 200_00 == 900_00

/-- (a)(2)(A)–(C): whose act, order, directive or process the document purports
to be. -/
inductive PurportedSource where
  | court | judicialEntity
  /-- (C): "a purported judicial officer of a purported court or purported
  judicial entity described by Paragraph (A) or (B)". -/
  | judicialOfficer
  deriving DecidableEq, Repr

structure PurportedDocument where
  source : PurportedSource
  /-- The court or entity (for an officer, the one he is of) is "expressly
  created or established under the constitution or the laws of this state or of
  the United States". -/
  expresslyCreated : Bool
  deriving DecidableEq, Repr

/-- "to file or record" -/
inductive ServantAct where
  | file | record
  deriving DecidableEq, Repr

structure Securing where
  /-- The day the first element of the offense occurred. -/
  firstElement : Day
  intent : Option Intent
  -- (a)(1)
  othersAct : OthersAct := .nothing
  affects : Option Affects := none
  signerConsent : Consent := {}
  /-- § 32.02(d): consideration given, or a legal interest had, that the actor
  proved. -/
  provenInterest : Cents := 0
  /-- The "document" of (a)(1) or (a)(2), as (d)(2) asks of it. -/
  form : DocumentForm := {}
  -- (a)(2)
  servantAct : Option ServantAct := none
  servantConsent : Consent := {}
  document : Option PurportedDocument := none
  -- (c-1)
  /-- Age of the individual the offense was committed against, if one. -/
  victimAge : Option Nat := none
  /-- The offense "involves the state Medicaid program". -/
  medicaid : Bool := false
  deriving DecidableEq, Repr

/-- Which words of (a) govern. -/
inductive Text3246 where
  /-- "he, by deception: (1) causes another to sign or execute ... or (2) causes
  or induces a public servant to file or record" (before S.B. 109). -/
  | byDeception
  /-- "without that person's effective consent" (S.B. 109). -/
  | withoutConsent
  deriving DecidableEq, Repr

/-- The first day of each text, as far back as this block grades. -/
def Text3246.since : Text3246 → Day
  | .byDeception => date 2015 9 1
  | .withoutConsent => date 2021 9 1

def text3246On (d : Day) : Option Text3246 :=
  inForceOn Text3246.since [.byDeception, .withoutConsent] d

#guard text3246On (date 2021 8 31) == some .byDeception
#guard text3246On (date 2021 9 1) == some .withoutConsent
#guard text3246On (date 2015 8 31) == none

/-- (a)(1): with intent to defraud or harm, "causes another person, without that
person's effective consent, to sign or execute any document affecting property
or service or the pecuniary interest of any person". Under the older words, by
deception. -/
def a1 (t : Text3246) (s : Securing) : Bool :=
  s.intent.isSome && s.othersAct.signsOrExecutes && s.affects.isSome && s.form.isDocument &&
    match t with
    | .byDeception => s.signerConsent.deceived
    | .withoutConsent => !s.signerConsent.effective

/-- (a)(2): "causes a public servant, without the public servant's effective
consent, to file or record any purported judgment or other document purporting
to memorialize or evidence an act, an order, a directive, or process of" a
purported court, entity or officer "not expressly created or established". -/
def a2 (t : Text3246) (s : Securing) : Bool :=
  s.intent.isSome && s.servantAct.isSome && s.document.any (!·.expresslyCreated) &&
    s.form.isDocument &&
    match t with
    | .byDeception => s.servantConsent.deceived
    | .withoutConsent => !s.servantConsent.effective

/-! ### (b), (c) and (c-1): grades -/

def b1 (v : Nat) : Bool := v < 100_00
def b2 (v : Nat) : Bool := 100_00 ≤ v && v < 750_00
def b3 (v : Nat) : Bool := 750_00 ≤ v && v < 2_500_00
def b4 (v : Nat) : Bool := 2_500_00 ≤ v && v < 30_000_00
def b5 (v : Nat) : Bool := 30_000_00 ≤ v && v < 150_000_00
def b6 (v : Nat) : Bool := 150_000_00 ≤ v && v < 300_000_00
def b7 (v : Nat) : Bool := 300_000_00 ≤ v

/-- § 32.46(b)(1)–(7), the value in cents. -/
def gradeB (v : Nat) : Grade :=
  if b1 v then .classC else if b2 v then .classB else if b3 v then .classA
  else if b4 v then .stateJail else if b5 v then .third else if b6 v then .second
  else .first

#guard gradeB 99_99 == .classC && gradeB 100_00 == .classB && gradeB 749_99 == .classB
#guard gradeB 750_00 == .classA && gradeB 2_500_00 == .stateJail && gradeB 30_000_00 == .third
#guard gradeB 150_000_00 == .second && gradeB 299_999_99 == .second && gradeB 300_000_00 == .first

/-- (c-1): "committed against an elderly individual as defined by Section 22.04
or involves the state Medicaid program". -/
def increased (s : Securing) : Bool := s.victimAge.any isElderly || s.medicaid

/-- (b) for a value, raised by (c-1) for "Subsections (b)(1)-(6)" when `raised`. -/
def gradeValue (raised : Bool) (v : Cents) : Grade :=
  if raised && !b7 v then (gradeB v).next else gradeB v

/-- The grade of an (a)(1) offense, on the value § 32.02 gives what the document
affects; `none` where it affects nothing named. -/
def gradeA1 (s : Securing) : Option Grade :=
  s.affects.map fun a => gradeValue (increased s) (a.value s.provenInterest)

/-- (c): "An offense under Subsection (a)(2) is a state jail felony", raised by
(c-1). -/
def gradeA2 (s : Securing) : Grade :=
  if increased s then Grade.stateJail.next else .stateJail

/-- The grades the facts support, one for each of (a)(1) and (a)(2) that they
meet; `none` for an offense too old for this block to grade. -/
def offenses3246 (s : Securing) : Option (List Grade) :=
  (text3246On s.firstElement).map fun t =>
    (if a1 t s then (gradeA1 s).toList else []) ++ (if a2 t s then [gradeA2 s] else [])

/-- (e): "With the consent of the appropriate local county or district attorney,
the attorney general has concurrent jurisdiction with that consenting local
prosecutor to prosecute an offense under this section that involves the state
Medicaid program." -/
def attorneyGeneralMayProsecute (localProsecutorConsents : Bool) (s : Securing) : Bool :=
  localProsecutorConsents && s.medicaid

def forgedDeed : Securing :=
  { firstElement := date 2026 3 2, intent := some .defraud, othersAct := .signed,
    affects := some (.property (some 200_000_00) none),
    signerConsent := { deception := some (.falseImpression true false) } }

#guard offenses3246 forgedDeed == some [.second]
#guard offenses3246 { forgedDeed with victimAge := some 65 } == some [.first]
#guard offenses3246 { forgedDeed with victimAge := some 64 } == some [.second]
#guard offenses3246 { forgedDeed with affects := some (.property (some 500_00) none),
                                      medicaid := true } == some [.classA]
-- A value that cannot be ascertained is deemed, not zero: § 32.02(c).
#guard offenses3246 { forgedDeed with affects := some (.property none none) } == some [.classA]
#guard offenses3246 { forgedDeed with provenInterest := 60_000_00 } == some [.third]
#guard offenses3246 { forgedDeed with intent := none } == some []
#guard offenses3246 { forgedDeed with affects := none } == some []
#guard offenses3246 { forgedDeed with othersAct := .receivedActorsFiling } == some []
#guard offenses3246 { forgedDeed with
  form := { ordinaryDocument := false, storedInformation := true } } == some []
-- Coercion without deception: an offense under the new words only.
#guard offenses3246 { forgedDeed with signerConsent := { coercion := true } } == some [.second]
#guard offenses3246 { forgedDeed with signerConsent := { coercion := true },
                                      firstElement := date 2021 8 31 } == some []
#guard offenses3246 { forgedDeed with firstElement := date 2015 8 31 } == none

/-! ### § 32.03: aggregation -/

/-- "pursuant to one scheme or continuing course of conduct" -/
inductive Connection where
  | oneScheme | continuingCourse
  deriving DecidableEq, Repr

/-- One amount said to be involved. -/
structure Amount where
  /-- Its value under § 32.02. -/
  value : Cents
  /-- It was one of the "amounts ... obtained in violation of this chapter". -/
  obtained : Bool := true
  deriving DecidableEq, Repr

/-- § 32.03: "When amounts are obtained in violation of this chapter pursuant to
one scheme or continuing course of conduct, whether from the same or several
sources, the conduct may be considered as one offense and the amounts aggregated
in determining the grade of offense." It is a permission: this is the total if
they are aggregated, and `none` where they may not be.

**A choice:** only amounts obtained are added, so signatures by which nothing was
obtained are not (`CaseLaw.aggregationNothingObtained`). -/
def aggregated32_03 (link : Option Connection) (amounts : List Amount) : Option Cents :=
  let got := amounts.filter (·.obtained)
  if link.isSome && !got.isEmpty then some (got.map (·.value)).sum else none

/-- The grade of the one aggregated § 32.46(a)(1) offense, with (c-1), on the
present ladder: it asks no day, so it is for conduct from September 1, 2015. -/
def gradeAggregated (link : Option Connection) (amounts : List Amount)
    (victimAge : Option Nat) (medicaid : Bool) : Option Grade :=
  (aggregated32_03 link amounts).map (gradeValue (victimAge.any isElderly || medicaid))

def threeNotes : List Amount := [{ value := 1_000_00 }, { value := 1_000_00 }, { value := 1_000_00 }]

-- Three Class A amounts in one scheme may be one state jail felony.
#guard gradeB 1_000_00 == .classA
#guard gradeAggregated (some .oneScheme) threeNotes none false == some .stateJail
#guard gradeAggregated (some .continuingCourse) threeNotes (some 70) false == some .third
#guard gradeAggregated none threeNotes none false == none
#guard gradeAggregated (some .oneScheme) [{ value := 1_000_00, obtained := false }] none false == none

def sovereignLien : Securing :=
  { firstElement := date 2026 3 2, intent := some .harm, servantAct := some .file,
    servantConsent := { deception := some (.falseImpression true false) },
    document := some { source := .court, expresslyCreated := false } }

#guard offenses3246 sovereignLien == some [.stateJail]
#guard offenses3246 { sovereignLien with victimAge := some 70 } == some [.third]
#guard offenses3246 { sovereignLien with
  document := some { source := .judicialOfficer, expresslyCreated := true } } == some []
#guard attorneyGeneralMayProsecute true { forgedDeed with medicaid := true } &&
  !attorneyGeneralMayProsecute false { forgedDeed with medicaid := true }

/-! ## 4. § 12.45: admission of unadjudicated offense -/

inductive Stage where
  | beforeSentencing | sentencingHearing
  deriving DecidableEq, Repr

/-- Where exclusive venue over the admitted offense lies. -/
inductive AdmittedVenue where
  /-- Venue is not exclusively elsewhere. -/
  | notExclusivelyElsewhere
  /-- (b): "exclusive venue lies in another county or district". -/
  | exclusivelyElsewhere
  deriving DecidableEq, Repr

/-- (b): permission "from the prosecuting attorney with jurisdiction over the
offense", which must come "Before a court may take into account" it. -/
inductive Permission where
  | obtainedBefore | obtainedAfter | notObtained
  deriving DecidableEq, Repr

/-- One offense a person offers to admit. -/
structure Admission where
  /-- "with the consent of the attorney for the state" -/
  stateConsents : Bool := true
  stage : Stage := .sentencingHearing
  /-- "admit ... his guilt" -/
  admitsGuilt : Bool := true
  /-- "request the court to take each into account" -/
  requestsAccount : Bool := true
  unadjudicated : Bool := true
  /-- There is an offense "of which he stands adjudged guilty" being sentenced.
  **A choice:** deferred adjudication is not an adjudgment of guilt
  (`CaseLaw.deferredAdjudication`). -/
  standsAdjudgedGuilty : Bool := true
  venue : AdmittedVenue := .notExclusivelyElsewhere
  permission : Permission := .notObtained
  /-- The court takes the admitted offense into account. -/
  courtTakesIntoAccount : Bool := true
  deriving DecidableEq, Repr

/-- § 12.45(a): "A person may, with the consent of the attorney for the state,
admit during the sentencing hearing his guilt of one or more unadjudicated
offenses and request the court to take each into account in determining
sentence for the offense or offenses of which he stands adjudged guilty." -/
def mayAdmit (a : Admission) : Bool :=
  a.stateConsents && a.stage == .sentencingHearing && a.admitsGuilt && a.requestsAccount &&
    a.unadjudicated && a.standsAdjudgedGuilty

/-- (b): may the court take it into account, so far as venue goes? -/
def venueAllows (a : Admission) : Bool :=
  a.venue == .notExclusivelyElsewhere || a.permission == .obtainedBefore

/-- (c): "If a court lawfully takes into account an admitted offense,
prosecution is barred for that offense." -/
def prosecutionBarred (a : Admission) : Bool :=
  a.courtTakesIntoAccount && mayAdmit a && venueAllows a

#guard prosecutionBarred {}
#guard !prosecutionBarred { stateConsents := false }
#guard !prosecutionBarred { admitsGuilt := false }
#guard !prosecutionBarred { stage := .beforeSentencing }
#guard !prosecutionBarred { courtTakesIntoAccount := false }
#guard !prosecutionBarred { standsAdjudgedGuilty := false }
#guard !prosecutionBarred { venue := .exclusivelyElsewhere }
#guard prosecutionBarred { venue := .exclusivelyElsewhere, permission := .obtainedBefore }
#guard !prosecutionBarred { venue := .exclusivelyElsewhere, permission := .obtainedAfter }

/-! ## 5. § 36.02: bribery -/

/-- (a): "offers, confers, or agrees to confer on another, or solicits, accepts,
or agrees to accept from another". -/
inductive Conduct where
  | offers | confers | agreesToConfer | solicits | accepts | agreesToAccept
  deriving DecidableEq, Repr

/-- The capacity in which discretion is used or a duty owed. -/
inductive Capacity where
  | publicServant | partyOfficial | voter | other
  deriving DecidableEq, Repr

/-- (a)(2): "in a judicial or administrative proceeding". -/
inductive Proceeding where
  | judicial | administrative
  deriving DecidableEq, Repr

/-- § 36.01(3): whom the gain goes to. -/
inductive GoesTo where
  | beneficiary
  /-- Another person "in whose welfare the beneficiary has a direct and
  substantial interest". -/
  | personOfDirectInterest
  | someoneElse
  deriving DecidableEq, Repr

structure Gain where
  /-- "reasonably regarded as pecuniary gain or pecuniary advantage" -/
  pecuniary : Bool := true
  goesTo : GoesTo := .beneficiary
  deriving DecidableEq, Repr

/-- § 36.01(3): "anything reasonably regarded as pecuniary gain or pecuniary
advantage, including benefit to any other person in whose welfare the
beneficiary has a direct and substantial interest." -/
def Gain.isBenefit (g : Gain) : Bool := g.pecuniary && g.goesTo != .someoneElse

/-- The facts § 251.001(2)(A) asks of a loan. -/
structure Loan where
  /-- "by a corporation" -/
  byCorporation : Bool
  /-- "made in the due course of business" -/
  dueCourseOfBusiness : Bool
  /-- "legally engaged in the business of lending money" -/
  legallyEngagedInLending : Bool
  /-- Since when it has conducted that business "continuously". -/
  lendingSince : Day
  /-- The day the loan is made. -/
  made : Day
  deriving DecidableEq, Repr

/-- § 251.001(2)(A), "for more than one year before the loan is made": the first
anniversary is not yet more than one year. -/
def Loan.excluded (l : Loan) : Bool :=
  l.byCorporation && l.dueCourseOfBusiness && l.legallyEngagedInLending &&
    plusYears l.lendingSince 1 < l.made

/-- What Election Code § 251.001 asks of a transfer. -/
structure Transfer where
  toCandidate : Bool := false
  toOfficeholder : Bool := false
  toPoliticalCommittee : Bool := false
  /-- (3): "offered or given with the intent that it be used in connection with
  a campaign for elective office or on a measure". -/
  forCampaign : Bool := false
  /-- (4): intended "to defray expenses" incurred by an officeholder "in
  connection with the office" and "not reimbursable with public money". -/
  forOfficeExpenses : Bool := false
  /-- (2)(A): the transfer is a loan, with what (A) asks of it. A guarantee of a
  loan, "including a loan described by this subdivision", is not excluded: leave
  `none` for one. -/
  loan : Option Loan := none
  /-- (2)(B): "an expenditure required to be reported under Section 305.006(b),
  Government Code", whether or not it was. A finding. -/
  requiredUnder305_006b : Bool := false
  deriving DecidableEq, Repr

/-- Election Code § 251.001(2): "The term does not include: (A) a loan made in the
due course of business by a corporation that is legally engaged in the business
of lending money and that has conducted the business continuously for more than
one year before the loan is made; or (B) an expenditure required to be
reported". -/
def Transfer.excludedFromContribution (t : Transfer) : Bool :=
  t.loan.any Loan.excluded || t.requiredUnder305_006b

/-- Election Code § 251.001(3)–(5): a campaign or officeholder contribution. -/
def Transfer.isPoliticalContribution (t : Transfer) : Bool :=
  !t.excludedFromContribution &&
    ((t.toCandidate || t.toPoliticalCommittee) && t.forCampaign ||
     (t.toOfficeholder || t.toPoliticalCommittee) && t.forOfficeExpenses)

def bankLoan : Loan :=
  { byCorporation := true, dueCourseOfBusiness := true, legallyEngagedInLending := true,
    lendingSince := date 2025 3 2, made := date 2026 3 3 }

#guard bankLoan.excluded && !{ bankLoan with made := date 2026 3 2 }.excluded
#guard !{ bankLoan with dueCourseOfBusiness := false }.excluded
#guard ({ toCandidate := true, forCampaign := true } : Transfer).isPoliticalContribution
#guard !({ toCandidate := true, forCampaign := true, loan := some bankLoan } :
  Transfer).isPoliticalContribution
#guard !({ toCandidate := true, forCampaign := true, requiredUnder305_006b := true } :
  Transfer).isPoliticalContribution

/-- (a)(4): how the express agreement is shown. -/
inductive Evidence where
  | direct | circumstantialOnly
  deriving DecidableEq, Repr

/-- When the benefit was given or asked for, as (c) sorts it. -/
inductive Timing where
  | beforeTheAct
  /-- (c)(1): after the "exercise of discretion has occurred". -/
  | afterTheAct
  /-- (c)(2): after "the public servant ceases to be a public servant". -/
  | afterLeavingOffice
  deriving DecidableEq, Repr

structure Dealing where
  conduct : Conduct
  mental : Culpability := .intentional
  gain : Gain := {}
  transfer : Transfer := {}
  /-- The benefit is "an expenditure made and reported in accordance with
  Chapter 305, Government Code". -/
  reportedLobbyExpenditure : Bool := false
  /-- (a)(1): the benefit is consideration for the recipient's "decision,
  opinion, recommendation, vote, or other exercise of discretion" in this
  capacity. -/
  discretionAs : Option Capacity := none
  /-- (a)(2): it is consideration for the recipient's "decision, vote,
  recommendation, or other exercise of official discretion" in this kind of
  proceeding. -/
  officialActIn : Option Proceeding := none
  /-- (a)(3): it is consideration for a violation of a duty imposed by law on
  one acting in this capacity. -/
  dutyViolationBy : Option Capacity := none
  /-- (a)(4): an express agreement, and how it is shown. -/
  expressAgreement : Option Evidence := none
  /-- (a)(4): the agreement is "to take or withhold a specific exercise of
  official discretion". -/
  specificExercise : Bool := false
  /-- (a)(4): that exercise "would not have been taken or withheld but for the
  benefit". -/
  butForTheBenefit : Bool := false
  /-- (b) -/
  recipientQualified : Bool := true
  /-- (c) -/
  timing : Timing := .beforeTheAct
  /-- A contribution over an Election Code limit. -/
  overContributionLimit : Bool := false
  deriving DecidableEq, Repr

/-- The benefit is one (d) names: "a political contribution as defined by Title
15, Election Code, or an expenditure made and reported in accordance with
Chapter 305, Government Code".

**A choice:** a lobby expenditure only offered or asked for, so not yet "made
and reported", is not one (`CaseLaw.unmadeExpenditure`). -/
def contributionOrExpenditure (d : Dealing) : Bool :=
  d.transfer.isPoliticalContribution || d.reportedLobbyExpenditure

/-- (a)(1): "the recipient's decision, opinion, recommendation, vote, or other
exercise of discretion as a public servant, party official, or voter". -/
def s3602a1 (d : Dealing) : Bool := d.discretionAs.any (· != .other)

/-- (a)(2): "official discretion in a judicial or administrative proceeding". -/
def s3602a2 (d : Dealing) : Bool := d.officialActIn.isSome

/-- (a)(3): "a violation of a duty imposed by law on a public servant or party
official". -/
def s3602a3 (d : Dealing) : Bool :=
  d.dutyViolationBy.any fun c => c == .publicServant || c == .partyOfficial

/-- (a)(4): a contribution or reported expenditure, "offered, conferred,
solicited, accepted, or agreed to pursuant to an express agreement to take or
withhold a specific exercise of official discretion if such exercise of official
discretion would not have been taken or withheld but for the benefit", where
"direct evidence of the express agreement shall be required". -/
def s3602a4 (d : Dealing) : Bool :=
  contributionOrExpenditure d && d.expressAgreement == some .direct && d.specificExercise &&
    d.butForTheBenefit

/-- (a)(1)–(3) after (d): "It is an exception to the application of Subdivisions
(1), (2), and (3) of Subsection (a) that the benefit is a political contribution
..., or an expenditure made and reported". -/
def underOneToThree (d : Dealing) : Bool :=
  !contributionOrExpenditure d && (s3602a1 d || s3602a2 d || s3602a3 d)

/-- § 36.02(a): "A person commits an offense if he intentionally or knowingly"
does one of the listed things with "any benefit" under (1), (2), (3) or (4).
(e): "a felony of the second degree". -/
def bribery (d : Dealing) : Option Grade :=
  if d.mental.proves .knowing && d.gain.isBenefit && (underOneToThree d || s3602a4 d) then
    some .second
  else none

def judgeOffer : Dealing :=
  { conduct := .offers, discretionAs := some .publicServant, officialActIn := some .judicial }

def campaignGift : Dealing :=
  { judgeOffer with transfer := { toCandidate := true, forCampaign := true } }

#guard bribery judgeOffer == some .second
#guard bribery { judgeOffer with timing := .afterLeavingOffice, recipientQualified := false }
  == some .second
#guard bribery { judgeOffer with mental := .reckless } == none
#guard bribery { judgeOffer with gain := { goesTo := .personOfDirectInterest } } == some .second
#guard bribery { judgeOffer with gain := { goesTo := .someoneElse } } == none
#guard bribery { judgeOffer with gain := { pecuniary := false } } == none
#guard bribery { conduct := .accepts, discretionAs := some .voter } == some .second
#guard bribery { conduct := .solicits, officialActIn := some .administrative } == some .second
#guard bribery { conduct := .confers, dutyViolationBy := some .partyOfficial } == some .second
#guard bribery { conduct := .confers, dutyViolationBy := some .voter } == none
#guard bribery campaignGift == none
#guard bribery { campaignGift with overContributionLimit := true } == none
#guard bribery { campaignGift with expressAgreement := some .direct, specificExercise := true,
                                   butForTheBenefit := true } == some .second
#guard bribery { campaignGift with expressAgreement := some .circumstantialOnly,
                                   specificExercise := true, butForTheBenefit := true } == none
#guard bribery { campaignGift with expressAgreement := some .direct,
                                   specificExercise := true } == none
#guard bribery { judgeOffer with reportedLobbyExpenditure := true } == none

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.PE, "71.01"), (.PE, "71.02"), (.PE, "15.02"), (.PE, "38.01"), (.PE, "38.10"),
   (.PE, "12.23"), (.PE, "12.41"), (.PE, "32.46"), (.PE, "31.01"), (.PE, "22.04"),
   (.PE, "12.45"), (.PE, "36.01"), (.PE, "36.02"), (.PE, "36.10"), (.PE, "1.07"),
   (.PE, "2.02"), (.EL, "251.001"), (.TN, "543.009"), (.PE, "32.01"), (.PE, "32.02"),
   (.PE, "32.03"), (.PE, "71.03")]

#guard citesExist cites

/-- **(a)(1)–(3) never take a participant out**: who knows whom, who came and
went, and who deals at arm's length change nothing. -/
theorem terms_between_participants_irrelevant (ps : List Participant)
    (knows changed arms : Participant → Bool) :
    isCombination (ps.map fun p =>
      { p with knowsOthers := knows p, membershipChanged := changed p, armsLength := arms p })
      = isCombination ps := by
  simp only [isCombination, List.filter_map, List.length_map]
  rfl

/-- **Fewer than three persons are never a combination.** -/
theorem two_are_not_a_combination (ps : List Participant) (h : ps.length < 3) :
    isCombination ps = false := by
  have := List.length_filter_le Participant.counts ps
  simp only [isCombination, decide_eq_false_iff_not]; omega

/-- **A group that never had three at once formed no combination**, however many
passed through it. -/
theorem never_three_never_formed (times : List (List Participant))
    (h : ∀ ps ∈ times, ps.length < 3) : initialFormed times = false := by
  simp only [initialFormed, List.any_eq_false]
  intro ps hp
  simp [two_are_not_a_combination ps (h ps hp)]

/-- **Nor a street gang**, whatever sign or leader they have. -/
theorem two_are_not_a_gang (g : Group) (h : g.members.length < 3) : isStreetGang g = false := by
  have := List.length_filter_le Association.suffices g.members
  have : ¬ 3 ≤ (g.members.filter Association.suffices).length := by omega
  simp [isStreetGang, this]

/-- **Both acting is the narrower reading** of § 71.01(b). -/
theorem both_acts_narrower (c : Conspiracy) (h : conspiresToCommit c = true) :
    conspiresEitherActs c = true := by
  simp only [conspiresToCommit, conspiresEitherActs, Bool.and_eq_true, Bool.or_eq_true] at *
  exact ⟨h.1.1, Or.inl h.1.2⟩

/-- **Every bail jumping grade is Class C, Class A or third degree**, never
Class B or state jail. -/
theorem three_grades (a : Appearance) (g : Grade) (h : bailJumping a = some g) :
    g = .classC ∨ g = .classA ∨ g = .third := by
  unfold bailJumping at h
  split at h
  · cases h; unfold grade3810; split
    · exact Or.inl rfl
    · split
      · exact Or.inr (Or.inr rfl)
      · exact Or.inr (Or.inl rfl)
  · simp at h

/-- **(e) and (f) never both apply**, so (d) is what is left. -/
theorem e_f_exclusive (a : Appearance) : ¬ (s3810e a = true ∧ s3810f a = true) := by
  rintro ⟨h₁, h₂⟩
  simp only [s3810e, s3810f, beq_iff_eq] at *
  rw [h₁] at h₂; exact absurd h₂ (by decide)

/-- **Missing court on a Class B charge is a higher grade than the charge.** -/
theorem classB_charge_classA_jumping (a : Appearance) (h : a.requiredFor = .classB) :
    grade3810 a = .classA := by
  simp [grade3810, s3810e, s3810f, h, Grade.isFelony, Grade.rank]

/-- **Bail or no bail**, the answer is the same. -/
theorem bail_irrelevant (a : Appearance) (b : Bool) : bailJumping { a with bail := b } = bailJumping a :=
  rfl

/-- **The value ladder has no gap and no overlap.** -/
theorem ladder (v : Nat) :
    (gradeB v = .classC ↔ b1 v = true) ∧ (gradeB v = .classB ↔ b2 v = true) ∧
    (gradeB v = .classA ↔ b3 v = true) ∧ (gradeB v = .stateJail ↔ b4 v = true) ∧
    (gradeB v = .third ↔ b5 v = true) ∧ (gradeB v = .second ↔ b6 v = true) ∧
    (gradeB v = .first ↔ b7 v = true) := by
  have h : v < 100_00 ∨ (100_00 ≤ v ∧ v < 750_00) ∨ (750_00 ≤ v ∧ v < 2_500_00) ∨
      (2_500_00 ≤ v ∧ v < 30_000_00) ∨ (30_000_00 ≤ v ∧ v < 150_000_00) ∨
      (150_000_00 ≤ v ∧ v < 300_000_00) ∨ 300_000_00 ≤ v := by omega
  simp only [gradeB, b1, b2, b3, b4, b5, b6, b7, Bool.and_eq_true, decide_eq_true_eq]
  repeat' split
  all_goals simp only [reduceCtorEq, true_iff, false_iff]
  all_goals repeat' apply And.intro
  all_goals (try intro _)
  all_goals omega

/-- **Leaving (b)(7) out of (c-1) costs nothing**: there is no higher category
than first degree for it to reach. -/
theorem b7_omission_harmless (v : Nat) (h : b7 v = true) : (gradeB v).next = gradeB v := by
  rw [(ladder v).2.2.2.2.2.2.mpr h]; rfl

/-- **Any figure in the deemed range of § 32.02(c) is Class A**, so the deemed
value needs no particular number. -/
theorem deemed_is_class_A (v : Nat) (h₁ : 750_00 ≤ v) (h₂ : v < 2_500_00) :
    gradeB v = .classA := by
  rw [(ladder v).2.2.1]
  simp [b3, h₁, h₂]

/-- **Every (a)(1) offense gets a grade.** -/
theorem a1_is_graded (t : Text3246) (s : Securing) (h : a1 t s = true) :
    (gradeA1 s).isSome = true := by
  simp only [a1, Bool.and_eq_true] at h
  simp [gradeA1, h.1.1.2]

/-- **Whatever was an offense by deception is one without effective consent**:
for the same facts, S.B. 109 takes nothing out. -/
theorem new_words_cover_old (s : Securing) (h : a1 .byDeception s = true) :
    a1 .withoutConsent s = true := by
  simp only [a1, Bool.and_eq_true] at *
  refine ⟨h.1, ?_⟩
  simp [Consent.effective, h.2]

/-- **One set of facts, two grades**: a public servant deceived into both
signing and filing a purported judgment that affects property. That meets
(a)(1), graded by value, and (a)(2), a state jail felony. The text does not
choose. -/
theorem both_subsections :
    offenses3246 { sovereignLien with
      othersAct := .signed, affects := some (.property (some 50_000_00) none),
      signerConsent := { deception := some (.falseImpression true false) } }
      = some [.third, .stateJail] := by decide

/-- **No admission, no bar**: the court's hearing evidence of another offense
does not bar its prosecution under (c). -/
theorem no_admission_no_bar (a : Admission) (h : a.admitsGuilt = false) :
    prosecutionBarred a = false := by simp [prosecutionBarred, mayAdmit, h]

/-- **Where venue is not exclusively elsewhere, (b) asks for no permission**: what
was or was not obtained changes nothing. The State's consent under (a) is still
needed. -/
theorem permission_only_when_elsewhere (a : Admission) (p : Permission)
    (h : a.venue = .notExclusivelyElsewhere) :
    prosecutionBarred { a with permission := p } = prosecutionBarred a := by
  simp [prosecutionBarred, mayAdmit, venueAllows, h]

/-- **(b) and (c) are no defense**: neither the recipient's lack of
qualification nor late payment changes anything. -/
theorem qualification_and_timing_irrelevant (d : Dealing) (q : Bool) (t : Timing) :
    bribery { d with recipientQualified := q, timing := t } = bribery d := rfl

/-- **Each form of (a)'s conduct is treated alike**: the conduct field is not
read. Under (a)(1)-(3) an offer alone is enough. Under (a)(4) the offer must
itself be "pursuant to an express agreement", which `expressAgreement` records,
so a refused offer with no agreement is not reached
(`contribution_needs_direct_evidence`). -/
theorem conduct_alike (d : Dealing) (c : Conduct) : bribery { d with conduct := c } = bribery d :=
  rfl

/-- **(a)(4) and (a)(1)–(3) never both apply.** -/
theorem four_excludes_one_to_three (d : Dealing) :
    ¬ (s3602a4 d = true ∧ underOneToThree d = true) := by
  rintro ⟨h₄, h⟩
  simp only [s3602a4, underOneToThree, Bool.and_eq_true, Bool.not_eq_true'] at *
  rw [h.1] at h₄; exact absurd h₄.1.1.1 (by decide)

/-- **A contribution needs direct evidence of an express agreement**: without
it, no subdivision reaches the dealing. -/
theorem contribution_needs_direct_evidence (d : Dealing) (h : contributionOrExpenditure d = true)
    (he : d.expressAgreement ≠ some .direct) : bribery d = none := by
  have h₄ : s3602a4 d = false := by simp [s3602a4, he]
  simp [bribery, underOneToThree, h, h₄]

/-! ## Questions the text leaves to case law -/

namespace CaseLaw

/-- `isCombination`. -/
def continuingCourse : OpenQuestion where
  sections := [(.PE, "71.01")]
  question := "Are three or more who act together in one criminal episode a 'combination', or must \
    they intend to work together in a continuing course of criminal activities?"
  assumed := "A continuing course: a participant counts only if he has that intent \
    (`Participant.continuingCourse`)."

def continuingCourse_ruling : Ruling continuingCourse where
  citation := "Hart v. State, 89 S.W.3d 61, 63 (Tex. Crim. App. 2002), quoting Nguyen v. State, \
    1 S.W.3d 694, 697 (Tex. Crim. App. 1999)"
  opinion := 9596811
  court := .highest
  words := "To establish participation in a combination, the State must prove “that the appellant \
    intended to ‘establish, maintain, or participate in’ a group of three or more, in which the \
    members intend to work together in a continuing course of criminal activities.”"
  holding := "A combination is a group whose members intend to work together in a continuing \
    course of criminal activities; taking part in one offense with such a group, without knowing \
    of it, does not show the intent § 71.02 asks for."
  changed := false
  currency := "§ 71.01(a) reads as it did in 2002: since then § 71.01 has been amended only in \
    2023 (S.B. 1900), which added (e). § 71.02(a) has added ways to commit the offense, but the \
    'combination' branch keeps the words Hart read."

/-- `isCombination` and `initialFormed`: counted at once, or over time. -/
def threeAtOnce : OpenQuestion where
  sections := [(.PE, "71.01"), (.PE, "71.03")]
  question := "Must three persons collaborate at the same time, or is it enough that three have \
    collaborated as membership changed?"
  assumed := "At the same time: an initial combination of three or more must be formed (§ 71.03(4)), \
    after which its membership may change (`isCombination`, `initialFormed`)."

theorem threeAtOnce_settled : Settled threeAtOnce := sorry

/-- `conspiresToCommit` against `conspiresEitherActs`. -/
def overtActByBoth : OpenQuestion where
  sections := [(.PE, "71.01"), (.PE, "15.02")]
  question := "§ 71.01(b) says 'that person and one or more of them perform an overt act'. Must \
    the accused himself and another each perform one, or is one by either enough, as under \
    § 15.02(a)(2)?"
  assumed := "Both, as written (`conspiresToCommit`)."

def overtActByBoth_statute : StatuteAnswer overtActByBoth where
  citation := "Tex. Penal Code § 71.01(b)"
  code := .PE
  sect := "71.01"
  words := "and that person and one or more of them perform an overt act in pursuance of the \
    agreement."
  holding := "The conjunction 'and' requires an overt act involving the accused and at least one other. \
    § 15.02(a)(2) says 'he or one or more of them', which shows the legislature uses 'or' when \
    one actor's act is enough."
  changed := false

/-- `isGangMember`. -/
def gangMember : OpenQuestion where
  sections := [(.PE, "71.01")]
  question := "To be a member of a criminal street gang, must the person himself continuously or \
    regularly associate in the commission of criminal activities?"
  assumed := "Yes: a member is one of those § 71.01(d) counts (`isGangMember`)."

def gangMember_ruling : Ruling gangMember where
  citation := "Ex parte Flores, 483 S.W.3d 632 (Tex. App.—Houston [14th Dist.] 2015)"
  opinion := 4057450
  court := .appeals
  words := "Read together, these provisions indicate that a gang “member” must be one of the three or \
    more persons who continuously or regularly associate in the commission of criminal \
    activities ... To be a member, an individual must be one of three or more persons with a \
    common identifying sign, symbol, or identifiable leadership and must also continuously or \
    regularly associate in the commission of criminal activities."
  holding := "Yes. A member must himself be one of those who continuously or regularly associate in the \
    commission of criminal activities. The court so construed the statute in rejecting a \
    facial constitutional challenge."
  changed := false
  currency := "PE 71.01 was amended in 2023 to add a definition of foreign terrorist organization; \
    71.01(d) reads as it did."

/-- `isForeignTerroristOrganization`. -/
def drugCartel : OpenQuestion where
  sections := [(.PE, "71.01")]
  question := "Is every drug cartel a foreign terrorist organization, or only one that meets each \
    element of § 71.01(e)?"
  assumed := "Only one that meets each element: the words name an example."

theorem drugCartel_settled : Settled drugCartel := sorry

/-- `bailJumping`, `Appearance.trafficPromise`. -/
def trafficPromise : OpenQuestion where
  sections := [(.PE, "38.10"), (.TN, "543.009")]
  question := "May a person who signed a written promise to appear on a traffic citation, and did \
    not appear, be prosecuted under § 38.10?"
  assumed := "No, for an offense under Transportation Code Title 7, Subtitle C: § 543.009(b) of \
    that code is the offense to charge."

def trafficPromise_ruling : Ruling trafficPromise where
  citation := "Azeez v. State, 248 S.W.3d 182, 193 (Tex. Crim. App. 2008)"
  opinion := 1382375
  court := .highest
  words := "due process and due course of law require that any defendant who fails to appear after \
    promising to do so under the provisions of the Transportation Code, upon arrest for an offense \
    defined in Title 7, Subtitle C therein, be prosecuted for the Transportation Code offense, not \
    the broader Penal Code offense."
  holding := "Release on a traffic citation is a release from custody that § 38.10(a) would reach, \
    but Transportation Code § 543.009(b) is in pari materia, more specific and punished less, so \
    the prosecution must be under it."
  changed := false
  currency := "§ 38.10 reads as it did then (last amended effective September 1, 1994), and so \
    does Transportation Code § 543.009 (last amended effective September 1, 1995)."

/-- `grade3810`, `Appearance.requiredFor`. -/
def chargeReducedAfterFailure : OpenQuestion where
  sections := [(.PE, "38.10")]
  question := "Where the charge for which appearance was required is later reduced, raised or \
    dismissed, which classification grades the failure to appear?"
  assumed := "The one it had when the appearance was required (`Appearance.requiredFor`)."

theorem chargeReducedAfterFailure_settled : Settled chargeReducedAfterFailure := sorry

/-- `OthersAct.receivedActorsFiling`. -/
def clerkFiling : OpenQuestion where
  sections := [(.PE, "32.46")]
  question := "Does a person who files a false mechanic's lien affidavit with the county clerk \
    cause 'another' to sign or execute it?"
  assumed := "No: the filer executes it, and the clerk only receives it."

def clerkFiling_ruling : Ruling clerkFiling where
  citation := "Liverman v. State, 470 S.W.3d 831 (Tex. Crim. App. 2015)"
  opinion := 2993461
  court := .highest
  words := "We conclude that it is the filing person, not the clerk, who brings the mechanic’s lien \
    affidavit into its final, legally enforceable form."
  holding := "To 'execute' a document is to bring it into its final, legally enforceable form. The \
    clerk who accepts, records and indexes a lien affidavit does not execute it, so filing it is \
    not causing another to sign or execute a document."
  changed := false
  currency := "Liverman read the text before S.B. 109 (2021), which replaced 'by deception' with \
    'without that person's effective consent'. (a)(1) still asks that the actor cause another \
    person 'to sign or execute' the document, the words the court construed."

/-- `a1` asks for a signature or execution, not for any property to move. -/
def nothingObtained : OpenQuestion where
  sections := [(.PE, "32.46")]
  question := "Must any property actually be obtained or lost for an offense under § 32.46(a)(1)?"
  assumed := "No: it is complete when the other person signs or executes the document."

def nothingObtained_ruling : Ruling nothingObtained where
  citation := "Mills v. State, 722 S.W.2d 411, 416 (Tex. Crim. App. 1986)"
  opinion := 2362354
  court := .highest
  words := "there is simply no requirement that property be “appropriated” for the offense to \
    occur. Sec. 32.46, supra, was intended to proscribe conduct that is deceptive, not acquisitive."
  holding := "Securing execution of a document does not require that any property be \
    appropriated: the offense is complete when a document affecting property, service or a \
    pecuniary interest is signed or executed."
  changed := false
  currency := "Mills read the text of 1973. S.B. 109 (2021) replaced 'by deception' with 'without \
    that person's effective consent' and H.B. 1396 (2015) and earlier acts regraded the offense, \
    but (a)(1) still asks only that the person be caused 'to sign or execute' a document \
    'affecting' property, service or a pecuniary interest."

/-- `Affects.pecuniaryInterest`. -/
def whatValue : OpenQuestion where
  sections := [(.PE, "32.46"), (.PE, "32.02")]
  question := "§ 32.02 measures property, services and documents but does not name a 'pecuniary \
    interest', which § 32.46(b) also values. How is its value measured, and what grade applies \
    where it cannot be ascertained?"
  assumed := "Not chosen: `Affects.pecuniaryInterest` takes the figure as found, and § 32.02(c) \
    and (d), which name property or service, are not applied to it."

theorem whatValue_settled : Settled whatValue := sorry

/-- `Affects.value`: § 32.02(d) under § 32.46. -/
def deductionNothingStolen : OpenQuestion where
  sections := [(.PE, "32.46"), (.PE, "32.02")]
  question := "§ 32.02(d) deducts consideration given for, or a legal interest in, 'the property or \
    service stolen'. Does it reach a § 32.46 offense, where nothing need be stolen?"
  assumed := "Yes: what the actor proves is deducted (`Affects.value`)."

theorem deductionNothingStolen_settled : Settled deductionNothingStolen := sorry

/-- `deemedValue` with § 32.02(d). -/
def deductionFromDeemed : OpenQuestion where
  sections := [(.PE, "32.02")]
  question := "Where § 32.02(c) deems a value of $750 or more but less than $2,500, from what figure \
    is the deduction of (d) taken, and what figure is added to others under § 32.03?"
  assumed := "$750, the least of the range, for both (`deemedValue`)."

theorem deductionFromDeemed_settled : Settled deductionFromDeemed := sorry

/-- `aggregated32_03`. -/
def aggregationNothingObtained : OpenQuestion where
  sections := [(.PE, "32.03"), (.PE, "32.46")]
  question := "§ 32.03 speaks of amounts 'obtained'. May the values of documents secured in one \
    scheme under § 32.46(a)(1), by which nothing was obtained, be aggregated?"
  assumed := "No: only amounts obtained are added (`aggregated32_03`)."

theorem aggregationNothingObtained_settled : Settled aggregationNothingObtained := sorry

/-- `Admission.standsAdjudgedGuilty`. -/
def deferredAdjudication : OpenQuestion where
  sections := [(.PE, "12.45")]
  question := "May an unadjudicated offense be admitted and taken into account when the defendant \
    is placed on deferred adjudication and so is not adjudged guilty?"
  assumed := "No: (a) speaks of offenses of which he 'stands adjudged guilty'."

theorem deferredAdjudication_settled : Settled deferredAdjudication := sorry

/-- `Transfer.isPoliticalContribution`, `Dealing.overContributionLimit`. -/
def unlawfulContribution : OpenQuestion where
  sections := [(.PE, "36.02"), (.EL, "251.001")]
  question := "Does § 36.02(d) except a political contribution that exceeds the Election Code's \
    contribution limits?"
  assumed := "Yes: every political contribution, lawful or not."

def unlawfulContribution_ruling : Ruling unlawfulContribution where
  citation := "Cary v. State, 507 S.W.3d 750, 757 (Tex. Crim. App. 2016)"
  opinion := 5286319
  court := .highest
  words := "Based on this, we also conclude that the political-contribution exception in Section \
    36.02(d) excludes all political contributions without regard to whether they are within the \
    allowable legal limits."
  holding := "'Political contribution' in § 36.02(d) means what Election Code § 251.001 says, so \
    the exception takes a contribution over the legal limit out of (a)(1)-(3) too."
  changed := false
  currency := "§ 36.02 reads as it did then (last amended effective September 1, 1994). \
    Election Code § 251.001 was amended in 2019 (H.B. 2586) in subdivisions (8) and (12) and by \
    a new (21), not in (3)-(5), which define the contributions."

/-- `contributionOrExpenditure`. -/
def unmadeExpenditure : OpenQuestion where
  sections := [(.PE, "36.02")]
  question := "Is a lobby expenditure that is only offered or solicited, and so neither made nor \
    reported, 'an expenditure made and reported in accordance with Chapter 305'?"
  assumed := "No: (a)(1)-(3) can reach it."

theorem unmadeExpenditure_settled : Settled unmadeExpenditure := sorry

end CaseLaw

end TxLaw.Rules.PE.CombinationsBailJumpingAndDocuments
