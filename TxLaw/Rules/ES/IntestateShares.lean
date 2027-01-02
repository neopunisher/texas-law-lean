import TxLaw.Rules.Core

/-!
# Estates Code §§ 201.001–201.003 and 201.101: who takes an intestate's estate, and how much

Written from the official text as downloaded (current through 2025).

* § 201.001 – no surviving spouse: descendants; then parents; then siblings;
  then two moieties, one for each grandparental line.
* § 201.002 – a surviving spouse, property other than community property.
* § 201.003 – a surviving spouse, the community estate.
* § 201.101 – how one degree of relatives divides its portion.

**Modelled.** The share of each *class* (the spouse, the descendants, the
father, the siblings and their descendants, ...) as an exact fraction, counted
in twenty-fourths; for land under § 201.002, the kind of interest (fee, life
estate, remainder). Each section gives nothing unless its subsection (a) is
met: §§ 201.002–201.003 need a surviving spouse, § 201.001 needs none.

**Stated as theorems rather than settled quietly.** § 201.001(f)–(h) names no
taker for a moiety when that line has no kindred (`moiety_without_a_taker`).
Points of drafting resolved by an ordinary reading, each marked "**A choice:**"
where it is made: § 201.001(c) as worded reaches a case (d) governs
(`c_as_worded_reaches_a_dead_father`); § 201.001(g)(2) says "the person's
estate" where it must mean the moiety (`g2_estate_taken_literally_overshoots`);
"the remainder" in § 201.002(b)(3) has two readings, and on one of them (b)
disposes of only a third of the land (`b3_readings_differ_only_on_two_thirds`).

**Not modelled.** Who counts as a child, parent or sibling (§§ 201.051–201.062:
adoption, paternity, survival under § 201.056); § 201.057, under which a
collateral relative of the half blood takes half as much as one of the whole
blood when both are present, so the equal portions of § 201.101 here hold only
for descendants, or for collateral kindred all of one blood; representation
beyond one generation; ancestors beyond grandparents (one flag per line); what
is separate and what is community property; debts; homestead and other rights
of a spouse outside these sections; advancements; escheat. This is a reading
aid, not legal advice.
-/

namespace TxLaw.Rules.ES.IntestateShares

/-! ## 1. Types -/

/-- A share, in twenty-fourths of whatever is being divided (the estate, the
personal estate, the land, the deceased spouse's community interest). -/
abbrev Parts := Nat

/-- All of it. -/ abbrev whole : Parts := 24
/-- § 201.002(b)(2) -/ abbrev twoThirds : Parts := 16
/-- A "moiety". §§ 201.001(d)(1), (f); 201.002(c)(2)–(3) -/ abbrev half : Parts := 12
/-- § 201.002(b)(1), (b)(3) -/ abbrev third : Parts := 8
/-- Half of a moiety. § 201.001(g)(1), (g)(2)(A) -/ abbrev quarter : Parts := 6

/-- The two lines of § 201.001(f): "paternal kindred" and "maternal kindred". -/
inductive Line where
  | paternal | maternal
  deriving DecidableEq, Repr

/-- The classes the text gives property to. How a class divides its portion
among its members is § 201.101's business. -/
inductive Taker where
  | spouse
  /-- "the person's children and the children's descendants" -/
  | descendants
  | father
  | mother
  /-- "the person's siblings and the siblings' descendants" -/
  | siblings
  | grandfather (l : Line)
  | grandmother (l : Line)
  /-- "the descendants of the deceased grandparent" in (g)(2)(A)(ii), or "the
  descendants of the person's paternal grandfather and grandmother" in (g)(3). -/
  | grandparentsDescendants (l : Line)
  /-- (g)(3): "the nearest lineal ancestors and their descendants", beyond grandparents. -/
  | remoterKindred (l : Line)
  deriving DecidableEq, Repr

/-- One grandparental line: who on it survives the intestate. § 201.001(g), (h). -/
structure Side where
  /-- The grandfather on this line survives. (g)(1)–(3) -/
  grandfather : Bool := false
  /-- The grandmother on this line survives. (g)(1)–(3) -/
  grandmother : Bool := false
  /-- A descendant of this line's grandfather survives. (g)(2)(A)(ii), (g)(2)(B), (g)(3) -/
  grandfatherDescendants : Bool := false
  /-- A descendant of this line's grandmother survives. (g)(2)(A)(ii), (g)(2)(B), (g)(3) -/
  grandmotherDescendants : Bool := false
  /-- A remoter ancestor on this line survives, or a descendant of one who is
  not a descendant of either grandparent. (g)(3), "and so on without end" -/
  remoter : Bool := false
  deriving DecidableEq, Repr

/-- Someone on this line survives. -/
def Side.hasKindred (s : Side) : Bool :=
  s.grandfather || s.grandmother || s.grandfatherDescendants || s.grandmotherDescendants || s.remoter

/-- Who survives the intestate. -/
structure Kindred where
  /-- "leaves a surviving spouse": §§ 201.001(a), 201.002(a), 201.003(a) -/
  spouse : Bool := false
  /-- A child or other descendant survives who is also a child or descendant of
  the surviving spouse. § 201.003(b)(2) -/
  descendantOfSpouse : Bool := false
  /-- A child or other descendant survives "who is not also a child or other
  descendant of the surviving spouse". § 201.003(c). With no spouse, use either field. -/
  descendantNotOfSpouse : Bool := false
  /-- § 201.001(c)–(e); a "surviving parent" in § 201.002(d) -/
  father : Bool := false
  /-- § 201.001(c)–(e); a "surviving parent" in § 201.002(d) -/
  mother : Bool := false
  /-- A sibling, or a descendant of a sibling, survives. §§ 201.001(d)–(e), 201.002(d) -/
  siblings : Bool := false
  /-- § 201.001(f)(1), (g) -/
  paternal : Side := {}
  /-- § 201.001(f)(2), (h) -/
  maternal : Side := {}
  deriving DecidableEq, Repr

/-- "one or more children or a descendant of a child" survives. -/
def hasDescendant (k : Kindred) : Bool := k.descendantOfSpouse || k.descendantNotOfSpouse

/-- The interests in land that § 201.002 hands out. A fee is the land outright,
"without a remainder to any person"; a remainder is what follows a life estate. -/
inductive Interest where
  | fee | lifeEstate | remainder
  deriving DecidableEq, Repr

/-- A share of land: who, what interest, how much of the land. -/
abbrev LandShare := Taker × Interest × Parts

/-- Add up a list of shares. -/
def total : List (Taker × Parts) → Parts
  | [] => 0
  | (_, n) :: xs => n + total xs

/-- What one class takes. -/
def shareOf (t : Taker) (xs : List (Taker × Parts)) : Parts := total (xs.filter (·.1 == t))

/-- Half of each share. -/
def halfOf (xs : List (Taker × Parts)) : List (Taker × Parts) := xs.map fun x => (x.1, x.2 / 2)

/-- Who holds the land now: fees and life estates. -/
def inPossession (xs : List LandShare) : List (Taker × Parts) :=
  (xs.filter (·.2.1 != .remainder)).map fun x => (x.1, x.2.2)

/-- Who holds the land once the life estates have ended: fees and remainders. -/
def afterLifeEstates (xs : List LandShare) : List (Taker × Parts) :=
  (xs.filter (·.2.1 != .lifeEstate)).map fun x => (x.1, x.2.2)

/-- The shares a subdivision gives, when its condition is met. -/
def given {α : Type} (condition : Bool) (xs : List α) : List α := if condition then xs else []

/-! ## 2. The text, clause by clause -/

/-! ### § 201.001: no surviving spouse -/

namespace Sec001

/-- (a): "does not leave a spouse". The kindred take "in the order provided by
this section", so each test below also requires that no earlier class survives. -/
def a (k : Kindred) : Bool := !k.spouse

/-- (b): "to the person's children and the children's descendants". It states
no condition; (c) shows the condition is that one of them survives. -/
def b (k : Kindred) : Bool := hasDescendant k

/-- (c), the condition as worded: "If no child or child's descendant survives the person". -/
def cAsWorded (k : Kindred) : Bool := !hasDescendant k

/-- (c): "in equal portions to the person's father and mother".
**A choice:** read as requiring both parents to survive. The words state only
`cAsWorded`, which also holds when one parent is dead, the case (d) is written
for (`c_as_worded_reaches_a_dead_father`). -/
def c (k : Kindred) : Bool := !hasDescendant k && k.father && k.mother

/-- (d): "If only the person's father or mother survives the person". -/
def d (k : Kindred) : Bool := !hasDescendant k && (k.father != k.mother)

/-- (d)(1): "two equal portions", one to the surviving parent, one to "the
person's siblings and the siblings' descendants"; the case (d)(2) leaves. -/
def d1 (k : Kindred) : Bool := d k && k.siblings

/-- (d)(2): "inherited entirely by the surviving parent if there is no sibling
of the person or siblings' descendants". -/
def d2 (k : Kindred) : Bool := d k && !k.siblings

/-- (e): "If neither the person's father nor mother survives the person, the
person's entire estate passes to the person's siblings and the siblings'
descendants". When none of those survives either, (f) governs. -/
def e (k : Kindred) : Bool := !hasDescendant k && !k.father && !k.mother && k.siblings

/-- (f): "If none of the kindred described by Subsections (b)-(e) survive the
person, the person's estate shall be divided into two moieties". -/
def f (k : Kindred) : Bool := !hasDescendant k && !k.father && !k.mother && !k.siblings

/-- The parent who survives, for (d). -/
def survivingParent (k : Kindred) : Taker := if k.father then .father else .mother

/-- (g)(1): "both paternal grandparents survive". -/
def g1 (s : Side) : Bool := s.grandfather && s.grandmother

/-- (g)(2): "only the person's paternal grandfather or grandmother survives". -/
def g2 (s : Side) : Bool := s.grandfather != s.grandmother

/-- A "descendant of the deceased grandparent survives", for (g)(2). -/
def deceasedGrandparentLeftDescendants (s : Side) : Bool :=
  if s.grandfather then s.grandmotherDescendants else s.grandfatherDescendants

/-- (g)(2)(A): "two equal portions", one to the surviving grandparent, one to
"the descendants of the deceased grandparent". -/
def g2A (s : Side) : Bool := g2 s && deceasedGrandparentLeftDescendants s

/-- (g)(2)(B): "pass entirely to the surviving grandparent if no descendant of
the deceased grandparent survives". -/
def g2B (s : Side) : Bool := g2 s && !deceasedGrandparentLeftDescendants s

/-- (g)(3): "neither the person's paternal grandfather nor grandmother survives". -/
def g3 (s : Side) : Bool := !s.grandfather && !s.grandmother

/-- The grandparent who survives, for (g)(2). -/
def survivingGrandparent (l : Line) (s : Side) : Taker :=
  if s.grandfather then .grandfather l else .grandmother l

/-- (g), and through (h) the maternal line "in the same order and manner":
where one line's moiety goes. `p2` is one of the "two equal portions" of (g)(2)(A).

**A choice:** (g)(2) says "the person's estate shall ... be divided", but (g)
opens "The moiety passing to the person's paternal kindred passes in the
following order", so (g)(2) is read as dividing the moiety and `p2` defaults
to a quarter. Passing `half` gives the words taken literally.

**A choice:** in (g)(3) the descendants of the two grandparents are one class
and all remoter kindred one more. When no one on the line survives, the text
names no taker and this gives nothing (`moiety_without_a_taker`). -/
def g (l : Line) (s : Side) (p2 : Parts := quarter) : List (Taker × Parts) :=
  given (g1 s) [(.grandfather l, quarter), (.grandmother l, quarter)]
    ++ given (g2A s) [(survivingGrandparent l s, p2), (.grandparentsDescendants l, p2)]
    ++ given (g2B s) [(survivingGrandparent l s, 2 * p2)]
    ++ given (g3 s && (s.grandfatherDescendants || s.grandmotherDescendants))
        [(.grandparentsDescendants l, half)]
    ++ given (g3 s && !(s.grandfatherDescendants || s.grandmotherDescendants) && s.remoter)
        [(.remoterKindred l, half)]

/-- § 201.001(b)–(h): the order of descent, each subdivision contributing only
when its test is met. It does not read (a), so § 201.002(c)(3) can use it for
half the land of a person who did leave a spouse. -/
def shares (k : Kindred) (p2 : Parts := quarter) : List (Taker × Parts) :=
  given (b k) [(.descendants, whole)]
    ++ given (c k) [(.father, half), (.mother, half)]
    ++ given (d1 k) [(survivingParent k, half), (.siblings, half)]
    ++ given (d2 k) [(survivingParent k, whole)]
    ++ given (e k) [(.siblings, whole)]
    ++ given (f k) (g .paternal k.paternal p2 ++ g .maternal k.maternal p2)

/-- § 201.001 as a whole: (b)–(h), only when (a) is met. -/
def estate (k : Kindred) : List (Taker × Parts) := given (a k) (shares k)

end Sec001

/-! ### § 201.002: a surviving spouse, the separate estate -/

namespace Sec002

/-- (a): "If a person who dies intestate leaves a surviving spouse, the estate,
other than a community estate, ... passes as provided by this section". -/
def a (k : Kindred) : Bool := k.spouse

/-- (b): "the person has one or more children or a descendant of a child". -/
def b (k : Kindred) : Bool := hasDescendant k

/-- (d): the person described by (c) "does not leave a surviving parent or one
or more surviving siblings, or their descendants".
**A choice:** "their descendants" may refer to the parents' descendants or to
the siblings'. With no child or descendant of the person (the person "described
by Subsection (c)"), a parent's surviving descendants are the person's siblings
and their descendants, so both readings are the one `siblings` flag. -/
def d (k : Kindred) : Bool := !hasDescendant k && !k.father && !k.mother && !k.siblings

/-- (c): "Except as provided by Subsection (d), if the person has no child and
no descendant of a child". -/
def c (k : Kindred) : Bool := !hasDescendant k && !d k

/-- (b)(1): "the surviving spouse takes one-third of the personal estate". -/
def b1 : Taker × Parts := (.spouse, third)

/-- (b)(2): "two-thirds of the personal estate descends to the person's child
or children, and the descendants of a child or children". -/
def b2 : Taker × Parts := (.descendants, twoThirds)

/-- (b)(3): "a life estate in one-third of the person's land, with the
remainder descending to the person's child or children and the descendants".
Read with "remainder" as the estate that follows the life estate, as the word
is used in (c)(2) ("without a remainder to any person"): (b)(3) then gives
interests in one-third of the land and no more. -/
def b3 : List LandShare := [(.spouse, .lifeEstate, third), (.descendants, .remainder, third)]

/-- (b)(3) with "the remainder" read as the rest of the land: the descendants
take the other two-thirds outright as well as the remainder after the life estate. -/
def b3RestOfLand : List LandShare := b3 ++ [(.descendants, .fee, twoThirds)]

/-- (c)(1): "the surviving spouse is entitled to all of the personal estate". -/
def c1 : Taker × Parts := (.spouse, whole)

/-- (c)(2): "one-half of the person's land without a remainder to any person". -/
def c2 : LandShare := (.spouse, .fee, half)

/-- (c)(3): "one-half of the person's land passes and is inherited according
to the rules of descent and distribution".
**A choice:** those rules are taken to be § 201.001(b)–(h), applied to that
half as though there were no spouse. (c)(3) names no section, and § 201.001(a)
by its terms covers only a person who "does not leave a spouse". -/
def c3 (k : Kindred) : List LandShare :=
  (halfOf (Sec001.shares k)).map fun x => (x.1, .fee, x.2)

/-- § 201.002, the personal estate, when (a) is met. Under (d), "the entire estate". -/
def personal (k : Kindred) : List (Taker × Parts) :=
  given (a k) (given (b k) [b1, b2] ++ given (c k) [c1] ++ given (d k) [(.spouse, whole)])

/-- § 201.002, the land, when (a) is met. Under (d), "the entire estate".
**A choice:** under (b), `b3RestOfLand`. On the other reading of "the
remainder" (`b3`), § 201.002 says nothing of two-thirds of the land, though (a)
says the estate "passes as provided by this section"; the reading that disposes
of all of it is taken (`b3_readings_differ_only_on_two_thirds`). -/
def land (k : Kindred) : List LandShare :=
  given (a k) (given (b k) b3RestOfLand ++ given (c k) (c2 :: c3 k)
    ++ given (d k) [(.spouse, .fee, whole)])

/-- The spouse's share of the separate personal estate. -/
def spousePersonal (k : Kindred) : Parts := shareOf .spouse (personal k)

/-- The spouse's share of the separate land in possession, in fee or for life. -/
def spouseLand (k : Kindred) : Parts := shareOf .spouse (inPossession (land k))

end Sec002

/-! ### § 201.003: a surviving spouse, the community estate -/

namespace Sec003

/-- (a): "If a person who dies intestate leaves a surviving spouse, the
community estate of the deceased spouse passes as provided by this section". -/
def a (k : Kindred) : Bool := k.spouse

/-- (b)(1): "no child or other descendant of the deceased spouse survives". -/
def b1 (k : Kindred) : Bool := !hasDescendant k

/-- (b)(2): "all of the surviving children and descendants of the deceased
spouse are also children or descendants of the surviving spouse".
**A choice:** "all" is read as true when none survive, so (b)(1) is a case of
(b)(2). `b2Presupposing` is the other reading. -/
def b2 (k : Kindred) : Bool := !k.descendantNotOfSpouse

/-- (b)(2) read as presupposing that some child or descendant survives, so
that (b)(1) has work of its own to do. -/
def b2Presupposing (k : Kindred) : Bool := hasDescendant k && !k.descendantNotOfSpouse

/-- (b): "passes to the surviving spouse if" (1) or (2). -/
def b (k : Kindred) : Bool := b1 k || b2 k

/-- (c): "survived by a child or other descendant who is not also a child or
other descendant of the surviving spouse". -/
def c (k : Kindred) : Bool := k.descendantNotOfSpouse

/-- § 201.003(b)–(c), when (a) is met: who takes the deceased spouse's interest.
**A choice:** "the community estate of the deceased spouse" in (b) and "the
deceased spouse's undivided one-half interest in the community estate" in (c)
are read as the same thing, so `whole` here is all of that one-half interest.
Under (c) it goes to all of "the deceased spouse's children or other
descendants", not only those who are not the surviving spouse's. -/
def shares (k : Kindred) : List (Taker × Parts) :=
  given (a k) (given (b k) [(.spouse, whole)] ++ given (c k) [(.descendants, whole)])

/-- What the surviving spouse holds of the whole community estate afterwards:
the half already the survivor's, which does not pass under this section, plus
the survivor's share of the deceased spouse's half. -/
def spouseHolds (k : Kindred) : Parts := half + shareOf .spouse (halfOf (shares k))

end Sec003

/-! ### § 201.101: per capita with representation -/

namespace Sec101

/-- The relatives who stand in one degree of relationship to the intestate:
the children, say, or siblings all of the whole blood or all of the half blood
(§ 201.057 changes the shares when the blood is mixed).
**A choice:** this is the nearest degree in which someone is living; if every
child is dead, the grandchildren are the degree ((a): "first or same degree"). -/
structure Degree where
  /-- Members of the degree who survive the intestate. (a), (b) -/
  living : Nat
  /-- For each member who has died leaving descendants, the number of that
  member's children who survive. (b) -/
  represented : List Nat := []
  deriving DecidableEq, Repr

/-- (a): relatives "who stand in the first or same degree of relationship alone
and come into the distribution ... take per capita, which means by persons". -/
def a (d : Degree) : Bool := 1 ≤ d.living && d.represented.isEmpty

/-- (b): "some of the persons described by Subsection (a) are dead and some are living". -/
def b (d : Degree) : Bool := 1 ≤ d.living && !d.represented.isEmpty

/-- The number of equal portions: one for each living member and one for each
dead member's descendants. **A choice:** a member who died leaving no one is not counted. -/
def portions (d : Degree) : Nat := d.living + d.represented.length

/-- What each person takes when each portion is `unit` parts: a portion for
each living member; under (b) each descendant takes "only that portion ... to
which the parent through whom the descendant inherits would be entitled".
**A choice:** the `n` children of one dead member split that portion equally;
(b) does not say how several children of one parent divide it. -/
def takes (d : Degree) (unit : Parts) : List Parts :=
  List.replicate d.living unit ++ d.represented.flatMap fun n => List.replicate n (unit / n)

end Sec101

/-! ## 3. Statements and proofs -/

theorem total_append (xs ys : List (Taker × Parts)) : total (xs ++ ys) = total xs + total ys := by
  induction xs with
  | nil => simp [total]
  | cons x xs ih => simp [total, ih, Nat.add_assoc]

/-- A family given by its spouse, descendants, parents and siblings alone. -/
def nearKin (sp dS dN fa mo sib : Bool) : Kindred :=
  { spouse := sp, descendantOfSpouse := dS, descendantNotOfSpouse := dN,
    father := fa, mother := mo, siblings := sib }

/-- `k` without its grandparental lines. -/
def Kindred.near (k : Kindred) : Kindred :=
  nearKin k.spouse k.descendantOfSpouse k.descendantNotOfSpouse k.father k.mother k.siblings

/-- What holds of all sixty-four families of near kin holds of `k.near`. -/
theorem near_cases {P : Kindred → Prop} (h : ∀ sp dS dN fa mo sib, P (nearKin sp dS dN fa mo sib))
    (k : Kindred) : P k.near := h _ _ _ _ _ _

/-! ### § 201.001 -/

namespace Sec001

/-- Exactly one of (b), (c), (d)(1), (d)(2), (e) and (f) governs any family:
read in the order of (a), the classes leave no gap and do not overlap. -/
theorem one_subdivision_governs (k : Kindred) :
    ([b k, c k, d1 k, d2 k, e k, f k].filter id).length = 1 := by
  obtain ⟨sp, dS, dN, fa, mo, sib, pat, mat⟩ := k
  cases dS <;> cases dN <;> cases fa <;> cases mo <;> cases sib <;> rfl

/-- **(c) as worded reaches a case (d) is written for.** A person survived only
by the mother meets (c)'s one stated condition, no descendant, and (c) comes
first; taken literally it would send half the estate to a father who did not
survive. (d)(2) gives the mother the whole, which is what `shares` does. -/
theorem c_as_worded_reaches_a_dead_father :
    ∃ k : Kindred, a k = true ∧ cAsWorded k = true ∧ k.father = false ∧ c k = false ∧
      d2 k = true ∧ shares k = [(.mother, whole)] :=
  ⟨{ mother := true }, by decide⟩

/-- A line with anyone on it takes exactly its moiety, however many they are;
a line with no one on it is given nothing. -/
theorem g_gives_the_moiety_or_nothing (l : Line) (s : Side) :
    total (g l s) = if s.hasKindred then half else 0 := by
  obtain ⟨gf, gm, gfd, gmd, r⟩ := s
  cases gf <;> cases gm <;> cases gfd <;> cases gmd <;> cases r <;> rfl

/-- Under (f) the section gives the two moieties and nothing else. -/
theorem shares_under_f (k : Kindred) (h : f k = true) :
    shares k = g .paternal k.paternal ++ g .maternal k.maternal := by
  obtain ⟨sp, dS, dN, fa, mo, sib, pat, mat⟩ := k
  cases dS <;> cases dN <;> cases fa <;> cases mo <;> cases sib <;> first | rfl | contradiction

/-- Unless (f) governs, the grandparental lines do not matter. -/
theorem shares_read_near_kin (k : Kindred) (h : f k = false) : shares k = shares k.near := by
  obtain ⟨sp, dS, dN, fa, mo, sib, pat, mat⟩ := k
  cases dS <;> cases dN <;> cases fa <;> cases mo <;> cases sib <;> first | rfl | contradiction

/-- **The shares add up to the whole estate** whenever (b)–(e) govern; under
(f) they add up to a moiety for each line that has someone on it. -/
theorem shares_total (k : Kindred) :
    total (shares k) =
      if f k then (if k.paternal.hasKindred then half else 0) + (if k.maternal.hasKindred then half else 0)
      else whole := by
  cases h : f k
  · rw [shares_read_near_kin k h]
    exact near_cases (P := fun k => f k = false → total (shares k) = whole) (by decide) k h
  · rw [shares_under_f k h, total_append, g_gives_the_moiety_or_nothing, g_gives_the_moiety_or_nothing]
    rfl

/-- **The text names no taker for one moiety.** A person survived only by a
maternal grandmother has an heir, so the condition for escheat in Property
Code § 71.001(a), dying "without heirs", is not met. She takes the maternal
moiety under (h) and (g)(2)(B); (f)(1) sends the other to "paternal kindred",
and there are none. Nothing in § 201.001 says where that half goes. A person
can be without paternal kindred in law: see § 201.052(a)–(b). -/
theorem moiety_without_a_taker :
    ∃ k : Kindred, a k = true ∧ f k = true ∧ k.maternal.hasKindred = true ∧
      estate k = [(.grandmother .maternal, half)] ∧ total (estate k) = half :=
  ⟨{ maternal := { grandmother := true } }, by decide⟩

/-- **(g)(2) says "the person's estate" where it means the moiety.** Taken
literally, a paternal grandmother who survives alone takes the entire estate
under (g)(2)(B) while both maternal grandparents share a moiety under (h) and
(g)(1): one and a half estates. Read as the moiety, the same shares make one. -/
theorem g2_estate_taken_literally_overshoots :
    ∃ k : Kindred, f k = true ∧ total (shares k (p2 := half)) = whole + half ∧
      total (shares k) = whole :=
  ⟨{ paternal := { grandmother := true },
     maternal := { grandfather := true, grandmother := true } }, by decide⟩

end Sec001

/-! ### §§ 201.002 and 201.003 -/

/-- **A surviving spouse shuts out the grandparental lines.** What passes under
§§ 201.002 and 201.003 is the same whoever survives on those lines. -/
theorem spouse_sections_read_near_kin (k : Kindred) :
    Sec002.personal k = Sec002.personal k.near ∧ Sec002.land k = Sec002.land k.near ∧
      Sec003.shares k = Sec003.shares k.near := by
  obtain ⟨sp, dS, dN, fa, mo, sib, pat, mat⟩ := k
  cases sp <;> cases dS <;> cases dN <;> cases fa <;> cases mo <;> cases sib <;> exact ⟨rfl, rfl, rfl⟩

namespace Sec002

/-- **With a surviving spouse, the personal estate and the land are each given
out exactly once**, whoever else survives; the land counted both as who holds
it now and as who holds it once the spouse's life estate has ended. -/
theorem separate_estate_sums_to_whole (k : Kindred) (hs : k.spouse = true) :
    total (personal k) = whole ∧ total (inPossession (land k)) = whole ∧
      total (afterLifeEstates (land k)) = whole := by
  rw [(spouse_sections_read_near_kin k).1, (spouse_sections_read_near_kin k).2.1]
  exact near_cases (P := fun k => k.spouse = true → total (personal k) = whole ∧
    total (inPossession (land k)) = whole ∧ total (afterLifeEstates (land k)) = whole) (by decide) k hs

/-- **The two readings of "the remainder" in (b)(3) agree on the spouse and
differ only on two-thirds of the land.** Either way the spouse has a life
estate in a third and nothing after it, and no one but the descendants takes
anything else. On the reading of "remainder" as the estate after the life
estate, (b) gives out a third of the land; on the reading as the rest of the
land, all of it. -/
theorem b3_readings_differ_only_on_two_thirds :
    shareOf .spouse (inPossession b3) = shareOf .spouse (inPossession b3RestOfLand) ∧
    shareOf .spouse (afterLifeEstates b3RestOfLand) = 0 ∧
    b3RestOfLand.all (fun x => x.1 == .spouse || x.1 == .descendants) = true ∧
    total (inPossession b3) = third ∧ total (afterLifeEstates b3) = third ∧
    total (inPossession b3RestOfLand) = whole := by decide

/-- The half of the land that (c)(3) sends to "the rules of descent and
distribution" always finds a taker among the parents and the siblings and
their descendants: (c) applies only when (d) does not, so one of them
survives and § 201.001(f)'s moieties are never reached. -/
theorem c3_stays_with_parents_and_siblings (k : Kindred) (hs : k.spouse = true) (h : c k = true) :
    Sec001.f k = false ∧ spouseLand k = half ∧
      (land k).all (fun x => [Taker.spouse, .father, .mother, .siblings].contains x.1) = true := by
  rw [spouseLand, (spouse_sections_read_near_kin k).2.1]
  exact near_cases (P := fun k => k.spouse = true → c k = true → Sec001.f k = false ∧
    shareOf .spouse (inPossession (land k)) = half ∧
    (land k).all (fun x => [Taker.spouse, .father, .mother, .siblings].contains x.1) = true)
    (by decide) k hs h

end Sec002

namespace Sec003

/-- With a surviving spouse, (b) and (c) divide every case between them, the
deceased spouse's interest passes exactly once, and under (c) all of it goes to
the descendants, the spouse's own children among them: the survivor keeps only
the half that was already the survivor's. -/
theorem b_or_c_never_both (k : Kindred) (hs : k.spouse = true) :
    b k = !c k ∧ total (shares k) = whole ∧
      (c k = true → shares k = [(.descendants, whole)] ∧ spouseHolds k = half) := by
  rw [spouseHolds, (spouse_sections_read_near_kin k).2.2]
  exact near_cases (P := fun k => k.spouse = true → b k = !c k ∧ total (shares k) = whole ∧
    (c k = true → shares k = [(.descendants, whole)] ∧
      half + shareOf .spouse (halfOf (shares k)) = half)) (by decide) k hs

/-- **(b)(1) and (b)(2) agree when there are no descendants: the spouse takes
all.** Read with a vacuous "all", (b)(1) is a case of (b)(2); read as
presupposing a survivor, the two are disjoint. Either way (b) as a whole covers
the same families, so the reading of "all" never changes who takes. -/
theorem b1_and_b2_agree (k : Kindred) (hs : k.spouse = true) :
    (b1 k = true → b2 k = true ∧ b2Presupposing k = false ∧ shares k = [(.spouse, whole)]) ∧
    (b1 k || b2Presupposing k) = b k := by
  rw [(spouse_sections_read_near_kin k).2.2]
  exact near_cases (P := fun k => k.spouse = true →
    (b1 k = true → b2 k = true ∧ b2Presupposing k = false ∧ shares k = [(.spouse, whole)]) ∧
    (b1 k || b2Presupposing k) = b k) (by decide) k hs

end Sec003

/-! ### The spouse across the three sections -/

/-- `k'` is `k` with some classes of kindred gone: every class that survives in
`k'` survives in `k`. -/
def fewerKindred (k' k : Kindred) : Bool :=
  (!k'.descendantOfSpouse || k.descendantOfSpouse)
    && (!k'.descendantNotOfSpouse || k.descendantNotOfSpouse)
    && (!k'.father || k.father) && (!k'.mother || k.mother) && (!k'.siblings || k.siblings)

/-- **The surviving spouse's share never shrinks as classes of kindred are
removed**: not in the separate personal estate, not in possession of the
separate land, not in the community estate. -/
theorem spouse_share_monotone (k' k : Kindred) (hs : k.spouse = true) (hs' : k'.spouse = true)
    (h : fewerKindred k' k = true) :
    Sec002.spousePersonal k ≤ Sec002.spousePersonal k' ∧
    Sec002.spouseLand k ≤ Sec002.spouseLand k' ∧
    Sec003.spouseHolds k ≤ Sec003.spouseHolds k' := by
  have core : ∀ a b c d e a' b' c' d' e' : Bool,
      fewerKindred (nearKin true a' b' c' d' e') (nearKin true a b c d e) = true →
      Sec002.spousePersonal (nearKin true a b c d e) ≤ Sec002.spousePersonal (nearKin true a' b' c' d' e') ∧
      Sec002.spouseLand (nearKin true a b c d e) ≤ Sec002.spouseLand (nearKin true a' b' c' d' e') ∧
      Sec003.spouseHolds (nearKin true a b c d e) ≤ Sec003.spouseHolds (nearKin true a' b' c' d' e') := by
    decide +kernel
  have r := spouse_sections_read_near_kin k
  have r' := spouse_sections_read_near_kin k'
  simp only [Sec002.spousePersonal, Sec002.spouseLand, Sec003.spouseHolds,
    r.1, r.2.1, r.2.2, r'.1, r'.2.1, r'.2.2, Kindred.near, hs, hs']
  exact core _ _ _ _ _ _ _ _ _ _ h

/-! ### § 201.101 -/

namespace Sec101

theorem sum_replicate (n x : Nat) : (List.replicate n x).sum = n * x := by
  induction n with
  | zero => simp
  | succ n ih => simp [List.replicate_succ, ih, Nat.succ_mul, Nat.add_comm]

/-- **Representation accounts for every portion.** When each dead member's
portion divides evenly among that member's children, the living members and
the descendants who take their parents' portions under (b) together take
exactly the portions counted, no more and no less. -/
theorem takes_account_for_every_portion (d : Degree) (unit : Parts)
    (h : ∀ n ∈ d.represented, n ∣ unit) : (takes d unit).sum = portions d * unit := by
  obtain ⟨living, ns⟩ := d
  simp only [takes, portions, List.sum_append, sum_replicate, Nat.add_mul]
  congr 1
  induction ns with
  | nil => simp
  | cons n ns ih =>
    simp only [List.flatMap_cons, List.sum_append, sum_replicate, List.length_cons]
    rw [Nat.mul_div_cancel' (h n (by simp)), ih (fun m hm => h m (by simp [hm]))]
    simp [Nat.succ_mul, Nat.add_comm]

-- Three children, one living, two dead leaving two grandchildren and one: three
-- portions of a third each; a third to the child, a sixth to each of the two, a
-- third to the lone grandchild. If no child lives, the three grandchildren are
-- the degree alone and take a third each under (a).
example : b { living := 1, represented := [2, 1] } = true ∧
    takes { living := 1, represented := [2, 1] } (whole / 3) = [third, third / 2, third / 2, third] ∧
    a { living := 3 } = true ∧ takes { living := 3 } (whole / 3) = [third, third, third] := by decide

end Sec101

/-! ### Worked cases -/

-- The mother alone with a brother: half and half.
example : Sec001.estate { mother := true, siblings := true }
    = [(.mother, half), (.siblings, half)] := by decide
-- § 201.001 gives nothing once there is a spouse; § 201.002 gives the spouse
-- the separate estate when only grandparental kindred survive: (d).
example : Sec001.estate { spouse := true, paternal := { grandfather := true } } = [] ∧
    Sec002.land { spouse := true, paternal := { grandfather := true } } = [(.spouse, .fee, whole)] ∧
    Sec002.land { paternal := { grandfather := true } } = [] := by decide
-- A spouse, a father and a sister: half the land to the spouse, a quarter to each of the others.
example : Sec002.land { spouse := true, father := true, siblings := true }
    = [(.spouse, .fee, half), (.father, .fee, quarter), (.siblings, .fee, quarter)] := by decide

/-- Every section read for this file. -/
def cites : List (Code × String) :=
  [(.ES, "201.001"), (.ES, "201.002"), (.ES, "201.003"), (.ES, "201.101"),
   (.ES, "201.051"), (.ES, "201.052"), (.ES, "201.056"), (.ES, "201.057"),
   (.ES, "201.102"), (.ES, "201.103"), (.PR, "71.001"), (.PR, "71.002")]

#guard citesExist cites

namespace CaseLaw

/-- `Sec001.c`, `Sec001.d` and `c_as_worded_reaches_a_dead_father` depend on this. -/
def cNeedsBothParents : OpenQuestion where
  sections := [(.ES, "201.001")]
  question := "Does § 201.001(c) (\"If no child or child's descendant survives\", the estate \
    passes \"in equal portions to the person's father and mother\") apply only when both \
    parents survive, leaving the case of one surviving parent to (d)?"
  assumed := "Yes: `Sec001.c` requires both father and mother to survive; one surviving parent is (d)."

/-- `Sec001.g` (its `p2` default of a quarter) and `g2_estate_taken_literally_overshoots` depend on this. -/
def g2DividesTheMoiety : OpenQuestion where
  sections := [(.ES, "201.001")]
  question := "In § 201.001(g)(2), where only one paternal (or, by (h), maternal) grandparent \
    survives, is \"the person's estate\" that is divided or passes entirely to the surviving \
    grandparent the whole estate, or only the moiety passing to that line under (f)?"
  assumed := "Only the moiety: `Sec001.g` with `p2 := quarter`; passing `half` gives the literal reading."

/-- `Sec001.g` (its (g)(3) clauses) and `Taker.remoterKindred` depend on this. -/
def g3Classes : OpenQuestion where
  sections := [(.ES, "201.001"), (.ES, "201.101")]
  question := "Under § 201.001(g)(3), when neither grandparent on a line survives, do the \
    descendants of both grandparents take the moiety as one class (to the exclusion of remoter \
    kindred), and do remoter kindred take it only when no such descendant survives?"
  assumed := "Yes: `Sec001.g` gives the moiety to `grandparentsDescendants` if any survive, \
    otherwise to `remoterKindred`, each as one class divided under § 201.101."

/-- `Sec001.g`, `Sec001.shares` and `moiety_without_a_taker` depend on this. -/
def moietyWithoutKindred : OpenQuestion where
  sections := [(.ES, "201.001")]
  question := "Under § 201.001(f)–(h), when no kindred at all survive on one grandparental \
    line, who takes that line's moiety? The text names no taker (for example, whether it \
    passes to the other line's kindred)."
  assumed := "The definitions give that moiety to no one (`Sec001.g` returns nothing for the \
    line); they do not pass it to the other line."

/-- `Sec002.land` (through `Sec002.b3RestOfLand`) and `b3_readings_differ_only_on_two_thirds` depend on this. -/
def b3Remainder : OpenQuestion where
  sections := [(.ES, "201.002")]
  question := "In § 201.002(b)(3), the spouse takes \"a life estate in one-third of the \
    person's land, with the remainder descending to the person's child or children\": is \
    \"the remainder\" the rest of the land (the other two-thirds in fee, plus the remainder \
    after the life estate), or only the remainder interest following the life estate in that third?"
  assumed := "Both: `Sec002.land` uses `b3RestOfLand`, giving the descendants two-thirds in fee \
    and the remainder after the spouse's life estate in one-third."

/-- `Sec002.c3`, `Sec002.land` and `Sec001.shares` (which omits § 201.001(a)) depend on this. -/
def c3RulesOfDescent : OpenQuestion where
  sections := [(.ES, "201.002"), (.ES, "201.001")]
  question := "Which \"rules of descent and distribution\" govern the half of the land that \
    § 201.002(c)(3) does not give the spouse? In particular, is § 201.001(b)–(h) applied to \
    that half as if the person left no spouse, although § 201.001(a) covers only a person who \
    \"does not leave a spouse\"?"
  assumed := "Yes: `Sec002.c3` applies `Sec001.shares` (§ 201.001(b)–(h), without (a)) to that half."

/-- `Sec003.shares` and `Sec003.spouseHolds` depend on this. -/
def communityInterest : OpenQuestion where
  sections := [(.ES, "201.003")]
  question := "Is \"the community estate of the deceased spouse\" in § 201.003(a)–(b) the same \
    thing as \"the deceased spouse's undivided one-half interest in the community estate\" in \
    (c), and under (c) does that interest go to all of the deceased spouse's children and \
    descendants, including those who are also the surviving spouse's?"
  assumed := "Yes to both: `Sec003.shares` divides one object, the deceased spouse's one-half \
    interest, and under (c) gives all of it to `descendants` as one class."

/-- `Sec101.Degree`, `Sec101.portions` and the theorems about them depend on this. -/
def whichDegree : OpenQuestion where
  sections := [(.ES, "201.101")]
  question := "Under § 201.101(a)–(b), is the \"first or same degree\" the nearest degree in \
    which someone is living (so if every child is dead the grandchildren take per capita), and \
    is a member of that degree who died leaving no descendants left out of the count of portions?"
  assumed := "Yes to both: `Sec101.Degree` is the nearest degree with a living member, and \
    `Sec101.portions` counts only living members and dead members who left descendants."

/-- `Sec101.takes` depends on this. -/
def representedSplit : OpenQuestion where
  sections := [(.ES, "201.101")]
  question := "Under § 201.101(b), when a dead member of the degree leaves several children, \
    how do they divide the portion \"to which the parent through whom the descendant inherits \
    would be entitled\"?"
  assumed := "Equally: `Sec101.takes` gives each of the `n` children `unit / n`."

def cNeedsBothParents_statute : StatuteAnswer cNeedsBothParents where
  citation := "Tex. Est. Code § 201.001(c)-(d)"
  code := .ES
  sect := "201.001"
  words := "If only the person's father or mother survives the person, the person's estate shall:"
  holding := "Yes. (d) expressly governs the case of only one surviving parent and divides the estate \
    differently. (c), which splits equally between 'father and mother', therefore applies when \
    both survive."
  changed := false

theorem g2DividesTheMoiety_settled : Settled g2DividesTheMoiety := sorry
theorem g3Classes_settled : Settled g3Classes := sorry
theorem moietyWithoutKindred_settled : Settled moietyWithoutKindred := sorry

def b3Remainder_ruling : Ruling b3Remainder where
  citation := "Conkey v. Tonkens, No. 13-06-00347-CV (Tex. App.--Corpus Christi Aug. 28, 2007) (mem. op.)"
  opinion := 2923804
  court := .appeals
  words := "Because Lynn is Raymond's only child, she is entitled to two-thirds of the personal estate \
    and all of the real property, subject to Amy's life estate in one-third of the land"
  holding := "The child takes all the decedent's separate land, subject only to the surviving spouse's \
    life estate in one-third: two-thirds in fee now and the remainder in the other third. The \
    court reversed and remanded for an heirship order to that effect. Radcliffe v. Tidal \
    Petroleum, 521 S.W.3d 375 (Tex. App.--San Antonio 2017), describes the shares the same \
    way."
  changed := false
  currency := "Conkey applied former Probate Code § 38(b)(1), which gave the spouse a life estate in \
    one-third of the land 'with the remainder to the child or children'. Estates Code § \
    201.002(b), effective 2014 and not amended since, carries the same rule forward."

def c3RulesOfDescent_statute : StatuteAnswer c3RulesOfDescent where
  citation := "Tex. Est. Code § 201.002(c)(3), (d)"
  code := .ES
  sect := "201.002"
  words := "one-half of the person's land passes and is inherited according to the rules of descent \
    and distribution."
  holding := "The descent rules for kindred in § 201.001, applied to that half with the spouse's share \
    already given. They are the rules by which an estate passes to parents and siblings, and § \
    201.001(a)'s no-spouse condition cannot bar them without leaving § 201.002(c)(3) to pass \
    the half to no one. A case under § 201.002(c) has no descendants, and § 201.002(d) gives \
    the spouse everything if there is no surviving parent, sibling or their descendant."
  changed := false

def communityInterest_statute : StatuteAnswer communityInterest where
  citation := "Tex. Est. Code § 201.003(c)"
  code := .ES
  sect := "201.003"
  words := "the deceased spouse's undivided one-half interest in the community estate passes to the \
    deceased spouse's children or other descendants."
  holding := "Yes to both. What passes from the deceased is the undivided one-half interest, since the \
    other half is already the survivor's. Under (c) it goes to the deceased spouse's children \
    or other descendants, with no exclusion of those who are also the survivor's."
  changed := false

def whichDegree_statute : StatuteAnswer whichDegree where
  citation := "Tex. Est. Code § 201.101(a)-(b)"
  code := .ES
  sect := "201.101"
  words := "who stand in the first or same degree of relationship alone and come into the distribution \
    of the intestate's estate take per capita, which means by persons ... If some of the \
    persons described by Subsection (a) are dead and some are living, each descendant of those \
    persons who have died is entitled to a distribution of the intestate's estate."
  holding := "Yes to both. If every child is dead, (b) does not apply at that degree (it needs some \
    living), and the grandchildren, standing in the same degree alone, take per capita. A \
    member who died without descendants has no one to take a share, so no portion is counted \
    for that member."
  changed := false

def representedSplit_statute : StatuteAnswer representedSplit where
  citation := "Tex. Est. Code § 201.101(a)-(b)"
  code := .ES
  sect := "201.101"
  words := "who stand in the first or same degree of relationship alone and come into the distribution \
    of the intestate's estate take per capita, which means by persons."
  holding := "Equally. The children of one dead member stand in the same degree and take through the \
    same parent, so (b) gives them only that parent's portion. Nothing prefers one of them \
    over another, and division by persons is the rule (a) states for relatives of the same \
    degree. The half-blood rule of § 201.057 is a separate matter."
  changed := false

end CaseLaw

end TxLaw.Rules.ES.IntestateShares
