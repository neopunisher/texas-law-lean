import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code §§ 33.001, 33.003, 33.012, 33.013: proportionate responsibility

What a claimant recovers, and what each defendant owes, once the trier of fact
has divided responsibility in whole-number percentages. Written from the
official text as downloaded (current through 2025), read with the definitions
of § 33.011, in three passes:

1. **Types** – the findings of § 33.003, settlements, the election of
   § 33.012(d), and the facts § 33.013(b)(2) asks about.
2. **The text, clause by clause** – § 33.001; § 33.012(a), (b), (c)(2), (d);
   § 33.013(a), (b)(1), (b)(2) with (e).
3. **Statements and proofs** – the bar falls between 50 and 51 percent; at
   most one person of all those apportioned can exceed 50; the defendants' own
   shares never exceed what is left after the claimant's percentage, but can
   exceed what is left after a settlement credit.

Money is in cents: `100_000_00` is $100,000.

Points the words leave open are stated rather than settled quietly.
§ 33.013(a) gives each defendant a ceiling measured on "the damages found by
the trier of fact" while § 33.012 takes settlements off the claimant's
recovery, and nothing says how that credit is shared among defendants who are
not jointly liable (`credit_allocation_is_open`). § 33.012(c)(2) reduces by
"a percentage" without saying of what (`c2_two_readings`). That the findings
do not exceed 100 is a recorded choice (`s003`), not an open point.

Pointers. Every target the four sections point to is in the corpus (the
`#guard`s in part 3). One pointer *into* them dangles: § 82.005(d)(1) speaks
of "a toxic or environmental tort as defined by Sections 33.013(c)(2) and (3)",
and § 33.013(c) is repealed. The corpus model holds headings, not text, so
that one is recorded here and not checked by Lean.

Not modelled: whether the chapter applies (§ 33.002) and who may be designated
(§ 33.004); several claimants with separate percentages; who is a "liable
defendant" (§ 33.011(3), taken as a fact); whether conduct really is described
in a listed Penal Code provision; contribution among defendants (§§ 33.015,
33.016) and indemnity (§ 33.017); § 33.013(d) and (f); elections that are late
or not in writing. § 33.012(e) is honoured by leaving workers' compensation
benefits out of the settlement amounts. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.ProportionateResponsibility

/-! ## 1. Types -/

/-- The fourteen provisions listed in § 33.013(b)(2), by letter. -/
inductive Item where
  | A | B | C | D | E | F | G | H | I | J | K | L | M | N
  deriving DecidableEq, Repr

/-- Every item of (b)(2), in order. -/
def Item.all : List Item := [.A, .B, .C, .D, .E, .F, .G, .H, .I, .J, .K, .L, .M, .N]

/-- Where each item points in the Penal Code, and the name (b)(2) gives the
target in parentheses. (M) points to a chapter and gives it no name. -/
def Item.target : Item → String × String
  | .A => ("19.02", "murder")
  | .B => ("19.03", "capital murder")
  | .C => ("20.04", "aggravated kidnapping")
  | .D => ("22.02", "aggravated assault")
  | .E => ("22.011", "sexual assault")
  | .F => ("22.021", "aggravated sexual assault")
  | .G => ("22.04", "injury to a child, elderly individual, or disabled individual")
  | .H => ("32.21", "forgery")
  | .I => ("32.43", "commercial bribery")
  | .J => ("32.45", "misapplication of fiduciary property or property of financial institution")
  | .K => ("32.46", "fraudulent securing of document execution")
  | .L => ("32.47", "fraudulent destruction, removal, or concealment of writing")
  | .M => ("31", "")
  | .N => ("21.02", "continuous sexual abuse of young child or disabled individual")

/-- What § 33.013(b)(2) and (e) ask about one defendant's conduct. -/
structure Concert where
  /-- The listed provision that describes the conduct. (b)(2)(A)–(N) -/
  item : Item
  /-- (b)(2)(M): "the punishment level" of the Chapter 31 conduct. Read only for item M. -/
  punishment : Grade := .classC
  /-- (b)(2): "acted in concert with another person to engage in the conduct". -/
  inConcert : Bool := false
  /-- (b)(2), (e): "the claimant proves the defendant acted or failed to act
  with specific intent to do harm". -/
  specificIntentProved : Bool := false
  /-- (b)(2): "and in so doing proximately caused the damages legally
  recoverable by the claimant". -/
  proximatelyCaused : Bool := false
  deriving DecidableEq, Repr

/-- A defendant, § 33.011(2). -/
structure Defendant where
  /-- Percentage of responsibility, in whole numbers. § 33.003(a)(2) -/
  pct : Nat
  /-- "Liable defendant", § 33.011(3): one "against whom a judgment can be
  entered for at least a portion of the damages". § 33.013(a), (b) -/
  liable : Bool := true
  /-- Conduct of the kind § 33.013(b)(2) describes, if any is alleged. -/
  concert : Option Concert := none
  deriving DecidableEq, Repr

/-- A settling person, § 33.011(5). -/
structure Settling where
  /-- Percentage of responsibility. § 33.003(a)(3); used by § 33.012(c)(2). -/
  pct : Nat
  /-- "The dollar amount" of the settlement, in cents. § 33.012(b), (c)(1).
  Workers' compensation benefits are left out: § 33.012(e). -/
  amount : Cents
  deriving DecidableEq, Repr

/-- The two credits a defendant may elect between. § 33.012(c)(1), (c)(2) -/
inductive Election where
  | c1 | c2
  deriving DecidableEq, Repr

/-- One cause of action, after the trier of fact has answered. -/
structure Case where
  /-- "The damages found by the trier of fact", in cents. § 33.012(a), § 33.013(a) -/
  damages : Cents
  /-- The claimant's percentage of responsibility. § 33.003(a)(1), § 33.001 -/
  claimant : Nat := 0
  /-- Each defendant. § 33.003(a)(2) -/
  defendants : List Defendant := []
  /-- Each settling person. § 33.003(a)(3) -/
  settling : List Settling := []
  /-- The percentage of "each responsible third party who has been designated
  under Section 33.004". § 33.003(a)(4) -/
  thirdParties : List Nat := []
  /-- "A health care liability claim filed under Chapter 74". § 33.012(c) -/
  healthCareClaim : Bool := false
  /-- The written elections filed "before the issues of the action are
  submitted to the trier of fact", one for each defendant who filed. § 33.012(d) -/
  elections : List Election := []
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- A whole-number percentage of an amount. **A choice:** a fraction of a cent
is dropped. The chapter says percentages are whole numbers and says nothing of
rounding the money. Where `pctOf` computes a reduction (§ 33.012(a), (c)(2)) the
reduction is rounded down, so the recovery is rounded up by under one cent;
where it computes a defendant's share (§ 33.013(a)) the share is rounded down. -/
def pctOf (pct : Nat) (amount : Cents) : Cents := amount * pct / 100

/-- The defendants' percentages, added. -/
def defendantPct (c : Case) : Nat := (c.defendants.map (·.pct)).sum

/-- The settling persons' percentages, added. -/
def settlingPct (c : Case) : Nat := (c.settling.map (·.pct)).sum

/-- § 33.003(a): the percentages found for "each claimant", "each defendant",
"each settling person" and "each responsible third party", added. -/
def s003Total (c : Case) : Nat :=
  c.claimant + defendantPct c + settlingPct c + c.thirdParties.sum

/-- § 33.003(a), § 33.011(4): "the percentage of responsibility, stated in
whole numbers". **A choice:** the findings are taken not to exceed 100.
§ 33.011(4) defines each figure as the percentage attributed to a person for
causing "the ... harm for which recovery of damages is sought": a share of one
whole. § 33.016(c) keeps contribution defendants' percentages out of "the
percentages of responsibility determined under Section 33.003", treating those
as one closed apportionment. Read plainly the shares total 100; the theorems
need only the upper bound, so that is all this test asks, and they take it as
a hypothesis. -/
def s003 (c : Case) : Bool := decide (s003Total c ≤ 100)

/-- § 33.001: "a claimant may not recover damages if his percentage of
responsibility is greater than 50 percent". True when the claimant is barred. -/
def s001 (c : Case) : Bool := 50 < c.claimant

/-- § 33.012(a): "reduce the amount of damages to be recovered by the claimant
... by a percentage equal to the claimant's percentage of responsibility".
The amount left after that reduction. -/
def s012a (c : Case) : Cents := c.damages - pctOf c.claimant c.damages

/-- "The sum of the dollar amounts of all settlements". § 33.012(b), (c)(1) -/
def settlementDollars (c : Case) : Cents := (c.settling.map (·.amount)).sum

/-- § 33.012(b): "further reduce the amount of damages to be recovered ... by
the sum of the dollar amounts of all settlements". "Further" puts this after
(a). (c)(1) repeats the same words for a health care liability claim.
**A choice:** the amount cannot go below zero; the text does not say what
happens when the settlements exceed what is left. -/
def s012b (c : Case) : Cents := s012a c - settlementDollars c

/-- § 33.012(c)(2): further reduce by "a percentage equal to each settling
person's percentage of responsibility as found by the trier of fact".
**A choice:** the percentage is taken of the damages found, the base
§ 33.013(a) names for a defendant's percentage, and several settling persons'
percentages are added. See `c2_two_readings`. -/
def s012c2 (c : Case) : Cents := s012a c - pctOf (settlingPct c) c.damages

/-- The other reading of (c)(2): the amount already reduced under (a) is
reduced again by the settling persons' percentage of itself. -/
def s012c2OfRemainder (c : Case) : Cents := s012a c - pctOf (settlingPct c) (s012a c)

/-- § 33.012(d): an election "when made, shall be binding on all defendants.
If no defendant makes this election or if conflicting elections are made, all
defendants are considered to have elected Subsection (c)(1)." -/
def s012d (c : Case) : Election :=
  if !c.elections.isEmpty && c.elections.all (· == .c2) then .c2 else .c1

/-- § 33.012 with § 33.001: "the damages recoverable by the claimant under
Section 33.012". Nothing if barred; otherwise (a), then (b), or in a health
care liability claim (a), then the credit elected under (c) and (d). -/
def s012 (c : Case) : Cents :=
  if s001 c then 0
  else if c.healthCareClaim && s012d c == .c2 then s012c2 c
  else s012b c

/-- § 33.013(a): "a liable defendant is liable to a claimant only for the
percentage of the damages found by the trier of fact equal to that defendant's
percentage of responsibility". -/
def s013a (c : Case) (d : Defendant) : Cents := if d.liable then pctOf d.pct c.damages else 0

/-- § 33.013(b)(1): "the percentage of responsibility attributed to the
defendant ... is greater than 50 percent". -/
def s013b1 (d : Defendant) : Bool := 50 < d.pct

/-- § 33.013(b)(2) with (e): specific intent to do harm, proved by the
claimant; acting in concert with another person in conduct described in a
listed provision; and so proximately causing the damages. (M) counts only
conduct "the punishment level for which is a felony of the third degree or
higher". -/
def s013b2 (d : Defendant) : Bool :=
  match d.concert with
  | none => false
  | some k =>
    k.specificIntentProved && k.inConcert && k.proximatelyCaused
      && (k.item != .M || decide (Grade.third ≤ k.punishment))

/-- § 33.013(b): "each liable defendant is ... jointly and severally liable
for the damages recoverable by the claimant under Section 33.012" if (1) or (2). -/
def s013b (d : Defendant) : Bool := d.liable && (s013b1 d || s013b2 d)

/-- The most the claimant can take from one defendant. Under (b), the whole
§ 33.012 amount. Otherwise the (a) share. **A choice:** the (a) share is
capped at the § 33.012 amount, since that section fixes what the claimant
recovers at all; and "in addition to the defendant's liability under
Subsection (a)" is read as widening the liability, not as a second sum. -/
def exposure (c : Case) (d : Defendant) : Cents :=
  if s013b d then s012 c else min (s013a c d) (s012 c)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CP, "33.001"), (.CP, "33.002"), (.CP, "33.003"), (.CP, "33.004"), (.CP, "33.011"),
   (.CP, "33.012"), (.CP, "33.013"), (.CP, "33.015"), (.CP, "33.016"), (.CP, "33.017"),
   (.CP, "74.001"), (.CP, "82.005"), (.LA, "401.011")]

-- Executable checks, not kernel proofs. Every section cited is in the corpus.
#guard citesExist cites

-- The thirteen sections (b)(2) lists are in the Penal Code, each under the
-- heading (b)(2) gives it in parentheses.
#guard (Item.all.filter (· != .M)).all fun i =>
  (corpus .PE).any fun ch => ch.sections.any fun s =>
    s.label == i.target.1 && s.heading == i.target.2.toUpper

-- (b)(2)(M)'s Chapter 31 is a chapter of the Penal Code, and § 33.012(c)'s
-- Chapter 74 is a chapter of this code.
#guard (corpus .PE).any (·.id == Item.M.target.1) && (corpus .CP).any (·.id == "74")

/-! ### The 50 percent line -/

/-- **One point decides everything.** At exactly 50 percent the claimant is
not barred and recovers half; at 51 the claimant recovers nothing. -/
theorem cliff_between_50_and_51 (half : Cents) :
    s012 { damages := 2 * half, claimant := 50 } = half ∧
    s012 { damages := 2 * half, claimant := 51 } = 0 := by
  simp [s012, s001, s012b, s012a, pctOf, settlementDollars, Cents]
  omega

/-- More responsibility on the claimant never means a larger recovery, under
either credit. -/
theorem more_fault_never_more_recovery (c : Case) (p q : Nat) (h : p ≤ q) :
    s012 { c with claimant := q } ≤ s012 { c with claimant := p } := by
  have hm : c.damages * p ≤ c.damages * q := Nat.mul_le_mul_left _ h
  simp only [s012, s001, s012d, s012c2, s012b, s012a, pctOf, settlingPct, settlementDollars,
    Cents, decide_eq_true_eq] at hm ⊢
  generalize c.damages * p = x at *
  generalize c.damages * q = y at *
  repeat' split
  all_goals first | omega | contradiction

/-- Each member over 50 percent adds at least 51 to the total. -/
theorem over_fifty_count {α : Type} (f : α → Nat) (l : List α) :
    51 * (l.filter (fun x => 50 < f x)).length ≤ (l.map f).sum := by
  induction l with
  | nil => simp
  | cons d t ih =>
    simp only [List.filter_cons, List.map_cons, List.sum_cons]
    split
    · rename_i hd
      simp at hd
      simp only [List.length_cons]
      omega
    · omega

/-- Every percentage § 33.003(a) calls for: (1) the claimant, (2) each
defendant, (3) each settling person, (4) each responsible third party. -/
def apportioned (c : Case) : List Nat :=
  c.claimant :: (c.defendants.map (·.pct) ++ c.settling.map (·.pct) ++ c.thirdParties)

/-- **At most one person is past 50.** Under `s003`, of everyone § 33.003(a)
apportions to, no more than one has a percentage over 50 — so at most one of
§ 33.001's bar and § 33.013(b)(1) can be triggered, by one person. -/
theorem at_most_one_party_over_fifty (c : Case) (h : s003 c = true) :
    ((apportioned c).filter (fun p => 50 < p)).length ≤ 1 := by
  have h₁ : 51 * ((apportioned c).filter (fun p => 50 < p)).length ≤ (apportioned c).sum := by
    simpa using over_fifty_count (fun p : Nat => p) (apportioned c)
  have h₂ : (apportioned c).sum = s003Total c := by
    simp only [apportioned, s003Total, defendantPct, settlingPct, List.sum_cons,
      List.sum_append]
    omega
  have hT : s003Total c ≤ 100 := by simpa [s003] using h
  omega

/-- Under `s003`, a barred claimant and a defendant jointly liable under (b)(1)
cannot both appear: § 33.001 and § 33.013(b)(1) use the same line. -/
theorem barred_claimant_excludes_majority_defendant (c : Case) (h : s003 c = true)
    (hb : s001 c = true) : c.defendants.filter s013b1 = [] := by
  have := over_fifty_count (·.pct) c.defendants
  have e : c.defendants.filter s013b1 = c.defendants.filter (fun d => 50 < d.pct) := rfl
  have hT : s003Total c ≤ 100 := by simpa [s003] using h
  simp only [s003Total, defendantPct] at hT
  simp only [s001, decide_eq_true_eq] at hb
  rw [e]
  apply List.eq_nil_of_length_eq_zero
  omega

/-- The two results above use the `s003` hypothesis: without it a claimant and
a defendant could both be found past 50 (here 60 and 60). This shows the
hypothesis does work in the proofs. It is not a gap in the statute: read
plainly, § 33.011(4) makes the findings shares of one harm, which rules this
witness out (see `s003`). -/
theorem s003_is_needed :
    ∃ c : Case, s003 c = false ∧ s001 c = true ∧ c.defendants.any s013b1 = true :=
  ⟨{ damages := 100_000_00, claimant := 60, defendants := [{ pct := 60 }] }, by decide⟩

/-! ### Shares and the amount recoverable -/

/-- The defendants' (a) shares, added, are no more than their combined
percentage of the damages. -/
theorem shares_le (c : Case) (l : List Defendant) :
    (l.map (s013a c)).sum ≤ c.damages * (l.map (·.pct)).sum / 100 := by
  induction l with
  | nil => simp
  | cons d t ih =>
    simp only [List.map_cons, List.sum_cons]
    have hd : s013a c d ≤ c.damages * d.pct / 100 := by
      simp only [s013a, pctOf, Cents]
      split <;> omega
    rw [Nat.mul_add]
    generalize c.damages * d.pct = x at *
    generalize c.damages * (t.map (·.pct)).sum = y at *
    simp only [Cents] at *
    omega

/-- **Before any settlement credit, the shares fit.** Under `s003`, the
defendants' § 33.013(a) shares together are no more than what § 33.012(a)
leaves the claimant. -/
theorem several_shares_fit_before_settlement (c : Case) (h : s003 c = true) :
    (c.defendants.map (s013a c)).sum ≤ s012a c := by
  have h₁ := shares_le c c.defendants
  have h₂ : c.damages * (c.defendants.map (·.pct)).sum + c.damages * c.claimant
      ≤ c.damages * 100 := by
    rw [← Nat.mul_add]
    apply Nat.mul_le_mul_left
    have hT : s003Total c ≤ 100 := by simpa [s003] using h
    simp only [s003Total, defendantPct] at hT
    omega
  simp only [s012a, pctOf, Cents] at *
  generalize c.damages * (c.defendants.map (·.pct)).sum = x at *
  generalize c.damages * c.claimant = y at *
  omega

/-- **The text does not say how a settlement credit is shared.** Damages of
$100,000; two defendants at 40 percent each; a settling person at 20 percent
who paid $50,000. § 33.012(b) leaves $50,000 to recover. Neither defendant is
jointly liable, each has an (a) ceiling of $40,000, and the ceilings come to
$80,000. Which defendant pays how much of the $50,000 is not stated. -/
theorem credit_allocation_is_open :
    ∃ c : Case, s003 c = true ∧ c.defendants.any s013b = false ∧
      s012 c = 50_000_00 ∧ (c.defendants.map (exposure c)).sum = 80_000_00 :=
  ⟨{ damages := 100_000_00, defendants := [{ pct := 40 }, { pct := 40 }],
     settling := [{ pct := 20, amount := 50_000_00 }] }, by decide⟩

/-- **A defendant at exactly 50 percent is not jointly liable, and a designated
third party's share is then collected from no one.** Against a sole defendant
at 50 percent and a responsible third party at 50, a blameless claimant with
$100,000 in damages can collect $50,000. At 51 and 49 the defendant owes all of it. -/
theorem third_party_share_turns_on_one_point :
    exposure { damages := 100_000_00, defendants := [{ pct := 50 }], thirdParties := [50] }
      { pct := 50 } = 50_000_00 ∧
    exposure { damages := 100_000_00, defendants := [{ pct := 51 }], thirdParties := [49] }
      { pct := 51 } = 100_000_00 := by decide

/-- "Further" in (b) matters, and it favours the defendants: taking the
settlements off after the claimant's percentage never leaves the claimant more
than taking them off before it would. -/
theorem credit_after_percentage_never_helps_claimant (c : Case) :
    s012b c ≤ (c.damages - settlementDollars c)
      - pctOf c.claimant (c.damages - settlementDollars c) := by
  have hm : (c.damages - settlementDollars c) * c.claimant ≤ c.damages * c.claimant :=
    Nat.mul_le_mul_right _ (Nat.sub_le _ _)
  simp only [s012b, s012a, pctOf, Cents] at *
  generalize (c.damages - settlementDollars c) * c.claimant = x at *
  generalize c.damages * c.claimant = y at *
  omega

/-- The two orders really differ: $100,000, claimant at 20 percent, a $10,000
settlement. The statute's order leaves $70,000; the other would leave $72,000. -/
example :
    let c : Case := { damages := 100_000_00, claimant := 20, defendants := [{ pct := 60 }],
                      settling := [{ pct := 20, amount := 10_000_00 }] }
    s012b c = 70_000_00 ∧
    (c.damages - settlementDollars c) - pctOf c.claimant (c.damages - settlementDollars c)
      = 72_000_00 := by decide

/-! ### The health care election, § 33.012(c)–(d) -/

/-- Any one defendant can force the dollar credit on the rest: a single
election of (c)(1) either stands alone or conflicts. -/
theorem one_defendant_can_force_dollar_credit (c : Case) :
    s012d { c with elections := .c1 :: c.elections } = .c1 := by
  simp [s012d]

/-- **(c)(2) does not say what the percentage is a percentage of.** $100,000;
claimant at 20 percent; a settling person at 30. Thirty percent of the damages
found leaves $50,000; thirty percent of what (a) left leaves $56,000. -/
theorem c2_two_readings :
    ∃ c : Case, s003 c = true ∧ s012c2 c = 50_000_00 ∧ s012c2OfRemainder c = 56_000_00 :=
  ⟨{ damages := 100_000_00, claimant := 20, defendants := [{ pct := 50 }],
     settling := [{ pct := 30, amount := 10_000_00 }], healthCareClaim := true,
     elections := [.c2] }, by decide⟩

/-- The two readings part only when the claimant bears some responsibility. -/
theorem c2_readings_agree_for_blameless_claimant (c : Case) (h : c.claimant = 0) :
    s012c2OfRemainder c = s012c2 c := by
  simp [s012c2OfRemainder, s012c2, s012a, pctOf, h]

/-! ### Worked cases -/

/-- A 5 percent defendant with (b)(2) conduct, here forgery, item (H). -/
def forger (intent : Bool) (item : Item := .H) (g : Grade := .classC) : Defendant :=
  { pct := 5,
    concert := some { item := item, punishment := g, inConcert := true,
                      specificIntentProved := intent, proximatelyCaused := true } }

-- (b)(2) reaches a small percentage: the 5 percent defendant owes all $100,000.
-- (e): without proof of specific intent, only the 5 percent share.
example :
    let c (d : Defendant) : Case :=
      { damages := 100_000_00, defendants := [d, { pct := 45 }], thirdParties := [50] }
    exposure (c (forger true)) (forger true) = 100_000_00 ∧
    exposure (c (forger false)) (forger false) = 5_000_00 := by decide

-- (b)(2)(M): theft punished as a state jail felony does not count; a third degree felony does.
example : s013b (forger true .M .stateJail) = false ∧ s013b (forger true .M .third) = true := by
  decide

-- A jointly liable defendant owes the § 33.012 amount, which a settlement can
-- bring below its own (a) share: 60 percent of $100,000, after a $70,000 settlement.
example :
    let c : Case :=
      { damages := 100_000_00, defendants := [{ pct := 60 }],
        settling := [{ pct := 40, amount := 70_000_00 }] }
    s013a c { pct := 60 } = 60_000_00 ∧ exposure c { pct := 60 } = 30_000_00 := by decide

namespace CaseLaw

/-- `s012c2`, and so `s012` in a health care liability claim; see `c2_two_readings`. -/
def c2PercentageOfWhat : OpenQuestion where
  sections := [(.CP, "33.012")]
  question := "Under § 33.012(c)(2), is the reduction of 'a percentage equal to each settling \
    person's percentage of responsibility' taken of the damages found, or of the amount \
    left after the § 33.012(a) reduction?"
  assumed := "Of the damages found, with several settling persons' percentages added (`s012c2`), \
    not of the remainder (`s012c2OfRemainder`)."

/-- `s012b`, and so `s012` and `exposure`, when settlements are large. -/
def settlementsExceedRemainder : OpenQuestion where
  sections := [(.CP, "33.012")]
  question := "When the settlements credited under § 33.012(b) or (c)(1) exceed what is left \
    after the § 33.012(a) reduction, is the claimant's recovery simply zero?"
  assumed := "Yes: the recovery stops at zero and nothing further follows (`s012b`)."

/-- `s012d`, and so `s012` in a health care liability claim. -/
def whatIsAConflictingElection : OpenQuestion where
  sections := [(.CP, "33.012")]
  question := "Under § 33.012(d), when one defendant files a (c)(2) election and another files \
    a (c)(1) election, are the elections 'conflicting', so that all are considered to have \
    elected (c)(1)?"
  assumed := "Yes: (c)(2) applies only if at least one election is filed and every filed \
    election is (c)(2) (`s012d`)."

/-- `exposure` for a jointly and severally liable defendant. -/
def inAdditionToMeaning : OpenQuestion where
  sections := [(.CP, "33.013")]
  question := "Does § 33.013(b)'s 'in addition to the defendant's liability under Subsection (a)' \
    make a jointly and severally liable defendant owe its (a) share plus the § 33.012 amount, \
    or only the § 33.012 amount as a whole?"
  assumed := "Only the § 33.012 amount as a whole; the words widen the liability rather than \
    add a second sum (`exposure`)."

/-- `exposure` for defendants not jointly liable; see `credit_allocation_is_open`. -/
def severalShareAfterSettlementCredit : OpenQuestion where
  sections := [(.CP, "33.012"), (.CP, "33.013")]
  question := "When no defendant is jointly and severally liable, how does the § 33.012(b) \
    settlement credit bear on each defendant's § 33.013(a) share of 'the damages found by \
    the trier of fact'? Is each share reduced, and if so how is the credit divided?"
  assumed := "Each share is the full § 33.013(a) percentage of the damages found, capped only \
    at the whole § 33.012 amount; the credit is not divided among the defendants (`exposure`)."

theorem c2PercentageOfWhat_settled : Settled c2PercentageOfWhat := sorry
theorem settlementsExceedRemainder_settled : Settled settlementsExceedRemainder := sorry

def whatIsAConflictingElection_statute : StatuteAnswer whatIsAConflictingElection where
  citation := "Tex. Civ. Prac. & Rem. Code § 33.012(d)"
  code := .CP
  sect := "33.012"
  words := "If no defendant makes this election or if conflicting elections are made, all defendants \
    are considered to have elected Subsection (c)(1)."
  holding := "Yes. An election of (c)(2) by one defendant and of (c)(1) by another are conflicting \
    elections, so all defendants are considered to have elected (c)(1). The words that an \
    election 'when made' binds all defendants do not let the first filing control, which would \
    leave little for 'conflicting elections' to reach."
  changed := false

def inAdditionToMeaning_statute : StatuteAnswer inAdditionToMeaning where
  citation := "Tex. Civ. Prac. & Rem. Code § 33.013(b)"
  code := .CP
  sect := "33.013"
  words := "jointly and severally liable for the damages recoverable by the claimant under Section \
    33.012"
  holding := "The defendant owes at most the § 33.012 amount as a whole. The joint liability is for the \
    damages the claimant can recover, which already contain the defendant's own share, so \
    adding the (a) share would exceed what is recoverable."
  changed := false

theorem severalShareAfterSettlementCredit_settled : Settled severalShareAfterSettlementCredit := sorry

end CaseLaw

end TxLaw.Rules.CP.ProportionateResponsibility
