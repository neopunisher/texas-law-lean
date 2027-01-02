import TxLaw.Rules.Core

/-!
# Penal Code §§ 42.092 and 42.09: how animal cruelty is graded

From the official text, current through 2025 (§ 42.092 carries a 2025 amendment).

**Modelled.** § 42.092(c), (c-1), (c-2): the grade of cruelty to nonlivestock
animals by the subdivision of (b) violated and by prior convictions under
§ 42.092 or § 42.09. § 42.09(c): the grade of cruelty to livestock animals the
same way. Around the grade, as yes/no gates: the culpable mental states each
section names (§ 42.092(b), § 42.09(a)); which creatures each section reaches
(§ 42.092(a)(2), § 42.09(b)(5)); the exceptions (§ 42.092(f), § 42.09(f)), which
§ 2.02 makes the State negate; and the defenses (§ 42.092(d), (d-1), (e), (e-1),
(e-2); § 42.09(d), (e)), which § 2.03 leaves to the evidence.

**Stated as theorems.** The base grade of each subdivision is the one its
grading subsection names (`grading_092_partition`, `grading_09_partition`). Priors never
lower the grade and raise it at most one step (`priors_never_lower_092`,
`priors_never_lower_09`, `priors_at_most_one_step_092`,
`priors_at_most_one_step_09`). The two-prior rule of § 42.092(c) and § 42.09(c)
is the same rule read from either side, and amounts to "two priors in all"
(`two_prior_rule_symmetric`, `two_prior_rule_is_a_total`). The one-prior rules
of (c-1) and (c-2) have no counterpart in § 42.09, so the cross-section effect
is not symmetric (`cross_section_effect_asymmetric`), and (c-1) counts any
prior under § 42.09 but only some priors under § 42.092
(`c1_counts_any_livestock_prior`). Reading "two times" as "exactly two" would
let a third prior lower the grade (`exactly_two_is_not_monotone`); the
presumption of a just and reasonable result (Government Code § 311.021(3),
applied to the Penal Code by § 1.05(b)) strongly favours "at least two", which
the file reads and records as a choice.

**Not modelled.** Whether the elements of a subdivision are met, beyond naming
it; what "unreasonably", "cruel manner", "torture" and the rest mean; the
dangerous wild animal of Health and Safety Code § 822.101 and the veterinarian
of Occupations Code § 801.002, taken as yes/no facts; whether a prior conviction
must be final or precede the offense; convictions under earlier versions of
either section (§ 42.09 was renumbered from § 42.11); other offenses that
reach animals; enhancement under Penal Code ch. 12, including § 12.35(c); the civil-action
disclaimers of § 42.092(g) and § 42.09(g). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.AnimalCrueltyGrading

/-! ## 1. Types -/

/-- The subdivisions of § 42.092(b), each a way of committing the offense. -/
inductive Sub092 where
  | b1 | b2 | b3 | b4 | b5 | b6 | b7 | b8 | b9
  deriving DecidableEq, Repr

/-- The subdivisions of § 42.09(a). -/
inductive Sub09 where
  | a1 | a2 | a3 | a4 | a5 | a6 | a7 | a8 | a9
  deriving DecidableEq, Repr

/-- A prior conviction, by the section and subdivision it was under. -/
inductive Prior where
  /-- Under § 42.092, subdivision `s` of (b). -/
  | nonlivestock (s : Sub092)
  /-- Under § 42.09, subdivision `s` of (a). -/
  | livestock (s : Sub09)
  deriving DecidableEq, Repr

/-- What kind of creature the conduct was toward. -/
inductive Creature where
  /-- A "livestock animal", § 42.09(b)(5)(A)–(D). -/
  | livestock
  /-- "a domesticated living creature, including any stray or feral cat or dog"
  that is not a livestock animal. § 42.092(a)(2) -/
  | domestic
  /-- "a wild living creature previously captured". § 42.092(a)(2) -/
  | capturedWild
  /-- "an uncaptured wild living creature". § 42.092(a)(2) -/
  | uncapturedWild
  deriving DecidableEq, Repr

/-- The exception common to § 42.092(f) and § 42.09(f): conduct that is "a
generally accepted and otherwise lawful" form of one of these. -/
structure Exception where
  /-- (f)(1)(A): solely for or in support of "fishing, hunting, or trapping". -/
  fishingHuntingTrapping : Bool := false
  /-- (f)(1)(B): "wildlife management, wildlife or depredation control, or
  shooting preserve practices as regulated by state and federal law". -/
  wildlifeManagement : Bool := false
  /-- (f)(2): "animal husbandry or agriculture practice involving livestock animals". -/
  husbandry : Bool := false
  deriving DecidableEq, Repr

/-- A prosecution under § 42.092. Each defense field is true when the defense
is established (under § 2.03(d), when the evidence leaves a reasonable doubt on it). -/
structure Case092 where
  /-- The subdivision of (b) charged. -/
  sub : Sub092
  /-- (b): the culpable mental state proved. -/
  mental : Culpability
  /-- (a)(2): the creature. -/
  creature : Creature
  /-- (c), (c-1), (c-2): prior convictions under § 42.092 or § 42.09. -/
  priors : List Prior := []
  /-- (f) -/
  exception : Exception := {}
  /-- (d)(1): "reasonable fear of bodily injury ... by a dangerous wild animal". -/
  fearOfDangerousWildAnimal : Bool := false
  /-- (d)(2): "bona fide experimentation for scientific research". -/
  scientificResearch : Bool := false
  /-- (d-1): "the actual discharge of the actor's duties while employed as a
  veterinarian ... or as a person assisting the veterinarian". -/
  veterinaryDuties : Bool := false
  /-- (e)(1): the animal was found on the person's property injuring or killing
  the person's livestock or damaging crops, and was killed or injured "at the
  time of this discovery". -/
  protectingLivestockOrCrops : Bool := false
  /-- (e)(2): killed or injured as a public servant, or for electricity or
  natural gas operations. -/
  publicServantOrUtility : Bool := false
  /-- (e-1): "released or returned a stray or feral animal ... pursuant to a
  Trap-Neuter-Return Program", (a)(9). That it "is not a wild living creature" is
  read from `creature`. -/
  trapNeuterReturn : Bool := false
  /-- (e-2): "released or returned a previously trapped" creature "in
  accordance with Texas wildlife laws and regulations". That it is a "wild living
  creature" is read from `creature`. -/
  wildlifeRelease : Bool := false
  deriving Repr

/-- A prosecution under § 42.09. -/
structure Case09 where
  /-- The subdivision of (a) charged. -/
  sub : Sub09
  /-- (a): the culpable mental state proved. -/
  mental : Culpability
  /-- (b)(5): the creature. -/
  creature : Creature
  /-- (c): prior convictions under § 42.09 or § 42.092. -/
  priors : List Prior := []
  /-- (f) -/
  exception : Exception := {}
  /-- (d): the horse was tripped "for the purpose of identifying the ownership of
  the horse or giving veterinary care to the horse". -/
  horseIdOrCare : Bool := false
  /-- (e): "bona fide experimentation for scientific research". -/
  scientificResearch : Bool := false
  deriving Repr

/-! ## 2. The text, clause by clause -/

/-- Prior convictions "under Section 42.092", any subdivision. -/
def count092 (ps : List Prior) : Nat :=
  ps.countP fun | .nonlivestock _ => true | .livestock _ => false

/-- Prior convictions "under Section 42.09", any subdivision. -/
def count09 (ps : List Prior) : Nat :=
  ps.countP fun | .nonlivestock _ => false | .livestock _ => true

/-- Prior convictions "under Subsection (b)(1), (2), (7), or (8) or under
Section 42.09": the priors § 42.092(c-1) counts. -/
def countC1 (ps : List Prior) : Nat :=
  ps.countP fun
    | .nonlivestock .b1 | .nonlivestock .b2 | .nonlivestock .b7 | .nonlivestock .b8 => true
    | .nonlivestock _ => false
    | .livestock _ => true

/-- The (f) exception of either section: any one of (f)(1)(A), (f)(1)(B), (f)(2). -/
def Exception.holds (x : Exception) : Bool :=
  x.fishingHuntingTrapping || x.wildlifeManagement || x.husbandry

namespace S42092

/-- (a)(2): "Animal" means a domesticated living creature or "a wild living
creature previously captured"; it excludes "an uncaptured wild living creature
or a livestock animal". -/
def a2 : Creature → Bool
  | .domestic | .capturedWild => true
  | .livestock | .uncapturedWild => false

/-- (b): "intentionally, knowingly, recklessly, or with criminal negligence" —
all four culpable mental states `Culpability` names. -/
def b (_ : Culpability) : Bool := true

/-- (c), the priors clause: "previously been convicted two times under this
section, two times under Section 42.09, or one time under this section and one
time under Section 42.09". **A choice:** "two times" is read as "at least two
times"; see `exactly_two_is_not_monotone` and `CaseLaw.twoTimesMeansAtLeast`. -/
def cPriors (ps : List Prior) : Bool :=
  2 ≤ count092 ps || 2 ≤ count09 ps || (1 ≤ count092 ps && 1 ≤ count09 ps)

/-- (c): an offense under (b)(3), (4), (5), (6), or (9) "is a Class A
misdemeanor, except that the offense is a state jail felony" on two priors. -/
def c (ps : List Prior) : Grade := if cPriors ps then .stateJail else .classA

/-- (c-1), the priors clause: "previously been convicted under Subsection
(b)(1), (2), (7), or (8) or under Section 42.09". One such prior is enough. -/
def c1Priors (ps : List Prior) : Bool := 1 ≤ countC1 ps

/-- (c-1): an offense under (b)(1) or (2) "is a felony of the third degree,
except that the offense is a felony of the second degree" on such a prior. -/
def c1 (ps : List Prior) : Grade := if c1Priors ps then .second else .third

/-- (c-2), the priors clause: "previously been convicted under this section or
under Section 42.09", any subdivision of either. -/
def c2Priors (ps : List Prior) : Bool := 1 ≤ count092 ps || 1 ≤ count09 ps

/-- (c-2): an offense under (b)(7) or (8) "is a state jail felony, except that
the offense is a felony of the third degree" on such a prior. -/
def c2 (ps : List Prior) : Grade := if c2Priors ps then .third else .stateJail

/-- Which grading subsection names subdivision `s` of (b). -/
inductive Rule where | c | c1 | c2 deriving DecidableEq, Repr

/-- (c) names (b)(3), (4), (5), (6), (9); (c-1) names (b)(1), (2); (c-2) names (b)(7), (8). -/
def rule : Sub092 → Rule
  | .b3 | .b4 | .b5 | .b6 | .b9 => .c
  | .b1 | .b2 => .c1
  | .b7 | .b8 => .c2

/-- The grade of an offense under subdivision `s` with priors `ps`. -/
def grade (s : Sub092) (ps : List Prior) : Grade :=
  match rule s with
  | .c => c ps
  | .c1 => c1 ps
  | .c2 => c2 ps

/-- (d)(1)–(2): defenses to prosecution "under this section", any subdivision. -/
def d (k : Case092) : Bool := k.fearOfDangerousWildAnimal || k.scientificResearch

/-- (d-1): a defense "to prosecution for alleged criminal negligence" only. -/
def d1 (k : Case092) : Bool := k.mental == .criminalNegligence && k.veterinaryDuties

/-- (e): a defense "to prosecution under Subsection (b)(2) or (6)" only. -/
def e (k : Case092) : Bool :=
  (k.sub == .b2 || k.sub == .b6) && (k.protectingLivestockOrCrops || k.publicServantOrUtility)

/-- (e-1): a defense "to prosecution under Subsection (b)(4)" only, for release
or return of "a stray or feral animal which is not a wild living creature". -/
def e1 (k : Case092) : Bool := k.sub == .b4 && k.creature == .domestic && k.trapNeuterReturn

/-- (e-2): a defense "to prosecution under Subsection (b)(4)" only, for release
or return of "a previously trapped wild living creature". -/
def e2 (k : Case092) : Bool := k.sub == .b4 && k.creature == .capturedWild && k.wildlifeRelease

/-- (f): "an exception to the application of this section". -/
def f (k : Case092) : Bool := k.exception.holds

/-- Some defense of (d), (d-1), (e), (e-1) or (e-2) is established. -/
def defended (k : Case092) : Bool := d k || d1 k || e k || e1 k || e2 k

/-- The outcome: `none` if the section does not reach the case or a defense is
established, otherwise the grade. -/
def outcome (k : Case092) : Option Grade :=
  if a2 k.creature && b k.mental && !f k && !defended k then some (grade k.sub k.priors)
  else none

end S42092

namespace S4209

/-- (b)(5): "Livestock animal" means the creatures listed in (A)–(D). -/
def b5 : Creature → Bool
  | .livestock => true
  | _ => false

/-- (a): "intentionally or knowingly" only. -/
def a : Culpability → Bool
  | .intentional | .knowing => true
  | .reckless | .criminalNegligence => false

/-- (c), the priors clause of both sentences: "previously been convicted two
times under this section, two times under Section 42.092, or one time under this
section and one time under Section 42.092". **A choice:** "two times" is read as
"at least two times", as in `S42092.cPriors`. -/
def cPriors (ps : List Prior) : Bool :=
  2 ≤ count09 ps || 2 ≤ count092 ps || (1 ≤ count09 ps && 1 ≤ count092 ps)

/-- (c), first sentence: an offense under (a)(2), (3), (4), or (9) "is a Class
A misdemeanor, except that the offense is a state jail felony" on two priors. -/
def cFirst (ps : List Prior) : Grade := if cPriors ps then .stateJail else .classA

/-- (c), second sentence: an offense under (a)(1), (5), (6), (7), or (8) "is a
state jail felony, except that the offense is a felony of the third degree" on
two priors. -/
def cSecond (ps : List Prior) : Grade := if cPriors ps then .third else .stateJail

/-- Which sentence of (c) names subdivision `s` of (a). True for the first. -/
def inFirstSentence : Sub09 → Bool
  | .a2 | .a3 | .a4 | .a9 => true
  | .a1 | .a5 | .a6 | .a7 | .a8 => false

/-- The grade of an offense under subdivision `s` with priors `ps`. -/
def grade (s : Sub09) (ps : List Prior) : Grade :=
  if inFirstSentence s then cFirst ps else cSecond ps

/-- (d): a defense "to prosecution under Subsection (a)(8)" only. -/
def d (k : Case09) : Bool := k.sub == .a8 && k.horseIdOrCare

/-- (e): a defense "to prosecution for an offense under this section". -/
def e (k : Case09) : Bool := k.scientificResearch

/-- (f): "an exception to the application of this section". -/
def f (k : Case09) : Bool := k.exception.holds

/-- The outcome, as for `S42092.outcome`. -/
def outcome (k : Case09) : Option Grade :=
  if b5 k.creature && a k.mental && !f k && !(d k || e k) then some (grade k.sub k.priors)
  else none

end S4209

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "42.092"), (.PE, "42.09"), (.PE, "2.02"), (.PE, "2.03"), (.PE, "1.05"),
   (.GV, "311.021")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- With no priors, the grade of each subdivision of § 42.092(b) is the base
grade its subsection names: Class A under (c), third degree under (c-1), state
jail felony under (c-2). -/
theorem grading_092_partition (s : Sub092) :
    S42092.grade s [] =
      (if s ∈ [.b3, .b4, .b5, .b6, .b9] then .classA
       else if s ∈ [.b1, .b2] then .third else .stateJail) := by
  cases s <;> decide

/-- With no priors, the grade of each subdivision of § 42.09(a) is the base
grade its sentence of (c) names: Class A in the first, state jail felony in the
second. -/
theorem grading_09_partition (s : Sub09) :
    S4209.grade s [] =
      (if s ∈ [.a2, .a3, .a4, .a9] then .classA else .stateJail) := by
  cases s <;> decide

/-- The two-prior rule of § 42.092(c), written from that section's side, is the
rule of § 42.09(c), written from the other side: a prior under one section
counts toward the other exactly as a prior under itself. -/
theorem two_prior_rule_symmetric (ps : List Prior) :
    S42092.cPriors ps = S4209.cPriors ps := by
  simp only [S42092.cPriors, S4209.cPriors]
  cases count092 ps <;> cases count09 ps <;> simp <;> omega

/-- Read with "at least", the three alternatives of the two-prior rule come to
one test: two priors in all, under either section in any mix. -/
theorem two_prior_rule_is_a_total (ps : List Prior) :
    S42092.cPriors ps = true ↔ 2 ≤ count092 ps + count09 ps := by
  simp only [S42092.cPriors, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- For the parallel subdivisions — failing to feed, abandoning, cruel
confinement, overworking — the two sections give the same grade on any priors. -/
theorem neglect_graded_alike (ps : List Prior) :
    S42092.grade .b3 ps = S4209.grade .a2 ps ∧ S42092.grade .b4 ps = S4209.grade .a3 ps ∧
    S42092.grade .b5 ps = S4209.grade .a4 ps ∧ S42092.grade .b9 ps = S4209.grade .a9 ps := by
  simp [S42092.grade, S42092.rule, S42092.c, S4209.grade, S4209.inFirstSentence,
    S4209.cFirst, two_prior_rule_symmetric]

/-- A step "except that the offense is" `hi`, never lower than the base `lo`
when the condition grows. -/
private theorem step_mono {lo hi : Grade} (h : lo.rank ≤ hi.rank) {t t' : Bool}
    (ht : t = true → t' = true) :
    (if t then hi else lo).rank ≤ (if t' then hi else lo).rank := by
  cases t <;> cases t' <;> simp_all

private theorem counts_append (ps qs : List Prior) :
    count092 (ps ++ qs) = count092 ps + count092 qs ∧
    count09 (ps ++ qs) = count09 ps + count09 qs ∧
    countC1 (ps ++ qs) = countC1 ps + countC1 qs := by
  simp [count092, count09, countC1, List.countP_append]

/-- **Priors never lower the grade** under § 42.092: more prior convictions, of
any kind, give the same grade or a higher one. -/
theorem priors_never_lower_092 (s : Sub092) (ps qs : List Prior) :
    S42092.grade s ps ≤ S42092.grade s (ps ++ qs) := by
  show (S42092.grade s ps).rank ≤ (S42092.grade s (ps ++ qs)).rank
  obtain ⟨h1, h2, h3⟩ := counts_append ps qs
  cases s <;> simp only [S42092.grade, S42092.rule, S42092.c, S42092.c1, S42092.c2] <;>
    refine step_mono (by decide) ?_ <;>
    simp [S42092.cPriors, S42092.c1Priors, S42092.c2Priors, h1, h2, h3] <;> omega

/-- **Priors never lower the grade** under § 42.09. -/
theorem priors_never_lower_09 (s : Sub09) (ps qs : List Prior) :
    S4209.grade s ps ≤ S4209.grade s (ps ++ qs) := by
  show (S4209.grade s ps).rank ≤ (S4209.grade s (ps ++ qs)).rank
  obtain ⟨h1, h2, _⟩ := counts_append ps qs
  cases s <;> simp only [S4209.grade, S4209.inFirstSentence, S4209.cFirst, S4209.cSecond,
      ite_true, Bool.false_eq_true, ite_false] <;>
    refine step_mono (by decide) ?_ <;>
    simp [S4209.cPriors, h1, h2] <;> omega

/-- However many priors, § 42.092 raises the grade at most one step. -/
theorem priors_at_most_one_step_092 (s : Sub092) (ps : List Prior) :
    (S42092.grade s ps).rank ≤ (S42092.grade s []).rank + 1 := by
  cases s <;>
    simp only [S42092.grade, S42092.rule, S42092.c, S42092.c1, S42092.c2] <;>
    split <;> decide

/-- However many priors, § 42.09 raises the grade at most one step. -/
theorem priors_at_most_one_step_09 (s : Sub09) (ps : List Prior) :
    (S4209.grade s ps).rank ≤ (S4209.grade s []).rank + 1 := by
  cases s <;>
    simp only [S4209.grade, S4209.inFirstSentence, S4209.cFirst, S4209.cSecond,
      ite_true, Bool.false_eq_true, ite_false] <;>
    split <;> decide

/-- **The cross-section effect is not symmetric beyond (c).** One prior for
torturing livestock (§ 42.09(a)(1)) makes torturing a dog (§ 42.092(b)(1)) a
second degree felony under (c-1). But a single prior of any kind, under either
section, never changes a § 42.09 grade: § 42.09(c) has only a two-prior rule.
This is about the grade § 42.09(c) assigns; punishment enhancement under Penal
Code ch. 12 is a separate matter, not modelled here. -/
theorem cross_section_effect_asymmetric :
    S42092.grade .b1 [.livestock .a1] = .second ∧
    ∀ s p, S4209.grade s [p] = S4209.grade s [] := by
  refine ⟨by decide, fun s p => ?_⟩
  cases s <;> cases p <;> rename_i t <;> cases t <;> decide

/-- **(c-1) counts any prior under § 42.09 but only some under § 42.092.** A
prior for failing to feed livestock (§ 42.09(a)(2)) raises torturing a dog to a
second degree felony; a prior for failing to feed a dog (§ 42.092(b)(3)) does
not. This is what (c-1) says: "under Subsection (b)(1), (2), (7), or (8) or
under Section 42.09", with no subdivision named for § 42.09. -/
theorem c1_counts_any_livestock_prior :
    S42092.grade .b1 [.livestock .a2] = .second ∧
    S42092.grade .b1 [.nonlivestock .b3] = .third := by decide

/-- (c-2) counts every prior that (c-1) counts, and more: one prior for failing
to feed a dog raises an offense under (b)(7), causing "one animal to fight with
another animal, if either animal is not a dog", but not torture under (b)(1). -/
theorem c2_reaches_further_than_c1 :
    (∀ ps, S42092.c1Priors ps = true → S42092.c2Priors ps = true) ∧
    S42092.grade .b7 [.nonlivestock .b3] = .third ∧
    S42092.grade .b1 [.nonlivestock .b3] = .third := by
  refine ⟨fun ps h => ?_, by decide, by decide⟩
  simp only [S42092.c1Priors, S42092.c2Priors, decide_eq_true_eq, Bool.or_eq_true] at *
  induction ps with
  | nil => simp [countC1] at h
  | cons p ps ih =>
    cases p with
    | nonlivestock s => left; simp [count092]
    | livestock s => right; simp [count09]

/-- The rival reading of the priors clause of § 42.092(c): "two times" as
"exactly two times", with each alternative read literally and nothing added. -/
def cPriorsExactly (ps : List Prior) : Bool :=
  count092 ps == 2 || count09 ps == 2 || (count092 ps == 1 && count09 ps == 1)

/-- Why "two times" is read "at least two". Under "exactly two", a third prior
under § 42.092 would take a failure to feed back from a state jail felony to a
Class A misdemeanor. That is the kind of result § 311.021(3) presumes the
Legislature did not intend, so the file reads "at least" (`S42092.cPriors`). -/
theorem exactly_two_is_not_monotone :
    cPriorsExactly [.nonlivestock .b3, .nonlivestock .b3] = true ∧
    cPriorsExactly [.nonlivestock .b3, .nonlivestock .b3, .nonlivestock .b3] = false ∧
    S42092.cPriors [.nonlivestock .b3, .nonlivestock .b3, .nonlivestock .b3] = true := by
  decide

/-- § 42.092(a)(2) expressly excludes "a livestock animal", which is what
§ 42.09(b)(5) reaches, and "an uncaptured wild living creature", which § 42.09
does not reach either: no creature falls under both sections, and an uncaptured
wild creature under neither. -/
theorem sections_split_creatures (k : Creature) :
    !(S42092.a2 k && S4209.b5 k) ∧ (k = .uncapturedWild → !S42092.a2 k && !S4209.b5 k) := by
  cases k <;> decide

/-- § 42.09 needs intent or knowledge; § 42.092 also reaches recklessness. The
same reckless neglect is a Class A misdemeanor toward a dog and no offense
under § 42.09 toward a horse. -/
theorem recklessness_only_under_092 :
    S42092.outcome { sub := .b3, mental := .reckless, creature := .domestic } = some .classA ∧
    S4209.outcome { sub := .a2, mental := .reckless, creature := .livestock } = none := by
  decide

/-- **(e) is narrower than the conduct it excuses.** A farmer kills a dog found
killing the farmer's sheep. Charged under (b)(2) (killing without the owner's
consent), (e)(1) is a defense. Charged under (b)(1) (killing "in a cruel
manner"), (e) does not reach it, and the offense is a third degree felony. -/
theorem e_reaches_b2_not_b1 :
    S42092.outcome { sub := .b2, mental := .intentional, creature := .domestic,
                     protectingLivestockOrCrops := true } = none ∧
    S42092.outcome { sub := .b1, mental := .intentional, creature := .domestic,
                     protectingLivestockOrCrops := true } = some .third := by
  decide

/-- (d-1) shelters a veterinarian's negligence, not recklessness. -/
theorem d1_negligence_only :
    S42092.outcome { sub := .b6, mental := .criminalNegligence, creature := .domestic,
                     veterinaryDuties := true } = none ∧
    S42092.outcome { sub := .b6, mental := .reckless, creature := .domestic,
                     veterinaryDuties := true } = some .classA := by
  decide

/-! ### Worked cases -/

-- Torturing a cat after a prior under (b)(7), for a fight in which at least one animal was
-- not a dog: (c-1), second degree.
example : S42092.outcome
    { sub := .b1, mental := .intentional, creature := .domestic,
      priors := [.nonlivestock .b7] } = some .second := by decide
-- Killing a raccoon held in a trap, charged under (b)(1), with the same prior: second degree,
-- unless the killing was part of generally accepted and otherwise lawful trapping, when the
-- (f)(1)(A) exception applies. Whether it was is a fact taken as given; this exercises the gate.
example : S42092.outcome
    { sub := .b1, mental := .intentional, creature := .capturedWild,
      priors := [.nonlivestock .b7] } = some .second := by decide
example : S42092.outcome
    { sub := .b1, mental := .intentional, creature := .capturedWild,
      priors := [.nonlivestock .b7], exception := { fishingHuntingTrapping := true } } = none := by
  decide
-- Abandoning a dog with one prior under each section: (c), state jail felony.
example : S42092.outcome
    { sub := .b4, mental := .knowing, creature := .domestic,
      priors := [.nonlivestock .b3, .livestock .a3] } = some .stateJail := by decide
-- The same abandonment, but a feral cat returned under a Trap-Neuter-Return Program: (e-1).
example : S42092.outcome
    { sub := .b4, mental := .knowing, creature := .domestic,
      priors := [.nonlivestock .b3, .livestock .a3], trapNeuterReturn := true } = none := by decide
-- (e-1) is for an animal "which is not a wild living creature": it does not excuse abandoning
-- a captured wild animal.
example : S42092.outcome
    { sub := .b4, mental := .knowing, creature := .capturedWild,
      trapNeuterReturn := true } = some .classA := by decide
-- (e-2): a trapped raccoon released as Texas wildlife law allows.
example : S42092.outcome
    { sub := .b4, mental := .knowing, creature := .capturedWild,
      wildlifeRelease := true } = none := by decide
-- (e-2) is for a "wild living creature": it does not excuse abandoning a domestic dog.
example : S42092.outcome
    { sub := .b4, mental := .knowing, creature := .domestic,
      wildlifeRelease := true } = some .classA := by decide
-- Tripping a horse with two priors under § 42.092: § 42.09(c), third degree.
example : S4209.outcome
    { sub := .a8, mental := .intentional, creature := .livestock,
      priors := [.nonlivestock .b3, .nonlivestock .b5] } = some .third := by decide
-- The same trip to give the horse veterinary care: § 42.09(d).
example : S4209.outcome
    { sub := .a8, mental := .intentional, creature := .livestock,
      priors := [.nonlivestock .b3, .nonlivestock .b5], horseIdOrCare := true } = none := by decide
-- (d) is for (a)(8) only: the same purpose does not excuse overworking under (a)(9).
example : S4209.outcome
    { sub := .a9, mental := .intentional, creature := .livestock,
      horseIdOrCare := true } = some .classA := by decide

/-! ### Questions for case law

Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `S42092.cPriors` and `S4209.cPriors`, and every theorem about them, read
"two times" as "at least two times". The absurdity argument
(`exactly_two_is_not_monotone`: a third prior would lower the grade) strongly
favours "at least" under Government Code § 311.021(3), so this is recorded as a
choice rather than a live ambiguity. -/
def twoTimesMeansAtLeast : OpenQuestion where
  sections := [(.PE, "42.092"), (.PE, "42.09")]
  question := "In § 42.092(c) and § 42.09(c), does \"previously been convicted two times under \
    this section, two times under Section 42.09[2], or one time under this section and one time \
    under\" the other mean at least two prior convictions in any mix, or exactly the listed \
    combinations?"
  assumed := "At least two in all, in any mix (`S42092.cPriors`, `S4209.cPriors`, \
    `two_prior_rule_is_a_total`)."

def twoTimesMeansAtLeast_statute : StatuteAnswer twoTimesMeansAtLeast where
  citation := "Tex. Penal Code §§ 42.092(c), 42.09(c)"
  code := .PE
  sect := "42.092"
  words := "previously been convicted two times under this section, two times under Section 42.09, or \
    one time under this section and one time under Section 42.09."
  holding := "A person with three or more priors has been convicted two times, and any two or more \
    priors under the two sections include one of the three listed combinations. Extra \
    convictions cannot remove the enhancement. The test is at least two in any mix."
  changed := false

end CaseLaw

end TxLaw.Rules.PE.AnimalCrueltyGrading
