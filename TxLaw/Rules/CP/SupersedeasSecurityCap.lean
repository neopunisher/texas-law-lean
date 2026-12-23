import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code § 52.006: security to supersede a money judgment

How much security a judgment debtor must post to suspend execution of a money
judgment during appeal (§ 52.001 defines "security"). Written from the official
text as downloaded (current through 2025), in three passes:

1. **Types** – the judgment and the debtor, as (a)–(d) ask about them.
2. **The text, clause by clause** – (a)(1)–(3), (b)(1)–(2), (c), (d), and
   § 52.007(a), which reads § 52.006 against a net worth of $10 million.
3. **Statements and proofs** – the amount never exceeds $25 million; the
   net-worth cap is strictly the lower one below $50 million, and from
   $50 million on the cap is $25 million; the amount rises with each item of
   (a) and with net worth; (c) only ever lowers it.

Money is in cents: `25_000_000_00` is $25 million. Net worth is an `Int`.
Chapter 52 does not define "net worth". The only definition in the corpus is
§ 41.001(7-a): "the total assets of a person minus the total liabilities of
the person on a date determined appropriate by the trial court". It is scoped
"In this chapter" (ch. 41), so it does not bind ch. 52, but it is the reading
used here, and under it net worth is negative whenever liabilities exceed
assets. The courts of appeals read § 52.006 the same way: net worth is total
assets minus total liabilities (by generally accepted accounting principles),
positive or negative (G.M. Houser, Inc. v. Rodgers, 204 S.W.3d 836 (Tex.
App.—Dallas 2006, no pet.); `CaseLaw.netWorthMeaning_ruling`).

Points the words leave open are stated, not settled quietly:
* (a) says the amount "must equal" a sum and (b) says it "must not exceed" a
  cap; on their own they can demand two things at once
  (`a_and_b_alone_can_conflict`). (a)'s opening words "Subject to Subsection (b)"
  settle this in favour of (b), so it is a reading, not a defect.
* (b)(1) read literally admits no security at all, not even zero, when net
  worth is negative (`negative_net_worth_admits_no_amount`). The text is silent;
  `b1` takes the cap as zero, and says so. The Dallas Court of Appeals set the
  security of a debtor with a negative net worth at $0 in G.M. Houser
  (`CaseLaw.negativeNetWorth_ruling`).
* (c) does not say *which* harmless amount the court lowers to; zero and the
  court's harmless figure both qualify (`c_admits_many_amounts`). (d) does not
  say whether "the amount allowed under this section" includes a lowering
  under (c) (`d_ceiling_readings_differ`). Both are marked as choices.
* § 52.005(c) refers to § 52.002, which is not in the corpus on disk
  (`s52_002_absent`, checked by `#guard` in part 3). This is an observation
  about the corpus, not a claim about whether § 52.002 is in force.

Not modelled: how interest "for the estimated duration of the appeal" is
computed (taken as a figure); what counts as "compensatory damages" (ch. 52
does not define it, and § 41.001(8) defines it only "In this chapter", ch. 41),
so each award is classed by the caller; judgments not for money and mixed
judgments (Rule 24, Texas Rules of Appellate Procedure, which is not in the
corpus); the meaning of "substantial economic harm" (taken as the court's
finding); asset-dissipation orders under (e); alternative security under
§ 52.007(b)–(d) beyond its threshold in (a). This is a reading aid, not legal
advice.
-/

namespace TxLaw.Rules.CP.SupersedeasSecurityCap

open TxLaw.Rules

/-! ## 1. Types -/

/-- What the judgment awards, as (a) asks about it. All amounts in cents. -/
structure Judgment where
  /-- "when a judgment is for money": the condition of (a), (b) and (d). -/
  forMoney : Bool := true
  /-- (a)(1): "the amount of compensatory damages awarded in the judgment". -/
  compensatory : Cents := 0
  /-- (a)(2): "interest for the estimated duration of the appeal". A figure the
  caller supplies; the section does not say how it is estimated. -/
  appealInterest : Cents := 0
  /-- (a)(3): "costs awarded in the judgment". -/
  costs : Cents := 0
  /-- Anything else the judgment awards (exemplary damages, for example).
  Not one of the three items of (a), so it never enters the amount. -/
  other : Cents := 0
  deriving DecidableEq, Repr

/-- The judgment debtor, as (b) and (c) ask about it. -/
structure Debtor where
  /-- (b)(1): "the judgment debtor's net worth", in cents. Ch. 52 does not
  define it; § 41.001(7-a) (scoped to ch. 41, the corpus's only definition)
  makes it "total assets ... minus the total liabilities", so it may be
  negative. -/
  netWorth : Int := 0
  /-- (c): `some h` when the debtor has shown it "is likely to suffer
  substantial economic harm" at the (a)/(b) amount, and `h` is the most
  security the trial court finds "will not cause the judgment debtor
  substantial economic harm". `none` when no such showing is made. -/
  harmless : Option Cents := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (a)(1): "the amount of compensatory damages awarded in the judgment" -/
def a1 (j : Judgment) : Cents := j.compensatory

/-- (a)(2): "interest for the estimated duration of the appeal" -/
def a2 (j : Judgment) : Cents := j.appealInterest

/-- (a)(3): "costs awarded in the judgment" -/
def a3 (j : Judgment) : Cents := j.costs

/-- (a): "the amount of security must equal the sum of" (1), (2) and (3). -/
def a (j : Judgment) : Cents := a1 j + a2 j + a3 j

/-- (b)(1) as a test on a proposed amount: it does not exceed "50 percent of
the judgment debtor's net worth". Stated as `2 × amount ≤ net worth`, so no
half-cent is rounded. -/
def b1ok (d : Debtor) (amount : Cents) : Bool := decide (2 * (amount : Int) ≤ d.netWorth)

/-- (b)(2) as a test: the amount does not exceed "$25 million". -/
def b2ok (amount : Cents) : Bool := decide (amount ≤ 25_000_000_00)

/-- (b): "must not exceed the lesser of" (1) and (2), i.e. it meets both. -/
def bOk (d : Debtor) (amount : Cents) : Bool := b1ok d amount && b2ok amount

/-- (b)(1) as an amount: 50 percent of net worth, rounded down to the cent.
**A choice:** a negative net worth gives zero. Read literally, (b)(1) then
allows no amount at all (`negative_net_worth_admits_no_amount`); zero is the
least security there is. G.M. Houser, Inc. v. Rodgers (Tex. App.—Dallas 2006)
set the security at $0 for a debtor with a negative net worth
(`CaseLaw.negativeNetWorth_ruling`). -/
def b1 (d : Debtor) : Cents := (d.netWorth / 2).toNat

/-- (b)(2): "$25 million". -/
def b2 : Cents := 25_000_000_00

/-- (b): "the lesser of" (1) and (2). -/
def b (d : Debtor) : Cents := min (b1 d) b2

/-- (a) "Subject to Subsection (b)": the sum of (a), but no more than (b).
`none` when the judgment is not for money (the section does not apply). -/
def required (j : Judgment) (d : Debtor) : Option Cents :=
  if j.forMoney then some (min (a j) (b d)) else none

/-- (c): on the showing, "the trial court shall lower the amount of the security
to an amount that will not cause the judgment debtor substantial economic harm".
**A choice:** the text names no particular harmless amount; this takes the
largest the court finds harmless, and never raises the amount ("lower"). -/
def c (d : Debtor) (amount : Cents) : Cents :=
  match d.harmless with
  | none => amount
  | some h => min amount h

/-- (c) as a test on a proposed lowered amount `x` from the amount `amount`:
on the showing, `x` is "an amount that will not cause the judgment debtor
substantial economic harm" (no more than the court's figure `h`) and is a
lowering (no more than `amount`). With no showing, (c) does not apply and
only the amount itself qualifies. -/
def cOk (d : Debtor) (amount x : Cents) : Bool :=
  match d.harmless with
  | none => decide (x = amount)
  | some h => decide (x ≤ h) && decide (x ≤ amount)

/-- The security the trial court sets under (a), (b) and (c). -/
def security (j : Judgment) (d : Debtor) : Option Cents := (required j d).map (c d)

/-- (d): "the appellate court may not modify the amount of security to exceed
the amount allowed under this section". **A choice:** "the amount allowed" is
read as the (a)/(b) amount, since (c) orders a lowering on a showing the
appellate court itself may review; `d_ceiling_readings_differ` shows the other
reading (the amount after (c)) gives a different ceiling. -/
def d (j : Judgment) (dbt : Debtor) (modified : Cents) : Bool :=
  match required j dbt with
  | none => true
  | some r => decide (modified ≤ r)

/-- § 52.007(a): "This section applies only to a judgment debtor with a net
worth of less than $10 million." -/
def s52_007a (dbt : Debtor) : Bool := decide (dbt.netWorth < 10_000_000_00)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CP, "52.006"), (.CP, "52.001"), (.CP, "52.005"), (.CP, "52.007"), (.CP, "41.001")]

/-- `b1` as an integer: half of net worth rounded down, or zero if that is negative. -/
theorem b1_int (dbt : Debtor) : (b1 dbt : Int) = max (dbt.netWorth / 2) 0 :=
  Int.toNat_eq_max _

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- § 52.005(c) applies the appellate rules to claims "to which Section 52.002
does not apply", but no § 52.002 is in the corpus on disk (chapter 52 there
holds §§ 52.001, 52.005, 52.006, 52.007). An observation about the corpus only;
it says nothing about whether § 52.002 was repealed or is in force. -/
def s52_002_absent : Bool := !citesExist [(.CP, "52.002")]

-- Executable check, not a kernel proof.
#guard s52_002_absent

/-- The amount `b1` computes is exactly the largest amount (b)(1) allows, when
net worth is not negative: rounding down loses nothing the text permits. -/
theorem b1_is_largest (dbt : Debtor) (h : 0 ≤ dbt.netWorth) (x : Cents) :
    b1ok dbt x = true ↔ x ≤ b1 dbt := by
  have := b1_int dbt
  simp only [b1ok, decide_eq_true_eq, Cents] at *
  omega

/-- **(b)(1) is silent on a negative net worth.** Read literally, every amount
of security, even zero, would "exceed ... 50 percent of the judgment debtor's
net worth" when that net worth is below zero. -/
theorem negative_net_worth_admits_no_amount (dbt : Debtor) (h : dbt.netWorth < 0) (x : Cents) :
    bOk dbt x = false := by
  simp only [bOk, b1ok, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  left
  omega

/-- The same, concretely: a debtor $1 million under water owing $10,000. `b1`
sets the security at zero, which (b)(1) read literally does not allow. -/
example : required { compensatory := 10_000_00 } { netWorth := -1_000_000_00 } = some 0 ∧
    bOk { netWorth := -1_000_000_00 } 0 = false := by decide

/-- **(a) and (b) on their own can demand two things.** A $30 million
compensatory award against a debtor worth $1 billion: (a) says the security
"must equal" $30 million, (b) that it "must not exceed" $25 million. No amount
does both. (a)'s "Subject to Subsection (b)" settles it for (b); `required`
follows that. -/
theorem a_and_b_alone_can_conflict :
    ∃ (j : Judgment) (dbt : Debtor), ∀ x : Cents, ¬ (x = a j ∧ bOk dbt x = true) := by
  refine ⟨{ compensatory := 30_000_000_00 }, { netWorth := 1_000_000_000_00 }, ?_⟩
  intro x ⟨hx, hb⟩
  simp only [a, a1, a2, a3, Cents] at hx
  simp only [bOk, b1ok, b2ok, Bool.and_eq_true, decide_eq_true_eq, Cents] at hb
  omega

/-- With a net worth not below zero, the required amount meets (b). -/
theorem required_meets_b (j : Judgment) (dbt : Debtor) (h : 0 ≤ dbt.netWorth) (r : Cents)
    (hr : required j dbt = some r) : bOk dbt r = true := by
  simp only [required] at hr
  split at hr
  · simp only [Option.some.injEq] at hr
    subst hr
    have := b1_int dbt
    simp only [bOk, b1ok, b2ok, b, b2, Bool.and_eq_true, Cents] at *
    exact ⟨decide_eq_true (by omega), decide_eq_true (by omega)⟩
  · simp at hr

/-- "Subject to Subsection (b)" takes nothing more than (b) requires: the
required amount is the largest amount that meets (b) and does not exceed the
sum in (a). When the (a) sum already meets (b), it is the (a) sum. -/
theorem required_is_greatest (j : Judgment) (dbt : Debtor) (h : 0 ≤ dbt.netWorth)
    (hm : j.forMoney = true) (x : Cents) (hx : x ≤ a j) (hb : bOk dbt x = true) :
    required j dbt = some (min (a j) (b dbt)) ∧ x ≤ min (a j) (b dbt) := by
  refine ⟨by simp [required, hm], ?_⟩
  have := b1_int dbt
  simp only [bOk, b1ok, b2ok, Bool.and_eq_true, decide_eq_true_eq, b, b2, Cents] at *
  omega

/-- The security never exceeds $25 million, whatever the judgment and the debtor. -/
theorem security_le_25M (j : Judgment) (dbt : Debtor) (s : Cents)
    (hs : security j dbt = some s) : s ≤ 25_000_000_00 := by
  simp only [security, required] at hs
  split at hs
  · simp only [Option.map_some, Option.some.injEq] at hs
    subst hs
    simp only [c, b, b2, Cents]
    split <;> omega
  · simp at hs

/-- Below $50 million of net worth, the net-worth cap of (b)(1) is the cap,
and it is strictly under $25 million. (At exactly $50 million both caps are
$25 million.) -/
theorem net_worth_cap_binds_below_50M (dbt : Debtor) (h : dbt.netWorth < 50_000_000_00) :
    b dbt = b1 dbt ∧ b1 dbt < 25_000_000_00 := by
  have := b1_int dbt
  simp only [b, b2, Cents] at *
  omega

/-- At $50 million of net worth or more, the $25 million cap of (b)(2) binds. -/
theorem flat_cap_binds_from_50M (dbt : Debtor) (h : 50_000_000_00 ≤ dbt.netWorth) :
    b dbt = 25_000_000_00 := by
  have := b1_int dbt
  simp only [b, b2, Cents] at *
  omega

/-- § 52.007 reaches only debtors worth under $10 million, and for every one of
them the (b) cap is half of net worth and below $5 million: the $25 million
figure never matters to a § 52.007 debtor. -/
theorem s52_007_debtors_under_5M (dbt : Debtor) (h : s52_007a dbt = true) :
    b dbt = b1 dbt ∧ b1 dbt < 5_000_000_00 := by
  have := b1_int dbt
  simp only [s52_007a, decide_eq_true_eq, b, b2, Cents] at *
  omega

/-- A judgment that awards more of any item of (a), against a debtor worth at
least as much, never requires less security. -/
theorem required_monotone (j j' : Judgment) (dbt dbt' : Debtor)
    (hm : j.forMoney = true) (hm' : j'.forMoney = true)
    (h1 : j.compensatory ≤ j'.compensatory) (h2 : j.appealInterest ≤ j'.appealInterest)
    (h3 : j.costs ≤ j'.costs) (hn : dbt.netWorth ≤ dbt'.netWorth) :
    ∃ r r', required j dbt = some r ∧ required j' dbt' = some r' ∧ r ≤ r' := by
  refine ⟨min (a j) (b dbt), min (a j') (b dbt'), by simp [required, hm],
    by simp [required, hm'], ?_⟩
  have := b1_int dbt
  have := b1_int dbt'
  simp only [a, a1, a2, a3, b, b2, Cents] at *
  omega

/-- (c) only lowers: the security set is never more than the (a)/(b) amount. -/
theorem c_never_raises (j : Judgment) (dbt : Debtor) (r : Cents)
    (hr : required j dbt = some r) : security j dbt = some (c dbt r) ∧ c dbt r ≤ r := by
  refine ⟨by simp [security, hr], ?_⟩
  simp only [c, Cents]
  split <;> omega

/-- **(c) admits many amounts.** "an amount that will not cause ... harm" is
met by every amount from zero up to the court's harmless figure; the text sets
no floor and names no one of them. A $10 million (a)/(b) amount, harm shown
above $2 million: both $0 and $2 million qualify. `c` chooses the largest. -/
theorem c_admits_many_amounts :
    ∃ (dbt : Debtor) (r x y : Cents), x ≠ y ∧ x = 0 ∧
      cOk dbt r x = true ∧ cOk dbt r y = true :=
  ⟨{ harmless := some 2_000_000_00 }, 10_000_000_00, 0, 2_000_000_00,
    by decide, rfl, by decide, by decide⟩

/-- The choice in `c` is the largest amount (c) admits: it qualifies, and every
amount that qualifies is no more than it. -/
theorem c_is_largest_ok (dbt : Debtor) (r x : Cents) :
    cOk dbt r (c dbt r) = true ∧ (cOk dbt r x = true → x ≤ c dbt r) := by
  unfold cOk c
  split
  · refine ⟨by simp, fun hx => ?_⟩
    simp only [decide_eq_true_eq] at hx
    subst hx
    exact Nat.le_refl _
  · simp only [Bool.and_eq_true, decide_eq_true_eq, Cents]; omega

/-- **The (d) ceiling depends on a reading.** A $10 million judgment against a
debtor worth $100 million who shows that more than $2 million would cause
substantial harm: the (a)/(b) amount is $10 million, the amount after (c) is
$2 million. Whether the appellate court may set $5 million depends on which is
"the amount allowed under this section". -/
theorem d_ceiling_readings_differ :
    ∃ (j : Judgment) (dbt : Debtor) (m : Cents),
      d j dbt m = true ∧ (∃ s, security j dbt = some s ∧ s < m) :=
  ⟨{ compensatory := 10_000_000_00 }, { netWorth := 100_000_000_00, harmless := some 2_000_000_00 },
   5_000_000_00, by decide, 2_000_000_00, by decide, by decide⟩

/-! ### Worked cases -/

-- $1 million compensatory, $90,000 appeal interest, $10,000 costs, against a
-- debtor worth $10 million: (a) gives $1.1 million, under both caps.
example : security { compensatory := 1_000_000_00, appealInterest := 90_000_00, costs := 10_000_00 }
    { netWorth := 10_000_000_00 } = some 1_100_000_00 := by decide

-- The same with $10 million of exemplary damages added: they are not an item
-- of (a), so the security is unchanged.
example : security
      { compensatory := 1_000_000_00, appealInterest := 90_000_00, costs := 10_000_00,
        other := 10_000_000_00 }
      { netWorth := 10_000_000_00 } = some 1_100_000_00 := by decide

-- A $5 million judgment against a debtor worth $6 million: half of net worth, $3 million.
example : security { compensatory := 5_000_000_00 } { netWorth := 6_000_000_00 }
    = some 3_000_000_00 := by decide

-- A $100 million judgment against a debtor worth $1 billion: $25 million.
example : security { compensatory := 100_000_000_00 } { netWorth := 1_000_000_000_00 }
    = some 25_000_000_00 := by decide

-- An odd net worth of $1,000,000.01: half is rounded down to $500,000.00.
example : b1 { netWorth := 1_000_000_01 } = 500_000_00 := by decide

-- The same $100 million judgment, with harm shown above $8 million: (c) lowers to $8 million.
example : security { compensatory := 100_000_000_00 }
    { netWorth := 1_000_000_000_00, harmless := some 8_000_000_00 } = some 8_000_000_00 := by decide

/-! ### Questions for case law

Each choice above, written as a question. Those a Texas court has answered
carry a `Ruling`; the rest are not asserted settled here. -/

namespace CaseLaw

/-- `negative_net_worth_admits_no_amount`. -/
def negativeNetWorth : OpenQuestion where
  sections := [(.CP, "52.006")]
  question := "When the judgment debtor's net worth is negative, what security does \
    § 52.006(b)(1) allow?"
  assumed := "Zero (`b1`)."

/-- `d_ceiling_readings_differ`. -/
def dCeiling : OpenQuestion where
  sections := [(.CP, "52.006")]
  question := "Under § 52.006(d), is 'the amount allowed under this section' the (a)/(b) \
    amount or the amount after a lowering under (c)?"
  assumed := "The (a)/(b) amount (`d`)."

/-- `c_admits_many_amounts`; the choice is `c`. -/
def cTarget : OpenQuestion where
  sections := [(.CP, "52.006")]
  question := "Under § 52.006(c), to which harmless amount does the trial court lower the \
    security?"
  assumed := "The largest amount the court finds will not cause substantial economic harm (`c`)."

/-- `Debtor.netWorth` (an `Int`), `b1`, `b1ok`, `s52_007a` and every theorem about the (b)(1) cap. -/
def netWorthMeaning : OpenQuestion where
  sections := [(.CP, "52.006"), (.CP, "52.007"), (.CP, "41.001")]
  question := "Chapter 52 does not define 'net worth' in § 52.006(b)(1) or § 52.007(a). Is it \
    total assets minus total liabilities, as § 41.001(7-a) defines it for chapter 41, so that \
    it can be negative?"
  assumed := "Yes: total assets minus total liabilities, possibly negative (`Debtor.netWorth`, `b1`)."

def negativeNetWorth_ruling : Ruling negativeNetWorth where
  citation := "G.M. Houser, Inc. v. Rodgers, 204 S.W.3d 836, 846 (Tex. App.—Dallas 2006, no pet.)"
  opinion := 1397387
  court := .appeals
  words := "On this record, we conclude the net worth of G.M. Houser, Ltd. is a negative \
    $333,516 and the net worth of Houser Materials, L.L.C. is $2688. ... Therefore, we order \
    that the security for super-sedeas for G.M. Houser, Ltd. is set at $0, and the security \
    for supersedeas for Houser Materials, L.L.C. is set at $1344, which is fifty percent of \
    Houser Materials, L.L.C.’s net worth."
  holding := "Zero. Reviewing a supersedeas order under § 52.006(d), the court found one \
    debtor's net worth negative and rendered its security at $0, while setting the other \
    debtor's at half its positive net worth under § 52.006(b)(1). No highest-court opinion \
    on disk decides the point, and no court of appeals on disk disagrees (the dissent in \
    Texas Standard Oil & Gas v. Frankel Offshore Energy, 344 S.W.3d 628 (Tex. App.—Houston \
    [14th Dist.] 2011), cites G.M. Houser for the same rule; the majority did not reach it)."
  changed := false
  currency := "§ 52.006 was added by Acts 2003, 78th Leg., ch. 204, § 7.02, eff. Sept. 1, \
    2003, and has not been amended since (results/section-amendments.csv lists no later \
    amendment); the court applied the text now in force."

theorem dCeiling_settled : Settled dCeiling := sorry
theorem cTarget_settled : Settled cTarget := sorry

def netWorthMeaning_ruling : Ruling netWorthMeaning where
  citation := "G.M. Houser, Inc. v. Rodgers, 204 S.W.3d 836, 840, 845–46 (Tex. App.—Dallas \
    2006, no pet.)"
  opinion := 1397387
  court := .appeals
  words := "Net worth is calculated as the difference between total assets and total \
    liabilities as determined by generally accepted accounting principles ... the net worth, \
    positive or negative, can be readily calculated by finding the difference between the \
    assets and the liabilities stated for each."
  holding := "Yes. For § 52.006(b)(1), net worth is total assets minus total liabilities \
    (as determined by generally accepted accounting principles), and it may be negative: \
    the court found one debtor's net worth to be negative $333,516 on that measure. The \
    Fourteenth Court of Appeals (Ramco Oil & Gas v. Anglo Dutch (Tenge), 171 S.W.3d 905, \
    914 (Tex. App.—Houston [14th Dist.] 2005), holding market capitalization is not net \
    worth) and the First Court of Appeals en banc (EnviroPower v. Bear, Stearns & Co., \
    265 S.W.3d 1 (Tex. App.—Houston [1st Dist.] 2008)) read it the same way. The GAAP \
    qualifier concerns how assets and liabilities are valued, which this file takes as \
    the caller's figure, so `Debtor.netWorth` as a signed integer is unchanged."
  changed := false
  currency := "§ 52.006 has not been amended since its 2003 enactment. § 52.007 was added \
    after the opinion (Acts 2023, H.B. 4381, eff. Sept. 1, 2023), so G.M. Houser decided \
    the term only under § 52.006(b)(1); § 52.007(a) uses the same undefined term \"net \
    worth\" in the same chapter and does not define it differently, and the Supreme Court \
    in In re Kay (Tex. 2025, opinion 11070945) treated one net-worth finding as governing \
    both the § 52.006(b) cap and the $10 million line without suggesting another meaning. \
    § 41.001 was amended in 2015 (S.B. 735), but its definitions are scoped to chapter 41 \
    and were not the basis of the court's reading, which therefore still applies."

end CaseLaw

end TxLaw.Rules.CP.SupersedeasSecurityCap
