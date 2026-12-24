import TxLaw.Rules.Core

/-!
# Human Resources Code § 33.011: SNAP EBT card fraud, the $200 line, and aggregation

From the official text, current through 2025. The section has subsections
(a), (b), (d), (e), (f) and (g); there is no (c).

**Modelled.** (a): knowingly using, altering or transferring a SNAP electronic
benefit transfer card "in any manner not authorized by law" is a Class A
misdemeanor if the card's value is less than $200 and a third degree felony at
$200 or more. (b): the three ways of committing the (b) offense (possessing a
card without authority, redeeming benefits without authority, redeeming them
for unauthorized purposes) and the same two grades, measured by "the value of
the ... card possessed, or the program benefits redeemed". (f): the value of a
card is "the cash or exchange value obtained in violation of this section".
(d): values obtained in violation of the section under one scheme or continuing
course of conduct "may be considered as one offense and the values aggregated".

**Choices, stated as theorems and recorded in `CaseLaw`.** (f) fixes the value
of a *card*, but says nothing of the value of "program benefits redeemed" in
(b). This file reads that as the face amount redeemed, and then a redemption
can grade differently from the value obtained (`redeemed_measure_matters`); if
the possession and redemption prongs are charged as one (b) offense, the two
measures can then point to different grades
(`b_prongs_diverge_under_face_reading`); and (d), which aggregates values
obtained, can grade lower than one redemption alone
(`aggregation_below_face_redemption`). This file also does not count the
balance of a card that was itself obtained unlawfully as "exchange value
obtained" (`card_balance_reading_matters`).

**Not modelled.** What use, possession or redemption is "authorized by law"
(taken as a yes/no fact); the culpable mental state "knowingly" (taken as met);
whether two events form "one scheme or continuing course of conduct" (taken as
given when a list is aggregated); (e), the commission's contracts with
commissioners courts, which is not a rule of conduct; (g), which only makes
"benefits" include EBT cards; enhancements under Penal Code ch. 12, subch. D.
This is a reading aid, not legal advice.

Money is in cents: `200_00` is $200.
-/

namespace TxLaw.Rules.HR.SnapBenefitFraud

/-! ## 1. Types -/

/-- One episode of conduct with a SNAP EBT card or SNAP benefits. Every
conduct `Bool` is "the person knowingly did this, without authority of law". -/
structure Conduct where
  /-- (a): "knowingly uses, alters, or transfers a ... card in any manner not
  authorized by law". -/
  usesAltersTransfers : Bool := false
  /-- (b), first prong: "knowingly possesses a ... card when not authorized by
  law to possess the card". -/
  possessesCard : Bool := false
  /-- (b), second prong: "knowingly redeems ... benefits when not authorized by
  law to redeem them". -/
  redeemsWithoutAuthority : Bool := false
  /-- (b), third prong: "knowingly redeems ... benefits for purposes not
  authorized by law". -/
  redeemsForUnauthorizedPurpose : Bool := false
  /-- (f): "the cash or exchange value obtained in violation of this section",
  in cents, not counting the card's own balance (see `f`). -/
  obtained : Nat := 0
  /-- (b): the amount of program benefits redeemed, in cents (their face
  amount). Used only by the redemption prongs. -/
  benefitsRedeemed : Nat := 0
  /-- (d), (f): the card itself was "obtained in violation of this section". -/
  cardObtainedInViolation : Bool := false
  /-- (d): the card's balance, in cents ("cards of various values"). -/
  cardBalance : Nat := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- The two-band scale both (a) and (b) use: "a Class A misdemeanor if the
value ... is less than $200 and a felony of the third degree if the value is
$200 or more". -/
def valueGrade (v : Nat) : Grade :=
  if v < 200_00 then .classA else .third

/-- (f): "the value of a supplemental nutrition assistance program electronic
benefit transfer card is the cash or exchange value obtained in violation of
this section". **A choice:** the balance of a card that was itself obtained in
violation is not counted as "exchange value obtained"; only what was obtained
with or for the card is. (d)'s "cards of various values ... obtained in
violation" suggests the other reading (`fWithBalance`). See
`card_balance_reading_matters` and `CaseLaw.unlawfulCardBalance`. -/
def f (c : Conduct) : Nat := c.obtained

/-- (f), the other reading, kept only to state the question: an unlawfully
obtained card is worth its balance on top of anything obtained with it. -/
def fWithBalance (c : Conduct) : Nat :=
  c.obtained + (if c.cardObtainedInViolation then c.cardBalance else 0)

/-- (a): an offense is committed. -/
def a (c : Conduct) : Bool := c.usesAltersTransfers

/-- (a), first grade: "a Class A misdemeanor if the value of the ... card is
less than $200". -/
def aClassA (c : Conduct) : Bool := a c && f c < 200_00

/-- (a), second grade: "a felony of the third degree if the value is $200 or more". -/
def aThird (c : Conduct) : Bool := a c && 200_00 ≤ f c

/-- (b): one of the two redemption prongs. -/
def bRedeems (c : Conduct) : Bool :=
  c.redeemsWithoutAuthority || c.redeemsForUnauthorizedPurpose

/-- (b): an offense is committed, by any of its three prongs. -/
def b (c : Conduct) : Bool := c.possessesCard || bRedeems c

/-- (b), the measure for the possession prong: "the value of the ... card
possessed", which (f) fixes as the value obtained. -/
def bPossessedValue (c : Conduct) : Nat := f c

/-- (b), the measure for the redemption prongs: "the program benefits
redeemed". **A choice:** (f) defines only the value of a *card*, so this is
read as the face amount of benefits redeemed, not the value obtained for them.
(d), (f) and (g) point the other way. See `redeemed_measure_matters` and
`CaseLaw.redeemedBenefitsValue`. -/
def bRedeemedValue (c : Conduct) : Nat := c.benefitsRedeemed

/-- (b), first grade: "a Class A misdemeanor if the value of the ... card
possessed, or the program benefits redeemed, is less than $200". -/
def bClassA (c : Conduct) : Bool :=
  (c.possessesCard && bPossessedValue c < 200_00)
    || (bRedeems c && bRedeemedValue c < 200_00)

/-- (b), second grade: "a felony of the third degree if the value of the ...
card possessed, or the program benefits redeemed, is $200 or more". -/
def bThird (c : Conduct) : Bool :=
  (c.possessesCard && 200_00 ≤ bPossessedValue c)
    || (bRedeems c && 200_00 ≤ bRedeemedValue c)

/-- The higher of two optional grades. -/
def higher : Option Grade → Option Grade → Option Grade
  | none, y => y
  | some x, none => some x
  | some x, some y => if y ≤ x then some x else some y

/-- The grade of an (a) offense, or `none` if there is none. -/
def aGrade (c : Conduct) : Option Grade :=
  if aThird c then some .third else if aClassA c then some .classA else none

/-- The grade of a (b) offense, or `none` if there is none. **A choice:** when
the possession prong and a redemption prong are charged as one offense and
their measures fall on opposite sides of $200 (possible only under the reading
in `bRedeemedValue`; see `b_prongs_diverge_under_face_reading`), this takes the
higher. Charged as separate offenses, each prong has one grade
(`b_one_prong_one_grade`). See `CaseLaw.whichMeasureGoverns`. -/
def bGrade (c : Conduct) : Option Grade :=
  if bThird c then some .third else if bClassA c then some .classA else none

/-- The highest grade the State could charge for the conduct, or `none`.
**A choice:** (a) and (b) are distinct offenses, each graded on its own; this
function merges them and reports the higher of the two. -/
def grade (c : Conduct) : Option Grade := higher (aGrade c) (bGrade c)

/-- The conduct violates this section: an offense under (a) or (b). -/
def violation (c : Conduct) : Bool := a c || b c

/-- (d): "the values aggregated". **The values are the (f) values**, "cash,
exchange value, or ... cards ... obtained in violation of this section", added
up. Conduct that violates neither (a) nor (b) adds nothing. -/
def aggregate : List Conduct → Nat
  | [] => 0
  | c :: cs => (if violation c then f c else 0) + aggregate cs

/-- (d): the grade of conduct "considered as one offense" whose values are
aggregated, or `none` if nothing in the list is an offense. The text says the
conduct "may be considered" so, in the passive; it does not say who decides. Because (d) aggregates values *obtained*, it
measures something different from `bRedeemedValue`'s face amount; see
`aggregation_below_face_redemption` and `CaseLaw.redeemedBenefitsValue`. -/
def dGrade (cs : List Conduct) : Option Grade :=
  if cs.any violation then some (valueGrade (aggregate cs)) else none

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.HR, "33.011"), (.PE, "12.21"), (.PE, "12.34")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The line is exactly $200: $199.99 is Class A, $200.00 is third degree. -/
theorem threshold_is_exact (v : Nat) : valueGrade v = .third ↔ 200_00 ≤ v := by
  unfold valueGrade
  split <;> simp <;> omega

/-- More value never means a lower grade. -/
theorem valueGrade_monotone (v w : Nat) (h : v ≤ w) : valueGrade v ≤ valueGrade w := by
  show (valueGrade v).rank ≤ (valueGrade w).rank
  unfold valueGrade
  repeat' split
  all_goals simp [Grade.rank]
  all_goals omega

/-- Under (a), the two bands leave no gap and do not overlap: an (a) offense
gets exactly one grade, the one its value falls in. -/
theorem a_exactly_one_grade (c : Conduct) (h : a c = true) (g : Grade) :
    (g = .classA ∧ aClassA c = true ∨ g = .third ∧ aThird c = true) ↔ g = valueGrade (f c) := by
  simp only [aClassA, aThird, h, Bool.true_and, decide_eq_true_eq, valueGrade]
  constructor
  · rintro (⟨rfl, h1⟩ | ⟨rfl, h1⟩)
    · simp [h1]
    · simp; omega
  · intro hg
    split at hg
    · exact Or.inl ⟨hg, by assumption⟩
    · exact Or.inr ⟨hg, by omega⟩

/-- Under (b), when the person meets only the possession prong, or only the
redemption prongs, the bands give exactly one grade. -/
theorem b_one_prong_one_grade (c : Conduct) (h : b c = true)
    (h1 : (c.possessesCard && bRedeems c) = false) : bClassA c = !bThird c := by
  unfold bClassA bThird
  rcases Nat.lt_or_ge (bPossessedValue c) 200_00 with h2 | h2 <;>
  rcases Nat.lt_or_ge (bRedeemedValue c) 200_00 with h3 | h3 <;>
  cases hp : c.possessesCard <;> cases hr : bRedeems c <;>
    simp_all [b, Nat.not_le.mpr, Nat.not_lt.mpr]

/-- **Under the face-amount reading, the (b) prongs can diverge.** Holding
someone else's card without authority and redeeming $300 of benefits on it
for $150: the possession prong, measured by (f), says Class A; the redemption
prong, measured by face amount (`bRedeemedValue`), says third degree. Measured
by value obtained, both would say Class A. If each prong is charged as its own
offense, each offense has one grade (`b_one_prong_one_grade`). -/
theorem b_prongs_diverge_under_face_reading :
    ∃ c : Conduct, bClassA c = true ∧ bThird c = true ∧
      valueGrade (bPossessedValue c) ≠ valueGrade (bRedeemedValue c) :=
  ⟨{ possessesCard := true, redeemsWithoutAuthority := true,
     benefitsRedeemed := 300_00, obtained := 150_00 }, by decide⟩

theorem higher_isSome (x y : Option Grade) :
    (higher x y).isSome = (x.isSome || y.isSome) := by
  cases x <;> cases y <;> simp [higher]
  split <;> rfl

/-- `higher` returns one of its arguments. -/
theorem higher_is_one (x y : Option Grade) : higher x y = x ∨ higher x y = y := by
  cases x <;> cases y <;> simp [higher]
  rename_i x y
  by_cases h : y ≤ x <;> simp [h]

theorem higher_ge_left (x y : Option Grade) (g : Grade) (h : x = some g) :
    ∃ g', higher x y = some g' ∧ g ≤ g' := by
  subst h
  cases y with
  | none => exact ⟨g, rfl, Nat.le_refl _⟩
  | some y =>
    simp only [higher]
    split
    · exact ⟨g, rfl, Nat.le_refl _⟩
    · rename_i hy
      exact ⟨y, rfl, by
        show g.rank ≤ y.rank
        have : ¬ y.rank ≤ g.rank := hy
        omega⟩

theorem higher_ge_right (x y : Option Grade) (g : Grade) (h : y = some g) :
    ∃ g', higher x y = some g' ∧ g ≤ g' := by
  subst h
  cases x with
  | none => exact ⟨g, rfl, Nat.le_refl _⟩
  | some x =>
    simp only [higher]
    split
    · rename_i hy; exact ⟨x, rfl, hy⟩
    · exact ⟨g, rfl, Nat.le_refl _⟩

/-- Every (a) or (b) offense gets some grade, and nothing else does. -/
theorem graded_iff_offense (c : Conduct) : (grade c).isSome = (a c || b c) := by
  have hA : (aGrade c).isSome = a c := by
    cases h : a c <;> simp [aGrade, aClassA, aThird, h]
    · split <;> simp <;> omega
  have hB : (bGrade c).isSome = b c := by
    cases hp : c.possessesCard <;> cases hr : bRedeems c <;>
      simp [bGrade, bClassA, bThird, b, hp, hr]
    all_goals (repeat' split) <;> simp_all <;> omega
  rw [grade, higher_isSome, hA, hB]

/-- `grade` is one of the grades (a) or (b) gives, and at least as high as
either. -/
theorem grade_is_highest (c : Conduct) :
    (grade c = aGrade c ∨ grade c = bGrade c) ∧
    (∀ g, aGrade c = some g ∨ bGrade c = some g → ∃ g', grade c = some g' ∧ g ≤ g') := by
  refine ⟨higher_is_one _ _, fun g hg => ?_⟩
  rcases hg with h | h
  · exact higher_ge_left _ _ g h
  · exact higher_ge_right _ _ g h

/-- **Whether "benefits redeemed" means face amount or value obtained matters
for every value obtained below $200.** Its value lies in the `CaseLaw`
question, not the proof: for any value obtained under $200, which (f) would
grade Class A, a redemption of $200 face amount with that same value obtained
is a third degree felony under `bRedeemedValue`. -/
theorem redeemed_measure_matters (v : Nat) (hv : v < 200_00) :
    ∃ c : Conduct, c.obtained = v ∧ bRedeems c = true ∧
      bGrade c = some .third ∧ valueGrade (f c) = .classA :=
  ⟨{ redeemsWithoutAuthority := true, benefitsRedeemed := 200_00, obtained := v },
   rfl, rfl, by simp [bGrade, bThird, bRedeems, bRedeemedValue],
   by simp [valueGrade, f, hv]⟩

/-- **Whether an unlawfully obtained card's balance counts matters.** A stolen
card with $500 on it, possessed without authority and never used: under `f`
it is Class A; counting the balance as "exchange value obtained" it would be a
third degree felony. -/
theorem card_balance_reading_matters :
    ∃ c : Conduct, c.cardObtainedInViolation = true ∧
      grade c = some .classA ∧ valueGrade (fWithBalance c) = .third :=
  ⟨{ possessesCard := true, cardObtainedInViolation := true, cardBalance := 500_00 },
   rfl, by decide, by decide⟩

/-- A card not itself obtained in violation (say, one lent by the recipient),
possessed without authority and never used: Class A under either reading of
(f), whatever its balance. -/
theorem idle_lawfully_obtained_card_is_class_A (c : Conduct)
    (hp : c.possessesCard = true) (hr : bRedeems c = false) (ha : a c = false)
    (h0 : c.obtained = 0) (hv : c.cardObtainedInViolation = false) :
    grade c = some .classA ∧ valueGrade (fWithBalance c) = .classA := by
  refine ⟨?_, by simp [valueGrade, fWithBalance, h0, hv]⟩
  simp [grade, higher, aGrade, aClassA, aThird, bGrade, bClassA, bThird,
    bPossessedValue, f, hp, hr, ha, h0]

/-- Each offense's (f) value is at most the total. -/
theorem le_aggregate (c : Conduct) (cs : List Conduct) (h : c ∈ cs)
    (hv : violation c = true) : f c ≤ aggregate cs := by
  induction cs with
  | nil => simp at h
  | cons x xs ih =>
    simp only [aggregate]
    rcases List.mem_cons.mp h with rfl | hm
    · simp [hv]
    · have := ih hm; omega

/-- (d): measured by value obtained, aggregating never lowers the grade below
the (f) value grade of any one offense in the scheme. -/
theorem aggregation_never_lowers (c : Conduct) (cs : List Conduct) (h : c ∈ cs)
    (hv : violation c = true) : ∃ g, dGrade cs = some g ∧ valueGrade (f c) ≤ g := by
  have hany : cs.any violation = true := List.any_eq_true.mpr ⟨c, h, hv⟩
  exact ⟨valueGrade (aggregate cs), by simp [dGrade, hany],
    valueGrade_monotone _ _ (le_aggregate c cs h hv)⟩

/-- (d): adding another event to the scheme never lowers the grade. -/
theorem more_events_never_lower (c : Conduct) (cs : List Conduct) (g : Grade)
    (h : dGrade cs = some g) : ∃ g', dGrade (c :: cs) = some g' ∧ g ≤ g' := by
  unfold dGrade at h
  split at h
  · rename_i hany
    cases h
    refine ⟨valueGrade (aggregate (c :: cs)), ?_,
      valueGrade_monotone _ _ (by simp [aggregate])⟩
    simp [dGrade, List.any_cons, hany]
  · cases h

/-- An event that violates neither (a) nor (b) changes nothing under (d),
whatever value it involved. -/
theorem lawful_event_adds_nothing (c : Conduct) (cs : List Conduct)
    (h : violation c = false) : dGrade (c :: cs) = dGrade cs := by
  simp [dGrade, aggregate, h]

-- $150 obtained by an (a) offense and $100 lawfully: Class A, not third degree.
#guard dGrade [{ usesAltersTransfers := true, obtained := 150_00 }, { obtained := 100_00 }]
    == some .classA
-- No offense, no grade.
#guard dGrade [{ obtained := 500_00 }] == none
#guard dGrade [] == none

/-- (d) **can make a felony out of misdemeanors.** Two sales of a card for
$150 each are each a Class A misdemeanor under (a); aggregated under one
scheme, $300 is a third degree felony. Because (d) says "may", both are
available. -/
theorem two_150s_become_a_felony :
    let c : Conduct := { usesAltersTransfers := true, obtained := 150_00 }
    grade c = some .classA ∧ dGrade [c, c] = some .third := by
  simp [grade, higher, aGrade, aClassA, aThird, bGrade, bClassA, bThird, a, b, f,
    bRedeems, dGrade, aggregate, violation, valueGrade]

/-- **Under the face-amount reading, (d) can grade below one redemption.**
Two redemptions of $300 face amount, each for $50: each alone is a third
degree felony by `bRedeemedValue`, but (d) aggregates values obtained, $100,
which is Class A. Since (d) says "may", nothing forces this aggregation. -/
theorem aggregation_below_face_redemption :
    let c : Conduct := { redeemsWithoutAuthority := true, benefitsRedeemed := 300_00,
                         obtained := 50_00 }
    bGrade c = some .third ∧ dGrade [c, c] = some .classA := by
  simp [bGrade, bThird, bRedeems, bRedeemedValue, dGrade, aggregate, violation, a, b,
    valueGrade, f]

/-- Crossing $200 moves the maximum confinement from one year (§ 12.21) to ten
(§ 12.34) and creates a two-year minimum. -/
theorem crossing_200_raises_punishment :
    maxConfinement (valueGrade 199_99) = .years 1 ∧
    maxConfinement (valueGrade 200_00) = .years 10 ∧
    minConfinement (valueGrade 199_99) = .none ∧
    minConfinement (valueGrade 200_00) = .years 2 := by
  simp [valueGrade, maxConfinement, minConfinement]

/-! ### Worked cases -/

-- Selling a card for $199.99: (a), Class A.
example : grade { usesAltersTransfers := true, obtained := 199_99 } = some .classA := by
  simp [grade, higher, aGrade, aClassA, aThird, bGrade, bClassA, bThird, a, f, bRedeems]
-- One cent more: (a), third degree.
example : grade { usesAltersTransfers := true, obtained := 200_00 } = some .third := by
  simp [grade, higher, aGrade, aThird, bGrade, bClassA, bThird, a, f, bRedeems]
-- Redeeming $250 of benefits for an unauthorized purpose: (b), third degree.
example : grade { redeemsForUnauthorizedPurpose := true, benefitsRedeemed := 250_00 }
    = some .third := by
  simp [grade, higher, aGrade, aClassA, aThird, bGrade, bThird, a, bRedeems, bRedeemedValue]
-- No prohibited conduct: no offense, whatever the amounts.
example : grade { obtained := 500_00, benefitsRedeemed := 500_00 } = none := by
  simp [grade, higher, aGrade, aClassA, aThird, bGrade, bClassA, bThird, a, bRedeems]

/-! ### Questions for case law -/

namespace CaseLaw

/-- `bRedeemedValue`, `redeemed_measure_matters`,
`b_prongs_diverge_under_face_reading`, `aggregation_below_face_redemption`. -/
def redeemedBenefitsValue : OpenQuestion where
  sections := [(.HR, "33.011")]
  question := "Under § 33.011(b), is 'the value of ... the program benefits redeemed' their \
    face amount, or the cash or exchange value obtained, which (f) prescribes for the value \
    of a card, which (d) aggregates, and which (g) arguably extends to benefits?"
  assumed := "The face amount of benefits redeemed (`bRedeemedValue`)."

/-- `bGrade`, `grade`; arises only if `redeemedBenefitsValue` is answered as assumed. -/
def whichMeasureGoverns : OpenQuestion where
  sections := [(.HR, "33.011")]
  question := "If benefits redeemed are measured by face amount, and the possession prong and \
    a redemption prong of § 33.011(b) are charged as one offense with values on opposite \
    sides of $200, which grade does that offense take?"
  assumed := "The higher grade (`bGrade`)."

/-- `f`, `card_balance_reading_matters`. -/
def unlawfulCardBalance : OpenQuestion where
  sections := [(.HR, "33.011")]
  question := "When the EBT card itself was obtained in violation of § 33.011, is its balance \
    'cash or exchange value obtained in violation of this section' under (f), given (d)'s \
    reference to 'cards of various values ... obtained in violation'?"
  assumed := "No: only what was obtained with or for the card counts (`f`)."

theorem redeemedBenefitsValue_settled : Settled redeemedBenefitsValue := sorry
theorem whichMeasureGoverns_settled : Settled whichMeasureGoverns := sorry
theorem unlawfulCardBalance_settled : Settled unlawfulCardBalance := sorry

end CaseLaw

end TxLaw.Rules.HR.SnapBenefitFraud
