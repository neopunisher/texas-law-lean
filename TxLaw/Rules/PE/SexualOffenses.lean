import TxLaw.Rules.Core

/-!
# Penal Code §§ 22.011, 22.021 and 21.11: sexual assault and indecency with a child

One record of observable facts (`Facts`: one complainant, one occasion), one
definition per subdivision, and then whether the offense is made out, its grade,
and the 25-year minimum of § 22.021(f).

* §§ 2–4 read the **current text** (`sexualAssault`, `aggravated`, `indecency`,
  `grade22011`, `grade22021`, `grade2111`).
* § 5 reads the text **in force on the day of the offense** (`offense22011On`,
  `offense22021On`, `offense2111On` and the `grade…On` rules). These are
  three-valued: `some true` or `some false` where the words in force are known,
  and `none` where they are not established from what this project holds (an
  amending act that is not under `data/raw/session-laws/`), or where the day is
  before the first text read. A `none` is a gap, not an answer. For a yes or no
  use `offense…On`; `grade…On` is also `none` where there is no offense.
* § 6 is what the Court of Criminal Appeals has decided about **how many
  offenses** one occasion makes (`separateOffenses`).

**Court answers built in.** Knowledge of the child's age is not an element
(*Roof v. State*, 665 S.W.2d 490 (1984); *Johnson v. State*, 967 S.W.2d 848
(1998)). Lack of consent need not be shown for a child, whatever the accused's
age (*In re T.V.T.* (Tex. 2023)). "Prohibited from marrying" in § 22.011(f)
asks for facts that would be bigamy, not mere kinship (*Arteaga v. State*, 521
S.W.3d 329 (2017)). The medical care defense does not turn on the actor's occupation
(*Cornet v. State*, 359 S.W.3d 217 (2012), Part II.A.i, the opinion of the
Court). That a mere inspection, not only treatment, can raise it is Part II.A.ii
of *Cornet*, joined by four judges only: a plurality.

**Where earlier texts come from.** The enrolled bills (struck and underlined
words): 73R S.B. 1067 (the law before and after 1 September 1994), 74R S.B. 15,
79R S.B. 6, 80R H.B. 8, 81R H.B. 549, 82R S.B. 24, 84R H.B. 2589, 85R H.B. 29
and H.B. 1808, 86R H.B. 667 and S.B. 1259, 87R S.B. 1164 and H.B. 3607, 89R
H.B. 1422 and H.B. 3073. Opinions quoting old words: *Victory* and *Roof*
(§ 21.11 and former § 21.01(2)), *Bowles v. State*, 550 S.W.2d 84 (1977)
(former § 21.11(c), the one grade before 1981), *Arroyo v. State*, 559 S.W.3d
484 (2018) (§ 21.01(2) as amended in 1979), *Lewis* (the grade before 1981),
*Pizzo* (the words before 1 September 2001). The acts of 1995 ch. 273, 1997, 1999, 2001 and
2003 are not held; where one of them may have changed a clause the dated rules
answer `none` for the days it could affect.

**Not modelled.** Whether any fact happened; the sufficiency of evidence,
outcry, hearsay, jury unanimity, lesser-included offenses and jury charges;
parties (§ 7.02); attempt; continuous sexual abuse (§ 21.02); punishment
enhancement (§ 12.42) and registration; limitations; § 25.01(c) and the other
defenses of chapters 8 and 9; the words of §§ 22.011 before 1 September 1991
and 22.021 before 1 September 1987. This is a reading aid, not legal advice.

**Increases not computed here.** § 12.47 (bias), § 12.49 (a controlled
substance) and, for § 22.011 only, § 12.501 (retaliation against a public
servant) can raise these grades. For an offense on or after February 6, 2024,
apply `TxLaw.Rules.PE.PunishmentIncreases.punishment` to the grade.
-/

namespace TxLaw.Rules.PE.SexualOffenses

def cites : List (Code × String) :=
  [(.PE, "22.011"), (.PE, "22.021"), (.PE, "21.11"), (.PE, "21.01"), (.PE, "1.07"),
   (.PE, "22.04"), (.PE, "25.01"), (.PE, "25.02"), (.PE, "20A.02"), (.CR, "62.001"),
   (.PE, "12.32"), (.PE, "12.33"), (.PE, "12.34"), (.PE, "12.35")]

#guard citesExist cites

/-- The sections whose amendments the dated rules of § 5 account for. Where an
amending act is not held they answer `none` rather than apply later words. -/
def versioned : List (Code × String) :=
  [(.PE, "22.011"), (.PE, "22.021"), (.PE, "21.11"), (.PE, "21.01")]

/-! ## 1. Facts -/

/-- How the actor stands to the other person, as § 22.011(b)(8)–(14) names roles. -/
inductive Role where
  | none
  /-- "a public servant" -/ | publicServant
  /-- "a mental health services provider", § 22.011(c)(4) -/ | mentalHealthProvider
  /-- "a health care services provider", § 22.011(c)(3) -/ | healthCareProvider
  /-- "a clergyman" -/ | clergy
  /-- "an employee of a facility", § 22.011(c)(5) -/ | facilityEmployee
  /-- "a coach or tutor" -/ | coachOrTutor
  /-- "a caregiver hired to assist the other person with activities of daily life" -/ | caregiver
  deriving DecidableEq, Repr

/-- The relationships of § 25.02(a), as the actor knew them. -/
inductive Kin where
  | none
  /-- (a)(1) "ancestor or descendant by blood or adoption" -/ | ancestorOrDescendant
  /-- (a)(2) "current or former stepchild or stepparent" -/ | step
  /-- (a)(3) "parent's brother or sister" -/ | auntOrUncle
  /-- (a)(4) "brother or sister" -/ | sibling
  /-- (a)(5) "the children of the actor's brother or sister" -/ | nieceOrNephew
  /-- (a)(6) "the son or daughter of the actor's aunt or uncle" -/ | firstCousin
  deriving DecidableEq, Repr

/-- What was given under § 22.021(a)(2)(A)(vi). -/
inductive Substance where
  | flunitrazepam | ghb | ketamine
  /-- Any other "substance capable of impairing the victim's ability to appraise
  the nature of the act or to resist the act" (alcohol, for one). -/
  | otherImpairing
  deriving DecidableEq, Repr

/-- One actor, one other person, one occasion. Every field is something that
happened or was so at the time of the offense. -/
structure Facts where
  /-- The actor did the acts below intentionally or knowingly. §§ 22.011(a), 22.021(a)(1) -/
  intentionallyOrKnowingly : Bool := true
  /-- Age of the other person in completed years at the time of the offense. -/
  victimAge : Nat := 30
  /-- The other person is male. Read only for offenses before 2004, when the
  text said "female sexual organ". -/
  victimMale : Bool := false
  /-- "causes the penetration of the anus ... by any means" -/
  penetratedAnus : Bool := false
  /-- "causes the penetration of the ... sexual organ ... by any means". Contact
  reaching beneath the fold of the external genitalia is penetration
  (*Vernon v. State*, 841 S.W.2d 407 (1992)). -/
  penetratedSexualOrgan : Bool := false
  /-- "penetration of the mouth of [the other person] by the sexual organ of the actor" -/
  actorOrganPenetratedMouth : Bool := false
  /-- The other person's sexual organ contacted or penetrated "the mouth, anus,
  or sexual organ of another person, including the actor" -/
  victimOrganContact : Bool := false
  /-- A child's anus contacted "the mouth, anus, or sexual organ of another person" -/
  victimAnusContact : Bool := false
  /-- A child's mouth contacted "the anus or sexual organ of another person" -/
  victimMouthContact : Bool := false

  /-- The other person assented. § 22.011(b)(3), (5) "has not consented" -/
  consented : Bool := false
  /-- "by the use of physical force, violence". (b)(1) -/
  usedForceOrViolence : Bool := false
  /-- Compelled "by ... coercion". (b)(1); also (b)(8) "coerces" -/
  usedCoercion : Bool := false
  /-- "threatening to use force or violence against the other person". (b)(2) -/
  threatenedForceOnVictim : Bool := false
  /-- "or to cause harm to the other person". (b)(2) -/
  threatenedHarmToVictim : Bool := false
  /-- "the other person believes that the actor has the present ability to execute the threat". (b)(2) -/
  victimBelievedPresentAbility : Bool := false
  /-- "threatening to use force or violence against any person". (b)(7) -/
  threatenedForceOnAnyPerson : Bool := false
  /-- "the other person believes that the actor has the ability to execute the threat". (b)(7) -/
  victimBelievedAbility : Bool := false
  /-- "unconscious or physically unable to resist". (b)(3) -/
  unconsciousOrUnableToResist : Bool := false
  /-- "the actor knows" it. (b)(3) -/
  actorKnewUnableToResist : Bool := false
  /-- "as a result of mental disease or defect ... incapable either of
  appraising the nature of the act or of resisting it". (b)(4) -/
  mentallyIncapable : Bool := false
  /-- "the actor knows" it. (b)(4) -/
  actorKnewMentallyIncapable : Bool := false
  /-- "unaware that the sexual assault is occurring". (b)(5) -/
  unaware : Bool := false
  /-- "the actor knows" it. (b)(5) -/
  actorKnewUnaware : Bool := false
  /-- "intoxicated or impaired by any substance to the extent that the other
  person is incapable of consenting". (b)(6), from 2025 -/
  intoxicatedPastConsenting : Bool := false
  /-- "the actor knows" it. (b)(6), from 2025 -/
  actorKnewIntoxicated : Bool := false
  /-- The actor "intentionally impaired the other person's power to appraise or
  control [their] conduct by administering any substance without the other
  person's knowledge". Former (b)(6), before 1 September 2025 -/
  secretlyDruggedByActor : Bool := false
  /-- The actor's role. (b)(8)–(14) -/
  role : Role := .none
  /-- "a patient or former patient of the actor". (b)(9) -/
  victimIsPatient : Bool := false
  /-- "a resident" of the facility the actor works for. (b)(11) -/
  victimIsResident : Bool := false
  /-- The actor got submission by exploiting the other person's (emotional)
  dependency; for clergy, in the professional character of spiritual adviser.
  (b)(9), (10), (13), (14) -/
  exploitedDependency : Bool := false
  /-- In an assisted reproduction procedure, donor material was used to whose
  use the patient had "not expressly consented". (b)(12) -/
  unconsentedDonorMaterial : Bool := false
  /-- The actor knew that. (b)(12) -/
  actorKnewDonorUnconsented : Bool := false

  /-- The actor was legally married to the other person at the time.
  § 22.011(e)(1), former (g); § 21.11(b-1). Before 1 September 1995 spouses living apart or
  with a divorce or maintenance suit pending did not count (former
  § 22.011(c)(2)): enter `false` for them. -/
  married : Bool := false
  /-- Months by which the actor is older than the other person; `0` if not
  older. "not more than three years" is at most `36`.

  **Set it for every child.** The age defenses of §§ 22.011(e)(2) and 21.11(b)
  are affirmative defenses, but at the default `0`, with the other defaults,
  they are raised: under § 22.011 for a child of 14 to 16, and under § 21.11,
  which has no age floor, for any child under 17. For an adult actor enter the
  difference (`240`, say), even where the case does not dwell on it. -/
  monthsActorOlder : Nat := 0
  /-- There was "bodily injury or the threat of bodily injury". Read only for a
  married actor before 1 September 1994 (former § 22.011(g)): enter it for one,
  or the dated rule for § 22.011 finds no offense. -/
  bodilyInjuryOrThreat : Bool := false
  /-- The actor believed the child was 17 or older. -/
  actorBelievedVictimAdult : Bool := false
  /-- Actor and other person are of the same sex. § 21.11(b)(1) -/
  sameSex : Bool := false
  /-- "did not use duress, force, or a threat" negated: the actor did. § 21.11(b)(2) -/
  usedDuressForceOrThreat : Bool := false
  /-- The actor was "required under Chapter 62 ... to register for life as a sex offender" -/
  lifetimeRegistrant : Bool := false
  /-- The actor had "a reportable conviction or adjudication for an offense under this section" -/
  priorReportableSameSection : Bool := false
  /-- The relationship under § 25.02, if any. § 22.011(e)(2)(B)(ii)(b), (f)(1)(B) -/
  kin : Kin := .none
  /-- The actor was legally married to someone else. § 25.01(a)(1) -/
  actorMarriedToAnother : Bool := false
  /-- The actor knew the other person was married to someone else. § 25.01(a)(2) -/
  knewVictimMarriedToAnother : Bool := false
  /-- "the conduct consisted of medical care for the child". § 22.011(d). The
  words do not say whether a mere inspection counts; enter `true` for one on the
  view of the *Cornet* plurality (Part II.A.ii). -/
  medicalCare : Bool := false
  /-- There was contact between the child's anus or sexual organ and "the mouth,
  anus, or sexual organ of the actor or a third party". § 22.011(d) -/
  genitalContactDuringCare : Bool := false
  /-- Before the offense the child "had ... engaged promiscuously in" such
  conduct (before age 14 counts, *May v. State*, 919 S.W.2d 422 (1996)).
  Former §§ 22.011(d)(1), 21.11(b), before 1 September 1994 -/
  childPromiscuous : Bool := false

  /-- "causes serious bodily injury or attempts to cause the death of the victim
  or another person in the course of the same criminal episode". § 22.021(a)(2)(A)(i) -/
  seriousInjuryOrAttemptedDeath : Bool := false
  /-- "places the victim in fear that ... death, serious bodily injury, or
  kidnapping will be imminently inflicted on any person". (ii) -/
  fearOfImminentDeathInjuryKidnap : Bool := false
  /-- ... fear "that any person will become the victim of an offense under
  Section 20A.02(a)(3), (4), (7), or (8)" (sex trafficking). (ii) -/
  fearOfTrafficking : Bool := false
  /-- "in the presence of the victim threatens to cause ... the death, serious
  bodily injury, or kidnapping of any person". (iii) -/
  threatenedDeathInjuryKidnap : Bool := false
  /-- The same threat of a § 20A.02(a)(3), (4), (7) or (8) offense. (iii) -/
  threatenedTrafficking : Bool := false
  /-- "uses or exhibits a deadly weapon in the course of the same criminal episode". (iv) -/
  deadlyWeapon : Bool := false
  /-- "acts in concert with another who engages in conduct described by
  Subdivision (1) directed toward the same victim" in the same episode. (v) -/
  actedInConcert : Bool := false
  /-- What the actor administered or provided to the victim "with the intent of
  facilitating the commission of the offense". (vi) -/
  substanceGiven : Option Substance := none
  /-- "by reason of age or physical or mental disease, defect, or injury is
  substantially unable to protect the person's self from harm or to provide
  food, shelter, or medical care". § 22.021(b)(3) -/
  unableToProtectSelf : Bool := false

  /-- Acts done "with the intent to arouse or gratify the sexual desire of any person". § 21.11(a)(2), (c) -/
  intentToArouse : Bool := false
  /-- A touching of the child's anus or "any part of the genitals" (through
  clothing or not). A girl's external genital area counts, not the vagina only
  (*Clark v. State*, 558 S.W.2d 887 (1977)). § 21.11(c)(1) -/
  touchedAnusOrGenitals : Bool := false
  /-- A touching of the child's breast. § 21.11(c)(1) -/
  touchedBreast : Bool := false
  /-- The touching was through clothing only. -/
  throughClothing : Bool := false
  /-- The touching of the child was done by the child (or another) at the
  actor's direction. § 21.11(a)(1) "causes the child to engage" -/
  touchingByChild : Bool := false
  /-- "any touching of any part of the body of a child ... with the anus,
  breast, or any part of the genitals of a person". § 21.11(c)(2) -/
  touchedChildWithIntimatePart : Bool := false
  /-- The actor exposed the actor's "anus or any part of the ... genitals". § 21.11(a)(2)(A) -/
  actorExposed : Bool := false
  /-- "knowing the child is present". § 21.11(a)(2)(A) -/
  knewChildPresent : Bool := false
  /-- "causes the child to expose the child's anus or any part of the child's genitals". (a)(2)(B) -/
  causedChildToExpose : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. § 22.011: sexual assault -/

/-- § 22.011(b)(1): compelled "by the use of physical force, violence, or coercion". -/
def s22011b1 (x : Facts) : Bool := x.usedForceOrViolence || x.usedCoercion

/-- (b)(2): threats of force, violence or harm, "and the other person believes
that the actor has the present ability to execute the threat". -/
def s22011b2 (x : Facts) : Bool :=
  (x.threatenedForceOnVictim || x.threatenedHarmToVictim) && x.victimBelievedPresentAbility

/-- (b)(3): "has not consented and the actor knows the other person is
unconscious or physically unable to resist". -/
def s22011b3 (x : Facts) : Bool :=
  !x.consented && x.unconsciousOrUnableToResist && x.actorKnewUnableToResist

/-- (b)(4): known mental incapacity to appraise or resist. -/
def s22011b4 (x : Facts) : Bool := x.mentallyIncapable && x.actorKnewMentallyIncapable

/-- (b)(5): "has not consented and the actor knows the other person is unaware". -/
def s22011b5 (x : Facts) : Bool := !x.consented && x.unaware && x.actorKnewUnaware

/-- (b)(6): "the actor knows that the other person is intoxicated or impaired by
any substance to the extent that the other person is incapable of consenting". -/
def s22011b6 (x : Facts) : Bool := x.intoxicatedPastConsenting && x.actorKnewIntoxicated

/-- (b)(7): threats against "any person", believed. -/
def s22011b7 (x : Facts) : Bool := x.threatenedForceOnAnyPerson && x.victimBelievedAbility

/-- (b)(8): "the actor is a public servant who coerces the other person". -/
def s22011b8 (x : Facts) : Bool := x.role == .publicServant && x.usedCoercion

/-- (b)(9): a mental health or health care services provider exploiting a
patient's or former patient's "emotional dependency". -/
def s22011b9 (x : Facts) : Bool :=
  (x.role == .mentalHealthProvider || x.role == .healthCareProvider) &&
    x.victimIsPatient && x.exploitedDependency

/-- (b)(10): a clergyman exploiting emotional dependency. -/
def s22011b10 (x : Facts) : Bool := x.role == .clergy && x.exploitedDependency

/-- (b)(11): a facility employee and a resident, "unless the employee and
resident are formally or informally married". -/
def s22011b11 (x : Facts) : Bool := x.role == .facilityEmployee && x.victimIsResident && !x.married

/-- (b)(12): donor material the patient did not expressly consent to, knowingly. -/
def s22011b12 (x : Facts) : Bool :=
  x.role == .healthCareProvider && x.unconsentedDonorMaterial && x.actorKnewDonorUnconsented

/-- (b)(13): a coach or tutor exploiting dependency. -/
def s22011b13 (x : Facts) : Bool := x.role == .coachOrTutor && x.exploitedDependency

/-- (b)(14): a hired caregiver exploiting dependency. -/
def s22011b14 (x : Facts) : Bool := x.role == .caregiver && x.exploitedDependency

/-- A circumstance of § 22.011(b) other than (b)(12). -/
def withoutConsentOtherThan12 (x : Facts) : Bool :=
  s22011b1 x || s22011b2 x || s22011b3 x || s22011b4 x || s22011b5 x || s22011b6 x ||
  s22011b7 x || s22011b8 x || s22011b9 x || s22011b10 x || s22011b11 x || s22011b13 x ||
  s22011b14 x

/-- "without the consent of the other person": one of § 22.011(b)(1)–(14)
(`CaseLaw.consentListExclusive`). § 22.021(c) uses the same list. -/
def withoutConsent (x : Facts) : Bool := withoutConsentOtherThan12 x || s22011b12 x

/-- § 22.011(c)(1): "Child" means a person younger than 17. -/
def isChild (x : Facts) : Bool := x.victimAge < 17

/-- § 22.011(a)(1)(A). -/
def s22011a1A (x : Facts) : Bool :=
  x.intentionallyOrKnowingly && (x.penetratedAnus || x.penetratedSexualOrgan) && withoutConsent x
/-- (a)(1)(B). -/
def s22011a1B (x : Facts) : Bool :=
  x.intentionallyOrKnowingly && x.actorOrganPenetratedMouth && withoutConsent x
/-- (a)(1)(C). -/
def s22011a1C (x : Facts) : Bool :=
  x.intentionallyOrKnowingly && x.victimOrganContact && withoutConsent x
/-- § 22.011(a)(1). -/
def s22011a1 (x : Facts) : Bool := s22011a1A x || s22011a1B x || s22011a1C x

/-- § 22.011(a)(2)(A): "causes the penetration of the anus or sexual organ of a
child by any means". Consent and knowledge of age play no part. -/
def s22011a2A (x : Facts) : Bool :=
  x.intentionallyOrKnowingly && isChild x && (x.penetratedAnus || x.penetratedSexualOrgan)
/-- (a)(2)(B). -/
def s22011a2B (x : Facts) : Bool :=
  x.intentionallyOrKnowingly && isChild x && x.actorOrganPenetratedMouth
/-- (a)(2)(C). -/
def s22011a2C (x : Facts) : Bool :=
  x.intentionallyOrKnowingly && isChild x && x.victimOrganContact
/-- (a)(2)(D). -/
def s22011a2D (x : Facts) : Bool :=
  x.intentionallyOrKnowingly && isChild x && x.victimAnusContact
/-- (a)(2)(E). -/
def s22011a2E (x : Facts) : Bool :=
  x.intentionallyOrKnowingly && isChild x && x.victimMouthContact
/-- § 22.011(a)(2). -/
def s22011a2 (x : Facts) : Bool :=
  s22011a2A x || s22011a2B x || s22011a2C x || s22011a2D x || s22011a2E x

/-- Facts that would make a marriage of these two bigamy under § 25.01, which is
what "prohibited from marrying ... under Section 25.01" asks (*Arteaga*). -/
def bigamyProhibited (x : Facts) : Bool := x.actorMarriedToAnother || x.knewVictimMarriedToAnother

/-- § 22.011(d): medical care with no genital contact. A defense to (a)(2). -/
def s22011d (x : Facts) : Bool := x.medicalCare && !x.genitalContactDuringCare

/-- § 22.011(e)(1): the actor was the child's spouse. -/
def s22011e1 (x : Facts) : Bool := x.married

/-- (e)(2)(A)(i)–(ii), joined by "or": lost only by one who is both
(`CaseLaw.registrationClauses`). -/
def registrationClear (x : Facts) : Bool := !x.lifetimeRegistrant || !x.priorReportableSameSection

/-- § 22.011(e)(2): not more than three years older, the victim 14 or older and
not within § 25.01 or § 25.02. -/
def s22011e2 (x : Facts) : Bool :=
  decide (x.monthsActorOlder ≤ 36) && registrationClear x &&
  decide (14 ≤ x.victimAge) && !bigamyProhibited x && x.kin == .none

/-- **Sexual assault, current text.** The defenses reach only (a)(2). -/
def sexualAssault (x : Facts) : Bool :=
  s22011a1 x || (s22011a2 x && !(s22011d x || s22011e1 x || s22011e2 x))

/-- § 22.011(f)(1): first degree if the victim was within § 25.01 or § 25.02. -/
def s22011f1 (x : Facts) : Bool := bigamyProhibited x || x.kin != .none

/-- (f)(2): state jail felony for (a)(1) conduct where express consent under
(b)(12) is what is missing (`CaseLaw.stateJailReach`). -/
def s22011f2 (x : Facts) : Bool := s22011a1 x && s22011b12 x && !withoutConsentOtherThan12 x

/-- An offense under (a)(2): the conduct, with no defense of (d) or (e) to it. -/
def s22011a2Stands (x : Facts) : Bool := s22011a2 x && !(s22011d x || s22011e1 x || s22011e2 x)

/-- The grade under § 22.011(f); `none` if no offense. The state jail grade of
(f)(2) is for an offense "committed under Subsection (a)(1)": it is lost where an
offense under (a)(2) is also made out, not where (a)(2) conduct is answered by a
defense.
**A choice:** one act can be both an (a)(1) offense that lacks only the consent
of (b)(12) and an (a)(2) offense with no defense to it. (f)(2) reaches the first
and the general second degree grade the second; the text does not say which
governs. This computes second degree
(`CaseLaw.stateJailBothSubsections`).
**A choice:** (f)(1) and (f)(2) both reach a (b)(12)-only offense against a
patient within § 25.01 or § 25.02; this computes first degree
(`CaseLaw.firstDegreeOrStateJail`). -/
def grade22011 (x : Facts) : Option Grade :=
  if !sexualAssault x then none
  else if s22011f1 x then some .first
  else if s22011f2 x && !s22011a2Stands x then some .stateJail
  else some .second

/-! ## 3. § 22.021: aggravated sexual assault -/

/-- § 22.021(a)(1)(A), the words of § 22.011(a)(1). -/
def s22021a1A (x : Facts) : Bool := s22011a1 x
/-- § 22.021(a)(1)(B), the words of § 22.011(a)(2), with the medical care defense
of § 22.021(d). The defenses of § 22.011(e) are not carried over. -/
def s22021a1B (x : Facts) : Bool := s22011a2 x && !s22011d x

/-- § 22.021(a)(2)(A)(i). -/
def s22021a2Ai (x : Facts) : Bool := x.seriousInjuryOrAttemptedDeath
/-- (a)(2)(A)(ii). -/
def s22021a2Aii (x : Facts) : Bool := x.fearOfImminentDeathInjuryKidnap || x.fearOfTrafficking
/-- (a)(2)(A)(iii). -/
def s22021a2Aiii (x : Facts) : Bool := x.threatenedDeathInjuryKidnap || x.threatenedTrafficking
/-- (a)(2)(A)(iv). -/
def s22021a2Aiv (x : Facts) : Bool := x.deadlyWeapon
/-- (a)(2)(A)(v). -/
def s22021a2Av (x : Facts) : Bool := x.actedInConcert
/-- (a)(2)(A)(vi). -/
def s22021a2Avi (x : Facts) : Bool := x.substanceGiven.isSome
/-- § 22.021(a)(2)(A), any of (i)–(vi). -/
def s22021a2A (x : Facts) : Bool :=
  s22021a2Ai x || s22021a2Aii x || s22021a2Aiii x || s22021a2Aiv x || s22021a2Av x || s22021a2Avi x
/-- (a)(2)(B): "the victim is younger than 14 years of age". -/
def s22021a2B (x : Facts) : Bool := x.victimAge < 14
/-- (a)(2)(C): "an elderly individual" ("a person 65 years of age or older",
§ 22.04(c)(2), which § 22.021(b)(2) adopts: Core's `isElderly`) "or a disabled
individual" (older than 13 and substantially unable, § 22.021(b)(3)). -/
def s22021a2C (x : Facts) : Bool :=
  isElderly x.victimAge || (decide (13 < x.victimAge) && x.unableToProtectSelf)

/-- **Aggravated sexual assault, current text.** -/
def aggravated (x : Facts) : Bool :=
  (s22021a1A x || s22021a1B x) && (s22021a2A x || s22021a2B x || s22021a2C x)

/-- § 22.021(e): "a felony of the first degree". -/
def grade22021 (x : Facts) : Option Grade := if aggravated x then some .first else none

/-- § 22.021(f): is the minimum term 25 years? Under 10, or under 14 and
committed in a manner of (a)(2)(A). -/
def s22021f (x : Facts) : Bool :=
  aggravated x && (decide (x.victimAge < 10) || (s22021a2B x && s22021a2A x))

/-- The minimum prison term in years for aggravated sexual assault: 25 under
(f), else 5 (§ 12.32(a)). -/
def minYears22021 (x : Facts) : Option Nat :=
  if !aggravated x then none else if s22021f x then some 25 else some 5

/-! ## 4. § 21.11: indecency with a child -/

/-- § 21.11(c): "sexual contact", by either of (1) and (2), with intent to
arouse or gratify. -/
def s2111c (x : Facts) : Bool :=
  x.intentToArouse && (x.touchedAnusOrGenitals || x.touchedBreast || x.touchedChildWithIntimatePart)
/-- § 21.11(a)(1): sexual contact with a child, or causing the child to engage in it. -/
def s2111a1 (x : Facts) : Bool := isChild x && s2111c x
/-- § 21.11(a)(2)(A): exposure "knowing the child is present". -/
def s2111a2A (x : Facts) : Bool :=
  isChild x && x.intentToArouse && x.actorExposed && x.knewChildPresent
/-- § 21.11(a)(2)(B): causing the child to expose. -/
def s2111a2B (x : Facts) : Bool := isChild x && x.intentToArouse && x.causedChildToExpose
/-- § 21.11(a)(2). -/
def s2111a2 (x : Facts) : Bool := s2111a2A x || s2111a2B x

/-- § 21.11(b): close in age, "of the opposite sex", no duress, force or threat,
and the registration clause. -/
def s2111b (x : Facts) : Bool :=
  decide (x.monthsActorOlder ≤ 36) && !x.sameSex && !x.usedDuressForceOrThreat && registrationClear x
/-- § 21.11(b-1): the actor was the child's spouse. -/
def s2111b_1 (x : Facts) : Bool := x.married

/-- **Indecency with a child, current text**, by contact or exposure. -/
def indecency (x : Facts) : Bool := (s2111a1 x || s2111a2 x) && !(s2111b x || s2111b_1 x)

/-- § 21.11(d): second degree by contact, third by exposure. Where the facts
show both they are two offenses (`separateOffenses`); this gives the higher. -/
def grade2111 (x : Facts) : Option Grade :=
  if !indecency x then none else if s2111a1 x then some .second else some .third

/-! ### Statements about the current text -/

/-- Mistake about age changes nothing under any of the three sections. -/
theorem mistake_of_age_irrelevant (x : Facts) (b : Bool) :
    let y := { x with actorBelievedVictimAdult := b }
    sexualAssault y = sexualAssault x ∧ aggravated y = aggravated x ∧ indecency y = indecency x :=
  ⟨rfl, rfl, rfl⟩

/-- **The age and marriage defenses do not reach aggravated sexual assault.** -/
theorem no_romeo_defense_to_aggravated (x : Facts) (b : Bool) (n : Nat) :
    aggravated { x with married := b, monthsActorOlder := n, role := .none } =
      aggravated { x with married := false, monthsActorOlder := 0, role := .none } := by
  rfl

/-- No defense of § 22.011(d) or (e) answers proof of lack of consent. -/
theorem no_defense_without_consent (x : Facts) (h : s22011a1 x = true) : sexualAssault x = true := by
  simp [sexualAssault, h]

/-- For a child under 14 who was penetrated, with no medical care, the offense
is aggravated and first degree whatever was consented to (*T.V.T.*). -/
theorem under_14_is_aggravated (x : Facts) (hk : x.intentionallyOrKnowingly = true)
    (hp : x.penetratedSexualOrgan = true) (ha : x.victimAge < 14) (hm : x.medicalCare = false) :
    grade22021 x = some .first := by
  have h17 : x.victimAge < 17 := Nat.lt_trans ha (by decide)
  simp [grade22021, aggravated, s22021a1B, s22011a2, s22011a2A, isChild, s22011d, s22021a2B,
    hk, hp, ha, h17, hm]

/-! ### Worked cases -/

-- Sex with a 15-year-old by a 17-year-old, both willing: a defense. By a 20-year-old: second degree.
example : grade22011 { victimAge := 15, penetratedSexualOrgan := true, consented := true,
                       monthsActorOlder := 24 } = none ∧
    grade22011 { victimAge := 15, penetratedSexualOrgan := true, consented := true,
                 monthsActorOlder := 60 } = some .second := by decide
-- An adult with no circumstance of (b): no offense, however the act is described.
example : sexualAssault { penetratedSexualOrgan := true } = false := by decide
-- Unconscious adult, known to the actor: second degree; with a deadly weapon, first.
example : grade22011 { penetratedSexualOrgan := true, unconsciousOrUnableToResist := true,
                       actorKnewUnableToResist := true } = some .second ∧
    grade22021 { penetratedSexualOrgan := true, unconsciousOrUnableToResist := true,
                 actorKnewUnableToResist := true, deadlyWeapon := true } = some .first := by decide
-- Sex with a child by an actor married to someone else: first degree (*Arteaga*).
example : grade22011 { victimAge := 15, penetratedSexualOrgan := true,
                       actorMarriedToAnother := true } = some .first := by decide
-- (b)(12) alone, a child of 16, medical care with no genital contact: (d) answers (a)(2), so
-- the offense left is under (a)(1), a state jail felony. With genital contact, second degree.
example :
    let x : Facts := { victimAge := 16, penetratedSexualOrgan := true, role := .healthCareProvider,
                       unconsentedDonorMaterial := true, actorKnewDonorUnconsented := true,
                       medicalCare := true, monthsActorOlder := 300 }
    grade22011 x = some .stateJail ∧
    grade22011 { x with genitalContactDuringCare := true } = some .second := by decide
-- The same act on a child of 16 with no medical care is within (f)(2) under (a)(1) and is also
-- an (a)(2) offense; computed as second degree (`CaseLaw.stateJailBothSubsections`).
example :
    let x : Facts := { victimAge := 16, penetratedSexualOrgan := true, role := .healthCareProvider,
                       unconsentedDonorMaterial := true, actorKnewDonorUnconsented := true,
                       monthsActorOlder := 300 }
    s22011f2 x = true ∧ s22011a2Stands x = true ∧ grade22011 x = some .second := by decide
-- Both (f)(1) and (f)(2): the provider's sister. Computed as first degree
-- (`CaseLaw.firstDegreeOrStateJail`).
example :
    let x : Facts := { penetratedSexualOrgan := true, role := .healthCareProvider, kin := .sibling,
                       unconsentedDonorMaterial := true, actorKnewDonorUnconsented := true }
    s22011f1 x = true ∧ s22011f2 x = true ∧ grade22011 x = some .first := by decide
-- A five-year-old: 25 years at least. A twelve-year-old with no (a)(2)(A) manner: 5.
example : minYears22021 { victimAge := 5, penetratedAnus := true } = some 25 ∧
    minYears22021 { victimAge := 12, penetratedAnus := true } = some 5 := by decide
-- The same assault on a victim of 64 is sexual assault, second degree; on a victim of 65
-- it is aggravated, first degree: (a)(2)(C). A disabled victim counts from 14, not at 13.
example : grade22021 { victimAge := 64, penetratedSexualOrgan := true, usedForceOrViolence := true }
      = none ∧
    grade22021 { victimAge := 65, penetratedSexualOrgan := true, usedForceOrViolence := true }
      = some .first ∧
    s22021a2C { victimAge := 14, unableToProtectSelf := true } = true ∧
    s22021a2C { victimAge := 13, unableToProtectSelf := true } = false := by decide
-- A digital examination as medical care is not an offense; with oral contact it is.
example : aggravated { victimAge := 8, penetratedSexualOrgan := true, medicalCare := true } = false ∧
    aggravated { victimAge := 8, penetratedSexualOrgan := true, medicalCare := true,
                 genitalContactDuringCare := true } = true := by decide
-- Indecency: touching a breast through clothing (second degree); exposure (third).
example : grade2111 { victimAge := 12, intentToArouse := true, touchedBreast := true,
                      throughClothing := true, monthsActorOlder := 240 } = some .second ∧
    grade2111 { victimAge := 12, intentToArouse := true, actorExposed := true,
                knewChildPresent := true, monthsActorOlder := 240 } = some .third := by decide

/-! ## 5. The text in force on the day of the offense

Each amending act applies only to an offense committed on or after its effective
date, so the day is the day of the offense. Three-valued: see the module doc. -/

/-- Some clause is met: `some true` if one is known to be; else unknown if one is unknown. -/
def anyOf (l : List (Option Bool)) : Option Bool :=
  if l.contains (some true) then some true else if l.contains none then none else some false

/-- All clauses are met: `some false` if one is known not to be; else unknown if one is unknown. -/
def allOf (l : List (Option Bool)) : Option Bool :=
  if l.contains (some false) then some false else if l.contains none then none else some true

/-- A clause added on a known day. -/
def addedOn (since : Day) (d : Day) (met : Bool) : Option Bool :=
  some (met && decide (since ≤ d))

/-- A clause absent before `absentBefore` and known present from `presentFrom`;
the act between that added it is not held. -/
def addedBetween (absentBefore presentFrom d : Day) (met : Bool) : Option Bool :=
  if !met then some false
  else if presentFrom ≤ d then some true
  else if d < absentBefore then some false
  else none

/-- § 22.011(b) on day `d`. Unknown before 1 September 1991.

(1) "coercion" and (2) "harm" were added 1 September 2017 (H.B. 1808). (6) was
the administering clause until 1 September 2025 (H.B. 3073). (8) from 1994; (9)
for mental health providers and (10) from 1995; the health care provider words
of (9) and clause (11) were added between 1997 and 2004; (12) from 2019, (13)
and (14) from 2021. -/
def withoutConsentOn (d : Day) (x : Facts) : Option Bool :=
  if d < date 1991 9 1 then none else
  anyOf
    [some x.usedForceOrViolence,
     addedOn (date 2017 9 1) d x.usedCoercion,
     some (x.threatenedForceOnVictim && x.victimBelievedPresentAbility),
     addedOn (date 2017 9 1) d (x.threatenedHarmToVictim && x.victimBelievedPresentAbility),
     some (s22011b3 x), some (s22011b4 x), some (s22011b5 x),
     some (if date 2025 9 1 ≤ d then s22011b6 x else x.secretlyDruggedByActor),
     some (s22011b7 x),
     addedOn (date 1994 9 1) d (s22011b8 x),
     addedOn (date 1995 9 1) d
       (x.role == .mentalHealthProvider && x.victimIsPatient && x.exploitedDependency),
     addedBetween (date 1997 9 1) (date 2004 2 1) d
       (x.role == .healthCareProvider && x.victimIsPatient && x.exploitedDependency),
     addedOn (date 1995 9 1) d (s22011b10 x),
     addedBetween (date 1997 9 1) (date 2004 2 1) d (s22011b11 x),
     addedOn (date 2019 9 1) d (s22011b12 x),
     addedOn (date 2021 9 1) d (s22011b13 x),
     addedOn (date 2021 9 1) d (s22011b14 x)]

/-- Penetration of the sexual organ: "female sexual organ" in the older text. -/
def organPenetrationOn (d : Day) (x : Facts) : Option Bool :=
  if !x.victimMale then some x.penetratedSexualOrgan
  else addedBetween (date 1997 9 1) (date 2004 2 1) d x.penetratedSexualOrgan

/-- The penetration and contact clauses of (a)(1)(A)–(C) on day `d`. -/
def actsA1On (d : Day) (x : Facts) : Option Bool :=
  anyOf [some x.penetratedAnus, organPenetrationOn d x, some x.actorOrganPenetratedMouth,
    some x.victimOrganContact]

/-- The clauses of (a)(2)(A)–(E) on day `d`; (E), the child's mouth, was added
between 1997 and 2004. -/
def actsA2On (d : Day) (x : Facts) : Option Bool :=
  anyOf [some x.penetratedAnus, organPenetrationOn d x, some x.actorOrganPenetratedMouth,
    some x.victimOrganContact, some x.victimAnusContact,
    addedBetween (date 1997 9 1) (date 2004 2 1) d x.victimMouthContact]

/-- § 22.011(a)(1) on day `d`. -/
def s22011a1On (d : Day) (x : Facts) : Option Bool :=
  allOf [some x.intentionallyOrKnowingly, actsA1On d x, withoutConsentOn d x]

/-- § 22.011(a)(2) conduct on day `d`, before any defense. -/
def s22011a2On (d : Day) (x : Facts) : Option Bool :=
  allOf [some (x.intentionallyOrKnowingly && isChild x), actsA2On d x]

/-- The medical care defense on day `d`; before 1 September 1994 it had no
exception for genital contact. -/
def medicalOn (d : Day) (x : Facts) : Bool :=
  x.medicalCare && (decide (d < date 1994 9 1) || !x.genitalContactDuringCare)

/-- The promiscuity defense, repealed 1 September 1994: the child 14 or older.
*Hernandez v. State*, 861 S.W.2d 908 (1993): consent need not be in issue. -/
def promiscuityOn (d : Day) (x : Facts) : Bool :=
  decide (d < date 1994 9 1) && decide (14 ≤ x.victimAge) && x.childPromiscuous

/-- The registration clause on day `d`: added after 1 September 1997; known
present from `presentFrom`. -/
def registrationOn (presentFrom d : Day) (x : Facts) : Option Bool :=
  if d < date 1997 9 1 || registrationClear x then some true
  else if presentFrom ≤ d then some false
  else none

/-- § 22.011(e)(2) on day `d`: two years and no age floor before 1 September
1994; then three years and a victim of 14; the § 25.01 exception from 2005 and
the § 25.02 exception from 2019. -/
def ageDefense22011On (d : Day) (x : Facts) : Option Bool :=
  allOf
    [some (decide (x.monthsActorOlder ≤ if d < date 1994 9 1 then 24 else 36)),
     some (decide (d < date 1994 9 1) || decide (14 ≤ x.victimAge)),
     registrationOn (date 2004 2 1) d x,
     some (decide (d < date 2005 9 1) || !bigamyProhibited x),
     some (decide (d < date 2019 9 1) || x.kin == .none)]

/-- An offense under (a)(2) on day `d`: the conduct, with no defense to it. -/
def s22011a2StandsOn (d : Day) (x : Facts) : Option Bool :=
  allOf [s22011a2On d x,
    (anyOf [some (medicalOn d x), some (promiscuityOn d x), some x.married,
       ageDefense22011On d x]).map (!·)]

/-- Former § 22.011(g), struck from 1 September 1994 (73R S.B. 1067): "A
prosecution against a spouse under this section requires a showing of bodily
injury or the threat of bodily injury." Is such a showing missing? "This section"
is § 22.011: `offense22021On` does not read it. -/
def spouseBarOn (d : Day) (x : Facts) : Bool :=
  decide (d < date 1994 9 1) && x.married && !x.bodilyInjuryOrThreat

/-- **Sexual assault on day `d`.** Before 1 September 2009 a spouse was not a
"child"; from then marriage is a defense: the result is the same. Before 1
September 1994 a spouse was prosecuted only on a showing of bodily injury or its
threat (`spouseBarOn`). -/
def offense22011On (d : Day) (x : Facts) : Option Bool :=
  if d < date 1991 9 1 then none
  else if spouseBarOn d x then some false
  else anyOf [s22011a1On d x, s22011a2StandsOn d x]

/-- (f)(2) on day `d`: an (a)(1) offense that is without consent by (b)(12) and no
other circumstance in the list then in force (`CaseLaw.stateJailReach`). -/
def s22011f2On (d : Day) (x : Facts) : Bool :=
  s22011a1On d x == some true && s22011b12 x &&
    withoutConsentOn d { x with unconsentedDonorMaterial := false } == some false

/-- The grade on day `d`: first degree within § 25.01 from 2005, within § 25.02
from 2019; state jail for (b)(12) alone from 2019, unless an offense under (a)(2)
is also made out (`CaseLaw.stateJailBothSubsections`); otherwise second. -/
def grade22011On (d : Day) (x : Facts) : Option Grade :=
  if offense22011On d x != some true then none
  else if (date 2005 9 1 ≤ d && bigamyProhibited x) || (date 2019 9 1 ≤ d && x.kin != .none) then
    some .first
  else if date 2019 9 1 ≤ d && s22011f2On d x && s22011a2StandsOn d x != some true then
    some .stateJail
  else some .second

/-- (a)(2)(A)(vi) on day `d`: absent before 1995; rohypnol, GHB and ketamine by
2003; "any substance capable of impairing" from 1 September 2017. -/
def substanceOn (d : Day) (x : Facts) : Option Bool :=
  match x.substanceGiven with
  | none => some false
  | some s =>
    if date 2017 9 1 ≤ d then some true
    else if d < date 1995 9 1 then some false
    else if date 2003 9 1 ≤ d then some (s != .otherImpairing)
    else none

/-- (a)(2)(C) on day `d`: the elderly from 1995; the disabled added by 2003.
Before 1 September 2015 the definition was § 22.04's, which began after age 14. -/
def vulnerableOn (d : Day) (x : Facts) : Option Bool :=
  anyOf
    [addedOn (date 1995 9 1) d (isElderly x.victimAge),
     if date 2015 9 1 ≤ d then some (decide (13 < x.victimAge) && x.unableToProtectSelf)
     else if x.victimAge == 14 && x.unableToProtectSelf && date 1995 9 1 ≤ d then none
     else addedBetween (date 1995 9 1) (date 2003 9 1) d
       (decide (14 < x.victimAge) && x.unableToProtectSelf)]

/-- § 22.021(a)(2)(A) on day `d`: (v) from 1994; the sex trafficking words of
(ii) and (iii) from 2011. -/
def aggravatingMannerOn (d : Day) (x : Facts) : Option Bool :=
  anyOf
    [some (s22021a2Ai x), some x.fearOfImminentDeathInjuryKidnap,
     addedOn (date 2011 9 1) d x.fearOfTrafficking, some x.threatenedDeathInjuryKidnap,
     addedOn (date 2011 9 1) d x.threatenedTrafficking, some (s22021a2Aiv x),
     addedOn (date 1994 9 1) d (s22021a2Av x), substanceOn d x]

/-- **Aggravated sexual assault on day `d`**, from 1 September 1987. Before 1
September 2009 the child of (a)(1)(B) could not be the actor's spouse; since
then marriage is no defense to this section. -/
def offense22021On (d : Day) (x : Facts) : Option Bool :=
  if d < date 1987 9 1 then none else
  allOf
    [anyOf [s22011a1On d x,
       allOf [s22011a2On d x,
         some (!medicalOn d x && !(x.married && decide (d < date 2009 9 1)))]],
     anyOf [aggravatingMannerOn d x, some (s22021a2B x), vulnerableOn d x]]

/-- § 22.021(e) on day `d`. -/
def grade22021On (d : Day) (x : Facts) : Option Grade :=
  if offense22021On d x == some true then some .first else none

/-- **The minimum prison term in years on day `d`.** § 22.021(f) was added 1
September 2007 for victims under 6, and reaches under 10 from 1 September 2025. -/
def minYears22021On (d : Day) (x : Facts) : Option Nat :=
  if offense22021On d x != some true then none
  else if d < date 2007 9 1 then some 5
  else if x.victimAge < (if d < date 2025 9 1 then 6 else 10) then some 25
  else if x.victimAge < 14 then
    match aggravatingMannerOn d x with
    | some true => some 25
    | some false => some 5
    | none => none
  else some 5

/-- "Sexual contact" on day `d`.

From 1 September 2001, § 21.11(c). Before, § 21.01(2): "any touching of the
anus, breast, or any part of the genitals of another person with intent to
arouse or gratify" (through clothing: `CaseLaw.throughClothingBefore2001`);
before 27 August 1979 a breast counted only if "of a female 10 years or older"
(*Victory*). The amendment effective that day (Acts 1979, ch. 168) made it the
breast "of another person", of any age and either sex (the words as quoted in
*Arroyo v. State*). A child touching the actor with no touching of the child's own
parts is not decided before 2001 (`CaseLaw.childTouchesActorBefore2001`).

A touching the actor caused the child to do is "causes the child to engage in
sexual contact", words § 21.11(a)(1) did not have before 1 September 2001. It
read "engages in sexual contact with the child" alone: so 73R S.B. 1067 sets it
out from 1 September 1994, and so *Deason v. State* (1990) quotes it before then.
**A choice:** Acts 1999, ch. 1415, § 23 also amended § 21.11 and is not held. For
1 September 1999 to 31 August 2001 this rests on *Pizzo*, which quotes those
words as in effect on 21 June 2001 (its concurrence: as the words before the 2001
amendment). The quotation is in the 1994 wording ("he"), so it could be of text
the 1999 act had replaced (`CaseLaw.causedContactText1999`). -/
def sexualContactOn (d : Day) (x : Facts) : Option Bool :=
  if !x.intentToArouse then some false
  else if date 2001 9 1 ≤ d then some (s2111c x)
  else
    anyOf
      [some (x.touchedAnusOrGenitals && !x.touchingByChild),
       if !x.touchedBreast || x.touchingByChild then some false
       else some (decide (date 1979 8 27 ≤ d) || (!x.victimMale && decide (10 ≤ x.victimAge))),
       if x.touchedChildWithIntimatePart then none else some false]

/-- § 21.11(a)(1) on day `d`. -/
def s2111a1On (d : Day) (x : Facts) : Option Bool := allOf [some (isChild x), sexualContactOn d x]

/-- § 21.11(a)(2) on day `d`; causing the child to expose was added by 2001. -/
def s2111a2On (d : Day) (x : Facts) : Option Bool :=
  anyOf
    [some (s2111a2A x), addedBetween (date 1999 9 1) (date 2001 9 1) d (s2111a2B x)]

/-- The defenses to § 21.11 on day `d`: spouse; close in age and opposite sex
(two years before 1 September 1994, three after); before then also promiscuity.
The defenses as worded before 1 September 1987 are not held, so where the facts
would raise one the answer is `none`. -/
def defense2111On (d : Day) (x : Facts) : Option Bool :=
  let close := decide (x.monthsActorOlder ≤ if d < date 1994 9 1 then 24 else 36) &&
    !x.sameSex && !x.usedDuressForceOrThreat
  anyOf
    [some x.married,
     if d < date 1987 9 1 then (if close || promiscuityOn d x then none else some false)
     else anyOf [some (promiscuityOn d x), allOf [some close, registrationOn (date 2001 9 1) d x]]]

/-- **Indecency with a child on day `d`**, from 1 January 1974. -/
def offense2111On (d : Day) (x : Facts) : Option Bool :=
  if d < date 1974 1 1 then none else
  allOf [anyOf [s2111a1On d x, s2111a2On d x], (defense2111On d x).map (!·)]

/-- § 21.11(d) on day `d`. Before 1 September 1981 former § 21.11(c): "An
offense under this section is a felony of the third degree" (quoted in *Bowles
v. State*), by contact or exposure (contact: also *Lewis v. State*). From then,
second degree by contact and third by exposure; where the offense is made out by
exposure and whether there was also an offense by contact is unknown, the higher
grade is unknown, so `none`. -/
def grade2111On (d : Day) (x : Facts) : Option Grade :=
  if offense2111On d x != some true then none
  else if d < date 1981 9 1 then some .third
  else match s2111a1On d x with
    | some true => some .second
    | some false => some .third
    | none => none

/-! ### Boundaries -/

/-- A 15-year-old and an actor 30 months older: an offense before 1 September
1994 (two years), a defense from then (three). -/
example :
    let x : Facts := { victimAge := 15, penetratedSexualOrgan := true, monthsActorOlder := 30 }
    offense22011On (date 1994 8 31) x = some true ∧ offense22011On (date 1994 9 1) x = some false := by
  decide
/-- Threatened harm that is not force: from 1 September 2017. -/
example :
    let x : Facts := { penetratedSexualOrgan := true, threatenedHarmToVictim := true,
                       victimBelievedPresentAbility := true }
    offense22011On (date 2017 8 31) x = some false ∧ offense22011On (date 2017 9 1) x = some true := by
  decide
/-- A victim too drunk to consent, who took the drink freely: from 1 September 2025 under (b)(6). -/
example :
    let x : Facts := { penetratedSexualOrgan := true, intoxicatedPastConsenting := true,
                       actorKnewIntoxicated := true }
    offense22011On (date 2025 8 31) x = some false ∧ offense22011On (date 2025 9 1) x = some true := by
  decide
/-- Victim of eight: 5 years' minimum in 2025 until 1 September, then 25. -/
example :
    let x : Facts := { victimAge := 8, penetratedSexualOrgan := true }
    minYears22021On (date 2025 8 31) x = some 5 ∧ minYears22021On (date 2025 9 1) x = some 25 ∧
    minYears22021On (date 2006 1 1) { x with victimAge := 4 } = some 5 ∧
    minYears22021On (date 2007 9 1) { x with victimAge := 4 } = some 25 := by
  decide
/-- A child made to touch herself: indecency only from 1 September 2001. -/
example :
    let x : Facts := { victimAge := 9, intentToArouse := true, touchedAnusOrGenitals := true,
                       touchingByChild := true, monthsActorOlder := 300 }
    offense2111On (date 2001 8 31) x = some false ∧ offense2111On (date 2001 9 1) x = some true := by
  decide
/-- A husband who has sex with his unconscious wife: before 1 September 1994 no
prosecution under § 22.011 without bodily injury or the threat of it. -/
example :
    let x : Facts := { married := true, penetratedSexualOrgan := true,
                       unconsciousOrUnableToResist := true, actorKnewUnableToResist := true }
    offense22011On (date 1994 8 31) x = some false ∧
    offense22011On (date 1994 8 31) { x with bodilyInjuryOrThreat := true } = some true ∧
    offense22011On (date 1994 9 1) x = some true := by
  decide
/-- (b)(12) is "alone" by the list in force that day. In 2020 a secretly drugged
patient was also without consent under the former (b)(6) (second degree), and
intoxication was not yet a circumstance (state jail). -/
example :
    let x : Facts := { penetratedSexualOrgan := true, role := .healthCareProvider,
                       unconsentedDonorMaterial := true, actorKnewDonorUnconsented := true }
    grade22011On (date 2020 1 1) { x with secretlyDruggedByActor := true } = some .second ∧
    grade22011On (date 2020 1 1)
      { x with intoxicatedPastConsenting := true, actorKnewIntoxicated := true } = some .stateJail ∧
    grade22011On (date 2025 9 1)
      { x with intoxicatedPastConsenting := true, actorKnewIntoxicated := true } = some .second := by
  decide
/-- The medical care defense leaves only the (a)(1) offense by (b)(12): state jail. -/
example : grade22011On (date 2025 9 1)
    { victimAge := 16, penetratedSexualOrgan := true, role := .healthCareProvider,
      unconsentedDonorMaterial := true, actorKnewDonorUnconsented := true, medicalCare := true,
      monthsActorOlder := 300 } = some .stateJail := by decide
/-- The breast of a boy: not sexual contact until 27 August 1979; then third
degree, and second from 1 September 1981. -/
example :
    let x : Facts := { victimAge := 12, victimMale := true, intentToArouse := true,
                       touchedBreast := true, monthsActorOlder := 300 }
    offense2111On (date 1979 8 26) x = some false ∧ grade2111On (date 1979 8 27) x = some .third ∧
    grade2111On (date 1981 9 1) x = some .second := by
  decide
/-- *Bowles*: indecency by exposure in December 1974 was a third degree felony. -/
example : grade2111On (date 1974 12 2)
    { victimAge := 10, intentToArouse := true, actorExposed := true, knewChildPresent := true,
      monthsActorOlder := 240 } = some .third := by decide
/-- A 1977 touching of the genitals: third degree then. -/
example : grade2111On (date 1977 8 30)
    { victimAge := 12, intentToArouse := true, touchedAnusOrGenitals := true,
      monthsActorOlder := 300 } = some .third := by decide
/-- *Arteaga*: a daughter, the actor unmarried, in 2011: second degree, since
kinship was not yet in § 22.011(f). Under the current text (f)(1)(B) makes it first. -/
example :
    let x : Facts := { victimAge := 15, penetratedSexualOrgan := true, kin := .ancestorOrDescendant,
                       monthsActorOlder := 300 }
    grade22011On (date 2011 9 25) x = some .second ∧
    grade22011On (date 2011 9 25) { x with actorMarriedToAnother := true } = some .first ∧
    grade22011 x = some .first := by
  decide
/-- Before 1 September 1991 § 22.011 is not read. -/
example : offense22011On (date 1985 2 8) { victimAge := 15, penetratedSexualOrgan := true } = none := by
  decide

/-! ### The dated rules agree with the current text -/

theorem anyOf_some (l : List Bool) : anyOf (l.map some) = some (l.any id) := by
  induction l with
  | nil => rfl
  | cons b t ih => cases b <;> simp_all [anyOf]

theorem allOf_some (l : List Bool) : allOf (l.map some) = some (l.all id) := by
  induction l with
  | nil => rfl
  | cons b t ih => cases b <;> simp_all [allOf]

theorem anyOf2 (a b : Bool) : anyOf [some a, some b] = some (a || b) := by
  cases a <;> cases b <;> rfl

theorem allOf2 (a b : Bool) : allOf [some a, some b] = some (a && b) := by
  cases a <;> cases b <;> rfl

theorem allOf3 (a b c : Bool) : allOf [some a, some b, some c] = some (a && b && c) := by
  cases a <;> cases b <;> cases c <;> rfl

/-- On 1 September 2025, when the last amendment took effect, § 22.011(b) on the
dated reading is `withoutConsent`. -/
theorem withoutConsent_current (x : Facts) :
    withoutConsentOn (date 2025 9 1) x = some (withoutConsent x) := by
  have hb : ¬ date 2025 9 1 < date 1991 9 1 := by decide
  have h25 : date 2025 9 1 ≤ date 2025 9 1 := by decide
  have e : ∀ since met, since ≤ date 2025 9 1 → addedOn since (date 2025 9 1) met = some met := by
    intro since met hs; simp [addedOn, hs]
  have f : ∀ a p met, p ≤ date 2025 9 1 → addedBetween a p (date 2025 9 1) met = some met := by
    intro a p met hp; cases met <;> simp [addedBetween, hp]
  unfold withoutConsentOn
  rw [ite_eq_right hb, ite_eq_left h25, e _ _ (by decide), e _ _ (by decide), e _ _ (by decide),
    e _ _ (by decide), f _ _ _ (by decide), e _ _ (by decide), f _ _ _ (by decide),
    e _ _ (by decide), e _ _ (by decide), e _ _ (by decide)]
  refine (anyOf_some [_, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _]).trans ?_
  congr 1
  rw [Bool.eq_iff_iff]
  simp only [List.any_cons, List.any_nil, id_eq, Bool.or_false, withoutConsent,
    withoutConsentOtherThan12, s22011b1, s22011b2, s22011b8, s22011b9, Bool.or_eq_true,
    Bool.and_eq_true]
  grind

/-- The dated rule for § 22.011 gives the current rule's answer on 1 September 2025. -/
theorem offense22011_current (x : Facts) :
    offense22011On (date 2025 9 1) x = some (sexualAssault x) := by
  have hb : ¬ date 2025 9 1 < date 1991 9 1 := by decide
  have h94 : ¬ date 2025 9 1 < date 1994 9 1 := by decide
  have h97 : ¬ date 2025 9 1 < date 1997 9 1 := by decide
  have h04 : date 2004 2 1 ≤ date 2025 9 1 := by decide
  have h05 : ¬ date 2025 9 1 < date 2005 9 1 := by decide
  have h19 : ¬ date 2025 9 1 < date 2019 9 1 := by decide
  have organ : organPenetrationOn (date 2025 9 1) x = some x.penetratedSexualOrgan := by
    cases hm : x.victimMale <;> cases hp : x.penetratedSexualOrgan <;>
      simp [organPenetrationOn, addedBetween, hm, hp, h04]
  have mouth : addedBetween (date 1997 9 1) (date 2004 2 1) (date 2025 9 1) x.victimMouthContact =
      some x.victimMouthContact := by
    cases hm : x.victimMouthContact <;> simp [addedBetween, h04]
  have a1 : s22011a1On (date 2025 9 1) x = some (s22011a1 x) := by
    unfold s22011a1On actsA1On
    rw [organ, withoutConsent_current]
    refine (congrArg (fun a => allOf [_, a, _])
      (anyOf_some [x.penetratedAnus, x.penetratedSexualOrgan, x.actorOrganPenetratedMouth,
        x.victimOrganContact])).trans ((allOf3 _ _ _).trans (congrArg some ?_))
    rw [Bool.eq_iff_iff]
    simp [s22011a1, s22011a1A, s22011a1B, s22011a1C]
    grind
  have a2 : s22011a2On (date 2025 9 1) x = some (s22011a2 x) := by
    unfold s22011a2On actsA2On
    rw [organ, mouth]
    refine (congrArg (fun a => allOf [_, a])
      (anyOf_some [x.penetratedAnus, x.penetratedSexualOrgan, x.actorOrganPenetratedMouth,
        x.victimOrganContact, x.victimAnusContact, x.victimMouthContact])).trans
      ((allOf2 _ _).trans (congrArg some ?_))
    rw [Bool.eq_iff_iff]
    simp [s22011a2, s22011a2A, s22011a2B, s22011a2C, s22011a2D, s22011a2E]
    grind
  have age : ageDefense22011On (date 2025 9 1) x = some (s22011e2 x) := by
    have reg : registrationOn (date 2004 2 1) (date 2025 9 1) x = some (registrationClear x) := by
      cases hr : registrationClear x <;> simp [registrationOn, hr, h97, h04]
    unfold ageDefense22011On
    rw [reg]
    refine (allOf_some [_, _, _, _, _]).trans (congrArg some ?_)
    simp [s22011e2, h94, h05, h19, Bool.and_assoc, Bool.and_left_comm]
  have med : medicalOn (date 2025 9 1) x = s22011d x := by simp [medicalOn, s22011d, h94]
  have prom : promiscuityOn (date 2025 9 1) x = false := by simp [promiscuityOn, h94]
  have bar : ¬ spouseBarOn (date 2025 9 1) x = true := by simp [spouseBarOn, h94]
  unfold offense22011On s22011a2StandsOn
  rw [ite_eq_right hb, ite_eq_right bar, a1, a2, age, med, prom]
  cases h1 : s22011a1 x <;> cases h2 : s22011a2 x <;> cases hd : s22011d x <;>
    cases hm : x.married <;> cases he : s22011e2 x <;>
    simp [sexualAssault, s22011e1, anyOf, allOf, h1, h2, hd, hm, he]

/-! ## 6. How many offenses: the units of prosecution

What the Court of Criminal Appeals has held for one complainant on one occasion.
The acts listed are the ones charged; whether each happened is for the facts. -/

/-- A body part touched or penetrated, or the thing doing it. -/
inductive Part where
  | sexualOrgan | anus | mouth | breast | hand | object
  deriving DecidableEq, Repr

/-- One act on one occasion. -/
inductive Act where
  /-- Penetration of the complainant's `of` (sexual organ, anus or mouth) by `by_`. -/
  | penetration (of by_ : Part)
  /-- Contact of the complainant's `of` with `by_`; `onWayToPenetration` if it was
  only the means of then penetrating that same part with that same thing. -/
  | contact (of by_ : Part) (onWayToPenetration : Bool)
  /-- The actor's act of exposure. `onWayToPenetration` if it was only a step in
  a penetration charged. -/
  | exposure (onWayToPenetration : Bool)
  deriving DecidableEq, Repr

/-- Are `a` and `b`, both proved on one occasion with one complainant, separate
offenses? `none`: not decided by the holdings recorded here.

`distinctActs` is read only for two penetrations of the same orifice. It is the
finding that they were two acts of penetration, not one act whose means the
proof leaves in doubt. The statute ("causes the penetration of the anus or
sexual organ of another person by any means") does not say which unit counts.

* Penetrations of different orifices are separate (*Gonzales v. State*, 304
  S.W.3d 838 (2010)).
* One orifice, one act, however the proof says it was done: one offense
  (*Jourdan v. State*, 428 S.W.3d 86 (2014): "during the same transaction ...
  regardless of the various manner and means").
* One orifice, "separate acts of penetration with different instruments": two
  (*Aekins v. State*, 447 S.W.3d 270 (2014), which reads *Jourdan* as the case
  of one distinct act). The two penetration counts were not contested in
  *Aekins*, so this carries less weight than its holding on contact. Separate
  acts with the same instrument: `none`.
* Contact with a different part, or with the same part by a different thing, is
  separate from a penetration (*Vick v. State*, 991 S.W.2d 830 (1999)); contact
  merely on the way to it is not (*Aekins*).
* Touching the breast, the genitals and the anus are separate (*Pizzo v. State*,
  235 S.W.3d 711 (2007)).
* Exposure and contact are separate (*Loving v. State*, 401 S.W.3d 642 (2013);
  *Speights v. State*, No. PD-0543-14 (2015)); exposure may be subsumed in a
  penetration it was part of (*Patterson v. State*, 152 S.W.3d 88 (2004)). -/
def separateOffenses (a b : Act) (distinctActs : Bool := false) : Option Bool :=
  match a, b with
  | .penetration p i, .penetration q j =>
    if p != q then some true
    else if !distinctActs then some false
    else if i != j then some true
    else none
  | .penetration p i, .contact q c w => some (!(w && p == q && i == c))
  | .contact q c w, .penetration p i => some (!(w && p == q && i == c))
  | .contact p _ _, .contact q _ _ => if p != q then some true else none
  | .exposure _, .contact _ _ _ => some true
  | .contact _ _ _, .exposure _ => some true
  | .exposure w, .penetration _ _ => some (!w)
  | .penetration _ _, .exposure w => some (!w)
  | .exposure _, .exposure _ => none

/-- *Harris v. State*, 359 S.W.3d 625 (2011): under § 21.11(a)(2)(A) the unit is
the act of exposure, not the number of children present. -/
def exposureOffenses (actsOfExposure childrenPresent : Nat) : Nat :=
  if childrenPresent = 0 then 0 else actsOfExposure

theorem separateOffenses_symm (a b : Act) (d : Bool) :
    separateOffenses a b d = separateOffenses b a d := by
  cases a <;> cases b <;> simp [separateOffenses, bne_comm]

-- Anal and vaginal intercourse in one incident: two. One penetration of one orifice, by finger
-- or penis: one. Two separate penetrations of it with those two: two.
example : separateOffenses (.penetration .anus .sexualOrgan)
      (.penetration .sexualOrgan .sexualOrgan) = some true ∧
    separateOffenses (.penetration .sexualOrgan .hand)
      (.penetration .sexualOrgan .sexualOrgan) = some false ∧
    separateOffenses (.penetration .sexualOrgan .hand)
      (.penetration .sexualOrgan .sexualOrgan) (distinctActs := true) = some true := by decide
-- One exposure before three children: one offense.
example : exposureOffenses 1 3 = 1 := by decide

/-! ## Questions the words leave open -/

namespace CaseLaw

def registrationClauses : OpenQuestion where
  sections := [(.PE, "22.011"), (.PE, "21.11")]
  question := "§ 22.011(e)(2)(A) and § 21.11(b)(3) join \"was not required ... to register for life\" and \"was not a person who ... had a reportable conviction\" with \"or\". Must the actor satisfy only one?"
  assumed := "Yes, as written: the defense is lost only by an actor who is both."

theorem registrationClauses_settled : Settled registrationClauses := sorry

def consentListExclusive : OpenQuestion where
  sections := [(.PE, "22.011"), (.PE, "22.021"), (.PE, "1.07")]
  question := "Is a sexual assault of an adult \"without consent\" only under a circumstance listed in § 22.011(b), or also whenever there was no assent in fact (§§ 22.011(c)(1-a), 1.07)?"
  assumed := "Only under a circumstance of § 22.011(b)."

theorem consentListExclusive_settled : Settled consentListExclusive := sorry

def stateJailReach : OpenQuestion where
  sections := [(.PE, "22.011")]
  question := "§ 22.011(f)(2) makes an (a)(1) offense a state jail felony if \"the actor has not received express consent as described by Subsection (b)(12)\". Which (a)(1) offenses is that?"
  assumed := "Only one that is without consent by (b)(12) and no other circumstance."

theorem stateJailReach_settled : Settled stateJailReach := sorry

/-- `grade22011` and `grade22011On` depend on this. -/
def stateJailBothSubsections : OpenQuestion where
  sections := [(.PE, "22.011")]
  question := "§ 22.011(f)(2) makes an offense a state jail felony if it \"is committed under Subsection (a)(1)\" and express consent under (b)(12) is missing. Is it still a state jail felony when the same act is also an offense under (a)(2)?"
  assumed := "No: it is a felony of the second degree."

theorem stateJailBothSubsections_settled : Settled stateJailBothSubsections := sorry

/-- `grade22011` and `grade22011On` depend on this. -/
def firstDegreeOrStateJail : OpenQuestion where
  sections := [(.PE, "22.011")]
  question := "§ 22.011(f)(1) makes an offense a first degree felony if the victim was within § 25.01 or § 25.02, and (f)(2) makes it a state jail felony if express consent under (b)(12) is missing. Which governs when both do?"
  assumed := "(f)(1): it is a felony of the first degree."

theorem firstDegreeOrStateJail_settled : Settled firstDegreeOrStateJail := sorry

def throughClothingBefore2001 : OpenQuestion where
  sections := [(.PE, "21.01"), (.PE, "21.11")]
  question := "Did \"any touching\" in former § 21.01(2) include touching through clothing?"
  assumed := "Yes."

def throughClothingBefore2001_ruling : Ruling throughClothingBefore2001 where
  citation := "Resnick v. State, 574 S.W.2d 558, 559-60 (Tex. Crim. App. 1978)"
  opinion := 1569110
  court := .highest
  words := "It is a matter of the commonest knowledge that the interposition of a layer of fabric \
    between a person's hand and an object upon which the hand is placed will not prevent that \
    person from feeling the object thus concealed. ... We hold that the evidence is sufficient \
    to show an act of sexual contact and therefore is sufficient to sustain the conviction."
  holding := "Yes. A touching through clothing is a touching under § 21.01(2)."
  changed := false
  currency := "Resnick construed the words \"any touching\" of § 21.01(2), which the definition kept until \
    2001; the 1979 amendment changed whose breast it reached, not those words. The question \
    concerns only the law before September 1, 2001."

def childTouchesActorBefore2001 : OpenQuestion where
  sections := [(.PE, "21.01"), (.PE, "21.11")]
  question := "Before 1 September 2001, did an actor \"engage in sexual contact with the child\" when the child's body touched the actor's genitals and the child's own anus, breast or genitals were not touched?"
  assumed := "The dated rules do not decide it (`none`)."

theorem childTouchesActorBefore2001_settled : Settled childTouchesActorBefore2001 := sorry

/-- `sexualContactOn`, and so `offense2111On` and `grade2111On`, depend on this. -/
def causedContactText1999 : OpenQuestion where
  sections := [(.PE, "21.11")]
  question := "Acts 1999, 76th Leg., ch. 1415, § 23 amended § 21.11. From 1 September 1999 to 31 August 2001, did Subsection (a)(1) still read \"engages in sexual contact with the child\", with no words reaching an actor who caused a child to touch the child's own body?"
  assumed := "Yes, as Pizzo v. State quotes it: there is no offense by contact."

theorem causedContactText1999_settled : Settled causedContactText1999 := sorry

end CaseLaw

end TxLaw.Rules.PE.SexualOffenses
