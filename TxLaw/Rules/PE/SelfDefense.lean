import TxLaw.Rules.Core

/-!
# Penal Code §§ 8.02, 9.04, 9.31–9.33, 9.41–9.43: mistake of fact, self-defense, defense of others and of property

From the official text. §§ 9.31 and 9.32 as amended by S.B. 378 (80th
Legislature, 2007, ch. 1), effective 1 September 2007; the others have not
changed since 1 September 1994.

**How a justification works.** It is a defense (§ 9.02): once the evidence
raises it (§ 2.03(c)) the State must disprove it beyond a reasonable doubt
(§ 2.03(d)). The definitions here ask whether the facts, *as found*, fit the
text. `selfDefenseRaised` asks only whether the defendant's own account would,
with reasonableness left to the jury.

**Findings of fact are fields.** Whether a belief was reasonable
(§ 1.07(a)(42): one "that would be held by an ordinary and prudent man in the
same circumstances as the actor"), what the actor knew or had reason to
believe, whether the actor provoked the other person, and the actor's purpose
in showing a weapon are for the jury. A case file says who found each one.

**The presumption** of §§ 9.31(a) and 9.32(b) favours the defendant, so
§ 2.05(b) governs it: "the presumption applies unless the state proves beyond a
reasonable doubt that the facts giving rise to the presumption do not exist".
Where there is evidence of those facts, the `knew...` fields are true unless
the State did that; `provoked` and a criminal `activity`, which would negate
(a)(2) and (a)(3), are likewise true only if the State proved them. The
presumption supplies only the reasonableness of a belief, never the belief
(`presumption_does_not_supply_the_belief`).

**Earlier text.** `justifiedOn`, `selfDefenseRaisedOn`, `s9_33On` and
`s9_33WordsOn` read §§ 9.31 and 9.32 as they stood from 1 January 1974;
`justified`, `selfDefenseRaised`, `s9_33` and `s9_33Words` are today's law only.
Their `committed`, like that of the § 8.02 functions, is the day the first
element of the offense occurred (`offenseCommitted`): under the 1993 and 2007
acts "an offense is committed before the effective date" if "any element of the
offense occurs before" it, so a shot before the date is judged under the former
law though the death comes after it. The 1995 acts are not in the corpus; the
same rule is assumed for them. Until 31 August 2007 deadly force also
required that "a reasonable person in the actor's situation would not have
retreated", and there was no presumption of reasonableness.
- 1 January 1974 to 31 August 1994: § 9.31(b) had only (1)-(4). The words are
  those quoted in *Young v. State* (Tex. Crim. App. 3 December 1975), and the
  struck and unmarked words of the enrolled S.B. 1067 (Acts 1993, ch. 900;
  data/raw/session-laws/73R/SB01067F.htm).
- From 1 September 1994: that act underlines, that is adds, "(5) if the actor
  sought an explanation from or discussion with the other person ... while the
  actor was carrying a weapon in violation of Section 46.02". It names no
  § 46.05.
- 1 September 1995 to 31 August 2007: the struck words of the enrolled S.B. 378
  (data/raw/session-laws/80R/SB00378F.htm), including the former § 9.32(b): the
  retreat condition "does not apply" against one "committing an offense of
  unlawful entry in the habitation of the actor". The 1993 text has no such
  exception.
Texts before 1 January 1974 are not written.

**Where the words leave room.** Each is shown by a theorem or said to be a choice:
a Class C traffic offense keeps the presumption but loses the no-retreat rule
(`traffic_offense_keeps_presumption_not_no_retreat`); § 9.32(a)(1) requires
§ 9.31, so a belief that a listed crime is imminent is not enough without the
belief that force is needed against the other's "use or attempted use of
unlawful force" (`imminent_crime_fails_a1_without_force_belief`). A choice: a
threat is not by itself such a use or attempt. No field records a threat by the
other, so a case file applies this in `believedForceNecessary`
(`CaseLaw.threatAsUseOfForce`).
"during the nighttime" in § 9.42(2)(B) can be read two ways
(`fleeing_clause_two_readings`).

**Where a court has read the words.** § 9.33(1) asks whether "the actor" would
be justified; the Court of Criminal Appeals states the test as whether the
third person would be (*Morales v. State*, 357 S.W.3d 1). `s9_33` follows the
court; `s9_33Words` keeps the other reading (`third_person_two_readings`).

**Not modelled.** §§ 9.05–9.06 (injury to bystanders, civil suits), 9.34, 9.44;
the "confession and avoidance" condition courts attach to a defensive
instruction; case law on provocation as a legal test; lesser included offenses
under § 8.02(b); sudden passion (§ 19.02(d)); any offense other than the
result-of-conduct homicides for § 8.02. Justification is a defense to any
offense, reckless ones included (*Alonzo v. State*, 353 S.W.3d 778 (Tex. Crim.
App. 2011)), so nothing here asks which offense was charged. This is a reading
aid, not legal advice.
-/

namespace TxLaw.Rules.PE.SelfDefense

/-! ## 1. Types -/

/-- The crimes of §§ 9.31(a)(1)(C) and 9.32(a)(2)(B): "aggravated kidnapping,
murder, sexual assault, aggravated sexual assault, robbery, or aggravated
robbery". -/
inductive ViolentCrime where
  | aggravatedKidnapping | murder | sexualAssault | aggravatedSexualAssault
  | robbery | aggravatedRobbery
  deriving DecidableEq, Repr

/-- What else the actor was doing when the force was used. -/
inductive Activity where
  /-- Nothing criminal. -/
  | none
  /-- "a Class C misdemeanor that is a violation of a law or ordinance regulating traffic" -/
  | trafficClassC
  /-- Any other criminal activity. Conduct that is itself justified is not
  criminal activity (*Morales v. State*, 357 S.W.3d 1). -/
  | criminal
  deriving DecidableEq, Repr

/-- Where the force was used, as a matter of who the place belongs to. -/
inductive Place where
  /-- The actor's own home, vehicle, workplace or land. -/
  | ownPremises
  /-- A street, park or other public place. -/
  | publicPlace
  /-- Someone else's premises, where the actor was invited or allowed. -/
  | elsewhereWithPermission
  /-- Someone else's home or premises, entered without permission (mistake or not). -/
  | anothersPremisesUninvited
  deriving DecidableEq, Repr

/-- One use or threat of force against a person. -/
structure Encounter where
  /-- Where it happened. -/
  place : Place
  /-- The force or threatened force was "intended or known by the actor to cause,
  or in the manner of its use or intended use is capable of causing, death or
  serious bodily injury" (§ 9.01(3)). Pointing or firing a gun is. -/
  capableOfDeathOrSBI : Bool
  /-- The actor only threatened; nothing was fired or struck. § 9.04 -/
  threatOnly : Bool := false
  /-- The actor's purpose was "limited to creating an apprehension that he will
  use deadly force if necessary". A finding of intent. § 9.04 -/
  onlyToWarn : Bool := false
  /-- The actor believed force, to the degree used or threatened, was
  immediately necessary to protect himself against the other's use or attempted
  use of unlawful force. § 9.31(a) -/
  believedForceNecessary : Bool
  /-- The actor believed deadly force was immediately necessary against the
  other's use or attempted use of unlawful deadly force. § 9.32(a)(2)(A) -/
  believedDeadlyNecessary : Bool := false
  /-- The actor believed deadly force was immediately necessary to prevent the
  other's imminent commission of this crime. § 9.32(a)(2)(B) -/
  believedImminent : Option ViolentCrime := Option.none
  /-- Finding of fact: the beliefs above are ones "an ordinary and prudent man"
  would hold in the actor's circumstances (§ 1.07(a)(42)). -/
  foundReasonable : Bool
  /-- The actor "knew or had reason to believe" the other "unlawfully and with
  force entered, or was attempting to enter unlawfully and with force, the
  actor's occupied habitation, vehicle, or place of business or employment". -/
  knewForcibleEntry : Bool := false
  /-- ... removed, or was attempting to remove, the actor from one of those,
  unlawfully and with force. -/
  knewForcibleRemoval : Bool := false
  /-- ... was committing or attempting to commit one of the listed crimes. -/
  knewCrime : Option ViolentCrime := Option.none
  /-- The actor provoked the other person, or the other's unlawful force. A
  finding of fact. §§ 9.31(a)(2), (b)(4), (e) -/
  provoked : Bool := false
  /-- After provoking, the actor abandoned the encounter (or said he would,
  reasonably believing he could not leave) and the other nevertheless went on.
  § 9.31(b)(4)(A)–(B) -/
  abandonedAndOtherContinued : Bool := false
  /-- §§ 9.31(a)(3), (e) -/
  activity : Activity := .none
  /-- The force was used "in response to verbal provocation alone". Speech that
  is more than provocation, such as a threat of immediate harm or an order to a
  companion to shoot, is not that merely because nothing but words came from the
  speaker. § 9.31(b)(1) -/
  verbalProvocationOnly : Bool := false
  /-- Resisting an arrest or search the actor knew a peace officer (or a person
  at his direction) was making. § 9.31(b)(2) -/
  resistingKnownArrest : Bool := false
  /-- Before any resistance, the officer used or attempted greater force than
  necessary. § 9.31(c)(1) -/
  greaterForceFirst : Bool := false
  /-- "the actor consented to the exact force used or attempted by the other".
  § 9.31(b)(3) -/
  consented : Bool := false
  /-- The actor sought a discussion of their differences while carrying a weapon
  in violation of § 46.02, or possessing or transporting one in violation of
  § 46.05. § 9.31(b)(5). No part of the text before 1 September 1994; from then
  to 31 August 1995 it named only the § 46.02 carrying, so enter `true` for that
  period only on such a carrying. -/
  soughtDiscussionUnlawfullyArmed : Bool := false
  /-- Only for conduct before 1 September 2007: a finding that "a reasonable
  person in the actor's situation would not have retreated". -/
  wouldNotHaveRetreated : Bool := false
  /-- Only for conduct from 1 September 1995 to 31 August 2007: the other was at
  that time "committing an offense of unlawful entry in the habitation of the actor". -/
  otherUnlawfullyEnteringActorsHome : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. §§ 9.04 and 9.31: force -/

/-- "has a right to be present at the location". §§ 9.31(e), 9.32(c) -/
def rightToBePresent (f : Encounter) : Bool := f.place != .anothersPremisesUninvited

/-- § 9.04: "a threat to cause death or serious bodily injury by the production
of a weapon or otherwise, as long as the actor's purpose is limited to creating
an apprehension that he will use deadly force if necessary, does not constitute
the use of deadly force." -/
def s9_04 (f : Encounter) : Bool := f.threatOnly && f.onlyToWarn

/-- "Deadly force" (§ 9.01(3)), less the threats § 9.04 takes out of it. -/
def deadlyForce (f : Encounter) : Bool := f.capableOfDeathOrSBI && !s9_04 f

/-- § 9.31(a)(1)(A)–(C) (and § 9.32(b)(1)(A)–(C), the same three). -/
def s9_31a1 (f : Encounter) : Bool :=
  f.knewForcibleEntry || f.knewForcibleRemoval || f.knewCrime.isSome

/-- § 9.31(a)(3): "was not otherwise engaged in criminal activity, other than a
Class C misdemeanor that is a violation of a law or ordinance regulating
traffic". -/
def s9_31a3 (f : Encounter) : Bool := f.activity != .criminal

/-- §§ 9.31(a) and 9.32(b): the belief "is presumed to be reasonable" if all
of (1), (2) "did not provoke the person against whom the force was used" and
(3) hold. -/
def presumed (f : Encounter) : Bool := s9_31a1 f && !f.provoked && s9_31a3 f

/-- § 9.31(c): resisting an arrest is justified if the officer used greater
force than necessary first, and when the actor reasonably believes force is
immediately necessary against it. The presumption of (a) is not given here. -/
def s9_31c (f : Encounter) : Bool :=
  f.greaterForceFirst && f.believedForceNecessary && f.foundReasonable

/-- "(1) in response to verbal provocation alone" -/
def s9_31b1 (f : Encounter) : Bool := f.verbalProvocationOnly

/-- "(2) to resist an arrest or search ... unless the resistance is justified
under Subsection (c)" -/
def s9_31b2 (f : Encounter) : Bool := f.resistingKnownArrest && !s9_31c f

/-- "(3) if the actor consented to the exact force" -/
def s9_31b3 (f : Encounter) : Bool := f.consented

/-- "(4) if the actor provoked ... unless" he abandoned the encounter and the
other went on. -/
def s9_31b4 (f : Encounter) : Bool := f.provoked && !f.abandonedAndOtherContinued

/-- "(5) if the actor sought an explanation ... while ... carrying a weapon" unlawfully -/
def s9_31b5 (f : Encounter) : Bool := f.soughtDiscussionUnlawfullyArmed

/-- § 9.31(b): "The use of force against another is not justified" -/
def s9_31b (f : Encounter) : Bool :=
  s9_31b1 f || s9_31b2 f || s9_31b3 f || s9_31b4 f || s9_31b5 f

/-- § 9.31(a): force is justified "when and to the degree the actor reasonably
believes the force is immediately necessary", except as in (b). -/
def s9_31a (f : Encounter) : Bool :=
  !s9_31b f && f.believedForceNecessary && (presumed f || f.foundReasonable)

/-! ## 3. § 9.32: deadly force in defense of person -/

/-- § 9.32(a)(2)(A): against "the other's use or attempted use of unlawful
deadly force", with the presumption of (b). -/
def s9_32a2A (f : Encounter) : Bool :=
  f.believedDeadlyNecessary && (presumed f || f.foundReasonable)

/-- § 9.32(a)(2)(B): "to prevent the other's imminent commission of" a listed
crime, with the presumption of (b). -/
def s9_32a2B (f : Encounter) : Bool :=
  f.believedImminent.isSome && (presumed f || f.foundReasonable)

/-- § 9.32(a): justified under § 9.31 "and" (2)(A) or (2)(B). -/
def s9_32a (f : Encounter) : Bool := s9_31a f && (s9_32a2A f || s9_32a2B f)

/-- Is what the actor did justified against the person it was done to?
§ 9.31(d): deadly force "is not justified under this subchapter except as
provided in Sections 9.32, 9.33, and 9.34". -/
def justified (f : Encounter) : Bool := if deadlyForce f then s9_32a f else s9_31a f

/-- Does the defendant's own account raise the defense, so that the jury must
be charged on it? Reasonableness is the jury's to decide (*Hayes v. State*,
728 S.W.2d 804, 808), so it is taken as found. -/
def selfDefenseRaised (f : Encounter) : Bool := justified { f with foundReasonable := true }

/-- §§ 9.31(e) and 9.32(c): "A person who has a right to be present at the
location ..., who has not provoked the person ..., and who is not engaged in
criminal activity ... is not required to retreat". Note: no exception here for
a traffic offense. -/
def noRetreatRequired (f : Encounter) : Bool :=
  rightToBePresent f && !f.provoked && f.activity == .none

/-- §§ 9.31(f) and 9.32(d): when `noRetreatRequired`, "a finder of fact may not
consider whether the actor failed to retreat". Otherwise it may, as evidence on
reasonableness; the jury is not instructed on a duty to retreat (*Morales*). -/
def retreatMayBeConsidered (f : Encounter) : Bool := !noRetreatRequired f

/-! ## 4. § 9.33: defense of a third person

`s9_33` and `s9_33Words` apply today's §§ 9.31 and 9.32; `s9_33On` and
`s9_33WordsOn` (§ 7) apply the texts of the day. § 9.33 itself has read the same
since 1974 (the 1993 act struck only "of this code").

The `threat` is the encounter "under the circumstances as the actor reasonably
believes them to be": what threatens the third person, what is known about the
person threatening, and what the third person was doing (provocation, crime). -/

/-- What § 9.33(1) judges on the Court of Criminal Appeals' statement of the
test: the third person's circumstances with the actor's force. -/
def asThirdPerson (actor threat : Encounter) : Encounter :=
  { threat with capableOfDeathOrSBI := actor.capableOfDeathOrSBI,
                threatOnly := actor.threatOnly, onlyToWarn := actor.onlyToWarn }

/-- § 9.33(1)–(2) as the Court of Criminal Appeals states it: the question is
whether "the third person would be justified in defending himself" (*Morales v.
State*, 357 S.W.3d 1, 4). The third person's place, provocation and activity
count; only the force used is the actor's. `interventionNecessary` is (2): the
actor reasonably believes "his intervention is immediately necessary to protect
the third person". *Morales* did not decide whether the actor's own provocation
or crime also counts; it is not counted here. -/
def s9_33 (actor threat : Encounter) (interventionNecessary : Bool) : Bool :=
  interventionNecessary && justified (asThirdPerson actor threat)

/-- The threat's circumstances with the actor's own place, force and conduct:
"the actor would be justified ... to protect himself", taken word for word. -/
def inActorsPosition (actor threat : Encounter) : Encounter :=
  { threat with
    place := actor.place, capableOfDeathOrSBI := actor.capableOfDeathOrSBI,
    threatOnly := actor.threatOnly, onlyToWarn := actor.onlyToWarn,
    provoked := actor.provoked, abandonedAndOtherContinued := actor.abandonedAndOtherContinued,
    activity := actor.activity,
    soughtDiscussionUnlawfullyArmed := actor.soughtDiscussionUnlawfullyArmed,
    wouldNotHaveRetreated := actor.wouldNotHaveRetreated,
    otherUnlawfullyEnteringActorsHome := actor.otherUnlawfullyEnteringActorsHome }

/-- § 9.33 reading "the actor would be justified" as written. Not the Court of
Criminal Appeals' statement of the test; kept to show where the two differ. -/
def s9_33Words (actor threat : Encounter) (interventionNecessary : Bool) : Bool :=
  interventionNecessary && justified (inActorsPosition actor threat)

/-! ## 5. §§ 9.41–9.43: property -/

/-- The crimes § 9.42(2) names. -/
inductive PropertyCrime where
  | arson | burglary | robbery | aggravatedRobbery | theft | criminalMischief
  deriving DecidableEq, Repr

/-- Force to protect land or tangible, movable property. -/
structure Property where
  /-- The actor's own property; `false` for a third person's (§ 9.43). -/
  ownProperty : Bool := true
  /-- The one whose property it is was "in lawful possession". § 9.41(a) -/
  inLawfulPossession : Bool := true
  /-- The actor believed force was immediately necessary to prevent or end a
  trespass on the land or unlawful interference with the property (§ 9.41(a)),
  or to reenter or recover it (§ 9.41(b)). -/
  believedForceNecessary : Bool
  /-- The possessor had been unlawfully dispossessed. § 9.41(b) -/
  dispossessed : Bool := false
  /-- The force was used "immediately or in fresh pursuit" after that. -/
  freshPursuit : Bool := false
  /-- The actor believed the other had no claim of right. § 9.41(b)(1) -/
  believedNoClaimOfRight : Bool := false
  /-- Dispossession "by using force, threat, or fraud". § 9.41(b)(2) -/
  byForceThreatOrFraud : Bool := false
  /-- The actor believed deadly force was immediately necessary for one of the
  purposes of § 9.42(2). -/
  believedDeadlyNecessary : Bool := false
  /-- The crime the actor meant to prevent as imminent. § 9.42(2)(A) -/
  imminent : Option PropertyCrime := Option.none
  /-- The crime the other was "fleeing immediately after committing", escaping
  with the property. § 9.42(2)(B) -/
  fleeingAfter : Option PropertyCrime := Option.none
  /-- It was nighttime. The Code does not say which hours. -/
  nighttime : Bool
  /-- The actor believed the property "cannot be protected or recovered by any
  other means". § 9.42(3)(A) -/
  believedNoOtherMeans : Bool := false
  /-- The actor believed force short of deadly force would expose him or another
  "to a substantial risk of death or serious bodily injury". § 9.42(3)(B) -/
  believedOtherForceRisky : Bool := false
  /-- Finding of fact: those beliefs are ones an ordinary and prudent person
  would hold. -/
  foundReasonable : Bool
  /-- The actor reasonably believed the interference was "attempted or
  consummated theft of or criminal mischief to the tangible, movable property".
  § 9.43(1) -/
  theftOrMischief : Bool := false
  /-- The actor reasonably believed the third person asked for protection. § 9.43(2)(A) -/
  requested : Bool := false
  /-- ... that he had a legal duty to protect it. § 9.43(2)(B) -/
  legalDuty : Bool := false
  /-- The actor reasonably believed the third person was his spouse, parent, or
  child, resided with him, or was under his care. § 9.43(2)(C) -/
  familyOrCare : Bool := false
  deriving DecidableEq, Repr

/-- § 9.41(a): "to prevent or terminate the other's trespass on the land or
unlawful interference with the property". -/
def s9_41a (p : Property) : Bool :=
  p.inLawfulPossession && p.believedForceNecessary && p.foundReasonable

/-- § 9.41(b): to reenter or recover, immediately or in fresh pursuit. -/
def s9_41b (p : Property) : Bool :=
  p.dispossessed && p.freshPursuit && (p.believedNoClaimOfRight || p.byForceThreatOrFraud)
    && p.believedForceNecessary && p.foundReasonable

def s9_41 (p : Property) : Bool := s9_41a p || s9_41b p

/-- § 9.42(2)(A): "arson, burglary, robbery, aggravated robbery, theft during
the nighttime, or criminal mischief during the nighttime", imminent. -/
def s9_42_2A (p : Property) : Bool :=
  match p.imminent with
  | some .arson | some .burglary | some .robbery | some .aggravatedRobbery => true
  | some .theft | some .criminalMischief => p.nighttime
  | Option.none => false

/-- § 9.42(2)(B): fleeing "after committing burglary, robbery, aggravated
robbery, or theft during the nighttime". Read with "during the nighttime"
limiting theft only, as (2)(A) repeats it for each crime it limits;
`nighttimeModifiesAll` is the other reading. -/
def s9_42_2B (p : Property) (nighttimeModifiesAll : Bool := false) : Bool :=
  match p.fleeingAfter with
  | some .burglary | some .robbery | some .aggravatedRobbery => !nighttimeModifiesAll || p.nighttime
  | some .theft => p.nighttime
  | some .arson | some .criminalMischief | Option.none => false

/-- § 9.42: justified under § 9.41 (1), deadly force believed immediately
necessary for (2)(A) or (B), and (3)(A) or (B). -/
def s9_42 (p : Property) (nighttimeModifiesAll : Bool := false) : Bool :=
  s9_41 p && p.believedDeadlyNecessary && p.foundReasonable
    && (s9_42_2A p || s9_42_2B p nighttimeModifiesAll)
    && (p.believedNoOtherMeans || p.believedOtherForceRisky)

/-- § 9.43(1) or (2): when a third person's property may be protected. -/
def s9_43_1or2 (p : Property) : Bool :=
  p.theftOrMischief || p.requested || p.legalDuty || p.familyOrCare

/-- Force to protect the property: § 9.41 for one's own, § 9.43 for a third
person's. -/
def justifiedForProperty (p : Property) : Bool :=
  s9_41 p && (p.ownProperty || s9_43_1or2 p)

/-- Deadly force to protect the property: § 9.42 for one's own, § 9.43 for a
third person's. -/
def justifiedDeadlyForProperty (p : Property) : Bool :=
  s9_42 p && (p.ownProperty || s9_43_1or2 p)

/-! ## 6. § 8.02: mistake of fact -/

/-- What the actor says he was wrong about, when force or a shot kills someone. -/
inductive Matter where
  /-- Whether any person was there to be hit. -/
  | personThere
  /-- Whose home or premises it was. -/
  | whosePlace
  /-- Whether the person was an intruder or a resident. -/
  | otherIsIntruder
  /-- Whether an attack was coming. -/
  | attackComing
  deriving DecidableEq, Repr

/-- Does a mistake about this matter negate the culpability for a homicide that
is a result of conduct? (On whether § 8.02(a) reaches further than the culpable
mental state, see `CaseLaw.mistakeBeyondMentalState`.) Murder is committed by one who "intentionally or
knowingly causes the death of an individual" (§ 19.02(b)(1)): a person who
believes no one is there intends no one's death. A mistake about whose home it
is, or why the other is there, leaves the intent to kill in place; it bears on
justification instead. -/
def negatesCulpability (m : Matter) : Bool := m == .personThere

/-- The mistake claimed. -/
structure Mistake where
  mistakenAbout : List Matter
  /-- Finding of fact: the mistaken belief was reasonable. -/
  foundReasonable : Bool
  deriving DecidableEq, Repr

/-- The evidence raises § 8.02 when the belief, "if accepted as true", negates
the culpability (*Granger v. State*, 3 S.W.3d 36, 41). Reasonableness is left
to the jury. -/
def mistakeRaised (m : Mistake) : Bool := m.mistakenAbout.any negatesCulpability

/-- § 8.02(a): "formed a reasonable belief about a matter of fact if his mistaken
belief negated the kind of culpability required". -/
def s8_02a (m : Mistake) : Bool := mistakeRaised m && m.foundReasonable

/-- § 8.02 as it has read since 1 September 1994; `none` before. -/
def mistakeRaisedOn (committed : Day) (m : Mistake) : Option Bool :=
  if date 1994 9 1 ≤ committed then some (mistakeRaised m) else Option.none

/-- Whether the defense is made out, under § 8.02 as it read on the day. -/
def s8_02aOn (committed : Day) (m : Mistake) : Option Bool :=
  if date 1994 9 1 ≤ committed then some (s8_02a m) else Option.none

inductive Homicide where
  | murder | manslaughter | criminallyNegligentHomicide
  deriving DecidableEq, Repr

/-- §§ 19.02(b)(1), 19.04(a), 19.05(a). -/
def homicideOf : Culpability → Homicide
  | .intentional | .knowing => .murder
  | .reckless => .manslaughter
  | .criminalNegligence => .criminallyNegligentHomicide

/-- The homicide left after a § 8.02 claim, with the culpability found: none of
that kind if the mistake is a defense. -/
def homicideAfterMistake (c : Culpability) (m : Mistake) : Option Homicide :=
  if s8_02a m then Option.none else some (homicideOf c)

/-- `homicideAfterMistake` under § 8.02 as it read on the day; `none` before
1 September 1994, `some none` when the mistake leaves no homicide of that kind. -/
def homicideAfterMistakeOn (committed : Day) (c : Culpability) (m : Mistake) :
    Option (Option Homicide) :=
  if date 1994 9 1 ≤ committed then some (homicideAfterMistake c m) else Option.none

/-! ## 7. The texts of 1 January 1974 to 31 August 2007 -/

inductive Version where
  /-- The 1973 Code (Acts 1973, ch. 399). Until 1 September 1983 § 9.32 named
  "rape, aggravated rape" where it later named sexual assault and aggravated
  sexual assault: for those years `ViolentCrime.sexualAssault` and
  `aggravatedSexualAssault` stand for the two rape offenses. -/
  | v1974
  /-- Acts 1993, ch. 900. -/
  | v1994
  /-- Acts 1995, chs. 190 and 235. -/
  | v1995
  /-- S.B. 378 (2007). -/
  | v2007
  deriving DecidableEq, Repr

def Version.since : Version → Day
  | .v1974 => date 1974 1 1
  | .v1994 => date 1994 9 1
  | .v1995 => date 1995 9 1
  | .v2007 => date 2007 9 1

def Version.all : List Version := [.v1974, .v1994, .v1995, .v2007]

/-- The version in force on day `d`: the latest that took effect on or before it. -/
def versionOn (d : Day) : Option Version := inForceOn Version.since Version.all d

/-- Former § 9.31(a): no presumption. (b)–(d) read as now. -/
def s9_31a_1995 (f : Encounter) : Bool :=
  !s9_31b f && f.believedForceNecessary && f.foundReasonable

/-- Former § 9.32: (a)(2) "if a reasonable person in the actor's situation would
not have retreated", not applied, by former (b), against one committing
unlawful entry in the actor's habitation. -/
def s9_32a_1995 (f : Encounter) : Bool :=
  s9_31a_1995 f && (f.wouldNotHaveRetreated || f.otherUnlawfullyEnteringActorsHome)
    && ((f.believedDeadlyNecessary || f.believedImminent.isSome) && f.foundReasonable)

/-- §§ 9.31 and 9.32 as the 1995 acts left them. -/
def justified_1995 (f : Encounter) : Bool :=
  if deadlyForce f then s9_32a_1995 f else s9_31a_1995 f

/-- The text of each version. The two before 1 September 1995 are the 1995 text
less what it added: before then there was no unlawful-entry exception to the
retreat condition, and before 1 September 1994 no § 9.31(b)(5) either. -/
def justifiedIn (v : Version) (f : Encounter) : Bool :=
  match v with
  | .v1974 => justified_1995
      { f with soughtDiscussionUnlawfullyArmed := false, otherUnlawfullyEnteringActorsHome := false }
  | .v1994 => justified_1995 { f with otherUnlawfullyEnteringActorsHome := false }
  | .v1995 => justified_1995 f
  | .v2007 => justified f

/-- The `committed` day of the functions below: the earliest day on which an
element of the offense (§ 1.07(a)(22): "the forbidden conduct", "the required
culpability", "any required result", "the negation of any exception") occurred.
"an offense is committed before the effective date of this Act if any element of
the offense occurs before the effective date" (S.B. 378 (2007) SECTION 5(a);
S.B. 1067 (1993) § 1.18(a) says the same). -/
def offenseCommitted (conduct : Day) (otherElements : List Day) : Day :=
  otherElements.foldl (fun a b => a.earlier b) conduct

/-- The presumption on the day: the texts before 2007 had none. -/
def presumedOn (committed : Day) (f : Encounter) : Option Bool :=
  (versionOn committed).map fun v => v == .v2007 && presumed f

/-- The justification under the text in force on the day; `none` before 1974. -/
def justifiedOn (committed : Day) (f : Encounter) : Option Bool :=
  (versionOn committed).map (justifiedIn · f)

/-- `selfDefenseRaised` under the text in force on the day. Whether "a reasonable
person in the actor's situation would not have retreated" was for the jury as
reasonableness is, so both are taken as found; the 2007 text does not ask the
first. -/
def selfDefenseRaisedOn (committed : Day) (f : Encounter) : Option Bool :=
  justifiedOn committed { f with foundReasonable := true, wouldNotHaveRetreated := true }

/-- § 9.33(1) takes its test from §§ 9.31 and 9.32, so `s9_33` under the texts
in force on the day; `none` before 1974. Before 1 September 2007 the retreat
findings, like the rest of `threat`, are the third person's. -/
def s9_33On (committed : Day) (actor threat : Encounter) (interventionNecessary : Bool) :
    Option Bool :=
  (justifiedOn committed (asThirdPerson actor threat)).map (interventionNecessary && ·)

/-- `s9_33Words` under the texts in force on the day. The retreat findings are
the actor's. -/
def s9_33WordsOn (committed : Day) (actor threat : Encounter) (interventionNecessary : Bool) :
    Option Bool :=
  (justifiedOn committed (inActorsPosition actor threat)).map (interventionNecessary && ·)

/-! ## 8. Statements -/

/-- The presumption makes a belief reasonable; it does not supply one. -/
theorem presumption_does_not_supply_the_belief (f : Encounter)
    (h : f.believedForceNecessary = false) : justified f = false := by
  simp [justified, s9_32a, s9_31a, h]

/-- When the presumption applies, the jury's view of reasonableness does not
matter (outside an arrest). -/
theorem presumption_replaces_reasonableness (f : Encounter)
    (h : presumed f = true) (ha : f.resistingKnownArrest = false) :
    justified { f with foundReasonable := false } = justified f := by
  have b : ∀ r, s9_31b { f with foundReasonable := r }
      = (f.verbalProvocationOnly || f.consented || s9_31b4 f || f.soughtDiscussionUnlawfullyArmed) := by
    intro r
    simp [s9_31b, s9_31b1, s9_31b2, s9_31b3, s9_31b4, s9_31b5, ha]
  have p : ∀ r, presumed { f with foundReasonable := r } = true := fun _ => h
  have k : ∀ r, s9_31a { f with foundReasonable := r }
        = (!(f.verbalProvocationOnly || f.consented || s9_31b4 f || f.soughtDiscussionUnlawfullyArmed)
            && f.believedForceNecessary) ∧
      s9_32a2A { f with foundReasonable := r } = f.believedDeadlyNecessary ∧
      s9_32a2B { f with foundReasonable := r } = f.believedImminent.isSome := by
    intro r
    simp [s9_31a, s9_32a2A, s9_32a2B, b r, p r]
  have e : justified { f with foundReasonable := false }
      = justified { f with foundReasonable := f.foundReasonable } := by
    have d : ∀ r, deadlyForce { f with foundReasonable := r } = deadlyForce f := fun _ => rfl
    simp only [justified, s9_32a, d, (k false).1, (k false).2.1, (k false).2.2,
      (k f.foundReasonable).1, (k f.foundReasonable).2.1, (k f.foundReasonable).2.2]
  exact e

/-- A person speeding when attacked by a forcible intruder keeps the presumption
((a)(3) excepts traffic offenses) but is outside (e) and (c), which do not. -/
theorem traffic_offense_keeps_presumption_not_no_retreat :
    let f : Encounter :=
      { place := .publicPlace, capableOfDeathOrSBI := true, believedForceNecessary := true,
        believedDeadlyNecessary := true, foundReasonable := false, knewForcibleEntry := true,
        activity := .trafficClassC }
    presumed f = true ∧ justified f = true ∧ retreatMayBeConsidered f = true := by decide

/-- § 9.32(a)(1) requires § 9.31. A robbery believed imminent satisfies
(a)(2)(B), but the actor is justified only with the § 9.31(a) belief as well. -/
theorem imminent_crime_fails_a1_without_force_belief :
    let f : Encounter :=
      { place := .publicPlace, capableOfDeathOrSBI := true, believedForceNecessary := false,
        believedImminent := some .robbery, foundReasonable := true, knewCrime := some .robbery }
    s9_32a2B f = true ∧ justified f = false ∧
      justified { f with believedForceNecessary := true } = true := by decide

/-- Verbal provocation alone justifies nothing, whatever the belief. -/
theorem words_alone (f : Encounter) (h : f.verbalProvocationOnly = true) :
    justified f = false := by
  simp [justified, s9_32a, s9_31a, s9_31b, s9_31b1, h]

-- A robber who only speaks, telling an armed companion to shoot: not verbal
-- provocation alone, so §§ 9.31(a) and 9.32 decide.
example : justified
    { place := .publicPlace, capableOfDeathOrSBI := true, believedForceNecessary := true,
      believedDeadlyNecessary := true, foundReasonable := true, knewCrime := some .robbery,
      verbalProvocationOnly := false } = true := by decide

/-- A warning display of a gun is judged under § 9.31, the same act without that
purpose under § 9.32. -/
theorem warning_display_is_not_deadly :
    let f : Encounter :=
      { place := .publicPlace, capableOfDeathOrSBI := true, threatOnly := true, onlyToWarn := true,
        believedForceNecessary := true, foundReasonable := true }
    justified f = true ∧ justified { f with onlyToWarn := false } = false := by decide

/-- A daytime burglar fleeing with the property: within § 9.42(2)(B) if "during
the nighttime" limits only theft, outside it if it limits the whole list. -/
theorem fleeing_clause_two_readings :
    let p : Property :=
      { believedForceNecessary := true, believedDeadlyNecessary := true, fleeingAfter := some .burglary,
        nighttime := false, believedNoOtherMeans := true, foundReasonable := true }
    s9_42 p = true ∧ s9_42 p (nighttimeModifiesAll := true) = false := by decide

/-- (2)(B) lists no arson and no criminal mischief: one fleeing after either is
never within it. -/
theorem fleeing_arsonist_not_covered (p : Property) (all : Bool)
    (h : p.fleeingAfter = some .arson ∨ p.fleeingAfter = some .criminalMischief) :
    s9_42_2B p all = false := by
  cases h with
  | inl h => simp [s9_42_2B, h]
  | inr h => simp [s9_42_2B, h]

/-- § 9.42(3) is required on top of everything else. -/
theorem no_deadly_force_for_property_with_another_way (p : Property)
    (hm : p.believedNoOtherMeans = false) (hr : p.believedOtherForceRisky = false) :
    s9_42 p = false := by
  simp [s9_42, hm, hr]

/-- The two readings of § 9.33 part when the third person started the fight and
the actor did not: the court's denies the justification, the words' gives it. -/
theorem third_person_two_readings :
    let actor : Encounter :=
      { place := .publicPlace, capableOfDeathOrSBI := false, believedForceNecessary := true,
        foundReasonable := true }
    let threat : Encounter := { actor with provoked := true }
    s9_33 actor threat true = false ∧ s9_33Words actor threat true = true := by decide

theorem versionOn_boundaries :
    versionOn (date 2007 8 31) = some .v1995 ∧ versionOn (date 2007 9 1) = some .v2007 ∧
      versionOn (date 1995 9 1) = some .v1995 ∧ versionOn (date 1995 8 31) = some .v1994 ∧
      versionOn (date 1994 9 1) = some .v1994 ∧ versionOn (date 1994 8 31) = some .v1974 ∧
      versionOn (date 1974 1 1) = some .v1974 ∧ versionOn (date 1973 12 31) = Option.none := by decide

/-- § 9.31(b)(5), added by the 1993 act: before 1 September 1994, going armed to
seek an explanation did not by itself take away the justification
(*Young v. State*, Tex. Crim. App. 1975). -/
theorem armed_discussion_before_and_after_1994 :
    let f : Encounter :=
      { place := .elsewhereWithPermission, capableOfDeathOrSBI := true, believedForceNecessary := true,
        believedDeadlyNecessary := true, foundReasonable := false,
        soughtDiscussionUnlawfullyArmed := true }
    selfDefenseRaisedOn (date 1994 8 31) f = some true ∧
      selfDefenseRaisedOn (date 1994 9 1) f = some false := by decide

/-- The unlawful-entry exception to the retreat condition is in the 1995 text
and not the ones before it. -/
theorem unlawful_entry_exception_from_1995 :
    let f : Encounter :=
      { place := .ownPremises, capableOfDeathOrSBI := true, believedForceNecessary := true,
        believedDeadlyNecessary := true, foundReasonable := true,
        otherUnlawfullyEnteringActorsHome := true }
    justifiedOn (date 1995 8 31) f = some false ∧ justifiedOn (date 1995 9 1) f = some true := by
  decide

/-- Under today's text the dated question is `selfDefenseRaised`. -/
theorem selfDefenseRaisedOn_2007 (f : Encounter) :
    selfDefenseRaisedOn (date 2007 9 1) f = some (selfDefenseRaised f) := by
  rfl

/-- S.B. 378 in one case: deadly force on a street against a deadly attack,
where the finder of fact thinks a reasonable person would have walked away. -/
theorem retreat_before_and_after_2007 :
    let f : Encounter :=
      { place := .publicPlace, capableOfDeathOrSBI := true, believedForceNecessary := true,
        believedDeadlyNecessary := true, foundReasonable := true }
    justifiedOn (date 2007 8 31) f = some false ∧ justifiedOn (date 2007 9 1) f = some true := by
  decide

-- § 9.33 takes the retreat condition with § 9.32: deadly force for a third
-- person, where a reasonable person would have retreated.
example :
    let t : Encounter :=
      { place := .publicPlace, capableOfDeathOrSBI := true, believedForceNecessary := true,
        believedDeadlyNecessary := true, foundReasonable := true }
    s9_33On (date 2007 8 31) t t true = some false ∧
      s9_33On (date 2007 9 1) t t true = some true ∧
      s9_33WordsOn (date 2007 8 31) t t true = some false ∧
      s9_33WordsOn (date 2007 9 1) t t true = some true := by decide

-- Before 2007 the two readings also differ on whose retreat is asked about.
example :
    let t : Encounter :=
      { place := .publicPlace, capableOfDeathOrSBI := true, believedForceNecessary := true,
        believedDeadlyNecessary := true, foundReasonable := true }
    let actor : Encounter := { t with wouldNotHaveRetreated := true }
    s9_33On (date 2007 8 31) actor t true = some false ∧
      s9_33WordsOn (date 2007 8 31) actor t true = some true := by decide

-- Shot on a street on 31 August 2007, death on 2 September: the former law.
example :
    let f : Encounter :=
      { place := .publicPlace, capableOfDeathOrSBI := true, believedForceNecessary := true,
        believedDeadlyNecessary := true, foundReasonable := true }
    offenseCommitted (date 2007 8 31) [date 2007 9 2] = date 2007 8 31 ∧
      justifiedOn (offenseCommitted (date 2007 8 31) [date 2007 9 2]) f = some false := by decide

/-! ## 9. Citations -/

def cites : List (Code × String) :=
  [(.PE, "8.02"), (.PE, "9.01"), (.PE, "9.02"), (.PE, "9.04"), (.PE, "9.31"), (.PE, "9.32"),
   (.PE, "9.33"), (.PE, "9.41"), (.PE, "9.42"), (.PE, "9.43"), (.PE, "1.07"), (.PE, "2.03"),
   (.PE, "2.05"), (.PE, "6.03"), (.PE, "19.02"), (.PE, "19.04"), (.PE, "19.05"), (.PE, "30.01"),
   (.PE, "46.02"), (.PE, "46.05")]

#guard citesExist cites

/-- `justifiedOn` accounts for the changes to §§ 9.31 and 9.32 since 1 January
1974 (and the definitions S.B. 378 added to § 9.01). §§ 46.02, 46.05 and 1.07 are read only for
words a case enters as facts. -/
def versioned : List (Code × String) := [(.PE, "9.01"), (.PE, "9.31"), (.PE, "9.32")]

/-! ## 10. Questions for case law -/

namespace CaseLaw

/-- `s9_42_2B`; the witness `fleeing_clause_two_readings`. -/
def nighttimeInFleeingClause : OpenQuestion where
  sections := [(.PE, "9.42")]
  question := "In § 9.42(2)(B), does 'during the nighttime' limit only theft, or also burglary, \
    robbery and aggravated robbery?"
  assumed := "Only theft (`s9_42_2B` with its default)."

theorem nighttimeInFleeingClause_settled : Settled nighttimeInFleeingClause := sorry

/-- `s9_33` and `s9_33Words`; the witness `third_person_two_readings`.
*Morales v. State*, 357 S.W.3d 1, states and applies the third-person test
without discussing the words "the actor". A `Ruling` can replace this stub once
the opinion's text is in the case-law corpus. -/
def whoseJustification : OpenQuestion where
  sections := [(.PE, "9.33")]
  question := "When only the third person (or only the actor) provoked or was committing a crime, \
    does § 9.33(1) ask whether the actor would be justified, as it says, or whether the third \
    person would be, as the Court of Criminal Appeals states it (Morales v. State, 357 S.W.3d 1)?"
  assumed := "The third person, as Morales states it (`s9_33`); the actor's own provocation or crime \
    is not counted. Before 1 September 2007 the retreat finding is likewise the third person's \
    (`s9_33On`). The words' reading is kept as `s9_33Words` and `s9_33WordsOn`."

theorem whoseJustification_settled : Settled whoseJustification := sorry

/-- `Encounter.believedForceNecessary`; the witness
`imminent_crime_fails_a1_without_force_belief`. § 9.32(a)(2)(B) lists robbery,
which can be committed by threat; (a)(1) goes through § 9.31(a), which names
only "use or attempted use of unlawful force". -/
def threatAsUseOfForce : OpenQuestion where
  sections := [(.PE, "9.31"), (.PE, "9.32")]
  question := "Is a threat, such as a robbery by threat with no force used or attempted, itself a \
    'use or attempted use of unlawful force' under § 9.31(a), so that § 9.32(a)(1) is met?"
  assumed := "No, not the threat by itself: `believedForceNecessary` is true only where the actor \
    believed force was needed against force being used or attempted."

theorem threatAsUseOfForce_settled : Settled threatAsUseOfForce := sorry

/-- The `knew...` fields when the actor was mistaken about whose home it was.
*Guyger v. State* (Tex. App.—Dallas, 17 November 2021, not designated for
publication; review refused 30 March 2022) rejected the presumption on evidence
that the other had not in fact entered the actor's home. -/
def mistakenPremises : OpenQuestion where
  sections := [(.PE, "9.32"), (.PE, "9.31"), (.PE, "8.02")]
  question := "Can a reasonable but mistaken belief that another's home is one's own give the \
    actor 'reason to believe' that the resident had unlawfully and with force entered 'the actor's \
    occupied habitation'?"
  assumed := "The words ask what the actor knew or had reason to believe, so it can; whether the \
    actor had that reason is a finding of fact (`knewForcibleEntry`)."

theorem mistakenPremises_settled : Settled mistakenPremises := sorry

/-- `negatesCulpability`. The court of appeals in *Guyger* held that a mistake
about whose home it was "plays no role in self-defense". Two judges of the
Court of Criminal Appeals, dissenting from the refusal of review (PD-0918-21,
30 March 2022), wrote that no majority of that court has decided whether
§ 8.02(a) reaches further than the culpable mental state. -/
def mistakeBeyondMentalState : OpenQuestion where
  sections := [(.PE, "8.02")]
  question := "Does § 8.02(a) reach a mistake that negates no culpable mental state of the offense \
    but bears on a justification, such as a mistake about whose home it was?"
  assumed := "No: only a mistake that negates intent or knowledge counts under § 8.02 \
    (`negatesCulpability`); other mistakes count only inside §§ 9.31–9.32, in what the actor \
    reasonably believed."

theorem mistakeBeyondMentalState_settled : Settled mistakeBeyondMentalState := sorry

/-- `rightToBePresent`. Raised by the same dissent in *Guyger*. -/
def mistakenRightToBePresent : OpenQuestion where
  sections := [(.PE, "9.31"), (.PE, "9.32"), (.PE, "8.02")]
  question := "Does a reasonable but mistaken belief that one is in one's own home give the 'right \
    to be present at the location' of §§ 9.31(e) and 9.32(c)?"
  assumed := "No: the words ask for a right, not a belief (`rightToBePresent` reads the place as \
    it was)."

theorem mistakenRightToBePresent_settled : Settled mistakenRightToBePresent := sorry

end CaseLaw

end TxLaw.Rules.PE.SelfDefense
