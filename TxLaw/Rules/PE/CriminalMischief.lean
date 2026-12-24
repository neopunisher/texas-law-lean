import TxLaw.Rules.Core

/-!
# Penal Code § 28.03: criminal mischief, and how it is graded

From the official text, current through 2025 (§ 28.03 carries three 2025
amendments).

**Modelled.** § 28.03(a): the three ways of committing the offense, with the
exception in (k). (b)(1)–(7): the pecuniary-loss ladder and the special
grades keyed to the kind of property or harm. (e): aggregation, as a sum.
(f) and (h): the state jail grade for places of worship, burial, monuments,
community centers and schools, which (b) yields to ("Except as provided by
Subsections (f) and (h)"). (i), (j), (l): the grades that apply
"Notwithstanding Subsection (b)". § 28.06(d): the deemed loss.
The 2025 transition: (b)(6)(B), the exception for it in (b)(4)(B), and (l) apply
only to an offense committed on or after 1 September 2025 (`acts2025Apply`).

**Stated as theorems, not settled quietly.** Subdivisions of (b) give two
grades for one set of facts (`b1B_meets_b2`, `regardless_of_amount_meets_a_band`,
`no_ceiling_specials_meet_higher_bands`); `bGrade` takes the highest, a
recorded choice. Other overlaps the text settles itself: (b)(4)(B) yields to
(b)(6)(B) (`b4B_yields_to_b6B`); (b) yields to (f) and (h) and to (i), (j),
(l). Following those words gives two anomalies, stated as theorems: a
habitation that is also a place of worship is graded lower than any other
habitation (`f_can_lower_a_grade`), and (l), which unlike (j) has no ceiling,
makes a $500,000 loss third degree (`l_has_no_ceiling`). `gradeLiteral`
follows the words; `gradeHighest` departs from them and is given only as the
reading that avoids those anomalies (`literal_le_highest`).

**Not modelled.** What the facts mean: "habitation" (§ 28.01(1)), "firearm"
(§ 46.01), "critical infrastructure facility" (§ 31.01), the services named in
(d), and the amount of loss itself (§ 28.06(a)–(c), (e)) are taken as given.
(c), the metering presumption, which goes to proof of tampering, not to grade.
§ 28.10; § 28.09, a separate offense; § 12.35(c); enhancement for prior
convictions. Older texts: `committed` undoes only the two 2025 changes above;
the thresholds and subdivisions of earlier amendments are not dated here. This is
a reading aid, not legal advice.

**Increases not computed here.** § 12.47 (bias) and § 12.501 (retaliation
against a public servant) can raise these grades. For an offense on or after
February 6, 2024, apply `TxLaw.Rules.PE.PunishmentIncreases.punishment` to the
grade.
-/

namespace TxLaw.Rules.PE.CriminalMischief

/-! ## 1. Types -/

/-- What the actor did to the property, under the three paragraphs of (a). -/
inductive Act where
  /-- (a)(1): "damages or destroys" -/ | damaged
  /-- (a)(2): "tampers with" -/ | tampered
  /-- (a)(3): "makes markings, including inscriptions, slogans, drawings, or paintings" -/ | marked
  deriving DecidableEq, Repr

/-- The facts § 28.03 asks about. -/
structure Facts where
  /-- The amount of pecuniary loss, in cents, as § 28.06 measures it, after
  aggregation under (e) if any. (b) throughout, (f), (h), (j)(2) -/
  loss : Nat := 0
  /-- What was done to the property. (a)(1)–(3); see `damagedOrDestroyed`. -/
  act : Act := .damaged
  /-- The owner's effective consent. (a), opening words -/
  ownerConsented : Bool := false
  /-- The actor acted "intentionally or knowingly". (a)(1)–(3) -/
  intentionalOrKnowing : Bool := true
  /-- Substantial inconvenience "to the owner or a third person". (a)(2) -/
  inconvenienceOwnerOrThird : Bool := false
  /-- Substantial inconvenience "to others". (b)(1)(B). Kept apart from
  `inconvenienceOwnerOrThird` because the text uses different words; whether
  inconvenience to the owner alone is "to others" the text does not say, so
  the user answers each. -/
  inconvenienceToOthers : Bool := false
  /-- Impairment or interruption of, or diversion of, any public water supply. (b)(3)(B) -/
  waterImpairedOrDiverted : Bool := false
  /-- The property damaged or destroyed is a habitation (§ 28.01(1)). (b)(4)(B), (b)(6)(B)(i) -/
  habitation : Bool := false
  /-- The damage or destruction was caused by a firearm or explosive weapon. (b)(4)(B), (g)(1)–(2) -/
  firearmOrExplosive : Bool := false
  /-- A fence used for the production or containment of the animals in (b)(4)(C)(i)–(ii). -/
  livestockFence : Bool := false
  /-- Impairment or interruption of flood control property, a dam, public
  communications, transportation, gas supply, or other public service. (b)(4)(D)(i) -/
  publicServiceImpaired : Bool := false
  /-- Diversion of public communications or public gas supply. (b)(4)(D)(ii) -/
  commsOrGasDiverted : Bool := false
  /-- A motor vehicle harmed during the removal or attempted removal of a
  catalytic converter. (b)(4)(E) -/
  catalyticConverterRemoval : Bool := false
  /-- The actor caused the death of cattle, bison or a horse. (b)(5)(B) -/
  killedCattleBisonHorse : Bool := false
  /-- Impairment or interruption of access to an automated teller machine. (b)(5)(C) -/
  atmAccessImpaired : Bool := false
  /-- Impairment or interruption of property used for public power supply. (b)(5)(D)(i) -/
  powerImpaired : Bool := false
  /-- Diversion of any public power supply. (b)(5)(D)(ii) -/
  powerDiverted : Bool := false
  /-- Shown on the trial: committed in the course of an offense under § 30.05. (b)(6)(B)(ii) -/
  trespassShown : Bool := false
  /-- A place of worship or human burial, a public monument, or a community
  center providing medical, social, or educational programs. (f) -/
  worshipBurialMonumentCenter : Bool := false
  /-- A public or private elementary or secondary school, or an institution of
  higher education. (h) -/
  school : Bool := false
  /-- Livestock damaged by introducing bovine spongiform encephalopathy or a
  listed disease. (i) -/
  livestockDisease : Bool := false
  /-- Transportation communications equipment or device ((g)(7)–(8)). (j)(1) -/
  transportationComms : Bool := false
  /-- A copper or brass component of a critical infrastructure facility, or
  equipment or wires appurtenant to one or on which it depends. (l)(1) -/
  criticalInfraCopper : Bool := false
  /-- The damage caused impairment or interruption of the facility, equipment
  or wires. (l)(2) -/
  criticalInfraImpaired : Bool := false
  /-- Cattle, bison or a horse killed in the course of military duty or
  regular agricultural labor. (k)(1)–(2) -/
  killedInDutyOrAgLabor : Bool := false
  /-- The day the offense was committed. An offense is committed before
  1 September 2025 "if any element of the offense occurred before that date"
  (S.B. 1333, § 4; S.B. 1646, § 3.03), so give the day of the earliest element.
  Left unsaid, the current text applies. Read by (b)(4)(B), (b)(6)(B) and (l). -/
  committed : Day := date 2025 9 1
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- S.B. 1333 (89th Leg.), §§ 4–5, and S.B. 1646 (89th Leg.), § 3.03: their
changes to § 28.03 apply "only to an offense committed on or after"
1 September 2025, and the former law governs an earlier one. S.B. 1646 took
effect on 30 May 2025, but § 3.03 still starts its Penal Code changes on
1 September. -/
def acts2025Apply (f : Facts) : Bool := date 2025 9 1 ≤ f.committed

/-- "Damage or destruction", as (b)(4)(B), (b)(6)(B), (f), (h), (i) and (l)
use it. **A choice:** only `act = .damaged` counts. Markings under (a)(3) and
tampering under (a)(2) are treated as never being "damage", though markings
can harm property and § 28.06(b) measures a damaged item's loss as a repair
cost. The text does not say whether markings that damage property count; on
this encoding graffiti on a church is graded by (b), not (f)
(`f_raises_but_not_for_graffiti`). -/
def damagedOrDestroyed (f : Facts) : Bool := f.act == .damaged

/-- (a), opening words: "without the effective consent of the owner", and
"intentionally or knowingly" in each paragraph. -/
def culpable (f : Facts) : Bool := !f.ownerConsented && f.intentionalOrKnowing

/-- (a)(1): "damages or destroys the tangible property of the owner" -/
def a1 (f : Facts) : Bool := culpable f && f.act == .damaged

/-- (a)(2): "tampers with ... and causes pecuniary loss or substantial
inconvenience to the owner or a third person" -/
def a2 (f : Facts) : Bool :=
  culpable f && f.act == .tampered && (0 < f.loss || f.inconvenienceOwnerOrThird)

/-- (a)(3): "makes markings ... on the tangible property of the owner" -/
def a3 (f : Facts) : Bool := culpable f && f.act == .marked

/-- (k): "Subsection (a)(1) or (2) does not apply" to cattle, bison or a horse
killed in the course of military duty or regular agricultural labor. -/
def k (f : Facts) : Bool := f.killedInDutyOrAgLabor

/-- An offense under (a), with (k) taking out (a)(1) and (a)(2) only. -/
def offense (f : Facts) : Bool := ((a1 f || a2 f) && !k f) || a3 f

/-- (b)(1)(A): "the amount of pecuniary loss is less than $100" -/
def b1A (f : Facts) : Bool := f.loss < 100_00

/-- (b)(3)(A): "$750 or more but less than $2,500" -/
def b3A (f : Facts) : Bool := 750_00 ≤ f.loss && f.loss < 2_500_00

/-- (b)(3)(B): impairment, interruption or diversion of "any public water
supply, regardless of the amount of the pecuniary loss" -/
def b3B (f : Facts) : Bool := f.waterImpairedOrDiverted

/-- (b)(1)(B): "except as provided in Subdivision (3)(A) or (3)(B), it causes
substantial inconvenience to others" -/
def b1B (f : Facts) : Bool := f.inconvenienceToOthers && !b3A f && !b3B f

/-- (b)(2): "$100 or more but less than $750" -/
def b2 (f : Facts) : Bool := 100_00 ≤ f.loss && f.loss < 750_00

/-- (b)(4)(A): "$2,500 or more but less than $30,000" -/
def b4A (f : Facts) : Bool := 2_500_00 ≤ f.loss && f.loss < 30_000_00

/-- (b)(6)(B): "$1,000 or more but less than $300,000, if (i) the property
damaged or destroyed is a habitation; and (ii)" trespass is shown. Added by S.B. 1333, so not for
an offense before 1 September 2025. -/
def b6B (f : Facts) : Bool :=
  acts2025Apply f && 1_000_00 ≤ f.loss && f.loss < 300_000_00
    && f.habitation && damagedOrDestroyed f && f.trespassShown

/-- (b)(4)(B): "except as provided in Subdivision (6)(B), less than $2,500, if
the property damaged or destroyed is a habitation and if the damage or
destruction is caused by a firearm or explosive weapon". S.B. 1333 added the
exception; before 1 September 2025 there was none, and `b6B` is false then. -/
def b4B (f : Facts) : Bool :=
  !b6B f && f.loss < 2_500_00 && f.habitation && damagedOrDestroyed f && f.firearmOrExplosive

/-- (b)(4)(C): "less than $2,500, if the property was a fence" for livestock or game animals -/
def b4C (f : Facts) : Bool := f.loss < 2_500_00 && f.livestockFence

/-- (b)(4)(D): "less than $30,000 and the actor" impairs a public service or
diverts public communications or gas. A public water supply is treated as
outside "other public service" in (D)(i): (d) defines "public water supply"
as a term apart from "other public service", and (b)(3)(B) deals with water
on its own. So `waterImpairedOrDiverted` does not feed this clause. -/
def b4D (f : Facts) : Bool :=
  f.loss < 30_000_00 && (f.publicServiceImpaired || f.commsOrGasDiverted)

/-- (b)(4)(E): "less than $30,000, if the property is a motor vehicle that is
damaged, destroyed, or tampered with" in removing a catalytic converter.
**A choice:** markings under (a)(3) are treated as neither damage nor
tampering, so a vehicle only marked is outside (E); the text does not say
whether markings that damage the vehicle count. -/
def b4E (f : Facts) : Bool :=
  f.loss < 30_000_00 && f.catalyticConverterRemoval && f.act != .marked

/-- (b)(5)(A): "$30,000 or more but less than $150,000" -/
def b5A (f : Facts) : Bool := 30_000_00 ≤ f.loss && f.loss < 150_000_00

/-- (b)(5)(B): "causes the death of one or more head of cattle or bison or one
or more horses". No condition on the amount of loss. -/
def b5B (f : Facts) : Bool := f.killedCattleBisonHorse

/-- (b)(5)(C): impairs access to an automated teller machine, "regardless of
the amount of the pecuniary loss" -/
def b5C (f : Facts) : Bool := f.atmAccessImpaired

/-- (b)(5)(D): "less than $150,000 and the actor" impairs or diverts public power supply -/
def b5D (f : Facts) : Bool := f.loss < 150_000_00 && (f.powerImpaired || f.powerDiverted)

/-- (b)(6)(A): "$150,000 or more but less than $300,000" -/
def b6A (f : Facts) : Bool := 150_000_00 ≤ f.loss && f.loss < 300_000_00

/-- (b)(7): "$300,000 or more" -/
def b7 (f : Facts) : Bool := 300_000_00 ≤ f.loss

/-- (b), read on its own: grade `g` if a subdivision for `g` is met. -/
def bApplies (f : Facts) : Grade → Bool
  | .classC => b1A f || b1B f
  | .classB => b2 f
  | .classA => b3A f || b3B f
  | .stateJail => b4A f || b4B f || b4C f || b4D f || b4E f
  | .third => b5A f || b5B f || b5C f || b5D f
  | .second => b6A f || b6B f
  | .first => b7 f
  | .capital => false

/-- The grade under (b) alone. **A choice:** when (b) gives more than one grade
(`b1B_meets_b2`, `regardless_of_amount_meets_a_band`), this takes the highest,
as `TxLaw.Rules.Theft.grade` does. That keeps the value bands (b)(5)(A)–(7)
effective when a "regardless of the amount" clause also applies, and makes
(b)(3)(B), (b)(5)(B) and (b)(5)(C) floors that matter only at low losses.
Lenity, or specific-over-general, would point the other way: the
property-specific clause would govern and could lower the grade. -/
def bGrade (f : Facts) : Grade :=
  if bApplies f .first then .first
  else if bApplies f .second then .second
  else if bApplies f .third then .third
  else if bApplies f .stateJail then .stateJail
  else if bApplies f .classA then .classA
  else if bApplies f .classB then .classB
  else .classC

/-- (f): "a state jail felony if the damage or destruction is inflicted on" a
place of worship or burial, monument or community center "and the amount of
the pecuniary loss ... is $750 or more but less than $30,000" -/
def fSub (f : Facts) : Bool :=
  f.worshipBurialMonumentCenter && damagedOrDestroyed f
    && 750_00 ≤ f.loss && f.loss < 30_000_00

/-- (h): the same, for "a public or private elementary school, secondary
school, or institution of higher education" -/
def hSub (f : Facts) : Bool :=
  f.school && damagedOrDestroyed f && 750_00 ≤ f.loss && f.loss < 30_000_00

/-- (i): "Notwithstanding Subsection (b) ... a felony of the first degree if
the property is livestock and the damage is caused by introducing" a listed disease -/
def i (f : Facts) : Bool := f.livestockDisease && damagedOrDestroyed f

/-- (j): "Notwithstanding Subsection (b) ... a felony of the third degree if"
the property "damaged, destroyed, or tampered with" is transportation
communications equipment or a device "and (2) the amount of the pecuniary loss
... is less than $150,000". **A choice:** as in `b4E`, markings under (a)(3)
are treated as neither damage nor tampering, so a signal only marked is
outside (j); the text does not say whether markings that damage it count. -/
def j (f : Facts) : Bool :=
  f.transportationComms && f.act != .marked && f.loss < 150_000_00

/-- (l): "Notwithstanding Subsection (b) ... a felony of the third degree if"
a copper or brass component of a critical infrastructure facility is damaged
or destroyed and the facility is impaired. No condition on the amount of loss.
Added by S.B. 1646, so not for an offense before 1 September 2025. -/
def l (f : Facts) : Bool :=
  acts2025Apply f && f.criticalInfraCopper && damagedOrDestroyed f && f.criticalInfraImpaired

/-- Reading 1, the words. (b) applies "Except as provided by Subsections (f)
and (h)", and (i), (j), (l) apply "Notwithstanding Subsection (b)", so where
one of them applies its grade is the grade, higher or lower than (b)'s.
**A choice:** when several of (f), (h), (i), (j), (l) apply, the text does not
rank them; this takes the highest among them. -/
def gradeLiteral (f : Facts) : Grade :=
  if i f then .first
  else if j f || l f then .third
  else if fSub f || hSub f then .stateJail
  else bGrade f

/-- Reading 2: every subsection that applies is a floor, and the highest grade
any of them gives is the grade. This departs from the words "Except as
provided by" in (b) and "Notwithstanding Subsection (b)" in (i), (j), (l),
which make those subsections displace (b). It is offered only as the reading
that avoids the anomalies in `f_can_lower_a_grade` and `l_has_no_ceiling`. -/
def appliesAny (f : Facts) (g : Grade) : Bool :=
  bApplies f g
    || (g == .stateJail && (fSub f || hSub f))
    || (g == .third && (j f || l f))
    || (g == .first && i f)

/-- The grade under reading 2 (see `appliesAny`). -/
def gradeHighest (f : Facts) : Grade :=
  if appliesAny f .first then .first
  else if appliesAny f .second then .second
  else if appliesAny f .third then .third
  else if appliesAny f .stateJail then .stateJail
  else if appliesAny f .classA then .classA
  else if appliesAny f .classB then .classB
  else .classC

/-- The grade from loss alone: the value bands (b)(1)(A), (2), (3)(A), (4)(A),
(5)(A), (6)(A), (7). -/
def band (cents : Nat) : Grade :=
  if cents < 100_00 then .classC
  else if cents < 750_00 then .classB
  else if cents < 2_500_00 then .classA
  else if cents < 30_000_00 then .stateJail
  else if cents < 150_000_00 then .third
  else if cents < 300_000_00 then .second
  else .first

/-- (e): losses from "one scheme or continuing course of conduct ... may be
aggregated in determining the grade of the offense". -/
def aggregate : List Nat → Nat
  | [] => 0
  | x :: xs => x + aggregate xs

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "28.03"), (.PE, "28.01"), (.PE, "28.05"), (.PE, "28.06"), (.PE, "28.09"),
   (.PE, "28.10"), (.PE, "30.05"), (.PE, "31.01"), (.PE, "31.03")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- With nothing special about the property or the harm, exactly one grade of
(b) applies, and it is the value band: the bands leave no gap and do not overlap. -/
theorem value_alone_gives_one_grade (v : Nat) (g : Grade) :
    bApplies { loss := v } g = true ↔ g = band v := by
  cases g <;>
    simp [bApplies, band, b1A, b1B, b2, b3A, b3B, b4A, b4B, b4C, b4D, b4E, b5A, b5B, b5C,
      b5D, b6A, b6B, b7, damagedOrDestroyed] <;>
    (repeat' split) <;> simp_all <;> (try constructor) <;> (try intro) <;> (first | omega | (simp only [Nat.le_eq, Nat.succ_le_iff] at *; omega))

/-- (b) is never silent: some grade of (b) always applies, and `bGrade` is one. -/
theorem b_some_grade (f : Facts) : bApplies f (bGrade f) = true := by
  have hv : b1A f = true ∨ b2 f = true ∨ b3A f = true ∨ b4A f = true ∨ b5A f = true
      ∨ b6A f = true ∨ b7 f = true := by
    simp [b1A, b2, b3A, b4A, b5A, b6A, b7]
    omega
  unfold bGrade
  repeat' split
  all_goals simp_all [bApplies]

/-- `gradeHighest` is at least every grade any subsection gives. -/
theorem highest_is_max (f : Facts) (g : Grade) (h : appliesAny f g = true) :
    g ≤ gradeHighest f := by
  show g.rank ≤ (gradeHighest f).rank
  have hc : g ≠ .capital := by
    intro hg
    subst hg
    simp [appliesAny, bApplies] at h
  unfold gradeHighest
  repeat' split
  all_goals cases g <;> simp_all [Grade.rank]

/-- The literal grade is always a grade some subsection gives. -/
theorem literal_applies (f : Facts) : appliesAny f (gradeLiteral f) = true := by
  have hb := b_some_grade f
  unfold gradeLiteral
  repeat' split
  all_goals simp_all [appliesAny]

/-- The two readings are ordered: following the words never gives a higher
grade than reading every subsection as a floor. -/
theorem literal_le_highest (f : Facts) : gradeLiteral f ≤ gradeHighest f :=
  highest_is_max f _ (literal_applies f)

/-- More loss never means a lower value band. -/
theorem band_monotone (v w : Nat) (h : v ≤ w) : band v ≤ band w := by
  show (band v).rank ≤ (band w).rank
  unfold band
  repeat' split
  all_goals simp [Grade.rank]
  all_goals omega

/-- (e): adding a loss into an aggregate never lowers the band; aggregation
can only help the State. -/
theorem aggregate_never_lowers (xs : List Nat) (x : Nat) (h : x ∈ xs) :
    band x ≤ band (aggregate xs) := by
  apply band_monotone
  induction xs with
  | nil => cases h
  | cons y ys ih =>
    simp only [aggregate]
    cases h with
    | head => omega
    | tail _ h' => have := ih h'; omega

/-- § 28.06(d): a loss that cannot be ascertained "is deemed to be greater than
$750 but less than $2,500", which is a Class A misdemeanor under (b) whatever
figure in that range is taken. -/
theorem deemed_loss_is_class_A (v : Nat) (h₁ : 750_00 < v) (h₂ : v < 2_500_00) :
    bGrade { loss := v } = .classA := by
  have := (value_alone_gives_one_grade v (bGrade { loss := v })).mp (b_some_grade _)
  rw [this]
  unfold band
  repeat' split
  all_goals first | rfl | omega

/-- Every special clause that carries a ceiling on loss stays within the value
bands at or below its own grade: (b)(4)(B)–(E), (f) and (h) never reach a band
above state jail; (b)(5)(D) and (j) never one above third degree; (b)(6)(B)
never one above second. So none of them can lower a grade the value band
gives. Contrast (b)(3)(B), (b)(5)(B), (b)(5)(C) and (l), which have no ceiling. -/
theorem ceilings_keep_within_band (f : Facts) :
    ((b4B f || b4C f || b4D f || b4E f || fSub f || hSub f) = true →
      band f.loss ≤ .stateJail) ∧
    ((b5D f || j f) = true → band f.loss ≤ .third) ∧
    (b6B f = true → band f.loss ≤ .second) := by
  refine ⟨fun h => ?_, fun h => ?_, fun h => ?_⟩ <;>
  · show (band f.loss).rank ≤ _
    simp only [b4B, b4C, b4D, b4E, fSub, hSub, b5D, j, b6B, Bool.or_eq_true,
      Bool.and_eq_true, decide_eq_true_eq] at h
    unfold band
    repeat' split
    all_goals simp [Grade.rank]
    all_goals omega

/-- **(b) gives two grades for one set of facts.** (b)(1)(B) makes substantial
inconvenience to others a Class C misdemeanor "except as provided in
Subdivision (3)(A) or (3)(B)", but not except as provided in (2): tampering
that causes substantial inconvenience to others and a $500 loss is Class C
under (b)(1)(B) and Class B under (b)(2). -/
theorem b1B_meets_b2 :
    ∃ f : Facts, bApplies f .classC = true ∧ bApplies f .classB = true :=
  ⟨{ loss := 500_00, act := .tampered, inconvenienceToOthers := true }, by decide⟩

/-- **(b) gives two grades for one set of facts.** (b)(3)(B) applies to a public
water supply "regardless of the amount of the pecuniary loss": a $50,000 loss
from impairing one is Class A under (b)(3)(B) and third degree under (b)(5)(A).
Compare (b)(4)(D), which for the services it names stops at $30,000. -/
theorem regardless_of_amount_meets_a_band :
    ∃ f : Facts, bApplies f .classA = true ∧ bApplies f .third = true :=
  ⟨{ loss := 50_000_00, waterImpairedOrDiverted := true }, by decide⟩

/-- **(b) gives two grades for one set of facts.** (b)(5)(B) and (b)(5)(C) have
no condition on loss. Killing a herd worth $400,000 is third degree under
(b)(5)(B) and first degree under (b)(7); impairing access to an automated
teller machine with a $200,000 loss is third degree under (b)(5)(C) and second
degree under (b)(6)(A). -/
theorem no_ceiling_specials_meet_higher_bands :
    (∃ f : Facts, f.killedCattleBisonHorse = true ∧
      bApplies f .third = true ∧ bApplies f .first = true) ∧
    (∃ f : Facts, f.atmAccessImpaired = true ∧
      bApplies f .third = true ∧ bApplies f .second = true) :=
  ⟨⟨{ loss := 400_000_00, killedCattleBisonHorse := true }, by decide⟩,
   ⟨{ loss := 200_000_00, atmAccessImpaired := true }, by decide⟩⟩

/-- The text settles one overlap itself. A habitation damaged by a firearm,
with a loss of $1,000 to $2,499, in the course of a criminal trespass, meets
the words of both (b)(4)(B) and (b)(6)(B); (b)(4)(B) says "except as provided
in Subdivision (6)(B)", so it is a second degree felony. Below $1,000 (b)(6)(B)
does not reach it and (b)(4)(B) does. This is for an offense committed on or
after 1 September 2025, the default of `committed`. -/
theorem b4B_yields_to_b6B :
    bGrade { loss := 1_500_00, habitation := true, firearmOrExplosive := true,
             trespassShown := true } = .second ∧
    b4B { loss := 1_500_00, habitation := true, firearmOrExplosive := true,
          trespassShown := true } = false ∧
    bGrade { loss := 999_99, habitation := true, firearmOrExplosive := true,
             trespassShown := true } = .stateJail := by
  decide

/-- (f) raises: $1,000 of damage to a church is a state jail felony, where the
same damage to unlisted property is Class A. Under the choice in
`damagedOrDestroyed`, $1,000 of graffiti on the same church is outside (f) and
is Class A under (b)(3)(A). -/
theorem f_raises_but_not_for_graffiti :
    gradeLiteral { loss := 1_000_00, worshipBurialMonumentCenter := true } = .stateJail ∧
    gradeLiteral { loss := 1_000_00 } = .classA ∧
    gradeLiteral { loss := 1_000_00, act := .marked, worshipBurialMonumentCenter := true }
      = .classA := by
  decide

/-- **Anomaly: following the words, (f) lowers a grade.** § 28.01(1)(B): a
habitation includes "each structure appurtenant to or connected with" it, so a
church joined to a parsonage is both a habitation and a place of worship.
$5,000 of damage to it in the course of a criminal trespass meets (b)(6)(B),
second degree, and (f), state jail. The text resolves the overlap: (b) applies
only "Except as provided by Subsections (f) and (h)", so (f) governs and the
grade is a state jail felony. The result is an anomaly, not a gap: the same
damage is graded lower because the habitation is also a place of worship.
Only `gradeHighest`, which departs from the words, gives second degree. -/
theorem f_can_lower_a_grade :
    ∃ f : Facts, bGrade f = .second ∧ gradeLiteral f = .stateJail ∧ gradeHighest f = .second :=
  ⟨{ loss := 5_000_00, habitation := true, trespassShown := true,
     worshipBurialMonumentCenter := true }, by decide⟩

/-- **Anomaly: (l) has no ceiling.** Unlike (j), (l) sets no limit on loss, and
it applies "Notwithstanding Subsection (b)". On those words, destroying
$500,000 of copper components of a critical infrastructure facility,
impairing it, is a third degree felony, though (b)(7) makes a $500,000 loss of
any other property first degree. Only `gradeHighest`, which departs from the
words, gives first degree. -/
theorem l_has_no_ceiling :
    ∃ f : Facts, bGrade f = .first ∧ gradeLiteral f = .third ∧ gradeHighest f = .first :=
  ⟨{ loss := 500_000_00, criticalInfraCopper := true, criticalInfraImpaired := true },
   by decide⟩

/-- (f) and (h) can both apply (a church school is a place of worship and an
elementary school), but they give the same grade, so the overlap is harmless. -/
example : fSub { loss := 3_000_00, worshipBurialMonumentCenter := true, school := true } = true ∧
    hSub { loss := 3_000_00, worshipBurialMonumentCenter := true, school := true } = true ∧
    gradeLiteral { loss := 3_000_00, worshipBurialMonumentCenter := true, school := true }
      = gradeHighest { loss := 3_000_00, worshipBurialMonumentCenter := true, school := true } := by
  decide

/-! ### Worked cases -/

-- A traffic signal tampered with, $200: third degree under (j).
example : gradeLiteral { loss := 200_00, act := .tampered, transportationComms := true }
    = .third := by decide
-- Cattle infected with a listed disease: first degree under (i).
example : gradeLiteral { loss := 10_00, livestockDisease := true } = .first := by decide
-- (k) takes out (a)(1) for a horse killed in regular agricultural labor, but not (a)(3);
-- (a)(2) needs a loss or substantial inconvenience.
example : offense { killedInDutyOrAgLabor := true } = false ∧
    offense { act := .marked, killedInDutyOrAgLabor := true } = true ∧
    offense { act := .tampered } = false ∧ offense { act := .tampered, loss := 1 } = true := by
  decide

-- A habitation, $5,000, trespass shown: second degree from 1 September 2025; the day
-- before, (b)(6)(B) did not exist and it is a state jail felony under (b)(4)(A).
private def trespassAtHome (d : Day) : Facts :=
  { loss := 5_000_00, habitation := true, trespassShown := true, committed := d }
#guard gradeLiteral (trespassAtHome (date 2025 9 1)) = .second
#guard gradeLiteral (trespassAtHome (date 2025 8 31)) = .stateJail
-- The same with a firearm and $1,500, on 1 August 2025: (b)(4)(B) had no exception.
private def shotAtHome : Facts :=
  { loss := 1_500_00, habitation := true, firearmOrExplosive := true, trespassShown := true,
    committed := date 2025 8 1 }
#guard b4B shotAtHome && gradeLiteral shotAtHome = .stateJail
-- Copper of a critical infrastructure facility on 15 June 2025, before (l): a $500 loss
-- is Class B under (b)(2), and a $200,000 loss second degree under (b)(6) as it then
-- read (S.B. 1333 made those words (b)(6)(A)).
private def copperInJune (cents : Cents) : Facts :=
  { loss := cents, criticalInfraCopper := true, criticalInfraImpaired := true,
    committed := date 2025 6 15 }
#guard gradeLiteral (copperInJune 500_00) = .classB
#guard gradeLiteral (copperInJune 200_000_00) = .second

/-! ### Questions the text leaves open, or settles with an odd result

Written down, not decided. See `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- (b) gives two grades for one set of facts (`b1B_meets_b2` and others). -/
def whichGradeOfBGoverns : OpenQuestion where
  sections := [(.PE, "28.03")]
  question := "When subdivisions of § 28.03(b) give different grades for the same facts \
    (for example (b)(3)(B) 'regardless of the amount' and (b)(5)(A) by amount), which governs?"
  assumed := "The highest grade (b) gives (`bGrade`)."

/-- (f) and (h) against (b) (`f_can_lower_a_grade`). -/
def doFAndHDisplaceB : OpenQuestion where
  sections := [(.PE, "28.03"), (.PE, "28.01")]
  question := "§ 28.03(b) applies 'Except as provided by Subsections (f) and (h)', so on the \
    words (f) or (h) displaces a higher grade under (b), such as (b)(6)(B) for a habitation \
    that is also a place of worship. Would a court follow the words despite the anomaly?"
  assumed := "Yes, the words govern (`gradeLiteral`). `gradeHighest` departs from them and \
    is computed only as the reading that avoids the anomaly."

/-- (l) against (b)(6)(A) and (b)(7) (`l_has_no_ceiling`). -/
def doesLCapTheGrade : OpenQuestion where
  sections := [(.PE, "28.03")]
  question := "§ 28.03(l), which has no limit on loss, applies 'Notwithstanding Subsection (b)', \
    so on the words an offense under it with a loss of $150,000 or more is third degree. \
    Would a court follow the words despite the anomaly?"
  assumed := "Yes, the words govern (`gradeLiteral`). `gradeHighest` departs from them and \
    is computed only as the reading that avoids the anomaly."

/-- `damagedOrDestroyed`, `b4E` and `j` (`f_raises_but_not_for_graffiti`). -/
def doMarkingsCountAsDamage : OpenQuestion where
  sections := [(.PE, "28.03"), (.PE, "28.06")]
  question := "Do markings under § 28.03(a)(3) that harm the property count as 'damage or \
    destruction' in (b)(4)(B), (b)(6)(B), (f), (h), (i) and (l), or as property 'damaged, \
    destroyed, or tampered with' in (b)(4)(E) and (j)?"
  assumed := "No: only an act under (a)(1) is damage, and markings are neither damage nor \
    tampering (`damagedOrDestroyed`, `b4E`, `j`), so graffiti on a place of worship is graded \
    by (b), not (f)."

/-- `gradeLiteral`, when more than one of (f), (h), (i), (j), (l) applies. -/
def whichSpecialSubsectionGoverns : OpenQuestion where
  sections := [(.PE, "28.03")]
  question := "When more than one of § 28.03(f), (h), (i), (j) and (l) applies to the same \
    offense (for example (f) for a place of worship and (j) for transportation communications \
    equipment), which grade governs? The text ranks each only against (b)."
  assumed := "The highest grade among them (`gradeLiteral`)."

/-- `b4D`: whether water feeds (b)(4)(D)(i). -/
def isWaterOtherPublicService : OpenQuestion where
  sections := [(.PE, "28.03")]
  question := "Is a public water supply an 'other public service' under § 28.03(b)(4)(D)(i), \
    given that (d) defines 'public water supply' as a separate term and (b)(3)(B) deals with \
    impairing water on its own?"
  assumed := "No: impairing a public water supply is graded by (b)(3)(B) and the value bands, \
    not (b)(4)(D)(i) (`b4D`)."

theorem whichGradeOfBGoverns_settled : Settled whichGradeOfBGoverns := sorry
theorem doFAndHDisplaceB_settled : Settled doFAndHDisplaceB := sorry
theorem doesLCapTheGrade_settled : Settled doesLCapTheGrade := sorry
theorem doMarkingsCountAsDamage_settled : Settled doMarkingsCountAsDamage := sorry
theorem whichSpecialSubsectionGoverns_settled : Settled whichSpecialSubsectionGoverns := sorry
theorem isWaterOtherPublicService_settled : Settled isWaterOtherPublicService := sorry

end CaseLaw

end TxLaw.Rules.PE.CriminalMischief
