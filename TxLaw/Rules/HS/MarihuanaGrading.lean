import TxLaw.Rules.Core

/-!
# Health and Safety Code §§ 481.120 and 481.121: marihuana, weight to grade

Written from the official text as downloaded (current through 2025; both
sections were last amended in 2023).

**Modelled.** § 481.120(b): delivery, six subdivisions keyed to the amount
delivered and, at one-fourth ounce or less, to remuneration. § 481.121(b):
possession, six subdivisions keyed to the amount possessed. The punishment
each subdivision carries, taken from Penal Code ch. 12 through
`TxLaw.Rules.Core` except where (b)(6) states its own. § 481.121(c)–(d): the
emergency-assistance defense, which reaches only (b)(1) and (b)(2), and the
bars to it.

**Shown.** For every weight exactly one subdivision applies, in each section
(`Delivery.exactly_one`, `Possession.exactly_one`). More weight never means a
lower grade or a lower maximum fine. Delivery is never graded below possession
of the same amount, and is graded the same in exactly three ranges
(`same_grade_iff`). Section 481.120(b) never names a third degree felony.

**Stated as theorems rather than settled quietly.** The confinement words of
§ 481.121(b)(6) are the ordinary first degree range of Penal Code § 12.32(a);
only the fine differs (`possession_b6_changes_only_the_fine`). Section
481.120(b)(6) raises the minimum as well (`delivery_b6_changes_minimum_and_fine`),
so under § 481.120 "a felony of the first degree" names two different
punishments (`delivery_first_degree_has_two_ranges`).

**A choice, marked where made.** Chapter 481 defines neither "ounce" nor
"pound"; a pound is taken as 16 ounces. "Remuneration" is not defined either
and is taken as a fact.

**Not modelled.** Subsection (a) of each section, that is, whether an offense
was committed: § 481.121(a) asks for "a usable quantity", a phrase the Health
and Safety Code uses once and does not define, and § 481.120(a) does not ask
for it. What marihuana is (§ 481.002(26)) and how it is weighed; the "amount
delivered" when the delivery is an offer to sell (§ 481.002(8)); § 481.121(e)
(evidence); the drug-free zone increases of § 481.134, which reach every
subdivision here; § 481.122 (delivery to a child); Penal Code §§ 12.35(c),
12.42 and 12.44. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.MarihuanaGrading

/-! ## 1. Types -/

/-- An amount of marihuana, `num / den` ounces. A fraction, because the text
speaks of "one-fourth ounce" and a real weight need not fall on any grid.
A value with `den = 0` is not a weight; theorems that need `0 < den` say so. -/
structure Weight where
  /-- Numerator, in ounces. -/
  num : Nat
  /-- Denominator; 1 for whole ounces. -/
  den : Nat := 1
  deriving Repr

/-- "or less": compared by cross-multiplying. -/
instance : LE Weight := ⟨fun v w => v.num * w.den ≤ w.num * v.den⟩
/-- "more than" -/
instance : LT Weight := ⟨fun v w => v.num * w.den < w.num * v.den⟩
instance (v w : Weight) : Decidable (v ≤ w) :=
  inferInstanceAs (Decidable (v.num * w.den ≤ w.num * v.den))
instance (v w : Weight) : Decidable (v < w) :=
  inferInstanceAs (Decidable (v.num * w.den < w.num * v.den))

theorem Weight.le_def (v w : Weight) : v ≤ w ↔ v.num * w.den ≤ w.num * v.den := Iff.rfl
theorem Weight.lt_def (v w : Weight) : v < w ↔ v.num * w.den < w.num * v.den := Iff.rfl

/-- `n` ounces. -/
def oz (n : Nat) : Weight := ⟨n, 1⟩

/-- "one-fourth ounce". § 481.120(b)(1)–(3) -/
def quarterOz : Weight := ⟨1, 4⟩

/-- `n` pounds. **A choice:** the avoirdupois pound of 16 ounces. Chapter 481
uses "ounce" and "pound" without defining either. -/
def lb (n : Nat) : Weight := ⟨16 * n, 1⟩

/-- The six subdivisions of Subsection (b). Both sections have six. -/
inductive Sub where
  | b1 | b2 | b3 | b4 | b5 | b6
  deriving DecidableEq, Repr

/-- Position of a subdivision in the list. -/
def Sub.idx : Sub → Nat
  | .b1 => 1 | .b2 => 2 | .b3 => 3 | .b4 => 4 | .b5 => 5 | .b6 => 6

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

/-- The punishment Penal Code ch. 12 attaches to a grade. §§ 12.21, 12.22, 12.32–12.35 -/
def ordinary (g : Grade) : Range := ⟨minConfinement g, maxConfinement g, maxFine g⟩

/-- What § 481.121(c)–(d) ask about the emergency and the actor. -/
structure Emergency where
  /-- "the first person to request emergency medical assistance in response to
  the possible overdose of another person". (c)(1) -/
  firstToRequestForAnother : Bool := false
  /-- The request was made "during an ongoing medical emergency". (c)(1)(A), (c)(2) -/
  duringOngoingEmergency : Bool := false
  /-- "remained on the scene until the medical assistance arrived". (c)(1)(B) -/
  remainedOnScene : Bool := false
  /-- "cooperated with medical assistance and law enforcement personnel". (c)(1)(C) -/
  cooperated : Bool := false
  /-- "the victim of a possible overdose for which emergency medical assistance
  was requested, by the actor or by another person". (c)(2) -/
  victimForWhomHelpRequested : Bool := false
  /-- A peace officer was arresting the actor, or executing a search warrant
  describing the actor or the place the request came from. (d)(1)(A) -/
  arrestOrWarrantUnderWay : Bool := false
  /-- "committing another offense, other than" those listed (see `d1BRefs`). (d)(1)(B) -/
  otherOffenseNotExcepted : Bool := false
  /-- Convicted of, or on deferred adjudication for, an offense "under this
  chapter or Chapter 483 or 485". (d)(2) -/
  priorDrugOffense : Bool := false
  /-- Acquitted before on this defense or one of the ten like it. (d)(3) -/
  priorAcquittalOnDefense : Bool := false
  /-- Requested such assistance "during the 18-month period preceding" the offense. (d)(4) -/
  requestInPrior18Months : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 481.120, delivery -/

namespace Delivery

/-- (b)(1): "one-fourth ounce or less and the person committing the offense
does not receive remuneration" -/
def b1 (w : Weight) (paid : Bool) : Bool := w ≤ quarterOz && !paid

/-- (b)(2): "one-fourth ounce or less and the person committing the offense
receives remuneration" -/
def b2 (w : Weight) (paid : Bool) : Bool := w ≤ quarterOz && paid

/-- (b)(3): "five pounds or less but more than one-fourth ounce" -/
def b3 (w : Weight) : Bool := w ≤ lb 5 && quarterOz < w

/-- (b)(4): "50 pounds or less but more than five pounds" -/
def b4 (w : Weight) : Bool := w ≤ lb 50 && lb 5 < w

/-- (b)(5): "2,000 pounds or less but more than 50 pounds" -/
def b5 (w : Weight) : Bool := w ≤ lb 2000 && lb 50 < w

/-- (b)(6): "more than 2,000 pounds" -/
def b6 (w : Weight) : Bool := lb 2000 < w

/-- § 481.120(b), read literally: which subdivisions' conditions are met. -/
def applies (w : Weight) (paid : Bool) : Sub → Bool
  | .b1 => b1 w paid | .b2 => b2 w paid | .b3 => b3 w
  | .b4 => b4 w | .b5 => b5 w | .b6 => b6 w

/-- The subdivision, found by walking up the thresholds. `exactly_one` shows
this is the one subdivision that applies, so nothing is chosen here. -/
def sub (w : Weight) (paid : Bool) : Sub :=
  if w ≤ quarterOz then (if paid then .b2 else .b1)
  else if w ≤ lb 5 then .b3
  else if w ≤ lb 50 then .b4
  else if w ≤ lb 2000 then .b5
  else .b6

/-- The grade each subdivision of § 481.120(b) names. (b)(5) and (b)(6) both
say "a felony of the first degree". -/
def grade : Sub → Grade
  | .b1 => .classB | .b2 => .classA | .b3 => .stateJail
  | .b4 => .second | .b5 => .first | .b6 => .first

/-- The punishment. (b)(6): "life or for a term of not more than 99 years or
less than 10 years, and a fine not to exceed $100,000". The others say nothing
of their own, so Penal Code ch. 12 governs. -/
def punishment : Sub → Range
  | .b6 => ⟨.years 10, .life, 100_000⟩
  | s => ordinary (grade s)

end Delivery

/-! ### § 481.121, possession -/

namespace Possession

/-- (b)(1): "two ounces or less" -/
def b1 (w : Weight) : Bool := w ≤ oz 2

/-- (b)(2): "four ounces or less but more than two ounces" -/
def b2 (w : Weight) : Bool := w ≤ oz 4 && oz 2 < w

/-- (b)(3): "five pounds or less but more than four ounces" -/
def b3 (w : Weight) : Bool := w ≤ lb 5 && oz 4 < w

/-- (b)(4): "50 pounds or less but more than 5 pounds" -/
def b4 (w : Weight) : Bool := w ≤ lb 50 && lb 5 < w

/-- (b)(5): "2,000 pounds or less but more than 50 pounds" -/
def b5 (w : Weight) : Bool := w ≤ lb 2000 && lb 50 < w

/-- (b)(6): "more than 2,000 pounds" -/
def b6 (w : Weight) : Bool := lb 2000 < w

/-- § 481.121(b), read literally: which subdivisions' conditions are met. -/
def applies (w : Weight) : Sub → Bool
  | .b1 => b1 w | .b2 => b2 w | .b3 => b3 w | .b4 => b4 w | .b5 => b5 w | .b6 => b6 w

/-- The subdivision, found by walking up the thresholds. `exactly_one` shows
this is the one subdivision that applies. -/
def sub (w : Weight) : Sub :=
  if w ≤ oz 2 then .b1
  else if w ≤ oz 4 then .b2
  else if w ≤ lb 5 then .b3
  else if w ≤ lb 50 then .b4
  else if w ≤ lb 2000 then .b5
  else .b6

/-- The grade each subdivision of § 481.121(b) names. -/
def grade : Sub → Grade
  | .b1 => .classB | .b2 => .classA | .b3 => .stateJail
  | .b4 => .third | .b5 => .second | .b6 => .first

/-- The punishment. (b)(6): "life or for a term of not more than 99 years or
less than 5 years, and a fine not to exceed $50,000". -/
def punishment : Sub → Range
  | .b6 => ⟨.years 5, .life, 50_000⟩
  | s => ordinary (grade s)

/-- (c), opening words: the defense is to "an offense punishable under
Subsection (b)(1) or (2)". -/
def cReach (s : Sub) : Bool := s == .b1 || s == .b2

/-- (c)(1): first to ask for help for another's possible overdose, and
(A) during an ongoing emergency, (B) stayed, (C) cooperated. -/
def c1 (e : Emergency) : Bool :=
  e.firstToRequestForAnother && e.duringOngoingEmergency && e.remainedOnScene && e.cooperated

/-- (c)(2): "was the victim of a possible overdose for which emergency medical
assistance was requested ... during an ongoing medical emergency" -/
def c2 (e : Emergency) : Bool := e.victimForWhomHelpRequested && e.duringOngoingEmergency

/-- (c): the defense as stated, before (d). -/
def c (s : Sub) (e : Emergency) : Bool := cReach s && (c1 e || c2 e)

/-- (d)(1)(A): arrest or search warrant under way when the request was made. -/
def d1A (e : Emergency) : Bool := e.arrestOrWarrantUnderWay

/-- (d)(1)(B): "the actor is committing another offense, other than" those listed. -/
def d1B (e : Emergency) : Bool := e.otherOffenseNotExcepted

/-- (d)(2): a prior conviction or deferred adjudication under ch. 481, 483 or 485. -/
def d2 (e : Emergency) : Bool := e.priorDrugOffense

/-- (d)(3): acquitted before by "the defense under that subsection" or a listed one. -/
def d3 (e : Emergency) : Bool := e.priorAcquittalOnDefense

/-- (d)(4): a request for emergency medical assistance in the prior 18 months. -/
def d4 (e : Emergency) : Bool := e.requestInPrior18Months

/-- (d): "The defense to prosecution provided by Subsection (c) is not available if" -/
def d (e : Emergency) : Bool := d1A e || d1B e || d2 e || d3 e || d4 e

/-- The defense of (c) as limited by (d). -/
def defense (s : Sub) (e : Emergency) : Bool := c s e && !d e

/-- The pinpoint references in (d)(1)(B), in the order printed: the offenses
whose commission alongside does not bar the defense. -/
def d1BRefs : List (String × String) :=
  [("481.115", "(b)"), ("481.1151", "(b)(1)"), ("481.116", "(b)"),
   ("481.1161", "(b)(1) or (2)"), ("481.117", "(b)"), ("481.118", "(b)"),
   ("481.119", "(b)"), ("481.125", "(a)"), ("483.041", "(a)"), ("485.031", "(a)")]

/-- The pinpoint references in (d)(3), in the order printed: the like defenses
in other sections. -/
def d3Refs : List (String × String) :=
  [("481.115", "(g)"), ("481.1151", "(c)"), ("481.116", "(f)"), ("481.1161", "(c)"),
   ("481.117", "(f)"), ("481.118", "(f)"), ("481.119", "(c)"), ("481.125", "(g)"),
   ("483.041", "(e)"), ("485.031", "(c)")]

end Possession

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.HS, "481.120"), (.HS, "481.121"), (.HS, "481.002"), (.HS, "481.122"), (.HS, "481.134"),
   (.PE, "12.21"), (.PE, "12.22"), (.PE, "12.32"), (.PE, "12.33"), (.PE, "12.34"),
   (.PE, "12.35")] ++ Possession.d1BRefs.map fun r => (.HS, r.1)

-- Executable checks, not kernel proofs. Every section cited above is in the
-- corpus, including the ten that § 481.121(d) points to.
#guard citesExist cites
-- (d)(1)(B) and (d)(3) name the same ten sections, in the same order.
#guard Possession.d1BRefs.map (·.1) == Possession.d3Refs.map (·.1)
-- Neither list names § 481.120: delivering is not an excepted "other offense".
#guard !(Possession.d1BRefs.map (·.1)).contains "481.120"

/-! ### No gap, no overlap -/

/-- **§ 481.120(b) leaves no gap and does not overlap.** For any amount, paid
for or not, exactly one subdivision's conditions are met. -/
theorem Delivery.exactly_one (w : Weight) (paid : Bool) (s : Sub) :
    applies w paid s = true ↔ s = sub w paid := by
  cases s <;> cases paid <;>
    simp [applies, sub, b1, b2, b3, b4, b5, b6, Weight.le_def, Weight.lt_def, lb, quarterOz] <;>
    (repeat' split) <;> simp_all <;> omega

/-- **§ 481.121(b) leaves no gap and does not overlap.** -/
theorem Possession.exactly_one (w : Weight) (s : Sub) :
    applies w s = true ↔ s = sub w := by
  cases s <;>
    simp [applies, sub, b1, b2, b3, b4, b5, b6, Weight.le_def, Weight.lt_def, lb, oz] <;>
    (repeat' split) <;> simp_all <;> omega

/-- Remuneration changes the subdivision at one-fourth ounce or less and
nowhere else. -/
theorem remuneration_matters_only_at_quarter_ounce (w : Weight) :
    Delivery.sub w true ≠ Delivery.sub w false ↔ w ≤ quarterOz := by
  unfold Delivery.sub
  repeat' split
  all_goals simp_all

/-! ### More weight, never less punishment -/

/-- "Or less" carries down: if `u` is no more than `w` and `w` is within a
threshold, so is `u`. -/
theorem Weight.le_trans {u w t : Weight} (hw : 0 < w.den) (h₁ : u ≤ w) (h₂ : w ≤ t) :
    u ≤ t := by
  have h₁' : u.num * w.den ≤ w.num * u.den := h₁
  have h₂' : w.num * t.den ≤ t.num * w.den := h₂
  show u.num * t.den ≤ t.num * u.den
  refine Nat.le_of_mul_le_mul_right ?_ hw
  calc u.num * t.den * w.den = u.num * w.den * t.den := Nat.mul_right_comm ..
    _ ≤ w.num * u.den * t.den := Nat.mul_le_mul_right _ h₁'
    _ = w.num * t.den * u.den := Nat.mul_right_comm ..
    _ ≤ t.num * w.den * u.den := Nat.mul_le_mul_right _ h₂'
    _ = t.num * u.den * w.den := Nat.mul_right_comm ..

/-- A larger amount possessed never falls under an earlier subdivision. -/
theorem Possession.sub_monotone {v w : Weight} (hw : 0 < w.den) (h : v ≤ w) :
    (sub v).idx ≤ (sub w).idx := by
  have m : ∀ t : Weight, w ≤ t → v ≤ t := fun _ => Weight.le_trans hw h
  have m₁ := m (oz 2); have m₂ := m (oz 4); have m₃ := m (lb 5)
  have m₄ := m (lb 50); have m₅ := m (lb 2000)
  unfold sub
  repeat' split
  all_goals simp_all [Sub.idx]

/-- The same for delivery, remuneration held fixed. -/
theorem Delivery.sub_monotone {v w : Weight} (paid : Bool) (hw : 0 < w.den) (h : v ≤ w) :
    (sub v paid).idx ≤ (sub w paid).idx := by
  have m : ∀ t : Weight, w ≤ t → v ≤ t := fun _ => Weight.le_trans hw h
  have m₁ := m quarterOz; have m₃ := m (lb 5)
  have m₄ := m (lb 50); have m₅ := m (lb 2000)
  unfold sub
  repeat' split
  all_goals simp_all [Sub.idx]

/-- **More marihuana never means a lower grade**, in either section
(remuneration held fixed). -/
theorem grade_monotone {v w : Weight} (paid : Bool) (hw : 0 < w.den) (h : v ≤ w) :
    Possession.grade (Possession.sub v) ≤ Possession.grade (Possession.sub w) ∧
    Delivery.grade (Delivery.sub v paid) ≤ Delivery.grade (Delivery.sub w paid) := by
  have kp : ∀ s t : Sub, s.idx ≤ t.idx → Possession.grade s ≤ Possession.grade t := by
    intro s t; cases s <;> cases t <;> decide
  have kd : ∀ s t : Sub, s.idx ≤ t.idx → Delivery.grade s ≤ Delivery.grade t := by
    intro s t; cases s <;> cases t <;> decide
  exact ⟨kp _ _ (Possession.sub_monotone hw h), kd _ _ (Delivery.sub_monotone paid hw h)⟩

/-- Nor a lower maximum fine, in either section. The grade alone would not
show this at the top, where (b)(6) sets its own figure. -/
theorem fine_monotone {v w : Weight} (paid : Bool) (hw : 0 < w.den) (h : v ≤ w) :
    (Possession.punishment (Possession.sub v)).fine
      ≤ (Possession.punishment (Possession.sub w)).fine ∧
    (Delivery.punishment (Delivery.sub v paid)).fine
      ≤ (Delivery.punishment (Delivery.sub w paid)).fine := by
  have kp : ∀ s t : Sub, s.idx ≤ t.idx →
      (Possession.punishment s).fine ≤ (Possession.punishment t).fine := by
    intro s t; cases s <;> cases t <;>
      simp [Sub.idx, Possession.punishment, Possession.grade, ordinary, maxFine]
  have kd : ∀ s t : Sub, s.idx ≤ t.idx →
      (Delivery.punishment s).fine ≤ (Delivery.punishment t).fine := by
    intro s t; cases s <;> cases t <;>
      simp [Sub.idx, Delivery.punishment, Delivery.grade, ordinary, maxFine]
  exact ⟨kp _ _ (Possession.sub_monotone hw h), kd _ _ (Delivery.sub_monotone paid hw h)⟩

/-! ### Delivery against possession -/

/-- **Delivery is never graded below possession of the same amount**, with or
without remuneration. -/
theorem delivery_never_below_possession (w : Weight) (paid : Bool) :
    Possession.grade (Possession.sub w) ≤ Delivery.grade (Delivery.sub w paid) := by
  show (Possession.grade _).rank ≤ (Delivery.grade _).rank
  unfold Possession.sub Delivery.sub
  repeat' split
  all_goals simp [Possession.grade, Delivery.grade, Grade.rank]
  all_goals simp [Weight.le_def, lb, oz, quarterOz] at *
  all_goals omega

/-- The two sections name the same grade for the same amount in exactly three
ranges: a gift of one-fourth ounce or less (Class B), more than four ounces up
to five pounds (state jail), and more than 2,000 pounds (first degree). -/
theorem same_grade_iff (w : Weight) (paid : Bool) :
    Possession.grade (Possession.sub w) = Delivery.grade (Delivery.sub w paid) ↔
      (w ≤ quarterOz ∧ paid = false) ∨ (oz 4 < w ∧ w ≤ lb 5) ∨ lb 2000 < w := by
  unfold Possession.sub Delivery.sub
  cases paid <;> (repeat' split) <;>
    simp [Possession.grade, Delivery.grade] <;>
    simp [Weight.le_def, Weight.lt_def, lb, oz, quarterOz] at * <;> omega

/-- § 481.120(b) never names a felony of the third degree: past five pounds a
delivery goes from state jail felony straight to second degree. -/
theorem delivery_skips_third_degree (s : Sub) : Delivery.grade s ≠ .third := by
  cases s <;> simp [Delivery.grade]

/-! ### The top band -/

/-- **§ 481.121(b)(6) changes only the fine.** Its "life or for a term of not
more than 99 years or less than 5 years" is the range Penal Code § 12.32(a)
already gives a first degree felony; the fine is $50,000 where § 12.32(b) says
$10,000. -/
theorem possession_b6_changes_only_the_fine :
    (Possession.punishment .b6).min = minConfinement .first ∧
    (Possession.punishment .b6).max = maxConfinement .first ∧
    (Possession.punishment .b6).fine = 5 * maxFine .first := by decide

/-- § 481.120(b)(6) changes the minimum too: 10 years where § 12.32(a) says 5,
and a fine of $100,000, twice the possession figure. -/
theorem delivery_b6_changes_minimum_and_fine :
    (Delivery.punishment .b6).min = .years 10 ∧
    (Delivery.punishment .b6).min ≠ minConfinement .first ∧
    (Delivery.punishment .b6).max = maxConfinement .first ∧
    (Delivery.punishment .b6).fine = 10 * maxFine .first ∧
    (Delivery.punishment .b6).fine = 2 * (Possession.punishment .b6).fine := by decide

/-- Under § 481.120, "a felony of the first degree" is two punishments:
(b)(5) and (b)(6) name the same grade and different ranges. The grade alone
does not say which. -/
theorem delivery_first_degree_has_two_ranges :
    Delivery.grade .b5 = Delivery.grade .b6 ∧
    Delivery.punishment .b5 ≠ Delivery.punishment .b6 := by decide

/-- In both sections (b)(6) is the only subdivision whose punishment is not
simply that of its grade. -/
theorem only_b6_departs_from_chapter_12 (s : Sub) :
    (Possession.punishment s = ordinary (Possession.grade s) ↔ s ≠ .b6) ∧
    (Delivery.punishment s = ordinary (Delivery.grade s) ↔ s ≠ .b6) := by
  cases s <;> decide

/-! ### The defense of § 481.121(c) -/

/-- The defense reaches exactly the misdemeanor subdivisions of § 481.121(b). -/
theorem defense_reaches_exactly_the_misdemeanors (s : Sub) :
    Possession.cReach s = (Possession.grade s).isMisdemeanor := by
  cases s <;> decide

/-- **The defense stops at four ounces.** Whatever the emergency, it is not
available for more. -/
theorem defense_stops_at_four_ounces (w : Weight) (e : Emergency)
    (h : Possession.defense (Possession.sub w) e = true) : w ≤ oz 4 := by
  have hr : Possession.cReach (Possession.sub w) = true := by
    simp [Possession.defense, Possession.c] at h
    exact h.1.1
  unfold Possession.sub at hr
  repeat' split at hr
  all_goals simp [Possession.cReach] at hr
  all_goals simp_all [Weight.le_def, oz]
  all_goals omega

/-! ### Worked cases -/

-- Exactly two ounces is Class B; a hundredth of an ounce more is Class A.
example : Possession.grade (Possession.sub (oz 2)) = .classB ∧
    Possession.grade (Possession.sub ⟨201, 100⟩) = .classA := by decide
-- Five pounds one ounce: third degree to possess, second degree to deliver.
example : Possession.grade (Possession.sub (oz 81)) = .third ∧
    Delivery.grade (Delivery.sub (oz 81) false) = .second := by decide
-- A quarter ounce handed over: Class B as a gift, Class A if paid for.
example : Delivery.grade (Delivery.sub quarterOz false) = .classB ∧
    Delivery.grade (Delivery.sub quarterOz true) = .classA := by decide
-- 2,000 pounds exactly is still (b)(5); one ounce more is (b)(6).
example : Delivery.sub (lb 2000) true = .b5 ∧ Delivery.sub (oz 32001) true = .b6 := by decide
-- Three ounces, the caller stayed and cooperated: the defense is available,
-- unless the caller was also committing an offense (d)(1)(B) does not except.
example : Possession.defense (Possession.sub (oz 3))
    { firstToRequestForAnother := true, duringOngoingEmergency := true,
      remainedOnScene := true, cooperated := true } = true := by decide
example : Possession.defense (Possession.sub (oz 3))
    { firstToRequestForAnother := true, duringOngoingEmergency := true,
      remainedOnScene := true, cooperated := true, otherOffenseNotExcepted := true } = false := by
  decide
-- (c)(2) asks less than (c)(1): a victim who left the scene has the defense,
-- a caller who left does not.
example : Possession.defense .b1
    { victimForWhomHelpRequested := true, duringOngoingEmergency := true } = true ∧
    Possession.defense .b1 { firstToRequestForAnother := true, duringOngoingEmergency := true,
                             cooperated := true } = false := by decide

namespace CaseLaw

/-- `lb`, and through it every threshold above one-fourth ounce in both sections. -/
def poundIsSixteenOunces : OpenQuestion where
  sections := [(.HS, "481.120"), (.HS, "481.121")]
  question := "Chapter 481 uses \"pound\" in §§ 481.120(b)(3)–(6) and 481.121(b)(3)–(6) \
    alongside \"ounce\" without defining either. Is a pound 16 ounces (avoirdupois), \
    so that, e.g., 481.121(b)(3)'s \"five pounds\" is 80 ounces?"
  assumed := "Yes: the avoirdupois pound of 16 ounces (`lb n = 16 * n` ounces)."

def poundIsSixteenOunces_statute : StatuteAnswer poundIsSixteenOunces where
  citation := "Tex. Gov't Code § 311.011(a); Tex. Health & Safety Code §§ 481.120(b), 481.121(b)"
  code := .GV
  sect := "311.011"
  words := "Words and phrases shall be read in context and construed according to the rules of grammar \
    and common usage."
  holding := "Yes, 16 ounces. Chapter 311 applies to the Health and Safety Code (HSC § 1.002). In common \
    usage, a pound of goods weighed in pounds and ounces is the avoirdupois pound of 16 \
    ounces, so 'five pounds' is 80 ounces."
  changed := false

end CaseLaw

end TxLaw.Rules.HS.MarihuanaGrading
