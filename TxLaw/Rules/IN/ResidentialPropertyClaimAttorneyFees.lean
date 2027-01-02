import TxLaw.Rules.Core

/-!
# Insurance Code §§ 542A.003, 542A.007: presuit notice and the attorney's-fee formula

Chapter 542A governs actions on first-party property claims caused by forces
of nature (§§ 542A.001(2), 542A.002). Written from the official text as
downloaded (current through 2025), in three passes: the facts the sections ask
about, the text clause by clause, and what follows from it.

Modelled:
* § 542A.003(a)–(e): the 61-day presuit notice, its contents, the copy rule for
  representatives, the two excuses, and dismissal of a suit the notice
  recipient races to file against the claimant;
* § 542A.007(a)–(d): the "lesser of" three amounts, the 0.8 and 0.2 cliffs on
  the ratio judgment ÷ amount demanded, and the fee cut-off after a pleading
  that timely notice stating an amount was not given.

Ratios are never computed as fractions: "≥ 0.8" is `4 · demand ≤ 5 · judgment`
and "< 0.2" is `5 · judgment < demand`, exact in `Nat`. Money in cents, a day as
its calendar number (`Day.n`), so that its weekday can be read off it. Chapter
311, Government Code, applies through § 30.002: if the 30th day for the (d)
pleading is a Saturday, Sunday or legal holiday, the period runs on to the next
day that is none of those (§ 311.014(b)). The (a)(3) amount is rounded down to the cent; that is a
representation, worth under one cent, not a reading of the law.

(a) states the most that "may be awarded"; (b) says what the court "shall
award"; (c) what it "may not award". `feeAward` therefore returns the maximum
the court may award under (a)–(c); when (b) holds that amount is also
mandatory.

What the text leaves open is stated, not settled quietly:
* (a)(3)(A) divides by the amount "in a notice given under this chapter", and
  says nothing when no amount was stated, as when notice was excused under
  § 542A.003(d): dropping (a)(3) and counting it as zero give different
  ceilings (`no_divisor_readings_differ`);
* (b)(2) asks whether the fees are "limited by this section"; if (a)'s own
  "lesser of" counts, (b) never raises the amount above (a)'s ceiling, though
  it still makes the award mandatory (`b_raises_no_ceiling_if_a_counts`), and
  (b)(1)'s 0.8 threshold is implied by (b)(2) (`b1_inert_if_a_counts`); the two
  readings differ (`b_readings_differ`);
* (d) cuts off post-pleading fees but does not say whether that is done before
  the (a)(3) multiplication or as a cap after it (`d_readings_differ`).

**A choice:** § 311.014(b) is applied to the (d) pleading deadline only. The
61 days of § 542A.003(a) and § 542A.007(d), counted back from filing, and the
window of § 542A.003(e) are counted without it.

**A choice:** in (b), the subject of (1)–(3) is grammatically "the amount
calculated under Subsection (a)(3)(A)", the ratio. This file reads (b)(2) "not
limited by this section or another law" and (b)(3) "otherwise recoverable
under law" as conditions on the fees, since only fees, not a ratio, can be
"limited" or "recoverable".

On this file's reading of (b)(2), (b) and (c) both depart from the "lesser of"
in (a) (`b_departs_from_lesser_of`, `c_departs_from_lesser_of`); that is not a
conflict, because (a) opens "Except as otherwise provided by this section".

Not modelled: whether the action is one "to which this chapter applies"
(§§ 542A.001–.002); § 542A.003(f)–(h); inspection and abatement
(§§ 542A.004–.005, read only to compare the 30-day pleading deadline);
§ 542A.006(d), which switches off § 542A.007(a)–(c) when an electing insurer
withholds its agent from deposition; what fees are "reasonable and
necessary"; several notices for one claim. Not legal advice.
-/

namespace TxLaw.Rules.IN.ResidentialPropertyClaimAttorneyFees

/-! ## 1. Types -/

/-- A presuit notice given by the claimant. -/
structure Notice where
  /-- The day the notice is given. § 542A.003(a), (e)(1); § 542A.007(d). -/
  day : Nat
  /-- "a statement of the acts or omissions giving rise to the claim". § 542A.003(b)(1) -/
  statesActs : Bool := true
  /-- "the specific amount alleged to be owed by the insurer", in cents; `0`
  if no amount is stated. § 542A.003(b)(2); also the divisor of § 542A.007(a)(3)(A).
  **A choice:** a stated amount of $0 is treated as no amount stated: it could
  not serve as the (a)(3)(A) divisor, and a claimant alleging nothing owed
  states no claim for damage. -/
  amountOwed : Nat := 0
  /-- The attorney's fees incurred to date, from contemporaneous time records. § 542A.003(b)(3) -/
  statesFees : Bool := true
  /-- Given by an attorney or other representative. § 542A.003(c) -/
  byRepresentative : Bool := false
  /-- A copy was provided to the claimant. § 542A.003(c)(1) -/
  copyToClaimant : Bool := false
  /-- The notice says a copy was provided to the claimant. § 542A.003(c)(2) -/
  saysCopyProvided : Bool := false
  deriving DecidableEq, Repr

/-- The claimant's action, and what was found at trial. -/
structure Action where
  /-- The day the claimant files the action. § 542A.003(a); § 542A.007(d) -/
  filingDay : Nat
  /-- The presuit notice, if any was given. -/
  notice : Option Notice := none
  /-- A reasonable basis to believe limitations would run first. § 542A.003(d)(1) -/
  limitationsRisk : Bool := false
  /-- The action is asserted as a counterclaim. § 542A.003(d)(2) -/
  counterclaim : Bool := false
  /-- The judgment for damage to or loss of covered property, in cents. § 542A.007(a)(3)(A) -/
  judgment : Nat
  /-- Reasonable and necessary fees found by the trier of fact, incurred on or
  before the day of a § 542A.007(d) pleading (all of them if there is none).
  § 542A.007(a)(1), (a)(3)(B), (b), (d) -/
  feesToPlea : Nat
  /-- Such fees incurred after the day of the § 542A.007(d) pleading. § 542A.007(d) -/
  feesAfterPlea : Nat := 0
  /-- Fees that may be awarded under other applicable law. § 542A.007(a)(2) -/
  otherLaw : Nat
  /-- The fees are "otherwise recoverable under law". § 542A.007(b)(3)
  **A choice:** kept as a separate fact from `otherLaw` ((a)(2)), so the two
  can disagree: `false` here with `otherLaw > 0` still lets (a) give a positive
  ceiling; only (b)'s mandate is lost. Users should keep them consistent. -/
  otherwiseRecoverable : Bool := true
  /-- The day the defendant files its original answer. § 542A.007(d) -/
  answerDay : Nat := 0
  /-- The day the defendant files a § 542A.007(d) pleading, if it does. -/
  pleaDay : Option Nat := none
  /-- The days that are legal holidays. Government Code § 311.014(b); weekends
  need not be listed. -/
  holidays : List Nat := []
  deriving DecidableEq, Repr

/-- A suit "relating to the claim" filed by someone else. § 542A.003(e) -/
structure OtherSuit where
  /-- The day it is commenced. (e)(1) -/
  commenced : Nat
  /-- Brought by a person to whom presuit notice was given. (e)(2) -/
  byRecipient : Bool := true
  /-- Brought against the claimant who gave the notice. (e)(3) -/
  againstClaimant : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

namespace S003

/-- (a): notice "not later than the 61st day before the date a claimant files
an action". The 61st day before day `f` is `f - 61`. -/
def a (n : Notice) (filingDay : Nat) : Bool := n.day + 61 ≤ filingDay

/-- (b)(1): "a statement of the acts or omissions giving rise to the claim" -/
def b1 (n : Notice) : Bool := n.statesActs

/-- (b)(2): "the specific amount alleged to be owed by the insurer" -/
def b2 (n : Notice) : Bool := 0 < n.amountOwed

/-- (b)(3): "the amount of reasonable and necessary attorney's fees incurred" -/
def b3 (n : Notice) : Bool := n.statesFees

/-- (c): a representative "shall" (1) give the claimant a copy and (2) say so in the notice. -/
def c (n : Notice) : Bool := !n.byRepresentative || (n.copyToClaimant && n.saysCopyProvided)

/-- A notice "in accordance with this section": (a), (b) and (c). -/
def complies (n : Notice) (filingDay : Nat) : Bool := a n filingDay && b1 n && b2 n && b3 n && c n

/-- (d)(1): "insufficient time to give the presuit notice before the limitations period will expire" -/
def d1 (x : Action) : Bool := x.limitationsRisk

/-- (d)(2): "the action is asserted as a counterclaim" -/
def d2 (x : Action) : Bool := x.counterclaim

/-- (d): "A presuit notice under Subsection (a) is not required" -/
def d (x : Action) : Bool := d1 x || d2 x

/-- (e): the court "shall dismiss without prejudice" a suit (1) commenced
"before the 61st day after the date the claimant provides presuit notice",
(2) by a recipient, (3) against the claimant. -/
def e (noticeDay : Nat) (s : OtherSuit) : Bool :=
  s.commenced < noticeDay + 61 && s.byRecipient && s.againstClaimant

end S003

/-- The amount demanded in the notice, the divisor of § 542A.007(a)(3)(A);
`0` when no notice stating an amount was given. **A choice:** any notice
counts, timely or not. The text supports counting a late notice: § 542A.005(e)(1)
runs abatement to "the 60th day after the date a notice complying with Section
542A.003 is given", which contemplates such a notice given while the action is
pending. When no amount was stated at all, see `feeAward`. -/
def demand (x : Action) : Nat :=
  match x.notice with
  | some n => n.amountOwed
  | none => 0

namespace S007

/-- (a)(3): (A) judgment ÷ amount demanded, (B) times the fees found;
rounded down to the cent. -/
def a3 (judgment demanded fees : Nat) : Nat := judgment * fees / demanded

/-- (b)(1): the (a)(3)(A) ratio "is greater than or equal to 0.8". -/
def b1 (judgment demanded : Nat) : Bool := 4 * demanded ≤ 5 * judgment

/-- (b)(2): the fees are "not limited by this section or another law".
**A choice:** "another law" limits them when the (a)(2) amount is below the
fees found. Whether (a)'s own "lesser of" is a limit "by this section" is left
as a parameter: `aCounts = false` is the reading this file adopts. With `true`,
(b) adds only a duty to award, never a larger amount
(`b_raises_no_ceiling_if_a_counts`), and (b)(1)'s 0.8 threshold is implied by
(b)(2) itself (`b1_inert_if_a_counts`), so the 0.8 figure would do no work.
**A choice:** (b)(2) is read as a condition on the fees, though its grammatical
subject is the (a)(3)(A) ratio (see the module note). -/
def b2 (aCounts : Bool) (judgment demanded fees otherLaw : Nat) : Bool :=
  fees ≤ otherLaw && (!aCounts || fees ≤ a3 judgment demanded fees)

/-- (b): the court "shall award ... the full amount" if (1), (2) and (3) hold.
**A choice:** (2) and (3) grammatically modify "the amount calculated under
Subsection (a)(3)(A)"; they are read as conditions on the fees, since only the
fees can be "limited" or "recoverable". `recoverable` is (3). -/
def b (aCounts : Bool) (judgment demanded fees otherLaw : Nat) (recoverable : Bool) : Bool :=
  b1 judgment demanded && b2 aCounts judgment demanded fees otherLaw && recoverable

/-- (c): no fees "if the amount calculated under Subsection (a)(3)(A) is less than 0.2". -/
def c (judgment demanded : Nat) : Bool := 5 * judgment < demanded

/-- (d), timing: the defendant was not given notice stating the amount "at
least 61 days before the date the action was filed", counted as the days
between them. -/
def dNotGiven (x : Action) : Bool :=
  match x.notice with
  | some n => !(S003.b2 n && 61 ≤ x.filingDay - n.day)
  | none => true

/-- (d), the last day for the pleading: "the 30th day after the date the
defendant files an original answer", or, if that is "a Saturday, Sunday, or
legal holiday", "the next day that is not" one (Government Code § 311.014(b),
applied by Insurance Code § 30.002). -/
def dLastDay (x : Action) : Nat :=
  ((⟨x.answerDay + 30⟩ : Day).rollPast fun d => isWeekend d || x.holidays.contains d.n).n

/-- (d): the defendant "was entitled to" notice (no § 542A.003(d) excuse), was
not given it, and pleaded so "not later than the 30th day after" its original
answer (`dLastDay`). **A choice:** the text does not say what follows from a late pleading;
a pleading filed after the last day is treated as not a pleading under this
subsection, so there is no cut-off. -/
def d (x : Action) : Bool :=
  !S003.d x && dNotGiven x &&
    match x.pleaDay with
    | some p => p ≤ dLastDay x
    | none => false

/-- The fees the court may consider. **A choice:** when (d) applies, the fees
incurred after the pleading are removed before (a)–(c) are applied, so they
drop out of (a)(1) and of (a)(3)(B) alike. The other reading, a cap applied
after, is `awardCapped`. -/
def fees (x : Action) : Nat :=
  if d x then x.feesToPlea else x.feesToPlea + x.feesAfterPlea

end S007

/-- § 542A.007(a)–(c) on the numbers: the **maximum the court may award**. (a)
sets what "may be awarded"; when (b) holds (`S007.b`, with a divisor and (c)
not triggered) the result is also the amount the court "shall award"; when (c)
holds it is `0` because the court "may not award" fees. Below the 0.8 cliff
the court may award less than the result.
**A choice:** when no amount was demanded the (a)(3) ratio has no divisor;
then (a)(3), (b) and (c) drop out and the ceiling is the lesser of (a)(1) and
(a)(2). The other reading, (a)(3) counted as zero, is `feeAwardNoDivisorZero`. -/
def feeAward (aCounts : Bool) (judgment demanded fees otherLaw : Nat) (recoverable : Bool) :
    Nat :=
  if demanded = 0 then min fees otherLaw
  else if S007.c judgment demanded then 0
  else if S007.b aCounts judgment demanded fees otherLaw recoverable then fees
  else min (min fees otherLaw) (S007.a3 judgment demanded fees)

/-- The other reading of a missing divisor: (a)(3) cannot be calculated, so
it counts as zero and the "lesser of" is zero. -/
def feeAwardNoDivisorZero (aCounts : Bool) (judgment demanded fees otherLaw : Nat)
    (recoverable : Bool) : Nat :=
  if demanded = 0 then 0 else feeAward aCounts judgment demanded fees otherLaw recoverable

/-- The maximum award under this file's readings (mandatory when (b) holds). -/
def award (x : Action) : Nat :=
  feeAward false x.judgment (demand x) (S007.fees x) x.otherLaw x.otherwiseRecoverable

/-- The maximum award if (a)'s "lesser of" counts as a limit "by this section"
in (b)(2). -/
def awardIfACounts (x : Action) : Nat :=
  feeAward true x.judgment (demand x) (S007.fees x) x.otherLaw x.otherwiseRecoverable

/-- The maximum award if a missing divisor makes (a)(3) zero. -/
def awardNoDivisorZero (x : Action) : Nat :=
  feeAwardNoDivisorZero false x.judgment (demand x) (S007.fees x) x.otherLaw
    x.otherwiseRecoverable

/-- (d) read as a cap: compute the maximum on all fees found, then cut to the
fees incurred by the day of the pleading. -/
def awardCapped (x : Action) : Nat :=
  let all := feeAward false x.judgment (demand x) (x.feesToPlea + x.feesAfterPlea) x.otherLaw
    x.otherwiseRecoverable
  if S007.d x then min all x.feesToPlea else all

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.IN, "542A.001"), (.IN, "542A.002"), (.IN, "542A.003"), (.IN, "542A.004"),
   (.IN, "542A.005"), (.IN, "542A.006"), (.IN, "542A.007"), (.IN, "30.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- **The two 61-day periods meet exactly.** Once notice is given on day `n`,
the first day the claimant may file under § 542A.003(a) is the first day a
recipient's suit against the claimant escapes dismissal under (e): on every
day, exactly one side is held back. -/
theorem a_and_e_meet (n : Notice) (t : Nat) :
    S003.a n t = !S003.e n.day { commenced := t } := by
  unfold S003.a S003.e
  by_cases h : n.day + 61 ≤ t
  · have : ¬ t < n.day + 61 := by omega
    simp [h, this]
  · have : t < n.day + 61 := by omega
    simp [h, this]

/-- **The deadline computed two ways agrees.** § 542A.007(d)'s "at least 61
days before the date the action was filed", counted as days between, is
§ 542A.003(a)'s "not later than the 61st day before". -/
theorem d_timing_is_a_timing (x : Action) (n : Notice) (h : x.notice = some n) :
    S007.dNotGiven x = !(S003.b2 n && S003.a n x.filingDay) := by
  simp only [S007.dNotGiven, h, S003.a]
  cases S003.b2 n <;> simp <;> omega

/-- A claimant excused under § 542A.003(d) never loses fees under § 542A.007(d):
the defendant was not "entitled to" the notice. -/
theorem excuse_blocks_cutoff (x : Action) (h : S003.d x = true) : S007.d x = false := by
  simp [S007.d, h]

/-- § 542A.007(d) looks only at the amount and its timing. A timely notice
stating the amount but no attorney's fees does not comply with § 542A.003
(and so can support abatement under § 542A.005), yet costs no fees. -/
theorem d_ignores_other_contents :
    ∃ x n, x.notice = some n ∧ S003.complies n x.filingDay = false ∧ S007.d x = false ∧
      x.pleaDay.isSome :=
  ⟨{ filingDay := 100, notice := some { day := 0, amountOwed := 50_000_00, statesFees := false },
     judgment := 0, feesToPlea := 0, otherLaw := 0, pleaDay := some 10 },
   { day := 0, amountOwed := 50_000_00, statesFees := false }, rfl, by decide, by decide, rfl⟩

/-- (b)'s band and (c)'s band never overlap. -/
theorem b_and_c_disjoint (j d : Nat) : !(S007.b1 j d && S007.c j d) = true := by
  simp [S007.b1, S007.c]
  omega

/-- (a)(3) is monotone in the judgment. -/
theorem a3_mono (j j' d f : Nat) (h : j ≤ j') : S007.a3 j d f ≤ S007.a3 j' d f :=
  Nat.div_le_div_right (Nat.mul_le_mul h (Nat.le_refl f))

/-- **(b) departs from the "lesser of".** On this file's reading of (b)(2)
(`aCounts = false`): with the ratio at least 0.8 but below 1, fees found, and
no limit from other law, (b) requires the full fees while the "lesser of" in
(a) alone is smaller. Not a conflict: (a) opens "Except as otherwise provided
by this section". -/
theorem b_departs_from_lesser_of (j d f o : Nat) (hb : S007.b1 j d = true) (hj : j < d)
    (hf : 0 < f) (ho : f ≤ o) :
    feeAward false j d f o true = f ∧ min (min f o) (S007.a3 j d f) < f := by
  have hd : 0 < d := by omega
  have hlt : S007.a3 j d f < f := by
    unfold S007.a3
    rw [Nat.div_lt_iff_lt_mul hd, Nat.mul_comm f d]
    exact Nat.mul_lt_mul_of_pos_right hj hf
  have hc : S007.c j d = false := by simp [S007.b1, S007.c] at hb ⊢; omega
  constructor
  · simp [feeAward, hc, S007.b, hb, S007.b2, ho]
  · omega

/-- At a ratio of 1 or more, (a)(3) never binds. -/
theorem a3_slack_at_one (j d f : Nat) (hd : 0 < d) (hj : d ≤ j) : f ≤ S007.a3 j d f := by
  unfold S007.a3
  rw [Nat.le_div_iff_mul_le hd, Nat.mul_comm j f]
  exact Nat.mul_le_mul_left f hj

/-- **(c) departs from the "lesser of".** On either reading of (b)(2): with
the ratio below 0.2 but the (a)(3) product at least a cent, and fees found
within other law, (a) alone would permit a positive amount, yet (c) forbids
any award. -/
theorem c_departs_from_lesser_of (a : Bool) (j d f o : Nat) (r : Bool)
    (hc : S007.c j d = true) (hp : d ≤ j * f) (hf : 0 < f) (ho : f ≤ o) :
    feeAward a j d f o r = 0 ∧ 0 < min (min f o) (S007.a3 j d f) := by
  have hc' : 5 * j < d := by simpa [S007.c] using hc
  have hd : d ≠ 0 := by omega
  have ha3 : 0 < S007.a3 j d f := by
    unfold S007.a3
    exact Nat.div_pos hp (by omega)
  constructor
  · simp [feeAward, hd, hc]
  · omega

/-- A worked case for (c): judgment $19,999.99 on a $100,000 demand, $50,000
of fees found; (a) alone would permit $9,999.99. -/
example : min (min 50_000_00 1_000_000_00) (S007.a3 19_999_99 100_000_00 50_000_00) = 9_999_99 ∧
    S007.c 19_999_99 100_000_00 = true := by
  simp [S007.a3, S007.c]

/-- **If (a)'s "lesser of" is a limit "by this section", (b) raises no
ceiling.** On that reading of (b)(2) the maximum equals the one (a) and (c)
give without (b): (b) can apply only when (a) already permits the full fees.
(b) still has an effect on that reading: where it applies, the court "shall"
award that amount, so the discretion to award less is gone. -/
theorem b_raises_no_ceiling_if_a_counts (j d f o : Nat) (r : Bool) :
    feeAward true j d f o r =
      if d = 0 then min f o else if S007.c j d then 0 else min (min f o) (S007.a3 j d f) := by
  unfold feeAward
  split
  · rfl
  split
  · rfl
  split
  · rename_i hb
    simp [S007.b, S007.b2] at hb
    omega
  · rfl

/-- **If (a) counts in (b)(2), the 0.8 threshold does no work.** With fees
found and a divisor, (b)(2) on that reading already forces a ratio of at least
1, so (b)(1) is implied. This is why the file reads (b)(2) with
`aCounts = false`. -/
theorem b1_inert_if_a_counts (j d f o : Nat) (hd : 0 < d) (hf : 0 < f)
    (h : S007.b2 true j d f o = true) : S007.b1 j d = true := by
  have h2 : f ≤ j * f / d := by simp [S007.b2, S007.a3] at h; exact of_decide_eq_true h.2
  rw [Nat.le_div_iff_mul_le hd] at h2
  have : d ≤ j := by
    rw [Nat.mul_comm j f] at h2
    exact Nat.le_of_mul_le_mul_left h2 hf
  simp [S007.b1]
  omega

/-- The two readings of (b)(2) differ: judgment $90,000 on a $100,000 demand,
$30,000 of fees found. This file's reading requires the full $30,000; on the
other the ceiling is (a)(3)'s $27,000. -/
theorem b_readings_differ :
    ∃ x, award x = 30_000_00 ∧ awardIfACounts x = 27_000_00 :=
  ⟨{ filingDay := 100, notice := some { day := 0, amountOwed := 100_000_00 },
     judgment := 90_000_00, feesToPlea := 30_000_00, otherLaw := 1_000_000_00 }, by decide, by decide⟩

/-- Other applicable law is a ceiling on every award: (b) applies only when
(a)(2) does not limit the fees. -/
theorem award_le_otherLaw (x : Action) : award x ≤ x.otherLaw := by
  unfold award feeAward
  repeat' split
  all_goals (try simp_all [S007.b, S007.b2])
  all_goals omega

/-- No award exceeds the fees found. -/
theorem award_le_fees (x : Action) : award x ≤ x.feesToPlea + x.feesAfterPlea := by
  have : S007.fees x ≤ x.feesToPlea + x.feesAfterPlea := by
    unfold S007.fees; split <;> omega
  unfold award feeAward
  repeat' split
  all_goals omega

/-- **Fees never fall as the judgment rises**, all else fixed, on either
reading of (b)(2), cliffs included. -/
theorem feeAward_mono (a : Bool) (j j' d f o : Nat) (r : Bool) (h : j ≤ j') :
    feeAward a j d f o r ≤ feeAward a j' d f o r := by
  have hm := a3_mono j j' d f h
  unfold feeAward
  by_cases hd : d = 0
  · simp [hd]
  have hcm : S007.c j' d = true → S007.c j d = true := by simp [S007.c]; omega
  have hbm : S007.b a j d f o r = true → S007.b a j' d f o r = true := by
    intro hb
    cases a <;> cases r <;> simp_all [S007.b, S007.b1, S007.b2] <;> omega
  cases hc : S007.c j d <;> cases hc' : S007.c j' d <;> cases hb : S007.b a j d f o r <;>
    cases hb' : S007.b a j' d f o r <;> simp_all <;> omega

/-- The award is monotone in the judgment. -/
theorem award_mono (x : Action) (j : Nat) (h : x.judgment ≤ j) :
    award x ≤ award { x with judgment := j } := by
  unfold award
  exact feeAward_mono false _ _ _ _ _ _ h

/-- **The 0.8 cliff.** On a $100,000 demand with $50,000 of fees found, a
judgment of $79,999.99 caps fees at $39,999.99 under (a)(3) (the court may
award that or less); one more cent and the court must award the full $50,000
under (b). -/
theorem cliff_at_point_eight :
    award { filingDay := 100, notice := some { day := 0, amountOwed := 100_000_00 },
            judgment := 79_999_99, feesToPlea := 50_000_00, otherLaw := 1_000_000_00 } = 39_999_99 ∧
    award { filingDay := 100, notice := some { day := 0, amountOwed := 100_000_00 },
            judgment := 80_000_00, feesToPlea := 50_000_00, otherLaw := 1_000_000_00 } = 50_000_00 := by
  decide

/-- **The 0.2 cliff.** Same demand and fees: at a judgment of $19,999.99 the
court may award nothing under (c); one more cent and it may award up to
$10,000 under (a)(3). -/
theorem cliff_at_point_two :
    award { filingDay := 100, notice := some { day := 0, amountOwed := 100_000_00 },
            judgment := 19_999_99, feesToPlea := 50_000_00, otherLaw := 1_000_000_00 } = 0 ∧
    award { filingDay := 100, notice := some { day := 0, amountOwed := 100_000_00 },
            judgment := 20_000_00, feesToPlea := 50_000_00, otherLaw := 1_000_000_00 } = 10_000_00 := by
  decide

/-- **(a)(3) needs a divisor the text may not supply; the two readings
differ.** A claimant excused from notice by a counterclaim (§ 542A.003(d)(2))
recovers $1,000 with $20,000 of fees found. If (a)(3) drops out, the ceiling is
the lesser of (a)(1) and (a)(2), $20,000; if (a)(3) counts as zero, it is $0. -/
theorem no_divisor_readings_differ :
    ∃ x, S003.d x = true ∧ demand x = 0 ∧ award x = 20_000_00 ∧ awardNoDivisorZero x = 0 :=
  ⟨{ filingDay := 100, counterclaim := true,
     judgment := 1_000_00, feesToPlea := 20_000_00, otherLaw := 1_000_000_00 },
   by decide, by decide, by decide, by decide⟩

/-- A worked comparison: on the same $1,000 judgment and $20,000 of fees, a
claimant who demanded $100,000 in a timely notice is at a ratio of 0.01, and
the court may award nothing under (c). Under this file's choice the excused
claimant above fares better; under the zero reading they fare the same. -/
example :
    award { filingDay := 100, notice := some { day := 0, amountOwed := 100_000_00 },
            judgment := 1_000_00, feesToPlea := 20_000_00, otherLaw := 1_000_000_00 } = 0 := by
  decide

/-- **The two readings of (d) differ.** Notice demanding $100,000 came 30 days
before suit, not 61; the defendant pleads (d) 20 days after answering; the
judgment is $50,000; fees found are $6,000 to the pleading and $4,000 after.
Removing the later fees first gives half of $6,000; capping afterwards gives
half of $10,000, which is under the $6,000 cap. -/
theorem d_readings_differ :
    ∃ x, award x = 3_000_00 ∧ awardCapped x = 5_000_00 :=
  ⟨{ filingDay := 30, notice := some { day := 0, amountOwed := 100_000_00 },
     judgment := 50_000_00, feesToPlea := 6_000_00, feesAfterPlea := 4_000_00,
     otherLaw := 1_000_000_00, answerDay := 20, pleaDay := some 40 }, by decide, by decide⟩

/-- When the 30th day after the answer is a business day (here a Thursday), a
(d) pleading filed on the 31st is too late, and the fees are not cut off. -/
example : S007.d { filingDay := 30, judgment := 0, feesToPlea := 0, otherLaw := 0,
                   answerDay := 20, pleaDay := some 51 } = false := by decide
example : S007.d { filingDay := 30, judgment := 0, feesToPlea := 0, otherLaw := 0,
                   answerDay := 20, pleaDay := some 50 } = true := by decide

/-- Answer on Thursday, 3 September 2026: the 30th day is Saturday, 3 October,
so a pleading on Monday the 5th is in time and the later fees are cut off; one
on Tuesday the 6th is not. -/
def answeredThursday : Action :=
  { filingDay := (date 2026 8 10).n,
    notice := some { day := (date 2026 7 11).n, amountOwed := 100_000_00 },
    judgment := 50_000_00, feesToPlea := 6_000_00, feesAfterPlea := 4_000_00,
    otherLaw := 1_000_000_00, answerDay := (date 2026 9 3).n,
    pleaDay := some (date 2026 10 5).n }

#guard S007.d answeredThursday
#guard award answeredThursday = 3_000_00
#guard !S007.d { answeredThursday with pleaDay := some (date 2026 10 6).n }
#guard award { answeredThursday with pleaDay := some (date 2026 10 6).n } = 5_000_00

-- Legal holidays roll too: from an answer on 27 October the 30th day is
-- Thanksgiving, 26 November; with the Friday also a holiday, Monday the 30th is
-- the last day.
#guard S007.dLastDay { answeredThursday with
  answerDay := (date 2026 10 27).n,
  holidays := [(date 2026 11 26).n, (date 2026 11 27).n] } = (date 2026 11 30).n

/-! ### Questions for case law -/

namespace CaseLaw

/-- `feeAward`, `award`; see `no_divisor_readings_differ`. -/
def noAmountDemanded : OpenQuestion where
  sections := [(.IN, "542A.007"), (.IN, "542A.003")]
  question := "When no amount owed was stated in any notice at all (for example because notice \
    was excused under § 542A.003(d)), how is the § 542A.007(a)(3)(A) ratio computed: does \
    (a)(3) drop out of the 'lesser of', or does it count as zero, and do (b) and (c) apply?"
  assumed := "(a)(3), (b) and (c) drop out and the maximum award is the lesser of (a)(1) and \
    (a)(2) (`feeAward`), not zero (`feeAwardNoDivisorZero`)."

/-- `S007.b2`, `award`; see `b_raises_no_ceiling_if_a_counts`, `b1_inert_if_a_counts`,
`b_readings_differ`. -/
def bLimitedByThisSection : OpenQuestion where
  sections := [(.IN, "542A.007")]
  question := "In § 542A.007(b)(2), is the 'lesser of' in (a) itself a limit 'by this section', \
    and is 'another law' the (a)(2) amount?"
  assumed := "(a)'s 'lesser of' is not such a limit, and another law limits the fees when the \
    (a)(2) amount is below the fees found (`S007.b2` with `aCounts = false`)."

/-- `S007.fees`, `award`; see `d_readings_differ`. -/
def dBeforeOrAfter : OpenQuestion where
  sections := [(.IN, "542A.007")]
  question := "When § 542A.007(d) bars fees incurred after the pleading, are those fees removed \
    before the (a)(3) multiplication, or is the (a)–(c) award capped at the earlier fees?"
  assumed := "Removed before: they leave both (a)(1) and (a)(3)(B) (`S007.fees`)."

/-- `demand`, `award`. -/
def lateNoticeDivisor : OpenQuestion where
  sections := [(.IN, "542A.007"), (.IN, "542A.003"), (.IN, "542A.005")]
  question := "Does the § 542A.007(a)(3)(A) divisor, the amount alleged 'in a notice given under \
    this chapter', include an amount stated in a notice given late (fewer than 61 days before \
    suit under § 542A.003(a), or after suit is filed)?"
  assumed := "Yes: any notice stating an amount supplies the divisor, timely or not (`demand`)."

/-- `S007.b`, `S007.b2`, `award`. -/
def bConditionsOnFees : OpenQuestion where
  sections := [(.IN, "542A.007")]
  question := "In § 542A.007(b), the subject of (2) 'not limited by this section or another law' \
    and (3) 'otherwise recoverable under law' is grammatically 'the amount calculated under \
    Subsection (a)(3)(A)', the ratio. Are (2) and (3) conditions on the attorney's fees instead?"
  assumed := "Yes: (b)(2) and (b)(3) are read as conditions on the fees (`S007.b2`, `S007.b`, \
    and the `otherwiseRecoverable` field)."

/-- `S007.d`, `award`. -/
def latePleading : OpenQuestion where
  sections := [(.IN, "542A.007"), (.IN, "30.002"), (.GV, "311.014")]
  question := "What follows when a § 542A.007(d) pleading is filed after its last day (the 30th \
    day after the defendant's original answer, extended by Government Code § 311.014(b) over a \
    Saturday, Sunday or legal holiday): is there no fee cut-off at all, or some other consequence?"
  assumed := "A late pleading is not a pleading under (d), so no fees are cut off (`S007.d`)."

/-- `S003.a`, `S003.e`, `S007.dNotGiven`; see `a_and_e_meet`. -/
def rollOnSixtyOneDays : OpenQuestion where
  sections := [(.IN, "542A.003"), (.IN, "542A.007"), (.IN, "30.002"), (.GV, "311.014")]
  question := "Does Government Code § 311.014(b) move the 61-day periods when they end on a \
    Saturday, Sunday or legal holiday: the notice deadline of § 542A.003(a) and the 'at least 61 \
    days before' of § 542A.007(d), both counted back from filing, and the dismissal window of \
    § 542A.003(e)?"
  assumed := "No: all three are counted in calendar days with no weekend or holiday extension \
    (`S003.a`, `S003.e`, `S007.dNotGiven`)."

theorem rollOnSixtyOneDays_settled : Settled rollOnSixtyOneDays := sorry
theorem noAmountDemanded_settled : Settled noAmountDemanded := sorry
theorem lateNoticeDivisor_settled : Settled lateNoticeDivisor := sorry
theorem bConditionsOnFees_settled : Settled bConditionsOnFees := sorry

def latePleading_statute : StatuteAnswer latePleading where
  citation := "Tex. Ins. Code § 542A.007(d)"
  code := .IN
  sect := "542A.007"
  words := "A pleading under this subsection must be filed not later than the 30th day after the date \
    the defendant files an original answer in the court in which the action is pending."
  holding := "A pleading filed after that day does not satisfy (d), so it does not trigger the (d) fee \
    cut-off. 'Must' creates a condition precedent (Gov't Code § 311.016(3), applied by Ins. \
    Code § 30.002), and the subsection states no lesser consequence. This does not decide \
    whether a claimant can waive the lateness by failing to object."
  changed := false

theorem bLimitedByThisSection_settled : Settled bLimitedByThisSection := sorry
theorem dBeforeOrAfter_settled : Settled dBeforeOrAfter := sorry

end CaseLaw

end TxLaw.Rules.IN.ResidentialPropertyClaimAttorneyFees
