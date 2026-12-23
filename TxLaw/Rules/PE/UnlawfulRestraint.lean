import TxLaw.Rules.Core

/-!
# Penal Code § 20.02: unlawful restraint

From the official text, current through 2025 (last amended by Acts 2023, 88th
Leg., R.S., ch. 351), with "restrain" and "without consent" from § 20.01(1).

**What turns on the words.** (e) is a defense for a child of 14 to 16 restrained
without force, intimidation or deception. But without those means § 20.01(1)(B)
makes such a restraint "without consent" only when the child is taken out of
state and more than 120 miles from home. So, if those are the only ways to lack
consent (`CaseLaw.otherNonconsent`), (e) can matter only there
(`e_matters_only_far_away`), unless the child is also incompetent.

**Modelled.** § 20.01(1)(A)–(B); § 20.02(a)–(e). Ages are computed from birth
days on the day of the restraint.

**Not modelled.** Whether a restriction of movement is substantial, or a person
incompetent (findings); § 20.02(a)'s "individual" versus "person" (§ 20.01(4)–(5));
kidnapping (§§ 20.03–20.04); the defenses of chapters 8 and 9. A reading aid, not
legal advice.

**Increases not computed here.** § 12.47 (bias) and § 12.49 (a controlled
substance) can raise these grades. For an offense on or after February 6,
2024, apply `TxLaw.Rules.PE.PunishmentIncreases.punishment` to the grade.
-/

namespace TxLaw.Rules.PE.UnlawfulRestraint

/-- How the restraint was accomplished. § 20.01(1). -/
inductive Means where
  | force | intimidation | deception
  /-- "any means, including acquiescence of the victim". -/
  | other
  deriving DecidableEq, Repr

/-- § 20.01(1)(A): "force, intimidation, or deception". -/
def Means.isForceful : Means → Bool
  | .other => false
  | _ => true

/-- Whom the actor restrains, for (c)(2)(B) and (c)(3). -/
inductive Official where
  | none
  /-- A public servant the actor knows to be one. -/
  | publicServant
  /-- A peace officer or judge the actor knows to be one. -/
  | peaceOfficerOrJudge
  deriving DecidableEq, Repr

structure Facts where
  /-- The day of the restraint. -/
  on : Day
  victimBorn : Day
  actorBorn : Day
  /-- "intentionally or knowingly restrains". (a) -/
  mental : Culpability := .intentional
  /-- Restricts the person's movements "so as to interfere substantially with the
  person's liberty, by moving ... or by confining". § 20.01(1) -/
  restricts : Bool := true
  means : Means
  /-- "an incompetent person". § 20.01(1)(B)(i) -/
  incompetent : Bool := false
  /-- "the parent, guardian, or person or institution acting in loco parentis"
  has acquiesced in the movement or confinement. -/
  parentAcquiesced : Bool := false
  /-- The victim "is taken outside of the state". § 20.01(1)(B)(ii) -/
  takenOutOfState : Bool := false
  /-- Miles from the victim's residence. § 20.01(1)(B)(ii) -/
  milesFromHome : Nat := 0
  /-- "the actor was a relative of the child", § 20.01(3). (b)(2) -/
  actorIsRelative : Bool := false
  /-- "the actor's sole intent was to assume lawful control of the child". (b)(3) -/
  soleIntentLawfulControl : Bool := false
  /-- "recklessly exposes the victim to a substantial risk of serious bodily
  injury". (c)(2)(A) -/
  exposesToSbiRisk : Bool := false
  /-- A known public servant, or peace officer or judge. -/
  official : Official := .none
  /-- The official was "lawfully discharging an official duty", or the restraint
  is in retaliation for or on account of an exercise of official power or
  performance of duty. (c)(2)(B), (c)(3) -/
  officialDutyNexus : Bool := false
  /-- The actor is "in custody or committed to a civil commitment facility". (c)(2)(C) -/
  actorInCustody : Bool := false
  /-- Detaining or moving "for the purpose of effecting a lawful arrest or
  detaining an individual lawfully arrested". (d) -/
  forLawfulArrest : Bool := false
  deriving DecidableEq, Repr

/-- Is someone born on `born` younger than `n` years on day `on`? A 29 February
birthday falls on 28 February in other years (`plusYears`). -/
def youngerThan (born on : Day) (n : Nat) : Bool := decide (on < plusYears born n)

/-- § 20.01(1)(B)(i): a child under 14 or an incompetent person whose parent has
not acquiesced. -/
def bi (f : Facts) : Bool :=
  (youngerThan f.victimBorn f.on 14 || f.incompetent) && !f.parentAcquiesced

/-- § 20.01(1)(B)(ii): a child of 14 to 16 taken outside the state "and outside a
120-mile radius from the victim's residence", without the parent's acquiescence. -/
def bii (f : Facts) : Bool :=
  !youngerThan f.victimBorn f.on 14 && youngerThan f.victimBorn f.on 17 &&
    f.takenOutOfState && decide (120 < f.milesFromHome) && !f.parentAcquiesced

/-- § 20.01(1): "without consent". **A choice:** the two ways listed are the only
ones; see `CaseLaw.otherNonconsent`. -/
def withoutConsent (f : Facts) : Bool := f.means.isForceful || bi f || bii f

/-- (d): "It is no offense". -/
def d (f : Facts) : Bool := f.forLawfulArrest

/-- (a), with (d). -/
def a (f : Facts) : Bool :=
  f.mental.proves .knowing && f.restricts && withoutConsent f && !d f

/-- (b): the affirmative defense for a relative of a child under 14. -/
def defenseB (f : Facts) : Bool :=
  youngerThan f.victimBorn f.on 14 && f.actorIsRelative && f.soleIntentLawfulControl

/-- "the actor is not more than three years older than the child". (e)(3) **A
choice:** measured by birth days, not completed years. -/
def notMoreThanThreeYearsOlder (actorBorn childBorn : Day) : Bool :=
  decide (childBorn ≤ plusYears actorBorn 3)

/-- (e): the affirmative defense for a child of 14 to 16 and an actor close in age. -/
def defenseE (f : Facts) : Bool :=
  !youngerThan f.victimBorn f.on 14 && youngerThan f.victimBorn f.on 17 &&
    !f.means.isForceful && notMoreThanThreeYearsOlder f.actorBorn f.victimBorn

/-- (c)(1)–(3): the grade of the offense, apart from the affirmative defenses.
**A choice:** when more than one is met, the highest governs; only (c)(3) says
so, and only over (c)(2)(B). -/
def gradeOfOffense (f : Facts) : Grade :=
  if f.official == .peaceOfficerOrJudge && f.officialDutyNexus then .second
  else if f.exposesToSbiRisk || (f.official != .none && f.officialDutyNexus) ||
      f.actorInCustody then .third
  else if youngerThan f.victimBorn f.on 17 then .stateJail
  else .classA

inductive Result where
  | noOffense
  /-- The offense is made out, and this affirmative defense is too: the
  defendant must raise and prove it (§ 2.04). -/
  | affirmativeDefense (g : Grade)
  | offense (g : Grade)
  deriving DecidableEq, Repr

/-- § 20.02 on one set of facts. -/
def result (f : Facts) : Result :=
  if a f then
    if defenseB f || defenseE f then .affirmativeDefense (gradeOfOffense f)
    else .offense (gradeOfOffense f)
  else .noOffense

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "20.02"), (.PE, "20.01"), (.PE, "2.04"),
   (.PE, "12.21"), (.PE, "12.33"), (.PE, "12.34"), (.PE, "12.35")]

#guard citesExist cites

/-- **(e) matters only far from home**, for a child who is not incompetent.
When (e) is met and the offense is made out, the child was taken out of state and
more than 120 miles away. -/
theorem e_matters_only_far_away (f : Facts) (hi : f.incompetent = false)
    (ha : a f = true) (he : defenseE f = true) :
    f.takenOutOfState = true ∧ 120 < f.milesFromHome := by
  simp only [defenseE, Bool.and_eq_true, Bool.not_eq_true'] at he
  obtain ⟨⟨⟨h14, _⟩, hm⟩, _⟩ := he
  simp only [a, withoutConsent, bi, bii, hm, h14, hi, Bool.and_eq_true, Bool.false_or,
    Bool.false_and, decide_eq_true_eq] at ha
  obtain ⟨⟨_, ⟨⟨⟨_, ho⟩, hf⟩, _⟩⟩, _⟩ := ha
  exact ⟨ho, hf⟩

/-- An incompetent child of 15 is the exception: restrained by other means
without the parent's acquiescence, at home, (e) is still available. -/
theorem e_for_incompetent_child_at_home :
    result {
      on := date 2025 6 1, victimBorn := date 2010 1 1, actorBorn := date 2008 1 1,
      means := .other, incompetent := true } = .affirmativeDefense .stateJail := by decide

/-- A man of 30 who grabs an adult: Class A. -/
example : result {
    on := date 2025 6 1, victimBorn := date 1990 1 1,
    actorBorn := date 1995 1 1, means := .force } = .offense .classA := by decide
/-- The same against a 12-year-old: state jail felony. -/
example : result {
    on := date 2025 6 1, victimBorn := date 2013 1 1,
    actorBorn := date 1995 1 1, means := .force } = .offense .stateJail := by decide
/-- A relative who takes a 12-year-old only to assume lawful control: (b). -/
example : result {
    on := date 2025 6 1, victimBorn := date 2013 1 1,
    actorBorn := date 1985 1 1, means := .force, actorIsRelative := true,
    soleIntentLawfulControl := true } = .affirmativeDefense .stateJail := by decide
/-- Restraining a known peace officer on duty: second degree. -/
example : result {
    on := date 2025 6 1, victimBorn := date 1990 1 1,
    actorBorn := date 1995 1 1, means := .force, official := .peaceOfficerOrJudge,
    officialDutyNexus := true } = .offense .second := by decide
/-- A 16-year-old taken 200 miles out of state by someone two years older,
without force, without the parent: the offense, with (e) available. -/
example : result {
    on := date 2025 6 1, victimBorn := date 2009 1 1,
    actorBorn := date 2007 3 1, means := .other, takenOutOfState := true,
    milesFromHome := 200 } = .affirmativeDefense .stateJail := by decide
/-- The same, staying in Texas: no restraint "without consent". -/
example : result {
    on := date 2025 6 1, victimBorn := date 2009 1 1,
    actorBorn := date 2007 3 1, means := .other, milesFromHome := 200 } = .noOffense := by
  decide
/-- Holding someone to effect a lawful arrest: (d). -/
example : result {
    on := date 2025 6 1, victimBorn := date 1990 1 1,
    actorBorn := date 1995 1 1, means := .force, forLawfulArrest := true } = .noOffense := by
  decide

namespace CaseLaw

/-- `withoutConsent`. -/
def otherNonconsent : OpenQuestion where
  sections := [(.PE, "20.01")]
  question := "§ 20.01(1) says restraint is 'without consent' if 'it is accomplished by' force, \
    intimidation or deception, or by any means against a young child, an incompetent person or \
    a child taken far out of state. Can a competent adult's restraint be without consent when \
    none of these accomplished it, for example by moving a sleeping or unconscious person?"
  assumed := "No: the listed ways are the only ones (`withoutConsent`)."

theorem otherNonconsent_settled : Settled otherNonconsent := sorry

/-- `notMoreThanThreeYearsOlder`. -/
def threeYearsOlder : OpenQuestion where
  sections := [(.PE, "20.02")]
  question := "§ 20.02(e) asks that the actor be 'not more than three years older than the \
    child'. Is that measured from birth day to birth day, or in completed years of age?"
  assumed := "Birth day to birth day: a day over three years is more (`plusYears`)."

theorem threeYearsOlder_settled : Settled threeYearsOlder := sorry

/-- `gradeOfOffense`. -/
def highestGradeGoverns : OpenQuestion where
  sections := [(.PE, "20.02")]
  question := "When facts meet more than one of § 20.02(c)(1)-(3), which grade is the offense? \
    Only (c)(3) says it applies over another."
  assumed := "The highest one met (`gradeOfOffense`)."

theorem highestGradeGoverns_settled : Settled highestGradeGoverns := sorry

end CaseLaw

end TxLaw.Rules.PE.UnlawfulRestraint
