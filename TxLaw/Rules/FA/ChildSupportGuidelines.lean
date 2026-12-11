import TxLaw.Rules.Core

/-!
# Family Code §§ 154.125–154.126: the child support percentage guidelines

What the two sections say about the presumptive amount of monthly child
support, written from the official text as downloaded (current through 2025):

1. **Types** – the three facts the schedules ask about.
2. **The text, clause by clause** – § 154.125(a), (a-1), (b), (c) and
   § 154.126(a), (b), each as its own definition, named `s125…` or `s126…`
   after the subdivision.
3. **Statements and proofs** – what follows from the text as written.

Money is in cents. The "maximum amount of net resources to which the statutory
guidelines are applicable" (§ 154.125(a)) is published in the Texas Register,
not printed in the statute, so it is a parameter (`cap`) throughout; every
dollar figure used for it below is made up for the example.

Things the text leaves open are stated rather than settled quietly: the
words of § 154.125 make the line for six or more children a floor
(`six_or_more_is_only_a_floor`), though § 154.130 and the § 154.129 table
point toward the floor being the computed amount; § 154.126(a) says "the
percentage guidelines" without naming a schedule (`schedule_choice_is_harmless`);
nothing says what to do with a fraction of a cent
(`a_fraction_of_a_cent_is_dropped`) or with an adjusted amount exactly halfway
between two $50 steps (`halfway_goes_up`). Subsection (c)'s own condition
names only $1,000; the scope sentence of § 154.125(a) is read into it
(`s125cApplies`), which is what makes the three rules partition every case
(`exactly_one_rule`).

Not modelled: how net resources are found (§§ 154.061–154.070); rebutting the
presumption and the factors for varying from it (§§ 154.122–154.123);
agreements (§ 154.124); children in more than one household (§§ 154.128–154.129;
the tables of § 154.129 are missing from the extracted text on disk, though
present in the downloaded HTML); the six-year
timetable and publication duty in § 154.125(a-1); how a court sets "additional
amounts" under § 154.126(a) or splits additional needs under § 154.126(b),
both of which are discretionary. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.ChildSupportGuidelines

/-! ## 1. Types -/

/-- What §§ 154.125–154.126 ask about the obligor. -/
structure Facts where
  /-- "the obligor's monthly net resources", in cents, as the court has found
  them under § 154.062. § 154.125(a)–(c), § 154.126(a). -/
  netResources : Cents
  /-- Number of children the order is for: the left column of the schedules in
  § 154.125(b) and (c). -/
  children : Nat
  /-- "the maximum amount of net resources to which the statutory guidelines
  are applicable, as most recently published by the Title IV-D agency in the
  Texas Register", in cents. § 154.125(a). Not printed in the statute. -/
  cap : Cents
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

`$1,000` is `1_000_00` cents. -/

/-- § 154.125(a): the guidelines "are specifically designed to apply to
situations in which the obligor's monthly net resources are not greater than
the maximum amount". -/
def s125a (f : Facts) : Bool := f.netResources ≤ f.cap

/-- § 154.125(a-1): "as rounded to the nearest $50 increment". **A choice:**
an amount exactly $25 from two increments goes up; the text does not say. -/
def s125a1Round (amount : Cents) : Cents := (amount + 25_00) / 50_00 * 50_00

/-- § 154.125(a-1): the adjusted amount, "based on the percentage change in
the consumer price index during the 72-month period preceding March 1 of the
year of the adjustment". `indexStart` and `indexEnd` are the index (Finance
Code § 341.201(1)) at the two ends of that period. **A choice:** "based on" is
read as multiplying the published amount by `indexEnd / indexStart`, whichever
way the index moved; the text gives no formula. A starting index of 0 (which
no real index takes) would make that ratio meaningless, so the published
amount is then returned unchanged rather than an adjusted amount of $0. -/
def s125a1 (published : Cents) (indexStart indexEnd : Nat) : Cents :=
  if indexStart = 0 then published
  else s125a1Round (published * indexEnd / indexStart)

/-- § 154.125(b), condition: net resources "not greater than the amount
described by Subsection (a) and ... equal to or greater than the amount
described by Subsection (c)". -/
def s125bApplies (f : Facts) : Bool := s125a f && 1_000_00 ≤ f.netResources

/-- § 154.125(b), schedule: "1 child 20% ... 2 children 25% ... 3 children 30%
... 4 children 35% ... 5 children 40% ... 6+ children Not less than the amount
for 5 children". For six or more this is the percentage behind the floor, not
a percentage the text fixes. The schedule has no line for no children; 0 is
returned. -/
def s125bPercent : Nat → Nat
  | 0 => 0 | 1 => 20 | 2 => 25 | 3 => 30 | 4 => 35 | _ + 5 => 40

/-- § 154.125(c), condition: "the obligor's monthly net resources are less
than $1,000". **A choice:** subsection (c) itself does not mention the cap,
but § 154.125(a) says the guidelines "in this section" — (c) included — "are
specifically designed to apply to situations in which the obligor's monthly
net resources are not greater than the maximum amount", and § 154.126(a) is
the specific rule for net resources above it (Gov't Code § 311.026). So the
scope of (a) is read in here. It only matters under a published cap below
$1,000. -/
def s125cApplies (f : Facts) : Bool := s125a f && f.netResources < 1_000_00

/-- § 154.125(c), schedule: "1 child 15% ... 2 children 20% ... 3 children 25%
... 4 children 30% ... 5 children 35% ... 6+ children Not less than the amount
for 5 children". Same remarks as `s125bPercent`. -/
def s125cPercent : Nat → Nat
  | 0 => 0 | 1 => 15 | 2 => 20 | 3 => 25 | 4 => 30 | _ + 5 => 35

/-- "x% of Obligor's Net Resources". **A choice:** a fraction of a cent is
dropped. The text does not mention rounding. -/
def percentOf (pct : Nat) (amount : Cents) : Cents := amount * pct / 100

/-- § 154.126(a), condition: "the obligor's net resources exceed the amount
provided by Section 154.125(a)". -/
def s126aApplies (f : Facts) : Bool := f.cap < f.netResources

/-- § 154.126(a): "the portion of the obligor's net resources that does not
exceed that amount". At or below the cap this is all of the net resources. -/
def s126aPortion (f : Facts) : Cents := min f.netResources f.cap

/-- Which schedule's percentage goes with an amount of net resources: (c)
below $1,000, otherwise (b). -/
def schedulePercent (amount : Cents) (children : Nat) : Nat :=
  if amount < 1_000_00 then s125cPercent children else s125bPercent children

/-- The presumptive amount: the schedule of § 154.125(b) or (c) applied to
net resources up to the cap (§ 154.126(a)). For six or more children this is
the least amount the schedule allows, not the amount.
**A choice:** above the cap, § 154.126(a) says to apply "the percentage
guidelines" to the capped portion and does not say which schedule; here the
portion itself is tested against the $1,000 line. See `schedule_choice_is_harmless`. -/
def presumptive (f : Facts) : Cents :=
  percentOf (schedulePercent (s126aPortion f) f.children) (s126aPortion f)

/-- The other reading of § 154.126(a): the schedule is picked by the whole of
the net resources, then applied to the capped portion. -/
def presumptiveByWhole (f : Facts) : Cents :=
  percentOf (schedulePercent f.netResources f.children) (s126aPortion f)

/-- Does a monthly amount match the schedule? For one to five children the
schedule fixes the amount; for six or more it says only "Not less than the
amount for 5 children". With no children there is no line to match.
**A choice:** for six or more children any amount at or above the floor is
counted as matching, following the words of § 154.125 alone. § 154.130(a)(3)
and (b)(3) instead speak of "the amount computed by applying the percentage
guidelines" and "the percentage applied", which suggests the floor is itself
the computed amount; see `six_or_more_is_only_a_floor`. -/
def conforms (f : Facts) (order : Cents) : Bool :=
  if f.children = 0 then false
  else if f.children ≤ 5 then order == presumptive f
  else presumptive f ≤ order

/-- What the obligor has left each month after paying the presumptive amount. -/
def retained (f : Facts) : Cents := f.netResources - presumptive f

/-- § 154.126(b): "the entire amount of the presumptive award be subtracted
from the proven total needs of the child". What is left is the "additional
needs" the court allocates between the parties. **A choice:** when the award
already exceeds the needs the subtraction would go negative; it is cut off at
zero, read as "no additional needs to allocate". **A choice:** "the child" is read as every
child the order is for, the way the schedules count children; Government Code
§ 311.012(b) ("The singular includes the plural") supports that where that
chapter applies. -/
def s126bAdditionalNeeds (award needs : Cents) : Cents := needs - award

/-- § 154.126(b): "in no event may the obligor be required to pay more child
support than the greater of the presumptive amount or the amount equal to 100
percent of the proven needs of the child". -/
def s126bCeiling (award needs : Cents) : Cents := max award needs

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FA, "154.125"), (.FA, "154.126"), (.FA, "154.061"), (.FA, "154.062"), (.FA, "154.121"),
   (.FA, "154.122"), (.FA, "154.123"), (.FA, "154.124"), (.FA, "154.127"), (.FA, "154.128"),
   (.FA, "154.129"), (.FA, "154.130"), (.FA, "101.033"), (.FA, "101.034"), (.FI, "341.201"),
   (.GV, "311.002"), (.GV, "311.012"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The schedules -/

/-- `omega` does not look through the `Cents` abbreviation; this unfolds it first. -/
local macro "omega_cents" : tactic => `(tactic| ((try unfold Cents at *); omega))

/-- Schedule (b) starts at 20% and adds five points a child, stopping at five children. -/
theorem b_adds_five_per_child (n : Nat) (h : 1 ≤ n) : s125bPercent n = 15 + 5 * min n 5 :=
  match n, h with
  | 1, _ | 2, _ | 3, _ | 4, _ => rfl
  | n + 5, _ => by simp only [s125bPercent]; omega

/-- Schedule (c) is schedule (b) less five points, on every line. -/
theorem c_is_b_less_five (n : Nat) (h : 1 ≤ n) : s125bPercent n = s125cPercent n + 5 :=
  match n, h with
  | 1, _ | 2, _ | 3, _ | 4, _ | _ + 5, _ => rfl

private theorem b_mono {n m : Nat} (h : n ≤ m) : s125bPercent n ≤ s125bPercent m := by
  cases n with
  | zero => exact Nat.zero_le _
  | succ k => rw [b_adds_five_per_child (k + 1) (by omega), b_adds_five_per_child m (by omega)]; omega

private theorem c_le_b (n : Nat) : s125cPercent n ≤ s125bPercent n := by
  cases n with
  | zero => exact Nat.le_refl _
  | succ k => rw [c_is_b_less_five (k + 1) (by omega)]; omega

private theorem c_mono {n m : Nat} (h : n ≤ m) : s125cPercent n ≤ s125cPercent m := by
  cases n with
  | zero => exact Nat.zero_le _
  | succ k =>
    have hn := c_is_b_less_five (k + 1) (by omega)
    have hm := c_is_b_less_five m (by omega)
    have := b_mono h
    omega

/-- More children never means a lower presumptive amount, other facts fixed. -/
theorem more_children_never_less (f : Facts) (n m : Nat) (h : n ≤ m) :
    presumptive { f with children := n } ≤ presumptive { f with children := m } := by
  have hpct : schedulePercent (min f.netResources f.cap) n
      ≤ schedulePercent (min f.netResources f.cap) m := by
    unfold schedulePercent
    split
    · exact c_mono h
    · exact b_mono h
  exact Nat.div_le_div_right (Nat.mul_le_mul_left _ hpct)

/-- For a sixth child, or a tenth, the floor the schedule sets ("Not less than
the amount for 5 children") is the five-child amount, whatever the obligor's
net resources and whichever schedule applies. -/
theorem six_or_more_floor_is_the_five_child_amount (f : Facts) (n : Nat) (h : 5 ≤ n) :
    presumptive { f with children := n } = presumptive { f with children := 5 } := by
  obtain ⟨k, rfl⟩ : ∃ k, n = k + 5 := ⟨n - 5, by omega⟩
  rfl

/-- **On the words of § 154.125, six or more children get a floor, not a figure.**
With six children, net resources of $3,000 and a cap of $10,000, the floor is
$1,200; $1,200, $2,000 and $5,000 a month all match the line "Not less than
the amount for 5 children", the last being more than the obligor's whole net
resources. § 154.125 sets no upper limit for this line.

Other text points the other way. § 154.130(a)(3) and (b)(3) speak of "the
amount computed by applying the percentage guidelines under Section 154.125"
and "the percentage applied", as if there were one computed amount, and the
§ 154.129 table (in the downloaded HTML, not the extracted text) gives 40% for
six and for seven children with no other children — the five-child figure. On
that reading the floor *is* the computed amount, and an order above it is a
variance needing findings under § 154.130 and justification under § 154.123,
not an order conforming to the schedule. This file's `conforms` follows the
words of § 154.125 alone. -/
theorem six_or_more_is_only_a_floor :
    ∃ f : Facts, f.children = 6 ∧ presumptive f = 1_200_00 ∧ conforms f 1_200_00 = true ∧
      conforms f 2_000_00 = true ∧ conforms f 5_000_00 = true ∧ f.netResources < 5_000_00 :=
  ⟨{ netResources := 3_000_00, children := 6, cap := 10_000_00 }, by decide⟩

/-! ### Which rule applies -/

/-- Exactly one of § 154.125(c), § 154.125(b) and § 154.126(a) applies to any
obligor, whatever cap is published: no gap, no overlap. An obligor above the
cap meets the condition of neither schedule, which is why § 154.126(a) has to
send the court back to them. This rests on reading the scope sentence of
§ 154.125(a) into (c) (see `s125cApplies`); subsection (c)'s words alone
would reach an obligor above a cap set below $1,000, and § 154.125(a) with
§ 154.126(a) as the specific rule for that obligor is what keeps it out. -/
theorem exactly_one_rule (f : Facts) :
    (s125cApplies f, s125bApplies f, s126aApplies f) = (true, false, false) ∨
    (s125cApplies f, s125bApplies f, s126aApplies f) = (false, true, false) ∨
    (s125cApplies f, s125bApplies f, s126aApplies f) = (false, false, true) := by
  by_cases h1 : f.netResources < 1_000_00 <;> by_cases h2 : f.netResources ≤ f.cap <;>
    simp [s125a, s125cApplies, s125bApplies, s126aApplies, h1, h2] <;> omega_cents

/-- Where § 154.125(b) applies, the presumptive amount is its percentage of
the whole of the obligor's net resources. -/
theorem b_rule_gives_b_amount (f : Facts) (h : s125bApplies f = true) :
    presumptive f = percentOf (s125bPercent f.children) f.netResources := by
  simp [s125bApplies, s125a] at h
  have m : min f.netResources f.cap = f.netResources := by omega_cents
  have n : ¬ f.netResources < 1_000_00 := by omega_cents
  simp [presumptive, s126aPortion, schedulePercent, m, n]

/-- Where § 154.125(c) applies, the presumptive amount is its percentage of
the whole of the obligor's net resources. -/
theorem c_rule_gives_c_amount (f : Facts) (h : s125cApplies f = true) :
    presumptive f = percentOf (s125cPercent f.children) f.netResources := by
  simp [s125cApplies, s125a] at h
  have m : min f.netResources f.cap = f.netResources := by omega_cents
  simp [presumptive, s126aPortion, schedulePercent, m, h.2]

/-- Where § 154.126(a) applies, the presumptive amount is a schedule's
percentage of the cap, not of the net resources. -/
theorem above_cap_rule_gives_capped_amount (f : Facts) (h : s126aApplies f = true) :
    presumptive f = percentOf (schedulePercent f.cap f.children) f.cap := by
  simp [s126aApplies] at h
  have m : min f.netResources f.cap = f.cap := by omega_cents
  simp [presumptive, s126aPortion, m]

/-- Schedule (b) is reachable only if the cap is at least $1,000. -/
theorem b_needs_cap_at_least_line (f : Facts) (h : s125bApplies f = true) : 1_000_00 ≤ f.cap := by
  simp [s125bApplies, s125a] at h
  omega_cents

/-- § 154.126(a) does not say which schedule "the percentage guidelines"
means, but with a cap of $1,000 or more it does not matter: picking the
schedule by the capped portion and picking it by the whole net resources give
the same amount. -/
theorem schedule_choice_is_harmless (f : Facts) (h : 1_000_00 ≤ f.cap) :
    presumptive f = presumptiveByWhole f := by
  have : (min f.netResources f.cap < 1_000_00) ↔ (f.netResources < 1_000_00) := by omega_cents
  simp [presumptive, presumptiveByWhole, s126aPortion, schedulePercent, this]

/-- Only under a cap below $1,000 would the two readings part: cap $900, net
resources $2,000, one child gives $135 one way and $180 the other. -/
theorem schedule_choice_matters_only_under_a_low_cap :
    ∃ f : Facts, presumptive f = 135_00 ∧ presumptiveByWhole f = 180_00 :=
  ⟨{ netResources := 2_000_00, children := 1, cap := 900_00 }, by decide⟩

/-! ### Net resources and the amount -/

/-- More net resources never means a lower presumptive amount, other facts fixed. -/
theorem more_resources_never_less (f : Facts) (r r' : Cents) (h : r ≤ r') :
    presumptive { f with netResources := r } ≤ presumptive { f with netResources := r' } := by
  simp only [presumptive, s126aPortion, percentOf]
  have hp : min r f.cap ≤ min r' f.cap := by omega_cents
  have hpct : schedulePercent (min r f.cap) f.children ≤ schedulePercent (min r' f.cap) f.children := by
    unfold schedulePercent
    split <;> split
    · exact Nat.le_refl _
    · exact c_le_b _
    · omega_cents
    · exact Nat.le_refl _
  exact Nat.div_le_div_right (Nat.mul_le_mul hp hpct)

/-- § 154.126(a): above the cap the presumptive amount stops growing. It is
what an obligor with net resources exactly at the cap would pay. -/
theorem constant_above_cap (f : Facts) (h : f.cap ≤ f.netResources) :
    presumptive f = presumptive { f with netResources := f.cap } := by
  simp [presumptive, s126aPortion, Nat.min_eq_right h]

/-- On whole-dollar amounts the percentages come out even; no rounding arises. -/
theorem whole_dollars_need_no_rounding (pct dollars : Nat) :
    percentOf pct (dollars * 100) = dollars * pct := by
  simp only [percentOf]
  rw [Nat.mul_right_comm, Nat.mul_div_cancel _ (by decide : 0 < 100)]

/-- Otherwise they need not, and the text is silent on rounding: 15% of
$999.99 is $149.9985, which is $149.99 here and $150.00 rounded to nearest. -/
theorem a_fraction_of_a_cent_is_dropped :
    percentOf 15 999_99 = 149_99 ∧ percentOf 15 999_99 * 100 < 999_99 * 15 := by decide

/-- **The $1,000 line.** Crossing from $999.99 to $1,000.00 moves the obligor
from schedule (c) to schedule (b), five points higher on every line. The
obligor nets one cent more and is left with $50.00 less, however many children
the order is for. (To the cent under this file's rounding; for six or more
children, measured at the schedule's floor.) -/
theorem one_cent_more_leaves_fifty_dollars_less (f : Facts) (hcap : 1_000_00 ≤ f.cap)
    (hn : 1 ≤ f.children) :
    retained { f with netResources := 1_000_00 } + 50_00
      = retained { f with netResources := 999_99 } := by
  have hb := b_adds_five_per_child f.children hn
  have hc := c_is_b_less_five f.children hn
  have m1 : min 99999 f.cap = 99999 := by omega_cents
  have m2 : min 100000 f.cap = 100000 := by omega_cents
  simp only [retained, presumptive, s126aPortion, schedulePercent, percentOf, m1, m2]
  have e1 : ¬ ((100000 : Cents) < 100000) := by decide
  have e2 : (99999 : Cents) < 100000 := by decide
  simp only [e1, e2, ↓reduceIte]
  omega_cents

/-- How far the dip runs for one child: an obligor netting anything from
$1,000 to $1,062 keeps less than one netting $999.99. -/
theorem one_child_dip (f : Facts) (hc : f.children = 1) (h₁ : 1_000_00 ≤ f.netResources)
    (h₂ : f.netResources ≤ 1_062_00) (hcap : f.netResources ≤ f.cap) :
    retained f < retained { f with netResources := 999_99 } := by
  have m1 : min 99999 f.cap = 99999 := by omega_cents
  have m2 : min f.netResources f.cap = f.netResources := by omega_cents
  have hlt : ¬ (f.netResources < 100000) := by omega_cents
  simp [retained, presumptive, s126aPortion, schedulePercent, percentOf, m1, m2, hc, hlt,
    s125bPercent, s125cPercent]
  omega_cents

/-! ### § 154.126(b): support above the presumptive amount -/

/-- If the obligor's share of the additional needs is no more than what is
left after the presumptive award is subtracted from the needs, the total is
within "the greater of the presumptive amount or ... 100 percent of the proven
needs". So an order built by the first two sentences of § 154.126(b) already
meets the last. That sentence is still an independent limit on orders reached
another way — a variance under § 154.123, or "additional amounts" under
§ 154.126(a) set without the (b) method. -/
theorem ceiling_met_by_the_b_method (award needs share : Cents)
    (h : share ≤ s126bAdditionalNeeds award needs) :
    award + share ≤ s126bCeiling award needs := by
  simp only [s126bAdditionalNeeds, s126bCeiling] at *
  omega_cents

/-- The ceiling is reached exactly when the obligor is given all of the
additional needs and the other party none. -/
theorem ceiling_reached_iff (award needs share : Cents) (h : award ≤ needs) :
    award + share = s126bCeiling award needs ↔ share = s126bAdditionalNeeds award needs := by
  simp only [s126bAdditionalNeeds, s126bCeiling]
  omega_cents

/-- When the presumptive award already covers the proven needs there is
nothing further to allocate, and the ceiling is the presumptive award itself:
§ 154.126(b) does not bring the order down to the needs. -/
theorem needs_below_award (award needs : Cents) (h : needs ≤ award) :
    s126bAdditionalNeeds award needs = 0 ∧ s126bCeiling award needs = award := by
  simp only [s126bAdditionalNeeds, s126bCeiling]
  omega_cents

/-! ### § 154.125(a-1): the adjusted cap -/

/-- Rounding moves the amount by at most $25. -/
theorem rounding_moves_at_most_25 (amount : Cents) :
    s125a1Round amount ≤ amount + 25_00 ∧ amount < s125a1Round amount + 25_00 := by
  simp only [s125a1Round]
  omega_cents

/-- "Nearest" has no answer at the halfway point, and the text gives none:
$10,025 is $25 from $10,000 and $25 from $10,050. This file sends it up. -/
theorem halfway_goes_up :
    s125a1Round 10_025_00 = 10_050_00 ∧ 10_025_00 - 10_000_00 = 10_050_00 - 10_025_00 := by decide

/-- If the index did not move over the 72 months, the published amount stands. -/
theorem flat_index_keeps_the_cap (published index : Nat) (hp : published % 50_00 = 0)
    (hi : 0 < index) : s125a1 published index index = published := by
  have h0 : index ≠ 0 := by omega
  simp only [s125a1, h0, ite_false, s125a1Round, Nat.mul_div_cancel _ hi]
  omega_cents

/-- A higher index at the end of the period never gives a lower cap. -/
theorem more_inflation_never_lower_cap (published indexStart i j : Nat) (h : i ≤ j) :
    s125a1 published indexStart i ≤ s125a1 published indexStart j := by
  unfold s125a1
  split
  · exact Nat.le_refl _
  simp only [s125a1Round]
  apply Nat.mul_le_mul_right
  apply Nat.div_le_div_right
  apply Nat.add_le_add_right
  exact Nat.div_le_div_right (Nat.mul_le_mul_left _ h)

/-! ### Worked cases

The cap in these is a made-up $10,000, not the published figure. -/

-- $4,000 a month, two children: schedule (b), 25%, $1,000.
example : presumptive { netResources := 4_000_00, children := 2, cap := 10_000_00 } = 1_000_00 := by
  decide
-- $800 a month, two children: schedule (c), 20%, $160.
example : presumptive { netResources := 800_00, children := 2, cap := 10_000_00 } = 160_00 := by
  decide
-- $999.99 and $1,000.00, one child: $149.99 and $200.00.
example : presumptive { netResources := 999_99, children := 1, cap := 10_000_00 } = 149_99 ∧
    presumptive { netResources := 1_000_00, children := 1, cap := 10_000_00 } = 200_00 := by decide
-- $25,000 a month, three children: 30% of the first $10,000 only, $3,000.
example : presumptive { netResources := 25_000_00, children := 3, cap := 10_000_00 } = 3_000_00 := by
  decide
-- Above the cap with proven needs of $4,500 and a presumptive award of $3,000:
-- $1,500 of additional needs to allocate, and a ceiling of $4,500.
example : s126bAdditionalNeeds 3_000_00 4_500_00 = 1_500_00 ∧
    s126bCeiling 3_000_00 4_500_00 = 4_500_00 := by decide
-- A cap of $10,000 and an index that rose from 250 to 290: $11,600.
example : s125a1 10_000_00 250 290 = 11_600_00 := by decide

namespace CaseLaw

/-- `s125cApplies`, `exactly_one_rule`. -/
def lowCapScope : OpenQuestion where
  sections := [(.FA, "154.125"), (.FA, "154.126")]
  question := "If the published maximum under § 154.125(a) were below $1,000, does § 154.125(c) \
    still govern an obligor whose net resources are below $1,000 but above that maximum, or \
    does § 154.126(a) govern because (a) limits the section to net resources not greater than \
    the maximum?"
  assumed := "The scope sentence of § 154.125(a) limits (c) too, so § 154.126(a) governs \
    above the maximum (`s125cApplies`)."

/-- `conforms`, `six_or_more_is_only_a_floor`. -/
def sixOrMoreChildren : OpenQuestion where
  sections := [(.FA, "154.125"), (.FA, "154.129"), (.FA, "154.130")]
  question := "For six or more children, where § 154.125(b) and (c) say only \"Not less than \
    the amount for 5 children\", is any amount at or above that floor an application of the \
    guidelines, or is the five-child amount itself the computed guideline amount, so that \
    more is a variance under §§ 154.123 and 154.130?"
  assumed := "Any amount at or above the five-child amount conforms (`conforms`)."

/-- `presumptive`, `schedule_choice_matters_only_under_a_low_cap`. -/
def scheduleAboveCap : OpenQuestion where
  sections := [(.FA, "154.126")]
  question := "When § 154.126(a) applies \"the percentage guidelines\" to the portion of net \
    resources not exceeding the maximum, is the schedule (§ 154.125(b) or (c)) chosen by that \
    capped portion or by the obligor's whole net resources?"
  assumed := "By the capped portion (`presumptive`, not `presumptiveByWhole`); the two agree \
    whenever the maximum is at least $1,000."

/-- `percentOf`, `a_fraction_of_a_cent_is_dropped`. -/
def fractionOfACent : OpenQuestion where
  sections := [(.FA, "154.125")]
  question := "When a percentage in § 154.125(b) or (c) of net resources gives a fraction of \
    a cent, is it dropped or rounded?"
  assumed := "Dropped (`percentOf`)."

/-- `s125a1Round`, `halfway_goes_up`. -/
def halfwayRounding : OpenQuestion where
  sections := [(.FA, "154.125")]
  question := "Under § 154.125(a-1), \"rounded to the nearest $50 increment\", which way does \
    an adjusted amount exactly $25 from two increments go?"
  assumed := "Up (`s125a1Round`)."

/-- `s125a1`, `flat_index_keeps_the_cap`, `more_inflation_never_lower_cap`. -/
def cpiAdjustmentFormula : OpenQuestion where
  sections := [(.FA, "154.125"), (.FI, "341.201")]
  question := "Under § 154.125(a-1), what is an adjustment \"based on the percentage change in \
    the consumer price index\" over the 72-month period: the published amount scaled by the \
    ratio of the index at the end to the index at the start, or something else?"
  assumed := "The published amount times the ending index divided by the starting index, \
    then rounded to $50 (`s125a1`)."

/-- `s126bAdditionalNeeds`, `s126bCeiling`. -/
def needsOfAllChildren : OpenQuestion where
  sections := [(.FA, "154.126"), (.GV, "311.012")]
  question := "In § 154.126(b), are \"the proven total needs of the child\" and \"100 percent \
    of the proven needs of the child\" the combined needs of all children the order covers, \
    when there is more than one?"
  assumed := "Yes, the combined needs of every child the order covers (`s126bAdditionalNeeds`, \
    `s126bCeiling`), by Gov't Code § 311.012(b)."

theorem lowCapScope_settled : Settled lowCapScope := sorry
theorem sixOrMoreChildren_settled : Settled sixOrMoreChildren := sorry
theorem scheduleAboveCap_settled : Settled scheduleAboveCap := sorry
theorem fractionOfACent_settled : Settled fractionOfACent := sorry
theorem halfwayRounding_settled : Settled halfwayRounding := sorry
theorem cpiAdjustmentFormula_settled : Settled cpiAdjustmentFormula := sorry
theorem needsOfAllChildren_settled : Settled needsOfAllChildren := sorry

end CaseLaw

end TxLaw.Rules.FA.ChildSupportGuidelines
