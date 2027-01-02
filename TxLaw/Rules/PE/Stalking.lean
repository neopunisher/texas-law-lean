import TxLaw.Rules.Core

/-!
# Penal Code § 42.072: stalking

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text clause by clause, what
follows. The text is as amended by Acts 2023, 88th Leg., R.S., ch. 947
(S.B. 1717), effective September 1, 2023; the law for earlier offenses is not
modelled.

A person commits stalking by knowingly engaging, on more than one occasion and
under the same scheme or course of conduct directed at one person, in conduct
that (1) is harassment under § 42.07 or is conduct the actor knows or should
know the other will regard as threatening, (2) in fact causes the victim (or the
victim's family, household or dating partner) fear or one of a list of bad
feelings, and (3) would cause a reasonable person in the victim's position to
fear or to feel one of those things, not necessarily the one the victim did. The offense is a third-degree felony, and a second-degree
felony after a prior stalking conviction here or a substantially similar one
elsewhere.

Modelled: the elements of (a); the grade of (b); that different kinds of conduct
may share one scheme (c) (the `sameScheme` fact is the finding (c) lets the trier
of fact make).

Not modelled: what is an offense under § 42.07 (a `Bool` finding); the Chapter 71
definitions of family, household and dating relationship (d)(1); the definition of
"property" including a pet or assistance animal (d)(2); defenses and the
First Amendment limits on (a)(1)(A); venue or limitations; which prior convictions
are "substantially similar" beyond a `Bool` finding. This is a reading aid, not
legal advice.

**Increases not computed here.** § 12.501 (retaliation against a public servant)
can raise these grades: apply
`TxLaw.Rules.PE.PunishmentIncreases.punishment` to the grade.
-/

namespace TxLaw.Rules.PE.Stalking

open TxLaw.Rules

/-! ## 1. Types -/

/-- What the conduct is, for § 42.072(a)(1). -/
inductive Conduct where
  /-- (a)(1): "constitutes an offense under Section 42.07" -/
  | harassmentOffense
  /-- (a)(1)(A): conduct the actor "knows or reasonably should know the other person
  will regard as threatening ... bodily injury or death for the other person" -/
  | threatensInjuryOrDeath
  /-- (a)(1)(B): conduct regarded as threatening "that an offense will be committed
  against" a family or household member, a dating partner, or the other person's
  property -/
  | threatensOffenseAgainstOthers
  /-- Conduct that is none of these. -/
  | other
  deriving DecidableEq, Repr

/-- How the conduct affected the victim, for (a)(2). -/
inductive Effect where
  /-- (a)(2)(A): "placed in fear of bodily injury or death or in fear that an
  offense will be committed against" the victim, family, household, dating partner
  or property -/
  | fear
  /-- (a)(2)(B): "to feel harassed, terrified, intimidated, annoyed, alarmed,
  abused, tormented, embarrassed, or offended" -/
  | feelings
  /-- Neither. -/
  | none
  deriving DecidableEq, Repr

/-- Where a prior conviction came from, for (b). -/
inductive PriorSource where
  /-- "an offense under this section" -/
  | thisSection
  /-- (b)(1) "the laws of another state" -/
  | otherState
  /-- (b)(2) "the laws of a federally recognized Indian tribe" -/
  | tribe
  /-- (b)(3) "the laws of a territory of the United States" -/
  | territory
  /-- (b)(4) "federal law" -/
  | federal
  deriving DecidableEq, Repr

/-- A prior conviction. -/
structure Prior where
  source : PriorSource
  /-- For the sources of (b)(1)–(4): the offense "contains elements that are
  substantially similar to the elements of an offense under this section". -/
  substantiallySimilar : Bool := false
  deriving DecidableEq, Repr

/-- What § 42.072 asks about a defendant's conduct. -/
structure Facts where
  /-- Occasions of conduct. (a): "on more than one occasion" -/
  occasions : Nat
  /-- "pursuant to the same scheme or course of conduct". (a), (c) -/
  sameScheme : Bool
  /-- "directed at a specific other person". (a) -/
  directedAtSpecificPerson : Bool
  /-- "knowingly engages in conduct". (a) -/
  knowingly : Bool
  /-- The conduct of (a)(1). -/
  conduct : Conduct
  /-- The effect on the victim, (a)(2). -/
  effect : Effect
  /-- (a)(3): the conduct would cause a reasonable person in the victim's
  circumstances to fear one of (A)–(C) or to feel one of (D). -/
  reasonablePersonWould : Bool
  /-- The defendant's prior convictions. (b) -/
  priors : List Prior := []
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (a): "on more than one occasion". -/
def s42072_a_occasions (f : Facts) : Bool := 2 ≤ f.occasions

/-- (a)(1). -/
def s42072_a1 (f : Facts) : Bool := f.conduct != .other

/-- (a)(2): either limb. -/
def s42072_a2 (f : Facts) : Bool := f.effect != .none

/-- (a)(3). -/
def s42072_a3 (f : Facts) : Bool := f.reasonablePersonWould

/-- § 42.072(a): all of the elements. -/
def offense (f : Facts) : Bool :=
  s42072_a_occasions f && f.sameScheme && f.directedAtSpecificPerson && f.knowingly &&
    s42072_a1 f && s42072_a2 f && s42072_a3 f

/-- (b): a prior conviction that raises the grade. **A choice:** the words
"substantially similar" qualify only the offenses of the four listed laws; a prior
conviction "under this section" needs no similarity finding. See
`CaseLaw.similarityOnlyForOtherLaws`. -/
def raises (p : Prior) : Bool :=
  match p.source with
  | .thisSection => true
  | _ => p.substantiallySimilar

/-- (b): "a felony of the third degree, except that the offense is a felony of the
second degree if the actor has previously been convicted" of one that raises. -/
def grade (f : Facts) : Option Grade :=
  if offense f then some (if f.priors.any raises then .second else .third) else none

/-! ## 3. Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) := [(.PE, "42.072"), (.PE, "42.07")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## 4. Statements and proofs -/

/-- Two phone calls a night apart, meant to scare, and which do: stalking. -/
def calls : Facts :=
  { occasions := 2, sameScheme := true, directedAtSpecificPerson := true, knowingly := true,
    conduct := .threatensInjuryOrDeath, effect := .fear, reasonablePersonWould := true }

example : grade calls = some .third := by decide

/-- One occasion is not stalking. -/
example : grade { calls with occasions := 1 } = none := by decide

/-- Unconnected conduct is not stalking: no common scheme. -/
example : grade { calls with sameScheme := false } = none := by decide

/-- (a)(2)(B) alone is enough on the victim's side: annoyance suffices, where
(a)(3) is also met. -/
example : grade { calls with effect := .feelings } = some .third := by decide

/-- The reasonable-person test is a separate element: a victim who is in fact afraid
but whom a reasonable person would not frighten is not stalked. -/
example : grade { calls with reasonablePersonWould := false } = none := by decide

/-- A prior stalking conviction under this section raises the grade. -/
example : grade { calls with priors := [{ source := .thisSection }] } = some .second := by decide

/-- A prior federal conviction raises it only if substantially similar. -/
example : grade { calls with priors := [{ source := .federal }] } = some .third ∧
    grade { calls with priors := [{ source := .federal, substantiallySimilar := true }] }
      = some .second := by decide

/-- Before any increase, stalking is always a felony and never above second degree. -/
theorem grade_is_third_or_second (f : Facts) (g : Grade) (h : grade f = some g) :
    g = .third ∨ g = .second := by
  unfold grade at h
  split at h
  · split at h <;> simp_all
  · simp at h

/-- No offense, no grade. -/
theorem no_offense_no_grade (f : Facts) (h : offense f = false) : grade f = none := by
  simp [grade, h]

/-- One occasion never makes the offense: "more than one". -/
theorem one_occasion_not_stalking (f : Facts) (h : f.occasions ≤ 1) : offense f = false := by
  have : s42072_a_occasions f = false := by
    simp [s42072_a_occasions]; omega
  simp [offense, this]

/-- Priors never lower the grade: adding a prior conviction cannot turn a second-degree
stalking into a third. -/
theorem more_priors_never_lower (f : Facts) (p : Prior) (h : f.priors.any raises = true) :
    ({ f with priors := p :: f.priors }).priors.any raises = true := by
  simp [List.any_cons, h]

/-! ## 5. What the text leaves open -/

namespace CaseLaw

/-- `raises`. -/
def similarityOnlyForOtherLaws : OpenQuestion where
  sections := [(.PE, "42.072")]
  question := "Subsection (b) raises the grade for a prior conviction 'of an offense under \
    this section or of an offense under any of the following laws that contains elements \
    that are substantially similar'. Does 'substantially similar' qualify only the offenses \
    under the listed laws, or the prior stalking conviction as well?"
  assumed := "Only the listed laws: a prior conviction under this section is the same \
    offense and needs no similarity (`raises` is `true` for `.thisSection`)."

def similarityOnlyForOtherLaws_statute : StatuteAnswer similarityOnlyForOtherLaws where
  citation := "Tex. Penal Code § 42.072(b)"
  code := .PE
  sect := "42.072"
  words := "previously been convicted of an offense under this section or of an offense under any of \
    the following laws that contains elements that are substantially similar"
  holding := "The sentence gives two alternatives, each opening with 'of an offense'. The 'that contains \
    ... substantially similar' clause belongs to the second, the offense under the listed \
    outside laws. A prior conviction under this section needs no similarity showing."
  changed := false

/-- `s42072_a1`, `s42072_a2`. -/
def onlyFeelingsSuffice : OpenQuestion where
  sections := [(.PE, "42.072")]
  question := "Subsection (a)(2)(B) makes it enough that the conduct caused the victim to \
    feel 'annoyed' or 'offended', and (a)(3)(D) asks the same of a reasonable person. Does \
    the offense then need conduct that is also threatening or § 42.07 harassment under (a)(1)?"
  assumed := "Yes: (a)(1) is an independent element, so feelings alone without conduct of \
    the (a)(1) kind do not complete the offense (`s42072_a1` and `s42072_a2` are both required)."

def onlyFeelingsSuffice_statute : StatuteAnswer onlyFeelingsSuffice where
  citation := "Tex. Penal Code § 42.072(a)"
  code := .PE
  sect := "42.072"
  words := "knowingly engages in conduct that: (1) constitutes an offense under Section 42.07, or that \
    the actor knows or reasonably should know the other person will regard as threatening ... \
    ; and (3) would cause a reasonable person"
  holding := "The conduct must satisfy (1), (2) and (3), which are joined by 'and'. Feelings under \
    (2)(B) and (3)(D) cannot replace (1), which requires § 42.07 conduct or conduct the actor \
    knows or should know will be regarded as threatening."
  changed := false

end CaseLaw

end TxLaw.Rules.PE.Stalking
