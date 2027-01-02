import TxLaw.Rules.Core

/-!
# Penal Code §§ 22.01, 22.02, 22.04: assault, aggravated assault, injury to a child

From the official text (current through 2025). Three questions are computed,
each for **one victim** and the day of the offense:

* `simpleGradeOn` – is it assault under § 22.01, and of what grade;
* `aggravatedGradeOn` – is it aggravated assault under § 22.02, and first or second degree;
* `injuryGradeOn` – is it injury to a child, elderly or disabled individual
  under § 22.04, of what grade, and does a defense stated in § 22.04 apply.

Each answers `offense g`, `noOffense`, or `notModelled` (the text of that day
is not written here; never read `notModelled` as an acquittal).

**What courts decide that the definitions follow.**
* Impeding breathing or circulation is bodily injury in itself (*Marshall v.
  State*, 479 S.W.3d 840 (Tex. Crim. App. 2016)).
* Bodily-injury assault and injury to a child are result offenses: the mental
  state is the one as to the injury (*Landrian v. State*, 268 S.W.3d 532
  (2008); *Alvarado v. State*, 704 S.W.2d 36 (1985)). So `injuryMens`.
* "Serious bodily injury" and "deadly weapon" are alternative aggravators of one
  aggravated assault, not two offenses (*Landrian*).
* A knife, or anything else not made to inflict harm, is deadly only if capable
  of causing death or serious bodily injury as used or intended to be used
  (*Alvarez v. State*, 566 S.W.2d 612 (1978), linoleum knife).
* "14 years of age or younger" takes in the whole of the fourteenth year
  (*Phillips v. State*, 588 S.W.2d 378 (1979)). Ages are completed years.
* Before 1 September 1989, "by act or omission" in § 22.04 did not itself give
  anyone a duty: § 6.01(c) asked for a statute that did, and having taken on a
  victim's care was not enough (*Billingslea v. State*, 780 S.W.2d 271 (1989);
  *Florio v. State*, 784 S.W.2d 415 (1990)). So `s2204b` counts `assumedCare`
  only from 1989, and `legalDuty` before then means a statutory duty.

**Where the text of a day comes from.** The 1 September 1994 text of all three
sections from the enrolled S.B. 1067 (73rd Legislature); later changes from
the struck and underlined words of the enrolled bills in
`data/raw/session-laws`. The 1974 texts of § 22.02 (to 31 August 1979) and
§ 22.04 (to 28 August 1977) are as quoted in *Allen v. State* (1976), *Teal v.
State* (1976), *Vaughn v. State* (1975) and *Montelongo v. State* (1984).
The § 22.04 text of 1 September 1991 to 31 August 1994 is S.B. 1067 with its
underlined words taken out and its struck words put back. For the elements of §
22.04 before that, subsection (a) of 1977, 1979 and 1981 and subsections (a),
(b) and (d) of 1989 are as quoted in *Cockrell v. State*, No. PD-0760-24 (Tex.
Crim. App. Aug. 20, 2025) (Finley, J., dissenting); *Florio* quotes the 1981 (a)
to the same effect.

**Not modelled** (`notModelled`): any § 22.01 grade before 1 September 1994;
§ 22.02 from 1 September 1979 to 31 August 1994; the grade under § 22.04 from
29 August 1977 to 31 August 1991 (its punishment subsections are not at hand;
the elements, `s2204a`, are written); omissions under the 1974 § 22.04. From 1 September 1995 to 31 August
2003 the 1995 ch. 659 and 1999 ch. 1158 amendments to § 22.01 were not read,
so a family-violence prior, a government contractor, a security officer or a
sports participant in that window is `notModelled`.

**Also not modelled.** Whether the facts were proved; parties and attempt;
consent (§ 22.06) and the justifications of chapter 9 (see `SelfDefense`);
lesser included offenses and double jeopardy; punishment enhancements; §
22.01(e)(1)'s 2013 addition of emergency room personnel and the other role
definitions (a role is given as a finding); the pre-2023 words of § 22.01(b-1)
requiring the officer to be "at a civil commitment facility"; the "exploitation"
injury of § 22.04 (2005–2011); § 22.04(j)'s contents of a written notice. This
is a reading aid, not legal advice.

**Increases not computed here.** § 12.47 (bias), § 12.49 (a controlled
substance given to the victim) and, for § 22.01 only, § 12.50 (disaster or
evacuation area) can raise these grades. For an offense on or after February
6, 2024, apply `TxLaw.Rules.PE.PunishmentIncreases.punishment` to the grade.
-/

namespace TxLaw.Rules.PE.AssaultGrading

/-! ## 1. Types -/

/-- The day whose text is "current": the 2025 amendments' effective date. -/
def current : Day := date 2025 9 1

/-- Had the text that took effect on `start` done so by day `d`? -/
def since (start d : Day) : Bool := decide (start ≤ d)

/-- "Intentionally or knowingly". -/
def intentOrKnow (m : Option Culpability) : Bool := m == some .intentional || m == some .knowing

/-- "Intentionally, knowingly, or recklessly". -/
def atLeastReckless (m : Option Culpability) : Bool := intentOrKnow m || m == some .reckless

/-- What the person hurt suffered. -/
structure Injury where
  /-- "Physical pain", § 1.07(a)(8). -/
  pain : Bool := false
  illness : Bool := false
  /-- "Any impairment of physical condition" (a cut, a bruise, a broken bone). -/
  impairment : Bool := false
  /-- Normal breathing or circulation of the blood impeded "by applying pressure
  to the person's throat or neck or by blocking the person's nose or mouth". -/
  impededBreathing : Bool := false
  /-- The four limbs of "serious bodily injury", § 1.07(a)(46). -/
  substantialRiskOfDeath : Bool := false
  death : Bool := false
  seriousPermanentDisfigurement : Bool := false
  protractedLossOrImpairment : Bool := false
  /-- "Serious mental deficiency, impairment, or injury", § 22.04(a)(2). -/
  seriousMental : Bool := false
  /-- "Serious physical ... deficiency or impairment" and "deformity": words of §
  22.04 before 1 September 1994. -/
  seriousPhysicalDeficiency : Bool := false
  deformity : Bool := false
  /-- "Disfigurement", serious or not: § 22.04 from 29 August 1977 to 31 August
  1994. -/
  disfigurement : Bool := false
  /-- "A traumatic brain or spine injury", § 22.02(b)(1)(B). Itself bodily
  injury. -/
  brainOrSpineInjury : Bool := false
  /-- "... that results in a persistent vegetative state or irreversible
  paralysis". With `brainOrSpineInjury`, serious bodily injury. -/
  vegetativeOrParalysis : Bool := false
  deriving DecidableEq, Repr

/-- The object in the actor's hand, if any. -/
structure Weapon where
  /-- Used or exhibited during the assault (pointing or brandishing it is use). -/
  usedOrExhibited : Bool := false
  firearm : Bool := false
  /-- "Manifestly designed, made, or adapted for the purpose of inflicting death
  or serious bodily injury". -/
  madeToInflictHarm : Bool := false
  /-- "In the manner of its use or intended use is capable of causing death or
  serious bodily injury". -/
  capableAsUsed : Bool := false
  deriving DecidableEq, Repr

/-- What the person assaulted was, as the sections name them. -/
inductive Role where
  | publicServant | peaceOfficer | judge | governmentContractor | securityOfficer
  | emergencyServices | processServer | hospitalPersonnel | utilityWorker
  | sportsParticipant | civilCommitmentOfficer | civilCommitmentContractor
  deriving DecidableEq, Repr

/-- The relationship to the defendant (Family Code §§ 71.0021(b), 71.003, 71.005). -/
inductive Tie where
  /-- Affinity. -/
  | spouse | formerSpouse | consanguinityOrAffinity | parentsOfSameChild | foster
  /-- "Persons living together in the same dwelling". -/
  | household
  /-- "A continuing relationship of a romantic or intimate nature". -/
  | dating
  deriving DecidableEq, Repr

/-- The conditions of § 22.04(c)(3)(A). -/
inductive Condition where
  | autism | developmental | intellectual | severeEmotionalDisturbance
  | traumaticBrainInjury | mentalIllness
  deriving DecidableEq, Repr

/-- The person assaulted or injured. -/
structure Victim where
  age : Nat := 30
  condition : Option Condition := none
  /-- "Substantially unable to protect the person's self from harm or to provide
  food, shelter, or medical care for the person's self" by reason of age,
  disease, defect or injury. -/
  unableToProtectSelf : Bool := false
  tie : Option Tie := none
  roles : List Role := []
  /-- The actor knew the role (for a contractor: knew the person was authorized). -/
  actorKnewRole : Bool := false
  /-- The actor "reasonably should know" it (utility workers). -/
  actorShouldHaveKnownRole : Bool := false
  /-- "Wearing a distinctive uniform or badge" showing the role. -/
  uniformOrBadge : Bool := false
  /-- Was carrying out the duty or service of the role at the time. -/
  performingDuty : Bool := false
  /-- The official act then being done was found lawful. -/
  dutyLawful : Bool := true
  /-- The assault was "in retaliation or on account of" the person's duty,
  service or official power. -/
  retaliation : Bool := false
  /-- "In retaliation against or on account of the service of another as a
  witness, prospective witness, informant, or person who has reported ... a crime". -/
  witnessRetaliation : Bool := false
  onHospitalProperty : Bool := false
  pregnant : Bool := false
  actorKnewPregnant : Bool := false
  deriving DecidableEq, Repr

/-- The actor. -/
structure Actor where
  publicServantUnderColor : Bool := false
  sportsParticipant : Bool := false
  committedToCivilCommitmentFacility : Bool := false
  /-- Committed the assault in the course of an offense under § 20.05(a)(2). -/
  inCourseOfSmuggling : Bool := false
  /-- Acted "to force the individual to have an abortion". -/
  toForceAbortion : Bool := false
  deriving DecidableEq, Repr

/-- The offense of a prior conviction. -/
inductive PriorOffense where
  /-- § 22.01. -/
  | assault
  | otherChapter22 | chapter19 | s2003 | s2004 | s2111 | s2511
  /-- § 25.07, saying whether the violation was family violence under (a)(1). -/
  | s2507 (familyViolence : Bool)
  | s25072 (familyViolence : Bool)
  | other
  deriving DecidableEq, Repr

/-- A prior conviction. Another state's conviction for a substantially similar
offense is entered as that offense (§ 22.01(f)(2)). -/
structure Prior where
  offense : PriorOffense := .assault
  /-- Committed against a family member, household member or dating partner. -/
  againstFamily : Bool := true
  /-- Adjudged guilty, or pleaded guilty or nolo contendere for deferred adjudication. -/
  adjudged : Bool := true
  deriving DecidableEq, Repr

/-- The facts § 22.02(b)(3) asks about a shot fired from or near a vehicle. -/
structure DriveBy where
  inMotorVehicle : Bool := true
  /-- "Directly en route to or from" one (2025). -/
  enRouteToOrFrom : Bool := false
  /-- "Knowingly discharges a firearm at or in the direction of a habitation, building, or vehicle". -/
  firedAtStructureOrVehicle : Bool := true
  /-- "Is reckless as to whether the habitation, building, or vehicle is occupied". -/
  recklessAsToOccupied : Bool := true
  damagedProperty : Bool := false
  placedInFearOfSeriousInjury : Bool := false
  deriving DecidableEq, Repr

/-- One assaultive act against one person. -/
structure Facts where
  injury : Injury := {}
  /-- Mental state as to causing the injury. -/
  injuryMens : Option Culpability := none
  /-- By words or conduct threatened the other with bodily injury about to happen. -/
  threatened : Bool := false
  threatMens : Option Culpability := none
  /-- The person threatened was aware of the threat. -/
  threatPerceived : Bool := true
  /-- Caused physical contact with the other. -/
  contact : Bool := false
  contactMens : Option Culpability := none
  /-- "Knows or should reasonably believe that the other will regard the contact
  as offensive or provocative". -/
  knewContactOffensive : Bool := false
  weapon : Weapon := {}
  victim : Victim := {}
  actor : Actor := {}
  priors : List Prior := []
  driveBy : Option DriveBy := none
  /-- Persons to whom a firearm was discharged to cause, or to try to cause,
  serious bodily injury or death (§ 1.07(a)(30-a)). -/
  shotAtPersons : Nat := 0
  /-- Those shootings were one criminal transaction, or one scheme. -/
  sameTransactionOrScheme : Bool := true
  deriving DecidableEq, Repr

/-- What a section says of the facts. -/
inductive Outcome where
  | notModelled
  | noOffense
  | offense (g : Grade)
  deriving DecidableEq, Repr

/-! ## 2. Definitions from §§ 1.07 and 22.04(c) -/

/-- § 1.07(a)(46): "bodily injury that creates a substantial risk of death or
that causes death, serious permanent disfigurement, or protracted loss or
impairment of the function of any bodily member or organ." A traumatic brain or
spine injury resulting in a persistent vegetative state or irreversible
paralysis (§ 22.02(b)(1)(B)) is a protracted loss or impairment of function. -/
def seriousBodilyInjury (i : Injury) : Bool :=
  i.substantialRiskOfDeath || i.death || i.seriousPermanentDisfigurement ||
    i.protractedLossOrImpairment || (i.brainOrSpineInjury && i.vegetativeOrParalysis)

/-- § 1.07(a)(8): "physical pain, illness, or any impairment of physical
condition"; impeding breathing is one such impairment (*Marshall*), and so is a
traumatic brain or spine injury. -/
def bodilyInjury (i : Injury) : Bool :=
  i.pain || i.illness || i.impairment || i.impededBreathing || i.brainOrSpineInjury ||
    seriousBodilyInjury i

/-- § 1.07(a)(17): "(A) a firearm or anything manifestly designed, made, or
adapted for the purpose of inflicting death or serious bodily injury; or (B)
anything that in the manner of its use or intended use is capable of causing
death or serious bodily injury." -/
def deadlyWeapon (w : Weapon) : Bool := w.firearm || w.madeToInflictHarm || w.capableAsUsed

/-- "Uses or exhibits a deadly weapon". -/
def weaponUsed (x : Facts) : Bool := x.weapon.usedOrExhibited && deadlyWeapon x.weapon

/-- § 22.04(c)(1): "'Child' means a person 14 years of age or younger." -/
def child (v : Victim) : Bool := v.age ≤ 14

/-- § 22.04(c)(2): "a person 65 years of age or older." -/
def elderly (v : Victim) : Bool := 65 ≤ v.age

/-- § 22.04(c)(3): "a person: (A) with one or more of the following: [the six
listed conditions]; or (B) who otherwise by reason of age or physical or mental
disease, defect, or injury is substantially unable to protect the person's self
from harm or to provide food, shelter, or medical care for the person's self."
Before 1 September 2015 (the words H.B. 1286 struck): "a person older than 14
years of age who by reason of age or physical or mental disease, defect, or
injury is substantially unable to protect himself from harm or to provide food,
shelter, or medical care for himself". From then the listed conditions count by
themselves (mental illness from 2017), and the age floor is gone. -/
def disabled (v : Victim) (d : Day := current) : Bool :=
  if since (date 2015 9 1) d then
    v.unableToProtectSelf ||
      (match v.condition with
        | none => false
        | some .mentalIllness => since (date 2017 9 1) d
        | some _ => true)
  else decide (14 < v.age) && v.unableToProtectSelf

/-! ## 3. § 22.01: assault -/

/-- (a)(1): "intentionally, knowingly, or recklessly causes bodily injury to
another, including the person's spouse". -/
def s2201a1 (x : Facts) : Bool := bodilyInjury x.injury && atLeastReckless x.injuryMens

/-- (a)(2): "intentionally or knowingly threatens another with imminent bodily
injury". `mustBePerceived` is the reading that the other must be aware of it. -/
def s2201a2 (x : Facts) (mustBePerceived : Bool := false) : Bool :=
  x.threatened && intentOrKnow x.threatMens && (!mustBePerceived || x.threatPerceived)

/-- (a)(3): "intentionally or knowingly causes physical contact with another
when the person knows or should reasonably believe that the other will regard
the contact as offensive or provocative." -/
def s2201a3 (x : Facts) : Bool :=
  x.contact && intentOrKnow x.contactMens && x.knewContactOffensive

/-- "Commits assault as defined in" § 22.01. -/
def assaults (x : Facts) : Bool := s2201a1 x || s2201a2 x || s2201a3 x

/-- The victim has the role. -/
def isA (x : Facts) (r : Role) : Bool := x.victim.roles.contains r

/-- A public servant; peace officers and judges are public servants. -/
def publicServantVictim (x : Facts) : Bool :=
  isA x .publicServant || isA x .peaceOfficer || isA x .judge

/-- "The actor knows", or is presumed to know from a uniform or badge (§§
22.01(d), (d-1), 22.02(c)). Use only where a presumption reaches. -/
def knownOrUniform (x : Facts) : Bool := x.victim.actorKnewRole || x.victim.uniformOrBadge

/-- "While ... lawfully discharging an official duty, or in retaliation or on
account of" it. -/
def onDutyOrRetaliation (x : Facts) : Bool :=
  (x.victim.performingDuty && x.victim.dutyLawful) || x.victim.retaliation

/-- "A person whose relationship to or association with the defendant is
described by Section 71.0021(b), 71.003, or 71.005". Before 1 September 2005
the words were "a member of the defendant's family or household", which did not
reach dating. -/
def familyVictim (x : Facts) (d : Day := current) : Bool :=
  match x.victim.tie with
  | none => false
  | some .dating => since (date 2005 9 1) d
  | some _ => true

/-- Does a prior conviction count under (b)(2)(A) (`inB3 := false`) or (b-3)(2)
(`inB3 := true`)? Before 2005 only an offense "under this section"; § 25.11 from
2009 in (b)(2)(A) but from 2023 in (b-3), whose words lacked it until then; §§
25.07 and 25.072 from 2023. -/
def priorQualifies (inB3 : Bool) (p : Prior) (d : Day := current) : Bool :=
  p.adjudged && p.againstFamily &&
    match p.offense with
    | .assault => true
    | .otherChapter22 | .chapter19 | .s2003 | .s2004 | .s2111 => since (date 2005 9 1) d
    | .s2511 => since (if inB3 then date 2023 9 1 else date 2009 9 1) d
    | .s2507 fv | .s25072 fv => fv && since (date 2023 9 1) d
    | .other => false

/-- (b)(1): "a person the actor knows is a public servant while the public
servant is lawfully discharging an official duty, or in retaliation ..." (1995). -/
def s2201b1 (x : Facts) (d : Day := current) : Bool :=
  since (date 1995 9 1) d && s2201a1 x && publicServantVictim x && knownOrUniform x &&
    onDutyOrRetaliation x

/-- (b)(2)(A): family member, and "the defendant has been previously convicted
of an offense" against a family member under the listed provisions. -/
def s2201b2A (x : Facts) (d : Day := current) : Bool :=
  since (date 1995 9 1) d && s2201a1 x && familyVictim x d &&
    x.priors.any (fun p => priorQualifies false p d)

/-- (b)(2)(B): family member, "impeding the normal breathing or circulation of
the blood" (2009). -/
def s2201b2B (x : Facts) (d : Day := current) : Bool :=
  since (date 2009 9 1) d && s2201a1 x && familyVictim x d && x.injury.impededBreathing

/-- (b)(3): government contractor in a correctional or juvenile facility, or an
employee of one, while performing the service or in retaliation for it. -/
def s2201b3 (x : Facts) (d : Day := current) : Bool :=
  since (date 2003 9 1) d && s2201a1 x && isA x .governmentContractor &&
    ((x.victim.performingDuty && x.victim.actorKnewRole) || x.victim.retaliation)

/-- (b)(4): "a person the actor knows is a security officer while the officer is
performing a duty as a security officer". -/
def s2201b4 (x : Facts) (d : Day := current) : Bool :=
  since (date 2003 9 1) d && s2201a1 x && isA x .securityOfficer && knownOrUniform x &&
    x.victim.performingDuty

/-- (b)(5): "emergency services personnel while the person is providing
emergency services" (2007). -/
def s2201b5 (x : Facts) (d : Day := current) : Bool :=
  since (date 2007 9 1) d && s2201a1 x && isA x .emergencyServices && knownOrUniform x &&
    x.victim.performingDuty

/-- (b)(6): "a process server while the person is performing a duty" (2021). -/
def s2201b6 (x : Facts) (d : Day := current) : Bool :=
  since (date 2021 9 1) d && s2201a1 x && isA x .processServer && x.victim.actorKnewRole &&
    x.victim.performingDuty

/-- (b)(7): "a pregnant individual to force the individual to have an abortion" (2017). -/
def s2201b7 (x : Facts) (d : Day := current) : Bool :=
  since (date 2017 9 1) d && s2201a1 x && x.victim.pregnant && x.actor.toForceAbortion

/-- (b)(8): "a person the actor knows is pregnant at the time of the offense" (2019). -/
def s2201b8 (x : Facts) (d : Day := current) : Bool :=
  since (date 2019 9 1) d && s2201a1 x && x.victim.pregnant && x.victim.actorKnewPregnant

/-- (b)(9): "hospital personnel while the person is located on hospital property" (2023). -/
def s2201b9 (x : Facts) (d : Day := current) : Bool :=
  since (date 2023 9 1) d && s2201a1 x && isA x .hospitalPersonnel && x.victim.actorKnewRole &&
    x.victim.onHospitalProperty

/-- (b)(10): a utility employee or agent the actor "knows or reasonably should
know" is one, "while the person is performing a duty" (2025). -/
def s2201b10 (x : Facts) (d : Day := current) : Bool :=
  since (date 2025 9 1) d && s2201a1 x && isA x .utilityWorker &&
    (knownOrUniform x || x.victim.actorShouldHaveKnownRole) && x.victim.performingDuty

/-- (b-1): an actor committed to a civil commitment facility, against an officer
of the Texas Civil Commitment Office or a contractor there (2017; from 2023 any
assault under (a), before that only (a)(1)). From 1 September 2023 (S.B. 1179)
each is "a person the actor knows is" one; (d-1)'s uniform presumption dates from
2025. Before 2023 only the contractor performing the service asked for knowledge
("if the actor knows the person or employee is authorized by the state to provide
the service"): the officer, on duty or retaliated against, and the contractor
retaliated against did not. -/
def s2201b_1 (x : Facts) (d : Day := current) : Bool :=
  let known := x.victim.actorKnewRole || (since (date 2025 9 1) d && x.victim.uniformOrBadge)
  let knownWhereAskedFrom2023 := !since (date 2023 9 1) d || known
  since (date 2017 9 1) d && (if since (date 2023 9 1) d then assaults x else s2201a1 x) &&
    x.actor.committedToCivilCommitmentFacility &&
    ((isA x .civilCommitmentOfficer && knownWhereAskedFrom2023 && onDutyOrRetaliation x) ||
     (isA x .civilCommitmentContractor &&
       ((x.victim.performingDuty && known) ||
        (x.victim.retaliation && knownWhereAskedFrom2023))))

/-- (b-2): "a person the actor knows is a peace officer or judge while the
officer or judge is lawfully discharging an official duty or in retaliation ..."
(2017). (d)'s presumption speaks only of subsection (b), so knowledge is asked. -/
def s2201b_2 (x : Facts) (d : Day := current) : Bool :=
  since (date 2017 9 1) d && s2201a1 x && (isA x .peaceOfficer || isA x .judge) &&
    x.victim.actorKnewRole && onDutyOrRetaliation x

/-- (b-3): family member, a qualifying prior, and impeded breathing: all three (2009). -/
def s2201b_3 (x : Facts) (d : Day := current) : Bool :=
  since (date 2009 9 1) d && s2201a1 x && familyVictim x d &&
    x.priors.any (fun p => priorQualifies true p d) && x.injury.impededBreathing

/-- (b-4): "in the course of committing an offense under Section 20.05(a)(2)"
(6 February 2024). -/
def s2201b_4 (x : Facts) (d : Day := current) : Bool :=
  since (date 2024 2 6) d && s2201a1 x && x.actor.inCourseOfSmuggling

/-- (c)(1): Class A if "committed under Subsection (a)(3) against an elderly
individual or disabled individual" (1995). -/
def s2201c1 (x : Facts) (d : Day := current) : Bool :=
  since (date 1995 9 1) d && s2201a3 x && (elderly x.victim || disabled x.victim d)

/-- (c)(2): Class B for a non-participant against a sports participant, under
(a)(2) or (3), while performing or in retaliation (2003). -/
def s2201c2 (x : Facts) (d : Day := current) : Bool :=
  since (date 2003 9 1) d && (s2201a2 x || s2201a3 x) && !x.actor.sportsParticipant &&
    isA x .sportsParticipant && x.victim.actorKnewRole &&
    (x.victim.performingDuty || x.victim.retaliation)

/-- (c)(3): Class A against "a pregnant individual to force the individual to
have an abortion" (2017). -/
def s2201c3 (x : Facts) (d : Day := current) : Bool :=
  since (date 2017 9 1) d && (s2201a2 x || s2201a3 x) && x.victim.pregnant &&
    x.actor.toForceAbortion

/-- Is § 22.01's grading on day `d` written here, for these facts? -/
def modelled2201 (x : Facts) (d : Day) : Bool :=
  since (date 1994 9 1) d &&
    (!(since (date 1995 9 1) d && !since (date 2003 9 1) d) ||
      !((x.victim.tie.isSome && !x.priors.isEmpty) || isA x .governmentContractor ||
        isA x .securityOfficer || isA x .sportsParticipant))

/-- The highest grade § 22.01 gives these facts on day `d`. -/
def simpleGradeOn (d : Day) (x : Facts) : Outcome :=
  if !assaults x then .noOffense
  else if !modelled2201 x d then .notModelled
  else if s2201b_2 x d || s2201b_3 x d then .offense .second
  else if s2201b1 x d || s2201b2A x d || s2201b2B x d || s2201b3 x d || s2201b4 x d ||
      s2201b5 x d || s2201b6 x d || s2201b7 x d || s2201b8 x d || s2201b9 x d ||
      s2201b10 x d || s2201b_1 x d || s2201b_4 x d then .offense .third
  else if s2201a1 x || s2201c1 x d || s2201c3 x d then .offense .classA
  else if s2201c2 x d then .offense .classB
  else .offense .classC

/-- § 22.01 as it reads now. -/
def simpleGrade (x : Facts) : Outcome := simpleGradeOn current x

/-! ## 4. § 22.02: aggravated assault -/

/-- (a)(1): commits assault and "causes serious bodily injury to another". The
injury is the result of an (a)(1) assault, so recklessness suffices. -/
def s2202a1 (x : Facts) : Bool := s2201a1 x && seriousBodilyInjury x.injury

/-- (a)(2): commits assault (any kind) and "uses or exhibits a deadly weapon
during the commission of the assault". -/
def s2202a2 (x : Facts) : Bool := assaults x && weaponUsed x

/-- (b)(1)(A): "the actor uses a deadly weapon during the commission of the
assault and causes: (A) serious bodily injury to a person whose relationship to
or association with the defendant is described by Section 71.0021(b), 71.003, or
71.005, Family Code" (2005). **A choice:** (b)(1) says "uses", where (a)(2) says
"uses or exhibits"; a weapon only exhibited is counted here as used
(`CaseLaw.exhibitingIsUsingInB1`). -/
def s2202b1A (x : Facts) (d : Day := current) : Bool :=
  since (date 2005 9 1) d && weaponUsed x && s2202a1 x && familyVictim x d

/-- (b)(1)(B): deadly weapon and "a traumatic brain or spine injury to another
that results in a persistent vegetative state or irreversible paralysis" (2023). -/
def s2202b1B (x : Facts) (d : Day := current) : Bool :=
  since (date 2023 9 1) d && weaponUsed x && s2201a1 x && x.injury.brainOrSpineInjury &&
    x.injury.vegetativeOrParalysis

/-- (b)(2)(A): "by a public servant acting under color of the servant's office". -/
def s2202b2A (x : Facts) : Bool := x.actor.publicServantUnderColor

/-- (b)(2)(B): against a known public servant on duty, or in retaliation. -/
def s2202b2B (x : Facts) : Bool :=
  publicServantVictim x && knownOrUniform x && onDutyOrRetaliation x

/-- (b)(2)(C): witness, informant or reporter retaliation. -/
def s2202b2C (x : Facts) : Bool := x.victim.witnessRetaliation

/-- (b)(2)(D): a process server performing a duty (2021). -/
def s2202b2D (x : Facts) (d : Day := current) : Bool :=
  since (date 2021 9 1) d && isA x .processServer && x.victim.actorKnewRole &&
    x.victim.performingDuty

/-- (b)(2)(E): a security officer performing a duty (2003). -/
def s2202b2E (x : Facts) (d : Day := current) : Bool :=
  since (date 2003 9 1) d && isA x .securityOfficer && knownOrUniform x && x.victim.performingDuty

/-- (b)(2)(F): by a civilly committed actor against commitment staff (2025). -/
def s2202b2F (x : Facts) (d : Day := current) : Bool :=
  since (date 2025 9 1) d && x.actor.committedToCivilCommitmentFacility && knownOrUniform x &&
    ((isA x .civilCommitmentOfficer && onDutyOrRetaliation x) ||
     (isA x .civilCommitmentContractor && (x.victim.performingDuty || x.victim.retaliation)))

/-- (b)(3): the drive-by clause (2009). Until 31 August 2025 the actor had to be
in the vehicle and cause serious bodily injury; since then being en route and
causing bodily injury, property damage or fear suffice. -/
def s2202b3 (x : Facts) (d : Day := current) : Bool :=
  since (date 2009 9 1) d &&
    match x.driveBy with
    | none => false
    | some b =>
      b.firedAtStructureOrVehicle && b.recklessAsToOccupied && x.weapon.firearm &&
        (if since (date 2025 9 1) d then
          (b.inMotorVehicle || b.enRouteToOrFrom) &&
            (bodilyInjury x.injury || b.damagedProperty || b.placedInFearOfSeriousInjury)
         else b.inMotorVehicle && seriousBodilyInjury x.injury)

/-- (b)(4): "the actor commits the assault as part of a mass shooting" (2023):
a firearm discharged at "four or more persons". -/
def s2202b4 (x : Facts) (d : Day := current) : Bool :=
  since (date 2023 9 1) d && x.weapon.firearm && decide (4 ≤ x.shotAtPersons) &&
    x.sameTransactionOrScheme

/-- Any first-degree exception of § 22.02(b). -/
def firstDegree2202 (x : Facts) (d : Day := current) : Bool :=
  s2202b1A x d || s2202b1B x d || s2202b2A x || s2202b2B x || s2202b2C x || s2202b2D x d ||
    s2202b2E x d || s2202b2F x d || s2202b3 x d || s2202b4 x d

/-- § 22.02(a)(2) of 1974: "causes bodily injury to a peace officer in the
lawful discharge of official duty when he knows or has been informed the person
assaulted is a peace officer" (with (b): presumed from a distinctive uniform). -/
def s2202a2_1974 (x : Facts) : Bool :=
  s2201a1 x && isA x .peaceOfficer && knownOrUniform x && x.victim.performingDuty &&
    x.victim.dutyLawful

/-- Aggravated assault on day `d`. The 1974 offense was a third degree felony
with no exceptions; the 1994 text made it second degree with first degree ones. -/
def aggravatedGradeOn (d : Day) (x : Facts) : Outcome :=
  if !since (date 1974 1 1) d then .notModelled
  else if !since (date 1979 9 1) d then
    if s2202a1 x || s2202a2_1974 x || s2202a2 x then .offense .third else .noOffense
  else if !since (date 1994 9 1) d then .notModelled
  else if !(s2202a1 x || s2202a2 x) then .noOffense
  else if firstDegree2202 x d then .offense .first
  else .offense .second

/-- § 22.02 as it reads now. -/
def aggravatedGrade (x : Facts) : Outcome := aggravatedGradeOn current x

/-! ## 5. § 22.04: injury to a child, elderly or disabled individual -/

/-- How the injury came about, and the defenses of § 22.04(i)–(m). -/
structure Care where
  byOmission : Bool := false
  /-- (b)(1): "the actor has a legal or statutory duty to act". -/
  legalDuty : Bool := false
  /-- (b)(2), (d): acted so that a reasonable person would conclude the actor
  "accepted responsibility for protection, food, shelter, or medical care"
  (until 31 August 2021 "... food, shelter, and medical care"; S.B. 1354 (2021)
  struck "and" for "or"). Counts from 1989. -/
  assumedCare : Bool := false
  /-- (a-1): owner, operator or employee of a group home, nursing facility or
  other institutional care facility. -/
  facilityStaff : Bool := false
  victimIsResident : Bool := false
  /-- (f): employee providing direct care to a resident of a state supported
  living center or ch. 252 facility. -/
  directCareAtCenter : Bool := false
  actorAge : Nat := 30
  /-- The actor's birth day. Read, with `victimBorn`, for (l)(3)'s "three years
  older". -/
  actorBorn : Option Day := none
  /-- The victim's birth day. (l)(3) -/
  victimBorn : Option Day := none
  /-- (k): reasonable medical care by or under a licensed physician, or emergency
  care given "in good faith and with reasonable care". -/
  medicalCare : Bool := false
  /-- (l)(1): treatment by "a recognized religious method of healing". -/
  religiousHealing : Bool := false
  /-- (l)(2)(B)(i), (iii): the actor suffered family violence from a co-accused
  and did not reasonably believe an effort to prevent the offense would work. -/
  abusedAndUnableToPrevent : Bool := false
  /-- (l)(2)(A): no evidence the actor knew of an earlier injury and failed to report it. -/
  noUnreportedEarlierInjury : Bool := false
  /-- (m): "did not know and could not reasonably have known" of the disability. -/
  couldNotKnowDisabled : Bool := false
  /-- (i): told the person and a guardian, or the Department, beforehand that the
  care would end. -/
  gaveNoticeOfEndingCare : Bool := false
  deriving DecidableEq, Repr

/-- A "child, elderly individual, or disabled individual" on day `d`: a child
from 1974, an elderly individual from 1 September 1981, and a disabled
("invalid" until 1 September 1994) individual from 1 September 1989. -/
def protectedPerson (v : Victim) (d : Day := current) : Bool :=
  child v || (since (date 1981 9 1) d && elderly v) || (since (date 1989 9 1) d && disabled v d)

/-- (a)(1), (2): "serious bodily injury" or "serious mental deficiency,
impairment, or injury". -/
def seriousHarm (i : Injury) : Bool := seriousBodilyInjury i || i.seriousMental

/-- The serious results of day `d`. Before 1 September 1994 also "serious
physical ... deficiency or impairment" and "disfigurement or deformity", graded
with serious bodily injury. -/
def seriousHarmOn (d : Day) (i : Injury) : Bool :=
  seriousHarm i ||
    (!since (date 1994 9 1) d && (i.seriousPhysicalDeficiency || i.disfigurement || i.deformity))

/-- A result § 22.04(a) names on day `d`, from 29 August 1977. "Bodily injury"
was added on 27 August 1979. -/
def namedHarm (i : Injury) (d : Day := current) : Bool :=
  seriousHarmOn d i || (since (date 1979 8 27) d && bodilyInjury i)

/-- (b): an omission counts if there is a duty to act or, from 1 September 1989,
care was assumed. -/
def s2204b (c : Care) (d : Day := current) : Bool :=
  c.legalDuty || (since (date 1989 9 1) d && c.assumedCare)

/-- The 1974 § 22.04(a): conduct "that causes serious bodily injury, serious
physical or mental deficiency or impairment, or deformity to a child who is 14
years of age or younger"; (b) second degree, whatever the mental state. -/
def s2204a_1974 (x : Facts) : Bool :=
  child x.victim && x.injuryMens.isSome &&
    (seriousBodilyInjury x.injury || x.injury.seriousPhysicalDeficiency ||
      x.injury.seriousMental || x.injury.deformity)

/-- (a): "intentionally, knowingly, recklessly, or with criminal negligence, by
act or intentionally, knowingly, or recklessly by omission, causes" the harm.
Before 1 September 1989 the words were "by act or omission", so a negligent
omission counted. Before 29 August 1977 this is the 1974 text for an act;
`false` there for an omission means not written, not an acquittal. -/
def s2204a (x : Facts) (c : Care := {}) (d : Day := current) : Bool :=
  if !since (date 1977 8 29) d then !c.byOmission && s2204a_1974 x
  else
    protectedPerson x.victim d && namedHarm x.injury d &&
      if c.byOmission then
        (if since (date 1989 9 1) d then atLeastReckless x.injuryMens else x.injuryMens.isSome) &&
          s2204b c d
      else x.injuryMens.isSome

/-- (a-1): facility staff who, "intentionally, knowingly, recklessly, or with
criminal negligence by omission", cause the harm to a resident (2005). -/
def s2204a_1 (x : Facts) (c : Care) (d : Day := current) : Bool :=
  since (date 2005 9 1) d && c.facilityStaff && c.victimIsResident && c.byOmission &&
    protectedPerson x.victim d && (seriousHarm x.injury || bodilyInjury x.injury) &&
    x.injuryMens.isSome

/-- (l)(3)(A): "the actor was not more than three years older than the victim at
the time of the offense". **A choice:** measured by birth days, not completed
years. Without both birth days, the completed ages show it only when the actor's
is at most two more than the victim's: at a difference of three the actor may be
almost four years older, so it is not taken as shown
(`CaseLaw.threeYearsOlder`). -/
def notMoreThanThreeYearsOlder (x : Facts) (c : Care) : Bool :=
  match c.actorBorn, c.victimBorn with
  | some actor, some victim => decide (victim ≤ plusYears actor 3)
  | _, _ => decide (c.actorAge < x.victim.age + 3)

/-- The defenses that do not reach (a-1). (l)(2), the victim of family violence
(1 September 1994), is for an omission causing "a condition described by
Subsection (a)(1), (2), or (3)"; (m) (2015) is a defense "to prosecution under
Subsections (a)(1), (2), and (3) for injury to a disabled individual".

**A choice:** (l)(2) is read as not reaching an offense under (a-1). It names
only the conditions of (a)(1)–(3), where (b) and (d)–(g) name (a-1) separately.
But (a-1)(1)–(3) list the same conditions, and (l) opens "to prosecution under
this section", so it could be read to reach them
(`CaseLaw.familyViolenceDefenseUnderA1`). -/
def defendedUnderA (x : Facts) (c : Care) (d : Day := current) : Bool :=
  (since (date 1994 9 1) d && c.byOmission && c.abusedAndUnableToPrevent &&
      c.noUnreportedEarlierInjury) ||
    (since (date 2015 9 1) d && c.couldNotKnowDisabled && !child x.victim && !elderly x.victim)

/-- A defense of § 22.04(i), (k), (l) or (m) is made out. (l)(3), not more than
three years older than a child victim, dates from 2005. (l)(2) and (m)
(`defendedUnderA`) do not answer an offense made out under (a-1). (i), notice
that care would end, is a defense "to prosecution under Subsection (b)(2)", care
assumed; it makes no exception for people who work at a facility, and under
(a-1) (d) has them "considered to have accepted responsibility". -/
def defended (x : Facts) (c : Care) (d : Day := current) : Bool :=
  c.medicalCare || c.religiousHealing ||
    (since (date 2005 9 1) d && child x.victim && notMoreThanThreeYearsOlder x c) ||
    (defendedUnderA x c d && !s2204a_1 x c d) ||
    (c.byOmission && (c.assumedCare || s2204a_1 x c d) && !c.legalDuty &&
      c.gaveNoticeOfEndingCare)

/-- (e)–(g): the grade from the harm and the mental state, from 1 September 1991.
(f)'s second degree for direct care is for "an offense under Subsection (a)(3)",
so not where (l)(2) or (m) leaves only (a-1). Until 31 August 1994: reckless
serious harm third degree; reckless bodily injury, and any criminal negligence,
Class A misdemeanor. -/
def injuryBand (x : Facts) (c : Care) (d : Day := current) : Grade :=
  if x.injuryMens == some .criminalNegligence then
    if since (date 1994 9 1) d then .stateJail else .classA
  else if seriousHarmOn d x.injury then
    if intentOrKnow x.injuryMens then .first
    else if since (date 1994 9 1) d then .second else .third
  else if intentOrKnow x.injuryMens then
    if since (date 2009 6 11) d && c.directCareAtCenter && disabled x.victim d &&
        s2204a x c d && !defendedUnderA x c d then .second
    else .third
  else if since (date 1994 9 1) d then .stateJail
  else .classA

/-- Injury to a child, elderly or disabled individual on day `d`. -/
def injuryGradeOn (d : Day) (x : Facts) (c : Care := {}) : Outcome :=
  if !since (date 1974 1 1) d then .notModelled
  else if !since (date 1977 8 29) d then
    if c.byOmission then .notModelled
    else if s2204a_1974 x then .offense .second else .noOffense
  else if !since (date 1991 9 1) d then .notModelled
  else if !(s2204a x c d || s2204a_1 x c d) then .noOffense
  else if defended x c d then .noOffense
  else .offense (injuryBand x c d)

/-- § 22.04 as it reads now. -/
def injuryGrade (x : Facts) (c : Care := {}) : Outcome := injuryGradeOn current x c

/-! ## 6. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "22.01"), (.PE, "22.02"), (.PE, "22.04"), (.PE, "22.06"), (.PE, "1.07"),
   (.PE, "6.01"), (.PE, "6.03"), (.PE, "20.05"), (.PE, "25.07"), (.PE, "25.072"), (.PE, "25.11"),
   (.FA, "71.0021"), (.FA, "71.003"), (.FA, "71.005")]

#guard citesExist cites

/-- The sections whose earlier texts the `...On` functions account for, within
the windows the module doc lists. -/
def versioned : List (Code × String) := [(.PE, "22.01"), (.PE, "22.02"), (.PE, "22.04")]

/-- Aggravated assault is never a misdemeanor, on any modelled day. -/
theorem aggravated_is_felony (d : Day) (x : Facts) (g : Grade)
    (h : aggravatedGradeOn d x = .offense g) : g.isFelony = true := by
  unfold aggravatedGradeOn at h
  repeat' split at h
  all_goals first
    | (injection h with h; subst h; rfl)
    | exact Outcome.noConfusion h

/-- Using or exhibiting a deadly weapon in any assault makes it, today, a
second or first degree felony. -/
theorem weapon_aggravates (x : Facts) (h : s2202a2 x = true) :
    aggravatedGrade x = .offense .second ∨ aggravatedGrade x = .offense .first := by
  have h1 : since (date 1974 1 1) current = true := by decide
  have h2 : since (date 1979 9 1) current = true := by decide
  have h3 : since (date 1994 9 1) current = true := by decide
  unfold aggravatedGrade aggravatedGradeOn
  simp only [h1, h2, h3, h, Bool.or_true, Bool.not_true, Bool.false_eq_true, ite_false]
  split
  · exact Or.inr rfl
  · exact Or.inl rfl

/-- A firearm used or exhibited is a deadly weapon without more. -/
theorem firearm_is_deadly (w : Weapon) (h : w.firearm = true) : deadlyWeapon w = true := by
  simp [deadlyWeapon, h]

/-- Without an assault there is no aggravated assault, whatever was held or
hurt (from 1994). -/
theorem no_assault_no_aggravated (x : Facts) (h : assaults x = false) :
    aggravatedGrade x = .noOffense := by
  have h1 : since (date 1974 1 1) current = true := by decide
  have h2 : since (date 1979 9 1) current = true := by decide
  have h3 : since (date 1994 9 1) current = true := by decide
  have ha : s2201a1 x = false := by
    cases e : s2201a1 x
    · rfl
    · simp [assaults, e] at h
  unfold aggravatedGrade aggravatedGradeOn s2202a1 s2202a2
  simp [h1, h2, h3, h, ha]

/-! ### Worked cases -/

-- A punch that hurts: Class A. The same threat alone: Class C. Recklessness is
-- enough for injury but not for a threat or an offensive touch.
example : simpleGrade { injury := { pain := true }, injuryMens := some .reckless } = .offense .classA ∧
    simpleGrade { threatened := true, threatMens := some .knowing } = .offense .classC ∧
    simpleGrade { threatened := true, threatMens := some .reckless } = .noOffense ∧
    simpleGrade { contact := true, contactMens := some .intentional, knewContactOffensive := true }
      = .offense .classC := by decide

-- *Lofton v. State* (2001), facts of 1997: hurting a uniformed officer taking
-- him into custody: third degree. The same today, known to be an officer: second.
example :
    let x : Facts := {
      injury := { pain := true }, injuryMens := some .intentional,
      victim := { roles := [.peaceOfficer], uniformOrBadge := true, actorKnewRole := true,
                  performingDuty := true } }
    simpleGradeOn (date 1997 6 23) x = .offense .third ∧ simpleGrade x = .offense .second := by
  decide

-- *Marshall v. State* (2016): a pillow held over a wife's face. Third degree
-- from 2009 with no proof of pain; Class A before breathing was named.
example :
    let x : Facts := {
      injury := { impededBreathing := true }, injuryMens := some .intentional,
      victim := { tie := some .spouse } }
    simpleGradeOn (date 2010 9 5) x = .offense .third ∧
    simpleGradeOn (date 2008 9 5) x = .offense .classA := by decide

-- Strangling after a family-violence conviction: second degree. A § 25.11 prior
-- counts under (b)(2)(A) from 2009 but under (b-3) only from 2023.
example :
    let x : Facts := {
      injury := { impededBreathing := true }, injuryMens := some .knowing,
      victim := { tie := some .dating }, priors := [{ offense := .s2511 }] }
    simpleGradeOn (date 2022 1 1) x = .offense .third ∧ simpleGrade x = .offense .second := by
  decide

-- A dating partner was not "family or household" before 1 September 2005.
example :
    let x : Facts := {
      injury := { pain := true }, injuryMens := some .knowing,
      victim := { tie := some .dating }, priors := [{}] }
    simpleGradeOn (date 2004 1 1) x = .offense .classA ∧
    simpleGradeOn (date 2006 1 1) x = .offense .third ∧
    simpleGradeOn (date 2000 1 1) x = .notModelled := by decide

-- *Landrian v. State* (2008), facts of 2003: a thrown bottle costs an eye,
-- recklessly. Aggravated assault, second degree, on either theory alone.
example :
    let x : Facts := {
      injury := { pain := true, protractedLossOrImpairment := true },
      injuryMens := some .reckless, weapon := { usedOrExhibited := true, capableAsUsed := true } }
    aggravatedGradeOn (date 2003 12 19) x = .offense .second ∧ s2202a1 x = true ∧
      s2202a2 x = true := by decide

-- *Olivas v. State* (2006): shooting at a former partner's truck to threaten.
-- Aggravated assault by threat; if she had to perceive it and did not, no assault.
example :
    let x : Facts := {
      threatened := true, threatMens := some .intentional, threatPerceived := false,
      weapon := { usedOrExhibited := true, firearm := true } }
    aggravatedGradeOn (date 2001 12 1) x = .offense .second ∧ s2201a2 x true = false := by decide

-- *Alvarez v. State* (1978): a linoleum knife not shown capable of causing
-- death or serious injury is no deadly weapon; no aggravated assault.
example :
    let x : Facts := {
      threatened := true, threatMens := some .intentional,
      weapon := { usedOrExhibited := true } }
    aggravatedGradeOn (date 1976 1 1) x = .noOffense := by decide

-- *Allen v. State* (1976): an officer's nose hurt, swelled, sore for days:
-- aggravated assault under the 1974 text, third degree.
example :
    let x : Facts := {
      injury := { pain := true }, injuryMens := some .intentional,
      victim := { roles := [.peaceOfficer], uniformOrBadge := true, performingDuty := true } }
    aggravatedGradeOn (date 1975 1 1) x = .offense .third := by decide

-- Deadly weapon and serious injury to a spouse: first degree from 2005.
example :
    let x : Facts := {
      injury := { substantialRiskOfDeath := true }, injuryMens := some .knowing,
      weapon := { usedOrExhibited := true, firearm := true }, victim := { tie := some .spouse } }
    aggravatedGradeOn (date 2005 8 31) x = .offense .second ∧
    aggravatedGradeOn (date 2005 9 1) x = .offense .first := by decide

-- A shot into an occupied house from a car that only frightens: not (b)(3)
-- before 2025, first degree since.
example :
    let x : Facts := {
      threatened := true, threatMens := some .knowing,
      weapon := { usedOrExhibited := true, firearm := true },
      driveBy := some { placedInFearOfSeriousInjury := true } }
    aggravatedGradeOn (date 2025 8 31) x = .offense .second ∧
    aggravatedGrade x = .offense .first := by decide

-- *Phillips v. State* (1979): a boy of fourteen loses an eye and a hand to
-- dynamite, September 1976: a child, second degree under the 1974 text.
example :
    let x : Facts := {
      injury := { protractedLossOrImpairment := true },
      injuryMens := some .reckless, victim := { age := 14 } }
    injuryGradeOn (date 1976 9 12) x = .offense .second := by decide

-- § 22.04(e)–(g) for a three-year-old: serious injury, then bodily injury only.
example :
    let s : Facts := { injury := { substantialRiskOfDeath := true }, victim := { age := 3 } }
    let b : Facts := { injury := { pain := true }, victim := { age := 3 } }
    injuryGrade { s with injuryMens := some .knowing } = .offense .first ∧
    injuryGrade { s with injuryMens := some .reckless } = .offense .second ∧
    injuryGrade { s with injuryMens := some .criminalNegligence } = .offense .stateJail ∧
    injuryGrade { b with injuryMens := some .intentional } = .offense .third ∧
    injuryGrade { b with injuryMens := some .reckless } = .offense .stateJail := by decide

-- By omission: nothing without a duty or assumed care, and never by negligence
-- unless the actor is facility staff under (a-1).
example :
    let x : Facts := {
      injury := { death := true }, injuryMens := some .reckless,
      victim := { age := 2 } }
    injuryGrade x { byOmission := true } = .noOffense ∧
    injuryGrade x { byOmission := true, assumedCare := true } = .offense .second ∧
    injuryGrade { x with injuryMens := some .criminalNegligence }
      { byOmission := true, legalDuty := true } = .noOffense ∧
    injuryGrade { x with injuryMens := some .criminalNegligence }
      { byOmission := true, facilityStaff := true, victimIsResident := true }
      = .offense .stateJail := by decide

-- *Florio v. State* (1990), conduct of June 1985: having taken on a child's care
-- gave no duty, so the omission was outside § 22.04; from September 1989 it is
-- within. A negligent omission under a statutory duty counted until then.
example :
    let x : Facts := {
      injury := { substantialRiskOfDeath := true }, injuryMens := some .knowing,
      victim := { age := 4 } }
    let n : Facts := { x with injuryMens := some .criminalNegligence }
    let assumed : Care := { byOmission := true, assumedCare := true }
    let duty : Care := { byOmission := true, legalDuty := true }
    s2204a x assumed (date 1985 6 15) = false ∧ s2204a x assumed (date 1989 9 1) = true ∧
    s2204a n duty (date 1989 8 31) = true ∧ s2204a n duty (date 1989 9 1) = false := by decide

-- The grades of 1 September 1991 to 31 August 1994, and "disfigurement", dropped
-- in 1994.
example :
    let s : Facts := { injury := { substantialRiskOfDeath := true }, victim := { age := 3 } }
    let b : Facts := { injury := { pain := true }, victim := { age := 3 } }
    let m : Facts := {
      injury := { disfigurement := true }, injuryMens := some .knowing, victim := { age := 3 } }
    injuryGradeOn (date 1991 8 31) { s with injuryMens := some .reckless } = .notModelled ∧
    injuryGradeOn (date 1991 9 1) { s with injuryMens := some .reckless } = .offense .third ∧
    injuryGradeOn (date 1994 9 1) { s with injuryMens := some .reckless } = .offense .second ∧
    injuryGradeOn (date 1992 1 1) { b with injuryMens := some .reckless } = .offense .classA ∧
    injuryGradeOn (date 1992 1 1) { s with injuryMens := some .criminalNegligence }
      = .offense .classA ∧
    injuryGradeOn (date 1994 8 31) m = .offense .first ∧
    injuryGradeOn (date 1994 9 1) m = .noOffense := by decide

-- A fifteen-year-old is no child, and before 2015 an autism diagnosis alone did
-- not make anyone a disabled individual.
example :
    let x : Facts := {
      injury := { pain := true }, injuryMens := some .knowing,
      victim := { age := 15, condition := some .autism } }
    injuryGradeOn (date 2015 8 31) x = .noOffense ∧ injuryGrade x = .offense .third := by decide

-- § 22.04(m): hurting a disabled adult the actor could not have known was
-- disabled is defended under (a); a facility employee's negligent omission
-- toward a resident is under (a-1), which (m) does not name.
example :
    let x : Facts := {
      injury := { pain := true }, injuryMens := some .criminalNegligence,
      victim := { age := 40, condition := some .autism } }
    injuryGrade x { couldNotKnowDisabled := true } = .noOffense ∧
    injuryGrade x
      { couldNotKnowDisabled := true, byOmission := true, facilityStaff := true,
        victimIsResident := true } = .offense .stateJail := by decide

-- § 22.01(b-1): until 1 September 2023 an officer of the Commitment Office, or a
-- contractor retaliated against, need not be known to be one; a contractor
-- performing the service had to be.
example :
    let x : Facts := {
      injury := { pain := true }, injuryMens := some .knowing,
      actor := { committedToCivilCommitmentFacility := true },
      victim := { roles := [.civilCommitmentOfficer], performingDuty := true } }
    let r : Facts := {
      x with victim := { roles := [.civilCommitmentContractor], retaliation := true } }
    let p : Facts := {
      x with victim := { roles := [.civilCommitmentContractor], performingDuty := true } }
    simpleGradeOn (date 2020 1 1) x = .offense .third ∧
    simpleGradeOn (date 2023 9 1) x = .offense .classA ∧
    simpleGradeOn (date 2020 1 1) r = .offense .third ∧
    simpleGradeOn (date 2023 9 1) r = .offense .classA ∧
    simpleGradeOn (date 2020 1 1) p = .offense .classA := by decide

-- A brain injury leaving irreversible paralysis, § 22.02(b)(1)(B), is itself
-- bodily and serious bodily injury.
example :
    let x : Facts := {
      injury := { brainOrSpineInjury := true, vegetativeOrParalysis := true },
      injuryMens := some .knowing, weapon := { usedOrExhibited := true, firearm := true } }
    aggravatedGrade x = .offense .first ∧
    injuryGrade { x with victim := { age := 3 } } = .offense .first ∧
    bodilyInjury { brainOrSpineInjury := true } = true ∧
    seriousBodilyInjury { brainOrSpineInjury := true } = false := by decide

-- § 22.04(l)(2) does not name (a-1): a facility employee's omission toward a
-- resident stands, and is not then graded as direct care under (a)(3).
example :
    let x : Facts := {
      injury := { pain := true }, injuryMens := some .criminalNegligence, victim := { age := 80 } }
    let c : Care := {
      byOmission := true, facilityStaff := true, victimIsResident := true,
      abusedAndUnableToPrevent := true, noUnreportedEarlierInjury := true }
    let y : Facts := {
      injury := { pain := true }, injuryMens := some .knowing,
      victim := { age := 40, unableToProtectSelf := true } }
    let k : Care := { c with directCareAtCenter := true, legalDuty := true }
    let z : Facts := { x with injuryMens := some .reckless }
    let a : Care := { byOmission := true, assumedCare := true }
    injuryGrade x c = .offense .stateJail ∧
    injuryGrade z a = .offense .stateJail ∧
    injuryGrade z { a with abusedAndUnableToPrevent := true, noUnreportedEarlierInjury := true }
      = .noOffense ∧
    injuryGrade y k = .offense .third ∧
    injuryGrade y { k with abusedAndUnableToPrevent := false } = .offense .second := by decide

-- § 22.04(i): a facility employee who gave notice that the care would end,
-- whether care was taken on for someone not a resident, or (d) deems it
-- accepted for a resident under (a-1). No defense against a legal duty.
example :
    let x : Facts := {
      injury := { death := true }, injuryMens := some .knowing, victim := { age := 3 } }
    let c : Care := { byOmission := true, facilityStaff := true, gaveNoticeOfEndingCare := true }
    let r : Care := { c with victimIsResident := true }
    injuryGrade x { c with assumedCare := true } = .noOffense ∧
    injuryGrade x r = .noOffense ∧
    injuryGrade x { r with gaveNoticeOfEndingCare := false } = .offense .first ∧
    injuryGrade x { r with legalDuty := true } = .offense .first := by decide

-- § 22.04(l)(3): ages 17 and 14 do not show "not more than three years older";
-- birth days decide it, to the day.
example :
    let x : Facts := {
      injury := { pain := true }, injuryMens := some .knowing, victim := { age := 14 } }
    let born (v : Day) : Care :=
      { actorAge := 17, actorBorn := some (date 2000 1 1), victimBorn := some v }
    injuryGradeOn (date 2017 12 1) x { actorAge := 17 } = .offense .third ∧
    injuryGradeOn (date 2017 12 1) x { actorAge := 16 } = .noOffense ∧
    injuryGradeOn (date 2017 12 1) x (born (date 2003 11 1)) = .offense .third ∧
    injuryGradeOn (date 2017 12 1) x (born (date 2003 1 1)) = .noOffense ∧
    injuryGradeOn (date 2017 12 1) x (born (date 2003 1 2)) = .offense .third := by decide

/-! ## 7. Questions the words leave open -/

namespace CaseLaw

/-- `s2201a2`. *Olivas v. State*, 203 S.W.3d 341 (2006), said the question
"remains open" and did not decide it. -/
def threatNeedNotBePerceived : OpenQuestion where
  sections := [(.PE, "22.01")]
  question := "Must the person threatened be aware of the threat for assault under \
    § 22.01(a)(2)?"
  assumed := "No: the threat need only be made (`s2201a2` with `mustBePerceived := false`)."

/-- `simpleGradeOn`. -/
def highestGradeGoverns : OpenQuestion where
  sections := [(.PE, "22.01")]
  question := "When facts meet more than one clause of § 22.01 (for example (b)(1) and (b-2)), \
    which grade applies?"
  assumed := "The highest the facts support, which the State obtains by charging it."

/-- `s2201b_2`. -/
def uniformPresumptionAndB2 : OpenQuestion where
  sections := [(.PE, "22.01")]
  question := "Does the uniform-or-badge presumption of § 22.01(d), stated 'for purposes of \
    Subsection (b)', also supply knowledge under (b-2)?"
  assumed := "No: (b-2) asks for actual knowledge (`actorKnewRole`)."

/-- `aggravatedGradeOn`, `s2202b3`. -/
def driveByNeedsAssault : OpenQuestion where
  sections := [(.PE, "22.02")]
  question := "Does § 22.02(b)(3) reach a shooting from a vehicle that damages property but \
    assaults no one?"
  assumed := "No: (b) grades 'an offense under this section', so (a) must be met first."

/-- `s2202b1A`, `s2202b1B`: both read `weaponUsed`, which is "used or exhibited". -/
def exhibitingIsUsingInB1 : OpenQuestion where
  sections := [(.PE, "22.02")]
  question := "§ 22.02(a)(2) says 'uses or exhibits a deadly weapon'; (b)(1) raises the grade \
    when 'the actor uses a deadly weapon'. Does a weapon that is exhibited and not otherwise \
    used meet (b)(1)?"
  assumed := "Yes: exhibiting a deadly weapon during the assault is counted as using it \
    (`weaponUsed` in `s2202b1A` and `s2202b1B`)."

/-- `notMoreThanThreeYearsOlder`. -/
def threeYearsOlder : OpenQuestion where
  sections := [(.PE, "22.04")]
  question := "§ 22.04(l)(3)(A) asks that the actor be 'not more than three years older than \
    the victim'. Is that measured from birth day to birth day, or in completed years of age?"
  assumed := "Birth day to birth day: a day over three years is more (`plusYears`)."

/-- `defendedUnderA`, and through it `defended` and `injuryBand`. -/
def familyViolenceDefenseUnderA1 : OpenQuestion where
  sections := [(.PE, "22.04")]
  question := "§ 22.04(l)(2) is for an omission causing 'a condition described by Subsection \
    (a)(1), (2), or (3)' and does not name (a-1), whose (1)-(3) list the same conditions. \
    Does the defense answer a facility owner, operator or employee charged under (a-1) for an \
    omission toward a resident?"
  assumed := "No: it answers an offense under (a) only, and one made out under (a-1) stands \
    (`defendedUnderA`, `defended`)."

theorem familyViolenceDefenseUnderA1_settled : Settled familyViolenceDefenseUnderA1 := sorry
theorem threeYearsOlder_settled : Settled threeYearsOlder := sorry
theorem threatNeedNotBePerceived_settled : Settled threatNeedNotBePerceived := sorry
theorem exhibitingIsUsingInB1_settled : Settled exhibitingIsUsingInB1 := sorry
theorem highestGradeGoverns_settled : Settled highestGradeGoverns := sorry

def uniformPresumptionAndB2_statute : StatuteAnswer uniformPresumptionAndB2 where
  citation := "Tex. Penal Code § 22.01(d)"
  code := .PE
  sect := "22.01"
  words := "For purposes of Subsection (b), the actor is presumed to have known the person assaulted \
    was a public servant"
  holding := "The presumption is expressly limited to Subsection (b). (b-2) is a separate subsection \
    that requires knowledge that the person is a peace officer or judge, which (d) does not \
    mention. (d-1) shows that the legislature wrote a separate presumption where it wanted one \
    outside (b)."
  changed := false

def driveByNeedsAssault_statute : StatuteAnswer driveByNeedsAssault where
  citation := "Tex. Penal Code § 22.02(a)-(b)"
  code := .PE
  sect := "22.02"
  words := "An offense under this section is a felony of the second degree, except that the offense is \
    a felony of the first degree if:"
  holding := "(b), including (b)(3), only grades 'an offense under this section'. That offense exists \
    only if the person commits assault under § 22.01 with one of the aggravators in (a). A \
    shooting that damages property but assaults no one is not reached."
  changed := false

end CaseLaw

end TxLaw.Rules.PE.AssaultGrading
