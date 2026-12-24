import TxLaw.Rules.Core

/-!
# Insurance Code §§ 221.002–221.003, 222.003–222.004: premium tax rates and prepayment

Written from the official text as downloaded (current through the 89th
Legislature, 2025), in three passes: the facts the sections ask about, the text
clause by clause, and what follows from it.

Modelled:
* § 221.002: the 1.6 percent tax on an insurer's taxable premium receipts, with
  the six exclusions of (c) taken off the gross of (b) and no deduction for
  reinsurance premiums paid ((d));
* § 222.003: the 1.75 percent rate of (a), and the two-tier rates of (b) (life
  premiums) and (c) (HMO revenues): 0.875 percent of the first $450,000 and
  1.75 percent of the rest. A managed care organization is taxed as an HMO
  (§ 222.001(c));
* §§ 221.003(b), 222.004(b): who must prepay (net liability for the previous
  year "of more than $1,000"), and how much on March 1 and on August 1;
* § 222.004(a): the three dates joined by "or";
* Tax Code § 111.053(a), applied to these taxes by Ins. Code § 201.051(d): a due
  date on a weekend or listed legal holiday moves to the next day that is neither.
  `rollDue`, `prepayDue` and `DueDates.moved` apply it; `timelyAny` and
  `timelyAll` compare with the dates they are given, so pass them `moved` dates.

Money is in cents (as `Nat`, so `omega` sees it). A tax is first computed
exactly, in hundred-thousandths of a cent (a rate of `r`/100,000 on `p` cents is
`r * p`, so 1.6, 1.75 and 0.875 percent all come out whole), then cut to whole
cents (`toCents`): the text says nothing on rounding, so that is **a choice**.
Each prepayment of "50 percent" is likewise cut to a whole cent.

What the text leaves open is stated, not settled quietly:
* § 222.003(b) names a rate only for life premiums, and (a) yields to it
  (`b_reading_matters`);
* §§ 221.003(b), 222.004(b) speak of tax paid "for" the previous year in one
  sentence and "during" it in the next, so both sentences can reach one payer;
  the conditional third sentence is read as a proviso (`for_and_during_overlap`);
* the same subsections set the threshold by liability but the amount by tax
  paid (`prepayment_follows_paid_not_liability`);
* § 222.004(b) asks for "the tax that would be owed" on two quarters, without
  saying how the $450,000 tier of § 222.003, set per calendar year, applies to
  them (`quarters_basis_counts_tier_twice`);
* § 222.004(a) gives three due dates joined by "or" (`due_date_or_reading`).

Not modelled: who is subject to either chapter (§§ 221.001, 222.001, beyond
§ 222.001(c)); the exclusions of § 222.002(c), so the inputs to chapter 222 are
already taxable amounts; credits (§§ 221.006, 222.007), so "net" liability is an
input; reports (§§ 221.004, 222.005); comptroller changes of dates (§§ 221.005,
222.006); whether and when the comptroller refunds an overpayment ((c) of
§§ 221.003, 222.004 says only "may"); penalties and interest. All the sections
named here were read and are listed in `cites`. Not legal advice.
-/

namespace TxLaw.Rules.IN.PremiumTaxRatesAndPrepayment

/-! ## 1. Types -/

/-- What § 221.002 asks about an insurer's receipts for one calendar year. Each
excluded amount is taken to be part of `gross`. -/
structure PCReceipts where
  /-- (b): "the total gross amounts of premiums, membership fees, assessments,
  dues, revenues, and any other considerations for insurance written by the
  insurer in a calendar year" on property or risks located in this state. -/
  gross : Nat := 0
  /-- (c)(1): receipts "from the business of title insurance". -/
  title : Nat := 0
  /-- (c)(2): life, personal accident, life and accident, or health and accident
  premiums written by a life, life and accident, or health and accident company,
  or for mutual benefit or protection. -/
  lifeCompanyLifeAH : Nat := 0
  /-- (c)(3): receipts "from another authorized insurer for reinsurance". -/
  reinsuranceFromAuthorized : Nat := 0
  /-- (c)(4): "returned premiums and dividends paid to policyholders". -/
  returnedAndDividends : Nat := 0
  /-- (c)(5): "premiums excluded by another law of this state". -/
  otherLaw : Nat := 0
  /-- (c)(6): premiums or service fees retained by a bail bond surety or agent. -/
  bailBondRetained : Nat := 0
  deriving DecidableEq, Repr

/-- Who pays the chapter 222 tax, with its taxable amounts for one calendar
year (the exclusions of § 222.002(c) already taken off). -/
inductive Payer where
  /-- An insurer: `life` is its taxable gross premiums "from the business of
  life insurance" (§ 222.003(b)); `other` is the rest of its taxable gross
  premiums, accident and health among them (§ 222.003(a)). -/
  | insurer (life other : Nat)
  /-- A health maintenance organization, or a managed care organization
  (§ 222.001(c)): its taxable gross revenues "for the issuance of health
  maintenance certificates or contracts" (§ 222.003(c)). -/
  | hmo (revenues : Nat)
  deriving DecidableEq, Repr

/-- The two prepayment dates of §§ 221.003(b), 222.004(b). -/
inductive PayDate where
  | mar1 | aug1
  deriving DecidableEq, Repr

/-- What §§ 221.003(b) and 222.004(b) ask about the previous calendar year. The
two subsections use the same words. -/
structure PriorYear where
  /-- First sentence: "a net tax liability for the previous calendar year". -/
  netLiability : Nat := 0
  /-- Second sentence: "the total amount of tax the insurer paid under this
  chapter for the previous calendar year". -/
  paidFor : Nat := 0
  /-- Third sentence: whether the payer paid "a tax under this chapter during
  the previous calendar year". -/
  paidDuring : Bool := true
  deriving DecidableEq, Repr

/-- § 221.003(b), third sentence: the receipts for "the two previous calendar
quarters" before each prepayment date. **A choice:** "previous" is read as
previous to each date, so March 1 and August 1 look at different quarters. -/
structure Quarters221 where
  /-- The two quarters before March 1. -/
  beforeMar1 : PCReceipts := {}
  /-- The two quarters before August 1. -/
  beforeAug1 : PCReceipts := {}
  deriving DecidableEq, Repr

/-- § 222.004(b), third sentence: "the taxable gross premiums or taxable gross
revenues for the two previous calendar quarters", read as in `Quarters221`. -/
structure Quarters222 where
  /-- The two quarters before March 1. -/
  beforeMar1 : Payer := .insurer 0 0
  /-- The two quarters before August 1. -/
  beforeAug1 : Payer := .insurer 0 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Whole cents from an exact amount. **A choice:** a fraction of a cent is
dropped; neither chapter says how to round. -/
def toCents (s : Nat) : Nat := s / 100_000

namespace Sec221_002

/-- (b) less (c): "the following premium receipts are not included". (d): there
is no deduction for reinsurance premiums paid, so nothing else comes off.
Truncated at zero if the exclusions exceed the gross. -/
def taxable (r : PCReceipts) : Nat :=
  r.gross - (r.title + r.lifeCompanyLifeAH + r.reinsuranceFromAuthorized
    + r.returnedAndDividends + r.otherLaw + r.bailBondRetained)

/-- (a): "1.6 percent of the insurer's taxable premium receipts for a calendar year". -/
def a (r : PCReceipts) : Nat := 1_600 * taxable r

/-- The chapter 221 tax in cents. -/
def tax (r : PCReceipts) : Nat := toCents (a r)

end Sec221_002

namespace Sec222_003

/-- "the first $450,000" in (b)(1) and (c)(1). -/
def tier : Nat := 450_000_00

/-- (a): "1.75 percent of the insurer's taxable gross premiums received during a
calendar year", except as (b) provides. -/
def a (p : Nat) : Nat := 1_750 * p

/-- (b)(1): "0.875 percent of the first $450,000 of taxable gross premiums ...
from the business of life insurance". -/
def b1 (life : Nat) : Nat := 875 * min life tier

/-- (b)(2): "1.75 percent of the remaining taxable gross premiums ... from the
business of life insurance". -/
def b2 (life : Nat) : Nat := 1_750 * (life - tier)

/-- (c)(1): "0.875 percent of the first $450,000 of taxable gross revenues" of
an HMO. -/
def c1 (rev : Nat) : Nat := 875 * min rev tier

/-- (c)(2): "1.75 percent of the remaining taxable gross revenues". -/
def c2 (rev : Nat) : Nat := 1_750 * (rev - tier)

/-- The chapter 222 tax, exactly. **A choice:** for an insurer with life
premiums, (b) is read to govern only its life premiums, and (a) still taxes the
rest at 1.75 percent. (a) yields "as provided by Subsection (b)", and (b) names
no rate for a life insurer's other premiums; see `b_reading_matters`. -/
def exact : Payer → Nat
  | .insurer life other => a other + b1 life + b2 life
  | .hmo rev => c1 rev + c2 rev

/-- The other reading: (b) states the whole rate "on an insurer that receives
taxable gross premiums from the business of life insurance", so once it applies,
(a) does not, and only life premiums are taxed. -/
def exactBOnly : Payer → Nat
  | .insurer life other => if 0 < life then b1 life + b2 life else a other
  | .hmo rev => c1 rev + c2 rev

/-- The chapter 222 tax in cents. -/
def tax (p : Payer) : Nat := toCents (exact p)

end Sec222_003

/-! §§ 221.003(b), 222.004(b), shared words. -/
namespace Prepay

/-- First sentence: prepayments are owed by a payer "that had a net tax
liability for the previous calendar year of more than $1,000". -/
def required (y : PriorYear) : Bool := 1_000_00 < y.netLiability

/-- Second sentence: each prepayment "must be equal to 50 percent of the total
amount of tax ... paid under this chapter for the previous calendar year".
**A choice:** half a cent is dropped. -/
def half (y : PriorYear) : Nat := y.paidFor / 2

/-- Third sentence, condition: "If the insurer did not pay a tax under this
chapter during the previous calendar year". **A choice:** when it holds, it
displaces the second sentence (the specific proviso controls), even if tax was
paid *for* that year; see `for_and_during_overlap`. -/
def newPayer (y : PriorYear) : Bool := !y.paidDuring

/-- § 221.003(b): the prepayment due on date `d`. Third sentence: "the tax that
would be owed on the aggregate of the gross premiums for the two previous
calendar quarters". "The tax that would be owed" can only be the § 221.002
tax, which is 1.6 percent of taxable receipts built from the gross amounts less
the exclusions of (c); so § 221.002 is applied in full. The word "gross" here,
where § 222.004(b) says "taxable gross", does not change the result: chapter 221
itself starts from "gross premiums subject to taxation" (§§ 221.001(a),
221.002(a)). -/
def amount221 (y : PriorYear) (q : Quarters221) : PayDate → Nat
  | d => if !required y then 0
    else if newPayer y then
      Sec221_002.tax (match d with | .mar1 => q.beforeMar1 | .aug1 => q.beforeAug1)
    else half y

/-- § 222.004(b): the prepayment due on date `d`. Third sentence: "the tax that
would be owed on the aggregate of the taxable gross premiums or taxable gross
revenues for the two previous calendar quarters", computed under § 222.003.
**A choice:** the $450,000 tier is applied afresh to each two-quarter aggregate,
as if it were a year's receipts. § 222.003(b)(1), (c)(1) set the tier on the
first $450,000 "received during a calendar year", so other readings are
possible: the tier tracked by calendar year (none left for a half-year once
earlier quarters of the same year used it up), or prorated to a half-year. See
`quarters_basis_counts_tier_twice`. -/
def amount222 (y : PriorYear) (q : Quarters222) : PayDate → Nat
  | d => if !required y then 0
    else if newPayer y then
      Sec222_003.tax (match d with | .mar1 => q.beforeMar1 | .aug1 => q.beforeAug1)
    else half y

/-- What is left to pay by the annual due date, once prepayments are credited.
**A choice:** the prepayments made in a year are prepayments of that year's tax;
the text calls them "prepayments of tax" without naming the year. -/
def balance (owed prepaid : Nat) : Nat := owed - prepaid

/-- (c) of §§ 221.003, 222.004: an "overpayment of taxes that results from the
semiannual prepayment system", which the comptroller "may refund". -/
def overpayment (owed prepaid : Nat) : Nat := prepaid - owed

end Prepay

/-- § 222.004(a): the dates by which the total tax is due. -/
structure DueDates where
  /-- (a)(1): March 1 after the end of the year, as a day number (Core's `Day.n`
  where `DueDates.moved` is to be applied). -/
  march1 : Nat
  /-- (a)(2): the date the annual statement must be filed with the commissioner. -/
  statement : Option Nat := none
  /-- (a)(3): "another date prescribed by the comptroller". -/
  comptroller : Option Nat := none
  deriving DecidableEq, Repr

namespace Sec222_004

/-- (a)(1)–(3), "not later than: (1) ...; (2) ...; or (3) ...". -/
def a (d : DueDates) : List Nat := d.march1 :: (d.statement.toList ++ d.comptroller.toList)

/-- Reading "or" as a choice for the payer: paying by any one of the dates is timely.
The dates are taken as given; for Tax Code § 111.053(a) pass `d.moved holiday`. -/
def timelyAny (d : DueDates) (paid : Nat) : Bool := (a d).any (paid ≤ ·)

/-- Reading the list as cumulative: the earliest listed date governs. -/
def timelyAll (d : DueDates) (paid : Nat) : Bool := (a d).all (paid ≤ ·)

end Sec222_004

/-! Weekends and holidays. Ins. Code § 201.051(d): "Subtitles A and B, Title 2,
Tax Code, apply to the administration, collection, and enforcement by the
comptroller of taxes ... under this code". Tax Code § 111.053 is in them. -/

/-- Tax Code § 111.053(a): "If the date on which a report or payment of any state
tax is due falls on a Saturday, Sunday, or legal holiday included on the list
published for the year under Subsection (b), the next day that is not a Saturday,
Sunday, or legal holiday included on that list becomes the due date." `holiday`
marks the days on that list. -/
def rollDue (holiday : Holidays) (d : Day) : Day :=
  d.rollPast fun x => isWeekend x || holiday x

/-- §§ 221.003(b), 222.004(b): "on March 1 and August 1" of `year`, as moved by
§ 111.053(a). The annual date of § 221.003(a) for tax year `y` is
`prepayDue holiday (y + 1) .mar1`. -/
def prepayDue (holiday : Holidays) (year : Nat) : PayDate → Day
  | .mar1 => rollDue holiday (date year 3 1)
  | .aug1 => rollDue holiday (date year 8 1)

/-- § 222.004(a)'s dates, each as moved by § 111.053(a). The day numbers must be
Core's `Day.n`, so that the weekday is known. -/
def DueDates.moved (holiday : Holidays) (d : DueDates) : DueDates :=
  let m : Nat → Nat := fun n => (rollDue holiday ⟨n⟩).n
  { march1 := m d.march1, statement := d.statement.map m, comptroller := d.comptroller.map m }

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.IN, "221.001"), (.IN, "221.002"), (.IN, "221.003"), (.IN, "221.004"),
   (.IN, "221.005"), (.IN, "221.006"), (.IN, "222.001"), (.IN, "222.002"),
   (.IN, "222.003"), (.IN, "222.004"), (.IN, "222.005"), (.IN, "222.006"),
   (.IN, "222.007"), (.IN, "201.051"), (.TX, "111.053")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

open Sec222_003 in
/-- **Once life premiums reach $450,000, the two-tier tax is the flat
1.75 percent tax less exactly $3,937.50**, exactly (in hundred-thousandths of a
cent) and in whole cents. -/
theorem two_tier_is_flat_less_fixed (life : Nat) (h : tier ≤ life) :
    b1 life + b2 life + 39_375_000_000 = a life ∧
    toCents (b1 life + b2 life) + 393_750 = toCents (a life) := by
  simp only [toCents, b1, b2, a, tier] at *
  rw [Nat.min_eq_right h]
  omega

open Sec222_003 in
/-- Up to $450,000, life premiums pay exactly half the flat rate. -/
theorem half_rate_up_to_tier (life : Nat) (h : life ≤ tier) :
    2 * (b1 life + b2 life) = a life := by
  simp only [b1, b2, a, tier] at *
  rw [Nat.min_eq_left h]
  omega

open Sec222_003 in
/-- The tier never costs more than the flat rate, and never saves more than
$3,937.50, at any amount of premiums. -/
theorem tier_saving_bounded (life : Nat) :
    toCents (b1 life + b2 life) ≤ toCents (a life) ∧
    toCents (a life) ≤ toCents (b1 life + b2 life) + 393_750 := by
  simp only [toCents, b1, b2, a, tier]
  by_cases h : life ≤ 450_000_00
  · rw [Nat.min_eq_left h]; omega
  · rw [Nat.min_eq_right (by omega)]; omega

-- Remark (by unfolding: (c) repeats the schedule of (b)): an HMO's revenues are
-- taxed as an insurer's life premiums would be.
example (r : Nat) :
    Sec222_003.tax (.hmo r) = Sec222_003.tax (.insurer r 0) := by
  simp [Sec222_003.tax, Sec222_003.exact, Sec222_003.a, Sec222_003.b1, Sec222_003.b2,
    Sec222_003.c1, Sec222_003.c2]

open Sec222_003 in
/-- Under the reading `exact` takes, more premiums or revenues never mean less
chapter 222 tax, for an insurer and for an HMO. (Under `exactBOnly` this fails:
see `bOnly_not_monotone`.) -/
theorem tax222_monotone :
    (∀ l l' o o' : Nat, l ≤ l' → o ≤ o' → tax (.insurer l o) ≤ tax (.insurer l' o')) ∧
    (∀ r r' : Nat, r ≤ r' → tax (.hmo r) ≤ tax (.hmo r')) := by
  constructor
  · intro l l' o o' hl ho
    simp only [tax, exact, toCents, a, b1, b2, tier]
    apply Nat.div_le_div_right
    have : min l 45_000_000 ≤ min l' 45_000_000 := by omega
    have : l - 45_000_000 ≤ l' - 45_000_000 := Nat.sub_le_sub_right hl _
    omega
  · intro r r' hr
    simp only [tax, exact, toCents, c1, c2, tier]
    apply Nat.div_le_div_right
    have : min r 45_000_000 ≤ min r' 45_000_000 := by omega
    have : r - 45_000_000 ≤ r' - 45_000_000 := Nat.sub_le_sub_right hr _
    omega

/-- **Under the other reading of § 222.003(b), $1 of life premiums can wipe out
the tax on everything else.** An insurer with $200,000 of health premiums owes
$3,500 under (a); add $1 of life premiums and, if (b) is the whole rate, it owes
nothing (0.875 cents, cut to whole cents). This is why `exact` reads (a) as
still reaching the other premiums. -/
theorem bOnly_not_monotone :
    toCents (Sec222_003.exactBOnly (.insurer 0 200_000_00)) = 3_500_00 ∧
    toCents (Sec222_003.exactBOnly (.insurer 1_00 200_000_00)) = 0 := by
  decide

/-- More gross receipts, exclusions fixed, never mean less chapter 221 tax. -/
theorem tax221_monotone (r : PCReceipts) (g : Nat) (h : r.gross ≤ g) :
    Sec221_002.tax r ≤ Sec221_002.tax { r with gross := g } := by
  simp only [Sec221_002.tax, Sec221_002.a, Sec221_002.taxable, toCents]
  apply Nat.div_le_div_right
  omega

/-- **§ 222.003(b) is silent on a life insurer's other premiums.** (a) applies
"except as provided by Subsection (b)", and (b) sets "the rate of the tax ... on
an insurer that receives taxable gross premiums from the business of life
insurance" in terms of life premiums only. An insurer with $100,000 of life and
$200,000 of health premiums owes $4,375 if (a) still reaches the health
premiums, and $875 if (b) is the whole rate. `exact` takes the first; the
second also makes the tax fall as life premiums rise (`bOnly_not_monotone`). -/
theorem b_reading_matters :
    toCents (Sec222_003.exact (.insurer 100_000_00 200_000_00)) = 4_375_00 ∧
    toCents (Sec222_003.exactBOnly (.insurer 100_000_00 200_000_00)) = 875_00 := by
  decide

/-- **The $1,000 threshold is strict**: a net liability of exactly $1,000 owes no
prepayment; one cent more owes both. -/
theorem threshold_is_strict (d : PayDate) :
    Prepay.amount221 { netLiability := 1_000_00, paidFor := 1_000_00 } {} d = 0 ∧
    Prepay.amount221 { netLiability := 1_000_01, paidFor := 1_000_01 } {} d = 500_00 := by
  cases d <;> decide

/-- At or below $1,000 of net liability, nothing is prepaid on either date,
whatever was paid or received. -/
theorem no_prepayment_at_or_below (y : PriorYear) (q : Quarters222) (d : PayDate)
    (h : y.netLiability ≤ 1_000_00) : Prepay.amount222 y q d = 0 := by
  have : Prepay.required y = false := by simp [Prepay.required]; omega
  simp [Prepay.amount222, this]

/-- **The two prepayments add up to the tax paid for the previous year**, or one
cent less when that tax is an odd number of cents. -/
theorem prepayments_sum (y : PriorYear) (q : Quarters222)
    (hr : Prepay.required y = true) (hp : y.paidDuring = true) :
    Prepay.amount222 y q .mar1 + Prepay.amount222 y q .aug1 + y.paidFor % 2 = y.paidFor := by
  simp [Prepay.amount222, Prepay.newPayer, Prepay.half, hr, hp]
  omega

/-- The same under § 221.003(b). -/
theorem prepayments_sum_221 (y : PriorYear) (q : Quarters221)
    (hr : Prepay.required y = true) (hp : y.paidDuring = true) :
    Prepay.amount221 y q .mar1 + Prepay.amount221 y q .aug1 + y.paidFor % 2 = y.paidFor := by
  simp [Prepay.amount221, Prepay.newPayer, Prepay.half, hr, hp]
  omega

/-- A payer whose tax is the same two years running, and an even number of
cents, owes no balance for the year when its annual tax falls due, and has no
overpayment. (It still makes the next year's first prepayment that day.) -/
theorem steady_payer_settles (y : PriorYear) (q : Quarters222)
    (hr : Prepay.required y = true) (hp : y.paidDuring = true) (he : y.paidFor % 2 = 0) :
    let pre := Prepay.amount222 y q .mar1 + Prepay.amount222 y q .aug1
    Prepay.balance y.paidFor pre = 0 ∧ Prepay.overpayment y.paidFor pre = 0 := by
  have := prepayments_sum y q hr hp
  simp only [Prepay.balance, Prepay.overpayment]
  omega

/-- Balance and overpayment reconcile: what is still owed plus what was prepaid
equals the tax plus what was overpaid. -/
theorem balance_reconciles (owed prepaid : Nat) :
    Prepay.balance owed prepaid + prepaid = owed + Prepay.overpayment owed prepaid ∧
    (Prepay.balance owed prepaid = 0 ∨ Prepay.overpayment owed prepaid = 0) := by
  simp only [Prepay.balance, Prepay.overpayment]
  omega

/-- **The threshold is set by liability, the amount by tax paid.** A payer that
owed $10,000 for last year but paid only $2,000 of it prepays $1,000 on each
date, not $5,000. -/
theorem prepayment_follows_paid_not_liability (d : PayDate) :
    Prepay.amount222 { netLiability := 10_000_00, paidFor := 2_000_00 } {} d = 1_000_00 := by
  cases d <;> decide

/-- **"For" the previous year and "during" it overlap.** An insurer that began
business last year, owed $20,000 for it and paid that on this March 1, paid tax
*for* the previous year but none *during* it. The second sentence asks for
$10,000 on each date; the third asks for the tax on the two prior quarters
($320 here, on $20,000 of receipts). The third sentence opens with "If", so it
is naturally read as a proviso to the unconditional second sentence that
controls when its condition holds; `newPayer` adopts that reading. -/
theorem for_and_during_overlap :
    let y : PriorYear := { netLiability := 20_000_00, paidFor := 20_000_00, paidDuring := false }
    let q : Quarters221 := { beforeMar1 := { gross := 20_000_00 } }
    Prepay.half y = 10_000_00 ∧ Prepay.amount221 y q .mar1 = 320_00 := by
  decide

-- A new payer under § 221.003(b): $100,000 of gross receipts in the two quarters,
-- $40,000 of them returned premiums ((c)(4)), prepays the § 221.002 tax on the
-- $60,000 that is taxable: $960.
example : Prepay.amount221 { netLiability := 5_000_00, paidDuring := false }
    { beforeMar1 := { gross := 100_000_00, returnedAndDividends := 40_000_00 } } .mar1
    = 960_00 := by decide

/-- **Under the choice made in `amount222`, the $450,000 tier counts once per
prepayment.** A new payer with $1,000,000 of life premiums in each of two
half-years prepays $13,562.50 twice ($27,125), while the tax on $2,000,000 in
one year is $31,062.50. The doubling comes from applying the tier afresh to each
two-quarter aggregate, not from reading "previous" per date: if both dates used
the same two quarters, each prepayment would still get the tier. In the witness
the two half-years (the last two quarters before March 1 and the first two
before August 1) fall in different calendar years; a tier tracked by calendar
year would turn on the earlier quarters of each year, which the file does not
model. -/
theorem quarters_basis_counts_tier_twice :
    let y : PriorYear := { netLiability := 30_000_00, paidDuring := false }
    let q : Quarters222 := { beforeMar1 := .insurer 1_000_000_00 0,
                             beforeAug1 := .insurer 1_000_000_00 0 }
    Prepay.amount222 y q .mar1 + Prepay.amount222 y q .aug1 = 27_125_00 ∧
    Sec222_003.tax (.insurer 2_000_000_00 0) = 31_062_50 := by
  decide

/-- **§ 222.004(a) gives three dates joined by "or".** If the comptroller
prescribes day 46 (February 15) and the payer pays on day 60 (March 1), the
payment is timely if any listed date suffices and late if the earliest governs.
The file does not choose. -/
theorem due_date_or_reading :
    Sec222_004.timelyAny { march1 := 60, comptroller := some 46 } 60 = true ∧
    Sec222_004.timelyAll { march1 := 60, comptroller := some 46 } 60 = false := by
  decide

-- Remark (by unfolding): the two readings agree when only March 1 is listed, as
-- under § 221.003(a).
example (m paid : Nat) :
    Sec222_004.timelyAny { march1 := m } paid = Sec222_004.timelyAll { march1 := m } paid := by
  simp [Sec222_004.timelyAny, Sec222_004.timelyAll, Sec222_004.a]

/-! ### Worked cases -/

-- March 1, 2026 is a Sunday: the tax for 2025 is timely on Monday, March 2, under
-- either reading of "or", and late on March 3.
example :
    let d := DueDates.moved noHolidays { march1 := (date 2026 3 1).n }
    Sec222_004.timelyAny d (date 2026 3 2).n = true ∧
    Sec222_004.timelyAll d (date 2026 3 2).n = true ∧
    Sec222_004.timelyAny d (date 2026 3 3).n = false := by decide
-- Were that Monday on the comptroller's list, the date would be Tuesday, March 3.
#guard prepayDue (· == date 2026 3 2) 2026 .mar1 == date 2026 3 3
-- August 1, 2026 is a Saturday: the second prepayment is due Monday, August 3.
example : prepayDue noHolidays 2026 .aug1 = date 2026 8 3 := by decide

-- $1,000,000 of property and casualty premiums: $16,000.
example : Sec221_002.tax { gross := 1_000_000_00 } = 16_000_00 := by decide
-- $1,000,000 of life premiums: $17,500 less $3,937.50.
example : Sec222_003.tax (.insurer 1_000_000_00 0) = 13_562_50 := by decide
-- An HMO with $300,000 of revenues, all in the half-rate tier: $2,625.
example : Sec222_003.tax (.hmo 300_000_00) = 2_625_00 := by decide
-- A life insurer with $1,000,000 of life and $200,000 of health premiums.
example : Sec222_003.tax (.insurer 1_000_000_00 200_000_00) = 17_062_50 := by decide
-- $0.03 of premiums at 1.6 percent is 0.048 cents: nothing, under `toCents`.
example : Sec221_002.tax { gross := 3 } = 0 := by decide

namespace CaseLaw

/-- `toCents`, and so `Sec221_002.tax`, `Sec222_003.tax` and every worked case in cents. -/
def taxRounding : OpenQuestion where
  sections := [(.IN, "221.002"), (.IN, "222.003")]
  question := "§§ 221.002(a) and 222.003 set percentage rates but say nothing about \
    rounding. Is a fraction of a cent in the computed tax dropped, rounded to the nearest \
    cent, or rounded up?"
  assumed := "A fraction of a cent is dropped (`toCents` divides and truncates)."

/-- `Prepay.half`, and so `Prepay.amount221` and `Prepay.amount222` for a returning payer. -/
def halfRounding : OpenQuestion where
  sections := [(.IN, "221.003"), (.IN, "222.004")]
  question := "§§ 221.003(b) and 222.004(b), second sentence, require each prepayment to \
    equal \"50 percent\" of the tax paid for the previous year. When that tax is an odd \
    number of cents, is the half cent dropped or rounded up?"
  assumed := "The half cent is dropped (`Prepay.half` is `paidFor / 2`)."

/-- `Sec222_003.exact` and `Sec222_003.tax`; the alternative is `exactBOnly`
(`b_reading_matters`). -/
def lifeInsurerOtherPremiums : OpenQuestion where
  sections := [(.IN, "222.003")]
  question := "§ 222.003(a) applies \"except as provided by Subsection (b)\", and (b) sets \
    the rate on an insurer that receives life premiums but names a rate only for its life \
    premiums. Are such an insurer's other taxable premiums (accident and health, for \
    example) still taxed at 1.75 percent under (a), or does (b) displace (a) for that insurer?"
  assumed := "(b) governs only life premiums, and (a) still taxes the insurer's other \
    premiums at 1.75 percent (`Sec222_003.exact`)."

/-- `Prepay.newPayer`, `Prepay.amount221`, `Prepay.amount222` (`for_and_during_overlap`). -/
def forVersusDuring : OpenQuestion where
  sections := [(.IN, "221.003"), (.IN, "222.004")]
  question := "§§ 221.003(b) and 222.004(b) set prepayments at 50 percent of the tax paid \
    \"for\" the previous year, but, \"if the insurer did not pay a tax ... during the \
    previous calendar year\", at the tax on the two previous quarters. When a payer paid tax \
    for the previous year but not during it, which sentence governs?"
  assumed := "The third sentence is a proviso that displaces the second whenever no tax was \
    paid during the previous year (`Prepay.newPayer`)."

/-- `Quarters221`, `Quarters222`, and so `Prepay.amount221` and `Prepay.amount222` for a new payer. -/
def previousQuarters : OpenQuestion where
  sections := [(.IN, "221.003"), (.IN, "222.004")]
  question := "In §§ 221.003(b) and 222.004(b), third sentence, are \"the two previous \
    calendar quarters\" the two quarters before each prepayment date (so March 1 and \
    August 1 use different quarters), or one fixed pair of quarters for both payments?"
  assumed := "The two quarters before each prepayment date (`Quarters221`, `Quarters222`)."

/-- `Prepay.amount222` for a new payer (`quarters_basis_counts_tier_twice`). -/
def tierOnQuarters : OpenQuestion where
  sections := [(.IN, "222.003"), (.IN, "222.004")]
  question := "When § 222.004(b), third sentence, asks for \"the tax that would be owed\" on \
    two quarters' taxable gross premiums or revenues, how does the 0.875 percent tier on \
    \"the first $450,000 ... received during a calendar year\" of § 222.003(b)(1) and (c)(1) \
    apply: afresh to each two-quarter aggregate, tracked by calendar year, or prorated?"
  assumed := "The tier is applied afresh to each two-quarter aggregate, as if it were a \
    year's receipts (`Prepay.amount222` via `Sec222_003.tax`)."

/-- `Prepay.balance` and `Prepay.overpayment`. -/
def prepaymentYear : OpenQuestion where
  sections := [(.IN, "221.003"), (.IN, "222.004")]
  question := "§§ 221.003(b) and 222.004(b) call the March 1 and August 1 payments \
    \"prepayments of tax\" without naming the year. Are they credited against the tax for \
    the calendar year in which they are made (due the next March 1)?"
  assumed := "Prepayments made in a year are credited against that year's tax \
    (`Prepay.balance`, `Prepay.overpayment`)."

theorem taxRounding_settled : Settled taxRounding := sorry
theorem halfRounding_settled : Settled halfRounding := sorry
theorem lifeInsurerOtherPremiums_settled : Settled lifeInsurerOtherPremiums := sorry
theorem forVersusDuring_settled : Settled forVersusDuring := sorry
theorem previousQuarters_settled : Settled previousQuarters := sorry
theorem tierOnQuarters_settled : Settled tierOnQuarters := sorry
theorem prepaymentYear_settled : Settled prepaymentYear := sorry

end CaseLaw

end TxLaw.Rules.IN.PremiumTaxRatesAndPrepayment
