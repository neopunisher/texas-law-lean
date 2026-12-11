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

The first is answered by the Court of Criminal Appeals (Earls v. State, 1986;
`CaseLaw.whichGradeGoverns_ruling`): the State may charge under any subdivision
the facts meet, and the one charged and proved governs (`gradeAsCharged`).
`grade` is the highest of these, what the State obtains by charging the highest.
The second is still open.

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
  /-- Obtained "by issuing or passing a check or similar sight order in a manner
  described by Section 31.06". Matters only to the text in force before
  1 September 2015 (`Version.v2011`); the current text does not ask. -/
  byCheck : Bool := false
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

/-- The grade under (e) when the State charges grade `charged`: that grade if a
subdivision for it is met, and `none` if not. **Settled by case law**
(`CaseLaw.whichGradeGoverns_ruling`, Earls v. State): when the text gives more
than one grade, the State may charge under any subdivision the facts meet, and
the one charged and proved governs. -/
def gradeAsCharged (f : Facts) (charged : Grade) : Option Grade :=
  if applies f charged then some charged else none

/-- The highest grade the State can charge under (e): what it obtains by
charging the highest subdivision the facts meet (`grade_is_highest`,
`grade_is_chargeable`). The State may charge a lower one instead
(`gradeAsCharged`, `state_may_charge_either`). -/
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
however many of them are shown. **A choice**; see `increases_can_differ`.
This is for the highest grade the State can charge (`grade`); for the grade
actually charged, see `punishedAsCharged`. -/
def punishedAs (f : Facts) (s : Shown) : Grade :=
  let g := grade f
  if (inE1to6 g && fShown s) || (inE4to6 g && (f1Shown f s || f2Shown f s)) then raise g else g

/-- `punishedAs` for the grade the State charges (`gradeAsCharged`): `none` if
the facts meet no subdivision for that grade. -/
def punishedAsCharged (f : Facts) (s : Shown) (charged : Grade) : Option Grade :=
  (gradeAsCharged f charged).map fun g =>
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
jail felony under (e)(4)(C). Nothing in (e) says which governs; the Court of
Criminal Appeals holds the State may charge either (`state_may_charge_either`). -/
theorem e_gives_two_grades :
    ∃ f : Facts, applies f .classC = true ∧ applies f .stateJail = true :=
  ⟨{ value := 50_00, firearm := true }, by decide⟩

/-- `grade` is a grade the State can charge. -/
theorem grade_is_chargeable (f : Facts) : gradeAsCharged f (grade f) = some (grade f) := by
  simp [gradeAsCharged, some_grade_applies]

/-- A grade the State charges is never above `grade`. -/
theorem charged_le_grade (f : Facts) (g h : Grade) (hc : gradeAsCharged f g = some h) :
    h ≤ grade f := by
  unfold gradeAsCharged at hc
  split at hc
  · cases hc
    exact grade_is_highest f g (by assumption)
  · cases hc

/-- `punishedAs` is `punishedAsCharged` when the State charges the highest grade. -/
theorem punishedAs_is_charged_highest (f : Facts) (s : Shown) :
    punishedAsCharged f s (grade f) = some (punishedAs f s) := by
  simp [punishedAsCharged, grade_is_chargeable, punishedAs]

/-- **Earls v. State:** the $50 firearm may be charged by value, as a Class C
misdemeanor under (e)(1), or as a state jail felony under (e)(4)(C); the one
charged governs. It cannot be charged as a Class A misdemeanor. -/
theorem state_may_charge_either :
    gradeAsCharged { value := 50_00, firearm := true } .classC = some .classC ∧
    gradeAsCharged { value := 50_00, firearm := true } .stateJail = some .stateJail ∧
    gradeAsCharged { value := 50_00, firearm := true } .classA = none := by decide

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


/-! ## 4. Earlier texts of (e)–(f-2)

The law changes. Each act that amended § 31.03(e)–(f-2) since 1 September 2011
applies "only to an offense committed on or after" its effective date; an
earlier offense "is governed by the law in effect on the date the offense was
committed", and an offense is committed before that date "if any element of the
offense occurred before" it (HB 1396 (2015) § 30(a); HB 20 (2025, 2nd C.S.)
§ 3.04 in the same words). So a theft is graded under the version in force on
the day of the offense (`versionOn`).

Read from the enrolled bills (`data/raw/session-laws`), which mark each change:

| Version | In force from | Act | What changed in (e)–(f-2) |
|---|---|---|---|
| `v2011`  | 2011-09-01 | 82nd Leg.: SB 887, HB 2482, SB 694 | thresholds $50/$500/$1,500/$20k/$100k/$200k; the check tiers |
| `v2015`  | 2015-09-01 | HB 1396 § 10 | thresholds $100/$750/$2,500/$30k/$150k/$300k; check tiers gone |
| `v2017`  | 2017-09-01 | HB 1178 § 4 | adds (e)(5)(C), controlled substances |
| `v2023`  | 2023-05-29 | SB 224 § 2.02 | adds (e)(4)(G), catalytic converters, and (f-1) |
| `v2025a` | 2025-05-30 | SB 1646 § 1.04 | adds (f-2), copper or brass from critical infrastructure |
| `v2025b` | 2025-12-04 | HB 20 § 3.01 | adds (e)(4)(H), disaster volunteers (and (f-3), not modelled) |

`v2011` is the text HB 1396 struck. Before 1 September 2011 no version is
modelled: `versionOn` gives `none`. The current text is `v2025b`, and
`appliesIn_current` proves it is what §§ 1–3 of this file read.
-/

/-- The versions of § 31.03(e)–(f-2), oldest first. -/
inductive Version where
  | v2011 | v2015 | v2017 | v2023 | v2025a | v2025b
  deriving DecidableEq, Repr

def Version.rank : Version → Nat
  | .v2011 => 0 | .v2015 => 1 | .v2017 => 2 | .v2023 => 3 | .v2025a => 4 | .v2025b => 5

/-- The day each version took effect. -/
def Version.since : Version → Day
  | .v2011 => date 2011 9 1 | .v2015 => date 2015 9 1 | .v2017 => date 2017 9 1
  | .v2023 => date 2023 5 29 | .v2025a => date 2025 5 30 | .v2025b => date 2025 12 4

/-- The version in force on day `d`: the latest that took effect on or before it. -/
def versionOn (d : Day) : Option Version :=
  if Version.v2025b.since ≤ d then some .v2025b
  else if Version.v2025a.since ≤ d then some .v2025a
  else if Version.v2023.since ≤ d then some .v2023
  else if Version.v2017.since ≤ d then some .v2017
  else if Version.v2015.since ≤ d then some .v2015
  else if Version.v2011.since ≤ d then some .v2011
  else none

/-- **Boundaries.** Each version is the one in force on the day it took effect, and
not on the day before; before the first, no version is modelled. Checked against
real cases in `cases/` (each dated case names its version; *Diamond v. State* falls
on 1 September 2011, the day `v2011` took effect). -/
theorem versionOn_boundaries :
    ([.v2011, .v2015, .v2017, .v2023, .v2025a, .v2025b] : List Version).all (fun v =>
        versionOn v.since == some v && versionOn ⟨v.since.n - 1⟩ != some v) = true ∧
      versionOn ⟨Version.v2011.since.n - 1⟩ = none := by
  decide

/-- Is version `v` at least as late as `w`? -/
def Version.atLeast (v w : Version) : Bool := w.rank ≤ v.rank

/-- The upper bounds of the dollar bands of (e)(1)–(6), in cents: the Class C,
Class B, Class A, state jail, third degree and second degree bands end there. -/
structure Bands where
  c : Nat
  b : Nat
  a : Nat
  sj : Nat
  third : Nat
  second : Nat
  deriving DecidableEq, Repr

/-- HB 1396 (2015) changed every band. -/
def Version.bands : Version → Bands
  | .v2011 => ⟨50_00, 500_00, 1_500_00, 20_000_00, 100_000_00, 200_000_00⟩
  | _ => ⟨100_00, 750_00, 2_500_00, 30_000_00, 150_000_00, 300_000_00⟩

/-- § 31.03(e) in version `v`, read literally, as `applies` reads the current text.
In `v2011`, (e)(1)(B) (less than $20, by check) is inside (e)(1)(A) and adds
nothing; (e)(2)(A)(ii) makes $20 to $500 by check Class B, which matters only
from $20 to $50; (e)(2)(B)(ii) is inside (e)(2)(B)(i). -/
def appliesIn (v : Version) (f : Facts) : Grade → Bool
  | .classC => f.value < v.bands.c
  | .classB =>
      (v.bands.c ≤ f.value && f.value < v.bands.b)
        || (f.value < v.bands.c && 1 ≤ f.priorTheftConvictions)
        || f.idDocument
        || (v == .v2011 && f.byCheck && 20_00 ≤ f.value && f.value < 500_00)
  | .classA => v.bands.b ≤ f.value && f.value < v.bands.a
  | .stateJail =>
      (v.bands.a ≤ f.value && f.value < v.bands.sj)
        || (1 ≤ f.sheepSwineGoats && f.sheepSwineGoats < 10 && f.value < v.bands.sj)
        || f.fromPersonCorpseOrGrave || f.firearm
        || (f.value < v.bands.a && 2 ≤ f.priorTheftConvictions)
        || f.ballot
        || (f.value < 20_000_00 && f.metal.isSome)
        || (v.atLeast .v2023 && f.replacementCost < 30_000_00 && f.catalyticConverter)
        || (v.atLeast .v2025b && f.value < 30_000_00 && f.disasterVolunteer)
  | .third =>
      (v.bands.sj ≤ f.value && f.value < v.bands.third)
        || (f.cattleHorsesExotic && f.singleTransaction && f.value < v.bands.third)
        || (10 ≤ f.sheepSwineGoats && f.singleTransaction && f.value < v.bands.third)
        || (v.atLeast .v2017 && f.controlledSubstanceFromStorage && f.value < 150_000_00)
  | .second =>
      (v.bands.third ≤ f.value && f.value < v.bands.second)
        || (f.value < v.bands.second && f.atm)
  | .first => v.bands.second ≤ f.value
  | .capital => false

/-- The grade under (e) in version `v`, taking the highest, as `grade` does. -/
def gradeIn (v : Version) (f : Facts) : Grade :=
  if appliesIn v f .first then .first
  else if appliesIn v f .second then .second
  else if appliesIn v f .third then .third
  else if appliesIn v f .stateJail then .stateJail
  else if appliesIn v f .classA then .classA
  else if appliesIn v f .classB then .classB
  else .classC

/-- (f-1) exists from `v2023`, (f-2) from `v2025a`; (f)(1)–(5) in every version. -/
def punishedAsIn (v : Version) (f : Facts) (s : Shown) : Grade :=
  let g := gradeIn v f
  let f1 := v.atLeast .v2023 && f1Shown f s
  let f2 := v.atLeast .v2025a && f2Shown f s
  if (inE1to6 g && fShown s) || (inE4to6 g && (f1 || f2)) then raise g else g

/-- The stacked reading (`punishedAsStacked`) in version `v`. -/
def punishedAsStackedIn (v : Version) (f : Facts) (s : Shown) : Grade :=
  let g := gradeIn v f
  let g₁ := if inE1to6 g && fShown s then raise g else g
  let g₂ := if inE4to6 g && v.atLeast .v2023 && f1Shown f s then raise g₁ else g₁
  if inE4to6 g && v.atLeast .v2025a && f2Shown f s then raise g₂ else g₂

/-- The version in force on the day of the offense, if one is modelled. -/
def versionOfOffense (committed : Day) : Option Version := versionOn committed

/-- The grade under (e) as the text stood on the day of the offense. `none`
before 1 September 2011, which is not modelled. -/
def gradeOn (committed : Day) (f : Facts) : Option Grade :=
  (versionOn committed).map (gradeIn · f)

/-- The grade for punishment as the text stood on the day of the offense. -/
def punishedAsOn (committed : Day) (f : Facts) (s : Shown) : Option Grade :=
  (versionOn committed).map (punishedAsIn · f s)

/-- The stacked reading, as the text stood on the day of the offense. -/
def punishedAsStackedOn (committed : Day) (f : Facts) (s : Shown) : Option Grade :=
  (versionOn committed).map (punishedAsStackedIn · f s)

/-- The latest version is the text §§ 2–3 read: nothing above changes when the
history is added. -/
theorem appliesIn_current (f : Facts) (g : Grade) : appliesIn .v2025b f g = applies f g := by
  have h : (Version.v2025b == Version.v2011) = false := rfl
  cases g <;> simp [h, appliesIn, applies, Version.bands, Version.atLeast, Version.rank,
    e1, e2A, e2B, e2C, e3, e4A, e4B, e4C, e4D, e4E, e4F, e4G, e4H, e5, e5A, e5B, e5C, e6A, e6B, e7] <;> rfl

theorem gradeIn_current (f : Facts) : gradeIn .v2025b f = grade f := by
  simp [gradeIn, grade, appliesIn_current]

/-- **The same theft, two grades, a day apart.** $600 of property is a Class B
misdemeanor if taken on 1 September 2015 and a Class A misdemeanor if taken
the day before. -/
theorem hb1396_changes_the_grade :
    gradeOn (date 2015 8 31) { value := 600_00 } = some .classA ∧
    gradeOn (date 2015 9 1) { value := 600_00 } = some .classB := by decide

/-- Before (e)(4)(G), a catalytic converter was graded by value like anything
else: $300 of scrap is a Class B misdemeanor on 28 May 2023 and a state jail
felony the next day. -/
theorem sb224_catalytic_converter :
    gradeOn (date 2023 5 28) { value := 300_00, replacementCost := 1_800_00, catalyticConverter := true }
      = some .classB ∧
    gradeOn (date 2023 5 29) { value := 300_00, replacementCost := 1_800_00, catalyticConverter := true }
      = some .stateJail := by decide

/-- The cited sections whose amendments since 1 September 2011 the dated
rules (`gradeOn`, `punishedAsOn`, `punishedAsStackedOn`) account for, so that a
case checked with them is not stale because one of these changed:

* § 31.03: every change to (e)–(f-2) is a `Version`; changes elsewhere in the
  section touch no subsection modelled here.
* § 31.08: HB 1396 (2015) moved the deemed value of (c) with the bands (Class A
  in both texts), and SB 1300 (2025) added (a-1), only for § 31.16. Value is a
  fact a case enters, so neither changes what the dated rules compute.
* § 31.09 and ch. 12: the dated rules give grades, not punishments.

The undated rules (`grade`, `punishedAs`, ...) read only the current text. -/
def versioned : List (Code × String) := cites

/-- Before 1 September 2011 no version is modelled. -/
example : gradeOn (date 2010 6 1) { value := 600_00 } = none := by decide

/-- The check tier of the 2011 text: $30 by check was Class B, $30 otherwise Class C. -/
example : gradeOn (date 2014 1 1) { value := 30_00, byCheck := true } = some .classB ∧
    gradeOn (date 2014 1 1) { value := 30_00 } = some .classC := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- (e) gives two grades for one set of facts (`e_gives_two_grades`). -/
def whichGradeGoverns : OpenQuestion where
  sections := [(.PE, "31.03")]
  question := "When subdivisions of § 31.03(e) give different grades for the same theft \
    (for example (e)(1) by value and (e)(4)(C) because the property is a firearm), which governs?"
  assumed := "The one the State charges and proves: the State may charge under any \
    subdivision the facts meet (`gradeAsCharged`). `grade` is the highest of these, what the \
    State obtains by charging the highest (`grade_is_highest`, `grade_is_chargeable`)."

/-- (f), (f-1) and (f-2) are silent on stacking (`increases_can_differ`). -/
def doIncreasesStack : OpenQuestion where
  sections := [(.PE, "31.03")]
  question := "When more than one of § 31.03(f), (f-1) and (f-2) is shown, is the offense \
    increased once, or once for each?"
  assumed := "Once (`punishedAs`), not once for each (`punishedAsStacked`)."

def whichGradeGoverns_ruling : Ruling whichGradeGoverns where
  citation := "Earls v. State, 707 S.W.2d 82, 86-87 (Tex. Crim. App. 1986)"
  opinion := 2458326
  court := .highest
  words := "Nor does the fact that the jurisdictional element which determines the basis \
    of punishment (subsection d) may be charged under several provisions render the statute \
    arbitrary. The State has limited discretion within the guidelines of the statute to charge \
    an offense under one part of a statute or another or even as to charge one particular \
    offense as opposed to another offense when a person's conduct meets the requirements."
  holding := "When a theft meets more than one grading subdivision (there theft from a person, \
    a felony regardless of value, and the value grades), no subdivision automatically governs: \
    the State may charge under any subdivision the conduct meets, and the grade is the one \
    charged and proved. The highest grade is what the State gets if it charges the highest."
  changed := true
  currency := "Earls read § 31.03(d) as amended through 1983. Since then § 31.03 was amended \
    in 1985, 1987, 1989, 1991, 1993, 1994 (recodification, which moved the grades to (e)), 1995, \
    1997, 2001, 2003, 2007, 2009, 2011, 2015 (HB 1396), 2017 (HB 1178), 2023 (SB 224) and \
    2025 (SB 1646; HB 20). These changed the dollar bands and added property-type \
    subdivisions ((e)(4)(C)-(H), (e)(5)(C), (e)(6)(B)), but (e) is still a list of \
    alternative grading subdivisions under 'an offense under this section is', the \
    from-a-person provision Earls applied survives as (e)(4)(B) 'regardless of value', and \
    no amendment says which subdivision governs or limits the State's choice among them."
theorem doIncreasesStack_settled : Settled doIncreasesStack := sorry

end CaseLaw

end TxLaw.Rules.Theft
