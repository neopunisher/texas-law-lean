import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code § 41.008: the cap on exemplary damages

What § 41.008 says about how much may be awarded as exemplary (punitive)
damages against one defendant, read with the definitions of § 41.001. Written
from the official text as downloaded (current through 2025), in three passes:

1. **Types** – the findings the cap is computed from, and the facts (c) and (f) ask about.
2. **The text, clause by clause** – (a), (b)(1)(A), (b)(1)(B), (b)(2), (c), (d), (f).
3. **Statements and proofs** – the cap has a floor of $200,000 and a ceiling of
   twice economic damages plus $750,000, never falls when damages rise, and is
   removed by (c) only when three separate conditions meet.

Money is in cents: `200_000_00` is $200,000.

Three points the words leave open are stated rather than settled quietly, and
a fourth was open until the Supreme Court of Texas answered it.
(b)(1)(B) counts noneconomic damages "found by the jury" although (a) speaks of
"the trier of fact", so a bench trial has two candidate caps
(`bench_trial_has_two_caps`). (b) limits what is "awarded against a defendant"
while (c) and (f) work per "cause of action"; this file applies the cap per
cause of action, and `per_claim_caps_can_exceed_one_per_defendant` shows that
the choice matters. And (b) says an award "may not exceed" the cap without
saying what becomes of a verdict that does; `limited` reduces it to the cap, as
the Supreme Court of Texas did in *Zorrilla v. Aypco Construction II, LLC*
(2015), rendering judgment at the cap (`CaseLaw.excessVerdictReduced_ruling`).

Also checked here: every Penal Code section and chapter that (c) points to is
in the corpus under the name (c) gives it (the `#guard`s in part 3). The list
is introduced as "the following sections", but items (13) and (17) are chapters.

Not modelled: whether exemplary damages may be awarded at all (§§ 41.003–41.005);
actions outside the chapter (§ 41.002(d)) and lower maximums set by other law
(§ 41.002(b)); whether conduct really is "described as a felony" in a listed
section, and at what grade (taken as a fact, not derived from the Penal Code);
whose conduct counts when there are several defendants (§§ 41.005, 41.006);
(e), which keeps the section from the jury; constitutional limits on punitive
awards. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.ExemplaryDamagesCap

/-! ## 1. Types -/

/-- The compensatory findings (a) and (b) work from, for one cause of action
against one defendant (see `Claim`). -/
structure Findings where
  /-- "Economic damages", § 41.001(4): compensation "for actual economic or
  pecuniary loss". In cents. Used by (a) and (b)(1)(A). -/
  economic : Cents
  /-- "Noneconomic damages", § 41.001(12): pain, anguish, loss of consortium
  and "all other nonpecuniary losses". In cents. Used by (b)(1)(B). -/
  noneconomic : Cents := 0
  /-- Whether the trier of fact of (a) was a jury. (b)(1)(B) says "found by the jury". -/
  jury : Bool := true
  deriving DecidableEq, Repr

/-- Culpable mental states in the order of Penal Code § 6.02(d), and `other`
for conduct shown with none of them, such as the "by accident or mistake" of
§§ 49.07 and 49.08. Used by (c) and (d). -/
inductive Mental where
  | intentional | knowing | reckless | criminalNegligence | other
  deriving DecidableEq, Repr

/-- The seventeen items of the list in (c), by subdivision number. -/
inductive Item where
  | c1 | c2 | c3 | c4 | c5 | c6 | c7 | c8 | c9 | c10 | c11 | c12 | c13 | c14 | c15 | c16 | c17
  deriving DecidableEq, Repr

/-- Every item of (c), in order. -/
def Item.all : List Item :=
  [.c1, .c2, .c3, .c4, .c5, .c6, .c7, .c8, .c9, .c10, .c11, .c12, .c13, .c14, .c15, .c16, .c17]

/-- Where each item points in the Penal Code, and the name (c) gives the
target in parentheses. For (c)(7) the name is the part before "but not if". -/
def Item.target : Item → String × String
  | .c1 => ("19.02", "murder")
  | .c2 => ("19.03", "capital murder")
  | .c3 => ("20.04", "aggravated kidnapping")
  | .c4 => ("22.02", "aggravated assault")
  | .c5 => ("22.011", "sexual assault")
  | .c6 => ("22.021", "aggravated sexual assault")
  | .c7 => ("22.04", "injury to a child, elderly individual, or disabled individual")
  | .c8 => ("32.21", "forgery")
  | .c9 => ("32.43", "commercial bribery")
  | .c10 => ("32.45", "misapplication of fiduciary property or property of financial institution")
  | .c11 => ("32.46", "fraudulent securing of document execution")
  | .c12 => ("32.47", "fraudulent destruction, removal, or concealment of writing")
  | .c13 => ("31", "theft")
  | .c14 => ("49.07", "intoxication assault")
  | .c15 => ("49.08", "intoxication manslaughter")
  | .c16 => ("21.02", "continuous sexual abuse of young child or disabled individual")
  | .c17 => ("20A", "trafficking of persons")

/-- (c)(13) and (c)(17) name a chapter; the other fifteen name a section. -/
def Item.isChapter : Item → Bool
  | .c13 | .c17 => true
  | _ => false

/-- The conduct on which the plaintiff bases the claim for exemplary damages,
as (c) asks about it. -/
structure Conduct where
  /-- The item of (c) whose section or chapter describes the conduct. -/
  item : Item
  /-- The grade at which that section or chapter describes the conduct:
  "described as a felony" in (c), and "the punishment level" in (c)(13). -/
  grade : Grade
  /-- How the conduct was committed. (c), (d) -/
  mental : Mental
  /-- (c)(7): "the conduct occurred while providing health care as defined by
  Section 74.001 of this code". -/
  whileProvidingHealthCare : Bool := false
  deriving DecidableEq, Repr

/-- One cause of action against one defendant.

**A choice:** (b) caps "Exemplary damages awarded against a defendant", so its
unit is the defendant, while (c) and (f) take a "cause of action" out of the
section. (b) does not say how the findings of several causes of action, or of
several claimants, against one defendant combine. This file applies the cap to
each cause of action on its own findings and never adds several causes against
one defendant together. `perDefendant` and
`per_claim_caps_can_exceed_one_per_defendant` show the other reading. -/
structure Claim where
  /-- What the trier of fact found. (a), (b) -/
  findings : Findings
  /-- Conduct described in a section or chapter listed in (c), if the claim
  for exemplary damages is based on any. -/
  conduct : Option Conduct := none
  /-- (f): "a cause of action for damages arising from the manufacture of
  methamphetamine as described by Chapter 99". -/
  methManufacture : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 41.001(8): "'Compensatory damages' means economic and noneconomic
damages. The term does not include exemplary damages." -/
def compensatory (x : Findings) : Cents := x.economic + x.noneconomic

/-- (a): the trier of fact determines "the amount of economic damages
separately from the amount of other compensatory damages". This is the second
amount: what is left of compensatory damages once economic damages are set apart. -/
def aOther (x : Findings) : Cents := compensatory x - x.economic

/-- (b)(1)(A): "two times the amount of economic damages" -/
def b1A (x : Findings) : Cents := 2 * x.economic

/-- (b)(1)(B): "an amount equal to any noneconomic damages found by the jury,
not to exceed $750,000". **A choice:** "not to exceed $750,000" is read as
limiting (B) alone, not the sum of (A) and (B); this is the grammatical
reading, since the phrase sits inside (B), before "or (2)". **A choice:** "the
jury" is read as the trier of fact of (a), so a judge's finding counts. See
`b1BJuryOnly`. -/
def b1B (x : Findings) : Cents := min x.noneconomic 750_000_00

/-- (b)(1)(B) word for word: only noneconomic damages "found by the jury"
count, so a finding by a judge sitting without a jury adds nothing. -/
def b1BJuryOnly (x : Findings) : Cents := if x.jury then b1B x else 0

/-- (b)(1): (A) "plus" (B). -/
def b1 (x : Findings) : Cents := b1A x + b1B x

/-- (b)(2): "$200,000" -/
def b2 : Cents := 200_000_00

/-- (b): exemplary damages "may not exceed an amount equal to the greater of"
(1) and (2). -/
def b (x : Findings) : Cents := max (b1 x) b2

/-- (b) with (b)(1)(B) read word for word. -/
def bJuryOnly (x : Findings) : Cents := max (b1A x + b1BJuryOnly x) b2

/-- The other reading of "awarded against a defendant" in (b): one cap for the
defendant, computed on the findings of two causes of action taken together.
Not used by `limit`; it exists to state the open point at `Claim`. -/
def perDefendant (x y : Findings) : Cents :=
  b { economic := x.economic + y.economic, noneconomic := x.noneconomic + y.noneconomic,
      jury := x.jury && y.jury }

/-- (c), opening words: "conduct described as a felony in the following sections". -/
def cFelony (k : Conduct) : Bool := k.grade.isFelony

/-- (c)(7): "but not if the conduct occurred while providing health care" -/
def c7 (k : Conduct) : Bool := !k.whileProvidingHealthCare

/-- (c)(13): Chapter 31 "the punishment level for which is a felony of the
third degree or higher" -/
def c13 (k : Conduct) : Bool := decide (Grade.third ≤ k.grade)

/-- The words an item adds for itself. Only (c)(7) and (c)(13) add any. -/
def cItem (k : Conduct) : Bool :=
  match k.item with
  | .c7 => c7 k
  | .c13 => c13 k
  | _ => true

/-- (d): "intentionally" and "knowingly" have the meanings of Penal Code
§ 6.03(a) and (b). Recklessness, § 6.03(c), and criminal negligence, § 6.03(d),
are neither. -/
def d (m : Mental) : Bool := m == .intentional || m == .knowing

/-- (c): "if, except for Sections 49.07 and 49.08, the conduct was committed
knowingly or intentionally". Items (14) and (15) are those two sections. -/
def cMental (k : Conduct) : Bool := k.item == .c14 || k.item == .c15 || d k.mental

/-- (c): "This section does not apply" when the conduct is described as a
felony in a listed section, with that item's own words met, and was committed
knowingly or intentionally where that is required. -/
def cExcepts (q : Claim) : Bool :=
  match q.conduct with
  | none => false
  | some k => cFelony k && cItem k && cMental k

/-- (f): "This section does not apply to a cause of action for damages arising
from the manufacture of methamphetamine as described by Chapter 99." § 99.006
says the same of § 41.008(b) from the other side. -/
def fExcepts (q : Claim) : Bool := q.methManufacture

/-- Does § 41.008 apply to this cause of action? -/
def applies (q : Claim) : Bool := !cExcepts q && !fExcepts q

/-- The most that may be awarded under this section; `none` when the section
does not apply. `none` means only that § 41.008 sets no limit. **A choice:**
computed per cause of action, as explained at `Claim`. -/
def limit (q : Claim) : Option Cents := if applies q then some (b q.findings) else none

/-- (b): the award "may not exceed" the limit. -/
def withinLimit (q : Claim) (award : Cents) : Bool :=
  match limit q with
  | none => true
  | some cap => award ≤ cap

/-- The award after the limit. (b) forbids an award above the cap but does not
say what becomes of a verdict that exceeds it; here it is reduced to the cap,
as the Supreme Court of Texas held in *Zorrilla* (see
`CaseLaw.excessVerdictReduced_ruling`). Under (e) the jury is never told of the
cap, so such verdicts are to be expected. -/
def limited (q : Claim) (award : Cents) : Cents :=
  match limit q with
  | none => award
  | some cap => min award cap

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CP, "41.008"), (.CP, "41.001"), (.CP, "41.002"), (.CP, "41.003"), (.CP, "41.004"),
   (.CP, "41.005"), (.CP, "41.006"), (.CP, "74.001"), (.CP, "99.001"), (.CP, "99.002"),
   (.CP, "99.006"), (.PE, "6.02"), (.PE, "6.03"), (.PE, "22.04"), (.PE, "31.03"),
   (.PE, "32.21"), (.PE, "32.43"), (.PE, "49.07"), (.PE, "49.08")]

-- Executable checks, not kernel proofs.
-- Every section cited above is in the corpus.
#guard citesExist cites

-- The fifteen sections (c) lists are in the Penal Code, each under the heading
-- (c) gives it in parentheses.
#guard (Item.all.filter (!·.isChapter)).all fun i =>
  (corpus .PE).any fun ch => ch.sections.any fun s =>
    s.label == i.target.1 && s.heading == i.target.2.toUpper

-- The two chapters (c) lists are in the Penal Code under the name (c) gives them.
#guard (Item.all.filter (·.isChapter)).all fun i =>
  (corpus .PE).any fun ch =>
    ch.id == i.target.1 && ch.title == s!"CHAPTER {i.target.1}. {i.target.2.toUpper}"

-- "the following sections": the targets of (c)(13) and (c)(17) are not section labels.
#guard (Item.all.filter (·.isChapter)).all fun i => !citesExist [(.PE, i.target.1)]

/-! ### The amount under (b) -/

-- What (a) has the trier of fact find apart from economic damages is the figure
-- (b)(1)(B) works from: by § 41.001(8), "other compensatory damages" are the
-- noneconomic damages. This holds by the definitions; it is a check, not a finding.
example : aOther { economic := 10_000_00, noneconomic := 30_000_00 } = 30_000_00 := by decide

/-- The cap is never below $200,000, whatever was found. -/
theorem cap_at_least_200k (x : Findings) : 200_000_00 ≤ b x := by
  simp only [b, b1, b1A, b1B, b2, Cents] at *
  omega

/-- The cap is never above twice economic damages plus $750,000. -/
theorem cap_at_most (x : Findings) : b x ≤ 2 * x.economic + 750_000_00 := by
  simp only [b, b1, b1A, b1B, b2, Cents] at *
  omega

/-- More damages of either kind never mean a lower cap. -/
theorem cap_monotone (x y : Findings) (he : x.economic ≤ y.economic)
    (hn : x.noneconomic ≤ y.noneconomic) : b x ≤ b y := by
  simp only [b, b1, b1A, b1B, b2, Cents] at *
  omega

/-- (b)(2) is the cap exactly when (b)(1) comes to $200,000 or less. -/
theorem floor_binds_iff (x : Findings) : b x = 200_000_00 ↔ b1 x ≤ 200_000_00 := by
  simp only [b, b1, b1A, b1B, b2, Cents] at *
  omega

/-- Otherwise (b)(1) is the cap. Between them (b)(1) and (b)(2) leave no gap,
and at exactly $200,000 they agree. -/
theorem formula_binds_iff (x : Findings) : b x = b1 x ↔ 200_000_00 ≤ b1 x := by
  simp only [b, b1, b1A, b1B, b2, Cents] at *
  omega

/-- (b)(2) can raise the cap above (b)(1) only when economic damages are under
$100,000 and noneconomic damages under $200,000. -/
theorem floor_only_helps_small_cases (x : Findings) (h : b1 x < b x) :
    x.economic < 100_000_00 ∧ x.noneconomic < 200_000_00 := by
  simp only [b, b1, b1A, b1B, b2, Cents] at *
  omega

/-- Noneconomic damages beyond $750,000 never change the cap. -/
theorem noneconomic_beyond_750k_is_idle (x y : Findings) (he : x.economic = y.economic)
    (hx : 750_000_00 ≤ x.noneconomic) (hy : 750_000_00 ≤ y.noneconomic) : b x = b y := by
  simp only [b, b1, b1A, b1B, b2, Cents] at *
  omega

/-- A further amount `extra` of economic damages raises the cap by at most twice `extra`. -/
theorem extra_economic_raises_cap_at_most_double (x : Findings) (extra : Cents) :
    b { x with economic := x.economic + extra } ≤ b x + 2 * extra := by
  simp only [b, b1, b1A, b1B, b2, Cents] at *
  omega

/-- A further amount `extra` of noneconomic damages raises the cap by at most `extra`. -/
theorem extra_noneconomic_raises_cap_at_most_once (x : Findings) (extra : Cents) :
    b { x with noneconomic := x.noneconomic + extra } ≤ b x + extra := by
  simp only [b, b1, b1A, b1B, b2, Cents] at *
  omega

/-- **(a) says "trier of fact"; (b)(1)(B) says "found by the jury".** A judge
sitting without a jury finds $100,000 economic and $500,000 noneconomic
damages. Counting the judge's finding, the cap is $700,000; counting only what
a jury found, it is $200,000. Reading (b) with (a) favours the first, and
`b` takes it; the words of (b)(1)(B) alone give the second. § 41.003(d) uses
"jury" the same way ("only if the jury was unanimous"), which read word for
word would bar any exemplary award in a bench trial; but § 41.003(e), "In all
cases where the issue of exemplary damages is submitted to the jury", assumes
some cases are not. Both support reading "jury" as the trier of fact. -/
theorem bench_trial_has_two_caps :
    ∃ x : Findings, x.jury = false ∧ b x = 700_000_00 ∧ bJuryOnly x = 200_000_00 :=
  ⟨{ economic := 100_000_00, noneconomic := 500_000_00, jury := false }, by decide⟩

/-- With a jury the two readings agree. -/
theorem readings_agree_with_a_jury (x : Findings) (h : x.jury = true) : bJuryOnly x = b x := by
  simp [bJuryOnly, b, b1, b1BJuryOnly, h]

/-- The word-for-word reading never gives the higher cap. -/
theorem jury_only_never_higher (x : Findings) : bJuryOnly x ≤ b x := by
  simp only [bJuryOnly, b, b1, b1BJuryOnly, b1A, b1B, b2, Cents]
  split <;> omega

/-- **Per cause of action or per defendant?** Two causes of action against one
defendant, say gross negligence and fraud, both outside (c) and (f), with
$50,000 economic damages found on each. Capped one by one, as `limit` does,
each gets the $200,000 of (b)(2), $400,000 in all; one cap for the defendant on
the combined $100,000 is 2 × $100,000 = $200,000. (b) speaks of what is
"awarded against a defendant"; (c) and (f) of a "cause of action". -/
theorem per_claim_caps_can_exceed_one_per_defendant :
    ∃ x y : Findings, b x + b y = 400_000_00 ∧ perDefendant x y = 200_000_00 :=
  ⟨{ economic := 50_000_00 }, { economic := 50_000_00 }, by decide⟩

/-- Capping each cause of action on its own never allows less in total than one
cap for the defendant on the combined findings. -/
theorem per_defendant_at_most_sum_of_per_claim (x y : Findings) :
    perDefendant x y ≤ b x + b y := by
  simp only [perDefendant, b, b1, b1A, b1B, b2, Cents]
  omega

/-! ### When the section does not apply: (c) and (f) -/

/-- The cap is real exactly when the section applies: every award passes if
and only if (c) or (f) takes the cause of action out of the section. -/
theorem every_award_passes_iff (q : Claim) :
    (∀ award, withinLimit q award = true) ↔ applies q = false := by
  constructor
  · intro h
    have h1 := h (b q.findings + 1)
    cases ha : applies q
    · rfl
    · simp [withinLimit, limit, ha] at h1
      exact absurd h1 (Nat.not_succ_le_self _)
  · intro ha award
    simp [withinLimit, limit, ha]

/-- The reduced award is within the limit, and an award already within it is untouched. -/
theorem limited_is_within (q : Claim) (award : Cents) :
    withinLimit q (limited q award) = true ∧
      (limited q award = award ↔ withinLimit q award = true) := by
  cases h : limit q with
  | none => simp [withinLimit, limited, h]
  | some cap =>
    simp only [withinLimit, limited, h, decide_eq_true_eq, Cents]
    omega

/-- Outside §§ 49.07 and 49.08, (c) is narrower than its list: a listed felony
lifts the cap only if committed intentionally or knowingly. -/
theorem c_needs_knowledge_or_intent (q : Claim) (k : Conduct) (hq : q.conduct = some k)
    (h : cExcepts q = true) (h14 : k.item ≠ .c14) (h15 : k.item ≠ .c15) :
    k.mental = .intentional ∨ k.mental = .knowing := by
  simp [cExcepts, hq, cMental, d, h14, h15] at h
  exact h.2

/-- For §§ 49.07 and 49.08 the mental state makes no difference. -/
theorem intoxication_items_ignore_mental_state (q : Claim) (k : Conduct) (m : Mental)
    (hq : q.conduct = some k) (hi : k.item = .c14 ∨ k.item = .c15) :
    cExcepts { q with conduct := some { k with mental := m } } = cExcepts q := by
  cases hi with
  | inl h => simp [cExcepts, hq, cFelony, cItem, cMental, h]
  | inr h => simp [cExcepts, hq, cFelony, cItem, cMental, h]

/-- A higher grade never brings the cap back, other facts held fixed. -/
theorem higher_grade_keeps_exception (q : Claim) (k : Conduct) (g : Grade)
    (hq : q.conduct = some k) (hg : k.grade ≤ g) (h : cExcepts q = true) :
    cExcepts { q with conduct := some { k with grade := g } } = true := by
  have hg' : k.grade.rank ≤ g.rank := hg
  simp [cExcepts, hq, cFelony, Grade.isFelony] at h
  obtain ⟨⟨hf, hi⟩, hm⟩ := h
  have hi' : cItem { k with grade := g } = true := by
    have h3 : (Grade.third ≤ k.grade) = (Grade.third.rank ≤ k.grade.rank) := rfl
    have h4 : (Grade.third ≤ g) = (Grade.third.rank ≤ g.rank) := rfl
    simp only [cItem, c7, c13, h3, h4] at hi ⊢
    split at hi <;> simp_all <;> omega
  have hm' : cMental { k with grade := g } = true := by simpa [cMental] using hm
  simp [cExcepts, cFelony, Grade.isFelony, hi', hm']
  omega

/-- (c)(7)'s health care words touch no other item. -/
theorem health_care_matters_only_for_c7 (q : Claim) (k : Conduct) (v : Bool)
    (hq : q.conduct = some k) (h : k.item ≠ .c7) :
    cExcepts { q with conduct := some { k with whileProvidingHealthCare := v } } = cExcepts q := by
  have hi : cItem { k with whileProvidingHealthCare := v } = cItem k := by
    simp only [cItem, c13]
    split <;> simp_all
  simp [cExcepts, hq, cFelony, cMental, hi]

/-- **A felony in a listed section is not enough.** Reckless serious bodily
injury to a child is a second degree felony under Penal Code § 22.04(e), and
reckless bodily injury that is not serious a state jail felony under
§ 22.04(f). § 22.04 is item (7), yet the cap stays for both: recklessness is not
knowledge or intent. -/
theorem reckless_injury_to_child_stays_capped :
    applies { findings := { economic := 0 },
              conduct := some { item := .c7, grade := .second, mental := .reckless } } = true := by
  decide

-- § 22.04(f): the reckless state jail felony, bodily injury under (a)(3), stays capped too.
example : applies { findings := { economic := 0 },
                    conduct := some { item := .c7, grade := .stateJail, mental := .reckless } }
    = true := by decide

/-- **Theft is held to a higher line than its neighbours.** An intentional
state jail felony theft (§ 31.03(e)(4)) stays capped, because (c)(13) asks for
third degree or higher; commercial bribery, a state jail felony under
§ 32.43(d), is uncapped at the same grade and mental state. -/
theorem state_jail_theft_capped_but_bribery_not :
    limit { findings := { economic := 20_000_00 },
            conduct := some { item := .c13, grade := .stateJail, mental := .intentional } }
        = some 200_000_00 ∧
    limit { findings := { economic := 20_000_00 },
            conduct := some { item := .c9, grade := .stateJail, mental := .intentional } }
        = none := by
  decide

/-! ### Worked cases -/

-- No economic or noneconomic damages found: the cap is the $200,000 of (b)(2).
example : b { economic := 0 } = 200_000_00 := by decide
-- $50,000 economic and $60,000 noneconomic: (b)(1) is $160,000, so (b)(2) governs.
example : b { economic := 50_000_00, noneconomic := 60_000_00 } = 200_000_00 := by decide
-- $300,000 economic and $2,000,000 noneconomic: 2 × $300,000 + $750,000 = $1,350,000.
example : b { economic := 300_000_00, noneconomic := 2_000_000_00 } = 1_350_000_00 := by decide
-- A $5,000,000 verdict on those findings is reduced to $1,350,000.
example : limited { findings := { economic := 300_000_00, noneconomic := 2_000_000_00 } }
    5_000_000_00 = 1_350_000_00 := by decide
-- The same verdict stands if the claim rests on intentional aggravated assault, (c)(4).
example : limited { findings := { economic := 300_000_00, noneconomic := 2_000_000_00 },
                    conduct := some { item := .c4, grade := .second, mental := .intentional } }
    5_000_000_00 = 5_000_000_00 := by decide
-- Intoxication manslaughter, (c)(15), "by accident or mistake": no cap.
example : limit { findings := { economic := 0 },
                  conduct := some { item := .c15, grade := .second, mental := .other } }
    = none := by decide
-- Forgery graded a Class A misdemeanor by § 32.21(e-1)(2): not "described as a felony".
example : applies { findings := { economic := 0 },
                    conduct := some { item := .c8, grade := .classA, mental := .intentional } }
    = true := by decide
-- Knowing injury to an elderly patient "while providing health care": (c)(7) keeps the cap.
example : applies { findings := { economic := 0 },
                    conduct := some { item := .c7, grade := .first, mental := .knowing,
                                      whileProvidingHealthCare := true } } = true := by decide
-- Methamphetamine manufacture under Chapter 99: (f) removes the cap.
example : limit { findings := { economic := 0 }, methManufacture := true } = none := by decide

/-! ## Questions only case law can settle -/

namespace CaseLaw

/-- `Claim`, `limit` and `per_claim_caps_can_exceed_one_per_defendant` depend on this. -/
def capUnit : OpenQuestion where
  sections := [(.CP, "41.008")]
  question := "§ 41.008(b) caps exemplary damages \"awarded against a defendant\", while (c) and (f) \
    speak of a \"cause of action\". When one defendant faces several causes of action, is the cap \
    computed for each cause of action on its own findings, or once for the defendant on the \
    combined findings?"
  assumed := "Per cause of action (`Claim`, `limit`); the combined reading is `perDefendant`."

/-- `b1B`, `b` and `bench_trial_has_two_caps` depend on this. -/
def juryMeansTrierOfFact : OpenQuestion where
  sections := [(.CP, "41.008"), (.CP, "41.003")]
  question := "§ 41.008(b)(1)(B) counts noneconomic damages \"found by the jury\", while (a) speaks of \
    \"the trier of fact\". In a bench trial, do noneconomic damages found by the judge count toward \
    the cap?"
  assumed := "Yes: \"the jury\" means the trier of fact of (a), so a judge's finding counts (`b1B`, `b`); \
    the word-for-word reading is `b1BJuryOnly` / `bJuryOnly`."

/-- `b1B`, `b`, `cap_at_most` and `noneconomic_beyond_750k_is_idle` depend on this. -/
def limit750Scope : OpenQuestion where
  sections := [(.CP, "41.008")]
  question := "In § 41.008(b)(1), does \"not to exceed $750,000\" limit only the noneconomic amount of \
    (B), or the sum of (A) two times economic damages plus (B)?"
  assumed := "It limits (B) alone: the cap under (b)(1) is 2 × economic damages + min(noneconomic, \
    $750,000) (`b1B`, `b1`)."

/-- `limited` and `limited_is_within` depend on this. -/
def excessVerdictReduced : OpenQuestion where
  sections := [(.CP, "41.008")]
  question := "§ 41.008(b) says exemplary damages \"may not exceed\" the cap but not what becomes of a \
    verdict above it (and (e) keeps the cap from the jury). Is such a verdict reduced to the cap?"
  assumed := "Yes: the award is reduced to the cap (`limited`)."

theorem capUnit_settled : Settled capUnit := sorry
theorem juryMeansTrierOfFact_settled : Settled juryMeansTrierOfFact := sorry

def limit750Scope_statute : StatuteAnswer limit750Scope where
  citation := "Tex. Civ. Prac. & Rem. Code § 41.008(b)(1)"
  code := .CP
  sect := "41.008"
  words := "an amount equal to any noneconomic damages found by the jury, not to exceed $750,000"
  holding := "The $750,000 limit applies to the noneconomic amount in (B) alone. It sits inside \
    paragraph (B), after '(A) two times the amount of economic damages; plus', and qualifies \
    the amount (B) describes."
  changed := false

def excessVerdictReduced_ruling : Ruling excessVerdictReduced where
  citation := "Zorrilla v. Aypco Constr. II, LLC, 469 S.W.3d 143 (Tex. 2015)"
  opinion := 2808162
  court := .highest
  words := "In the absence of a plea and proof of cap-busting conduct, the exemplary damages cap \
    applies as a matter of law. Zorrilla timely claimed the protection of the exemplary damages cap \
    in her motion for new trial. See TEX . R. APP . P. 33. We therefore reverse the court of \
    appeals’ judgment and render judgment capping exemplary damages at $200,000."
  holding := "Yes. The jury awarded $250,000 in exemplary damages on $56,654.15 in economic \
    damages; the cap applies automatically as a matter of law (it need not be pleaded) once the \
    defendant timely invokes it, and the Court rendered judgment reducing the award to the \
    $200,000 cap rather than ordering a new trial."
  changed := false
  currency := "§ 41.008 was amended after the 2015 opinion by H.B. 375 and S.B. 109 (eff. \
    Sept. 1, 2021). Neither changed subsection (b): its current text is word for word the text the \
    Court quoted and applied, and nothing added since says what happens to an excessive verdict, \
    so the answer still applies."

end CaseLaw

end TxLaw.Rules.CP.ExemplaryDamagesCap
