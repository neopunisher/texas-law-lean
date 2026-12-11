import TxLaw.Rules.Core

/-!
# Penal Code § 31.03(e)–(f-2): how theft is graded

A first *rules* block: what one section says, not just that it exists. Written
from the official text as downloaded (current through the 89th Legislature,
2nd Called Session, 2025), in three passes:

1. **Types** – the facts the section asks about. Grades come from `TxLaw.Rules.Core`.
2. **The text, clause by clause** – each subdivision of (e) as its own test,
   named after the subdivision, so it can be read against the statute.
3. **Statements and proofs** – what follows from the text as written.

Money is in cents, so "$100 or more" and "less than $100" meet exactly.

Two things the text leaves open are stated as theorems rather than settled
quietly: the subdivisions of (e) can give two grades for one set of facts
(`e_gives_two_grades`), and (f), (f-1) and (f-2) do not say whether their
increases add up (`increases_can_differ`). Where a choice is needed to compute
an answer, the choice is named in the definition's comment.

Not modelled: whether a theft happened at all (§ 31.03(a)–(d)); § 31.03(f-3)
and § 12.50; § 12.35(c); aggregation under § 31.09 beyond adding the amounts.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.Theft

/-! ## 1. Types -/

/-- "The next higher category of offense", for theft. (f) reaches only
(e)(1)–(6), so nothing is raised past a first degree felony. -/
def raise : Grade → Grade
  | .classC => .classB | .classB => .classA | .classA => .stateJail
  | .stateJail => .third | .third => .second | .second => .first
  | .first => .first | .capital => .capital

/-- The metals named in (e)(4)(F). -/
inductive Metal where
  | aluminum | bronze | copper | brass
  deriving DecidableEq, Repr

/-- What § 31.03(e) asks about the property and the defendant. -/
structure Facts where
  /-- Value of the property stolen, in cents (§ 31.08). -/
  value : Nat
  /-- Cost of replacing the property, in cents. Used only by (e)(4)(G). -/
  replacementCost : Nat := value
  /-- Prior convictions "of any grade of theft". -/
  priorTheftConvictions : Nat := 0
  /-- A driver's license, commercial driver's license, or personal
  identification certificate issued by this state or another state. (e)(2)(C) -/
  idDocument : Bool := false
  /-- Head of sheep, swine or goats stolen; 0 if the property is not such
  livestock. Parts of an animal are counted as the animal. (e)(4)(A), (e)(5)(B) -/
  sheepSwineGoats : Nat := 0
  /-- Cattle, horses, or exotic livestock or exotic fowl. (e)(5)(A) -/
  cattleHorsesExotic : Bool := false
  /-- Stolen "during a single transaction". (e)(5)(A)–(B) -/
  singleTransaction : Bool := false
  /-- Stolen from the person of another or from a human corpse or grave. (e)(4)(B) -/
  fromPersonCorpseOrGrave : Bool := false
  /-- (e)(4)(C) -/
  firearm : Bool := false
  /-- An official ballot or official carrier envelope for an election. (e)(4)(E) -/
  ballot : Bool := false
  /-- (e)(4)(F); copper and brass also matter to (f-2). -/
  metal : Option Metal := none
  /-- (e)(4)(G), (f-1) -/
  catalyticConverter : Bool := false
  /-- Stolen in a disaster area by someone acting as a disaster volunteer. (e)(4)(H) -/
  disasterVolunteer : Bool := false
  /-- A controlled substance stolen from a place listed in (e)(5)(C)(i)–(ii). -/
  controlledSubstanceFromStorage : Bool := false
  /-- An automated teller machine or its contents or components. (e)(6)(B) -/
  atm : Bool := false
  deriving DecidableEq, Repr

/-- What (f), (f-1) and (f-2) ask about, "shown on the trial of the offense". -/
structure Shown where
  /-- (f)(1) -/
  publicServant : Bool := false
  /-- (f)(2) -/
  governmentContractor : Bool := false
  /-- (f)(3)(A) -/
  ownerElderly : Bool := false
  /-- (f)(3)(B) -/
  ownerNonprofit : Bool := false
  /-- (f)(4) -/
  medicareProvider : Bool := false
  /-- (f)(5): set off, silenced or shielded against a fire exit alarm or retail theft detector. -/
  alarmOrDetector : Bool := false
  /-- (f-1)(2): the actor possessed a firearm during the commission of the offense. -/
  possessedFirearm : Bool := false
  /-- (f-2)(2): taken from a critical infrastructure facility or its equipment or wires. -/
  fromCriticalInfrastructure : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

`$100` is `100_00` cents. Each definition is one subdivision of § 31.03(e). -/

/-- (e)(1): "the value of the property stolen is less than $100" -/
def e1 (f : Facts) : Bool := f.value < 100_00

/-- (e)(2)(A): "$100 or more but less than $750" -/
def e2A (f : Facts) : Bool := 100_00 ≤ f.value && f.value < 750_00

/-- (e)(2)(B): "less than $100 and the defendant has previously been convicted
of any grade of theft" -/
def e2B (f : Facts) : Bool := f.value < 100_00 && 1 ≤ f.priorTheftConvictions

/-- (e)(2)(C): a driver's license or identification certificate -/
def e2C (f : Facts) : Bool := f.idDocument

/-- (e)(3): "$750 or more but less than $2,500" -/
def e3 (f : Facts) : Bool := 750_00 ≤ f.value && f.value < 2_500_00

/-- (e)(4)(A): "$2,500 or more but less than $30,000, or the property is less
than 10 head of sheep, swine, or goats or any part thereof under the value of $30,000" -/
def e4A (f : Facts) : Bool :=
  (2_500_00 ≤ f.value && f.value < 30_000_00)
    || (1 ≤ f.sheepSwineGoats && f.sheepSwineGoats < 10 && f.value < 30_000_00)

/-- (e)(4)(B): "regardless of value", from a person, corpse or grave -/
def e4B (f : Facts) : Bool := f.fromPersonCorpseOrGrave

/-- (e)(4)(C): "the property stolen is a firearm" -/
def e4C (f : Facts) : Bool := f.firearm

/-- (e)(4)(D): "less than $2,500 and the defendant has been previously
convicted two or more times of any grade of theft" -/
def e4D (f : Facts) : Bool := f.value < 2_500_00 && 2 ≤ f.priorTheftConvictions

/-- (e)(4)(E): an official ballot or carrier envelope -/
def e4E (f : Facts) : Bool := f.ballot

/-- (e)(4)(F): "less than $20,000 and the property stolen is" aluminum, bronze,
copper or brass -/
def e4F (f : Facts) : Bool := f.value < 20_000_00 && f.metal.isSome

/-- (e)(4)(G): "the cost of replacing the property stolen is less than $30,000
and the property stolen is a catalytic converter" -/
def e4G (f : Facts) : Bool := f.replacementCost < 30_000_00 && f.catalyticConverter

/-- (e)(4)(H): "less than $30,000" and stolen in a disaster area by a disaster volunteer -/
def e4H (f : Facts) : Bool := f.value < 30_000_00 && f.disasterVolunteer

/-- (e)(5), opening words: "$30,000 or more but less than $150,000" -/
def e5 (f : Facts) : Bool := 30_000_00 ≤ f.value && f.value < 150_000_00

/-- (e)(5)(A): cattle, horses or exotic livestock or fowl "stolen during a
single transaction and having an aggregate value of less than $150,000" -/
def e5A (f : Facts) : Bool := f.cattleHorsesExotic && f.singleTransaction && f.value < 150_000_00

/-- (e)(5)(B): "10 or more head of sheep, swine, or goats stolen during a
single transaction and having an aggregate value of less than $150,000" -/
def e5B (f : Facts) : Bool := 10 ≤ f.sheepSwineGoats && f.singleTransaction && f.value < 150_000_00

/-- (e)(5)(C): a controlled substance "having a value of less than $150,000",
stolen from a listed place -/
def e5C (f : Facts) : Bool := f.controlledSubstanceFromStorage && f.value < 150_000_00

/-- (e)(6)(A): "$150,000 or more but less than $300,000" -/
def e6A (f : Facts) : Bool := 150_000_00 ≤ f.value && f.value < 300_000_00

/-- (e)(6)(B): "less than $300,000 and the property stolen is an automated
teller machine or the contents or components" of one -/
def e6B (f : Facts) : Bool := f.value < 300_000_00 && f.atm

/-- (e)(7): "$300,000 or more" -/
def e7 (f : Facts) : Bool := 300_000_00 ≤ f.value

/-- § 31.03(e), read literally: "an offense under this section is" grade `g`
if a subdivision for `g` is met. Nothing here says the grades exclude each other. -/
def applies (f : Facts) : Grade → Bool
  | .classC => e1 f
  | .classB => e2A f || e2B f || e2C f
  | .classA => e3 f
  | .stateJail => e4A f || e4B f || e4C f || e4D f || e4E f || e4F f || e4G f || e4H f
  | .third => e5 f || e5A f || e5B f || e5C f
  | .second => e6A f || e6B f
  | .first => e7 f
  | .capital => false

/-- The grade under (e). **A choice:** when the text gives more than one grade,
this takes the highest. The section does not say so in terms; it is the reading
under which (e)(2)(B), (e)(4)(B)–(H) and the like have any effect. -/
def grade (f : Facts) : Grade :=
  if applies f .first then .first
  else if applies f .second then .second
  else if applies f .third then .third
  else if applies f .stateJail then .stateJail
  else if applies f .classA then .classA
  else if applies f .classB then .classB
  else .classC

/-- The grade from value alone: the seven dollar bands of (e)(1)–(7). -/
def band (cents : Nat) : Grade :=
  if cents < 100_00 then .classC
  else if cents < 750_00 then .classB
  else if cents < 2_500_00 then .classA
  else if cents < 30_000_00 then .stateJail
  else if cents < 150_000_00 then .third
  else if cents < 300_000_00 then .second
  else .first

/-- (f): any one of (f)(1)–(5) is shown. -/
def fShown (s : Shown) : Bool :=
  s.publicServant || s.governmentContractor || s.ownerElderly || s.ownerNonprofit
    || s.medicareProvider || s.alarmOrDetector

/-- (f-1): a catalytic converter, and the actor possessed a firearm. -/
def f1Shown (f : Facts) (s : Shown) : Bool := f.catalyticConverter && s.possessedFirearm

/-- (f-2): copper or brass, taken from a critical infrastructure facility. -/
def f2Shown (f : Facts) (s : Shown) : Bool :=
  (f.metal == some .copper || f.metal == some .brass) && s.fromCriticalInfrastructure

/-- "Subsections (e)(1)-(6)": every grade but first degree. -/
def inE1to6 (g : Grade) : Bool := g.rank < Grade.first.rank

/-- "Subsections (e)(4)-(6)": state jail, third degree, second degree. -/
def inE4to6 (g : Grade) : Bool := g == .stateJail || g == .third || g == .second

/-- Grade for punishment, reading (f), (f-1) and (f-2) as **one** increase
however many of them are shown. **A choice**; see `increases_can_differ`. -/
def punishedAs (f : Facts) (s : Shown) : Grade :=
  let g := grade f
  if (inE1to6 g && fShown s) || (inE4to6 g && (f1Shown f s || f2Shown f s)) then raise g else g

/-- The other reading: each of (f), (f-1), (f-2) that is shown raises the
grade once, each tested against the grade under (e). -/
def punishedAsStacked (f : Facts) (s : Shown) : Grade :=
  let g := grade f
  let g₁ := if inE1to6 g && fShown s then raise g else g
  let g₂ := if inE4to6 g && f1Shown f s then raise g₁ else g₁
  if inE4to6 g && f2Shown f s then raise g₂ else g₂

/-- § 31.08(d): consideration given, or a legal interest proved, comes off the value. -/
def valueAfterDeduction (value proved : Nat) : Nat := value - proved

/-- § 31.09: amounts obtained under one scheme or continuing course of conduct
"may be considered as one offense and the amounts aggregated". -/
def aggregate (amounts : List Nat) : Nat := amounts.foldl (· + ·) 0

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "31.03"), (.PE, "31.08"), (.PE, "31.09"), (.PE, "12.21"), (.PE, "12.22"),
   (.PE, "12.23"), (.PE, "12.32"), (.PE, "12.33"), (.PE, "12.34"), (.PE, "12.35")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- With nothing special about the property or the defendant, exactly one
grade applies, and it is the dollar band. The bands of (e) leave no gap and do
not overlap. -/
theorem value_alone_gives_one_grade (v : Nat) (g : Grade) :
    applies { value := v } g = true ↔ g = band v := by
  cases g <;>
    simp [applies, band, e1, e2A, e2B, e2C, e3, e4A, e4B, e4C, e4D, e4E, e4F, e4G, e4H,
      e5, e5A, e5B, e5C, e6A, e6B, e7] <;>
    (repeat' split) <;> simp_all <;> omega

/-- Some grade always applies: (e) leaves no theft ungraded. -/
theorem some_grade_applies (f : Facts) : applies f (grade f) = true := by
  have hv : e1 f = true ∨ e2A f = true ∨ e3 f = true ∨ e4A f = true ∨ e5 f = true
      ∨ e6A f = true ∨ e7 f = true := by
    simp [e1, e2A, e3, e4A, e5, e6A, e7]
    omega
  unfold grade
  repeat' split
  all_goals simp_all [applies]

/-- `grade` is the highest grade the text gives. -/
theorem grade_is_highest (f : Facts) (g : Grade) (h : applies f g = true) : g ≤ grade f := by
  show g.rank ≤ (grade f).rank
  have hc : g ≠ .capital := by
    intro hg
    subst hg
    simp [applies] at h
  unfold grade
  repeat' split
  all_goals cases g <;> simp_all [Grade.rank]

/-- **The text gives two grades for one set of facts.** A firearm worth $50 is
a Class C misdemeanor under (e)(1), whose only condition is value, and a state
jail felony under (e)(4)(C). Nothing in (e) says which governs. -/
theorem e_gives_two_grades :
    ∃ f : Facts, applies f .classC = true ∧ applies f .stateJail = true :=
  ⟨{ value := 50_00, firearm := true }, by decide⟩

/-- The same from the other side: a $40,000 item taken from a person is a state
jail felony "regardless of value" under (e)(4)(B) and a third degree felony
under (e)(5). -/
theorem regardless_of_value_meets_a_value_band :
    ∃ f : Facts, applies f .stateJail = true ∧ applies f .third = true :=
  ⟨{ value := 40_000_00, fromPersonCorpseOrGrave := true }, by decide⟩

/-- More value never means a lower grade, other facts held fixed, when the
property is none of the special kinds. -/
theorem band_monotone (v w : Nat) (h : v ≤ w) : band v ≤ band w := by
  show (band v).rank ≤ (band w).rank
  unfold band
  repeat' split
  all_goals simp [Grade.rank]
  all_goals omega

/-- What the property is can outweigh what it is worth. Nine stolen goats worth
$1,000 are a state jail felony under (e)(4)(A); $1,000 of unlisted property is
a Class A misdemeanor under (e)(3). -/
theorem nine_goats :
    grade { value := 1_000_00, sheepSwineGoats := 9 } = .stateJail ∧
    grade { value := 1_000_00 } = .classA := by decide

/-- § 31.08(c): property whose value cannot be reasonably ascertained "is
deemed to have a value of $750 or more but less than $2,500", which is a
Class A misdemeanor whatever figure in that range is taken. -/
theorem deemed_value_is_class_A (v : Nat) (h₁ : 750_00 ≤ v) (h₂ : v < 2_500_00) :
    grade { value := v } = .classA := by
  have := (value_alone_gives_one_grade v (grade { value := v })).mp (some_grade_applies _)
  rw [this]
  unfold band
  repeat' split
  all_goals first | rfl | omega

/-- An increase never lowers the grade. -/
theorem increase_never_lowers (f : Facts) (s : Shown) : grade f ≤ punishedAs f s := by
  show (grade f).rank ≤ (punishedAs f s).rank
  simp only [punishedAs]
  generalize grade f = g
  split
  · cases g <;> simp [raise, Grade.rank]
  · exact Nat.le_refl _

/-- A first degree felony is never increased: (f) reaches only (e)(1)–(6). -/
theorem first_degree_is_final (f : Facts) (s : Shown) (h : grade f = .first) :
    punishedAs f s = .first := by
  simp [punishedAs, h, inE1to6, inE4to6, Grade.rank]

/-- **(f) and (f-1) do not say whether their increases add up.** An elderly
owner's catalytic converter, worth $5,000, taken by an actor with a firearm:
one increase makes it a third degree felony, two make it second degree. -/
theorem increases_can_differ :
    ∃ (f : Facts) (s : Shown), punishedAs f s = .third ∧ punishedAsStacked f s = .second :=
  ⟨{ value := 5_000_00, catalyticConverter := true },
   { ownerElderly := true, possessedFirearm := true }, by decide⟩

/-! ### Worked cases -/

-- $99.99 is Class C; one cent more is Class B.
example : grade { value := 99_99 } = .classC := by decide
example : grade { value := 100_00 } = .classB := by decide
-- $80 of merchandise with one prior theft conviction: (e)(2)(B).
example : grade { value := 80_00, priorTheftConvictions := 1 } = .classB := by decide
-- The same with two priors: (e)(4)(D).
example : grade { value := 80_00, priorTheftConvictions := 2 } = .stateJail := by decide
-- $900 of copper wire from a substation: state jail under (e)(4)(F), third degree by (f-2).
example : punishedAs { value := 900_00, metal := some .copper }
    { fromCriticalInfrastructure := true } = .third := by decide
-- $400 from a nonprofit: Class B, raised to Class A by (f)(3)(B).
example : punishedAs { value := 400_00 } { ownerNonprofit := true } = .classA := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- (e) gives two grades for one set of facts (`e_gives_two_grades`). -/
def whichGradeGoverns : OpenQuestion where
  sections := [(.PE, "31.03")]
  question := "When subdivisions of § 31.03(e) give different grades for the same theft \
    (for example (e)(1) by value and (e)(4)(C) because the property is a firearm), which governs?"
  assumed := "The highest grade the text gives (`grade`)."

/-- (f), (f-1) and (f-2) are silent on stacking (`increases_can_differ`). -/
def doIncreasesStack : OpenQuestion where
  sections := [(.PE, "31.03")]
  question := "When more than one of § 31.03(f), (f-1) and (f-2) is shown, is the offense \
    increased once, or once for each?"
  assumed := "Once (`punishedAs`), not once for each (`punishedAsStacked`)."

theorem whichGradeGoverns_settled : Settled whichGradeGoverns := sorry
theorem doIncreasesStack_settled : Settled doIncreasesStack := sorry

end CaseLaw

end TxLaw.Rules.Theft
