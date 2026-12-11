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

end TxLaw.Rules.HS.ControlledSubstanceDelivery
