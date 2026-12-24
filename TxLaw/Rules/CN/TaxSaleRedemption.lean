import TxLaw.Rules.Core

/-!
# Redeeming property sold for unpaid taxes: Constitution art. VIII § 13 and Tax Code § 34.21

Written from the official text as downloaded (current through 2025): types,
the text clause by clause, and what follows from it. Read in: Tax Code
§ 34.01(j), (k) (what a taxing unit bids, and that it need not pay it at
once), § 1.03 (the Code Construction Act applies to the Tax Code), § 1.06 (an
act whose last day is a weekend or holiday is timely the next business day) and
Government Code §§ 311.002, 311.005(12) ("year" means 12 consecutive months),
311.014 (counting days and months; weekends) and 662.003 (holidays).

Two classes of property:
* **Residence homesteads, land designated for agricultural use, mineral
  interests.** Constitution § 13(c): two years from the filing of the
  purchaser's deed, with a premium "not exceeding" 25 percent in the first year
  and 50 percent in the last. Tax Code § 34.21(a): "on or before the second
  anniversary", with a premium "of" 25 or 50 percent. § 34.21(b)–(d) cover
  property bid off to, or resold by, a taxing unit.
* **Other real property.** Constitution § 13(e): "within six months", premium
  not exceeding 25 percent. Tax Code § 34.21(e): "not later than the 180th day".

Stated as theorems, not settled quietly:
* "six months" and "the 180th day" can end on different days. Deed filed
  1 July 2025: a redemption on 31 December 2025 is within § 13(e) and late
  under § 34.21(e)(1) (`four_day_gap`); this holds whether or not the six
  months' last day is counted and with § 311.014(b)'s weekend extension.
  Which way the gap runs for other deeds depends on choices: for a deed filed
  1 September 2025 the 180th day is Saturday 28 February 2026, and with
  § 311.014(b) the statute reaches Monday 2 March, after the six months end
  on Sunday 1 March (`tx_e_can_outrun_cn_e`), unless a weekend rule is
  borrowed for the Constitution, which neither text provides. This file does
  not say the statute is unconstitutional; it shows the two texts can give
  different last days.
* § 34.21 measures homestead and agricultural status "when the suit or the
  application for the warrant was filed". Read § 13(c) as looking to status
  at the sale and § 13(d) as a power only to narrow it, and the statute gives
  two years where § 13(c) does not: to a suit-sale homestead the owner left
  after the suit was filed (`suit_sale_classes_can_differ`), and to a
  warrant-sale house the owner moved into after the warrant application the
  other way round (`warrant_sale_classes_can_differ`). Both depend on the
  timing choice in `c`.
* the § 34.21(d) top-up can bring what an owner pays above 150 percent of
  either sale price (`c_plus_d_can_exceed_both_caps`); whether that payment is
  part of the redemption price § 13(c) caps is not said.

Dates are `Day`s. Money is in cents; amounts with a premium are
kept times 100, so 25 percent of an odd number of cents needs no rounding.

Not modelled: § 34.21(f)–(l) (paying the assessor-collector, itemized costs,
possession, quitclaim deeds, transfer of the right); § 34.21(b)(2) and
§ 34.01(p) (warrant sales bid off to a taxing unit); legal holidays under
Government Code § 311.014(b) and Tax Code § 1.06 (weekends are modelled, in
`aTimely`, `aTimelyMar1` and `e1TimelyWkd`; a holiday can only move a last day
later); personal property, for which neither
text gives a right of redemption. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CN.TaxSaleRedemption

/-! ## 1. Types -/

/-- Government Code § 311.014(b), weekends only: "If the last day of any period
is a Saturday, Sunday, or legal holiday, the period is extended to include the
next day that is not" one. Holidays are not modelled; they can only push the
day later. -/
def weekendExtend (d : Day) : Day := d.rollPast isWeekend

/-- How the property came to be sold. -/
inductive SaleBasis where
  /-- A suit to foreclose the tax lien. -/
  | suit
  /-- Seizure under a tax warrant, Tax Code ch. 33, subch. E. -/
  | warrant
  deriving DecidableEq, Repr

/-- What the two texts ask about the property, to sort it into a class. -/
structure Status where
  /-- Const. § 13(d), § 34.21(a), (e) -/
  basis : SaleBasis := .suit
  /-- Residence homestead of the owner "when the suit or the application for
  the warrant was filed". § 34.21(a), (e); Const. § 13(d) -/
  homesteadAtFiling : Bool := false
  /-- Land designated for agricultural use (§ 34.21(g)(1)) at that time. -/
  agAtFiling : Bool := false
  /-- A residence homestead when sold for unpaid taxes. Const. § 13(c) -/
  homesteadAtSale : Bool := false
  /-- Land designated for agricultural use when sold. Const. § 13(c) -/
  agAtSale : Bool := false
  /-- A mineral interest. Const. § 13(c), § 34.21(a), (e) -/
  mineral : Bool := false
  deriving DecidableEq, Repr

/-- What a purchaser paid. Const. § 13(c), (e); § 34.21(a), (c). -/
structure Paid where
  /-- "the amount the purchaser bid for the property" / "paid for the property" -/
  price : Cents
  /-- The deed recording fee ("Tax Deed Recording Fee"). -/
  deedFee : Cents := 0
  /-- Taxes, penalties, interest and costs paid on the property (§ 34.21(g)(2)). -/
  taxesEtc : Cents := 0
  deriving DecidableEq, Repr

/-- "the aggregate total": everything the purchaser paid. -/
def Paid.aggregate (p : Paid) : Cents := p.price + p.deedFee + p.taxesEtc

/-- An amount with a premium of `pct` percent, times 100 (exact). -/
def withPremiumX100 (p : Paid) (pct : Nat) : Nat := p.aggregate * (100 + pct)

/-! ## 2. The text, clause by clause -/

/-! ### Constitution art. VIII § 13 -/

/-- § 13(c): "a residence homestead, land designated for agricultural use, or a
mineral interest sold for unpaid taxes". **A choice:** status as of the sale;
(c) does not say when. (d) would be needless if (c) already looked to the day
the suit was filed. -/
def c (s : Status) : Bool := s.homesteadAtSale || s.agAtSale || s.mineral

/-- § 13(d): "If the residence homestead or land designated for agricultural
use is sold pursuant to a suit", the Legislature "may limit the application of
Subsection (c)" to property so used "when the suit was filed". This is (c)
with that limit taken up in full: the narrowest class (d) allows.
**A choice:** a limit only narrows (c) as read in `c` (status at sale), and
it pairs homestead with homestead and agricultural land with agricultural
land; a property that was a homestead at the sale and agricultural land at
filing falls outside it. -/
def cAsLimitedByD (s : Status) : Bool :=
  match s.basis with
  | .suit => (s.homesteadAtSale && s.homesteadAtFiling) || (s.agAtSale && s.agAtFiling) || s.mineral
  | .warrant => c s

/-- § 13(c): "within two years from date of the filing for record of the
Purchaser's Deed". **A choice:** 24 months counted as § 311.014(c) counts them,
last day included (`plusMonths`). The Code Construction Act reaches codes (§ 311.002), not the
Constitution; this borrows its rule. -/
def cTimely (filed redeem : Day) : Bool := redeem ≤ plusMonths filed 24

/-- § 13(c)(1) "Within the first year of the redemption period", (c)(2) "within
the last year". The first year ends 12 months after filing, inclusive (same
choice as `cTimely`). -/
def inFirstYear (filed redeem : Day) : Bool := redeem ≤ plusMonths filed 12

/-- § 13(c)(1)–(2): the premium may not exceed "25 percent of the aggregate
total" in the first year, "50 percent" in the last. -/
def cCapPct (filed redeem : Day) : Nat := if inFirstYear filed redeem then 25 else 50

/-- § 13(e): "within six months from the date of filing for record of the
Purchaser's Deed". **A choice:** six months counted as § 311.014(c) counts
them, last day included (as `cTimely`), and not extended past a weekend or
holiday: § 311.014(b) is a rule for codes, and § 13 has none. -/
def eTimely (filed redeem : Day) : Bool := redeem ≤ plusMonths filed 6

/-- The other reading of § 13(e)'s "within six months from": the day six
months on is excluded. Kept only to show which results depend on the choice
in `eTimely`. -/
def eTimelyExcl (filed redeem : Day) : Bool := redeem < plusMonths filed 6

/-- § 13(e): premium "not exceeding 25 percent of the aggregate total". -/
def eCapPct : Nat := 25

/-! ### Tax Code § 34.21 -/

/-- § 34.21(a), (e): the two-year class is property used as the owner's
residence homestead or designated for agricultural use "when the suit or the
application for the warrant was filed", or a mineral interest. -/
def txTwoYear (s : Status) : Bool := s.homesteadAtFiling || s.agAtFiling || s.mineral

/-- § 34.21(a): "on or before the second anniversary of the date on which the
purchaser's deed is filed for record". When that day is a Saturday or Sunday the
owner has until the next business day: § 1.06 ("An act is timely if ... the last
day for the performance of the act is ... a Saturday, Sunday, or legal state or
national holiday; and ... the act is performed on the next regular business
day"), and likewise § 311.014(b) through § 1.03. Holidays are not modelled, so a
redemption late here may still be timely if the anniversary, or the day a weekend
moves it to, is a legal holiday.
**A choice** for a deed filed on 29 February: the anniversary is 24 months by
§ 311.014(c), so 28 February. -/
def aTimely (filed redeem : Day) : Bool := redeem ≤ weekendExtend (plusMonths filed 24)

/-- The other reading for a 29 February deed: in a common year its
anniversary is 1 March. Kept only to show that the choice in `aTimely` can
decide a case. -/
def anniversaryMar1 (filed : Day) (k : Nat) : Day :=
  let f := Date.ofDay filed
  if f.month == 2 && f.day == 29 && !isLeapYear (f.year + k) then date (f.year + k) 3 1
  else plusYears filed k

/-- § 34.21(a) on the 1-March reading, extended past a weekend as in `aTimely`. -/
def aTimelyMar1 (filed redeem : Day) : Bool := redeem ≤ weekendExtend (anniversaryMar1 filed 2)

/-- § 34.21(a): "a redemption premium of 25 percent ... during the first year
... or 50 percent ... during the second year". A year is 12 months
(§ 311.005(12)), ending on the anniversary (§ 311.014(c)). **A choice:** the
first year is not extended past a weekend, as the last day to redeem is in
`aTimely`; its end sets the premium, not whether the redemption is in time
(`CaseLaw.weekendRuleForFirstYear`). -/
def aPremiumPct (filed redeem : Day) : Nat := if inFirstYear filed redeem then 25 else 50

/-- § 34.21(a), (c): what the owner pays the purchaser, times 100. -/
def aDueX100 (filed redeem : Day) (p : Paid) : Nat := withPremiumX100 p (aPremiumPct filed redeem)

/-- § 34.21(b)(1): property bid off to a taxing unit under § 34.01(j) and not
resold: "the lesser of the amount of the judgment ... or the market value ...
plus" the deed fee and the unit's costs. No premium. This is the unit's bid
under § 34.01(j) plus fee and costs, so it is within § 13(c) if the bid counts
as "the amount of money paid for the property". But under § 34.01(k) payment
of the judgment "may not be required of the purchasing taxing unit until the
property is redeemed or resold", so the unit may have paid no money; on that
reading (b)(1) asks more than (c)'s aggregate. Not decided here. -/
def b1Due (judgment marketValue deedFee costs : Cents) : Cents :=
  min judgment marketValue + deedFee + costs

/-- § 34.01(j): the officer bids the property off to the taxing unit "for the
aggregate amount of the judgment ... or for the market value ..., whichever is
less". -/
def taxingUnitBid (judgment marketValue : Cents) : Cents := min judgment marketValue

/-- § 34.21(d): if what the owner paid under (c) "is less than the amount of
the judgment", the owner pays the taxing unit "the difference", times 100. -/
def dTopUpX100 (judgment paidUnderCX100 : Nat) : Nat := judgment * 100 - paidUnderCX100

/-- § 34.21(c) and (d) together: all the owner pays to redeem resold property, times 100. -/
def cdTotalX100 (filed redeem : Day) (p : Paid) (judgment : Cents) : Nat :=
  let toPurchaser := aDueX100 filed redeem p
  toPurchaser + dTopUpX100 judgment toPurchaser

/-- § 34.21(e)(1): "not later than the 180th day following the date on which
the purchaser's or taxing unit's deed is filed for record". The day of filing
is not counted (§ 311.014(a)). No weekend extension; see `e1TimelyWkd`. -/
def e1Timely (filed redeem : Day) : Bool := redeem ≤ filed.plus 180

/-- § 34.21(e)(1) with § 311.014(b) applied for weekends (Tax Code § 1.03
applies the Code Construction Act to the Tax Code). Holidays are not
modelled, so a redemption timely here is timely; one late here may still be
timely if the extended day is a legal holiday. -/
def e1TimelyWkd (filed redeem : Day) : Bool := redeem ≤ weekendExtend (filed.plus 180)

/-- § 34.21(e)(2): the premium "may not exceed 25 percent". -/
def e2CapPct : Nat := 25

/-- § 34.21(e): "in the same manner and by paying the same amounts as
prescribed by Subsection (a) ... except" that (e)(2) caps the premium. -/
def ePremiumPct (filed redeem : Day) : Nat := min (aPremiumPct filed redeem) e2CapPct

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CN, "8.13"), (.TX, "34.21"), (.TX, "34.01"), (.TX, "34.05"), (.TX, "1.03"), (.TX, "1.06"),
   (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.014"), (.GV, "662.003")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- **Six calendar months are 181 to 184 days.** From any date, the day six
months later (§ 311.014(c)) is at least 181 and at most 184 days on. -/
theorem six_months_is_181_to_184_days (t : Day) :
    t.plus 181 ≤ plusMonths t 6 ∧ plusMonths t 6 ≤ t.plus 184 :=
  (plusMonths_bounds t).2.2.1

/-- A year of the redemption period (12 months) is 365 or 366 days. -/
theorem first_year_is_365_or_366_days (t : Day) :
    t.plus 365 ≤ plusMonths t 12 ∧ plusMonths t 12 ≤ t.plus 366 :=
  (plusMonths_bounds t).2.2.2.1

/-- **Ignoring § 311.014(b), the statute's 180 days end before the
Constitution's six months.** Every redemption timely under § 34.21(e)(1),
counted without the weekend or holiday extension, is timely under § 13(e) as
read in `eTimely` (or `eTimelyExcl`). With § 311.014(b) this fails: see
`tx_e_can_outrun_cn_e`. -/
theorem tx_e_inside_cn_e (filed redeem : Day)
    (h : e1Timely filed redeem = true) :
    eTimely filed redeem = true ∧ eTimelyExcl filed redeem = true := by
  have := (six_months_is_181_to_184_days filed).1
  simp only [e1Timely, eTimely, eTimelyExcl, decide_eq_true_eq, Day.le_def, Day.lt_def, Day.plus] at *
  omega

/-- The weekend extension never shortens the period, and adds at most two days. -/
theorem weekendExtend_bounds (d : Day) : d ≤ weekendExtend d ∧ weekendExtend d ≤ d.plus 2 := by
  refine ⟨Day.le_rollPast _ _ _, ?_⟩
  unfold weekendExtend
  rw [show (31 : Nat) = 28 + 3 from rfl, rollPast_isWeekend]
  simp only [Day.le_def, Day.plus]
  split
  · exact Nat.le_refl _
  · split
    · exact Nat.add_le_add_left (by omega) _
    · exact Nat.le_add_right _ _

/-- **The texts can differ, on every reading considered here.** Deed filed
1 July 2025: the 180th day is Sunday 28 December 2025, extended by § 311.014(b)
to Monday 29 December (not a holiday listed in Gov't Code § 662.003; if it
were, 30 December is not either); six months end 1 January 2026. Redemption
on 31 December 2025 is within § 13(e) whether or not 1 January is counted,
and late under § 34.21(e)(1) with or without the weekend extension. -/
theorem four_day_gap :
    (date 2025 7 1).plus 180 = date 2025 12 28 ∧ isSunday (date 2025 12 28) = true ∧
    plusMonths (date 2025 7 1) 6 = date 2026 1 1 ∧
    eTimely (date 2025 7 1) (date 2025 12 31) = true ∧
    eTimelyExcl (date 2025 7 1) (date 2025 12 31) = true ∧
    e1Timely (date 2025 7 1) (date 2025 12 31) = false ∧
    e1TimelyWkd (date 2025 7 1) (date 2025 12 31) = false := by
  decide

/-- **How big the gap is depends on the choice in `eTimely`.** Deed filed
1 September 2025: six months end 1 March 2026, the 180th day is 28 February.
Counting 1 March (`eTimely`), 1 March is within § 13(e) and after the 180th
day; not counting it (`eTimelyExcl`), every redemption within § 13(e) is
within the bare 180 days, so the gap is empty. -/
theorem gap_depends_on_last_day :
    eTimely (date 2025 9 1) (date 2026 3 1) = true ∧ e1Timely (date 2025 9 1) (date 2026 3 1) = false ∧
    ∀ r : Day, eTimelyExcl (date 2025 9 1) r = true → e1Timely (date 2025 9 1) r = true := by
  have h6 : plusMonths (date 2025 9 1) 6 = (date 2025 9 1).plus 181 := by decide
  refine ⟨by decide, by decide, ?_⟩
  intro r hr
  simp only [eTimelyExcl, e1Timely, decide_eq_true_eq, h6, Day.le_def, Day.lt_def, Day.plus] at *
  omega

/-- **With § 311.014(b) the statute can run past the six months.** Deed filed
1 September 2025: the 180th day is Saturday 28 February 2026, so the § 34.21(e)(1)
period runs at least to Monday 2 March 2026 (to 3 March if Texas Independence
Day, 2 March, Gov't Code § 662.003(b)(2), is a "legal holiday"). The six months
of § 13(e) end Sunday 1 March 2026, and nothing in § 13 extends them. A
redemption on 2 March is timely under the statute and outside § 13(e) on
either reading of its last day. This rests on not borrowing § 311.014(b) for
the Constitution (`CaseLaw.weekendRuleForConstitution`); it is a divergence,
not a claim that the statute is invalid (it favours the owner). -/
theorem tx_e_can_outrun_cn_e :
    isSaturday (date 2026 2 28) = true ∧ isSunday (date 2026 3 1) = true ∧
    plusMonths (date 2025 9 1) 6 = date 2026 3 1 ∧
    e1TimelyWkd (date 2025 9 1) (date 2026 3 2) = true ∧
    eTimely (date 2025 9 1) (date 2026 3 2) = false ∧
    eTimelyExcl (date 2025 9 1) (date 2026 3 2) = false := by
  decide

/-- **§ 34.21(e)(2) never changes the premium.** Within the 180 days of (e)(1),
even extended past a weekend, the owner is always in the first year, where (a)
already fixes the premium at 25 percent, so the cap of (e)(2) does not bind.
That is § 13(e)'s cap exactly: "of 25 percent" against "not exceeding 25
percent". (A holiday adds at most a few more days; not modelled.) -/
theorem e2_never_binds (filed redeem : Day)
    (h : e1TimelyWkd filed redeem = true) :
    aPremiumPct filed redeem = 25 ∧ ePremiumPct filed redeem = aPremiumPct filed redeem ∧
      ePremiumPct filed redeem = eCapPct := by
  have := (first_year_is_365_or_366_days filed).1
  have hw := (weekendExtend_bounds (filed.plus 180)).2
  have hf : inFirstYear filed redeem = true := by
    simp only [e1TimelyWkd, inFirstYear, decide_eq_true_eq, Day.le_def, Day.plus] at *
    omega
  simp [ePremiumPct, aPremiumPct, hf, e2CapPct, eCapPct]

/-- Redeeming later never costs a lower premium. -/
theorem premium_never_falls (filed r₁ r₂ : Day) (h : r₁ ≤ r₂) :
    aPremiumPct filed r₁ ≤ aPremiumPct filed r₂ := by
  unfold aPremiumPct inFirstYear
  by_cases h₁ : r₁ ≤ plusMonths filed 12 <;> by_cases h₂ : r₂ ≤ plusMonths filed 12 <;>
    simp [h₁, h₂]
  exact h₁ (Nat.le_trans h h₂)

/-- Worked example (of the encoding, not a finding): deed filed 10 March 2025,
aggregate $10,000; the premium is 25 percent through the first anniversary
and 50 percent after: $12,500 on 10 March 2026, $15,000 on 11 March. -/
theorem premium_steps_at_anniversary :
    aDueX100 (date 2025 3 10) (date 2026 3 10) { price := 10_000_00 } = 12_500_00 * 100 ∧
    aDueX100 (date 2025 3 10) (date 2026 3 11) { price := 10_000_00 } = 15_000_00 * 100 := by
  decide

/-- **For a 29 February deed, the reading of "second anniversary" can decide a
case, but a weekend can take the difference away.** Deed filed 29 February 2024:
on the reading in `aTimely` (24 months by § 311.014(c)) the second anniversary
is Saturday 28 February 2026, so the owner has at least until Monday 2 March and
a redemption on 1 March is timely on that reading and on the 1-March reading
(`aTimelyMar1`). (The first year, to 28 February 2025, is 365 days after
filing.) Deed filed 29 February 2028: 28 February 2030 is a Thursday, and a
redemption on 1 March 2030 is late on one reading and timely on the other. -/
theorem leap_day_deed :
    plusMonths (date 2024 2 29) 24 = date 2026 2 28 ∧
    plusMonths (date 2024 2 29) 12 = (date 2024 2 29).plus 365 ∧
    isSaturday (date 2026 2 28) = true ∧
    aTimely (date 2024 2 29) (date 2026 3 1) = true ∧ aTimelyMar1 (date 2024 2 29) (date 2026 3 1) = true ∧
    aTimely (date 2028 2 29) (date 2030 3 1) = false ∧ aTimelyMar1 (date 2028 2 29) (date 2030 3 1) = true := by
  decide

/-- **A second anniversary on a weekend.** Deed filed 14 March 2024 on a
homestead: the anniversary is Saturday 14 March 2026, so a redemption on Monday
16 March is timely under § 34.21(a) and one on 17 March is not (no holiday is
involved). 16 March is after § 13(c)'s two years as read in `cTimely`
(`CaseLaw.weekendRuleForConstitution`); the difference favours the owner. -/
theorem weekend_anniversary :
    isSaturday (date 2026 3 14) = true ∧ plusMonths (date 2024 3 14) 24 = date 2026 3 14 ∧
    aTimely (date 2024 3 14) (date 2026 3 16) = true ∧ aTimely (date 2024 3 14) (date 2026 3 17) = false ∧
    cTimely (date 2024 3 14) (date 2026 3 16) = false := by
  decide

-- The first year is not extended: deed filed 14 March 2025, first anniversary
-- Saturday 14 March 2026, and Monday 16 March is at 50 percent on this reading.
#guard aPremiumPct (date 2025 3 14) (date 2026 3 14) == 25 &&
  aPremiumPct (date 2025 3 14) (date 2026 3 16) == 50

/-- A limit only narrows: the class § 13(d) allows is inside § 13(c) as read. -/
theorem d_only_narrows (s : Status) (h : cAsLimitedByD s = true) : c s = true := by
  cases hb : s.basis <;> simp only [cAsLimitedByD, c, hb, Bool.or_eq_true, Bool.and_eq_true] at h ⊢ <;>
    first | exact h | (rcases h with (⟨h1, _⟩ | ⟨h1, _⟩) | h1 <;> simp [h1])

/-- **For a suit sale, § 34.21 stays within the limit § 13(d) allows.** Every
property in the narrowest class (d) permits gets the two years of § 34.21(a). -/
theorem tx_covers_d_limit_for_suits (s : Status) (hb : s.basis = .suit)
    (h : cAsLimitedByD s = true) : txTwoYear s = true := by
  simp only [cAsLimitedByD, txTwoYear, hb, Bool.or_eq_true, Bool.and_eq_true] at h ⊢
  rcases h with (⟨_, h1⟩ | ⟨_, h1⟩) | h1 <;> simp [h1]

/-- **For a suit sale, the statute can reach past (c) as read here.** A
homestead when the suit was filed, which the owner left before the sale:
§ 34.21(a) gives two years; § 13(c), read as looking to status at the sale
(`c`), does not cover it, leaving it to § 13(e)'s six months. This depends on
the timing choice in `c`: if § 13(c) looks to the day of filing, there is no
difference. Not a claim that the statute is invalid. -/
theorem suit_sale_classes_can_differ :
    ∃ s : Status, s.basis = .suit ∧ c s = false ∧ cAsLimitedByD s = false ∧ txTwoYear s = true :=
  ⟨{ basis := .suit, homesteadAtFiling := true }, by decide⟩

/-- **For a warrant sale, the classes can differ the other way.** § 13(d)
speaks only of property "sold pursuant to a suit"; § 34.21 also looks to "the
application for the warrant". A house the owner moved into after the warrant
application and lived in when it was sold: a homestead under § 13(c) as read
here (two years), other property under § 34.21(e) (180 days). Depends on the
same timing choice. -/
theorem warrant_sale_classes_can_differ :
    ∃ s : Status, s.basis = .warrant ∧ cAsLimitedByD s = true ∧ txTwoYear s = false :=
  ⟨{ basis := .warrant, homesteadAtSale := true }, by decide⟩

/-- In that case: deed filed 1 July 2025, redemption on 1 March 2026 is timely
under § 13(c) and late under § 34.21(e)(1), even with the weekend extension. -/
theorem warrant_sale_dates :
    cTimely (date 2025 7 1) (date 2026 3 1) = true ∧ e1TimelyWkd (date 2025 7 1) (date 2026 3 1) = false := by
  decide

/-- Worked example of § 34.21(b)(1): judgment $10,000, market value in the
judgment $5,000, deed fee $50, costs $200: the owner pays the taxing unit
$5,250. -/
example : b1Due 10_000_00 5_000_00 50_00 200_00 = 5_250_00 := rfl

/-- **The § 34.21(d) top-up can take the owner past 150 percent of either sale
price.** Judgment $10,000, market value in the judgment $5,000, so the taxing
unit bid $5,000 (§ 34.01(j)); it resold for $1,000. Redeeming in the second
year the owner pays the purchaser $1,500 and the taxing unit $8,500: $10,000,
more than 150 percent of $1,000 and of $5,000. Whether the (d) payment is part
of the price § 13(c) caps, or the owner's tax debt collected at redemption
(compare § 34.01(l)), the texts do not say; this is not a claim that (d) is
invalid. -/
theorem c_plus_d_can_exceed_both_caps :
    let filed : Day := date 2025 1 15
    let redeem : Day := date 2026 6 1
    cdTotalX100 filed redeem { price := 1_000_00 } 10_000_00 = 10_000_00 * 100 ∧
    withPremiumX100 { price := 1_000_00 } (cCapPct filed redeem) < 10_000_00 * 100 ∧
    withPremiumX100 { price := taxingUnitBid 10_000_00 5_000_00 } (cCapPct filed redeem)
      < 10_000_00 * 100 := by
  refine ⟨rfl, ?_, ?_⟩ <;> decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `cTimely`, `inFirstYear`, `cCapPct`, `eTimely`, `aTimely`, `aPremiumPct`,
`gap_depends_on_last_day`, `leap_day_deed` and `weekend_anniversary` depend on
this. -/
def howPeriodsAreCounted : OpenQuestion where
  sections := [(.CN, "8.13"), (.TX, "34.21")]
  question := "How are Const. art. VIII § 13(c)'s 'two years' and 'first year' and \
    § 13(e)'s 'six months' counted (the Code Construction Act does not reach the \
    Constitution), is the day the months end on included in 'within six months \
    from', and when is the 'second anniversary' in § 34.21(a) of a deed filed on \
    29 February: 28 February or 1 March?"
  assumed := "Calendar months counted as Gov't Code § 311.014(c) counts them, ending on \
    the same day number or the month's last day, that day included; the first year \
    ends on the first anniversary; a 29 February deed's anniversaries fall on 28 \
    February (`plusMonths`, `cTimely`, `inFirstYear`, `eTimely`, `aTimely`, which then \
    rolls § 34.21(a)'s last day past a weekend)."

/-- `eTimely`, `cTimely`, `tx_e_can_outrun_cn_e` and `weekend_anniversary`
depend on this. -/
def weekendRuleForConstitution : OpenQuestion where
  sections := [(.CN, "8.13"), (.TX, "1.06"), (.GV, "311.014")]
  question := "When the last day of Const. art. VIII § 13(c)'s two years or § 13(e)'s \
    six months is a Saturday, Sunday or legal holiday, is the period extended to \
    the next business day, as Gov't Code § 311.014(b) and Tax Code § 1.06 extend \
    the periods of § 34.21? Neither § 13 nor Gov't Code § 311.002 says so."
  assumed := "No: the constitutional periods end on their calendar day (`eTimely`, \
    `cTimely`), while § 34.21(a) and (e)(1) are extended past a weekend (`aTimely`, \
    `e1TimelyWkd`)."

/-- `c`, `cAsLimitedByD`, `suit_sale_classes_can_differ` and
`warrant_sale_classes_can_differ` depend on this. -/
def whenIsStatusMeasured : OpenQuestion where
  sections := [(.CN, "8.13"), (.TX, "34.21")]
  question := "At what time does Const. art. VIII § 13(c) ask whether property is a \
    residence homestead or land designated for agricultural use; does § 13(d)'s \
    power to 'limit the application of Subsection (c)' to property so used 'when \
    the suit was filed' only narrow (c) or substitute the filing date; and may \
    § 34.21 measure status when the application for a tax warrant was filed, when \
    § 13(d) speaks only of property 'sold pursuant to a suit'?"
  assumed := "§ 13(c) looks to the property's status when sold; for suit sales \
    § 13(d) only narrows that class, to property with the same status both at \
    filing and at sale (`c`, `cAsLimitedByD`)."

/-- `inFirstYear` as used by `aPremiumPct` depends on this. -/
def weekendRuleForFirstYear : OpenQuestion where
  sections := [(.TX, "34.21"), (.TX, "1.06"), (.GV, "311.014")]
  question := "When the first anniversary of the deed's filing is a Saturday, Sunday or \
    legal holiday, does an owner who redeems on the next business day pay the 25 percent \
    premium of § 34.21(a)'s 'first year of the redemption period' (Gov't Code \
    § 311.014(b), Tax Code § 1.06), or the 50 percent of the second year?"
  assumed := "50 percent: the weekend rules are applied to the last day to redeem, not to \
    the end of the first year, which sets the premium (`inFirstYear`, `aPremiumPct`)."

theorem howPeriodsAreCounted_settled : Settled howPeriodsAreCounted := sorry
theorem weekendRuleForConstitution_settled : Settled weekendRuleForConstitution := sorry
theorem whenIsStatusMeasured_settled : Settled whenIsStatusMeasured := sorry
theorem weekendRuleForFirstYear_settled : Settled weekendRuleForFirstYear := sorry

end CaseLaw

end TxLaw.Rules.CN.TaxSaleRedemption
