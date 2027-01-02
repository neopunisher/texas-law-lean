import TxLaw.Rules.Core

/-!
# Tax Code §§ 171.002 and 171.006: franchise tax rates, the no-tax-due tests, and their adjustment

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text clause by clause, what follows.

Modelled: the two rates of § 171.002(a)–(b); the test for "primarily engaged in
retail or wholesale trade" in (c), (c-1), (c-2); the two no-tax-due tests of (d);
and the biennial adjustment of § 171.006(b)–(c). Money is in cents. A rate is in
thousandths of a percent and tax is first computed exactly, in hundred-thousandths
of a cent, so "less than $1,000" can be tested before any rounding.

Where the words allow more than one answer, the answer chosen is marked
"**A choice:**" and the other is stated as a theorem with a witness:
* (c-1) can be read as taking Major Group 58 revenue out of both sides of the
  (c)(2) comparison or out of one (`cDash1_two_readings`);
* (d)(2)'s "$2.47 million or the amount determined under Section 171.006" read
  alone does not say which figure governs when the determined one is lower; read
  with § 171.006(b), which says the (d)(2) amount is "increased or decreased", the
  determined amount replaces it, and that is the choice (`d2_or_two_readings`);
* in § 171.006(b), "nearest $10,000" is silent on a tie (`nearest_is_silent_on_a_tie`).
  The grammar ("an amount equal to ... multiplied by ... and rounded") makes the
  change what is rounded; rounding the adjusted total instead gives the same
  result off a tie and on an increase tie (`rounding_readings_agree`,
  `increase_ties_agree`), and parts only on a decrease tie, because the size of a
  decrease is rounded as a positive amount (`decrease_ties_part`).
Under § 171.006(d)–(e) the comptroller makes the determination and it is final,
so the tie is open on the text, not open in practice.

Points the text settles, recorded so the reader need not reopen them:
* (d)(1) compares "the amount of tax computed" with $1,000 as computed; nothing in
  the sections read adds a rounding step before the comparison, so a computed
  $999.999975 is under $1,000 (`d1_is_tested_exactly`).
* (b) measures change in "the consumer price index", which (a) defines as an
  average over a biennium, so the comparison is average against average.
* "the amount prescribed ... on December 31 of the preceding year" is the amount
  in force on that date, which (d)(2) itself makes "the amount determined under
  Section 171.006"; so adjustments compound (`adjustments_compound_example`).
  Reading it as the printed $2.47 million would leave the date with no work to
  do, against Gov't Code § 311.021(2).

§ 171.204(b) excuses the information report only for an entity that owes nothing
"because of the application of Section 171.002(d)(2)", which is why it matters
that (d)(1) and (d)(2) are independent (`d1_and_d2_are_independent`).

Not modelled: who is a taxable entity; total revenue (§ 171.1011), margin and
taxable margin (§ 171.101) and apportionment (§ 171.106), all taken as given; the
E-Z computation of § 171.1016 and the voter-approval rule of § 171.003, to which
(a) and (b) are "subject"; combined groups (§ 171.1014(b), (j)) and tiered
partnerships (§ 171.1015(d)); what "retail trade", "wholesale trade" and "Major
Group 58" cover (§ 171.0001(12), (18)); the $300,000 figure of § 171.1013(c)
except as a second amount § 171.006(b) adjusts; credits, which are taken against
the tax after it is computed (e.g. subchapter T, §§ 171.9203, 171.9207, and the
credit of § 171.802). Every amount "owed" below is the § 171.002 computation
before any credit or E-Z election. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.FranchiseTaxThresholds

/-! ## 1. Types -/

/-- A rate in thousandths of a percent: "0.75 percent" is `750`. -/
abbrev Rate := Nat

/-- What § 171.002(c)–(c-2) ask about a taxable entity's activities. -/
structure Trade where
  /-- (c)(1): "the total revenue from its activities in retail or wholesale trade". -/
  retailWholesale : Cents := 0
  /-- (c)(1): "the total revenue from its activities in trades other than the retail and wholesale trades". -/
  otherTrades : Cents := 0
  /-- (c)(2): the part of `retailWholesale` that "comes from the sale of products it
  produces or products produced by an entity that is part of an affiliated group to
  which the taxable entity also belongs". -/
  ownProducts : Cents := 0
  /-- (c-1): the part of `retailWholesale` from "activities in a retail trade described by Major Group 58". -/
  group58 : Cents := 0
  /-- (c)(2) with (c-1): the part of `ownProducts` that is also in `group58`. -/
  ownProductsInGroup58 : Cents := 0
  /-- (c)(3): provides telecommunications services, counting the sale of prepaid calling cards as one. -/
  telecom : Bool := false
  /-- (c-2): the only such service is "selling telephone prepaid calling cards". -/
  telecomIsOnlyCallingCards : Bool := false
  /-- (c)(3): provides other "retail or wholesale utilities, including ... electricity, or gas". -/
  otherUtilities : Bool := false
  deriving DecidableEq, Repr

/-- The parts are parts of their wholes. Not a rule of the statute; a condition on
the facts, assumed where a theorem needs it. -/
def Trade.consistent (t : Trade) : Bool :=
  t.group58 ≤ t.retailWholesale && t.ownProductsInGroup58 ≤ t.ownProducts
    && t.ownProductsInGroup58 ≤ t.group58
    && t.ownProducts - t.ownProductsInGroup58 ≤ t.retailWholesale - t.group58

/-- What § 171.002(a), (b) and (d) ask about one period. -/
structure Period where
  /-- (a), (b): taxable margin, as § 171.101 computes it. -/
  taxableMargin : Cents
  /-- (d)(2): "total revenue from its entire business" (§ 171.1011). -/
  totalRevenue : Cents
  /-- (d)(2): length in months of the "period on which margin is based". -/
  months : Nat := 12
  /-- (d)(2): "the amount determined under Section 171.006" that applies to the
  report under § 171.006(c), if one does. -/
  determined : Option Cents := none
  /-- (b), (c) -/
  trade : Trade := {}
  deriving DecidableEq, Repr

/-- § 171.006(b): "increased or decreased by an amount". -/
inductive Change where
  | increase (amount : Cents)
  | decrease (amount : Cents)
  deriving DecidableEq, Repr

def Change.amount : Change → Cents
  | .increase d | .decrease d => d

/-! ## 2. The text, clause by clause -/

/-- § 171.002(a): "the rate of the franchise tax is 0.75 percent of taxable margin" -/
def s171002_a : Rate := 750

/-- § 171.002(b): "0.375 percent of taxable margin for those taxable entities
primarily engaged in retail or wholesale trade" -/
def s171002_b : Rate := 375

/-- § 171.002(c)(1): retail and wholesale revenue "is greater than" revenue from other trades. -/
def s171002_c1 (t : Trade) : Bool := t.otherTrades < t.retailWholesale

/-- § 171.002(c)(2) with (c-1) left out: "less than 50 percent of the total revenue
from activities in retail or wholesale trade comes from the sale of products it produces". -/
def c2_alone (t : Trade) : Bool := 2 * t.ownProducts < t.retailWholesale

/-- § 171.002(c)(2) "except as provided by Subsection (c-1)", which says (c)(2)
"does not apply to total revenue from activities in a retail trade described by
Major Group 58". **A choice:** (c-1) echoes the words of (c)(2) for what the 50
percent is taken of, so Group 58 revenue is left out of both sides and the 50
percent is of the retail and wholesale revenue that remains; if none remains,
(c)(2) has nothing to apply to and is met. Another reading is
`c2_numeratorOnly`; see `cDash1_two_readings`. A third, not modelled, takes (c-1)
to lift (c)(2) altogether from an entity whose retail trade is Group 58 trade; the
text gives no measure of how much Group 58 revenue that would take, and it agrees
with the choice when all retail revenue is Group 58 revenue (`allGroup58` below). -/
def s171002_c2 (t : Trade) : Bool :=
  t.retailWholesale - t.group58 == 0
    || 2 * (t.ownProducts - t.ownProductsInGroup58) < t.retailWholesale - t.group58

/-- The other reading of (c-1): own products sold in Group 58 activities are not
counted against the entity, but the 50 percent is still of all retail and
wholesale revenue. -/
def c2_numeratorOnly (t : Trade) : Bool :=
  2 * (t.ownProducts - t.ownProductsInGroup58) < t.retailWholesale

/-- § 171.002(c)(3): "does not provide retail or wholesale utilities, including
telecommunications services, electricity, or gas"; (c-2): telecommunications
"does not include selling telephone prepaid calling cards". -/
def s171002_c3 (t : Trade) : Bool :=
  !(t.otherUtilities || (t.telecom && !t.telecomIsOnlyCallingCards))

/-- § 171.002(c): "primarily engaged in retail or wholesale trade only if" (1), (2)
and (3). **A choice:** the text says "only if", which makes the three conditions
necessary; it gives no other test, so they are treated here as sufficient too. -/
def s171002_c (t : Trade) : Bool := s171002_c1 t && s171002_c2 t && s171002_c3 t

/-- The rate under (a) and (b). -/
def rate (t : Trade) : Rate := if s171002_c t then s171002_b else s171002_a

/-- A rate applied to a margin, exactly: the result is in hundred-thousandths of a cent. -/
def taxExact (margin : Cents) (r : Rate) : Nat := margin * r

/-- "The amount of tax computed", exactly, in hundred-thousandths of a cent. -/
def tax (p : Period) : Nat := taxExact p.taxableMargin (rate p.trade)

/-- The tax in whole cents. **A choice:** a fraction of a cent is dropped; the
sections read do not say how the tax is rounded. -/
def taxCents (p : Period) : Cents := tax p / 100_000

/-- § 171.002(d)(1): "the amount of tax computed for the taxable entity is less
than $1,000". Tested on the amount as computed: the text has no rounding step
before the comparison (`d1_is_tested_exactly`). -/
def s171002_d1 (p : Period) : Bool := tax p < 1_000_00 * 100_000

/-- The figure (d)(2) compares revenue with. **A choice:** when an amount
determined under § 171.006 applies to the report it replaces $2.47 million, since
§ 171.006(b) says the amount prescribed by (d)(2) "is increased or decreased". -/
def d2Amount (p : Period) : Cents := p.determined.getD 2_470_000_00

/-- § 171.002(d)(2): total revenue "is less than or equal to $2.47 million or the
amount determined under Section 171.006 per 12-month period on which margin is
based". **A choice:** for a period that is not 12 months the figure is scaled by
whole months; the text gives a figure per 12 months and no rule for a part. -/
def s171002_d2 (p : Period) : Bool := p.totalRevenue * 12 ≤ d2Amount p * p.months

/-- (d)(2) with its "or" read as a plain alternative: under either figure. -/
def d2_either (p : Period) : Bool :=
  p.totalRevenue * 12 ≤ 2_470_000_00 * p.months || s171002_d2 p

/-- § 171.002(d): "not required to pay any tax and is not considered to owe any
tax for a period if" (1) or (2). -/
def s171002_d (p : Period) : Bool := s171002_d1 p || s171002_d2 p

/-- What the entity owes for the period under the § 171.002 computation, in whole
cents, before any credit and without the E-Z election of § 171.1016. -/
def owed (p : Period) : Cents := if s171002_d p then 0 else taxCents p

/-- The multiple of $10,000 nearest to `x`. At exactly $5,000 over a multiple two
are equally near, and `tieUp` says which is taken. -/
def nearest (tieUp : Bool) (x : Cents) : Cents :=
  if x % 10_000_00 < 5_000_00 then x - x % 10_000_00
  else if 5_000_00 < x % 10_000_00 then x - x % 10_000_00 + 10_000_00
  else if tieUp then x - x % 10_000_00 + 10_000_00 else x - x % 10_000_00

/-- § 171.006(b): "an amount equal to the amount prescribed ... multiplied by the
percentage increase or decrease ... in the consumer price index". `before` and
`after` are the two index figures compared, in any common unit: under (a) each is
the average of the monthly CPI-U over a state fiscal biennium, so `before` is the
average for the biennium before the preceding one and `after` the average for the
preceding one. **A choice:** the product is cut to whole cents; it is rounded to
$10,000 next, so this matters only at a tie. -/
def s171006_b_amount (prescribed : Cents) (before after : Nat) : Change :=
  if before ≤ after then .increase (prescribed * (after - before) / before)
  else .decrease (prescribed * (before - after) / before)

/-- § 171.006(b), "increased or decreased by an amount equal to ... and rounded to
the nearest $10,000", with the increase or decrease being what is rounded. -/
def roundChange (tieUp : Bool) (prescribed : Cents) : Change → Cents
  | .increase d => prescribed + nearest tieUp d
  | .decrease d => prescribed - nearest tieUp d

/-- The same words with the amount as adjusted being what is rounded. -/
def roundTotal (tieUp : Bool) (prescribed : Cents) : Change → Cents
  | .increase d => nearest tieUp (prescribed + d)
  | .decrease d => nearest tieUp (prescribed - d)

/-- § 171.006(b): one January 1 adjustment of an amount. **A choice:** the change
is rounded, since "rounded" sits in the phrase that describes "an amount" by which
the figure is increased or decreased; and on a tie the size of the change is
rounded up (so a tied decrease takes the total down), the usual convention, which
the text does not state. -/
def s171006_b (prescribed : Cents) (before after : Nat) : Cents :=
  roundChange true prescribed (s171006_b_amount prescribed before after)

/-- Successive adjustments, each starting from "the amount prescribed ... on
December 31 of the preceding year". That is the amount in force on that date,
the last adjusted one, which § 171.002(d)(2) itself prescribes as "the amount
determined under Section 171.006"; so adjustments compound. The date would do no
work if the printed $2.47 million were meant (Gov't Code § 311.021(2)). -/
def compounded (start : Cents) : List (Nat × Nat) → Cents
  | [] => start
  | (before, after) :: rest => compounded (s171006_b start before after) rest

/-- § 171.006(c): the amounts "apply to a report originally due on or after the
date the determination is made". Dates are day numbers. -/
def s171006_c (determinationMade reportOriginallyDue : Nat) : Bool :=
  determinationMade ≤ reportOriginallyDue

/-- The determined amount for a report, from the determinations made so far
(day made, amount), oldest first: the latest one that (c) applies to the report.
This is how `Period.determined` is meant to be filled. **A choice:** (c) on its
words applies every earlier determination to the report; the latest is taken
because each one adjusts the amount the one before produced. -/
def determinedFor (dets : List (Nat × Cents)) (reportOriginallyDue : Nat) : Option Cents :=
  ((dets.filter fun d => s171006_c d.1 reportOriginallyDue).getLast?).map (·.2)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "171.002"), (.TX, "171.006"), (.TX, "171.003"), (.TX, "171.1016"), (.TX, "171.1013"),
   (.TX, "171.101"), (.TX, "171.1011"), (.TX, "171.0001"), (.TX, "171.1014"),
   (.TX, "171.1015"), (.TX, "171.204"), (.TX, "171.9203"), (.TX, "171.9207"),
   (.TX, "171.802"), (.GV, "311.021")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

-- Executable check: § 171.006's heading promises an adjustment of "DISCOUNTS", and in
-- chapter 171 as downloaded no other section heading mentions a discount. (The body of
-- § 171.006(b) adjusts only §§ 171.002(d)(2) and 171.1013(c).)
#guard ((((corpus .TX).filter (·.id == "171")).flatMap (·.sections)).filter
  (fun s => 1 < (s.heading.splitOn "DISCOUNT").length)).map (·.label) == ["171.006"]

/-! ### § 171.002(a)–(b): the two rates -/

/-- On the same taxable margin the retail and wholesale tax is exactly half the general tax. -/
theorem retail_is_exactly_half (margin : Cents) :
    2 * taxExact margin s171002_b = taxExact margin s171002_a := by
  simp only [taxExact, s171002_a, s171002_b, Cents, Rate]; omega

/-! ### § 171.002(c)–(c-2): primarily engaged in retail or wholesale trade -/

/-- **(c-1) has two readings, and they give different rates.** A seller with
$1,000,000 of retail revenue, $600,000 of it from Group 58 activities and none of
that from its own products, and $250,000 of own products in the other $400,000.
Without (c-1) it passes (c)(2): 25 percent. With Group 58 revenue taken out of
both sides it fails: $250,000 of $400,000. With it taken out of the own-product
side only it passes. So on the chosen reading (c-1), written as an exception to
(c)(2), can cost an entity the 0.375 percent rate. -/
theorem cDash1_two_readings :
    ∃ t : Trade, t.consistent = true ∧ c2_alone t = true ∧ s171002_c2 t = false
      ∧ c2_numeratorOnly t = true :=
  ⟨{ retailWholesale := 1_000_000_00, group58 := 600_000_00, ownProducts := 250_000_00 },
    by decide⟩

/-- The reading chosen is the narrower one: for consistent facts (`Trade.consistent`)
with some retail or wholesale revenue, whoever passes it passes the other. (With
no such revenue the chosen reading is met vacuously and the other is not.) -/
theorem chosen_reading_is_narrower (t : Trade) (hc : t.consistent = true)
    (h0 : 0 < t.retailWholesale) (h : s171002_c2 t = true) : c2_numeratorOnly t = true := by
  simp [Trade.consistent, s171002_c2, c2_numeratorOnly, Cents] at *; omega

/-- On the other reading (c-1) can only help: whoever passes (c)(2) alone passes it. -/
theorem numeratorOnly_only_helps (t : Trade) (h : c2_alone t = true) :
    c2_numeratorOnly t = true := by
  simp [c2_alone, c2_numeratorOnly, Cents] at *; omega

/-- The 50 percent of (c)(2) and the "greater than" of (c)(1) are both strict: an
even split between retail and other trades, or exactly half of retail revenue from
own products, leaves the general rate. -/
theorem even_splits_get_the_general_rate :
    rate { retailWholesale := 500_000_00, otherTrades := 500_000_00 } = s171002_a ∧
    rate { retailWholesale := 500_000_00, ownProducts := 250_000_00 } = s171002_a ∧
    rate { retailWholesale := 500_000_00, ownProducts := 249_999_99 } = s171002_b := by decide

/-! ### § 171.002(d): no tax due -/

/-- Testing (d)(1) on whole cents with the fraction dropped is the same as testing it exactly. -/
theorem d1_same_in_dropped_cents (p : Period) :
    s171002_d1 p = true ↔ taxCents p < 1_000_00 := by
  simp [s171002_d1, taxCents, Cents]; omega

/-- (d)(1) is tested on the amount computed, with no rounding step the text does not
contain. A taxable margin of $133,333.33 at 0.75 percent computes to $999.999975,
which is less than $1,000, so (d)(1) is met; it would not be if one first rounded to
the nearest cent, a step none of the sections read calls for. -/
theorem d1_is_tested_exactly :
    let p : Period := { taxableMargin := 133_333_33, totalRevenue := 5_000_000_00 }
    tax p = 9_999_999_750 ∧ s171002_d1 p = true ∧ (tax p + 50_000) / 100_000 = 1_000_00 := by
  decide

/-- At the general rate (d)(1) is met up to a taxable margin of $133,333.33. -/
theorem d1_general (p : Period) (h : s171002_c p.trade = false) :
    s171002_d1 p = true ↔ p.taxableMargin ≤ 133_333_33 := by
  simp [s171002_d1, tax, taxExact, rate, h, s171002_a, Cents, Rate]; omega

/-- At the retail and wholesale rate it is met up to exactly twice that, $266,666.66. -/
theorem d1_retail (p : Period) (h : s171002_c p.trade = true) :
    s171002_d1 p = true ↔ p.taxableMargin ≤ 266_666_66 := by
  simp [s171002_d1, tax, taxExact, rate, h, s171002_b, Cents, Rate]; omega

/-- Under the § 171.002 computation, before any credit, the tax owed is never
between nothing and $1,000. (A credit taken afterwards, such as one under
§ 171.9207 of up to half the tax due, can bring what is paid below $1,000.) -/
theorem owed_before_credits_is_nothing_or_at_least_1000 (p : Period) :
    owed p = 0 ∨ 1_000_00 ≤ owed p := by
  unfold owed
  split
  · exact .inl rfl
  · rename_i h
    simp [s171002_d, s171002_d1] at h
    simp [taxCents, Cents]; omega

/-- **The $1,000 floor is a cliff.** One more cent of taxable margin, from
$133,333.33 to $133,333.34, moves the amount owed under § 171.002, before any
credit, from nothing to $1,000.00. -/
theorem floor_is_a_cliff :
    owed { taxableMargin := 133_333_33, totalRevenue := 5_000_000_00 } = 0 ∧
    owed { taxableMargin := 133_333_34, totalRevenue := 5_000_000_00 } = 1_000_00 := by decide

/-- **So is the revenue test.** At $2,470,000.00 or less of revenue for a 12-month
period, with no adjusted figure in force, nothing is owed whatever the margin. One
cent more, with the largest taxable margin § 171.101(a)(1)(A)(ii) allows at that
revenue (revenue less $1 million, all of it apportioned to this state), owes
$11,025.00 under the § 171.002 computation, before any E-Z election under
§ 171.1016 (open to it at that revenue) or credit. -/
theorem d2_is_a_cliff :
    (∀ p : Period, p.months = 12 → p.determined = none → p.totalRevenue ≤ 2_470_000_00 →
      owed p = 0) ∧
    owed { taxableMargin := 1_470_000_01, totalRevenue := 2_470_000_01 } = 11_025_00 := by
  refine ⟨fun p hm hd hr => ?_, by decide⟩
  have h2 : s171002_d2 p = true := by
    simp [s171002_d2, d2Amount, hm, hd, Cents] at hr ⊢; omega
  simp [owed, s171002_d, h2]

/-- Neither test of (d) contains the other: a large business with a thin margin
meets only (d)(1); a small one whose computed tax is $10,500 meets only (d)(2).
The difference has a consequence outside this section: § 171.204(b) bars the
comptroller from requiring an information report only of an entity that owes
nothing "because of the application of Section 171.002(d)(2)". -/
theorem d1_and_d2_are_independent :
    (∃ p : Period, s171002_d1 p = true ∧ s171002_d2 p = false) ∧
    (∃ p : Period, s171002_d1 p = false ∧ s171002_d2 p = true) :=
  ⟨⟨{ taxableMargin := 100_000_00, totalRevenue := 50_000_000_00 }, by decide⟩,
   ⟨{ taxableMargin := 1_400_000_00, totalRevenue := 2_400_000_00 }, by decide⟩⟩

/-- **"$2.47 million or the amount determined": the choice matters.** After a 3
percent fall in the index the determined amount is $2,400,000. An entity with
$2,450,000 of revenue is over that and under $2.47 million: tax due if the
determined amount replaces the printed one (the choice, following § 171.006(b)'s
"increased or decreased"), none if (d)(2)'s "or" lets either figure serve. -/
theorem d2_or_two_readings :
    ∃ p : Period, p.determined = some (s171006_b 2_470_000_00 100 97)
      ∧ s171002_d2 p = false ∧ d2_either p = true :=
  ⟨{ taxableMargin := 1_450_000_00, totalRevenue := 2_450_000_00,
     determined := some 2_400_000_00 }, by decide⟩

/-- The two readings part only when the determined amount is below $2.47 million. -/
theorem d2_readings_agree (p : Period)
    (h : ∀ a, p.determined = some a → 2_470_000_00 ≤ a) : s171002_d2 p = d2_either p := by
  have hle : 2_470_000_00 * p.months ≤ d2Amount p * p.months := by
    apply Nat.mul_le_mul_right
    cases hd : p.determined with
    | none => simp [d2Amount, hd]
    | some a => simpa [d2Amount, hd] using h a hd
  by_cases h2 : p.totalRevenue * 12 ≤ d2Amount p * p.months
  · simp [d2_either, s171002_d2, h2]
  · have h1 : ¬ p.totalRevenue * 12 ≤ 2_470_000_00 * p.months := fun h1 => h2 (Nat.le_trans h1 hle)
    simp [d2_either, s171002_d2, h2, h1]

/-! ### § 171.006: the biennial adjustment -/

/-- The result of rounding is a whole multiple of $10,000, within $5,000 of what was rounded. -/
theorem nearest_is_near (t : Bool) (x : Cents) :
    nearest t x % 10_000_00 = 0 ∧ x ≤ nearest t x + 5_000_00 ∧ nearest t x ≤ x + 5_000_00 := by
  simp only [nearest, Cents]
  repeat' split
  all_goals omega

/-- **"Nearest" is silent on a tie.** $2,465,000 is $5,000 from $2,460,000 and
$5,000 from $2,470,000. -/
theorem nearest_is_silent_on_a_tie :
    nearest false 2_465_000_00 = 2_460_000_00 ∧ nearest true 2_465_000_00 = 2_470_000_00 ∧
    2_465_000_00 - 2_460_000_00 = 2_470_000_00 - 2_465_000_00 := by decide

/-- Off a tie, and starting from a multiple of $10,000 (as $2.47 million and
$300,000 are), it does not matter whether the adjusted amount or the change is
what is rounded, nor which way ties go. -/
theorem rounding_readings_agree (t t' : Bool) (prescribed : Cents) (c : Change)
    (hp : prescribed % 10_000_00 = 0) (hc : c.amount % 10_000_00 ≠ 5_000_00) :
    roundTotal t prescribed c = roundChange t' prescribed c := by
  cases c <;> simp only [roundTotal, roundChange, nearest, Change.amount, Cents] at * <;>
    (repeat' split) <;> omega

/-- On an increase, the two readings agree even on a tie, whichever way ties go,
when the amount starts as a multiple of $10,000. -/
theorem increase_ties_agree (t : Bool) (prescribed d : Cents)
    (hp : prescribed % 10_000_00 = 0) :
    roundTotal t prescribed (.increase d) = roundChange t prescribed (.increase d) := by
  simp only [roundTotal, roundChange, nearest, Cents] at *
  (repeat' split) <;> omega

/-- **On a decrease tie the readings part.** Rounding the change rounds the *size*
of a decrease, so a tie rule that takes the size up takes the total down, and the
reverse: a decrease of exactly $5,000 from $2.47 million gives $2,460,000 or
$2,470,000 on one reading and the opposite on the other, for each tie rule. A tie
rule stated on the signed change (half up, or half down) would make the readings
agree here too, since $2.47 million is a multiple of $10,000. -/
theorem decrease_ties_part :
    roundChange true 2_470_000_00 (.decrease 5_000_00) = 2_460_000_00 ∧
    roundTotal true 2_470_000_00 (.decrease 5_000_00) = 2_470_000_00 ∧
    roundChange false 2_470_000_00 (.decrease 5_000_00) = 2_470_000_00 ∧
    roundTotal false 2_470_000_00 (.decrease 5_000_00) = 2_460_000_00 := by decide

/-- A change of less than $5,000 moves nothing, on either reading, when the
amount starts as a multiple of $10,000. -/
theorem small_change_moves_nothing (t : Bool) (prescribed : Cents) (c : Change)
    (hp : prescribed % 10_000_00 = 0) (hc : c.amount < 5_000_00) :
    roundChange t prescribed c = prescribed ∧ roundTotal t prescribed c = prescribed := by
  cases c <;> simp only [roundChange, roundTotal, nearest, Change.amount, Cents] at * <;>
    (repeat' split) <;> omega

/-- So one index change moves the two amounts § 171.006(b) adjusts differently: a
1.6 percent rise takes $2.47 million to $2.51 million and leaves the $300,000 of
§ 171.1013(c) where it is. -/
theorem same_index_different_effect :
    s171006_b 2_470_000_00 1000 1016 = 2_510_000_00 ∧
    s171006_b 300_000_00 1000 1016 = 300_000_00 := by decide

/-- Every amount reached from a multiple of $10,000 is a multiple of $10,000, so
`rounding_readings_agree` goes on applying year after year. -/
theorem compounded_is_a_multiple (cpi : List (Nat × Nat)) (start : Cents)
    (h : start % 10_000_00 = 0) : compounded start cpi % 10_000_00 = 0 := by
  induction cpi generalizing start with
  | nil => simpa [compounded] using h
  | cons x rest ih =>
    obtain ⟨before, after⟩ := x
    apply ih
    unfold s171006_b
    cases s171006_b_amount start before after with
    | increase d =>
      have := (nearest_is_near true d).1
      simp only [roundChange, Cents] at *; omega
    | decrease d =>
      have := (nearest_is_near true d).1
      simp only [roundChange, Cents] at *; omega

/-- Adjustments compound. Two biennia in which the average index rises 5 percent:
the first takes $2.47 million to $2,590,000 (a rise of $123,500, rounded to
$120,000), and the second starts from that, not from $2.47 million, reaching
$2,720,000. -/
theorem adjustments_compound_example :
    compounded 2_470_000_00 [(100, 105)] = 2_590_000_00 ∧
    compounded 2_470_000_00 [(100, 105), (100, 105)] = 2_720_000_00 := by decide

/-- § 171.006(c) looks to when a report was *originally* due. A determination made
on day 100 governs a report originally due on day 100 or later, but not one
originally due on day 90 and filed on day 120 under an extension, which keeps the
amount from the determination made on day 0. -/
theorem originally_due_governs :
    let dets := [(0, 2_470_000_00), (100, 2_590_000_00)]
    determinedFor dets 100 = some 2_590_000_00 ∧ determinedFor dets 90 = some 2_470_000_00 := by
  decide

/-! ### Worked cases -/

-- A grocer: $3,000,000 of revenue, all retail, $400,000 of taxable margin. 0.375 percent: $1,500.
example :
    owed { taxableMargin := 400_000_00, totalRevenue := 3_000_000_00,
           trade := { retailWholesale := 3_000_000_00 } } = 1_500_00 := by decide
-- The same figures in another trade: 0.75 percent, $3,000.
example :
    owed { taxableMargin := 400_000_00, totalRevenue := 3_000_000_00,
           trade := { otherTrades := 3_000_000_00 } } = 3_000_00 := by decide
-- A retail electricity provider fails (c)(3) and pays the general rate.
example : rate { retailWholesale := 3_000_000_00, otherUtilities := true } = s171002_a := by decide
-- A shop whose only telecommunications service is selling prepaid calling cards keeps the
-- retail rate, (c-2).
example :
    rate { retailWholesale := 3_000_000_00, telecom := true,
           telecomIsOnlyCallingCards := true } = s171002_b := by decide

/-- All revenue from Group 58 activities, all of it from products made in house. -/
def allGroup58 : Trade :=
  { retailWholesale := 900_000_00, group58 := 900_000_00,
    ownProducts := 900_000_00, ownProductsInGroup58 := 900_000_00 }

-- (c)(2) alone would deny it the retail rate; with (c-1) it is kept, on either reading.
example : c2_alone allGroup58 = false ∧ rate allGroup58 = s171002_b
    ∧ c2_numeratorOnly allGroup58 = true := by decide
-- $1,500,000 of revenue in a six-month period is over the figure: half of $2.47 million is $1,235,000.
example : s171002_d2 { taxableMargin := 0, totalRevenue := 1_500_000_00, months := 6 } = false ∧
    s171002_d2 { taxableMargin := 0, totalRevenue := 1_235_000_00, months := 6 } = true := by decide

namespace CaseLaw

/-- `s171002_c2`, `rate`, `owed`; the other reading is `c2_numeratorOnly` (`cDash1_two_readings`). -/
def groupFiftyEightBothSides : OpenQuestion where
  sections := [(.TX, "171.002")]
  question := "Under § 171.002(c-1), is revenue from Major Group 58 retail activities taken out of \
    both sides of the (c)(2) 50 percent comparison, or only out of the own-products side, or does \
    (c-1) lift (c)(2) altogether for a Group 58 retailer?"
  assumed := "Out of both sides; if no non-Group-58 retail or wholesale revenue remains, (c)(2) \
    is met (`s171002_c2`)."

/-- `s171002_c`, `rate`, `owed`. -/
def onlyIfIsSufficient : OpenQuestion where
  sections := [(.TX, "171.002")]
  question := "§ 171.002(c) says an entity is primarily engaged in retail or wholesale trade \
    \"only if\" (1), (2) and (3) hold. Is an entity that meets all three so engaged, or may \
    something more be required?"
  assumed := "Meeting (c)(1), (c)(2) and (c)(3) is sufficient as well as necessary (`s171002_c`)."

/-- `taxCents`, `owed` (not `s171002_d1`, which is tested exactly). -/
def taxRoundedToCents : OpenQuestion where
  sections := [(.TX, "171.002")]
  question := "When the tax computed under § 171.002(a) or (b) is not a whole number of cents, \
    how is it rounded to the amount owed?"
  assumed := "A fraction of a cent is dropped (`taxCents`)."

/-- `d2Amount`, `s171002_d2`, `s171002_d`, `owed`; the other reading is `d2_either` (`d2_or_two_readings`). -/
def determinedAmountReplaces : OpenQuestion where
  sections := [(.TX, "171.002"), (.TX, "171.006")]
  question := "In § 171.002(d)(2), \"$2.47 million or the amount determined under Section \
    171.006\": when an applicable determined amount is lower than $2.47 million, does it \
    replace $2.47 million, or may revenue under either figure qualify?"
  assumed := "The determined amount replaces $2.47 million, as § 171.006(b) says the (d)(2) \
    amount \"is increased or decreased\" (`d2Amount`)."

/-- `s171002_d2`, `s171002_d`, `owed`. -/
def shortPeriodScaling : OpenQuestion where
  sections := [(.TX, "171.002")]
  question := "§ 171.002(d)(2) gives its figure \"per 12-month period on which margin is based\". \
    For a period that is not 12 months, how is the figure applied?"
  assumed := "It is scaled by whole months: revenue × 12 ≤ figure × months (`s171002_d2`)."

/-- `s171006_b_amount`, `s171006_b`, `compounded`. -/
def cpiProductCutToCents : OpenQuestion where
  sections := [(.TX, "171.006")]
  question := "In § 171.006(b), is the amount multiplied by the CPI percentage change cut to \
    whole cents before it is rounded to the nearest $10,000, or rounded from the exact product?"
  assumed := "It is cut to whole cents first (`s171006_b_amount`); this matters only at a tie."

/-- `s171006_b`, `compounded`; see `nearest_is_silent_on_a_tie`, `decrease_ties_part`. -/
def roundingOfAdjustment : OpenQuestion where
  sections := [(.TX, "171.006")]
  question := "In § 171.006(b), is the change or the adjusted amount \"rounded to the nearest \
    $10,000\", and which way is an exact $5,000 tie rounded?"
  assumed := "The change is rounded, and on a tie its size is rounded up, so a tied decrease \
    takes the total down (`s171006_b`, `roundChange true`)."

/-- `determinedFor`, `originally_due_governs`. -/
def latestDeterminationGoverns : OpenQuestion where
  sections := [(.TX, "171.006")]
  question := "§ 171.006(c) applies each determination to reports originally due on or after \
    the date it is made, so several determinations apply to a later report. Which governs?"
  assumed := "The latest determination made on or before the report's original due date \
    (`determinedFor`)."

theorem groupFiftyEightBothSides_settled : Settled groupFiftyEightBothSides := sorry
theorem onlyIfIsSufficient_settled : Settled onlyIfIsSufficient := sorry
theorem taxRoundedToCents_settled : Settled taxRoundedToCents := sorry

def determinedAmountReplaces_statute : StatuteAnswer determinedAmountReplaces where
  citation := "Tex. Tax Code § 171.006(b)"
  code := .TX
  sect := "171.006"
  words := "the amounts prescribed by Sections 171.002(d)(2) and 171.1013(c) are increased or \
    decreased by an amount equal to"
  holding := "The determined figure replaces $2.47 million. The amount that § 171.002(d)(2) prescribes \
    is itself increased or decreased. Reading 'or' to let revenue qualify under either figure \
    would cancel every decrease."
  changed := false

theorem shortPeriodScaling_settled : Settled shortPeriodScaling := sorry
theorem cpiProductCutToCents_settled : Settled cpiProductCutToCents := sorry
theorem roundingOfAdjustment_settled : Settled roundingOfAdjustment := sorry

def latestDeterminationGoverns_statute : StatuteAnswer latestDeterminationGoverns where
  citation := "Tex. Tax Code § 171.006(b)-(c)"
  code := .TX
  sect := "171.006"
  words := "are increased or decreased by an amount equal to the amount prescribed by those sections \
    on December 31 of the preceding year multiplied by the percentage increase or decrease"
  holding := "The latest determination made on or before the report's original due date governs. Each \
    determination increases or decreases the amount in force on the preceding December 31, so \
    the later figure takes the place of the earlier one for every report that § 171.006(c) \
    makes it apply to."
  changed := false

end CaseLaw

end TxLaw.Rules.TX.FranchiseTaxThresholds
