import TxLaw.Rules.Core

/-!
# Agriculture Code §§ 71.059, 71.117, 74.008: civil penalty per violation, per day, and the state–local split

Three sections with the same four subsections, word for word except for the
dollar range in (a):

* § 71.059: "not less than $50 nor more than $1,000 for each violation";
* §§ 71.117 and 74.008: "not less than $250 nor more than $10,000 for each violation".

In each, (a) adds "Each day a violation continues may be considered a separate
violation", and (c) sends penalties to the General Revenue Fund, except that
penalties "recovered in suits first instituted by a local government or
governments" are split 50 percent to General Revenue and 50 percent "equally"
among the local governments that first instituted the suit.

Money is in cents (`50_00` is $50), typed `Nat` rather than Core's `Cents`
(an abbreviation of `Nat`) because `omega` does not see through the abbreviation.

What is modelled:
* the per-violation range of each section, and the range of lawful totals for
  one violation continuing a number of days (`aTotalAllowed`, `floorFor`,
  `ceilingFor`);
* that the totals allowed for `k` violations are exactly the sums of `k`
  per-violation amounts (`sum_in_band`, `band_reachable`);
* the split under (c) in whole cents (`grShare`, `localEach`).

Stated as theorems rather than settled quietly:
* the two ranges overlap but neither contains the other: $50 is a lawful penalty
  under § 71.059 and not under § 71.117 (`ranges_overlap_not_nested`);
* "may be considered" leaves the number of violations for a continuing
  violation to the tribunal, so the floor for a multi-day violation is $50 or
  $50 per day (`may_leaves_floor_open`);
* the two sentences of (c) give two answers for a locally instituted suit; the
  second, specific sentence is read as governing (`c_sentences_give_two_answers`);
* rounding when the recovery does not divide evenly into cents (`grShare`,
  `rounding_witness`).

Not modelled: what is a violation of each subchapter or its rules; (b), who
must file the suit on the department's request; (d), injunctive relief and its
venue; whether a suit filed by a county or district attorney under (b) is one
"first instituted by a local government" (the text is silent; the caller says,
through `Recovery.localFirst`); which
governments "first" instituted a suit when several file at different times
(taken as an input).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.AG.AgCivilPenaltySplitTemplate

/-! ## 1. Types -/

/-- The three sections that use the template. -/
inductive Section where
  | s71_059 | s71_117 | s74_008
  deriving DecidableEq, Repr

/-- One violation, as (a) asks about it. -/
structure Violation where
  /-- Days the violation continued, counting the day it began. (a), second
  sentence: "Each day a violation continues". A violation has at least one day;
  theorems that need this take `1 ≤ days` as a hypothesis. -/
  days : Nat := 1
  deriving DecidableEq, Repr

/-- A recovery, as (c) asks about it. -/
structure Recovery where
  /-- Civil penalties recovered in the suit, in cents. (c) -/
  amount : Nat
  /-- How many local governments "first instituting the suit"; `0` if the suit
  was not first instituted by a local government. (c), second sentence. -/
  localFirst : Nat := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (a): "not less than $50" (§ 71.059); "not less than $250" (§§ 71.117, 74.008). -/
def aMin : Section → Nat
  | .s71_059 => 50_00
  | .s71_117 | .s74_008 => 250_00

/-- (a): "nor more than $1,000" (§ 71.059); "nor more than $10,000" (§§ 71.117, 74.008). -/
def aMax : Section → Nat
  | .s71_059 => 1_000_00
  | .s71_117 | .s74_008 => 10_000_00

/-- (a), first sentence: a lawful penalty "for each violation". -/
def aPerViolation (s : Section) (amt : Nat) : Bool := aMin s ≤ amt && amt ≤ aMax s

/-- (a), second sentence: "Each day a violation continues may be considered a
separate violation". The days may be counted as one violation, as one per day,
or anything between; so `k` violations are allowed for `1 ≤ k ≤ days`.
**A choice:** grouping some days and not others is allowed, since the text
permits each day to be separate without requiring all to be. -/
def aCountAllowed (v : Violation) (k : Nat) : Bool := 1 ≤ k && k ≤ v.days

/-- (a), both sentences: a total penalty for a continuing violation is lawful
if it is counted as `k` allowed violations and lies between `k` minimums and
`k` maximums (see `sum_in_band`, `band_reachable` for why that is the same as a
sum of `k` lawful per-violation penalties). -/
def aTotalAllowed (s : Section) (v : Violation) (k : Nat) (total : Nat) : Bool :=
  aCountAllowed v k && k * aMin s ≤ total && total ≤ k * aMax s

/-- The lowest lawful total for one continuing violation: the days counted as
one violation, at the minimum. -/
def floorFor (s : Section) (_v : Violation) : Nat := aMin s

/-- The lowest total if every day is counted separately. -/
def perDayFloor (s : Section) (v : Violation) : Nat := v.days * aMin s

/-- The highest lawful total for one continuing violation: every day counted
separately, at the maximum. -/
def ceilingFor (s : Section) (v : Violation) : Nat := v.days * aMax s

/-- (c), first sentence: "A civil penalty collected under this section shall be
deposited in the state treasury to the credit of the General Revenue Fund." -/
def c1_toGR (r : Recovery) : Nat := r.amount

/-- (c), second sentence, condition: "suits first instituted by a local
government or governments". -/
def c2_applies (r : Recovery) : Bool := 0 < r.localFirst

/-- (c), second sentence: "the other 50 percent equally to the local government
or governments first instituting the suit". Each one's share, in whole cents.
**A choice:** the local half is taken as `amount / 2` rounded down, and each
government's share is that divided equally, rounded down; the text speaks in
percentages and says nothing about fractions of a cent. -/
def localEach (r : Recovery) : Nat := r.amount / 2 / r.localFirst

/-- What General Revenue receives. Under the second sentence, "50 percent of
the recovery to be paid to the General Revenue Fund"; otherwise the whole, by
the first sentence. **A choice:** any cent left over by rounding `localEach`
down goes to General Revenue, so the shares add up exactly to the recovery
(`shares_sum`). **A choice:** where the second sentence applies it governs
over the first (`c_sentences_give_two_answers`). -/
def grShare (r : Recovery) : Nat :=
  if c2_applies r then r.amount - r.localFirst * localEach r else c1_toGR r

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.AG, "71.059"), (.AG, "71.117"), (.AG, "74.008"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The ranges -/

/-- **The ranges overlap but are not nested.** $50 is a lawful penalty per
violation under § 71.059 and not under § 71.117 or § 74.008; $10,000 is the
reverse. They share only $250 to $1,000 (`ranges_meet_on`). -/
theorem ranges_overlap_not_nested :
    aPerViolation .s71_059 50_00 = true ∧ aPerViolation .s71_117 50_00 = false ∧
    aPerViolation .s71_117 10_000_00 = true ∧ aPerViolation .s71_059 10_000_00 = false := by
  simp [aPerViolation, aMin, aMax]

/-- The common part of the two ranges is exactly $250 to $1,000. -/
theorem ranges_meet_on (amt : Nat) :
    (aPerViolation .s71_059 amt && aPerViolation .s71_117 amt) = true ↔
      250_00 ≤ amt ∧ amt ≤ 1_000_00 := by
  simp only [aPerViolation, Bool.and_eq_true, decide_eq_true_eq]
  simp only [aMin, aMax]
  omega

/-! ### Totals for a continuing violation -/

/-- The sum of any list of lawful per-violation penalties lies between
`k` minimums and `k` maximums, `k` the number of violations. -/
theorem sum_in_band (s : Section) (amts : List Nat)
    (h : ∀ a ∈ amts, aPerViolation s a = true) :
    amts.length * aMin s ≤ amts.sum ∧ amts.sum ≤ amts.length * aMax s := by
  induction amts with
  | nil => simp
  | cons a t ih =>
    have ha := h a (by simp)
    have ht := ih (fun b hb => h b (by simp [hb]))
    simp only [aPerViolation, Bool.and_eq_true, decide_eq_true_eq] at ha
    simp only [List.length_cons, List.sum_cons, Nat.succ_mul]
    omega

/-- Conversely, every total between `k` minimums and `k` maximums is the sum of
`k` lawful per-violation penalties: `r` of them at `q + 1` and the rest at `q`,
where `q`, `r` are the quotient and remainder of the total by `k`. -/
theorem band_reachable (s : Section) (k total : Nat) (hk : 1 ≤ k)
    (hlo : k * aMin s ≤ total) (hhi : total ≤ k * aMax s) :
    ∃ amts : List Nat, amts.length = k ∧ amts.sum = total ∧
      ∀ a ∈ amts, aPerViolation s a = true := by
  have hdm := Nat.div_add_mod total k
  have hmod := Nat.mod_lt total (show k > 0 by omega)
  generalize total / k = q at hdm
  generalize total % k = r at hdm hmod
  -- q is at least the minimum, and q + 1 at most the maximum when r > 0.
  have hq : aMin s ≤ q := by
    apply Nat.le_of_not_lt; intro hc
    have h1 := Nat.mul_le_mul_left k (Nat.succ_le_of_lt hc)
    rw [Nat.mul_succ] at h1
    omega
  have hq' : q ≤ aMax s := by
    apply Nat.le_of_not_lt; intro hc
    have h1 := Nat.mul_le_mul_left k (Nat.succ_le_of_lt hc)
    rw [Nat.mul_succ] at h1
    omega
  have hq1 : 0 < r → q + 1 ≤ aMax s := by
    intro hr
    apply Nat.le_of_not_lt; intro hc
    have h1 := Nat.mul_le_mul_left k (Nat.le_of_lt_succ hc)
    omega
  have hsplit : (k - r) * q + r * q = k * q := by
    rw [← Nat.add_mul, Nat.sub_add_cancel (by omega)]
  refine ⟨List.replicate r (q + 1) ++ List.replicate (k - r) q, ?_, ?_, ?_⟩
  · simp; omega
  · simp only [List.sum_append, List.sum_replicate_nat, Nat.mul_succ]
    omega
  · intro a ha
    simp only [List.mem_append, List.mem_replicate] at ha
    simp only [aPerViolation, Bool.and_eq_true, decide_eq_true_eq]
    rcases ha with ⟨hr, rfl⟩ | ⟨_, rfl⟩
    · exact ⟨by omega, hq1 (by omega)⟩
    · exact ⟨hq, hq'⟩

/-- Every lawful total for a continuing violation lies between `floorFor` and
`ceilingFor`, and both ends are themselves lawful (for a violation of at least
one day). -/
theorem floor_and_ceiling (s : Section) (v : Violation) (hd : 1 ≤ v.days) :
    (∀ k total, aTotalAllowed s v k total = true →
        floorFor s v ≤ total ∧ total ≤ ceilingFor s v) ∧
    aTotalAllowed s v 1 (floorFor s v) = true ∧
    aTotalAllowed s v v.days (ceilingFor s v) = true := by
  refine ⟨?_, ?_, ?_⟩
  · intro k total h
    simp only [aTotalAllowed, aCountAllowed, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨⟨hk1, hkd⟩, hlo⟩, hhi⟩ := h
    have h1 : 1 * aMin s ≤ k * aMin s := Nat.mul_le_mul_right _ hk1
    have h2 : k * aMax s ≤ v.days * aMax s := Nat.mul_le_mul_right _ hkd
    simp only [floorFor, ceilingFor]
    omega
  · have hm : aMin s ≤ aMax s := by cases s <;> simp [aMin, aMax]
    simp [aTotalAllowed, aCountAllowed, floorFor, hd, hm]
  · have hm : aMin s ≤ aMax s := by cases s <;> simp [aMin, aMax]
    simp [aTotalAllowed, aCountAllowed, ceilingFor, hd, Nat.mul_le_mul_left _ hm]

/-- The maximum is monotone in days: a violation that continues longer never
has a lower ceiling. -/
theorem ceiling_monotone (s : Section) (v w : Violation) (h : v.days ≤ w.days) :
    ceilingFor s v ≤ ceilingFor s w := Nat.mul_le_mul_right _ h

/-- **"May" leaves the count open.** A § 71.059 violation that continues three
days can lawfully draw $50 (counted as one violation) or must draw at least
$150 (counted per day). The text gives the tribunal both; it is a discretion,
not a defect. -/
theorem may_leaves_floor_open :
    aTotalAllowed .s71_059 { days := 3 } 1 50_00 = true ∧
    aTotalAllowed .s71_059 { days := 3 } 3 50_00 = false ∧
    perDayFloor .s71_059 { days := 3 } = 150_00 := by
  simp [aTotalAllowed, aCountAllowed, perDayFloor, aMin, aMax]

/-- A violation cannot be split into more violations than it has days. -/
theorem no_more_violations_than_days (s : Section) (v : Violation) (k total : Nat)
    (h : v.days < k) : aTotalAllowed s v k total = false := by
  simp [aTotalAllowed, aCountAllowed]
  omega

/-! ### The split under (c) -/

/-- The shares add up exactly to the recovery: General Revenue's share plus
each local government's share times their number. -/
theorem shares_sum (r : Recovery) : grShare r + r.localFirst * localEach r = r.amount := by
  have hle : r.localFirst * localEach r ≤ r.amount := by
    have := Nat.mul_div_le (r.amount / 2) r.localFirst
    unfold localEach
    omega
  unfold grShare c1_toGR c2_applies
  split
  · omega
  · have : r.localFirst = 0 := by simp_all
    simp [this]

/-- General Revenue never gets less than half, and rounding gives it at most
`localFirst` cents more than half (one cent for an odd recovery, plus less than
one cent per local government). -/
theorem gr_about_half (r : Recovery) (h : c2_applies r = true) :
    r.amount ≤ 2 * grShare r ∧ 2 * grShare r ≤ r.amount + 2 * r.localFirst := by
  simp only [c2_applies, decide_eq_true_eq] at h
  have hdm : r.localFirst * localEach r + (r.amount / 2) % r.localFirst = r.amount / 2 :=
    Nat.div_add_mod _ _
  have hmod := Nat.mod_lt (r.amount / 2) h
  have hg : grShare r = r.amount - r.localFirst * localEach r := by
    simp [grShare, c2_applies, h]
  rw [hg]
  omega

/-- When the recovery is an exact multiple of twice the number of local
governments, the split is exact: half to General Revenue, the other half in
equal shares. -/
theorem exact_when_divisible (m t : Nat) (hm : 0 < m) :
    localEach { amount := 2 * m * t, localFirst := m } = t ∧
    grShare { amount := 2 * m * t, localFirst := m } = m * t := by
  have hl : localEach { amount := 2 * m * t, localFirst := m } = t := by
    simp only [localEach]
    rw [Nat.mul_assoc, Nat.mul_div_cancel_left _ (by decide), Nat.mul_div_cancel_left _ hm]
  refine ⟨hl, ?_⟩
  simp only [grShare, c2_applies, hm, decide_true, ite_true, hl]
  rw [Nat.mul_assoc]
  omega

/-- More local governments sharing means no larger share for each. -/
theorem more_locals_less_each (amt m n : Nat) (h : m ≤ n) (hm : 0 < m) :
    localEach { amount := amt, localFirst := n } ≤ localEach { amount := amt, localFirst := m } := by
  simp only [localEach]
  exact Nat.div_le_div_left h hm

/-- **The two sentences of (c) give two answers.** For $1,000 recovered in a
suit first instituted by one county, the first sentence ("A civil penalty
collected under this section shall be deposited ... to the credit of the
General Revenue Fund") sends all of it to General Revenue; the second sends
half. Gov't Code § 311.026(a) asks that both be given effect if possible, and
reading the second sentence as an exception to the first does so, so this is a
choice recorded in `grShare`, not a defect. -/
theorem c_sentences_give_two_answers :
    ∃ r : Recovery, c2_applies r = true ∧ c1_toGR r = 1_000_00 ∧ grShare r = 500_00 :=
  ⟨{ amount := 1_000_00, localFirst := 1 }, by decide⟩

/-- **Rounding matters, and the text is silent on it.** $10.01 recovered in a
suit first instituted by three cities: exact shares would be $5.005 to General
Revenue and $1.668... to each city. With the rounding chosen in `grShare`, each
city gets $1.66 and General Revenue $5.03. -/
theorem rounding_witness :
    localEach { amount := 10_01, localFirst := 3 } = 1_66 ∧
    grShare { amount := 10_01, localFirst := 3 } = 5_03 := by decide

/-! ### Worked cases -/

-- A § 74.008 violation continuing 30 days: up to $300,000.
example : ceilingFor .s74_008 { days := 30 } = 300_000_00 := by simp [ceilingFor, aMax]
-- § 71.059, 10 days counted as 10 violations at $400 each: $4,000 is lawful.
example : aTotalAllowed .s71_059 { days := 10 } 10 4_000_00 = true := by
  simp [aTotalAllowed, aCountAllowed, aMin, aMax]
-- § 71.117: $200 for one violation is below the floor.
example : aPerViolation .s71_117 200_00 = false := by simp [aPerViolation, aMin, aMax]
-- $9,000 recovered in a suit first instituted by a county and a city: $4,500 to
-- General Revenue, $2,250 to each.
example : grShare { amount := 9_000_00, localFirst := 2 } = 4_500_00 ∧
    localEach { amount := 9_000_00, localFirst := 2 } = 2_250_00 := by
  simp [grShare, localEach, c2_applies]
-- The attorney general's suit: all to General Revenue.
example : grShare { amount := 9_000_00 } = 9_000_00 := by simp [grShare, c2_applies, c1_toGR]

namespace CaseLaw

/-- `aCountAllowed`, `aTotalAllowed`, `floorFor`, `floor_and_ceiling` depend on this. -/
def partialGroupingOfDays : OpenQuestion where
  sections := [(.AG, "71.059"), (.AG, "71.117"), (.AG, "74.008")]
  question := "Under (a), second sentence (\"Each day a violation continues may be considered a \
    separate violation\"), may a tribunal count some days of a continuing violation separately \
    and group others, or must it count either one violation or one per day?"
  assumed := "Any number of violations from 1 to the number of days may be counted \
    (`aCountAllowed`, `aTotalAllowed`)."

/-- `localEach`, `grShare`, `shares_sum`, `gr_about_half`, `rounding_witness` depend on this. -/
def fractionalCentSplit : OpenQuestion where
  sections := [(.AG, "71.059"), (.AG, "71.117"), (.AG, "74.008")]
  question := "Under (c), second sentence, when 50 percent of the recovery, or its equal division \
    among the local governments first instituting the suit, is not a whole number of cents, \
    how is the fraction allocated?"
  assumed := "The local half is rounded down, each local government's equal share is rounded \
    down, and every leftover cent goes to the General Revenue Fund (`localEach`, `grShare`)."

/-- `grShare` and `c_sentences_give_two_answers` depend on this. -/
def secondSentenceGoverns : OpenQuestion where
  sections := [(.AG, "71.059"), (.AG, "71.117"), (.AG, "74.008"), (.GV, "311.026")]
  question := "For penalties recovered in a suit first instituted by a local government, does \
    (c)'s second sentence (50 percent to General Revenue, 50 percent to the local governments) \
    displace the first sentence (all penalties collected deposited to General Revenue)?"
  assumed := "Yes: the second sentence is read as an exception to the first, under Gov't Code \
    § 311.026 (`grShare`)."

theorem partialGroupingOfDays_settled : Settled partialGroupingOfDays := sorry
theorem fractionalCentSplit_settled : Settled fractionalCentSplit := sorry

def secondSentenceGoverns_statute : StatuteAnswer secondSentenceGoverns where
  citation := "Tex. Agric. Code §§ 71.059(c), 71.117(c), 74.008(c)"
  code := .AG
  sect := "71.059"
  words := "All civil penalties recovered in suits first instituted by a local government or \
    governments under this section shall be equally divided between the State of Texas and the \
    local government or governments"
  holding := "Yes. In a suit first instituted by a local government, the 50/50 split applies in place of \
    the all-to-General-Revenue sentence. The second sentence names exactly that class of suits \
    and says 'All civil penalties' recovered in them are divided, so any other reading would \
    leave it with no effect. Gov't Code § 311.026 (applied through Agric. Code § 1.002) gives \
    the same result. §§ 71.117(c) and 74.008(c) use the same words."
  changed := false

end CaseLaw

end TxLaw.Rules.AG.AgCivilPenaltySplitTemplate
