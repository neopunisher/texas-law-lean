import TxLaw.Rules.Core

/-!
# Health and Safety Code §§ 481.112–481.114: manufacture or delivery, weight to grade

Written from the official text as downloaded (current through 2025; all three
sections were last amended in 2023).

**Modelled.** The weight ladders for manufacture, delivery, or possession with
intent to deliver: § 481.112(b)–(f) (Penalty Group 1), § 481.113(b)–(e)
(Penalty Groups 2 and 2-A) and § 481.114(b)–(e) (Penalty Groups 3 and 4), each
keyed to "the amount of the controlled substance to which the offense applies
... by aggregate weight, including adulterants or dilutants". The punishment
each subdivision carries, from Penal Code ch. 12 through `TxLaw.Rules.Core`
except where the subdivision states its own. The increases of § 481.1122 when a
child is present where a Penalty Group 1 substance is manufactured. For
comparison, the possession ladders of §§ 481.115–481.118 and 481.1161, restated
here from their text.

**Shown.** Each ladder is a partition (`S112.exactly_one`, `S113.exactly_one`,
`S114.exactly_one`). More weight never means a lower grade, a lower minimum
term, or a lower fine, with or without § 481.1122 (`monotone`,
`child_monotone`). Delivery is never punished
below possession of the same group at the same weight, in grade, minimum term
or fine (`delivery_never_below_possession`); for Penalty Group 2-A this holds
whatever an ounce weighs and for any pound of at least 200 milligrams, so it
does not depend on how "ounce" and "pound" in § 481.1161 are converted to grams.
Exactly where delivery is graded above possession (`pg1_differs_iff` and the
like). § 481.1122(1) makes manufacture of 1 to 4 grams in the presence of a
child punishable exactly as 4 to 200 grams (`child_merges_c_and_d`).

**Choices, named where made.** What "increased by one degree" does to a state
jail felony (§ 481.1122(1)), read as the same chapter reads it in
§§ 481.134(b), 481.140 and 481.141; how terms in days and years are compared.

**Weights.** In milligrams. Every threshold in §§ 481.112–481.114 is a whole
number of grams and every test is "less than" or "or more", so only whole
grams matter (`only_whole_grams_matter`).

**Not modelled.** Subsection (a) of each section, that is, whether an offense
was committed ("knowingly", "Except as authorized by this chapter", what
"deliver" and "manufacture" mean under § 481.002(8), (25)); which substances are
in which group (§§ 481.102–481.105); Penalty Groups 1-A and 1-B, which have
their own delivery sections (§§ 481.1121, 481.1123); the emergency-assistance
defenses of the possession sections; drug-free zones (§ 481.134); delivery to a
child (§ 481.122); use of a child to commit the offense (§ 481.140); death or
serious bodily injury (§ 481.141); preparatory offenses (§ 481.108); Penal Code §§ 12.35(c),
12.42 and 12.44. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.ControlledSubstanceDelivery

/-! ## 1. Types -/

/-- The penalty groups these sections reach. § 481.112(a): "Penalty Group 1";
§ 481.113(a): "Penalty Group 2 or 2-A"; § 481.114(a): "Penalty Group 3 or 4". -/
inductive Group where
  | pg1 | pg2 | pg2A | pg3 | pg4
  deriving DecidableEq, Repr

/-- The three ways (a) of each section is committed: the person "knowingly
manufactures, delivers, or possesses with intent to deliver". Only § 481.1122
tells them apart. -/
inductive Conduct where
  | manufacture | deliver | possessWithIntent
  deriving DecidableEq, Repr

/-- `n` grams, in milligrams. Weights are "by aggregate weight, including
adulterants or dilutants" (each (b)–(f)); see § 481.002(5), (49). -/
abbrev grams (n : Nat) : Nat := n * 1000

/-- A subsection of a ladder. § 481.112 uses (b)–(f); §§ 481.113 and 481.114
use (b)–(e). -/
inductive Sub where
  | b | c | d | e | f
  deriving DecidableEq, Repr

/-- A punishment: confinement from `min` to `max` and a fine up to `fine`
dollars (dollars, as `maxFine` in Core). "Life or for a term of not more than
99 years" is `Term.life`, as Core records Penal Code § 12.32(a). -/
structure Range where
  /-- Shortest confinement. -/
  min : Term
  /-- Longest confinement. -/
  max : Term
  /-- Highest fine, in dollars. -/
  fine : Nat
  deriving DecidableEq, Repr

/-- The punishment Penal Code ch. 12 attaches to a grade. §§ 12.21, 12.22, 12.32–12.35. -/
def ordinary (g : Grade) : Range := ⟨minConfinement g, maxConfinement g, maxFine g⟩

/-- What the sections ask about one offense. -/
structure Facts where
  /-- The penalty group of the substance. (a) of each section. -/
  group : Group := .pg1
  /-- Manufacture, delivery, or possession with intent to deliver. (a); § 481.1122. -/
  conduct : Conduct := .deliver
  /-- "the amount of the controlled substance to which the offense applies",
  by aggregate weight, in milligrams. (b)–(f) of each section. -/
  weight : Nat := 0
  /-- "a child younger than 18 years of age was present on the premises where
  the offense was committed", shown at the punishment phase. § 481.1122. -/
  childPresent : Bool := false
  deriving DecidableEq, Repr

/-- `x` is surely no longer than `y`. **A choice:** a year is at least 365 and
at most 366 days, so days and years are compared only where that settles it.
Every comparison made is `.none` against anything, days against days, 180 days
against 2 or more years, or years against years, and each of those is exact. -/
def termAtMost : Term → Term → Bool
  | .none, _ => true
  | _, .life => true
  | .life, _ => false
  | _, .none => false
  | .days a, .days b => a ≤ b
  | .years a, .years b => a ≤ b
  | .days a, .years b => a ≤ 365 * b
  | .years a, .days b => 366 * a ≤ b

/-- Range `p` is no heavier than `q` in grade-independent terms: minimum term
and maximum fine. -/
def Range.atMost (p q : Range) : Bool := termAtMost p.min q.min && p.fine ≤ q.fine

/-! ## 2. The text, clause by clause -/

/-! ### § 481.112, Penalty Group 1 -/

namespace S112

/-- (b): "less than one gram" — state jail felony. -/
def b (w : Nat) : Bool := w < grams 1
/-- (c): "one gram or more but less than four grams" — second degree. -/
def c (w : Nat) : Bool := grams 1 ≤ w && w < grams 4
/-- (d): "four grams or more but less than 200 grams" — first degree. -/
def d (w : Nat) : Bool := grams 4 ≤ w && w < grams 200
/-- (e): "200 grams or more but less than 400 grams" — first degree, own range. -/
def e (w : Nat) : Bool := grams 200 ≤ w && w < grams 400
/-- (f): "400 grams or more" — first degree, own range. -/
def f (w : Nat) : Bool := grams 400 ≤ w

/-- Which subsections' conditions are met, read literally. -/
def applies (w : Nat) : Sub → Bool
  | .b => b w | .c => c w | .d => d w | .e => e w | .f => f w

/-- The subsection, found by walking up the thresholds. `exactly_one` shows it
is the only one that applies, so nothing is chosen here. -/
def sub (w : Nat) : Sub :=
  if w < grams 1 then .b else if w < grams 4 then .c
  else if w < grams 200 then .d else if w < grams 400 then .e else .f

/-- The grade each subsection names. (d), (e) and (f) all say "a felony of the first degree". -/
def grade : Sub → Grade
  | .b => .stateJail | .c => .second | .d | .e | .f => .first

/-- (e): "life or for a term of not more than 99 years or less than 10 years,
and a fine not to exceed $100,000"; (f): the same with "15 years" and
"$250,000". (b)–(d) state nothing of their own. -/
def punishment : Sub → Range
  | .e => ⟨.years 10, .life, 100_000⟩
  | .f => ⟨.years 15, .life, 250_000⟩
  | s => ordinary (grade s)

end S112

/-! ### § 481.1122, presence of a child (manufacture, Penalty Group 1 only) -/

namespace S1122

/-- Opening words: "shown at the punishment phase of a trial for the
manufacture of a controlled substance listed in Penalty Group 1 that ... a
child younger than 18 years of age was present on the premises". -/
def triggered (x : Facts) : Bool :=
  x.group == .pg1 && x.conduct == .manufacture && x.childPresent

/-- (1): "the punishments specified by Sections 481.112(b) and (c) are
increased by one degree". **A choice:** a state jail felony, which is not a
felony "of the ... degree", is taken one degree higher to a third degree felony,
the next category up in Penal Code § 12.04(a); a second degree felony becomes
first degree with the ordinary range of § 12.32, not one of § 481.112's own.
Supported by the same chapter: §§ 481.140(a) and 481.141(a)-(b) apply "increased
by one degree" to offenses "otherwise punishable as a state jail felony" under
§§ 481.112-481.114, and § 481.134(b) makes state jail to third degree the
one-step increase. Kept marked as a choice only because § 481.1122 does not say
it in its own words. -/
def p1 : Sub → Option Grade
  | .b => some .third
  | .c => some .first
  | _ => none

/-- (2): "the minimum term of imprisonment specified by Section 481.112(e) is
increased to 15 years and the maximum fine ... to $150,000". -/
def p2 : Range := ⟨.years 15, .life, 150_000⟩

/-- (3): "the minimum term of imprisonment specified by Section 481.112(f) is
increased to 20 years and the maximum fine ... to $300,000". -/
def p3 : Range := ⟨.years 20, .life, 300_000⟩

/-- § 481.112's punishment with § 481.1122 applied. (d) is named in none of
(1)–(3) and is left as it is. -/
def punishment (s : Sub) : Range :=
  match s, p1 s with
  | _, some g => ordinary g
  | .e, none => p2
  | .f, none => p3
  | s, none => S112.punishment s

/-- The grade for punishment with § 481.1122(1) applied. -/
def grade (s : Sub) : Grade := (p1 s).getD (S112.grade s)

end S1122

/-! ### § 481.113, Penalty Groups 2 and 2-A -/

namespace S113

/-- (b): "less than one gram" — state jail felony. -/
def b (w : Nat) : Bool := w < grams 1
/-- (c): "one gram or more but less than four grams" — second degree. -/
def c (w : Nat) : Bool := grams 1 ≤ w && w < grams 4
/-- (d): "four grams or more but less than 400 grams" — first degree. -/
def d (w : Nat) : Bool := grams 4 ≤ w && w < grams 400
/-- (e): "400 grams or more" — first degree, own range. -/
def e (w : Nat) : Bool := grams 400 ≤ w

/-- Which subsections' conditions are met. There is no (f). -/
def applies (w : Nat) : Sub → Bool
  | .b => b w | .c => c w | .d => d w | .e => e w | .f => false

/-- The subsection, by walking up the thresholds. -/
def sub (w : Nat) : Sub :=
  if w < grams 1 then .b else if w < grams 4 then .c else if w < grams 400 then .d else .e

/-- The grade each subsection names. The `.f` case is unreachable filler, not
law: `sub` never returns it (`S113.exactly_one` with `s := .f`). -/
def grade : Sub → Grade
  | .b => .stateJail | .c => .second | .d | .e | .f => .first

/-- (e): "life or for a term of not more than 99 years or less than 10 years,
and a fine not to exceed $100,000". -/
def punishment : Sub → Range
  | .e => ⟨.years 10, .life, 100_000⟩
  | s => ordinary (grade s)

end S113

/-! ### § 481.114, Penalty Groups 3 and 4 -/

namespace S114

/-- (b): "less than 28 grams" — state jail felony. -/
def b (w : Nat) : Bool := w < grams 28
/-- (c): "28 grams or more but less than 200 grams" — second degree. -/
def c (w : Nat) : Bool := grams 28 ≤ w && w < grams 200
/-- (d): "200 grams or more but less than 400 grams" — first degree. -/
def d (w : Nat) : Bool := grams 200 ≤ w && w < grams 400
/-- (e): "400 grams or more" — first degree, own range. -/
def e (w : Nat) : Bool := grams 400 ≤ w

/-- Which subsections' conditions are met. There is no (f). -/
def applies (w : Nat) : Sub → Bool
  | .b => b w | .c => c w | .d => d w | .e => e w | .f => false

/-- The subsection, by walking up the thresholds. -/
def sub (w : Nat) : Sub :=
  if w < grams 28 then .b else if w < grams 200 then .c else if w < grams 400 then .d else .e

/-- The grade each subsection names. `.f` is unreachable filler, as in `S113.grade`. -/
def grade : Sub → Grade
  | .b => .stateJail | .c => .second | .d | .e | .f => .first

/-- (e): "life or for a term of not more than 99 years or less than 10 years,
and a fine not to exceed $100,000". -/
def punishment : Sub → Range
  | .e => ⟨.years 10, .life, 100_000⟩
  | s => ordinary (grade s)

end S114

/-! ### By group -/

/-- The grade for a group and a weight in milligrams, without § 481.1122. -/
def grade : Group → Nat → Grade
  | .pg1, w => S112.grade (S112.sub w)
  | .pg2, w | .pg2A, w => S113.grade (S113.sub w)
  | .pg3, w | .pg4, w => S114.grade (S114.sub w)

/-- The punishment, without § 481.1122. -/
def punishment : Group → Nat → Range
  | .pg1, w => S112.punishment (S112.sub w)
  | .pg2, w | .pg2A, w => S113.punishment (S113.sub w)
  | .pg3, w | .pg4, w => S114.punishment (S114.sub w)

/-- The punishment for a set of facts, with § 481.1122 where it applies. -/
def punishedAs (x : Facts) : Range :=
  if S1122.triggered x then S1122.punishment (S112.sub x.weight) else punishment x.group x.weight

/-! ### Possession, for comparison (§§ 481.115–481.118, 481.1161)

Restated from the possession sections' text; only the ladders are needed. -/

/-- Milligrams in an ounce and in a pound. § 481.1161(b) grades by "ounces" and
"pounds", which neither it nor § 481.002 defines; the comparison theorem is
stated for every value with `200 ≤ lb`. -/
structure Units where
  /-- Milligrams per ounce. -/
  oz : Nat
  /-- Milligrams per pound. -/
  lb : Nat
  deriving DecidableEq, Repr

/-- **A choice**, for worked cases only: avoirdupois units rounded to the
nearest milligram (28.349523125 g and 453.59237 g). -/
def avoirdupois : Units := ⟨28_350, 453_592⟩

/-- The possession grade. § 481.115(b)–(f): state jail under 1 g, third to 4 g,
second to 200 g, first above. § 481.116(b)–(e): state jail, third, second to
400 g, first. § 481.117(b)–(e) and § 481.118(b)–(e): Class A (Group 3) or
Class B (Group 4) under 28 g, third to 200 g, second to 400 g, first.
§ 481.1161(b)(1)–(6): Class B at "two ounces or less", Class A at "four ounces
or less", state jail at "five pounds or less", third at "50 pounds or less",
second at "2,000 pounds or less", first above. For Group 2-A the chain is the
text's only when the units are sensible (`4 * oz ≤ 5 * lb`); the comparison
theorem does not need that. -/
def possGrade (u : Units) : Group → Nat → Grade
  | .pg1, w =>
    if w < grams 1 then .stateJail else if w < grams 4 then .third
    else if w < grams 200 then .second else .first
  | .pg2, w =>
    if w < grams 1 then .stateJail else if w < grams 4 then .third
    else if w < grams 400 then .second else .first
  | .pg2A, w =>
    if w ≤ 2 * u.oz then .classB else if w ≤ 4 * u.oz then .classA
    else if w ≤ 5 * u.lb then .stateJail else if w ≤ 50 * u.lb then .third
    else if w ≤ 2000 * u.lb then .second else .first
  | .pg3, w =>
    if w < grams 28 then .classA else if w < grams 200 then .third
    else if w < grams 400 then .second else .first
  | .pg4, w =>
    if w < grams 28 then .classB else if w < grams 200 then .third
    else if w < grams 400 then .second else .first

/-- The possession punishment. Own ranges: § 481.115(f) (400 g or more: 10
years, $100,000); §§ 481.116(e), 481.117(e), 481.118(e) (400 g or more: 5
years, $50,000); § 481.1161(b)(6) (more than 2,000 pounds: 5 years, $50,000).
Otherwise Penal Code ch. 12. -/
def possPunishment (u : Units) : Group → Nat → Range
  | .pg1, w => if grams 400 ≤ w then ⟨.years 10, .life, 100_000⟩ else ordinary (possGrade u .pg1 w)
  | .pg2A, w => if 2000 * u.lb < w then ⟨.years 5, .life, 50_000⟩ else ordinary (possGrade u .pg2A w)
  | g, w => if grams 400 ≤ w then ⟨.years 5, .life, 50_000⟩ else ordinary (possGrade u g w)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.HS, "481.112"), (.HS, "481.113"), (.HS, "481.114"), (.HS, "481.1122"),
   (.HS, "481.115"), (.HS, "481.116"), (.HS, "481.1161"), (.HS, "481.117"), (.HS, "481.118"),
   (.HS, "481.1121"), (.HS, "481.1123"), (.HS, "481.002"), (.HS, "481.101"), (.HS, "481.108"),
   (.HS, "481.134"), (.HS, "481.140"), (.HS, "481.141"),
   (.PE, "12.04"), (.PE, "12.21"), (.PE, "12.22"), (.PE, "12.32"), (.PE, "12.33"), (.PE, "12.34"), (.PE, "12.35")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Each ladder is a partition -/

/-- **§ 481.112(b)–(f) leave no gap and do not overlap.** -/
theorem S112.exactly_one (w : Nat) (s : Sub) : S112.applies w s = true ↔ s = S112.sub w := by
  cases s <;> simp [S112.applies, S112.sub, S112.b, S112.c, S112.d, S112.e, S112.f, grams] <;>
    (repeat' split) <;> simp_all <;> omega

/-- **§ 481.113(b)–(e) leave no gap and do not overlap.** -/
theorem S113.exactly_one (w : Nat) (s : Sub) : S113.applies w s = true ↔ s = S113.sub w := by
  cases s <;> simp [S113.applies, S113.sub, S113.b, S113.c, S113.d, S113.e, grams] <;>
    (repeat' split) <;> simp_all <;> omega

/-- **§ 481.114(b)–(e) leave no gap and do not overlap.** -/
theorem S114.exactly_one (w : Nat) (s : Sub) : S114.applies w s = true ↔ s = S114.sub w := by
  cases s <;> simp [S114.applies, S114.sub, S114.b, S114.c, S114.d, S114.e, grams] <;>
    (repeat' split) <;> simp_all <;> omega

/-- Only whole grams matter: every weight is punished as its whole-gram part. -/
theorem only_whole_grams_matter (grp : Group) (w : Nat) :
    punishment grp w = punishment grp (w / 1000 * 1000) := by
  cases grp <;> simp only [punishment, S112.sub, S113.sub, S114.sub, grams] <;>
    (repeat' split) <;> first | rfl | omega

/-! ### More weight, never less punishment -/

/-- **More weight never means a lower grade, a shorter minimum term, or a lower
maximum fine**, in any group. -/
theorem monotone (grp : Group) {v w : Nat} (h : v ≤ w) :
    grade grp v ≤ grade grp w ∧ (punishment grp v).atMost (punishment grp w) = true := by
  show (grade grp v).rank ≤ (grade grp w).rank ∧ _
  cases grp <;> simp only [grade, punishment, S112.sub, S113.sub, S114.sub, grams] <;>
    (repeat' split) <;>
    simp [S112.grade, S113.grade, S114.grade, S112.punishment, S113.punishment, S114.punishment,
      ordinary, maxFine, minConfinement, Range.atMost, termAtMost, Grade.rank] <;> omega

/-- The same holds for manufacture with a child present: § 481.1122 keeps the
ladder in order, in grade, minimum term and maximum fine. -/
theorem child_monotone {v w : Nat} (h : v ≤ w) :
    S1122.grade (S112.sub v) ≤ S1122.grade (S112.sub w) ∧
    (S1122.punishment (S112.sub v)).atMost (S1122.punishment (S112.sub w)) = true := by
  show (S1122.grade (S112.sub v)).rank ≤ (S1122.grade (S112.sub w)).rank ∧ _
  simp only [S112.sub, grams]
  (repeat' split) <;>
    simp [S1122.grade, S1122.punishment, S1122.p1, S1122.p2, S1122.p3, S112.punishment,
      S112.grade, ordinary, maxFine, minConfinement, Range.atMost, termAtMost, Grade.rank] <;>
    omega

/-- § 481.1122 never lowers a punishment, at any weight. -/
theorem child_never_lowers (w : Nat) :
    (S112.punishment (S112.sub w)).atMost (S1122.punishment (S112.sub w)) = true := by
  simp only [S112.sub]
  (repeat' split) <;> decide

/-! ### Delivery against possession -/

/-- **Delivery is never punished below possession** of the same group at the
same weight: grade, minimum term and maximum fine are each at least as high.
For Penalty Group 2-A this holds for any ounce and any pound of at least 200
milligrams, so it does not turn on how § 481.1161's units are converted. -/
theorem delivery_never_below_possession (u : Units) (hu : 200 ≤ u.lb) (grp : Group) (w : Nat) :
    possGrade u grp w ≤ grade grp w ∧
    (possPunishment u grp w).atMost (punishment grp w) = true := by
  show (possGrade u grp w).rank ≤ (grade grp w).rank ∧ _
  cases grp <;>
    simp only [possPunishment, possGrade, grade, punishment, S112.sub, S113.sub, S114.sub, grams] <;>
    (repeat' split) <;>
    simp [S112.grade, S113.grade, S114.grade, S112.punishment, S113.punishment, S114.punishment,
      ordinary, maxFine, minConfinement, Range.atMost, termAtMost, Grade.rank] <;> omega

/-- **Penalty Group 1: delivery is graded above possession exactly from 1 to
200 grams.** Below 1 gram both are state jail felonies (§§ 481.112(b),
481.115(b)); from 200 grams both are first degree, though the ranges differ. -/
theorem pg1_differs_iff (u : Units) (w : Nat) :
    grade .pg1 w ≠ possGrade u .pg1 w ↔ grams 1 ≤ w ∧ w < grams 200 := by
  simp only [grade, possGrade, S112.sub, grams]
  (repeat' split) <;> simp [S112.grade] <;> omega

/-- **Penalty Group 2: exactly from 1 to 400 grams.** -/
theorem pg2_differs_iff (u : Units) (w : Nat) :
    grade .pg2 w ≠ possGrade u .pg2 w ↔ grams 1 ≤ w ∧ w < grams 400 := by
  simp only [grade, possGrade, S113.sub, grams]
  (repeat' split) <;> simp [S113.grade] <;> omega

/-- **Penalty Groups 3 and 4: at every weight under 400 grams**, and only there.
The bottom band is a state jail felony to deliver but a misdemeanor to possess
(Class A for Group 3, Class B for Group 4). -/
theorem pg3_pg4_differ_iff (u : Units) (w : Nat) :
    (grade .pg3 w ≠ possGrade u .pg3 w ↔ w < grams 400) ∧
    (grade .pg4 w ≠ possGrade u .pg4 w ↔ w < grams 400) := by
  simp only [grade, possGrade, S114.sub, grams]
  constructor <;> (repeat' split) <;> simp [S114.grade] <;> omega

/-- At 400 grams the delivery and possession grades agree (first degree) but the
delivery range is heavier. Group 1: 15 years and $250,000 against 10 years and
$100,000; Group 3: 10 years and $100,000 against 5 years and $50,000. -/
theorem top_band_range_heavier :
    punishment .pg1 (grams 400) = ⟨.years 15, .life, 250_000⟩ ∧
    possPunishment avoirdupois .pg1 (grams 400) = ⟨.years 10, .life, 100_000⟩ ∧
    punishment .pg3 (grams 400) = ⟨.years 10, .life, 100_000⟩ ∧
    possPunishment avoirdupois .pg3 (grams 400) = ⟨.years 5, .life, 50_000⟩ := by
  simp [punishment, possPunishment, S112.sub, S114.sub, S112.punishment, S114.punishment, grams]

/-! ### Three first-degree ranges in one section -/

/-- **§ 481.112 names "a felony of the first degree" with three ranges.**
(d), (e) and (f) give one grade and three punishments: 5, 10 and 15 years'
minimum; $10,000, $100,000 and $250,000 fines. Not a defect: (e) and (f) state
their ranges in terms. But the grade alone does not tell the punishment. -/
theorem s112_first_degree_has_three_ranges :
    S112.grade .d = S112.grade .e ∧ S112.grade .e = S112.grade .f ∧
    S112.punishment .d ≠ S112.punishment .e ∧ S112.punishment .e ≠ S112.punishment .f ∧
    S112.punishment .d ≠ S112.punishment .f := by decide

/-! ### § 481.1122 -/

/-- **With a child present, 1 to 4 grams is punished exactly as 4 to 200
grams.** § 481.1122(1) raises (c) from second to first degree and leaves (d)
alone, so the (c)/(d) line, which separates 2 from 5 years' minimum without a
child, separates nothing with one. -/
theorem child_merges_c_and_d :
    S112.punishment .c ≠ S112.punishment .d ∧
    S1122.punishment .c = S1122.punishment .d := by decide

/-- A lab: 2 grams of a Penalty Group 1 substance being manufactured, a child
present on the premises. -/
def lab : Facts :=
  { group := .pg1, conduct := .manufacture, weight := grams 2, childPresent := true }

/-- A worked case of § 481.1122 reaching only manufacture: possession with
intent to deliver the same 2 grams, with the same child present, stays a second
degree felony, while manufacturing them is punished as first degree. -/
theorem lab_possession_with_intent_not_increased :
    punishedAs lab = ordinary .first ∧
    punishedAs { lab with conduct := .possessWithIntent } = ordinary .second := by
  simp [lab, punishedAs, S1122.triggered, S1122.punishment, S1122.p1, punishment, S112.sub, grams,
    S112.punishment, S112.grade]

/-! ### Worked cases -/

-- 0.999 g of a Group 1 substance is a state jail felony; 1 g is second degree.
example : grade .pg1 999 = .stateJail ∧ grade .pg1 (grams 1) = .second := by decide
-- 250 g: first degree in every group, but not one range: § 481.112(e) has its own.
example : grade .pg1 (grams 250) = .first ∧ grade .pg2A (grams 250) = .first ∧
    grade .pg4 (grams 250) = .first := by decide
example : punishment .pg1 (grams 250) = ⟨.years 10, .life, 100_000⟩ ∧
    punishment .pg2 (grams 250) = ordinary .first := by decide
-- 27 g of a Group 4 substance: state jail felony to deliver, Class B to possess.
example : grade .pg4 (grams 27) = .stateJail ∧ possGrade avoirdupois .pg4 (grams 27) = .classB := by
  decide
-- 3 g of Group 2-A: second degree to deliver, Class B to possess (under two ounces).
example : grade .pg2A (grams 3) = .second ∧ possGrade avoirdupois .pg2A (grams 3) = .classB := by
  decide
-- Manufacturing 450 g of a Group 1 substance with a child present: 20 years to
-- life and up to $300,000 (§ 481.1122(3)).
example : punishedAs { lab with weight := grams 450 } = ⟨.years 20, .life, 300_000⟩ := by
  simp [lab, punishedAs, S1122.triggered, S1122.punishment, S1122.p1, S1122.p3, S112.sub, grams]

/-! ## 4. Earlier texts

Each act that changed what §§ 1–3 model applies "only to an offense committed
on or after the effective date"; "An offense committed before the effective
date of this Act is governed by the law in effect on the date the offense was
committed, and the former law is continued in effect for that purpose", and an
offense is committed before that date "if any element of the offense occurred
before that date" (H.B. 6 (2023) § 23; H.B. 946 (2007) § 3 and H.B. 3351
(2001) § 11 say the same, the last with "is covered by the law in effect when
the offense was committed"). S.B. 331 (2011) has no savings clause; it only
brings a new group within § 481.113. So the version is the one in force on the
day of the offense (`versionOn`).

Read from the enrolled bills in `data/raw/session-laws` (`<u>` added, `<s>`
struck text). The source notes (data/derived/text/HS.jsonl) list every act:

| Version | In force from | Act | What changed in what is modelled |
|---|---|---|---|
| `v1994` | 1994-09-01 | Acts 1993, 73rd Leg., ch. 900, § 2.02 | the ladders of §§ 481.112–481.114 as in §§ 1–3, except that § 481.112(e), (f), § 481.113(e) and § 481.114(e) say only "is punishable by imprisonment in the institutional division of the Texas Department of Criminal Justice for life or ..." and name no degree; § 481.113 reaches "Penalty Group 2" only; no § 481.1122 |
| — | 2001-09-01 | H.B. 3351 (77R, ch. 1188) §§ 2, 4, 5 | (a) of each section only: strikes "or intentionally" and, from "possesses with intent to manufacture or deliver", the words "manufacture or". No change to what is modelled (possession with intent to manufacture, reached until then, is not modelled) |
| `v2007` | 2007-09-01 | H.B. 946 (80R) § 1 | adds § 481.1122 (child present at manufacture) |
| — | 2009-09-01 | S.B. 1969 (81R) §§ 25.095, 25.097, 25.098 | (e), (f): strikes "institutional division of the". No change to what is modelled |
| `v2011` | 2011-09-01 | S.B. 331 (82R) §§ 3, 4 | § 481.113(a) and heading: "Penalty Group 2 or 2-A" |
| — | 2021-09-01 | H.B. 1694, S.B. 768 (87R) | no amendment to §§ 481.112–481.114 or 481.1122. S.B. 768 § 5 adds § 481.1123 (Penalty Group 1-B) and moves fentanyl out of Group 1 (§ 481.102, which group a substance is in is a fact here); H.B. 1694 amends the possession sections, restated in § 2 only for comparison and not dated. No change to what is modelled |
| `v2023` | 2023-09-01 | H.B. 6 (88R) §§ 4, 7, 8 | § 481.112(e), (f), § 481.113(e), § 481.114(e): "is **a felony of the first degree** punishable by ..." (the ranges are unchanged) |

Sources. `v2023` is the current text (`gradeIn_current` and its siblings).
The `v1994` wording of (e) and (f) is the text S.B. 1969 (2009) struck
(local bill `81R/SB01969F.htm`); H.B. 6 (local `88R/HB00006F.htm`) shows the
words it added. § 481.113(a) before 2011 is S.B. 331's struck text (local
`82R/SB00331F.htm`), § 481.1122 is H.B. 946 (local `80R/HB00946F.htm`), and
H.B. 3351 was fetched into `77R/HB03351F.htm` (ch. 1188 is H.B. 3351 per the
Legislative Reference Library). (b)–(d) of each section: no act since the 1993
act amended them (the source notes list only the acts above, and each of those
bills amends only the subsections named), so they read in `v1994` as now. That
is an inference from the record, not a reading of the 1993 session law, which
is not available as text here. Penal Code §§ 12.32(a)–12.35(a): S.B. 1969
§§ 25.146–25.148 only renamed the prison division; the other acts to § 12.35
since 1994 amend (c), which is not modelled.

Before 1 September 1994 no version is modelled (`versionOn` gives `none`).
-/

/-- The versions of §§ 481.112–481.114 and 481.1122, oldest first. -/
inductive Version where
  | v1994 | v2007 | v2011 | v2023
  deriving DecidableEq, Repr

def Version.rank : Version → Nat
  | .v1994 => 0 | .v2007 => 1 | .v2011 => 2 | .v2023 => 3

/-- The day each version took effect. -/
def Version.since : Version → Day
  | .v1994 => date 1994 9 1 | .v2007 => date 2007 9 1
  | .v2011 => date 2011 9 1 | .v2023 => date 2023 9 1

def Version.all : List Version := [.v1994, .v2007, .v2011, .v2023]

/-- The version in force on day `d`: the latest that took effect on or before it. -/
def versionOn (d : Day) : Option Version := inForceOn Version.since Version.all d

/-- **Boundaries.** Each version is the one in force on the day it took effect, and
not on the day before; before the first, no version is modelled. Checked against
real cases in `cases/` (each dated case names its version; *Diamond v. State* falls
on 1 September 2011, the day `v2011` took effect). -/
theorem versionOn_boundaries :
    ([.v1994, .v2007, .v2011, .v2023] : List Version).all (fun v =>
        versionOn v.since == some v && versionOn ⟨v.since.n - 1⟩ != some v) = true ∧
      versionOn ⟨Version.v1994.since.n - 1⟩ = none := by
  decide

/-- Is version `v` at least as late as `w`? -/
def Version.atLeast (v w : Version) : Bool := w.rank ≤ v.rank

/-- Does one of §§ 481.112–481.114 reach the group in version `v`? § 481.113(a)
names "Penalty Group 2" until S.B. 331 (2011) § 4 adds "or 2-A". -/
def Version.reaches (v : Version) : Group → Bool
  | .pg2A => v.atLeast .v2011
  | _ => true

/-- Does the subsection name a degree in version `v`? Before H.B. 6 (2023),
§ 481.112(e) and (f) and §§ 481.113(e) and 481.114(e) said only "is punishable
by imprisonment ... for life or for a term of not more than 99 years or less
than [10 or 15] years"; H.B. 6 §§ 4, 7, 8 add "a felony of the first degree".
Every other subsection names its degree in every version. -/
def Version.namesDegree (v : Version) (grp : Group) (s : Sub) : Bool :=
  v.atLeast .v2023 ||
    match grp, s with
    | .pg1, .e | .pg1, .f => false
    | .pg1, _ => true
    | _, .e => false
    | _, _ => true

/-- The subsection of the group's section, as `grade` and `punishment` find it. -/
def subFor : Group → Nat → Sub
  | .pg1, w => S112.sub w
  | .pg2, w | .pg2A, w => S113.sub w
  | .pg3, w | .pg4, w => S114.sub w

/-- The subsection in version `v`; `none` if no section reaches the group. -/
def subIn (v : Version) (grp : Group) (w : Nat) : Option Sub :=
  if v.reaches grp then some (subFor grp w) else none

/-- The degree in version `v`, without § 481.1122. The outer `none`: no section
reaches the group (Group 2-A before `v2011`). The inner `none`: the subsection
reached names no degree (`Version.namesDegree`). -/
def gradeIn (v : Version) (grp : Group) (w : Nat) : Option (Option Grade) :=
  if v.reaches grp then
    some (if v.namesDegree grp (subFor grp w) then some (grade grp w) else none)
  else none

/-- The punishment in version `v`, without § 481.1122. The ranges of (e) and (f)
are the same words in every version; (b)–(d) take Penal Code ch. 12. -/
def punishmentIn (v : Version) (grp : Group) (w : Nat) : Option Range :=
  if v.reaches grp then some (punishment grp w) else none

/-- The punishment for a set of facts in version `v`: § 481.1122 only from
`v2007`, when H.B. 946 added it. -/
def punishedAsIn (v : Version) (x : Facts) : Option Range :=
  if !v.reaches x.group then none
  else if v.atLeast .v2007 && S1122.triggered x then some (S1122.punishment (S112.sub x.weight))
  else some (punishment x.group x.weight)

/-- The subsection as the text stood on the day of the offense. `none` before
1 September 1994 (not modelled) or if no section then reached the group. -/
def subOn (committed : Day) (grp : Group) (w : Nat) : Option Sub :=
  (versionOn committed).bind (subIn · grp w)

/-- The degree as the text stood on the day of the offense: `some none` when
the subsection then in force named no degree (§ 481.112(e)–(f), §§ 481.113(e),
481.114(e) before 1 September 2023). `none` as for `subOn`. -/
def gradeOn (committed : Day) (grp : Group) (w : Nat) : Option (Option Grade) :=
  (versionOn committed).bind (gradeIn · grp w)

/-- The punishment, without § 481.1122, as the text stood on the day. -/
def punishmentOn (committed : Day) (grp : Group) (w : Nat) : Option Range :=
  (versionOn committed).bind (punishmentIn · grp w)

/-- The punishment for a set of facts, with § 481.1122 where it then applied. -/
def punishedAsOn (committed : Day) (x : Facts) : Option Range :=
  (versionOn committed).bind (punishedAsIn · x)

/-! ### The latest version is the text §§ 2–3 read -/

theorem subIn_current (grp : Group) (w : Nat) : subIn .v2023 grp w = some (subFor grp w) := by
  cases grp <;> rfl

theorem gradeIn_current (grp : Group) (w : Nat) : gradeIn .v2023 grp w = some (some (grade grp w)) := by
  cases grp <;> rfl

theorem punishmentIn_current (grp : Group) (w : Nat) :
    punishmentIn .v2023 grp w = some (punishment grp w) := by
  cases grp <;> rfl

theorem punishedAsIn_current (x : Facts) : punishedAsIn .v2023 x = some (punishedAs x) := by
  have h : Version.reaches .v2023 x.group = true := by cases x.group <;> rfl
  simp only [punishedAsIn, punishedAs, h, Version.atLeast, Version.rank]
  by_cases t : S1122.triggered x <;> simp [t]

/-! ### Each amendment, across its effective date -/

/-- **H.B. 6 (2023) names the degree.** 400 grams of a Penalty Group 1
substance with intent to deliver: on 31 August 2023 § 481.112(f) named no
degree; on 1 September 2023 it is a felony of the first degree. The range, 15
to 99 years or life and $250,000, is the same on both days. -/
theorem hb6_names_the_degree :
    gradeOn (date 2023 8 31) .pg1 (grams 400) = some none ∧
    gradeOn (date 2023 9 1) .pg1 (grams 400) = some (some .first) ∧
    punishmentOn (date 2023 8 31) .pg1 (grams 400) = some ⟨.years 15, .life, 250_000⟩ ∧
    punishmentOn (date 2023 9 1) .pg1 (grams 400) = some ⟨.years 15, .life, 250_000⟩ := by
  decide

/-- The lower bands named their degree before H.B. 6 too: 4 grams of a Group 1
substance was first degree in 1995 and is now. -/
example : gradeOn (date 1995 1 1) .pg1 (grams 4) = some (some .first) ∧
    gradeOn (date 2024 1 1) .pg1 (grams 4) = some (some .first) := by decide

/-- **S.B. 331 (2011) brings Penalty Group 2-A within § 481.113.** 3 grams
with intent to deliver: no section of these reaches it on 31 August 2011; a
second degree felony under § 481.113(c) on 1 September 2011. -/
theorem sb331_reaches_group_2A :
    gradeOn (date 2011 8 31) .pg2A (grams 3) = none ∧
    gradeOn (date 2011 9 1) .pg2A (grams 3) = some (some .second) := by decide

/-- **H.B. 946 (2007) adds § 481.1122.** Manufacturing 2 grams of a Group 1
substance with a child present: second degree range on 31 August 2007, first
degree range on 1 September 2007. -/
theorem hb946_child_present :
    punishedAsOn (date 2007 8 31) lab = some (ordinary .second) ∧
    punishedAsOn (date 2007 9 1) lab = some (ordinary .first) := by decide

/-- Before 1 September 1994 no version is modelled. -/
example : gradeOn (date 1994 8 31) .pg1 (grams 4) = none := by decide

/-- The cited sections whose amendments since 1 September 1994 the dated rules
(`subOn`, `gradeOn`, `punishmentOn`, `punishedAsOn`) account for:

* §§ 481.112, 481.113, 481.114: every amendment is in the table: H.B. 3351
  (2001) and S.B. 1969 (2009) change nothing modelled; S.B. 331 (2011) and
  H.B. 6 (2023) are `Version`s.
* § 481.1122: added by H.B. 946 (2007), never amended; `v2007`.
* §§ 481.1121 and 481.1123 (Penalty Groups 1-A and 1-B): cited only as not
  modelled; their amendments (S.B. 1969, S.B. 768, H.B. 6) change nothing the
  dated rules compute.

Not listed: the possession sections (§§ 481.115–481.118, 481.1161), restated in
§ 2 for comparison and not dated (H.B. 1694 (2021) and H.B. 6 amended them), and
Penal Code ch. 12. The undated rules read only the current text. -/
def versioned : List (Code × String) :=
  [(.HS, "481.112"), (.HS, "481.1121"), (.HS, "481.1122"), (.HS, "481.1123"),
   (.HS, "481.113"), (.HS, "481.114")]

namespace CaseLaw

/-- `S1122.p1`, `S1122.punishment`, `S1122.grade`, `punishedAs` and the theorems on them. -/
def oneDegreeIncrease : OpenQuestion where
  sections := [(.HS, "481.1122"), (.HS, "481.112"), (.PE, "12.04")]
  question := "§ 481.1122(1) says the punishments of § 481.112(b) (a state jail felony) and (c) \
    (a second degree felony) are \"increased by one degree\". What does a state jail felony become, \
    and does an increased (c) take the ordinary first degree range?"
  assumed := "A state jail felony becomes a third degree felony and (c) becomes a first degree \
    felony with the ordinary Penal Code § 12.32 range (`S1122.p1`, `S1122.punishment`)."

/-- `avoirdupois`, used only in the worked cases on `possGrade` for Penalty Group 2-A. -/
def ounceAndPound : OpenQuestion where
  sections := [(.HS, "481.1161")]
  question := "§ 481.1161(b) grades possession by \"ounces\" and \"pounds\", which neither it nor \
    § 481.002 defines. Are these avoirdupois units?"
  assumed := "Avoirdupois: an ounce is 28.349523125 g and a pound 453.59237 g, rounded to the \
    nearest milligram (`avoirdupois`); `delivery_never_below_possession` holds for any ounce and any pound of at least 200 mg."

/-- `Version.namesDegree`, `gradeIn`, `gradeOn`. -/
def degreeBeforeHB6 : OpenQuestion where
  sections := [(.HS, "481.112"), (.HS, "481.113"), (.HS, "481.114"), (.PE, "12.04")]
  question := "Before H.B. 6 (2023), § 481.112(e) and (f), § 481.113(e) and § 481.114(e) said an \
    offense \"is punishable by imprisonment ... for life or for a term of not more than 99 years or \
    less than [10 or 15] years\" and named no degree. Was such an offense a felony of the first \
    degree (as courts often called it), or a felony of no named category with its own range?"
  assumed := "The dated rules read the words: no degree is named (`gradeOn` gives `some none` before \
    1 September 2023); the range is the same in every version (`punishmentOn`)."

theorem degreeBeforeHB6_settled : Settled degreeBeforeHB6 := sorry
theorem oneDegreeIncrease_settled : Settled oneDegreeIncrease := sorry
theorem ounceAndPound_settled : Settled ounceAndPound := sorry

end CaseLaw

end TxLaw.Rules.HS.ControlledSubstanceDelivery
