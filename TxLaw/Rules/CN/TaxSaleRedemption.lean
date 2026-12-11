import TxLaw.Rules.Core

/-!
# Redeeming property sold for unpaid taxes: Constitution art. VIII § 13 and Tax Code § 34.21

Written from the official text as downloaded (current through 2025): types,
the text clause by clause, and what follows from it. Read in: Tax Code
§ 34.01(j) (what a taxing unit bids), § 1.03 (the Code Construction Act
applies to the Tax Code) and Government Code §§ 311.002, 311.005(12) ("year"
means 12 consecutive months) and 311.014(a), (c) (counting days and months).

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
* six calendar months are always 181 to 184 days, so the 180-day window of
  § 34.21(e)(1) ends one to four days before the six months of § 13(e)
  (`six_months_is_181_to_184_days`, `tx_e_window_shorter`). This file does
  not say the statute is unconstitutional; it shows the two texts give
  different last days.
* § 34.21 measures homestead and agricultural status "when the suit or the
  application for the warrant was filed"; § 13(d) lets the Legislature do that
  only for property "sold pursuant to a suit". For a warrant sale the two can
  put one property in different classes (`warrant_sale_classes_can_differ`).
* the § 34.21(d) top-up can bring what an owner pays above 150 percent of
  either sale price (`c_plus_d_can_exceed_both_caps`); whether that payment is
  part of the redemption price § 13(c) caps is not said.

Dates are proleptic Gregorian. Money is in cents; amounts with a premium are
kept times 100, so 25 percent of an odd number of cents needs no rounding.

Not modelled: § 34.21(f)–(l) (paying the assessor-collector, itemized costs,
possession, quitclaim deeds, transfer of the right); § 34.21(b)(2) and
§ 34.01(p) (warrant sales bid off to a taxing unit); Government Code
§ 311.014(b) (a last day on a weekend or holiday is extended), which can move
the § 34.21 deadlines by a few days; personal property, for which neither text
gives a right of redemption. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CN.TaxSaleRedemption

/-! ## 1. Types -/

/-- A calendar date. `valid` says it exists. -/
structure Date where
  /-- Year, from 1. -/
  y : Nat
  /-- Month, 1–12. -/
  m : Nat
  /-- Day of the month, from 1. -/
  d : Nat
  deriving DecidableEq, Repr

/-- Gregorian leap year. -/
def isLeap (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

/-- Days in month `m`. -/
def monthLen (leap : Bool) : Nat → Nat
  | 1 => 31 | 2 => if leap then 29 else 28 | 3 => 31 | 4 => 30 | 5 => 31 | 6 => 30
  | 7 => 31 | 8 => 31 | 9 => 30 | 10 => 31 | 11 => 30 | 12 => 31 | _ => 0

/-- Days in the year before month `m` begins. -/
def daysBefore (leap : Bool) (m : Nat) : Nat :=
  let l := if leap then 1 else 0
  match m with
  | 1 => 0 | 2 => 31 | 3 => 59 + l | 4 => 90 + l | 5 => 120 + l | 6 => 151 + l
  | 7 => 181 + l | 8 => 212 + l | 9 => 243 + l | 10 => 273 + l | 11 => 304 + l
  | 12 => 334 + l | _ => 0

/-- Days in the years before year `y`. -/
def daysBeforeYear (y : Nat) : Nat := 365 * (y - 1) + (y - 1) / 4 - (y - 1) / 100 + (y - 1) / 400

/-- Day number: consecutive dates have consecutive numbers. -/
def ord (t : Date) : Nat := daysBeforeYear t.y + daysBefore (isLeap t.y) t.m + t.d

/-- The date exists. -/
def Date.valid (t : Date) : Prop := 1 ≤ t.y ∧ 1 ≤ t.m ∧ t.m ≤ 12 ∧ 1 ≤ t.d ∧ t.d ≤ monthLen (isLeap t.y) t.m

/-- `k` months after `t`, by Government Code § 311.014(c): "the same numerical
day in the concluding month ... unless there are not that many days in the
concluding month, in which case ... the last day of that month". -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := (t.m - 1) + k
  let y' := t.y + i / 12
  let m' := i % 12 + 1
  ⟨y', m', min t.d (monthLen (isLeap y') m')⟩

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
use is sold pursuant to a suit", the Legislature may limit (c) to property so
used "when the suit was filed". This is (c) with that limit taken up. -/
def cAsLimitedByD (s : Status) : Bool :=
  match s.basis with
  | .suit => s.homesteadAtFiling || s.agAtFiling || s.mineral
  | .warrant => c s

/-- § 13(c): "within two years from date of the filing for record of the
Purchaser's Deed". **A choice:** 24 months counted as § 311.014(c) counts them,
last day included. The Code Construction Act reaches codes (§ 311.002), not the
Constitution; this borrows its rule. -/
def cTimely (filed redeem : Date) : Bool := ord redeem ≤ ord (addMonths filed 24)

/-- § 13(c)(1) "Within the first year of the redemption period", (c)(2) "within
the last year". The first year ends 12 months after filing, inclusive (same
choice as `cTimely`). -/
def inFirstYear (filed redeem : Date) : Bool := ord redeem ≤ ord (addMonths filed 12)

/-- § 13(c)(1)–(2): the premium may not exceed "25 percent of the aggregate
total" in the first year, "50 percent" in the last. -/
def cCapPct (filed redeem : Date) : Nat := if inFirstYear filed redeem then 25 else 50

/-- § 13(e): "within six months from the date of filing for record of the
Purchaser's Deed". **A choice:** six months counted as § 311.014(c) counts
them, last day included (as `cTimely`). -/
def eTimely (filed redeem : Date) : Bool := ord redeem ≤ ord (addMonths filed 6)

/-- § 13(e): premium "not exceeding 25 percent of the aggregate total". -/
def eCapPct : Nat := 25

/-! ### Tax Code § 34.21 -/

/-- § 34.21(a), (e): the two-year class is property used as the owner's
residence homestead or designated for agricultural use "when the suit or the
application for the warrant was filed", or a mineral interest. -/
def txTwoYear (s : Status) : Bool := s.homesteadAtFiling || s.agAtFiling || s.mineral

/-- § 34.21(a): "on or before the second anniversary of the date on which the
purchaser's deed is filed for record". **A choice** for a deed filed on
29 February: the anniversary is 24 months by § 311.014(c), so 28 February. -/
def aTimely (filed redeem : Date) : Bool := ord redeem ≤ ord (addMonths filed 24)

/-- § 34.21(a): "a redemption premium of 25 percent ... during the first year
... or 50 percent ... during the second year". A year is 12 months
(§ 311.005(12)), ending on the anniversary (§ 311.014(c)). -/
def aPremiumPct (filed redeem : Date) : Nat := if inFirstYear filed redeem then 25 else 50

/-- § 34.21(a), (c): what the owner pays the purchaser, times 100. -/
def aDueX100 (filed redeem : Date) (p : Paid) : Nat := withPremiumX100 p (aPremiumPct filed redeem)

/-- § 34.21(b)(1): property bid off to a taxing unit under § 34.01(j) and not
resold: "the lesser of the amount of the judgment ... or the market value ...
plus" the deed fee and the unit's costs. No premium. -/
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
def cdTotalX100 (filed redeem : Date) (p : Paid) (judgment : Cents) : Nat :=
  let toPurchaser := aDueX100 filed redeem p
  toPurchaser + dTopUpX100 judgment toPurchaser

/-- § 34.21(e)(1): "not later than the 180th day following the date on which
the purchaser's or taxing unit's deed is filed for record". The day of filing
is not counted (§ 311.014(a)). -/
def e1Timely (filed redeem : Date) : Bool := ord redeem ≤ ord filed + 180

/-- § 34.21(e)(2): the premium "may not exceed 25 percent". -/
def e2CapPct : Nat := 25

/-- § 34.21(e): "in the same manner and by paying the same amounts as
prescribed by Subsection (a) ... except" that (e)(2) caps the premium. -/
def ePremiumPct (filed redeem : Date) : Nat := min (aPremiumPct filed redeem) e2CapPct

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CN, "8.13"), (.TX, "34.21"), (.TX, "34.01"), (.TX, "34.05"), (.TX, "1.03"),
   (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- A year has 365 days, or 366 if it is a leap year. -/
theorem daysBeforeYear_succ (y : Nat) (hy : 1 ≤ y) :
    daysBeforeYear (y + 1) = daysBeforeYear y + (if isLeap y then 366 else 365) := by
  obtain ⟨k, rfl⟩ : ∃ k, y = k + 1 := ⟨y - 1, by omega⟩
  unfold daysBeforeYear
  simp only [Nat.add_sub_cancel]
  have e4 : (k + 1) / 4 = k / 4 + (if (k + 1) % 4 = 0 then 1 else 0) := by split <;> omega
  have e100 : (k + 1) / 100 = k / 100 + (if (k + 1) % 100 = 0 then 1 else 0) := by split <;> omega
  have e400 : (k + 1) / 400 = k / 400 + (if (k + 1) % 400 = 0 then 1 else 0) := by split <;> omega
  have i1 : (k + 1) % 100 = 0 → (k + 1) % 4 = 0 := by omega
  have i2 : (k + 1) % 400 = 0 → (k + 1) % 100 = 0 := by omega
  have hb : k / 100 ≤ k / 4 := by omega
  rw [e4, e100, e400]
  generalize k / 4 = a at *
  generalize k / 100 = b at *
  generalize k / 400 = c at *
  by_cases h4 : (k + 1) % 4 = 0 <;> by_cases h100 : (k + 1) % 100 = 0 <;>
    by_cases h400 : (k + 1) % 400 = 0 <;> simp [isLeap, h4, h100, h400] at * <;> omega

/-- **Six calendar months are 181 to 184 days.** From any date, the day six
months later (§ 311.014(c)) is at least 181 and at most 184 days on. -/
theorem six_months_is_181_to_184_days (t : Date) (hv : t.valid) :
    ord t + 181 ≤ ord (addMonths t 6) ∧ ord (addMonths t 6) ≤ ord t + 184 := by
  obtain ⟨y, m, d⟩ := t
  obtain ⟨hy, hm1, hm2, hd1, hd2⟩ := hv
  simp only at hy hm1 hm2 hd1 hd2
  have hstep := daysBeforeYear_succ y hy
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨
      m = 10 ∨ m = 11 ∨ m = 12 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
  simp only [addMonths, ord, Nat.reduceAdd, Nat.reduceSub, Nat.reduceDiv, Nat.reduceMod,
    Nat.add_zero, hstep] <;>
  generalize isLeap y = a at * <;> generalize isLeap (y + 1) = b at * <;>
  cases a <;> cases b <;> simp [monthLen, daysBefore] at * <;> omega

/-- A year of the redemption period (12 months) is 365 or 366 days. -/
theorem first_year_is_365_or_366_days (t : Date) (hv : t.valid) :
    ord t + 365 ≤ ord (addMonths t 12) ∧ ord (addMonths t 12) ≤ ord t + 366 := by
  obtain ⟨y, m, d⟩ := t
  obtain ⟨hy, hm1, hm2, hd1, hd2⟩ := hv
  simp only at hy hm1 hm2 hd1 hd2
  have hstep := daysBeforeYear_succ y hy
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨
      m = 10 ∨ m = 11 ∨ m = 12 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
  simp only [addMonths, ord, Nat.reduceAdd, Nat.reduceSub, Nat.reduceDiv, Nat.reduceMod,
    hstep] <;>
  generalize isLeap y = a at * <;> generalize isLeap (y + 1) = b at * <;>
  cases a <;> cases b <;> simp [monthLen, daysBefore] at * <;> omega

/-- **The statute's 180 days end before the Constitution's six months.** Every
redemption timely under § 34.21(e)(1) is timely under § 13(e): the statute
never reaches past the constitutional period. -/
theorem tx_e_inside_cn_e (filed redeem : Date) (hv : filed.valid)
    (h : e1Timely filed redeem = true) : eTimely filed redeem = true := by
  have := (six_months_is_181_to_184_days filed hv).1
  simp [e1Timely, eTimely] at *
  omega

/-- **But it is shorter.** For every deed, some day is within the six months of
§ 13(e) and after the 180th day of § 34.21(e)(1): the day after the 180th. -/
theorem tx_e_window_shorter (filed : Date) (hv : filed.valid) :
    ∃ n, ord filed + 180 < n ∧ n ≤ ord (addMonths filed 6) :=
  ⟨ord filed + 181, by omega, (six_months_is_181_to_184_days filed hv).1⟩

/-- A concrete pair. Deed filed 1 July 2025: the 180th day is 28 December 2025,
six months end 1 January 2026. Redemption on 31 December 2025 is within
§ 13(e) and late under § 34.21(e)(1). -/
theorem four_day_gap :
    ord ⟨2025, 7, 1⟩ + 180 = ord ⟨2025, 12, 28⟩ ∧
    addMonths ⟨2025, 7, 1⟩ 6 = ⟨2026, 1, 1⟩ ∧
    eTimely ⟨2025, 7, 1⟩ ⟨2025, 12, 31⟩ = true ∧
    e1Timely ⟨2025, 7, 1⟩ ⟨2025, 12, 31⟩ = false := by
  refine ⟨rfl, rfl, rfl, rfl⟩

/-- And the gap can be a single day: deed filed 1 September 2025, six months
end 1 March 2026, the 180th day is 28 February 2026. -/
theorem one_day_gap :
    ord (addMonths ⟨2025, 9, 1⟩ 6) = ord ⟨2025, 9, 1⟩ + 181 ∧
    ord ⟨2025, 9, 1⟩ + 180 = ord ⟨2026, 2, 28⟩ := by
  refine ⟨rfl, rfl⟩

/-- **§ 34.21(e)(2) never changes the premium.** Within 180 days of filing the
owner is always in the first year, where (a) already fixes the premium at
25 percent, so the cap of (e)(2) does not bind. -/
theorem e2_never_binds (filed redeem : Date) (hv : filed.valid)
    (h : e1Timely filed redeem = true) :
    aPremiumPct filed redeem = 25 ∧ ePremiumPct filed redeem = aPremiumPct filed redeem := by
  have := (first_year_is_365_or_366_days filed hv).1
  have hf : inFirstYear filed redeem = true := by
    simp [e1Timely, inFirstYear] at *
    omega
  simp [ePremiumPct, aPremiumPct, hf, e2CapPct]

/-- For the shorter class the premium § 34.21(e) charges is § 13(e)'s cap
exactly: "of 25 percent" under (a), read with (e), against "not exceeding 25
percent". (For the two-year class `aPremiumPct` and `cCapPct` are the same
test, so there too the statute fixes the premium at the constitutional
maximum.) -/
theorem tx_e_premium_is_cn_e_cap (filed redeem : Date) (hv : filed.valid)
    (h : e1Timely filed redeem = true) : ePremiumPct filed redeem = eCapPct := by
  have := e2_never_binds filed redeem hv h
  simp [eCapPct]
  omega

/-- Redeeming later never costs a lower premium. -/
theorem premium_never_falls (filed r₁ r₂ : Date) (h : ord r₁ ≤ ord r₂) :
    aPremiumPct filed r₁ ≤ aPremiumPct filed r₂ := by
  unfold aPremiumPct inFirstYear
  by_cases h₁ : ord r₁ ≤ ord (addMonths filed 12) <;>
    by_cases h₂ : ord r₂ ≤ ord (addMonths filed 12) <;> simp [h₁, h₂] <;> omega

/-- The premium doubles the day after the first anniversary. Deed filed
10 March 2025, aggregate $10,000: $12,500 on 10 March 2026, $15,000 on 11 March. -/
theorem premium_steps_at_anniversary :
    aDueX100 ⟨2025, 3, 10⟩ ⟨2026, 3, 10⟩ { price := 10_000_00 } = 12_500_00 * 100 ∧
    aDueX100 ⟨2025, 3, 10⟩ ⟨2026, 3, 11⟩ { price := 10_000_00 } = 15_000_00 * 100 := by
  refine ⟨rfl, rfl⟩

/-- A deed filed on 29 February: the first year is 366 days and the second
anniversary is 28 February two years on (the choice in `aTimely`). -/
theorem leap_day_deed :
    addMonths ⟨2024, 2, 29⟩ 12 = ⟨2025, 2, 28⟩ ∧ addMonths ⟨2024, 2, 29⟩ 24 = ⟨2026, 2, 28⟩ ∧
    ord ⟨2025, 2, 28⟩ = ord ⟨2024, 2, 29⟩ + 365 := by
  refine ⟨rfl, rfl, rfl⟩

/-- **For a suit sale, § 34.21 uses exactly the limit § 13(d) allows.** -/
theorem tx_class_is_d_limit_for_suits (s : Status) (h : s.basis = .suit) :
    txTwoYear s = cAsLimitedByD s := by
  simp [txTwoYear, cAsLimitedByD, h]

/-- **For a warrant sale, the classes can differ.** § 13(d) speaks only of
property "sold pursuant to a suit"; § 34.21 also looks to "the application for
the warrant". A house the owner moved into after the warrant application and
lived in when it was sold: a homestead under § 13(c) as read here (two years),
other property under § 34.21(e) (180 days). -/
theorem warrant_sale_classes_can_differ :
    ∃ s : Status, s.basis = .warrant ∧ cAsLimitedByD s = true ∧ txTwoYear s = false :=
  ⟨{ basis := .warrant, homesteadAtSale := true }, by decide⟩

/-- In that case: deed filed 1 July 2025, redemption on 1 March 2026 is timely
under § 13(c) and late under § 34.21(e)(1). -/
theorem warrant_sale_dates :
    cTimely ⟨2025, 7, 1⟩ ⟨2026, 3, 1⟩ = true ∧ e1Timely ⟨2025, 7, 1⟩ ⟨2026, 3, 1⟩ = false := by
  refine ⟨rfl, rfl⟩

/-- **§ 34.21(b)(1) charges no more than the taxing unit's bid.** Property bid
off to a taxing unit costs the owner exactly what § 34.01(j) has the unit bid,
plus fee and costs, with no premium; that is within § 13(c) on any reading of
"the amount of money paid for the property" that counts the bid. -/
theorem b1_is_bid_plus_costs (judgment mv fee costs : Cents) (filed redeem : Date) :
    b1Due judgment mv fee costs * 100 ≤
      withPremiumX100 { price := taxingUnitBid judgment mv, deedFee := fee, taxesEtc := costs }
        (cCapPct filed redeem) := by
  show (min judgment mv + fee + costs) * 100 ≤
    (min judgment mv + fee + costs) * (100 + cCapPct filed redeem)
  exact Nat.mul_le_mul_left _ (Nat.le_add_right 100 _)

/-- Redeeming resold property under § 34.21(c) and (d), the owner pays at
least the judgment in all. -/
theorem cd_total_at_least_judgment (filed redeem : Date) (p : Paid) (judgment : Nat) :
    judgment * 100 ≤ cdTotalX100 filed redeem p judgment := by
  show judgment * 100 ≤ aDueX100 filed redeem p + (judgment * 100 - aDueX100 filed redeem p)
  omega

/-- **The § 34.21(d) top-up can take the owner past 150 percent of either sale
price.** Judgment $10,000, market value in the judgment $5,000, so the taxing
unit bid $5,000 (§ 34.01(j)); it resold for $1,000. Redeeming in the second
year the owner pays the purchaser $1,500 and the taxing unit $8,500: $10,000,
more than 150 percent of $1,000 and of $5,000. Whether the (d) payment is part
of the price § 13(c) caps, or the owner's tax debt collected at redemption
(compare § 34.01(l)), the texts do not say; this is not a claim that (d) is
invalid. -/
theorem c_plus_d_can_exceed_both_caps :
    let filed : Date := ⟨2025, 1, 15⟩
    let redeem : Date := ⟨2026, 6, 1⟩
    cdTotalX100 filed redeem { price := 1_000_00 } 10_000_00 = 10_000_00 * 100 ∧
    withPremiumX100 { price := 1_000_00 } (cCapPct filed redeem) < 10_000_00 * 100 ∧
    withPremiumX100 { price := taxingUnitBid 10_000_00 5_000_00 } (cCapPct filed redeem)
      < 10_000_00 * 100 := by
  refine ⟨rfl, ?_, ?_⟩ <;> decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `cTimely`, `inFirstYear`, `cCapPct`, `eTimely`, `aTimely` and the date theorems depend on this. -/
def howPeriodsAreCounted : OpenQuestion where
  sections := [(.CN, "8.13"), (.TX, "34.21")]
  question := "How are Const. art. VIII § 13(c)'s 'two years' and 'first year' and \
    § 13(e)'s 'six months' counted (the Code Construction Act does not reach the \
    Constitution), is the last day included, and when is the 'second anniversary' \
    in § 34.21(a) of a deed filed on 29 February?"
  assumed := "Calendar months counted as Gov't Code § 311.014(c) counts them, ending on \
    the same day number or the month's last day, that day included; the first year \
    ends on the first anniversary; a 29 February deed's anniversaries fall on 28 \
    February (`addMonths`, `cTimely`, `inFirstYear`, `eTimely`, `aTimely`)."

/-- `c`, `cAsLimitedByD` and `warrant_sale_classes_can_differ` depend on this. -/
def whenIsStatusMeasured : OpenQuestion where
  sections := [(.CN, "8.13"), (.TX, "34.21")]
  question := "At what time does Const. art. VIII § 13(c) ask whether property is a \
    residence homestead or land designated for agricultural use, and may § 34.21 \
    measure it when the application for a tax warrant was filed, when § 13(d) \
    allows that only for property 'sold pursuant to a suit'?"
  assumed := "§ 13(c) looks to the property's status when sold, subject to § 13(d) \
    for suit sales (`c`, `cAsLimitedByD`)."

theorem howPeriodsAreCounted_settled : Settled howPeriodsAreCounted := sorry
theorem whenIsStatusMeasured_settled : Settled whenIsStatusMeasured := sorry

end CaseLaw

end TxLaw.Rules.CN.TaxSaleRedemption
