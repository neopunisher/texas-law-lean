import TxLaw.Rules.Core

/-!
# Alcoholic Beverage Code §§ 201.03, 201.04, 201.06, 201.07, 203.01: excise taxes

Written from the official text as downloaded (current through 2025), in three parts:

1. **Types** – volumes, a wine, a payment.
2. **The text, clause by clause** – the distilled spirits rate and its two
   per-package minimums (§ 201.03(a)–(c)), the three wine rates (§ 201.04(a)–(c)),
   the beer rate (§ 203.01), the 2% discount (§ 201.06(b), and its twin § 203.10),
   and the due date (§ 201.07(a), and its twin § 203.03(b)), moved off a weekend or
   holiday by Tax Code § 111.053(a).
3. **Statements and proofs.**

Amounts are kept **exact**. Volumes are whole US fluid drams (1/8 fluid ounce),
so 2 ounces, a half pint, a gallon and a barrel (§ 1.04(14): 31 gallons) are all
representable. Only whole-dram volumes are representable: metric containers
(§ 201.17; 750 ml is about 202.9 drams) are outside the model. Tax is in units of
1/31,744 of a tenth of a cent (31,744 is the number of drams in a barrel), so
every rate in these sections times a whole number of drams is a whole number of
units and nothing is rounded. The text says nothing about rounding, so no
rounding is modelled. That a gallon is 128 fluid ounces and an "ounce" in
§ 201.03(b)–(c) is a fluid ounce is ordinary US measure, not something these
sections say.

Every tax here is computed on a first sale. § 201.03(a), § 201.04(a) and
§ 203.01 say "first sale"; § 201.04(b) and (c) tax "vinous liquor" by the gallon
and name no taxable event, and § 201.07(a) ties the tax on liquor to "the first
sale" (defined in § 201.02). What is a first sale is taken as given.

What the text leaves open is stated, not settled quietly:
* sparkling wine meets § 201.04(c) and also (a) or (b) (`sparkling_meets_two_rates`);
* whether a late payment that § 201.011 treats as complying "for timeliness" is
  still "delinquent" for the discount, under § 201.06(b) and under § 203.10
  (`diligence_delinquency_open`);
* neither due-date section mentions weekends or holidays; Tax Code § 111.053(a)
  ("any state tax") is applied to both (`Due.liquorOn`, `Due.beerOn`).
Each choice is marked "**A choice:**" and listed under `CaseLaw` at the end.

Also proved: the wine bands meet exactly at 14% (14% is in the lower band); the
2-ounce minimum always governs a small package; the (c) minimum governs only
through 6.5 ounces; with (c) in force the schedule is monotone; reading a
"minimum tax" as a floor or as a flat tax differs only for (c) packages of
53–63 drams; no discount when delinquent; the two due-date wordings agree.

Not modelled: what is a "first sale" (§§ 201.02, 203.02), taken as given;
whether packages between 2 ounces and a half pint have been "legalized"
(§ 201.03(c)), taken as an input; metric containers and the commission's tables
(§ 201.17); which days are on the comptroller's holiday list (§ 111.053(b)), taken
as an input, and § 111.053(c); Tax Code § 111.054 (a payment mailed to the
comptroller by the due date is on time; `Payment.paid` is taken as the date that
counts); exemptions, refunds, credits, stamps, bonds and
penalties; whether a low-alcohol wine cooler is "liquor" (§ 1.04(5) says over 5%)
for §§ 201.06–201.07; partial payments. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.AL.AlcoholExciseTaxes

/-! ## 1. Types -/

/-- Fluid drams in a fluid ounce. -/
def ozDrams : Nat := 8
/-- Fluid drams in a gallon (128 fluid ounces). -/
def gallonDrams : Nat := 1024
/-- Fluid drams in a barrel: § 1.04(14), "31 standard gallons". -/
def barrelDrams : Nat := 31 * gallonDrams

/-- Exact amounts of tax are `Nat`s in units of 1/31,744 of a tenth of a cent;
this is the number of those units in one tenth of a cent. -/
def perMill : Nat := barrelDrams

/-- Units of exact tax in one cent. -/
def perCent : Nat := 10 * perMill

/-- A rate in tenths of a cent per gallon, applied to a volume in drams, exactly:
`rate × drams / 1024` tenths of a cent is `rate × 31 × drams` units. -/
def perGallon (millsPerGallon drams : Nat) : Nat := millsPerGallon * 31 * drams

/-- A wine, for § 201.04, on its first sale. -/
structure Wine where
  /-- Alcohol by volume, in hundredths of a percent: 14% is `1400`. § 201.04(a)–(b). -/
  abv : Nat
  /-- "artificially carbonated and natural sparkling". § 201.04(c). -/
  sparkling : Bool := false
  deriving DecidableEq, Repr

/-- A payment of tax. -/
structure Payment where
  /-- When it was paid. § 201.06(a)–(b), § 203.10. -/
  paid : Day
  /-- "the person exercised reasonable diligence to comply with the filing
  requirements". § 201.011. -/
  reasonableDiligence : Bool := false
  /-- "the making of a late payment is not the fault of the person". § 201.011. -/
  notAtFault : Bool := false
  deriving DecidableEq, Repr

/-- § 201.011: a payment "not made on time" still "complies with the filing
requirements for timeliness ... if the person exercised reasonable diligence
... and ... the making of a late payment is not the fault of the person". Both
are asked. -/
def Payment.excused (p : Payment) : Bool := p.reasonableDiligence && p.notAtFault

/-! ## 2. The text, clause by clause -/

namespace Spirits

/-- § 201.03(a): "at the rate of $2.40 per gallon" — 2,400 tenths of a cent. -/
def a (drams : Nat) : Nat := perGallon 2400 drams

/-- § 201.03(b): "packages of distilled spirits containing two ounces or less". -/
def b (drams : Nat) : Bool := drams ≤ 2 * ozDrams

/-- § 201.03(b): "five cents per package". -/
def bMin : Nat := 5 * perCent

/-- § 201.03(c): "less than one-half pint but more than two ounces" (a half
pint is 8 ounces). -/
def c (drams : Nat) : Bool := 2 * ozDrams < drams && drams < 8 * ozDrams

/-- § 201.03(c): "the minimum tax imposed on each of these packages is $0.122". -/
def cMin : Nat := 122 * perMill

/-- Tax on one package.

**A choice:** a "minimum tax" is read as a floor under the rate of (a), so the
package pays the larger of the two. That is the ordinary sense of "minimum".
The other reading, that the minimum is itself the tax on such a package, is
`packageTaxFlat`; the two agree everywhere except (c) packages of 53–63 drams
(`floor_flat_differ_exactly`). Under (b) the choice never matters, because the
(a) rate on two ounces is under five cents (`small_package_pays_five_cents`).

**A choice:** whether (c) is in force is an input, `cInForce`, not decided
here. (c) applies only "should packages [of that size] ever be legalized in this
state", and whether they have been turns on law outside these sections. With (c)
in force the schedule is monotone (`packageTax_monotone_with_c`); without it, a
package (c) presupposes is not lawfully sold would pay less than a 2-ounce one
(`without_c_larger_package_pays_less`). -/
def packageTax (cInForce : Bool) (drams : Nat) : Nat :=
  if b drams then max (a drams) bMin
  else if cInForce && c drams then max (a drams) cMin
  else a drams

/-- The other reading of "minimum tax": the package pays the minimum itself. -/
def packageTaxFlat (cInForce : Bool) (drams : Nat) : Nat :=
  if b drams then bMin
  else if cInForce && c drams then cMin
  else a drams

/-- Tax on a shipment, package by package (both minimums are per package). -/
def shipmentTax (cInForce : Bool) (ps : List Nat) : Nat :=
  (ps.map (packageTax cInForce)).sum

end Spirits

namespace Wine'

/-- § 201.04(a): "first sale of vinous liquor that does not contain over 14
percent of alcohol by volume". -/
def a (w : Wine) : Bool := w.abv ≤ 1400

/-- § 201.04(a): "20.4 cents per gallon". -/
def aRate : Nat := 204

/-- § 201.04(b): "vinous liquor that contains more than 14 percent of alcohol by
volume". (b) taxes the liquor by the gallon; § 201.07(a) ties the tax to the
first sale. -/
def b (w : Wine) : Bool := 1400 < w.abv

/-- § 201.04(b): "40.8 cents per gallon". -/
def bRate : Nat := 408

/-- § 201.04(c): "artificially carbonated and natural sparkling vinous liquor".
Says nothing of alcohol content. -/
def c (w : Wine) : Bool := w.sparkling

/-- § 201.04(c): "51.6 cents per gallon". -/
def cRate : Nat := 516

/-- The rate per gallon, in tenths of a cent.

**A choice:** sparkling wine pays (c) alone. This departs from the literal
words: each of (a), (b) and (c) says "A tax is imposed", so a 12% sparkling wine
literally meets two of them and the literal reading is two taxes
(`rateStacked`). § 311.026 (made applicable by § 1.02) also prefers giving effect
to both provisions where possible, and adding the rates is possible. `rate`
rests only on a structural inference: the section reads as one schedule of
rates, in which (c) is the rate for sparkling wine. -/
def rate (w : Wine) : Nat :=
  if c w then cRate
  else if w.abv ≤ 1400 then aRate
  else bRate

/-- The literal reading of (a)–(c): (c) is added to the still-wine rate. -/
def rateStacked (w : Wine) : Nat :=
  (if w.abv ≤ 1400 then aRate else bRate) + (if c w then cRate else 0)

end Wine'

namespace Beer

/-- § 203.01: "the rate of six dollars per barrel" — 6,000 tenths of a cent per
31,744 drams, which is 6,000 exact units per dram. -/
def tax (drams : Nat) : Nat := 6000 * drams

end Beer

namespace Due

/-- § 201.07(a): "the month following the first sale", for a sale in month `m`
of year `y`. -/
def liquorMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- § 203.03(b): "the month following the month in which the taxable first sale
occurs". Computed by counting months from year zero. -/
def beerMonth (y m : Nat) : Nat × Nat :=
  let next := y * 12 + (m - 1) + 1
  (next / 12, next % 12 + 1)

/-- § 201.07(a): liquor tax "is due and payable on the 15th of the month following
the first sale". This is the day the section names; `liquorOn` is the due date
once a weekend or holiday is allowed for. -/
def liquor (sale : Day) : Day :=
  date (liquorMonth sale.ymd.1 sale.ymd.2.1).1 (liquorMonth sale.ymd.1 sale.ymd.2.1).2 15

/-- § 203.03(b): malt beverage tax "is due and payable on the 15th day of the
month following the month in which the taxable first sale occurs". This is the
day the section names; see `beerOn`. -/
def beer (sale : Day) : Day :=
  date (beerMonth sale.ymd.1 sale.ymd.2.1).1 (beerMonth sale.ymd.1 sale.ymd.2.1).2 15

/-- Tax Code § 111.053(a): "If the date on which a report or payment of any state
tax is due falls on a Saturday, Sunday, or legal holiday included on the list
published for the year ..., the next day that is not a Saturday, Sunday, or legal
holiday included on that list becomes the due date." `holiday` marks the days on
that list.

**A choice:** this Tax Code section is applied to the taxes of the Alcoholic
Beverage Code, as "any state tax" reads. Its chapter reaches a tax imposed outside
Tax Code Title 2 that the comptroller "is required to collect" (§ 111.0021) or "is
required or authorized to collect or administer" (§ 111.0022, absent conflict);
these remittances are "payable to the comptroller" but forwarded to the commission
(§ 201.06(a), § 203.10). Gov't Code § 311.014(b), applied by § 1.02, speaks of "the last day of
any period" and would move a Saturday or Sunday the same way. -/
def moved (holiday : Holidays) (d : Day) : Day := d.rollPast fun x => isWeekend x || holiday x

/-- The due date of the tax on liquor: § 201.07(a)'s day, as moved. -/
def liquorOn (holiday : Holidays) (sale : Day) : Day := moved holiday (liquor sale)

/-- The due date of the tax on malt beverages: § 203.03(b)'s day, as moved. -/
def beerOn (holiday : Holidays) (sale : Day) : Day := moved holiday (beer sale)

/-- The move never makes liquor tax due earlier than the day § 201.07(a) names. -/
theorem liquor_le_liquorOn (holiday : Holidays) (sale : Day) :
    liquor sale ≤ liquorOn holiday sale :=
  LawCore.Day.le_rollPast _ _ _

/-- Nor malt beverage tax earlier than the day § 203.03(b) names. -/
theorem beer_le_beerOn (holiday : Holidays) (sale : Day) : beer sale ≤ beerOn holiday sale :=
  LawCore.Day.le_rollPast _ _ _

end Due

namespace Discount

/-- Paid after the due date. § 201.06(a): "on or before the date it is due";
§ 203.10: "on or before the due date". -/
def late (due paid : Day) : Bool := due < paid

/-- § 201.06(b), § 203.10: "No discount is permitted if the tax is delinquent at
the time of payment."

**A choice:** a late payment that § 201.011 treats as complying "with the filing
requirements for timeliness" is not delinquent. The same reading is used for
liquor and for beer: § 201.011 names no chapter and speaks of "a tax payment",
though it sits in chapter 201. The other reading is `delinquentByDate`. -/
def delinquent (due : Day) (p : Payment) : Bool :=
  late due p.paid && !p.excused

/-- The other reading: delinquent means paid after the due date, § 201.011 aside. -/
def delinquentByDate (due : Day) (p : Payment) : Bool :=
  late due p.paid

/-- § 201.06(b), for the tax on liquor (due under § 201.07(a), as moved by Tax Code
§ 111.053(a)). With no `holiday` given, only weekends move the date. -/
def liquorDelinquent (sale : Day) (p : Payment) (holiday : Holidays := noHolidays) : Bool :=
  delinquent (Due.liquorOn holiday sale) p

/-- § 203.10, for the tax on malt beverages (due under § 203.03(b), as moved). -/
def beerDelinquent (sale : Day) (p : Payment) (holiday : Holidays := noHolidays) : Bool :=
  delinquent (Due.beerOn holiday sale) p

/-- § 201.06(b), § 203.10: "A discount of two percent of the amount due shall be
withheld by the permittee". Returned as 100 times the amount to remit, so the
2% is exact. -/
def remit100 (due : Nat) (delinquent : Bool) : Nat :=
  if delinquent then 100 * due else 98 * due

end Discount

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.AL, "201.03"), (.AL, "201.04"), (.AL, "201.06"), (.AL, "201.07"), (.AL, "203.01"),
   (.AL, "1.02"), (.AL, "1.04"), (.AL, "201.01"), (.AL, "201.011"), (.AL, "201.02"),
   (.AL, "201.17"), (.AL, "203.02"), (.AL, "203.03"), (.AL, "203.10"), (.GV, "311.014"),
   (.GV, "311.026"), (.TX, "111.053"), (.TX, "111.0021"), (.TX, "111.0022")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Distilled spirits -/

open Spirits in
/-- A minimum is a floor, never a ceiling: a package always pays at least the (a) rate. -/
theorem a_le_packageTax (cIn : Bool) (d : Nat) : a d ≤ packageTax cIn d := by
  simp only [packageTax, Nat.max_def]
  repeat' split
  all_goals omega

open Spirits in
/-- **The (b) minimum always governs a small package.** At $2.40 a gallon, two
ounces is 3.75 cents, under the 5-cent minimum; so every package of two ounces
or less pays exactly 5 cents. -/
theorem small_package_pays_five_cents (cIn : Bool) (d : Nat) (h : d ≤ 16) :
    packageTax cIn d = bMin := by
  simp only [packageTax, b, ozDrams, a, perGallon, bMin, perCent, perMill, barrelDrams,
    gallonDrams, Nat.max_def]
  simp only [show d ≤ 2 * 8 from h, decide_true, ite_true]
  split <;> omega

open Spirits in
/-- Between 2 ounces and a half pint, with (c) in force: the larger of the (a)
rate and $0.122. -/
theorem packageTax_mid (d : Nat) (h1 : 16 < d) (h2 : d < 64) :
    packageTax true d = max (a d) cMin := by
  simp [packageTax, b, c, ozDrams, show ¬ d ≤ 16 by omega, h1, h2]

open Spirits in
/-- From a half pint up, and between 2 ounces and a half pint without (c): the (a) rate alone. -/
theorem packageTax_rate (cIn : Bool) (d : Nat) (h1 : 16 < d) (h2 : cIn = false ∨ 64 ≤ d) :
    packageTax cIn d = a d := by
  rcases h2 with h2 | h2
  · simp [packageTax, b, ozDrams, show ¬ d ≤ 16 by omega, h2]
  · simp [packageTax, b, c, ozDrams, show ¬ d ≤ 16 by omega, show ¬ d < 64 by omega]

open Spirits in
/-- **The (c) minimum governs only through 6.5 ounces.** At 6.5 ounces (52 drams)
the (a) rate is 12.1875 cents, under $0.122; from 6.625 ounces (53 drams) it is
over, so (c) changes nothing between there and the half pint. The bound is
stated through 52 whole drams; the exact crossover (about 6.507 ounces) falls
between two representable volumes. -/
theorem c_minimum_reach (d : Nat) :
    (16 < d → d ≤ 52 → packageTax true d = cMin) ∧
    (53 ≤ d → d < 64 → packageTax true d = a d) := by
  constructor
  · intro h1 h2
    rw [packageTax_mid d h1 (by omega)]
    simp only [a, perGallon, cMin, perMill, barrelDrams, gallonDrams, Nat.max_def]
    split <;> omega
  · intro h1 h2
    rw [packageTax_mid d (by omega) h2]
    simp only [a, perGallon, cMin, perMill, barrelDrams, gallonDrams, Nat.max_def]
    split <;> omega

open Spirits in
/-- **Floor or flat matters only inside (c), from 53 drams.** With (c) in force,
reading "minimum tax" as a floor (`packageTax`) or as the tax itself
(`packageTaxFlat`) gives different amounts exactly for packages of 53 to 63
drams, where the (a) rate is above $0.122. -/
theorem floor_flat_differ_exactly (d : Nat) :
    packageTaxFlat true d ≠ packageTax true d ↔ 53 ≤ d ∧ d < 64 := by
  by_cases h1 : d ≤ 16
  · rw [small_package_pays_five_cents true d h1]
    simp [packageTaxFlat, b, ozDrams, show d ≤ 16 from h1]
    omega
  · by_cases h2 : d < 64
    · have hf : packageTaxFlat true d = cMin := by
        simp [packageTaxFlat, b, c, ozDrams, h1, h2, show 16 < d by omega]
      rw [hf, packageTax_mid d (by omega) h2]
      simp only [a, perGallon, cMin, perMill, barrelDrams, gallonDrams, Nat.max_def]
      split <;> omega
    · have hf : packageTaxFlat true d = a d := by
        simp [packageTaxFlat, b, c, ozDrams, h1, h2]
      rw [hf, packageTax_rate true d (by omega) (Or.inr (by omega))]
      omega

open Spirits in
/-- An observation, not a defect: **without (c), a larger package would pay
less.** A 2⅛-ounce package (17 drams) taxed at the (a) rate alone pays 3.98
cents, less than the 5 cents on a 2-ounce package. This arises only for packages
that (c) presupposes are not lawful; on legalization (c) itself closes the gap
(`packageTax_monotone_with_c`). -/
theorem without_c_larger_package_pays_less :
    packageTax false 17 < packageTax false 16 := by decide

open Spirits in
/-- **With (c) in force, the schedule is monotone:** a larger package never pays
less tax. At the half pint the (a) rate (15 cents) is already above $0.122, so
there is no drop where (c) ends. -/
theorem packageTax_monotone_with_c (d e : Nat) (h : d ≤ e) :
    packageTax true d ≤ packageTax true e := by
  have hb := small_package_pays_five_cents true
  have hm := packageTax_mid
  have hr := packageTax_rate true
  have ha : a d ≤ a e := by simp only [a, perGallon]; exact Nat.mul_le_mul_left _ h
  simp only [a, perGallon, bMin, cMin, perCent, perMill, barrelDrams, gallonDrams,
    Nat.max_def] at *
  by_cases d1 : d ≤ 16
  · rw [hb d d1]
    by_cases e1 : e ≤ 16
    · rw [hb e e1]; exact Nat.le_refl _
    · by_cases e2 : e < 64
      · rw [hm e (by omega) e2]; split <;> omega
      · rw [hr e (by omega) (by simp; omega)]; omega
  · by_cases d2 : d < 64
    · rw [hm d (by omega) d2]
      by_cases e2 : e < 64
      · rw [hm e (by omega) e2]; split <;> split <;> omega
      · rw [hr e (by omega) (by simp; omega)]; split <;> omega
    · rw [hr d (by omega) (by simp; omega), hr e (by omega) (by simp; omega)]; omega

open Spirits in
/-- A shipment never pays less than the (a) rate on its total volume. -/
theorem shipment_at_least_rate (cIn : Bool) (ps : List Nat) :
    a ps.sum ≤ shipmentTax cIn ps := by
  induction ps with
  | nil => simp [shipmentTax, a, perGallon]
  | cons d ps ih =>
    have := a_le_packageTax cIn d
    simp only [shipmentTax, List.map_cons, List.sum_cons, a, perGallon] at *
    rw [Nat.mul_add]
    omega

open Spirits in
/-- Computed two ways, the same: when every package is a half pint or more, no
minimum applies, and taxing package by package equals taxing the total gallons. -/
theorem shipment_of_half_pints (cIn : Bool) (ps : List Nat) (h : ∀ d ∈ ps, 64 ≤ d) :
    shipmentTax cIn ps = a ps.sum := by
  induction ps with
  | nil => simp [shipmentTax, a, perGallon]
  | cons d ps ih =>
    have hd : 64 ≤ d := h d (by simp)
    have ih' := ih (fun x hx => h x (by simp [hx]))
    simp only [shipmentTax, List.map_cons, List.sum_cons] at *
    rw [ih', packageTax_rate cIn d (by omega) (Or.inr hd)]
    simp only [a, perGallon]
    rw [Nat.mul_add]

-- A gallon is $2.40, a quart 60 cents.
example : Spirits.packageTax false 1024 = 240 * perCent := by decide
example : Spirits.packageTax false 256 = 60 * perCent := by decide

/-! ### Wine -/

/-- **The wine bands meet exactly at 14%.** (a) and (b) leave no gap and do not
overlap: exactly one of them applies at every alcohol content. -/
theorem wine_bands_partition (w : Wine) :
    (Wine'.a w = true) ≠ (Wine'.b w = true) := by
  simp [Wine'.a, Wine'.b]
  omega

/-- 14% exactly is in the lower band ("does not contain over 14 percent");
14.01% is in the upper. -/
theorem fourteen_percent_is_lower :
    Wine'.a ⟨1400, false⟩ = true ∧ Wine'.b ⟨1400, false⟩ = false ∧
    Wine'.a ⟨1401, false⟩ = false ∧ Wine'.b ⟨1401, false⟩ = true := by decide

/-- Still wine: more alcohol never means a lower rate. -/
theorem still_rate_monotone (x y : Nat) (h : x ≤ y) :
    Wine'.rate ⟨x, false⟩ ≤ Wine'.rate ⟨y, false⟩ := by
  simp only [Wine'.rate, Wine'.c, Bool.false_eq_true, ite_false, Wine'.aRate, Wine'.bRate]
  repeat' split
  all_goals omega

/-- **Sparkling wine meets two rates.** A 12% sparkling wine is "vinous liquor
that does not contain over 14 percent" under (a) and "natural sparkling vinous
liquor" under (c). The two readings of how they combine give 51.6 or 72 cents a
gallon. -/
theorem sparkling_meets_two_rates :
    ∃ w : Wine, Wine'.a w = true ∧ Wine'.c w = true ∧
      Wine'.rate w = 516 ∧ Wine'.rateStacked w = 720 :=
  ⟨⟨1200, true⟩, by decide⟩

/-! ### Beer -/

/-- A barrel (§ 1.04(14), 31 gallons) pays exactly $6; a half barrel $3. -/
theorem barrel_pays_six_dollars :
    Beer.tax barrelDrams = 600 * perCent ∧ Beer.tax (barrelDrams / 2) = 300 * perCent := by
  decide

/-! ### Due date and discount -/

/-- **The two due-date wordings agree.** § 201.07(a) ("the month following the
first sale") and § 203.03(b) ("the month following the month in which the
taxable first sale occurs"), computed differently, name the same month for
every month of the calendar, December included. -/
theorem due_months_agree (y m : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 12) :
    Due.liquorMonth y m = Due.beerMonth y m := by
  simp only [Due.liquorMonth, Due.beerMonth]
  split
  · subst_vars
    simp only [Prod.mk.injEq]
    omega
  · simp only [Prod.mk.injEq]
    omega

/-- So the two give the same due date for a sale on any day. -/
theorem due_dates_agree (s : Day) : Due.liquor s = Due.beer s := by
  have hm : 1 ≤ s.ymd.2.1 ∧ s.ymd.2.1 ≤ 12 := by
    simp only [Day.ymd]
    split <;> omega
  simp only [Due.liquor, Due.beer, due_months_agree _ _ hm.1 hm.2]

/-- The due date is always after the sale: it falls in a later month than the
sale's month, whatever the day of the sale. -/
theorem due_after_sale (y m : Nat) :
    y * 12 + m < (Due.liquorMonth y m).1 * 12 + (Due.liquorMonth y m).2 := by
  simp only [Due.liquorMonth]
  split <;> simp only <;> omega

-- A sale on the last day of a month is still before its due date.
example : date 2025 12 31 < Due.liquor (date 2025 12 31) ∧
    date 2026 1 31 < Due.liquor (date 2026 1 31) := by decide

/-- **No discount when delinquent (liquor).** A payment made after the due date
(§ 201.07(a), moved by Tax Code § 111.053(a)), and not excused under § 201.011,
remits the full amount due; one made on or before the due date remits 98%. -/
theorem liquor_discount_only_if_timely (due : Nat) (s : Day) (p : Payment)
    (holiday : Holidays) :
    (Due.liquorOn holiday s < p.paid → p.excused = false →
      Discount.remit100 due (Discount.liquorDelinquent s p holiday) = 100 * due) ∧
    (p.paid ≤ Due.liquorOn holiday s →
      Discount.remit100 due (Discount.liquorDelinquent s p holiday) = 98 * due) := by
  constructor
  · intro h1 h2
    simp [Discount.liquorDelinquent, Discount.delinquent, Discount.late, Discount.remit100, h1, h2]
  · intro h
    simp [Discount.liquorDelinquent, Discount.delinquent, Discount.late, Discount.remit100,
      Nat.not_lt.mpr ((Day.le_def _ _).mp h), Day.lt_def]

/-- **No discount when delinquent (beer).** The same under § 203.10, with the
§ 203.03(b) due date. -/
theorem beer_discount_only_if_timely (due : Nat) (s : Day) (p : Payment)
    (holiday : Holidays) :
    (Due.beerOn holiday s < p.paid → p.excused = false →
      Discount.remit100 due (Discount.beerDelinquent s p holiday) = 100 * due) ∧
    (p.paid ≤ Due.beerOn holiday s →
      Discount.remit100 due (Discount.beerDelinquent s p holiday) = 98 * due) := by
  constructor
  · intro h1 h2
    simp [Discount.beerDelinquent, Discount.delinquent, Discount.late, Discount.remit100, h1, h2]
  · intro h
    simp [Discount.beerDelinquent, Discount.delinquent, Discount.late, Discount.remit100,
      Nat.not_lt.mpr ((Day.le_def _ _).mp h), Day.lt_def]

/-- **Whether a diligent late payment is "delinquent" is open, for liquor and for
beer.** A permittee sells liquor and beer on 20 December 2025 and pays both on
16 January 2026, a day after each due date, having "exercised reasonable
diligence" and not at fault (§ 201.011). § 201.011 says it "complies with the
filing requirements for timeliness"; § 201.06(b) and § 203.10 deny the discount
if the tax "is delinquent at the time of payment", without saying whether
"delinquent" follows the due date or timeliness as § 201.011 deems it. Reading
§ 201.011 in, the payment is not delinquent; reading by date, it is — under
each section separately. -/
theorem diligence_delinquency_open :
    let s := date 2025 12 20
    let p : Payment := { paid := date 2026 1 16, reasonableDiligence := true, notAtFault := true }
    (Discount.late (Due.liquor s) p.paid = true ∧
      Discount.delinquent (Due.liquor s) p = false ∧
      Discount.delinquentByDate (Due.liquor s) p = true) ∧
    (Discount.late (Due.beer s) p.paid = true ∧
      Discount.delinquent (Due.beer s) p = false ∧
      Discount.delinquentByDate (Due.beer s) p = true) := by
  decide

/-- § 201.011 asks both things: diligence without freedom from fault, or the
reverse, leaves a late payment delinquent. -/
example :
    Discount.liquorDelinquent (date 2025 12 20)
      { paid := date 2026 1 16, reasonableDiligence := true } = true ∧
    Discount.liquorDelinquent (date 2025 12 20)
      { paid := date 2026 1 16, notAtFault := true } = true ∧
    Discount.liquorDelinquent (date 2025 12 20)
      { paid := date 2026 1 16, reasonableDiligence := true, notAtFault := true } = false := by
  decide

/-- Paying on the due date itself, or before, keeps the discount: "on or before the
date it is due". By `Due.liquor_le_liquorOn` this covers the 15th itself. -/
theorem paying_on_due_date_keeps_discount (s : Day) (p : Payment) (holiday : Holidays)
    (h : p.paid ≤ Due.liquorOn holiday s) :
    Discount.liquorDelinquent s p holiday = false := by
  simp [Discount.liquorDelinquent, Discount.delinquent, Discount.late,
    Nat.not_lt.mpr ((Day.le_def _ _).mp h), Day.lt_def]

-- A December sale is due 15 January of the next year.
example : Due.liquor (date 2025 12 20) = date 2026 1 15 := by decide
-- § 201.07(a) names 15 February for sales on 1 and 31 January alike.
example : Due.liquor (date 2026 1 1) = Due.liquor (date 2026 1 31) := by decide
-- Paid 15 January: timely. Paid 16 January without excuse: delinquent.
example : Discount.liquorDelinquent (date 2025 12 20) { paid := date 2026 1 15 } = false := by decide
example : Discount.liquorDelinquent (date 2025 12 20) { paid := date 2026 1 16 } = true := by decide
-- 15 November 2026 is a Sunday: an October sale is due Monday the 16th, and payment
-- that day keeps the discount, for liquor and for beer.
example : Due.liquor (date 2026 10 10) = date 2026 11 15 ∧
    Due.liquorOn noHolidays (date 2026 10 10) = date 2026 11 16 ∧
    Discount.liquorDelinquent (date 2026 10 10) { paid := date 2026 11 16 } = false ∧
    Discount.beerDelinquent (date 2026 10 10) { paid := date 2026 11 16 } = false ∧
    Discount.liquorDelinquent (date 2026 10 10) { paid := date 2026 11 17 } = true := by decide
-- 15 February 2026 is a Sunday and Monday the 16th is Washington's Birthday, a bank
-- holiday: with it on the comptroller's list, January sales are due Tuesday the 17th.
example : Due.liquorOn (· == date 2026 2 16) (date 2026 1 10) = date 2026 2 17 ∧
    Due.beerOn (· == date 2026 2 16) (date 2026 1 10) = date 2026 2 17 ∧
    Discount.beerDelinquent (date 2026 1 10) { paid := date 2026 2 17 }
      (· == date 2026 2 16) = false := by decide

/-! ### Questions for case law

Each choice above, written as a question the courts settle. Proved by `sorry` on
purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `Wine'.rate` vs `Wine'.rateStacked`; witnessed by `sparkling_meets_two_rates`. -/
def sparklingRate : OpenQuestion where
  sections := [(.AL, "201.04"), (.GV, "311.026")]
  question := "Is sparkling wine taxed at the § 201.04(c) rate alone, or, as the words \
    'A tax is imposed' in each subsection literally give, at the (c) rate in addition to \
    the (a) or (b) rate its alcohol content meets?"
  assumed := "The (c) rate alone (`Wine'.rate`), reading § 201.04 as one rate schedule."

/-- `Spirits.packageTax` vs `Spirits.packageTaxFlat`; see `floor_flat_differ_exactly`. -/
def minimumIsFloor : OpenQuestion where
  sections := [(.AL, "201.03")]
  question := "Is the 'minimum tax' of § 201.03(c) a floor under the (a) rate, or the tax \
    itself on each package between two ounces and a half pint?"
  assumed := "A floor: the package pays the larger of the (a) rate and the minimum \
    (`Spirits.packageTax`)."

/-- `Discount.delinquent`, used by `liquorDelinquent` and `beerDelinquent`;
witnessed by `diligence_delinquency_open`. -/
def diligenceExcusesDelinquency : OpenQuestion where
  sections := [(.AL, "201.011"), (.AL, "201.06")]
  question := "Is a late liquor tax payment that § 201.011 treats as complying with the \
    timeliness requirements still 'delinquent at the time of payment' under § 201.06(b), \
    so that the 2% discount is lost?"
  assumed := "No: such a payment is not delinquent and keeps the discount \
    (`Discount.delinquent`, not `Discount.delinquentByDate`)."

/-- `Discount.beerDelinquent`; witnessed by `diligence_delinquency_open`. -/
def diligenceReachesBeer : OpenQuestion where
  sections := [(.AL, "201.011"), (.AL, "203.10")]
  question := "Does § 201.011, placed in chapter 201 but naming no chapter, reach a late \
    malt beverage tax payment, so that it is not 'delinquent' for the discount under § 203.10?"
  assumed := "Yes (`Discount.beerDelinquent` uses `Discount.delinquent`, which applies § 201.011)."

/-- `Due.moved`, and so `Due.liquorOn`, `Due.beerOn`, `Discount.liquorDelinquent`
and `Discount.beerDelinquent`. -/
def dueDateOnAWeekend : OpenQuestion where
  sections := [(.TX, "111.053"), (.TX, "111.0021"), (.TX, "111.0022"), (.AL, "201.07"),
    (.AL, "203.03"), (.GV, "311.014")]
  question := "If the 15th named by § 201.07(a) or § 203.03(b) is a Saturday, Sunday or \
    legal holiday, does Tax Code § 111.053(a), which speaks of a payment 'of any state tax', \
    make the next business day the due date of the Alcoholic Beverage Code excise taxes?"
  assumed := "Yes (`Due.liquorOn`, `Due.beerOn`), with the holidays of the comptroller's \
    list. The case law has not been searched for this."

theorem dueDateOnAWeekend_settled : Settled dueDateOnAWeekend := sorry
theorem sparklingRate_settled : Settled sparklingRate := sorry

def minimumIsFloor_statute : StatuteAnswer minimumIsFloor where
  citation := "Tex. Alco. Bev. Code § 201.03(c)"
  code := .AL
  sect := "201.03"
  words := "the minimum tax imposed on each of these packages is $0.122."
  holding := "A floor. § 201.03(a) taxes distilled spirits at a per-gallon rate, and (c) states only the \
    'minimum' tax on each package. A minimum is the least that is owed, not a flat amount, so \
    the package pays the larger of the two."
  changed := false

theorem diligenceExcusesDelinquency_settled : Settled diligenceExcusesDelinquency := sorry
theorem diligenceReachesBeer_settled : Settled diligenceReachesBeer := sorry

end CaseLaw

end TxLaw.Rules.AL.AlcoholExciseTaxes
