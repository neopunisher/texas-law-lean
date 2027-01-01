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
  "month" as § 371.004 computes it; (b): a change of the maturity date "to a
  subsequent date" (`Extension`, `b160`);
* § 371.161: on early redemption, the part of the charge above $15 is reduced
  by one-thirtieth of the total charge per day;
* § 371.169: goods held at least 30 days after maturity; redemption in that
  window for the original price plus one-thirtieth of the monthly charge per
  day; forfeiture after the 30th day; compared with the ticket statement of
  § 371.157(10)(B) ("may be forfeited ... on the 31st day after the maturity date").

FI § 1.002 applies the Code Construction Act (GV ch. 311) to every provision of
the Finance Code "except as otherwise expressly provided". So days are counted
under GV § 311.014(a) (first day excluded, last included), and a period whose
last day is a Saturday, Sunday or legal holiday runs to the next business day
under § 311.014(b) (`windowEnd`).

The indexed amounts are parameters (`Brackets`): § 341.203(a)(4) multiplies
each reference amount by one percentage, so `revisedBy` builds them from it.
Money is in cents (`15_00` is $15). To avoid rounding,
which none of these sections addresses, ceilings are kept exact by scaling:
`ceiling1000` is 1,000 times the monthly ceiling, `early30` 30 times a charge.

Stated rather than settled: read as written, the (c) ceiling *falls* as the
amount financed crosses a bracket (`literal_ceiling_falls_at_each_bracket`);
a graduated reading would not (`graduated_monotone`). § 371.159(d) and § 371.161
collide only if "finance period" means time actually elapsed
(`elapsed_reading_conflicts`). When the 30th day after maturity is not a
business day, § 371.169(c) under GV § 311.014(b) opens forfeiture later than the
ticket's "31st day" (`weekend_moves_forfeiture`). After a § 371.160(b)
extension, § 371.169(c) still counts from the "original" maturity date
(`forfeiture_can_precede_extended_maturity`).

Not modelled: § 371.157(1)–(4), (8) and (10)(A) (identity, description and
APR disclosures); § 371.159(a) (no other credit charge); the computation of
the indexed amounts beyond one percentage (§ 341.203 in full); § 371.160(c)–(d)
(contents and delivery of the extension agreement) and any charge for the
extended term; § 371.156 except (d) as an illustration; GV § 311.014(b) for
periods other than § 371.169(a)–(c); which days are legal holidays (a parameter);
what a pledgor owes when redeeming after the window if the pawnbroker has not
forfeited (§ 371.169 is silent). This is a reading aid, not legal advice.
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

/-- § 371.160(b): a written agreement changing the maturity date. -/
structure Extension where
  /-- The maturity date stated in the pawn ticket (§ 371.169's "original maturity date"). -/
  original : Day
  /-- § 371.160(c)(1): "the new redemption date". -/
  newDate : Day
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 371.004(a): "a month is the period from a date in a month to the
corresponding date in the succeeding month. If the succeeding month does not
have a corresponding date, the period ends on the last day of the succeeding
month." Its length in days, from a transaction on `transaction`. -/
def oneMonthDays (transaction : Day) : Nat := daysBetween transaction (plusMonths transaction 1)

/-- GV § 311.014(a) (through FI § 1.002): "In computing a period of days, the
first day is excluded and the last day is included." The days counted from
`first` to `last`, listed one by one. -/
def daysIn311a (first last : Day) : Nat :=
  ((List.range (last.n + 1)).filter (fun d => decide (first.n < d))).length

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
def a160 (transaction : Day) (termDays : Nat) : Bool := termDays ≤ oneMonthDays transaction

/-- § 371.160(b): the maturity date may be changed "to a subsequent date". -/
def b160 (e : Extension) : Bool := e.original < e.newDate

/-- §§ 371.159(b)–(d), 371.158, 371.160(a) together: a lawful charge for a
transaction on `transaction` with a term of `termDays`. (d) governs when the term is less than one month.
**A choice:** the "finance period" of (d) is the contracted term (`termDays`),
not the time that actually passes before an early redemption; see
`elapsed_reading_conflicts` and `CaseLaw.financePeriod`. -/
def chargeOK (br : Brackets) (transaction : Day) (a charge disclosed : Nat)
    (termDays : Nat) : Bool :=
  s158 br a && b charge disclosed && a160 transaction termDays &&
    (if termDays < oneMonthDays transaction then d br a charge termDays else c br a charge)

/-- § 371.157(7): "Total of Payments" is "the amount financed plus the finance charge". -/
def totalOfPayments (amountFinanced financeCharge : Nat) : Nat :=
  amountFinanced + financeCharge

/-- § 371.161: "each day between the date on which redemption occurs and the
original maturity date". Resolved by GV § 311.014(a), applied by FI § 1.002:
the redemption day is excluded and the maturity day included, so the count is
maturity minus redemption (`daysEarly_is_311a`). -/
def daysEarly (redemption maturity : Day) : Nat := daysBetween redemption maturity

/-- § 371.161: "any part of the pawn service charge that exceeds $15 shall be
reduced by an amount equal to one-thirtieth of the total pawn service charge
for each day". 30 times the reduced charge, in cents. The first $15 is untouched
and the part above it cannot go below zero (Nat subtraction). -/
def early30 (charge : Nat) (daysEarly : Nat) : Nat :=
  if charge ≤ 15_00 then 30 * charge
  else 30 * 15_00 + (30 * (charge - 15_00) - daysEarly * charge)

/-- § 371.169(a)–(c): the last day of the period "on or before the 30th day
after the original maturity date" (GV § 311.014(a)), carried past a last day that
"is a Saturday, Sunday, or legal holiday" by GV § 311.014(b). `nonBusiness` says
which days are; the search looks at most 7 days ahead (a modelling bound). **A choice:** § 311.014(b)
applies here, though the ticket must state forfeiture "on the 31st day"
(§ 371.157(10)(B)); see `CaseLaw.weekendExtendsWindow`. -/
def windowEnd (nonBusiness : Day → Bool) (maturity : Day) : Day :=
  (maturity.plus 30).rollPast nonBusiness 7

/-- § 371.169(a): goods "not redeemed ... on or before the maturity date stated
in the pawn ticket" must be held "for at least 30 days after that date": on day
`t` the pawnbroker must still hold them. The 30 days are counted under GV
§ 311.014(a). **A choice:** they are a "period" under § 311.014(b), so a last day
that "is a Saturday, Sunday, or legal holiday" carries the holding duty to the
next business day (`windowEnd`), as it carries the redemption window of (b) and
the start of forfeiture under (c). Read the other way, "at least 30" being only
a minimum, the duty would stop at day 30 while the pledgor may still redeem;
see `CaseLaw.weekendExtendsWindow`. -/
def a169 (nonBusiness : Day → Bool) (maturity t : Day) : Bool :=
  maturity < t && t ≤ windowEnd nonBusiness maturity

/-- § 371.169(b): the pledgor may redeem "on or before the 30th day after the
original maturity date". Redemption on or before maturity is § 371.161's case,
so the window starts the day after. (a) speaks of the date "stated in the pawn
ticket", (b)–(c) of the "original" date: both are the ticket's date. -/
def b169window (nonBusiness : Day → Bool) (maturity r : Day) : Bool :=
  maturity < r && r ≤ windowEnd nonBusiness maturity

/-- § 371.169(b)(2): "one-thirtieth of the original monthly pawn service charge
for each day after the original maturity date, including the day on which the
pledged goods are finally redeemed". 30 times the additional charge. -/
def b169extra30 (monthly : Nat) (maturity r : Day) : Nat := daysBetween maturity r * monthly

/-- § 371.169(c): goods "not redeemed on or before the 30th day after the
original maturity date may ... be forfeited". On day `t`, forfeiture is open. -/
def c169 (nonBusiness : Day → Bool) (maturity t : Day) : Bool :=
  windowEnd nonBusiness maturity < t

/-- § 371.157(10)(B): the ticket states that the goods "may be forfeited to the
pawnbroker on the 31st day after the maturity date". -/
def ticketForfeitDay (maturity : Day) : Day := maturity.plus 31

/-- What redeeming on day `r` costs, times 30: before or on maturity, the amount
financed plus the charge reduced by § 371.161; in the window of § 371.169(b),
"the originally agreed redemption price" plus the per diem. That price is read
as the § 371.157(7) Total of Payments, the amount "that must be paid to redeem
the pledged goods on the maturity date", the only redemption price the ticket
states. `charge` is the finance charge disclosed, `monthly` the original monthly
charge. Meaningful within the § 371.169(b) window; § 371.169 says nothing of
later redemption. -/
def due30 (a charge monthly : Nat) (maturity r : Day) : Nat :=
  if r ≤ maturity then 30 * a + early30 charge (daysEarly r maturity)
  else 30 * totalOfPayments a charge + b169extra30 monthly maturity r

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FI, "371.157"), (.FI, "371.158"), (.FI, "371.159"), (.FI, "371.160"),
   (.FI, "371.161"), (.FI, "371.169"), (.FI, "371.004"), (.FI, "371.156"),
   (.FI, "371.003"), (.FI, "341.203"), (.FI, "1.002"), (.GV, "311.014"),
   (.GV, "311.021"), (.GV, "311.026")]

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
theorem oneMonth_28_to_31 (transaction : Day) :
    28 ≤ oneMonthDays transaction ∧ oneMonthDays transaction ≤ 31 := by
  have h := (plusMonths_bounds transaction).1
  simp only [Day.le_def, Day.plus] at h
  simp only [oneMonthDays, daysBetween]
  omega

/-- § 371.004(a)'s "last day of the succeeding month": January 29, 30 and 31 all
mature on February 28 of a common year (2026), so the one-month term is 30, 29 or
28 days. -/
theorem end_of_january :
    oneMonthDays (date 2026 1 29) = 30 ∧ oneMonthDays (date 2026 1 30) = 29 ∧
    oneMonthDays (date 2026 1 31) = 28 := by decide

/-- § 371.159(d) never allows more than (c): a period "of less than one month"
has at most 30 days, so at most 30/30 of the monthly rate. -/
theorem proportional_le_monthly (br : Brackets) (transaction : Day)
    (a charge : Nat) (days : Nat) (hd : days < oneMonthDays transaction)
    (hok : d br a charge days = true) : c br a charge = true := by
  have hm := (oneMonth_28_to_31 transaction).2
  simp only [d, c, decide_eq_true_eq] at *
  have : ceiling1000 br a * days ≤ ceiling1000 br a * 30 := Nat.mul_le_mul_left _ (by omega)
  omega

/-- **Two counts of days agree.** § 371.161's `daysEarly` (maturity minus
redemption) is the GV § 311.014(a) count from the redemption day to the
maturity day, first day excluded and last included. -/
theorem daysEarly_is_311a (r m : Day) : daysEarly r m = daysIn311a r m := by
  obtain ⟨m⟩ := m
  simp only [daysEarly, daysIn311a, daysBetween]
  induction m with
  | zero => simp
  | succ n ih =>
    rw [List.range_succ, List.filter_append, List.length_append, ← ih]
    by_cases h : r.n < n + 1 <;> simp [h] <;> omega

/-- § 371.169(b)(2)'s "each day after the original maturity date, including the
day on which the pledged goods are finally redeemed" is the same GV § 311.014(a)
count, so the per diem is that many thirtieths of the monthly charge. -/
theorem per_diem_days_311a (monthly : Nat) (m r : Day) :
    b169extra30 monthly m r = daysIn311a m r * monthly := by
  rw [← daysEarly_is_311a]; rfl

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
redemption date moves later, and at the maturity date it is the Total of
Payments of § 371.157(7) (no reduction, no per diem). -/
theorem due_monotone (a charge monthly : Nat) (m r r' : Day) (h : r ≤ r') :
    due30 a charge monthly m r ≤ due30 a charge monthly m r' ∧
    due30 a charge monthly m m = 30 * totalOfPayments a charge := by
  simp only [due30, daysEarly, totalOfPayments, b169extra30, daysBetween, Day.le_def] at *
  have he := early_bounds charge (m.n - r.n)
  have hm := early_monotone charge (m.n - r.n) (m.n - r'.n) (by omega)
  have hl : (r.n - m.n) * monthly ≤ (r'.n - m.n) * monthly := Nat.mul_le_mul_right _ (by omega)
  refine ⟨by split <;> split <;> omega, ?_⟩
  simp only [Nat.le_refl, ite_true, Nat.sub_self, early30]
  split <;> omega

/-- **§ 371.159(d) and § 371.161 collide only on the elapsed-time reading.**
$150 financed at the reference amounts (15%, so up to $22.50 a month), a $20
charge, a 30-day term from 1 April 2026 (a 30-day month). Read as the contracted
term (`chargeOK`), the term is a full month and (d) is not reached; redeemed
after 10 days (20 days early), § 371.161 leaves $15. Only if "finance period"
meant the 10 days actually elapsed would (d) cap the charge at $7.50, leaving
§ 371.161's $15 floor without effect. GV § 311.026(a) asks first for a reading
that gives effect to both, and § 311.021(2) presumes "the entire statute is
intended to be effective": that is the contracted-term reading. Were the
conflict irreconcilable, § 311.026(b) would let § 371.161, the special
provision, prevail. Either way `due30` applies § 371.161 alone. -/
theorem elapsed_reading_conflicts :
    chargeOK reference (date 2026 4 1) 150_00 20_00 20_00 30 = true ∧
    early30 20_00 20 = 30 * 15_00 ∧ d reference 150_00 15_00 10 = false := by
  decide

/-- On every day after maturity the pledgor may still redeem under § 371.169(b)
or the pawnbroker may forfeit under (c), never both; and the holding period of
(a) is the redemption window. -/
theorem window_or_forfeit (nb : Day → Bool) (m t : Day) (h : m < t) :
    (b169window nb m t || c169 nb m t) = true ∧ (b169window nb m t && c169 nb m t) = false ∧
    a169 nb m t = b169window nb m t := by
  refine ⟨?_, ?_, rfl⟩ <;> simp only [b169window, c169]
  all_goals
    by_cases h' : t ≤ windowEnd nb m
    · have : ¬ windowEnd nb m < t := Nat.not_lt.mpr h'
      simp [h, h', this]
    · have : windowEnd nb m < t := Nat.not_le.mp h'
      simp [h, h', this]

/-- § 371.169(a)'s "at least 30 days": on every one of the 30 days after maturity
the goods must be held, whichever days are business days. -/
theorem holds_at_least_30_days (nb : Day → Bool) (m t : Day) (h : m < t)
    (h30 : daysBetween m t ≤ 30) : a169 nb m t = true := by
  have hw := Day.le_rollPast nb (m.plus 30) 7
  have : t ≤ windowEnd nb m := by
    simp only [windowEnd, daysBetween, Day.le_def, Day.lt_def, Day.plus] at *; omega
  simp [a169, h, this]

/-- **§§ 371.157(10)(B) and 371.169 agree when the 30th day is a business day.**
Forfeiture under § 371.169(c) is then open on exactly the days from the "31st
day after the maturity date" stated on the ticket, and the holding period of
(a) and the redemption window of (b) are exactly the 30 days after maturity. -/
theorem forfeiture_day_agrees (nb : Day → Bool) (m : Day) (h : nb (m.plus 30) = false) (t : Day) :
    (c169 nb m t = true ↔ ticketForfeitDay m ≤ t) ∧ b169window nb m t = a169 nb m t ∧
    a169 nb m t = (decide (m < t) && decide (daysBetween m t ≤ 30)) := by
  have hw : windowEnd nb m = m.plus 30 := by simp [windowEnd, Day.rollPast, h]
  refine ⟨?_, rfl, ?_⟩
  · simp only [c169, ticketForfeitDay, hw, decide_eq_true_eq]; exact Iff.rfl
  · have : t ≤ m.plus 30 ↔ daysBetween m t ≤ 30 := by
      simp only [daysBetween, Day.le_def, Day.plus]; omega
    simp only [a169, hw, this]

/-- **When the 30th day is a Saturday, Sunday or legal holiday, forfeiture opens
later than the ticket says.** GV § 311.014(b) carries the § 371.169(b)–(c)
period to the next business day, so on the ticket's "31st day" the pledgor may
still redeem, the pawnbroker must still hold the goods under (a) and may not yet
forfeit. -/
theorem weekend_moves_forfeiture (nb : Day → Bool) (m : Day) (h : nb (m.plus 30) = true) :
    c169 nb m (ticketForfeitDay m) = false ∧ b169window nb m (ticketForfeitDay m) = true ∧
    a169 nb m (ticketForfeitDay m) = true := by
  have hb := Day.le_rollPast nb (m.plus 31) 6
  have hw : windowEnd nb m = (m.plus 31).rollPast nb 6 := by
    rw [windowEnd, Day.rollPast, h]; rfl
  have hlt : m < m.plus 31 := Nat.lt_add_of_pos_right (by decide)
  have hn : ¬ (m.plus 31).rollPast nb 6 < m.plus 31 := Nat.not_lt.mpr hb
  simp only [c169, b169window, a169, ticketForfeitDay, hw]
  simp [hb, hlt, hn]

/-- Maturity on Thursday, 8 January 2026. The 30th day after (7 February) is a
Saturday, so the window and the holding period of (a) run to Monday, 9 February.
The ticket says forfeiture on 8 February; under § 311.014(b) it opens on
10 February. -/
example : windowEnd isWeekend (date 2026 1 8) = date 2026 2 9 ∧
    ticketForfeitDay (date 2026 1 8) = date 2026 2 8 ∧
    c169 isWeekend (date 2026 1 8) (date 2026 2 9) = false ∧
    c169 isWeekend (date 2026 1 8) (date 2026 2 10) = true ∧
    a169 isWeekend (date 2026 1 8) (date 2026 2 9) = true ∧
    a169 isWeekend (date 2026 1 8) (date 2026 2 10) = false := by decide
-- Day 30 an open day (maturity 10 March 2026, day 30 Thursday 9 April): the
-- holding duty ends with it.
example : a169 isWeekend (date 2026 3 10) (date 2026 4 9) = true ∧
    a169 isWeekend (date 2026 3 10) (date 2026 4 10) = false := by decide

/-- **After an extension, § 371.169(c) still counts from the original maturity
date.** Any § 371.160(b) change of the maturity date to more than 38 days past
the ticket's date is "a subsequent date", yet, read literally, § 371.169(c)
lets the pawnbroker forfeit before the new date arrives (38 = the 31st day plus
at most 7 days of § 311.014(b) extension in this model). -/
theorem forfeiture_can_precede_extended_maturity (nb : Day → Bool) (e : Extension)
    (h : e.original.plus 38 < e.newDate) :
    b160 e = true ∧ ∃ t, c169 nb e.original t = true ∧ t < e.newDate := by
  have hw := Day.rollPast_le nb (e.original.plus 30) 7
  refine ⟨?_, (windowEnd nb e.original).plus 1, ?_, ?_⟩
  · simp only [b160, decide_eq_true_eq]
    simp only [Day.lt_def, Day.plus] at *; omega
  · simp only [c169, decide_eq_true_eq]; exact Nat.lt_succ_self _
  · simp only [windowEnd, Day.le_def, Day.lt_def, Day.plus] at *; omega

/-! ### Worked cases -/

-- $100 financed at the reference amounts: bracket (c)(2), at most $15 a month.
example : c reference 100_00 15_00 = true ∧ c reference 100_00 15_01 = false := by
  simp [c, ceiling1000, ratePermille, reference, revisedBy, c1, c2]
-- $1,000 financed: bracket (c)(4), at most $10 a month.
example : c reference 1_000_00 10_00 = true ∧ c reference 1_000_00 10_01 = false := by
  simp [c, ceiling1000, ratePermille, reference, revisedBy, c1, c2, c3]
-- A $45 charge redeemed 10 days early: $45 − 10 × $1.50 = $30.
example : early30 45_00 10 = 30 * 30_00 := by decide
-- Redeemed the day before maturity: one day under § 311.014(a), $30 − $1 = $29.
example : early30 30_00 (daysEarly (date 2026 3 9) (date 2026 3 10)) = 30 * 29_00 := by decide
-- Thirty days late costs one more month's charge ($10 monthly).
example : b169extra30 10_00 (date 2026 3 10) (date 2026 4 9) = 30 * 10_00 := by decide
-- $100 financed, $15 charge, redeemed 10 days late: $115 + 10/30 × $15 = $120.
example : due30 100_00 15_00 15_00 (date 2026 3 10) (date 2026 3 20) = 30 * 120_00 := by decide
-- Lawful: $100 financed for a full month (Jan 15 → Feb 15) at $15, as disclosed.
example : chargeOK reference (date 2026 1 15) 100_00 15_00 15_00 31 = true := by decide
-- Unlawful: a 32-day term is longer than any month from January 15.
example : chargeOK reference (date 2026 1 15) 100_00 15_00 15_00 32 = false := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Left unproved on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `ceiling1000`, `c`, `chargeOK`; see `literal_ceiling_falls_at_each_bracket`. -/
def bracketsGraduated : OpenQuestion where
  sections := [(.FI, "371.159")]
  question := "Does § 371.159(c) apply one rate to the whole amount financed (so the \
    ceiling falls as the amount crosses each bracket), or 20%, 15%, 2-1/2% and 1% to \
    the successive parts of it?"
  assumed := "One rate to the whole amount, as 'of the total amount financed' says \
    (`ceiling1000`), not the graduated `graduated1000`."

/-- `chargeOK`, `due30`; see `elapsed_reading_conflicts`. -/
def financePeriod : OpenQuestion where
  sections := [(.FI, "371.159"), (.FI, "371.161"), (.GV, "311.026")]
  question := "Is the 'finance period' of § 371.159(d) the contracted term, or also the \
    shorter time actually elapsed when the pledgor redeems early under § 371.161?"
  assumed := "The contracted term (`chargeOK`), so an early redemption is governed by \
    § 371.161 alone (`due30`), as GV § 311.026(a) harmonization and § 311.021(2) suggest."

/-- `windowEnd`, `a169`, `b169window`, `c169`; see `weekend_moves_forfeiture`. -/
def weekendExtendsWindow : OpenQuestion where
  sections := [(.FI, "371.169"), (.FI, "371.157"), (.FI, "1.002"), (.GV, "311.014")]
  question := "Does GV § 311.014(b), applied by FI § 1.002, carry the § 371.169(b)-(c) \
    '30th day after the original maturity date', and the holding period of (a) ('at \
    least 30 days'), to the next business day, or does the § 371.157(10)(B) ticket \
    statement 'on the 31st day' expressly provide otherwise?"
  assumed := "§ 311.014(b) applies to all three (`windowEnd`); the ticket's day is then \
    early when the 30th day is a Saturday, Sunday or legal holiday."

/-- `windowEnd`, `c169`, `a169`, `due30`; see `forfeiture_can_precede_extended_maturity`. -/
def originalAfterExtension : OpenQuestion where
  sections := [(.FI, "371.169"), (.FI, "371.160")]
  question := "After the maturity date is changed by written agreement under \
    § 371.160(b), do the 30 days of § 371.169(b)-(c) run from the date first set or \
    from the new date?"
  assumed := "From the maturity date passed to `c169`, `a169` and `due30`; read literally, \
    the date first set (`Extension.original`)."

def bracketsGraduated_statute : StatuteAnswer bracketsGraduated where
  citation := "Tex. Fin. Code § 371.159(c)"
  code := .FI
  sect := "371.159"
  words := "15 percent of the total amount financed for one month if that amount is more than the \
    amount computed for Subdivision (1)"
  holding := "One rate applies to the whole amount. Each subdivision charges a percentage 'of the total \
    amount financed' when that total falls in its range, and none speaks of a part of the \
    amount, so no graduated computation is available."
  changed := false

theorem financePeriod_settled : Settled financePeriod := sorry
theorem weekendExtendsWindow_settled : Settled weekendExtendsWindow := sorry
theorem originalAfterExtension_settled : Settled originalAfterExtension := sorry

end CaseLaw

end TxLaw.Rules.FI.PawnServiceCharges
