import TxLaw.Rules.Core

/-!
# Finance Code §§ 371.157–371.161, 371.169: pawn service charges, maturity, redemption, forfeiture

What a Texas pawnbroker may charge on a pawn transaction and when the pledged
goods may be forfeited:

* § 371.158: the amount financed may not exceed the "$2,500" indexed amount;
* § 371.159(c): a monthly pawn service charge of at most 20, 15, 2-1/2 or
  1 percent "of the total amount financed", according to which of the brackets
  set by the indexed "$30", "$200" and "$300" amounts the amount financed falls in;
  (d): proportionately less for a finance period of less than one month;
* § 371.160(a): a maturity date no later than one month after the transaction,
  "month" as § 371.004 computes it; (b)–(c) extension by written agreement;
* § 371.161: on early redemption, the part of the charge above $15 is reduced
  by one-thirtieth of the total charge per day;
* § 371.169: goods held at least 30 days after maturity; redemption in that
  window for the original price plus one-thirtieth of the monthly charge per
  day; forfeiture after the 30th day; compared with the ticket statement of
  § 371.157(10)(B) ("may be forfeited ... on the 31st day after the maturity date").

The indexed amounts are parameters (`Brackets`): § 341.203(a)(4) multiplies
each reference amount by one percentage, so `revisedBy` builds them from it.
Money is in cents (`15_00` is $15). Dates are day numbers. To avoid rounding,
which none of these sections addresses, ceilings are kept exact by scaling:
`ceiling1000` is 1,000 times the monthly ceiling, `early30` 30 times a charge.

Stated rather than settled: read as written, the (c) ceiling *falls* as the
amount financed crosses a bracket (`literal_ceiling_falls_at_each_bracket`);
a graduated reading would not (`graduated_monotone`), and is never stricter
(`literal_le_graduated`). § 371.161 and § 371.159(d) give different answers for
an early redemption (`early_vs_proportional_differ`); "each day between" has
no counting rule (`between_count_matters`); and after a § 371.160(b) extension,
§ 371.169(c) still counts from the "original" maturity date
(`forfeiture_window_can_precede_extended_maturity`).

Not modelled: § 371.157(1)–(4), (8) and (10)(A) (identity, description and
APR disclosures); § 371.159(a) (no other credit charge); the computation of
the indexed amounts beyond one percentage (§ 341.203 in full); § 371.160(c)–(d)
(contents and delivery of the extension agreement); § 371.156 except (d) as an
illustration; what a pledgor owes when redeeming after the 30th day if the
pawnbroker has not forfeited (§ 371.169 is silent). This is a reading aid, not
legal advice.
-/

namespace TxLaw.Rules.FI.PawnServiceCharges


/-! ## 1. Types -/

/-- The amounts "computed under Subchapter C, Chapter 341, using the reference
amount of" a dollar figure. All in cents. -/
structure Brackets where
  /-- § 371.159(c)(1): reference amount $30. -/
  b30 : Nat
  /-- § 371.159(c)(2): reference amount $200. -/
  b200 : Nat
  /-- § 371.159(c)(3): reference amount $300. -/
  b300 : Nat
  /-- § 371.158: reference amount $2,500, the ceiling on the amount financed. -/
  b2500 : Nat
  deriving DecidableEq, Repr

/-- § 341.203(a)(4): each revised amount is "the reference amount ... multiplied
by" one percentage (a multiple of 10 percent under (a)(3)). `pct = 100` gives
the reference amounts themselves. -/
def revisedBy (pct : Nat) : Brackets :=
  ⟨30_00 * pct / 100, 200_00 * pct / 100, 300_00 * pct / 100, 2_500_00 * pct / 100⟩

/-- The reference amounts unrevised: $30, $200, $300, $2,500. -/
def reference : Brackets := revisedBy 100

/-- The brackets run upward, as the text assumes when it says "more than the
amount computed for Subdivision (1)". -/
def Brackets.ordered (br : Brackets) : Bool :=
  br.b30 ≤ br.b200 && br.b200 ≤ br.b300 && br.b300 ≤ br.b2500

/-- Where the transaction date falls in the calendar, for § 371.004(a). -/
structure CalendarDay where
  /-- Day of the month of the transaction date (1-based). -/
  day : Nat
  /-- Number of days in the month of the transaction. -/
  lenThis : Nat
  /-- Number of days in the succeeding month. -/
  lenNext : Nat
  deriving DecidableEq, Repr

/-- A calendar position that can occur: months of 28 to 31 days, a real day. -/
def CalendarDay.valid (c : CalendarDay) : Bool :=
  28 ≤ c.lenThis && c.lenThis ≤ 31 && 28 ≤ c.lenNext && c.lenNext ≤ 31
    && 1 ≤ c.day && c.day ≤ c.lenThis

/-! ## 2. The text, clause by clause -/

/-- § 371.004(a): "a month is the period from a date in a month to the
corresponding date in the succeeding month. If the succeeding month does not
have a corresponding date, the period ends on the last day of the succeeding
month." Its length in days: the rest of this month, then up to the same day
(or the last day) of the next. -/
def oneMonthDays (c : CalendarDay) : Nat := (c.lenThis - c.day) + min c.day c.lenNext

/-- § 371.158: "The amount financed ... may not exceed the amount computed ...
using the reference amount of $2,500." -/
def s158 (br : Brackets) (amountFinanced : Nat) : Bool := amountFinanced ≤ br.b2500

/-- § 371.159(c)(1): the amount financed "is less than or equal to" the $30 amount. -/
def c1 (br : Brackets) (a : Nat) : Bool := a ≤ br.b30

/-- § 371.159(c)(2): "more than the amount computed for Subdivision (1) but
less than or equal to" the $200 amount. -/
def c2 (br : Brackets) (a : Nat) : Bool := br.b30 < a && a ≤ br.b200

/-- § 371.159(c)(3): "more than the amount computed for Subdivision (2) but
less than or equal to" the $300 amount. -/
def c3 (br : Brackets) (a : Nat) : Bool := br.b200 < a && a ≤ br.b300

/-- § 371.159(c)(4): "more than the amount computed for Subdivision (3)". -/
def c4 (br : Brackets) (a : Nat) : Bool := br.b300 < a

/-- The monthly rate of § 371.159(c), in tenths of a percent: 20%, 15%,
2-1/2%, 1%. -/
def ratePermille (br : Brackets) (a : Nat) : Nat :=
  if c1 br a then 200 else if c2 br a then 150 else if c3 br a then 25 else 10

/-- § 371.159(c), as written: the rate "of the total amount financed for one
month". 1,000 times the ceiling, in cents, so nothing is rounded.
**A choice:** the whole amount financed is charged at the one rate of its
bracket, because each subdivision says "of the total amount financed"; see
`graduated1000` for the other reading and `CaseLaw.bracketsGraduated`. -/
def ceiling1000 (br : Brackets) (a : Nat) : Nat := ratePermille br a * a

/-- The other reading of § 371.159(c): 20% on the part up to the $30 amount,
15% on the part from there to the $200 amount, and so on. Not what the words
"of the total amount financed" say; kept for comparison. -/
def graduated1000 (br : Brackets) (a : Nat) : Nat :=
  200 * min a br.b30 + 150 * (min a br.b200 - br.b30)
    + 25 * (min a br.b300 - br.b200) + 10 * (a - br.b300)

/-- § 371.159(c): a monthly charge `charge` is within the ceiling. -/
def c (br : Brackets) (a charge : Nat) : Bool := 1000 * charge ≤ ceiling1000 br a

/-- § 371.159(d): "A rate set by Subsection (c) shall be proportionately
adjusted for a finance period of less than one month", a day being
"one-thirtieth of a month" (§ 371.004(b)). For a period of `days` days. -/
def d (br : Brackets) (a charge : Nat) (days : Nat) : Bool :=
  30 * 1000 * charge ≤ ceiling1000 br a * days

/-- § 371.159(b): the charge "may not exceed the charge disclosed in the pawn ticket". -/
def b (charge disclosed : Nat) : Bool := charge ≤ disclosed

/-- § 371.160(a): the maturity date is no "later than one month after the date
of the transaction". `termDays` is maturity date minus transaction date. -/
def a160 (cal : CalendarDay) (termDays : Nat) : Bool := termDays ≤ oneMonthDays cal

/-- §§ 371.159(b)–(d), 371.158, 371.160(a) together: a lawful charge for a
term of `termDays`. (d) governs when the term is less than one month. -/
def chargeOK (br : Brackets) (cal : CalendarDay) (a charge disclosed : Nat)
    (termDays : Nat) : Bool :=
  s158 br a && b charge disclosed && a160 cal termDays &&
    (if termDays < oneMonthDays cal then d br a charge termDays else c br a charge)

/-- § 371.157(7): "Total of Payments" is "the amount financed plus the finance charge". -/
def totalOfPayments (amountFinanced financeCharge : Nat) : Nat :=
  amountFinanced + financeCharge

/-- § 371.161: "each day between the date on which redemption occurs and the
original maturity date". **A choice:** counted as maturity minus redemption
(the maturity day counted, the redemption day not). § 371.169(b) says
"including the day on which the pledged goods are finally redeemed"; § 371.161
gives no rule. See `between_count_matters`. -/
def daysEarly (redemption maturity : Nat) : Nat := maturity - redemption

/-- § 371.161: "any part of the pawn service charge that exceeds $15 shall be
reduced by an amount equal to one-thirtieth of the total pawn service charge
for each day". 30 times the reduced charge, in cents. The first $15 is untouched
and the part above it cannot go below zero (Nat subtraction). -/
def early30 (charge : Nat) (daysEarly : Nat) : Nat :=
  if charge ≤ 15_00 then 30 * charge
  else 30 * 15_00 + (30 * (charge - 15_00) - daysEarly * charge)

/-- § 371.169(a): pledged goods "not redeemed ... on or before the maturity
date" must be held "for at least 30 days after that date": on day `t` the
pawnbroker must still hold them. -/
def a169 (maturity t : Nat) : Bool := maturity < t && t ≤ maturity + 30

/-- § 371.169(b): the pledgor may redeem "on or before the 30th day after the
original maturity date". -/
def b169window (maturity r : Nat) : Bool := maturity < r && r ≤ maturity + 30

/-- § 371.169(b)(2): "one-thirtieth of the original monthly pawn service charge
for each day after the original maturity date, including the day on which the
pledged goods are finally redeemed". 30 times the additional charge. -/
def b169extra30 (monthly : Nat) (maturity r : Nat) : Nat := (r - maturity) * monthly

/-- § 371.169(c): goods "not redeemed on or before the 30th day after the
original maturity date may ... be forfeited". On day `t`, forfeiture is open. -/
def c169 (maturity t : Nat) : Bool := maturity + 30 < t

/-- § 371.157(10)(B): the ticket states that the goods "may be forfeited to the
pawnbroker on the 31st day after the maturity date". -/
def ticketForfeitDay (maturity : Nat) : Nat := maturity + 31

/-- What redeeming on day `r` costs, times 30: before or on maturity, the amount
financed plus the charge reduced by § 371.161; in the window of § 371.169(b),
"the originally agreed redemption price" plus the per diem. `charge` is the
finance charge disclosed, `monthly` the original monthly charge. Meaningful
for `r ≤ maturity + 30`; § 371.169 says nothing of later redemption. -/
def due30 (a charge monthly : Nat) (maturity r : Nat) : Nat :=
  if r ≤ maturity then 30 * a + early30 charge (daysEarly r maturity)
  else 30 * totalOfPayments a charge + b169extra30 monthly maturity r

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FI, "371.157"), (.FI, "371.158"), (.FI, "371.159"), (.FI, "371.160"),
   (.FI, "371.161"), (.FI, "371.169"), (.FI, "371.004"), (.FI, "371.156"),
   (.FI, "371.003"), (.FI, "341.203")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- Revised amounts keep their order, so the brackets run upward for any revision. -/
theorem revisedBy_ordered (pct : Nat) : (revisedBy pct).ordered = true := by
  simp only [revisedBy, Brackets.ordered, Bool.and_eq_true]
  refine ⟨⟨?_, ?_⟩, ?_⟩ <;> apply decide_eq_true <;> omega

/-- **The brackets of § 371.159(c) leave no gap and do not overlap**: when the
indexed amounts run upward, every amount financed is in exactly one bracket. -/
theorem exactly_one_bracket (br : Brackets) (h : br.ordered = true) (a : Nat) :
    (c1 br a).toNat + (c2 br a).toNat + (c3 br a).toNat + (c4 br a).toNat = 1 := by
  simp only [Brackets.ordered, Bool.and_eq_true, decide_eq_true_eq] at h
  cases hc1 : c1 br a <;> cases hc2 : c2 br a <;> cases hc3 : c3 br a <;> cases hc4 : c4 br a <;>
    simp_all [c1, c2, c3, c4] <;> omega

/-- The rate of § 371.159(c) by plain comparisons: the first bracket whose top
the amount does not pass. (A rewriting aid for the proofs below.) -/
theorem rate_eq (br : Brackets) (a : Nat) :
    ratePermille br a =
      if a ≤ br.b30 then 200 else if a ≤ br.b200 then 150 else if a ≤ br.b300 then 25 else 10 := by
  unfold ratePermille
  cases hc1 : c1 br a <;> cases hc2 : c2 br a <;> cases hc3 : c3 br a <;>
    simp_all [c1, c2, c3] <;> (repeat' split) <;> omega

/-- **Read as written, the ceiling falls at every bracket.** One cent more
financed past the $30, $200 or $300 amount lowers the most that may be charged,
because the lower rate then applies to the whole amount (this needs only that
the $30 amount is at least 4 cents, true of every revision with `pct ≥ 10`). -/
theorem literal_ceiling_falls_at_each_bracket (br : Brackets)
    (h1 : br.b30 < br.b200) (h2 : br.b200 < br.b300) (h4 : 4 ≤ br.b30) :
    ceiling1000 br (br.b30 + 1) < ceiling1000 br br.b30 ∧
    ceiling1000 br (br.b200 + 1) < ceiling1000 br br.b200 ∧
    ceiling1000 br (br.b300 + 1) < ceiling1000 br br.b300 := by
  simp only [ceiling1000, rate_eq br]
  refine ⟨?_, ?_, ?_⟩ <;> (repeat' split) <;> omega

/-- The cliff at the reference amounts: $200 financed may carry $30 a month;
$200.01 may carry only about $5. -/
theorem cliff_at_200 :
    c reference 200_00 30_00 = true ∧ c reference 200_01 5_01 = false := by
  simp [c, ceiling1000, ratePermille, reference, revisedBy, c1, c2, c3]

/-- The graduated reading has no cliff: more financed never lowers its ceiling. -/
theorem graduated_monotone (br : Brackets) (a a' : Nat) (h : a ≤ a') :
    graduated1000 br a ≤ graduated1000 br a' := by
  unfold graduated1000
  omega

/-- The literal ceiling is never above the graduated one, and the two agree in
the first bracket. A charge within the literal ceiling is lawful on either reading. -/
theorem literal_le_graduated (br : Brackets) (h : br.ordered = true) (a : Nat) :
    ceiling1000 br a ≤ graduated1000 br a ∧ (c1 br a = true → ceiling1000 br a = graduated1000 br a) := by
  simp only [Brackets.ordered, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [ceiling1000, graduated1000, rate_eq br, c1, decide_eq_true_eq]
  constructor
  · (repeat' split) <;> omega
  · intro h1; simp [h1]; omega

/-- Why § 371.156(d) matters under the literal reading: $250 financed may carry
at most $6.25 a month, but split as $200 + $50 the two ceilings sum to $37.50.
§ 371.156(d) forbids dividing a transaction "to obtain ... a total pawn service
charge that exceeds the charge authorized" for the total. -/
theorem splitting_beats_ceiling :
    ceiling1000 reference 250_00 = 1000 * 6_25 ∧
    ceiling1000 reference 200_00 + ceiling1000 reference 50_00 = 1000 * 37_50 := by
  simp [ceiling1000, ratePermille, reference, revisedBy, c1, c2, c3]

/-- § 371.004(a): a month is 28 to 31 days long, whatever the transaction date. -/
theorem oneMonth_28_to_31 (cal : CalendarDay) (h : cal.valid = true) :
    28 ≤ oneMonthDays cal ∧ oneMonthDays cal ≤ 31 := by
  simp only [CalendarDay.valid, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [oneMonthDays]
  omega

/-- § 371.004(a)'s "last day of the succeeding month": January 29, 30 and 31 all
mature on February 28 of a common year, so the one-month term is 30, 29 or 28 days. -/
theorem end_of_january :
    oneMonthDays ⟨29, 31, 28⟩ = 30 ∧ oneMonthDays ⟨30, 31, 28⟩ = 29 ∧
    oneMonthDays ⟨31, 31, 28⟩ = 28 := by decide

/-- § 371.159(d) never allows more than (c): a period "of less than one month"
has at most 30 days, so at most 30/30 of the monthly rate. -/
theorem proportional_le_monthly (br : Brackets) (cal : CalendarDay) (h : cal.valid = true)
    (a charge : Nat) (days : Nat) (hd : days < oneMonthDays cal)
    (hok : d br a charge days = true) : c br a charge = true := by
  have hm := (oneMonth_28_to_31 cal h).2
  simp only [d, c, decide_eq_true_eq] at *
  have : ceiling1000 br a * days ≤ ceiling1000 br a * 30 := Nat.mul_le_mul_left _ (by omega)
  omega

/-- § 371.161 keeps the charge between the smaller of the charge and $15, and
the full charge. -/
theorem early_bounds (charge : Nat) (k : Nat) :
    30 * min charge 15_00 ≤ early30 charge k ∧ early30 charge k ≤ 30 * charge := by
  unfold early30
  split <;> omega

/-- § 371.161: redeeming later (fewer days early) never costs less. -/
theorem early_monotone (charge : Nat) (k k' : Nat) (h : k' ≤ k) :
    early30 charge k ≤ early30 charge k' := by
  unfold early30
  have : k' * charge ≤ k * charge := Nat.mul_le_mul_right _ h
  split <;> omega

/-- §§ 371.161 and 371.169(b) fit together: the amount due never falls as the
redemption date moves later, and at the maturity date the two formulas meet
(no reduction, no per diem). -/
theorem due_monotone (a charge monthly : Nat) (m r r' : Nat) (h : r ≤ r') :
    due30 a charge monthly m r ≤ due30 a charge monthly m r' := by
  unfold due30 daysEarly totalOfPayments b169extra30
  have he := early_bounds charge (m - r)
  have hm := early_monotone charge (m - r) (m - r') (by omega)
  have hl : (r - m) * monthly ≤ (r' - m) * monthly := Nat.mul_le_mul_right _ (by omega)
  split <;> split <;> omega

/-- **§§ 371.157(10)(B) and 371.169 agree.** Forfeiture under § 371.169(c) is
open on exactly the days from the "31st day after the maturity date" stated on
the ticket; and on every day after maturity the pawnbroker is either still
bound to hold the goods under § 371.169(a) or free to forfeit them, never both. -/
theorem forfeiture_day_agrees (m t : Nat) :
    (c169 m t = true ↔ ticketForfeitDay m ≤ t) ∧
    (m < t → (a169 m t || c169 m t) = true ∧ (a169 m t && c169 m t) = false) := by
  simp only [c169, a169, ticketForfeitDay]
  constructor
  · simp; omega
  · intro h
    by_cases h' : t ≤ m + 30 <;> simp [h, h'] <;> omega

/-- The redemption window of § 371.169(b) is the holding period of (a). -/
theorem window_is_holding_period (m r : Nat) : b169window m r = a169 m r := rfl

/-- Thirty days late costs one more month's charge: the per diem of
§ 371.169(b)(2) at the last day of the window, with a $10 monthly charge. -/
example : b169extra30 10_00 100 130 = 30 * 10_00 := by decide

/-- **§ 371.161 and § 371.159(d) give different answers for an early redemption.**
$150 financed at the reference amounts (15%, so up to $22.50 a month), with a
$20 charge for a 30-day term. Redeemed after 10 days (20 days early),
§ 371.161 leaves $15; but $15 is more than (d) allows for a 10-day finance
period ($7.50). Which governs is not said;
`due30` applies § 371.161, the specific provision for early redemption. -/
theorem early_vs_proportional_differ :
    early30 20_00 20 = 30 * 15_00 ∧ d reference 150_00 15_00 10 = false := by
  simp [early30, d, ceiling1000, ratePermille, reference, revisedBy, c1, c2]

/-- **"Each day between" has no counting rule**, and the count changes the
charge: a $30 charge redeemed the day before maturity is $29 if the maturity
day counts and $30 if neither end does. -/
theorem between_count_matters :
    early30 30_00 (daysEarly 99 100) = 30 * 29_00 ∧
    early30 30_00 (daysEarly 99 100 - 1) = 30 * 30_00 := by decide

/-- **After an extension, § 371.169(c) still counts from the original maturity
date.** Maturity on day 30, extended under § 371.160(b) to day 90: on day 61
§ 371.169(c), read literally, lets the pawnbroker forfeit, though the agreed
maturity date has not arrived. The text does not say whether "original" means
before any extension. -/
theorem forfeiture_window_can_precede_extended_maturity :
    ∃ m m' t : Nat, m < m' ∧ c169 m t = true ∧ t < m' :=
  ⟨30, 90, 61, by decide⟩

/-! ### Worked cases -/

-- $100 financed at the reference amounts: bracket (c)(2), at most $15 a month.
example : c reference 100_00 15_00 = true ∧ c reference 100_00 15_01 = false := by
  simp [c, ceiling1000, ratePermille, reference, revisedBy, c1, c2]
-- $1,000 financed: bracket (c)(4), at most $10 a month.
example : c reference 1_000_00 10_00 = true ∧ c reference 1_000_00 10_01 = false := by
  simp [c, ceiling1000, ratePermille, reference, revisedBy, c1, c2, c3]
-- A $45 charge redeemed 10 days early: $45 − 10 × $1.50 = $30.
example : early30 45_00 10 = 30 * 30_00 := by decide
-- Redeemed 31 days early (a 31-day month, same day as the loan): $15 remains.
example : early30 45_00 31 = 30 * 15_00 := by decide
-- $100 financed, $15 charge, redeemed 10 days late: $115 + 10/30 × $15 = $120.
example : due30 100_00 15_00 15_00 200 210 = 30 * 120_00 := by decide
-- Lawful: $100 financed for a full month (Jan 15 → Feb 15) at $15, as disclosed.
example : chargeOK reference ⟨15, 31, 28⟩ 100_00 15_00 15_00 31 = true := by
  simp [chargeOK, s158, b, a160, oneMonthDays, c, ceiling1000, ratePermille,
    reference, revisedBy, c1, c2]
-- Unlawful: a 32-day term is longer than any month from January 15.
example : chargeOK reference ⟨15, 31, 28⟩ 100_00 15_00 15_00 32 = false := by
  simp [chargeOK, a160, oneMonthDays]

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `ceiling1000`, `c`, `chargeOK`; see `literal_ceiling_falls_at_each_bracket`. -/
def bracketsGraduated : OpenQuestion where
  sections := [(.FI, "371.159")]
  question := "Does § 371.159(c) apply one rate to the whole amount financed (so the \
    ceiling falls as the amount crosses each bracket), or 20%, 15%, 2-1/2% and 1% to \
    the successive parts of it?"
  assumed := "One rate to the whole amount, as 'of the total amount financed' says \
    (`ceiling1000`), not the graduated `graduated1000`."

/-- `daysEarly`, `due30`; see `between_count_matters`. -/
def daysBetween : OpenQuestion where
  sections := [(.FI, "371.161")]
  question := "How are the days 'between the date on which redemption occurs and the \
    original maturity date' counted under § 371.161: including the maturity day, or \
    excluding both ends?"
  assumed := "Maturity date minus redemption date (`daysEarly`)."

/-- `due30`; see `early_vs_proportional_differ`. -/
def earlyRedemptionRule : OpenQuestion where
  sections := [(.FI, "371.161"), (.FI, "371.159")]
  question := "On early redemption, is the charge reduced only as § 371.161 says, or must \
    it also fit § 371.159(d) for the shorter finance period actually used?"
  assumed := "§ 371.161 alone, as the specific provision (`due30` uses `early30`)."

/-- `c169`, `forfeiture_day_agrees`; see `forfeiture_window_can_precede_extended_maturity`. -/
def originalAfterExtension : OpenQuestion where
  sections := [(.FI, "371.169"), (.FI, "371.160")]
  question := "After the maturity date is changed by written agreement under \
    § 371.160(b), do the 30 days of § 371.169(b)–(c) run from the date first set or \
    from the new date?"
  assumed := "From the maturity date passed to `c169`, `a169` and `due30`; read literally, \
    the date first set."

theorem bracketsGraduated_settled : Settled bracketsGraduated := sorry
theorem daysBetween_settled : Settled daysBetween := sorry
theorem earlyRedemptionRule_settled : Settled earlyRedemptionRule := sorry
theorem originalAfterExtension_settled : Settled originalAfterExtension := sorry

end CaseLaw

end TxLaw.Rules.FI.PawnServiceCharges
