import TxLaw.Rules.Core

/-!
# Property Code § 92.019: late fees on residential rent

What one section says about when a landlord may collect a late fee, how large
the fee may be, and what collecting one unlawfully costs. Written from the
official text as downloaded (current through 2025), in three passes:

1. **Types** – the facts the section asks about.
2. **The text, clause by clause** – (a)(1)–(3), (a-1)(1)(A)–(B), (a-1)(2), (b)
   and (c), each as its own definition named after the subdivision. Because the
   section has both a subsection (a) and a subsection (a-1), `a1` is (a)(1) and
   `a_1_1` is (a-1)(1).
3. **Statements and proofs** – what follows from the text as written.

Money is in cents. A percentage is tested by cross-multiplying
(`fee * 100 ≤ 12 * rent`), so no rounding is ever done: 12 percent of $1,234.56
is $148.1472, a fee of $148.14 is inside it and $148.15 is not.

Modelled: the three conditions of (a); the percentage ceilings and the damages
ceiling of (a-1); the "single late fee" rule of (b); the amount owed under (c).

Three things are stated rather than settled quietly. (a-1) says a fee "is
considered reasonable if", not "only if", so it does not say what becomes of a
fee above both of its ceilings (`a_1_is_if_not_only_if`). The words "more than
the applicable amount" in (a-1)(2) add nothing to the test (`a_1_is_a_ceiling`). And
(c) is read to treble the whole fee, which makes the last cent above the
percentage expensive when the landlord has no related damages to cover it
(`one_cent_over`). Each choice is marked in the definition's comment.

Not modelled: who is a landlord or tenant and what is a dwelling (§ 92.001,
§ 92.002); how a landlord's "uncertain damages" are shown or estimated; which
days a daily fee may be counted for, the amount collected being taken as a
fact; the weekend and holiday extension of Government Code § 311.014(b);
what makes attorney's fees reasonable, and § 92.005(a), which separately lets
the prevailing party in a suit under this subchapter, landlord or tenant,
recover costs of court and attorney's fees; (d), which voids lease terms that
waive the section, and the last sentence of (e), under which paying the fee
waives nothing, both of which appear here only as the absence of any such fact
from the tests (§ 92.006, the chapter's general waiver section, does not
mention late fees); the rest of (e), which says which sums the section covers
by a reference back to (a)(3) and leaves the landlord's other remedies alone;
the statement of late fees a tenant may ask for under § 92.0191.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.RentLateFees

/-! ## 1. Types -/

/-- What § 92.019 asks about one late fee collected from one tenant for one
rental period. Days are calendar days numbered in order (day 5 is the day after
day 4). The size of the unpaid balance is not a field: (a)(3) asks only whether
"any portion" is unpaid, and (a-1)(1) measures the fee against the rent for the
whole rental period. -/
structure Facts where
  /-- "the amount of rent for the rental period under the lease", in cents. (a-1)(1) -/
  rent : Cents
  /-- Dwelling units in the structure where the dwelling is located. (a-1)(1)(A)–(B) -/
  units : Nat
  /-- "notice of the fee is included in a written lease". (a)(1). An oral
  agreement is a "lease" under § 92.001(3) but cannot meet this. -/
  noticeInWrittenLease : Bool := false
  /-- The initial fee collected, in cents. (b) -/
  initialFee : Cents := 0
  /-- The fee collected per day, in cents. (b) -/
  dailyFee : Cents := 0
  /-- The number of days for which the daily fee was collected. (b) -/
  daysCharged : Nat := 0
  /-- "uncertain damages to the landlord related to the late payment of rent,
  including direct or indirect expenses, direct or indirect costs, or overhead
  associated with the collection of late payment", in cents. (a-1)(2) -/
  relatedDamages : Cents := 0
  /-- The fee is reasonable for a reason (a-1) does not give. (a)(2); see `a2`. -/
  foundReasonableOtherwise : Bool := false
  /-- "the date the rent was originally due". (a)(3) -/
  dueDay : Nat := 0
  /-- The earlier of the day the rent was paid in full and the day the fee was
  collected: (a)(3) asks what "has remained unpaid" when the landlord collects. -/
  unpaidThrough : Nat := 0
  /-- "the tenant's reasonable attorney's fees", in cents. (c) -/
  attorneysFees : Cents := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (b): a late fee "may include an initial fee and a daily fee for each day
any portion of the tenant's rent continues to remain unpaid, and the combined
fees are considered a single late fee for purposes of this section". This is
"the late fee" everywhere below. -/
def b (f : Facts) : Cents := f.initialFee + f.dailyFee * f.daysCharged

/-- (a)(1): "notice of the fee is included in a written lease" -/
def a1 (f : Facts) : Bool := f.noticeInWrittenLease

/-- The percentage in (a-1)(1): 12 for "not more than four dwelling units",
10 for "more than four". -/
def capPercent (units : Nat) : Nat := if units ≤ 4 then 12 else 10

/-- (a-1)(1)(A): "not more than ... 12 percent of the amount of rent for the
rental period under the lease for a dwelling located in a structure that
contains not more than four dwelling units" -/
def a_1_1A (f : Facts) : Bool := f.units ≤ 4 && b f * 100 ≤ 12 * f.rent

/-- (a-1)(1)(B): "10 percent ... for a dwelling located in a structure that
contains more than four dwelling units" -/
def a_1_1B (f : Facts) : Bool := 4 < f.units && b f * 100 ≤ 10 * f.rent

/-- (a-1)(1): (A) "or" (B). -/
def a_1_1 (f : Facts) : Bool := a_1_1A f || a_1_1B f

/-- (a-1)(2): "the late fee is more than the applicable amount under
Subdivision (1), but not more than uncertain damages to the landlord related to
the late payment of rent". The applicable amount is the percentage that goes
with the structure's unit count. -/
def a_1_2 (f : Facts) : Bool :=
  capPercent f.units * f.rent < b f * 100 && b f ≤ f.relatedDamages

/-- (a-1): "a late fee is considered reasonable if" (1) "or" (2). -/
def a_1 (f : Facts) : Bool := a_1_1 f || a_1_2 f

/-- (a)(2): "the fee is reasonable". **A choice:** (a-1) is read as it is
written, as a sufficient test ("is considered reasonable if"). A fee that
passes (a-1) is reasonable; a fee that does not is reasonable only if that is
found on some other ground, which is a fact supplied from outside and false
unless stated. See `a_1_is_if_not_only_if`. -/
def a2 (f : Facts) : Bool := a_1 f || f.foundReasonableOtherwise

/-- The other reading of (a)(2): (a-1) is the whole of what "reasonable" means
in this section, so nothing outside it counts. -/
def a2Exclusive (f : Facts) : Bool := a_1 f

/-- Whole days, after the due date, throughout which some rent stayed unpaid:
the days strictly between `dueDay` and `unpaidThrough`. **A choice:** a "full
day" is a calendar day, so neither the due date nor the day of payment counts.
That matches Government Code § 311.014(a) ("the first day is excluded and the
last day is included"). § 311.014(b), which extends a period ending on a
Saturday, Sunday or legal holiday, is not applied; § 92.019 does not say
whether it reaches the two days. -/
def fullDaysUnpaid (f : Facts) : Nat := f.unpaidThrough - f.dueDay - 1

/-- (a)(3): "any portion of the tenant's rent has remained unpaid two full days
after the date the rent was originally due" -/
def a3 (f : Facts) : Bool := 2 ≤ fullDaysUnpaid f

/-- (a): "A landlord may not collect from a tenant a late fee ... unless" (1),
(2) "and" (3). True when the fee may be collected. -/
def a (f : Facts) : Bool := a1 f && a2 f && a3 f

/-- (c), "A landlord who violates this section": a late fee was collected and
(a) did not allow it. **A choice:** a fee of nothing is treated as no fee
collected, so it cannot be a violation. -/
def violates (f : Facts) : Bool := 0 < b f && !a f

/-- (c): "the sum of $100, three times the amount of the late fee collected in
violation of this section, and the tenant's reasonable attorney's fees".
**A choice:** the amount trebled is the whole combined fee, not only the part
above what could lawfully have been collected. (a) forbids collecting "a late
fee" unless it is reasonable, and (b) makes the combined fees one fee; the
words could also be parsed as trebling only the unlawful part, and the section
does not say. See `one_cent_over`. -/
def c (f : Facts) : Cents := 100_00 + 3 * b f + f.attorneysFees

/-- What the landlord owes the tenant under (c): nothing unless the section was violated. -/
def liability (f : Facts) : Cents := if violates f then c f else 0

/-! ## 3. Statements and proofs -/

/-- `omega` does not look through the `Cents` abbreviation, so unfold it first. -/
local macro "cents_omega" : tactic => `(tactic| ((try unfold Cents at *); omega))

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PR, "92.019"), (.PR, "92.0191"), (.PR, "92.001"), (.PR, "92.002"), (.PR, "92.005"),
   (.PR, "92.006"), (.GV, "311.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The percentage ceilings, (a-1)(1) -/

/-- Every structure is on one side of the line or the other. Used below to
split each proof at four units. -/
theorem capPercent_cases (u : Nat) :
    (u ≤ 4 ∧ capPercent u = 12) ∨ (4 < u ∧ capPercent u = 10) := by
  unfold capPercent
  split
  · exact .inl ⟨by omega, rfl⟩
  · exact .inr ⟨by omega, rfl⟩

/-- (A) and (B) leave no gap: (a-1)(1) is one test, the fee against
`capPercent` of the rent. -/
theorem a_1_1_is_one_ceiling (f : Facts) :
    a_1_1 f = true ↔ b f * 100 ≤ capPercent f.units * f.rent := by
  simp only [a_1_1, a_1_1A, a_1_1B, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq]
  rcases capPercent_cases f.units with ⟨hu, hc⟩ | ⟨hu, hc⟩ <;> rw [hc] <;> cents_omega

/-- (A) and (B) do not overlap: no fee passes under both. -/
theorem a_1_1A_and_B_exclude (f : Facts) : (a_1_1A f && a_1_1B f) = false := by
  rw [← Bool.not_eq_true]
  simp only [a_1_1A, a_1_1B, Bool.and_eq_true, decide_eq_true_eq]
  cents_omega

/-- The line is at four. A $110 fee on $1,000 rent is inside (a-1)(1) in a
fourplex and outside it in a five-unit building. -/
theorem fifth_unit_lowers_the_ceiling :
    a_1_1 { rent := 1_000_00, units := 4, initialFee := 110_00 } = true ∧
    a_1_1 { rent := 1_000_00, units := 5, initialFee := 110_00 } = false := by decide

/-- (B) is the narrower of the two: a fee within 10 percent of the rent is
inside (a-1)(1) whatever the size of the structure. -/
theorem ten_percent_passes_everywhere (f : Facts) (h : b f * 100 ≤ 10 * f.rent) :
    a_1_1 f = true := by
  rw [a_1_1_is_one_ceiling]
  rcases capPercent_cases f.units with ⟨_, hc⟩ | ⟨_, hc⟩ <;> rw [hc] <;> cents_omega

/-- The percentage ceiling rises with the rent: a fee inside (a-1)(1) stays
inside it if the rent is higher and nothing else changes. -/
theorem a_1_1_monotone_in_rent (f : Facts) (r : Cents) (hr : f.rent ≤ r)
    (h : a_1_1 f = true) : a_1_1 { f with rent := r } = true := by
  rw [a_1_1_is_one_ceiling] at *
  show b f * 100 ≤ capPercent f.units * r
  rcases capPercent_cases f.units with ⟨_, hc⟩ | ⟨_, hc⟩ <;> rw [hc] at h ⊢ <;> cents_omega

/-! ### The damages ceiling, (a-1)(2) -/

/-- (a-1)(1) and (a-1)(2) never both apply, and (2) is empty unless the
landlord's related damages are more than the percentage amount. -/
theorem a_1_2_needs_damages_above_the_percentage (f : Facts) (h : a_1_2 f = true) :
    a_1_1 f = false ∧ capPercent f.units * f.rent < f.relatedDamages * 100 := by
  simp only [a_1_2, Bool.and_eq_true, decide_eq_true_eq] at h
  refine ⟨?_, by cents_omega⟩
  rw [← Bool.not_eq_true, a_1_1_is_one_ceiling]
  cents_omega

/-- **(a-1) is a ceiling at the larger of the two amounts.** A fee passes
(a-1) exactly when it is not more than the percentage amount or not more than
the related damages. The words "more than the applicable amount under
Subdivision (1), but" in (a-1)(2) therefore add nothing to the test: striking
them leaves the same fees reasonable. -/
theorem a_1_is_a_ceiling (f : Facts) :
    a_1 f = true ↔ b f * 100 ≤ capPercent f.units * f.rent ∨ b f ≤ f.relatedDamages := by
  simp only [a_1, a_1_2, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq,
    a_1_1_is_one_ceiling]
  cents_omega

/-- A smaller fee on the same rent, structure and damages is reasonable if the
larger one was. -/
theorem smaller_fee_stays_reasonable (f g : Facts) (hr : g.rent = f.rent)
    (hu : g.units = f.units) (hd : g.relatedDamages = f.relatedDamages)
    (hb : b g ≤ b f) (h : a_1 f = true) : a_1 g = true := by
  rw [a_1_is_a_ceiling] at *
  rw [hr, hu, hd]
  cents_omega

/-- **(a-1) says "if", not "only if".** A fee above both the percentage amount
and the related damages fails (a-1), and the section does not go on to call it
unreasonable. Whether such a fee can still be "reasonable" under (a)(2) is the
one point on which the two readings, `a2` and `a2Exclusive`, part company:
they disagree exactly when the fee is more than the percentage amount, more
than the related damages, and found reasonable on some other ground. Whether
that last fact can ever be found is what the text does not say. -/
theorem a_1_is_if_not_only_if (f : Facts) :
    a2 f ≠ a2Exclusive f ↔
      f.foundReasonableOtherwise = true ∧
      capPercent f.units * f.rent < b f * 100 ∧ f.relatedDamages < b f := by
  have hc := a_1_is_a_ceiling f
  simp only [a2, a2Exclusive]
  cases ha : a_1 f <;> cases hr : f.foundReasonableOtherwise <;> simp_all <;> cents_omega

-- The gap is not empty: $200 on $1,000 rent in a fourplex with $150 of related damages.
example : a_1 { rent := 1_000_00, units := 4, initialFee := 200_00,
                relatedDamages := 150_00 } = false := by decide

/-! ### One fee, (b) -/

/-- **The initial fee and the daily fees are tested as a sum.** On $1,000 rent
in a fourplex, a $100 initial fee is inside (a-1)(1) and five days at $10 are
inside it, but together they are $150 against a $120 ceiling. -/
theorem b_is_tested_as_a_sum :
    ∃ f : Facts, a_1_1 { f with dailyFee := 0 } = true ∧
      a_1_1 { f with initialFee := 0 } = true ∧ a_1_1 f = false :=
  ⟨{ rent := 1_000_00, units := 4, initialFee := 100_00, dailyFee := 10_00, daysCharged := 5 },
   by decide⟩

/-- A daily fee cannot run forever inside the percentage ceiling: whatever the
rent and however small the daily amount, some number of days takes the
combined fee past (a-1)(1). -/
theorem daily_fee_outruns_the_percentage (f : Facts) (h : 0 < f.dailyFee) :
    ∃ n, a_1_1 { f with daysCharged := n } = false := by
  refine ⟨12 * f.rent + 1, ?_⟩
  have hn : 12 * f.rent + 1 ≤ f.dailyFee * (12 * f.rent + 1) := Nat.le_mul_of_pos_left _ h
  rw [← Bool.not_eq_true, a_1_1_is_one_ceiling]
  show ¬ (f.initialFee + f.dailyFee * (12 * f.rent + 1)) * 100 ≤ capPercent f.units * f.rent
  generalize f.dailyFee * (12 * f.rent + 1) = m at hn
  rcases capPercent_cases f.units with ⟨_, hc⟩ | ⟨_, hc⟩ <;> rw [hc] <;> cents_omega

/-! ### Two full days, (a)(3) -/

/-- The two full days counted two ways agree: (a)(3) is met exactly when some
rent is still unpaid on the third day after the due date. -/
theorem a3_from_the_third_day (f : Facts) : a3 f = true ↔ f.dueDay + 3 ≤ f.unpaidThrough := by
  unfold a3 fullDaysUnpaid
  rw [decide_eq_true_iff]
  omega

/-- Once met, (a)(3) stays met: more time unpaid never undoes it. -/
theorem a3_monotone (f : Facts) (d : Nat) (hd : f.unpaidThrough ≤ d) (h : a3 f = true) :
    a3 { f with unpaidThrough := d } = true := by
  rw [a3_from_the_third_day] at *
  show f.dueDay + 3 ≤ d
  omega

/-! ### Collecting, (a), and what a violation costs, (c) -/

/-- A fee of 10 percent of the rent or less, noticed in a written lease and
collected after the two full days, may be collected in any structure and
without any showing of damages. -/
theorem ten_percent_after_two_days_is_lawful (f : Facts) (hn : f.noticeInWrittenLease = true)
    (hd : f.dueDay + 3 ≤ f.unpaidThrough) (hb : b f * 100 ≤ 10 * f.rent) :
    a f = true ∧ liability f = 0 := by
  have h1 := ten_percent_passes_everywhere f hb
  have h3 := (a3_from_the_third_day f).mpr hd
  have ha : a f = true := by simp [a, a1, a2, a_1, hn, h1, h3]
  exact ⟨ha, by simp [liability, violates, ha]⟩

/-- The three conditions of (a) are separate: a fee of any size fails without
the lease notice or before the third day, however reasonable it is. -/
theorem reasonable_is_not_enough (f : Facts)
    (h : f.noticeInWrittenLease = false ∨ f.unpaidThrough < f.dueDay + 3) : a f = false := by
  have h3 := a3_from_the_third_day f
  cases h with
  | inl hn => simp [a, a1, hn]
  | inr hd =>
    have : a3 f = false := by
      cases h' : a3 f
      · rfl
      · have := h3.mp h'
        omega
    simp [a, this]

/-- **Liability exceeds the unlawful fee.** A landlord who keeps the fee and
pays under (c) is out at least $100 plus twice the fee, before attorney's fees. -/
theorem violation_costs_more_than_the_fee (f : Facts) (h : violates f = true) :
    b f + (100_00 + 2 * b f) ≤ liability f := by
  simp only [liability, h, ↓reduceIte, c]
  cents_omega

/-- **The last cent.** On $1,000 rent in a fourplex, with notice in the lease
and the fee collected on the fourth day after the due date, with no related
damages to the landlord and no other ground of reasonableness, a $120.00 fee
costs the landlord nothing and a $120.01 fee costs $460.03: the whole fee is
trebled, not the cent. Twelve percent is not a hard line, though: the same
$120.01 fee costs nothing if the landlord's related damages are $120.01, under
(a-1)(2). -/
theorem one_cent_over :
    liability { rent := 1_000_00, units := 4, noticeInWrittenLease := true, dueDay := 1,
                unpaidThrough := 5, initialFee := 120_00 } = 0 ∧
    liability { rent := 1_000_00, units := 4, noticeInWrittenLease := true, dueDay := 1,
                unpaidThrough := 5, initialFee := 120_01 } = 460_03 ∧
    liability { rent := 1_000_00, units := 4, noticeInWrittenLease := true, dueDay := 1,
                unpaidThrough := 5, initialFee := 120_01, relatedDamages := 120_01 } = 0 := by
  decide

/-! ### Worked cases -/

-- Rent due on the 1st. Paid in full on the 3rd: only the 2nd was a full day unpaid, so no fee.
example : a3 { rent := 900_00, units := 1, dueDay := 1, unpaidThrough := 3 } = false := by decide
-- Still unpaid on the 4th: the 2nd and 3rd were full days unpaid.
example : a3 { rent := 900_00, units := 1, dueDay := 1, unpaidThrough := 4 } = true := by decide
-- $900 house, $50 initial fee and $10 a day for five days, collected on the 9th: $100 ≤ $108.
example : a { rent := 900_00, units := 1, noticeInWrittenLease := true, initialFee := 50_00,
              dailyFee := 10_00, daysCharged := 5, dueDay := 1, unpaidThrough := 9 } = true := by
  decide
-- The same fee in a 200-unit complex is over the 10 percent line ($90) ...
example : a { rent := 900_00, units := 200, noticeInWrittenLease := true, initialFee := 50_00,
              dailyFee := 10_00, daysCharged := 5, dueDay := 1, unpaidThrough := 9 } = false := by
  decide
-- ... unless the landlord's related damages reach it, (a-1)(2).
example : a { rent := 900_00, units := 200, noticeInWrittenLease := true, initialFee := 50_00,
              dailyFee := 10_00, daysCharged := 5, relatedDamages := 100_00, dueDay := 1,
              unpaidThrough := 9 } = true := by decide
-- A $25 fee collected on the 2nd, a day late: $100 + 3 × $25 + $400 of attorney's fees.
example : liability { rent := 900_00, units := 1, noticeInWrittenLease := true,
                      initialFee := 25_00, dueDay := 1, unpaidThrough := 2,
                      attorneysFees := 400_00 } = 575_00 := by decide
-- An oral lease: no fee at all may be collected, (a)(1).
example : liability { rent := 900_00, units := 1, initialFee := 25_00, dueDay := 1,
                      unpaidThrough := 20 } = 175_00 := by decide

namespace CaseLaw

/-- `a2` (against `a2Exclusive`), and so `a`, `violates` and `liability`; see `a_1_is_if_not_only_if`. -/
def isA1Exclusive : OpenQuestion where
  sections := [(.PR, "92.019")]
  question := "§ 92.019(a-1) says a late fee 'is considered reasonable if' (1) or (2). Can a fee \
    above both the (a-1)(1) percentage and the landlord's related damages under (a-1)(2) still be \
    'reasonable' under (a)(2) on some other ground, or is (a-1) the whole test?"
  assumed := "(a-1) is sufficient, not exclusive: a fee failing (a-1) is reasonable only on a \
    separately supplied finding (`a2`, `foundReasonableOtherwise`, false unless stated), not \
    never (`a2Exclusive`)."

/-- `fullDaysUnpaid` and `a3`, and so `a3_from_the_third_day` and the worked cases. -/
def howFullDaysCount : OpenQuestion where
  sections := [(.PR, "92.019"), (.GV, "311.014")]
  question := "How are the 'two full days after the date the rent was originally due' in \
    § 92.019(a)(3) counted: are they calendar days excluding the due date and the day of payment \
    or collection, and does Government Code § 311.014(b) extend the period when its last day is a \
    Saturday, Sunday or legal holiday?"
  assumed := "Calendar days strictly between the due date and the earlier of full payment and \
    collection (`fullDaysUnpaid`), consistent with § 311.014(a); the § 311.014(b) weekend and \
    holiday extension is not applied (`a3`)."

/-- `c` and `liability`; see `one_cent_over` and `violation_costs_more_than_the_fee`. -/
def whatIsTrebled : OpenQuestion where
  sections := [(.PR, "92.019")]
  question := "Under § 92.019(c), is 'three times the amount of the late fee collected in \
    violation of this section' three times the whole combined late fee of (b), or only three \
    times the part above what (a) and (a-1) would have allowed?"
  assumed := "The whole combined late fee (`c` trebles `b f`)."

theorem isA1Exclusive_settled : Settled isA1Exclusive := sorry
theorem howFullDaysCount_settled : Settled howFullDaysCount := sorry
theorem whatIsTrebled_settled : Settled whatIsTrebled := sorry

end CaseLaw

end TxLaw.Rules.PR.RentLateFees
