import TxLaw.Rules.Core
import TxLaw.Rules.Theft

/-!
# Agriculture Code §§ 134.022–134.023: aquaculture offenses and how they are graded

§ 134.022 protects aquaculture facilities: (a) no fishing on one without the
owner's or operator's consent, and (b) no unlawful appropriation of cultured
species, "unlawfully" taking its meaning from Penal Code § 31.03(b).
§ 134.023 grades every offense under chapter 134: Class C by default (a),
Class B for violating § 134.020 (exotic species) (b), Class A for "taking"
cultured species worth $200 or more but less than $750 (c), and a third degree
felony at $750 or more (d).

Modelled: the grade § 134.023 gives a violation, from which provision was
violated, the value of the cultured species, and whether the violation was a
"taking"; a comparison with the value bands of Penal Code § 31.03(e), reused
from `TxLaw.Rules.Theft`.

Three things the text leaves open are stated, not settled quietly:
* (c) and (d) reach a violation of § 134.022(b) committed "by taking"; § 134.022(b)
  itself also covers acquiring or "otherwise" exercising control
  (`taking_decides_the_grade`).
* (b) names "Section 134.020"; (a) speaks of a "provision of this chapter or rule
  adopted under this chapter". Whether a rule adopted under § 134.020(a) is
  Class B or Class C is not said (`rule_under_134_020_two_readings`).
* The same appropriation is also theft under Penal Code § 31.03, graded
  differently (`ag_and_penal_grades_differ`). Gov't Code § 311.026 (special
  over general) points to § 134.023, subject to its later-enactment proviso.
  That is a choice recorded below, not a defect.

Not modelled: whether an appropriation is unlawful or done with intent to
deprive (Penal Code § 31.03(a)–(b)); how value is measured (§ 134.023 does not
say; Penal Code § 31.08 speaks only of "value under this chapter", i.e. Penal
Code ch. 31); aggregation; what the rules adopted under § 134.005 or § 134.020
require; the definition of "cultured species" in § 134.001(1), taken as given.
One act can violate more than one provision (fishing on a facility without
consent, § 134.022(a), and keeping the cultured fish caught, § 134.022(b));
`Facts` records only one provision, so each violation is graded separately.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.AG.AquacultureTheftGrading

open TxLaw.Rules

/-! ## 1. Types -/

/-- Which requirement of chapter 134 (or a rule under it) was violated. -/
inductive Provision where
  /-- § 134.022(a): fishing on an aquaculture facility without consent. -/
  | fishWithoutConsent
  /-- § 134.022(b): unlawful appropriation of cultured species. -/
  | culturedSpecies
  /-- § 134.020 itself: (b) an aquaculturist importing, possessing or selling a
  listed exotic species "as part of the person's aquaculture activities", or
  (c) an aquaculturist releasing a harmful or potentially harmful exotic species
  in public water (except as provided by Parks and Wildlife Code § 66.007). -/
  | exoticSection
  /-- A rule the Parks and Wildlife Commission adopted under § 134.020(a)
  "regulating the importation, possession, propagation, and sale" of exotic species. -/
  | exoticRule
  /-- Any other provision of chapter 134. § 134.023(a) -/
  | otherProvision
  /-- Any other rule adopted under chapter 134 (§ 134.005). § 134.023(a) -/
  | otherRule
  deriving DecidableEq, Repr

/-- The facts § 134.023 asks about. -/
structure Facts where
  /-- What was violated. § 134.023(a)–(d) -/
  provision : Provision
  /-- Value of the cultured species, in cents. Used only by § 134.023(c)–(d). -/
  value : Nat := 0
  /-- The violation of § 134.022(b) was committed "by taking" the cultured
  species, rather than by otherwise acquiring or exercising control over them
  (for example, receiving them knowing they were stolen, § 31.03(b)(2)).
  § 134.023(c)–(d) -/
  byTaking : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 134.022(b) as a fact pattern: "acquire or otherwise exercise control over
cultured species", unlawfully as defined by Penal Code § 31.03(b). -/
def isCulturedSpeciesViolation (f : Facts) : Bool := f.provision == .culturedSpecies

/-- § 134.023(b): "A person who violates Section 134.020 commits an offense
that is a Class B misdemeanor." Read literally: the section itself, not rules
adopted under it. **A choice:** see `bWithRules` and `CaseLaw.ruleUnder134_020`.
The choice follows (a)'s own split between a "provision of this chapter" and a
"rule adopted under this chapter": (b) names only the section. That split does
not settle the point, so the other reading is kept (`rule_under_134_020_two_readings`). -/
def b (f : Facts) : Bool := f.provision == .exoticSection

/-- The other reading of (b): a violation of a rule adopted under § 134.020(a)
is also a violation "of Section 134.020". -/
def bWithRules (f : Facts) : Bool :=
  f.provision == .exoticSection || f.provision == .exoticRule

/-- § 134.023(c): "violates Section 134.022(b) of this code by taking cultured
species of a value of $200 or more but less than $750". **A choice:** "by
taking" is read literally, as a condition; see `cBroad`. -/
def c (f : Facts) : Bool :=
  isCulturedSpeciesViolation f && f.byTaking && 200_00 ≤ f.value && f.value < 750_00

/-- § 134.023(d): "violates Section 134.022(b) of this code by taking cultured
species of a value of $750 or more". Same literal reading of "by taking" as `c`. -/
def d (f : Facts) : Bool :=
  isCulturedSpeciesViolation f && f.byTaking && 750_00 ≤ f.value

/-- The other reading of (c): "by taking" is shorthand for any violation of § 134.022(b). -/
def cBroad (f : Facts) : Bool :=
  isCulturedSpeciesViolation f && 200_00 ≤ f.value && f.value < 750_00

/-- The other reading of (d). -/
def dBroad (f : Facts) : Bool := isCulturedSpeciesViolation f && 750_00 ≤ f.value

/-- § 134.023 as a whole: "Except as provided by Subsection (b), (c), or (d)",
any violation of the chapter or a rule under it is Class C (a). The order of
the tests does not matter: (b), (c) and (d) never meet (`exceptions_exclusive`). -/
def grade (f : Facts) : Grade :=
  if d f then .third else if c f then .classA else if b f then .classB else .classC

/-- The grade under the broad reading of "by taking" (`cBroad`, `dBroad`). -/
def gradeBroadTaking (f : Facts) : Grade :=
  if dBroad f then .third else if cBroad f then .classA else if b f then .classB else .classC

/-- The grade if rules adopted under § 134.020 count as § 134.020 (`bWithRules`). -/
def gradeWithRules (f : Facts) : Grade :=
  if d f then .third else if c f then .classA else if bWithRules f then .classB else .classC

/-- A taking of cultured species of value `v`: the plain case of § 134.022(b). -/
def taking (v : Nat) : Facts := { provision := .culturedSpecies, value := v }

/-- The grade a prosecution for appropriating cultured species carries.
**A choice:** the conduct is also theft under Penal Code § 31.03(a), whose (e)
grades it differently. This takes § 134.023, the special provision, under Gov't
Code § 311.026(b), which applies to this code by Agriculture Code § 1.002. That
section first asks that both be given effect (a), and lets the general provision
prevail when it "is the later enactment and the manifest intent is that the
general provision prevail" (b); § 31.03 has been amended since § 134.023 was
(2025 against 2021), and nothing in the printed text shows such intent either
way. See `CaseLaw.agOrPenalCode`. -/
def chargedGrade (f : Facts) : Grade := grade f

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.AG, "134.022"), (.AG, "134.023"), (.AG, "134.020"), (.AG, "134.001"),
   (.AG, "134.005"), (.PE, "31.03"), (.PE, "31.01"), (.PE, "31.08"),
   (.PE, "1.03"), (.PE, "12.34"), (.GV, "311.026"), (.GV, "311.025"),
   (.GV, "311.002"), (.AG, "1.002")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- Any violation of § 134.022(b) committed by taking is graded by value alone:
(d) at $750, (c) at $200, otherwise the default of (a). -/
theorem grade_of_taking (f : Facts) (hp : f.provision = .culturedSpecies)
    (ht : f.byTaking = true) : grade f =
      if 750_00 ≤ f.value then .third else if 200_00 ≤ f.value then .classA else .classC := by
  unfold grade
  by_cases h1 : 750_00 ≤ f.value <;> by_cases h2 : 200_00 ≤ f.value <;>
    simp [b, c, d, isCulturedSpeciesViolation, hp, ht, h1, h2] <;> omega

/-- `grade_of_taking` for `taking v`. -/
theorem grade_taking (v : Nat) : grade (taking v) =
    if 750_00 ≤ v then .third else if 200_00 ≤ v then .classA else .classC :=
  grade_of_taking (taking v) rfl rfl

/-- (b), (c) and (d) never apply to the same violation, so the "except as
provided" of (a) never has to choose among them. -/
theorem exceptions_exclusive (f : Facts) :
    ¬ (b f = true ∧ c f = true) ∧ ¬ (b f = true ∧ d f = true) ∧ ¬ (c f = true ∧ d f = true) := by
  rcases f with ⟨p, v, t⟩
  cases p <;> cases t <;> simp [b, c, d, isCulturedSpeciesViolation] <;> omega

/-- The value bands for a taking leave no gap and do not overlap: below $200
the default Class C of (a), $200 up to $750 Class A under (c), $750 and up a
third degree felony under (d). -/
theorem taking_bands (v : Nat) (g : Grade) :
    grade (taking v) = g ↔
      (g = .classC ∧ v < 200_00) ∨ (g = .classA ∧ 200_00 ≤ v ∧ v < 750_00)
        ∨ (g = .third ∧ 750_00 ≤ v) := by
  rw [grade_taking]
  repeat' split
  all_goals cases g <;> simp <;> omega

/-- More valuable cultured species never mean a lower grade. -/
theorem taking_monotone (v w : Nat) (h : v ≤ w) : grade (taking v) ≤ grade (taking w) := by
  show (grade (taking v)).rank ≤ (grade (taking w)).rank
  rw [grade_taking, grade_taking]
  repeat' split
  all_goals simp [Grade.rank]
  all_goals omega

/-- Theft of cultured species is never a Class B misdemeanor or a state jail
felony: the grade jumps from Class C to Class A at $200, and from Class A to
third degree at $750. Only (b), exotic species, is Class B. -/
theorem taking_skips_B_and_state_jail (v : Nat) :
    grade (taking v) ≠ .classB ∧ grade (taking v) ≠ .stateJail := by
  have := (taking_bands v (grade (taking v))).mp rfl
  rcases this with ⟨h, _⟩ | ⟨h, _⟩ | ⟨h, _⟩ <;> rw [h] <;> decide

/-- Under $200, stealing cultured species (Class C under (a)) is graded below
an aquaculturist possessing a listed exotic species as part of aquaculture
activities (Class B under (b)). -/
theorem small_theft_below_exotic :
    grade (taking 199_99) = .classC ∧ grade { provision := .exoticSection } = .classB := by
  decide

/-- **"By taking" decides the grade.** § 134.022(b) is violated by one who
"acquire[s] or otherwise exercise[s] control" over cultured species; (c) and (d)
reach only a violation "by taking". Receiving $5,000 of stolen fish, if that is
not a taking, is Class C under the words of (a); read broadly it is a third
degree felony under (d). -/
theorem taking_decides_the_grade :
    ∃ f : Facts, grade f = .classC ∧ gradeBroadTaking f = .third :=
  ⟨{ provision := .culturedSpecies, value := 5_000_00, byTaking := false },
   by decide⟩

/-- The two readings of "by taking" agree on every actual taking. -/
theorem readings_agree_on_takings (f : Facts) (h : f.byTaking = true) :
    grade f = gradeBroadTaking f := by
  simp [grade, gradeBroadTaking, c, d, cBroad, dBroad, h]

/-- **A rule under § 134.020 gets two grades.** (b) names "Section 134.020";
(a) names "any provision of this chapter or rule adopted under this chapter".
Breaking a commission rule adopted under § 134.020(a) is Class C if (b) means
the section alone, Class B if it includes rules adopted under it. -/
theorem rule_under_134_020_two_readings :
    grade { provision := .exoticRule } = .classC ∧
      gradeWithRules { provision := .exoticRule } = .classB := by
  decide

/-- **Agriculture Code and Penal Code agree only in two bands.** For a taking of
value `v`, § 134.023 and § 31.03(e) by value alone give the same grade exactly
when `v` is under $100 (both Class C) or $30,000 up to $150,000 (both third
degree). Elsewhere one code is harsher: this is why `chargedGrade` is a choice. -/
theorem ag_and_penal_agree_iff (v : Nat) :
    grade (taking v) = Theft.band v ↔ v < 100_00 ∨ (30_000_00 ≤ v ∧ v < 150_000_00) := by
  rw [grade_taking]
  unfold Theft.band
  repeat' split
  all_goals simp
  all_goals omega

/-- Concretely, in each direction: $150 of fish is Class C here and Class B
under § 31.03(e)(2)(A); $1,000 is a third degree felony here and Class A under
§ 31.03(e)(3); $200,000 is third degree here and second degree under § 31.03(e)(6)(A). -/
theorem ag_and_penal_grades_differ :
    (grade (taking 150_00) = .classC ∧ Theft.band 150_00 = .classB) ∧
    (grade (taking 1_000_00) = .third ∧ Theft.band 1_000_00 = .classA) ∧
    (grade (taking 200_000_00) = .third ∧ Theft.band 200_000_00 = .second) := by
  decide

/-- From $750 to just under $30,000 § 134.023 is strictly harsher than § 31.03(e). -/
theorem ag_harsher_mid_range (v : Nat) (h₁ : 750_00 ≤ v) (h₂ : v < 30_000_00) :
    (Theft.band v).rank < (grade (taking v)).rank := by
  rw [grade_taking]
  unfold Theft.band
  repeat' split
  all_goals simp [Grade.rank]
  all_goals omega

/-! ### Worked cases -/

-- $199.99 of catfish taken from a pond: Class C under (a); one cent more is Class A under (c).
example : grade (taking 199_99) = .classC := by decide
example : grade (taking 200_00) = .classA := by decide
-- $750 of shrimp: third degree under (d), up to 10 years (Penal Code § 12.34).
example : grade (taking 750_00) = .third ∧ maxConfinement (grade (taking 750_00)) = .years 10 := by
  decide
-- The § 134.022(a) offense on its own (fishing on a facility without consent) is Class C;
-- the value field plays no part in it.
example : grade { provision := .fishWithoutConsent, value := 10_000_00 } = .classC := by
  decide
-- Keeping $10,000 of cultured fish caught there is a separate § 134.022(b) taking,
-- graded by value: third degree under (d).
example : grade (taking 10_000_00) = .third := by
  simp [grade_taking]
-- An aquaculturist releasing a harmful exotic species into public water, § 134.020(c)
-- (subject to Parks and Wildlife Code § 66.007): Class B under (b).
example : chargedGrade { provision := .exoticSection } = .classB := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `c`, `d`, `grade` and `taking_decides_the_grade` depend on this. -/
def takingVsControl : OpenQuestion where
  sections := [(.AG, "134.023"), (.AG, "134.022")]
  question := "Do § 134.023(c) and (d), which reach a violation of § 134.022(b) committed \
    \"by taking\" cultured species, also reach violations committed by otherwise acquiring \
    or exercising control over them (e.g. receiving them knowing they were stolen)?"
  assumed := "No: \"by taking\" is a condition, so other violations of § 134.022(b) fall to \
    Class C under § 134.023(a) (`c`, `d`, `grade`), not the broad reading (`gradeBroadTaking`)."

/-- `b`, `grade` and `rule_under_134_020_two_readings` depend on this. -/
def ruleUnder134_020 : OpenQuestion where
  sections := [(.AG, "134.023"), (.AG, "134.020")]
  question := "Is violating a rule adopted under § 134.020(a) a violation \"of Section \
    134.020\" made Class B by § 134.023(b), or a rule violation left at Class C by § 134.023(a)?"
  assumed := "Class C: (b) reaches § 134.020 itself only (`b`, `grade`), not rules under it \
    (`bWithRules`, `gradeWithRules`)."

/-- `chargedGrade` and `ag_and_penal_agree_iff` depend on this. -/
def agOrPenalCode : OpenQuestion where
  sections := [(.AG, "134.023"), (.PE, "31.03"), (.GV, "311.026")]
  question := "When an appropriation of cultured species is both a violation of Agriculture \
    Code § 134.022(b) and theft under Penal Code § 31.03(a), must it be graded under \
    § 134.023(c)–(d), or may it be prosecuted and graded under § 31.03(e)?"
  assumed := "Graded under § 134.023, the special provision, per Gov't Code § 311.026(b) \
    (`chargedGrade`)."

theorem takingVsControl_settled : Settled takingVsControl := sorry
theorem ruleUnder134_020_settled : Settled ruleUnder134_020 := sorry
theorem agOrPenalCode_settled : Settled agOrPenalCode := sorry

end CaseLaw

end TxLaw.Rules.AG.AquacultureTheftGrading
