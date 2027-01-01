import TxLaw.Rules.Core

/-!
# Human Resources Code §§ 31.0065 and 31.0041: TANF time limits, and
# supplemental help for relative caretakers

From the official text, current through 2025.

**Modelled.** § 31.0065(b): the three-tier schedule of limits on financial
assistance (12, 24 or 36 months, cumulative) and transitional benefits (12
months), by education and work experience. (c): the in-depth assessment for a
recipient with less than three years of high school and less than six months of
work experience (judged on the years completed, not the (f)(1) level), and the
later start of the (b)(3) period for one who cooperates. (d): the count
otherwise begins on notification under § 31.012(b).
(e)(1): reapplication "on or after the fifth anniversary" of total
disqualification. (f)(1): the functional educational level replaces the
self-reported one when the assessment shows a discrepancy.
§ 31.0041(a), (b), (e): who may receive supplemental financial assistance, the
$1,000 total, and one recipient per child.

**Stated as theorems, not settled quietly.** The tiers of (b) overlap. A
recipient is in tiers 1 and 2 at once on meeting either clause of each: a
credential or 18 months or more of recent work, together with three years of
high school or 6 to 18 months of recent work (`tiers_one_and_two_overlap_iff`);
for example a credential holder who completed three years
(`tiers_one_and_two_overlap_by_school`), or exactly 18 months of recent work
(`eighteen_months_is_in_two_tiers`). An equivalency-certificate holder with
less than three years of high school and little work is in tier 1 and tier 3 at
once (`tiers_one_and_three_overlap`). The tiers also leave a gap: (b)(1)(B) and
(b)(2)(B) ask about *recent* work experience, (b)(3)(B) about work experience,
so a person with no credential, less than three years of high school, less than
six months of recent work and six months or more of work in all is in no tier
(`no_tier_iff`, `old_work_falls_in_no_tier`); with all work recent there is no
gap (`no_gap_when_all_work_is_recent`). What follows for a person in no tier
the text does not say: (a) allows assistance "only in accordance with the time
limits specified", which may mean no assistance or assistance with no limit.
(c) and (d) give two starting points for one recipient
(`c_and_d_give_two_starts`).

**Not modelled.** Exceptions the executive commissioner may adopt under (a) and
the hardship criteria of (e)(2); what counts as "recent" work experience (the
statute does not say: it is supplied as a number); (f)(2) economic conditions;
how the (b) schedule meets § 31.012(c)'s extra six months of transitional
benefits; the dependent-child definition of § 31.002 (taken as a yes/no fact);
the amount of the federal poverty level and of the resource limit (supplied);
the record-keeping duty of § 31.0041(d). This is a reading aid, not legal
advice.

Time is in whole months, numbered from a fixed origin, because the section
counts months. **A choice:** the anniversaries of (c) and (e)(1) fall on a
day, but are taken here at month granularity: the first anniversary of month
`m` is month `m + 12`, the fifth is `m + 60`, and the whole of that month
counts as on or after the anniversary (see `cStart`, `e1`). Money is in cents (`1_000_00` is $1,000),
typed `Nat` so `omega` can see it.
-/

namespace TxLaw.Rules.HR.TanfTimeLimits

/-! ## 1. Types -/

/-- An educational level, self-reported or functional. -/
structure Education where
  /-- "a high school diploma, a high school equivalency certificate, or a
  certificate or degree from a two-year or four-year institution of higher
  education or technical or vocational school". (b)(1)(A) -/
  credential : Bool := false
  /-- Whole years of high school completed. (b)(2)(A), (b)(3)(A), (c) -/
  yearsHighSchool : Nat := 0
  deriving DecidableEq, Repr

/-- What § 31.0065(b), (c) and (f)(1) ask about "the person receiving financial
assistance on behalf of a dependent child". -/
structure Recipient where
  /-- The level the client reports. (f)(1) "self-reported educational level" -/
  selfReported : Education := {}
  /-- `some e` when the needs assessment "indicates discrepancies between a
  client's self-reported educational level and the client's functional
  abilities"; `e` is the functional level. (f)(1) -/
  functional : Option Education := none
  /-- Months of "recent work experience". (b)(1)(B), (b)(2)(B). What is recent
  the statute does not say. -/
  recentWorkMonths : Nat := 0
  /-- Months of "work experience", recent or not. (b)(3)(B), (c). Should be at
  least `recentWorkMonths`; theorems that need this take it as a hypothesis. -/
  workMonths : Nat := recentWorkMonths
  deriving DecidableEq, Repr

/-- The dates (c) and (d) start the count from. -/
structure Timeline where
  /-- Month the recipient "receives notification in accordance with the
  procedures under Section 31.012(b)" of an opening in a TANF employment
  program. (d) -/
  notified : Nat
  /-- Month the commission completes the in-depth assessment, if it has. (c) -/
  assessed : Option Nat := none
  /-- "If the recipient cooperates with the commission's assessment". (c) -/
  cooperates : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (f)(1): when the assessment shows a discrepancy, "the time limits shall be
based upon the functional educational level". **A choice:** the functional
level replaces the whole educational level, credential included, since (f)(1)
does not say which part of the level it displaces. -/
def f1 (r : Recipient) : Education := r.functional.getD r.selfReported

/-- (b)(1)(A): a diploma, equivalency certificate, or post-secondary
certificate or degree. -/
def b1A (r : Recipient) : Bool := (f1 r).credential

/-- (b)(1)(B): "recent work experience of 18 months or more". -/
def b1B (r : Recipient) : Bool := 18 ≤ r.recentWorkMonths

/-- (b)(1): "(A) ... or (B)" — 12 months of assistance. -/
def b1 (r : Recipient) : Bool := b1A r || b1B r

/-- (b)(2)(A): "completed three years of high school". **A choice:** read as
three years *or more*, the complement of (b)(3)(A)'s "less than three years".
Read as exactly three, it leaves a further gap (`exactly_three_leaves_a_gap`). -/
def b2A (r : Recipient) : Bool := 3 ≤ (f1 r).yearsHighSchool

/-- The other reading of (b)(2)(A): exactly three years. -/
def b2A_exactly (r : Recipient) : Bool := (f1 r).yearsHighSchool == 3

/-- (b)(2)(B): "recent work experience of not less than six or more than 18
months", i.e. from 6 to 18 months, both ends included. -/
def b2B (r : Recipient) : Bool := 6 ≤ r.recentWorkMonths && r.recentWorkMonths ≤ 18

/-- (b)(2): "(A) ... or (B)" — 24 months of assistance. -/
def b2 (r : Recipient) : Bool := b2A r || b2B r

/-- (b)(3)(A): "completed less than three years of high school". -/
def b3A (r : Recipient) : Bool := (f1 r).yearsHighSchool < 3

/-- (b)(3)(B): "less than six months of work experience" — not "recent". -/
def b3B (r : Recipient) : Bool := r.workMonths < 6

/-- (b)(3): "(A) ... and (B)" — 36 months of assistance. -/
def b3 (r : Recipient) : Bool := b3A r && b3B r

/-- (b)(1): "a cumulative total of 12 months and transitional benefits are
limited to 12 months". (financial assistance, transitional benefits) -/
def tier1 : Nat × Nat := (12, 12)

/-- (b)(2): "a cumulative total of 24 months and transitional benefits are
limited to 12 months". -/
def tier2 : Nat × Nat := (24, 12)

/-- (b)(3): "a cumulative total of 36 months and transitional benefits of 12
months". -/
def tier3 : Nat × Nat := (36, 12)

/-- (b): every tier the schedule gives the recipient, in the order (b) lists
them. Nothing in (b) says the tiers exclude each other. -/
def schedule (r : Recipient) : List (Nat × Nat) :=
  (if b1 r then [tier1] else []) ++ (if b2 r then [tier2] else []) ++
    (if b3 r then [tier3] else [])

/-- The limits on financial assistance, in months, the schedule gives. -/
def limits (r : Recipient) : List Nat := (schedule r).map (·.1)

/-- The limit on financial assistance. **A choice:** when the schedule gives
more than one, the first and shortest (the tier for the most education or
work); (b) does not say. `none` means the schedule assigns *no tier*; it does
not mean "no limit" (see `CaseLaw.noTier`). -/
def limit (r : Recipient) : Option Nat := (limits r).head?

/-- The transitional period of the tier `limit` picks; `none` when no tier. -/
def transitional (r : Recipient) : Option Nat := ((schedule r).head?).map (·.2)

/-- (c): "If the recipient has completed less than three years of high school
and has less than six months work experience", the commission "shall perform
an in-depth assessment". **A choice:** "has completed" is read as the years the
recipient reports having completed, not the (f)(1) functional level. (f)(1)
moves only what "the time limits shall be based upon", and the functional level
is a finding of an assessment, so it does not decide whether one is owed. A
recipient with less than six months of work experience who completed four years
but functions at two, with no credential at that level, therefore gets the
36-month tier without (c)'s later start (`CaseLaw.cLevel`). -/
def c (r : Recipient) : Bool := r.selfReported.yearsHighSchool < 3 && r.workMonths < 6

/-- (c): for a recipient who cooperates, "the time period prescribed by
Subsection (b)(3) begins on the first anniversary of the date on which the
commission completes the assessment". **A choice:** month granularity: the
anniversary of an assessment in month `m` is taken as month `m + 12`, though
on the text it is a day within that month. -/
def cStart (t : Timeline) : Option Nat :=
  if t.cooperates then t.assessed.map (· + 12) else none

/-- (d): "the computation of time limits under Subsection (b) begins when"
the recipient receives notification under § 31.012(b). -/
def d (t : Timeline) : Nat := t.notified

/-- When the count begins; `none` while it has not begun. **A choice:** where
(c) is triggered, the (b)(3) period applies and the recipient cooperates, (c)
governs, as the
specific provision over the general (d); while that assessment is not yet
completed, the (b)(3) period has not begun (`none`) rather than falling back
to (d). Otherwise (d). -/
def start (r : Recipient) (t : Timeline) : Option Nat :=
  if c r && limit r == some 36 && t.cooperates then cStart t else some (d t)

/-- Months, before month `now`, counted against the "cumulative total": months
from `start` on in which assistance was received. -/
def used (start now : Nat) (received : Nat → Bool) : Nat :=
  ((List.range now).filter (fun m => start ≤ m && received m)).length

/-- Totally disqualified under (b) by month `now`: the limit is used up. -/
def disqualified (lim start now : Nat) (received : Nat → Bool) : Bool :=
  lim ≤ used start now received

/-- (e)(1): a participant "may reapply ... on or after the fifth anniversary of
the date on which the participant is totally disqualified". **A choice:** month
granularity. The anniversary is a day; this test says yes for every day of the
month that contains it, including days before it. -/
def e1 (disqualifiedMonth now : Nat) : Bool := disqualifiedMonth + 60 ≤ now

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.HR, "31.0065"), (.HR, "31.0041"), (.HR, "31.002"), (.HR, "31.003"), (.HR, "31.012")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- **Tiers 1 and 2 overlap by education.** A diploma holder who completed
exactly three years of high school meets (b)(1)(A) (12 months) and (b)(2)(A)
(24 months), on either reading of "completed three years". -/
theorem tiers_one_and_two_overlap_by_school :
    ∃ r : Recipient, b1 r = true ∧ b2 r = true ∧ b2A_exactly r = true ∧
      limits r = [12, 24] :=
  ⟨{ selfReported := { credential := true, yearsHighSchool := 3 } }, by decide⟩

/-- **The two work clauses of tiers 1 and 2 overlap at exactly 18 months**, and
only there: "18 months or more" and "not ... more than 18" share one point. The
tiers themselves overlap more widely (`tiers_one_and_two_overlap_iff`). -/
theorem eighteen_months_is_in_two_tiers (r : Recipient) :
    (b1B r && b2B r) = true ↔ r.recentWorkMonths = 18 := by
  simp only [b1B, b2B, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- **Every overlap of tiers 1 and 2:** either clause of (b)(1) with either
clause of (b)(2). -/
theorem tiers_one_and_two_overlap_iff (r : Recipient) :
    (b1 r && b2 r) = true ↔
      ((f1 r).credential = true ∨ 18 ≤ r.recentWorkMonths) ∧
      (3 ≤ (f1 r).yearsHighSchool ∨ 6 ≤ r.recentWorkMonths ∧ r.recentWorkMonths ≤ 18) := by
  simp [b1, b2, b1A, b1B, b2A, b2B]

-- A credential with 10 months of recent work: (b)(1)(A) and (b)(2)(B).
#guard limits { selfReported := { credential := true }, recentWorkMonths := 10 } == [12, 24]
-- Three years of high school with 24 months of recent work: (b)(1)(B) and (b)(2)(A).
#guard limits { selfReported := { yearsHighSchool := 3 }, recentWorkMonths := 24 } == [12, 24]

/-- **Tiers 1 and 3 overlap.** An equivalency-certificate holder who left after
two years of high school and has not worked meets (b)(1)(A) (12 months) and
both halves of (b)(3) (36 months), and (c) requires the in-depth assessment for
that person. -/
theorem tiers_one_and_three_overlap :
    ∃ r : Recipient, limits r = [12, 36] ∧ c r = true :=
  ⟨{ selfReported := { credential := true, yearsHighSchool := 2 } }, by decide⟩

/-- Tiers 2 and 3 never overlap, provided recent work is part of all work. -/
theorem tiers_two_and_three_disjoint (r : Recipient)
    (h : r.recentWorkMonths ≤ r.workMonths) : ¬ (b2 r = true ∧ b3 r = true) := by
  simp only [b2, b3, b2A, b2B, b3A, b3B, Bool.or_eq_true, Bool.and_eq_true,
    decide_eq_true_eq]
  omega

/-- Tiers 1 and 3 overlap only through a credential held with less than three
years of high school. -/
theorem tiers_one_and_three_only_by_credential (r : Recipient)
    (h : r.recentWorkMonths ≤ r.workMonths) (h1 : b1 r = true) (h3 : b3 r = true) :
    (f1 r).credential = true ∧ (f1 r).yearsHighSchool < 3 := by
  simp only [b1, b3, b1A, b1B, b3A, b3B, Bool.or_eq_true, Bool.and_eq_true,
    decide_eq_true_eq] at h1 h3
  rcases h1 with h1 | h1
  · exact ⟨h1, h3.1⟩
  · omega

/-- **A gap.** Two years of high school, no credential, no recent work, but ten
months of older work: not (b)(1) or (b)(2), which ask about *recent* work, and
not (b)(3), which asks about *all* work. The schedule assigns no tier, so no
limit and no transitional period; whether (a) then bars assistance or leaves
it unlimited the text does not say (`CaseLaw.noTier`). The gap exists under
any meaning of "recent" that leaves some work experience out. -/
theorem old_work_falls_in_no_tier :
    ∃ r : Recipient, r.recentWorkMonths ≤ r.workMonths ∧ limits r = [] ∧
      transitional r = none :=
  ⟨{ selfReported := { yearsHighSchool := 2 }, recentWorkMonths := 0, workMonths := 10 },
   by decide⟩

/-- **Exactly who is in no tier.** Work that is not recent is not enough to be
left out: a credential or three years of high school still gives a tier. -/
theorem no_tier_iff (r : Recipient) :
    limits r = [] ↔ (f1 r).credential = false ∧ (f1 r).yearsHighSchool < 3 ∧
      r.recentWorkMonths < 6 ∧ 6 ≤ r.workMonths := by
  have h : limits r = [] ↔ b1 r = false ∧ b2 r = false ∧ b3 r = false := by
    unfold limits schedule
    cases b1 r <;> cases b2 r <;> cases b3 r <;> simp
  rw [h]
  simp only [b1, b2, b3, b1A, b1B, b2A, b2B, b3A, b3B, Bool.or_eq_false_iff,
    Bool.and_eq_false_iff, decide_eq_false_iff_not]
  cases (f1 r).credential <;> simp <;> omega

-- A credential holder whose ten months of work are not recent is in tier 1.
#guard limits { selfReported := { credential := true }, workMonths := 10 } == [12]

/-- When all work experience is recent, some tier always applies: the gap
above comes only from the word "recent". -/
theorem no_gap_when_all_work_is_recent (r : Recipient)
    (h : r.recentWorkMonths = r.workMonths) : limit r ≠ none := by
  have : b1 r = true ∨ b2 r = true ∨ b3 r = true := by
    simp only [b1, b2, b3, b1A, b1B, b2A, b2B, b3A, b3B, Bool.or_eq_true,
      Bool.and_eq_true, decide_eq_true_eq]
    omega
  unfold limit limits schedule
  rcases this with h1 | h2 | h3 <;> simp_all <;> split <;> simp

/-- **Reading (b)(2)(A) as "exactly three years" opens another gap.** Four
years of high school without a diploma, and no work: no tier on that reading;
tier 2 on the reading `b2A` takes. -/
theorem exactly_three_leaves_a_gap :
    ∃ r : Recipient, b1 r = false ∧ b2B r = false ∧ b3 r = false ∧
      b2A_exactly r = false ∧ b2A r = true :=
  ⟨{ selfReported := { yearsHighSchool := 4 } }, by decide⟩

/-- `limit` is the shortest of the limits the schedule gives. -/
theorem limit_is_shortest (r : Recipient) (m n : Nat)
    (hm : limit r = some m) (hn : n ∈ limits r) : m ≤ n := by
  unfold limit at hm
  unfold limits schedule at hm hn
  repeat' split at hm
  all_goals (repeat' split at hn) <;> simp_all [tier1, tier2, tier3] <;> omega

/-- The choice in `limit` never affects transitional benefits: (b)(1), (b)(2)
and (b)(3) each fix them at 12 months, so whichever applicable tier is picked,
its transitional period is the one `transitional` gives. -/
theorem tier_choice_does_not_change_transitional (r : Recipient) (p : Nat × Nat)
    (hp : p ∈ schedule r) : transitional r = some p.2 := by
  obtain ⟨x, y⟩ := p
  unfold transitional
  unfold schedule at hp ⊢
  repeat' split at hp
  all_goals (repeat' split) <;> simp_all [tier1, tier2, tier3] <;> omega

/-- **On the `f1` choice only**, (f)(1) can triple the limit: a self-reported
diploma holder whose functional level is two years of high school without a
credential, with no work, goes from 12 months to 36. If instead (f)(1)
displaces only the years of schooling and the credential is kept, the same
person stays at 12 (the second conjunct): (f)(1) does not say which, and the
answer moves the limit by 24 months (`CaseLaw.f1Scope`). -/
theorem functional_level_can_triple_the_limit_under_f1_choice :
    limit { selfReported := { credential := true, yearsHighSchool := 4 } } = some 12 ∧
    limit { selfReported := { credential := true, yearsHighSchool := 4 },
            functional := some { yearsHighSchool := 2 } } = some 36 ∧
    limit { selfReported := { credential := true, yearsHighSchool := 4 },
            functional := some { credential := true, yearsHighSchool := 2 } } = some 12 := by
  decide

/-- **(c) and (d) give two starts for one recipient.** Notified in month 0,
assessed in month 2, cooperating: (d) starts the count in month 0, (c) in month
14. `start` takes (c), as the specific provision. -/
theorem c_and_d_give_two_starts :
    ∃ (r : Recipient) (t : Timeline), cStart t = some 14 ∧ d t = 0 ∧ start r t = some 14 :=
  ⟨{}, { notified := 0, assessed := some 2, cooperates := true }, by decide⟩

/-- On the choice in `c`, what the assessment finds about functional level never
changes whether the assessment was owed. -/
theorem assessment_duty_ignores_functional (r : Recipient) (e : Option Education) :
    c { r with functional := e } = c r := rfl

-- Two years completed, functioning at three: the assessment is still owed.
#guard c { selfReported := { yearsHighSchool := 2 }, functional := some { yearsHighSchool := 3 } }
-- Four years completed, functioning at two: 36 months by (f)(1), but no (c)
-- assessment, so the count begins on notification.
example :
    let r : Recipient := { selfReported := { yearsHighSchool := 4 },
                           functional := some { yearsHighSchool := 2 } }
    let t : Timeline := { notified := 1, assessed := some 3, cooperates := true }
    c r = false ∧ limit r = some 36 ∧ start r t = some 1 := by decide

/-- A later start never counts more months. -/
theorem later_start_counts_fewer (s s' now : Nat) (rc : Nat → Bool) (h : s ≤ s') :
    used s' now rc ≤ used s now rc := by
  induction now with
  | zero => simp [used]
  | succ n ih =>
    simp only [used, List.range_succ, List.filter_append, List.length_append,
      List.filter_cons, List.filter_nil] at *
    by_cases h1 : s' ≤ n <;> by_cases h0 : s ≤ n <;> by_cases h2 : rc n = true <;>
      simp [h1, h0, h2] <;> omega

/-- So the choice in `start` never makes a recipient worse off than (d) alone,
provided the anniversary (c) gives is no earlier than the notification — an
ordering the statute does not require, so it is a hypothesis here. -/
theorem start_never_counts_more (r : Recipient) (t : Timeline) (now s : Nat)
    (rc : Nat → Bool) (h : ∀ a, cStart t = some a → d t ≤ a) (hs : start r t = some s) :
    used s now rc ≤ used (d t) now rc := by
  unfold start at hs
  split at hs
  · exact later_start_counts_fewer _ _ now rc (h s hs)
  · cases hs; exact Nat.le_refl _

/-- With assistance every month, the months used are the months since the start. -/
theorem continuous_used (s now : Nat) : used s now (fun _ => true) = now - s := by
  induction now with
  | zero => simp [used]
  | succ n ih =>
    simp only [used] at ih ⊢
    rw [List.range_succ, List.filter_append, List.length_append, ih]
    by_cases h1 : s ≤ n <;> simp [h1] <;> omega

/-- The month of total disqualification, computed two ways: with assistance
every month, the limit is used up exactly from month `start + limit`. -/
theorem disqualified_from (lim s now : Nat) (hl : 0 < lim) :
    disqualified lim s now (fun _ => true) = true ↔ s + lim ≤ now := by
  simp only [disqualified, continuous_used, decide_eq_true_eq]
  omega

/-- (e)(1) at month granularity: month `dq + 60` is the month that contains
the fifth anniversary, and `e1` already says yes in it; on the text only its
days on or after the anniversary day qualify. Month `dq + 61` is the first
whole month in which reapplication is allowed on any reading, and month
`dq + 59` is too early on any reading. -/
theorem reapply_boundary (dq : Nat) : e1 dq (dq + 59) = false ∧ e1 dq (dq + 60) = true := by
  simp [e1]

/-! ### Worked cases -/

-- Four years of high school, no diploma, no work: 24 months, then 12 transitional.
example : limit { selfReported := { yearsHighSchool := 4 } } = some 24 ∧
    transitional { selfReported := { yearsHighSchool := 4 } } = some 12 := by decide
-- Ten months of recent work and one year of school: tier 2 by (b)(2)(B).
example : limit { selfReported := { yearsHighSchool := 1 }, recentWorkMonths := 10 } = some 24 := by
  decide
-- Tier 3, assessed in month 3, cooperating, notified in month 1: the count
-- starts in month 15, the 36 months run out in month 51, reapplication from month 111.
example :
    let r : Recipient := { selfReported := { yearsHighSchool := 2 } }
    let t : Timeline := { notified := 1, assessed := some 3, cooperates := true }
    limit r = some 36 ∧ start r t = some 15 ∧ e1 51 111 = true ∧ e1 51 110 = false := by
  decide
example : disqualified 36 15 51 (fun _ => true) = true ∧
    disqualified 36 15 50 (fun _ => true) = false := by
  simp [disqualified, continuous_used]
-- The same recipient before the assessment is completed: the (b)(3) period has
-- not begun.
example : start { selfReported := { yearsHighSchool := 2 } }
    { notified := 1, cooperates := true } = none := by decide

/-! ## § 31.0041: supplemental financial assistance -/

namespace Supplemental

/-- How the person is related to the child. -/
inductive Relation where
  | parent | grandparent | aunt | uncle | sister | brother
  | stepparent | stepsibling | firstCousin | nephewOrNiece | other
  deriving DecidableEq, Repr

/-- What § 31.0041(a) and (e) ask about the person and the child. -/
structure Caretaker where
  /-- Opening words: "to the extent funds are appropriated for this purpose". -/
  funded : Bool := true
  /-- Age in whole years. (a)(1) -/
  age : Nat
  /-- (a)(2) -/
  relation : Relation
  /-- The child is a "dependent child, as defined by Section 31.002". (a)(2) -/
  dependentChild : Bool := true
  /-- The child "lives at the person's residence". (a)(2) -/
  childLivesWithPerson : Bool := true
  /-- (a)(3) -/
  primaryCaretaker : Bool := true
  /-- Family income, in cents, for the same period as `povertyLevel`. (a)(4) -/
  familyIncome : Nat
  /-- The federal poverty level for the family, in cents. Federal: supplied. (a)(4) -/
  povertyLevel : Nat
  /-- Resources, in cents. (a)(5) -/
  resources : Nat := 0
  /-- "the amount allowed for financial assistance under this chapter", in
  cents. Set by rule: supplied. (a)(5) -/
  resourceLimit : Nat := 0
  /-- Another person has already received supplemental assistance under (b)
  on behalf of this child. (e) -/
  otherPersonReceived : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1): "25 years of age or older". -/
def a1 (p : Caretaker) : Bool := 25 ≤ p.age

/-- The relatives (a)(2) lists: "grandparent, aunt, uncle, sister, or brother". -/
def listed : Relation → Bool
  | .grandparent | .aunt | .uncle | .sister | .brother => true
  | _ => false

/-- (a)(2): a listed relative "of the dependent child ... who lives at the
person's residence". -/
def a2 (p : Caretaker) : Bool := listed p.relation && p.dependentChild && p.childLivesWithPerson

/-- (a)(3): "the primary caretaker of the dependent child". -/
def a3 (p : Caretaker) : Bool := p.primaryCaretaker

/-- (a)(4): family income "at or below 200 percent of the federal poverty level". -/
def a4 (p : Caretaker) : Bool := p.familyIncome ≤ 2 * p.povertyLevel

/-- (a)(5): "does not have resources that exceed the amount allowed". -/
def a5 (p : Caretaker) : Bool := p.resources ≤ p.resourceLimit

/-- (a): all five, and funds appropriated. The commission "may provide": this
says who may receive, not who must. -/
def a (p : Caretaker) : Bool := p.funded && a1 p && a2 p && a3 p && a4 p && a5 p

/-- (e): "no other person is eligible under Subsection (a)" once another has
received assistance on behalf of the child. -/
def e (p : Caretaker) : Bool := p.otherPersonReceived

/-- Eligible: (a), subject to (e). -/
def eligible (p : Caretaker) : Bool := a p && !e p

/-- (b): "one or more cash payments, not to exceed a total of $1,000". **A
choice:** the total is counted per person, as (b) says "provided to a person";
it does not say per child or per year. -/
def b (payments : List Nat) : Bool := payments.sum ≤ 1_000_00

/-- The relatives in whose home a child may live under § 31.002(a)(5). -/
def inDependentChildList : Relation → Bool
  | .other => false
  | _ => true

/-- (a)(2) is narrower than § 31.002(a)(5): every listed relative is a
§ 31.002(a)(5) relative, but a stepparent, stepsibling, first cousin, nephew or
niece with whom a dependent child lives cannot receive this assistance. -/
theorem a2_narrower_than_dependent_child_list :
    (∀ rel, listed rel = true → inDependentChildList rel = true) ∧
    inDependentChildList .firstCousin = true ∧ listed .firstCousin = false := by
  refine ⟨?_, rfl, rfl⟩
  intro rel h
  cases rel <;> simp_all [listed, inDependentChildList]

/-- (e) shuts out a person who meets all of (a) once someone else has been
paid on behalf of the child. -/
theorem e_shuts_out_a_qualified_person :
    ∃ p, a p = true ∧ eligible p = false :=
  ⟨{ age := 60, relation := .grandparent, familyIncome := 0, povertyLevel := 0,
     otherPersonReceived := true }, by decide⟩

/-- Less income never costs eligibility. -/
theorem lower_income_keeps_eligibility (p : Caretaker) (i : Nat)
    (h : eligible p = true) (hi : i ≤ p.familyIncome) :
    eligible { p with familyIncome := i } = true := by
  simp only [eligible, a, a1, a2, a3, a4, a5, e, Bool.and_eq_true, Bool.not_eq_true',
    decide_eq_true_eq] at *
  simp_all
  omega

/-- (b): a further payment `x` keeps the total within $1,000 exactly when it is
no more than what remains. -/
theorem next_payment_within_cap (paid : List Nat) (x : Nat) (h : b paid = true) :
    b (paid ++ [x]) = true ↔ x ≤ 1_000_00 - paid.sum := by
  simp only [b, List.sum_append, List.sum_cons, List.sum_nil, decide_eq_true_eq] at *
  omega

/-! ### Worked cases -/

-- A 25-year-old sister, family income $60,000 against a $31,200 poverty level:
-- within 200 percent ($62,400), so eligible.
example : eligible
    { age := 25, relation := .sister, familyIncome := 60_000_00, povertyLevel := 31_200_00 } = true := by simp [eligible, a, a1, a2, a3, a4, a5, e, listed]
-- The same sister at 24 is too young.
example : eligible
    { age := 24, relation := .sister, familyIncome := 60_000_00, povertyLevel := 31_200_00 } = false := by simp [eligible, a, a1]
-- The same at $62,401 is over the line.
example : eligible
    { age := 25, relation := .sister, familyIncome := 62_401_00, povertyLevel := 31_200_00 } = false := by simp [eligible, a, a1, a2, a3, a4, a5, e, listed]
-- $600 then $400 is within the cap; one more dollar is not.
example : b [600_00, 400_00] = true ∧ b [600_00, 400_00, 1_00] = false := by simp [b]

end Supplemental

/-! ### Questions for case law

Each question a definition answers has a `Settled` stub, proved by `sorry` until
case law is cited. `noTier` has none: the file records the question but its
definitions assume no answer to it. -/

namespace CaseLaw

/-- (b)'s tiers overlap (`tiers_one_and_three_overlap`). -/
def whichTierGoverns : OpenQuestion where
  sections := [(.HR, "31.0065")]
  question := "When a recipient meets more than one tier of § 31.0065(b) (for example an \
    equivalency certificate with less than three years of high school and no work), which \
    limit applies?"
  assumed := "The shortest (`limit`)."
theorem whichTierGoverns_settled : Settled whichTierGoverns := sorry

/-- (b) leaves a gap (`old_work_falls_in_no_tier`). -/
def noTier : OpenQuestion where
  sections := [(.HR, "31.0065")]
  question := "What limit applies to a recipient with less than three years of high school, \
    no credential, less than six months of recent work, but six months or more of older work?"
  assumed := "None is assumed. `limit` is `none`, meaning only that the schedule assigns no \
    tier. Under § 31.0065(a) (assistance 'only in accordance with the time limits') this could \
    mean no assistance at all, or assistance with no time limit; the file does not choose."

/-- (b)(2)(A) "completed three years of high school" (`b2A`, `exactly_three_leaves_a_gap`). -/
def threeYears : OpenQuestion where
  sections := [(.HR, "31.0065")]
  question := "Does 'completed three years of high school' in § 31.0065(b)(2)(A) mean three \
    years or more, or exactly three?"
  assumed := "Three or more (`b2A`)."

def threeYears_statute : StatuteAnswer threeYears where
  citation := "Tex. Hum. Res. Code § 31.0065(b)(2)(A)"
  code := .HR
  sect := "31.0065"
  words := "completed three years of high school"
  holding := "Three or more. A person who has completed four years has completed three, and Subsection \
    (b)(3)(A) reaches only those who have completed less than three. Reading \"exactly three\" \
    would leave a person with more than three years, no diploma or other credential, and less \
    than six months of work experience in no tier."
  changed := false

/-- (c) against (d) (`c_and_d_give_two_starts`). -/
def whichStart : OpenQuestion where
  sections := [(.HR, "31.0065")]
  question := "For a tier-3 recipient who cooperates with the (c) assessment, does the count \
    begin on notification under (d), or on the first anniversary of the assessment under (c); \
    and before the assessment is completed, has it begun?"
  assumed := "(c) governs as the specific provision; before completion the period has not \
    begun (`start` is `none`)."
theorem whichStart_settled : Settled whichStart := sorry

/-- Which level (c) reads (`c`). -/
def cLevel : OpenQuestion where
  sections := [(.HR, "31.0065")]
  question := "Does 'has completed less than three years of high school' in § 31.0065(c) look \
    to the years completed, or to the functional educational level that (f)(1) makes the basis \
    of the time limits, so that the functional level also decides who is assessed and whose \
    (b)(3) period starts later?"
  assumed := "The years completed, as the recipient reports them (`c`)."
theorem cLevel_settled : Settled cLevel := sorry

/-- (f)(1)'s scope (`functional_level_can_triple_the_limit_under_f1_choice`). -/
def f1Scope : OpenQuestion where
  sections := [(.HR, "31.0065")]
  question := "When § 31.0065(f)(1) bases the limits on the 'functional educational level', \
    does that level replace a diploma or certificate the client holds, or only the years of \
    schooling?"
  assumed := "It replaces the whole level, credential included (`f1`)."
theorem f1Scope_settled : Settled f1Scope := sorry

/-- § 31.0041(b)'s cap (`Supplemental.b`). -/
def capScope : OpenQuestion where
  sections := [(.HR, "31.0041")]
  question := "Is the $1,000 total of § 31.0041(b) counted per person, per child, or per \
    period of eligibility?"
  assumed := "Per person, over all payments (`Supplemental.b`)."
theorem capScope_settled : Settled capScope := sorry

end CaseLaw

end TxLaw.Rules.HR.TanfTimeLimits
