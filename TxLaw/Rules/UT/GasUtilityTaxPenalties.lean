import TxLaw.Rules.Core

/-!
# Utilities Code ch. 122: the gas utility tax, its due date, penalties and interest

Written from the official text as downloaded (current through 2025). Sections
read: §§ 122.001, 122.051, 122.052, 122.101–122.104, 122.201–122.205,
§ 121.001 (which § 122.001 points to), the two provisions that keep amounts out
of the tax base (§§ 104.375(b), 121.211(g)), and § 1.002 with Government Code
§ 311.014 (weekends and holidays).

Modelled:
* the tax: one-half of one percent of gross income, gross income being gross
  receipts less the costs § 122.052 lets the utility deduct (§§ 122.001(2),
  122.051, 122.052);
* two amounts left out of gross receipts: the pipeline safety fee surcharge of
  an investor-owned or cooperative distribution system (§ 121.211(g)) and
  customer rate relief charges (§ 104.375(b));
* the due date of § 122.103, as a calendar `Day` and as a day count from the end
  of the quarter;
* when a report counts as made: § 122.102(a) has it included "with the tax
  payment", so a report counts as made only once a payment accompanies it;
* the penalties for failing to report (§ 122.201) and to pay (§ 122.202), the
  rule that only the reporting penalties apply when both fail (§ 122.203), and
  the $5 minimum (§ 122.204);
* a due date or 30th day that falls on a weekend or holiday (Government Code
  § 311.014(b), by § 1.002): `daysAfterDueOn` only;
* interest at 12 percent a year from the 60th day after delinquency (§ 122.205).

Money is in cents (`100_00` is $100). Report and payment dates are counted in
whole days after the due date: `some 0` means on or before the due date, `none`
means never made, so it is past the 31st day and the additional penalty of
§ 122.201(2) or § 122.202(2) applies, subject to § 122.203. The penalties have
no "as of" date: to compute what has accrued on a day before a report or payment
is made, enter that day in place of `none` (`some 10` on day 10). Turn a `Day`
into the count with `daysAfterDueOn`, which applies the weekend and holiday
rule; `s122_103` and `daysAfterDue` take the day as written.

Choices needed to compute are marked "**A choice:**". Two of them change
outcomes and are worth reading first: the pairing of report and payment
(`s122_102a`), and the broad reading of § 122.203 (`s122_203`), under which a
late report is a failure "to make the report". The cap of 10 percent
(`total_at_most_ten_percent`) rests on the second; `cap_rests_on_broad_reading`
shows it fails under the narrow one. The $5 minimum means the penalties are not
capped at 10 percent below $100 of tax (`floor_can_exceed_ten_percent`).

Not modelled: who is a gas utility (§ 122.001(1), § 121.001(a)(2), and the
override of the eminent-domain condition); which receipts are from in-state
activities described by § 121.001(a)(2) (the receipts are taken as given); the
content of the report (§ 122.102(a)(1)–(2)) and its verification (§ 122.102(b)),
so a report is taken to be complete and verified when made; payment to the
railroad commission payable to the comptroller (§ 122.101); records
(§ 122.104); administration (§§ 122.151–122.152); partial payments after the
due date; which days are legal holidays (a case supplies them).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.UT.GasUtilityTaxPenalties

/-! ## 1. Types -/

/-- A calendar quarter. § 122.103 "for a calendar quarter". -/
inductive Quarter where
  | q1 | q2 | q3 | q4
  deriving DecidableEq, Repr

/-- First month of the quarter (January = 1). -/
def Quarter.firstMonth : Quarter → Nat
  | .q1 => 1 | .q2 => 4 | .q3 => 7 | .q4 => 10

/-- Last month of the quarter. -/
def Quarter.lastMonth (q : Quarter) : Nat := q.firstMonth + 2

/-- "The succeeding quarter" of § 122.103. -/
def Quarter.next : Quarter → Quarter
  | .q1 => .q2 | .q2 => .q3 | .q3 => .q4 | .q4 => .q1

/-- One gas utility's tax for one calendar quarter, and when it reported and paid. -/
structure Period where
  /-- Gross receipts from the activities that count. § 122.001(2), § 122.052 -/
  grossReceipts : Nat
  /-- The utility is "an investor-owned gas distribution system or a
  cooperatively owned gas distribution system". § 121.211(g) -/
  investorOrCoopDistribution : Bool := false
  /-- The part of `grossReceipts` collected as the surcharge that recovers the
  pipeline safety fee. § 121.211(g) -/
  safetyFeeSurcharge : Nat := 0
  /-- The part of `grossReceipts` that is customer rate relief charges
  (§ 104.362(7)). § 104.375(b) -/
  rateReliefCharges : Nat := 0
  /-- Cost paid to another person for purchasing, treating, storing, gathering or
  transporting natural gas to the utility's facilities. § 122.052 -/
  deductibleCosts : Nat := 0
  /-- Days after the § 122.103 due date on which the report was filed; `some 0`
  if on or before it; `none` if never filed (see the module note for a report
  still open). §§ 122.102(a), 122.201, 122.203 -/
  reportDay : Option Nat := some 0
  /-- Days after the due date on which the tax was paid in full; `some 0` if on
  or before it; `none` if never paid. §§ 122.202, 122.205 -/
  paymentDay : Option Nat := some 0
  /-- Amount paid on or before the due date, when the full payment was late;
  fixes "the amount of the tax due and unpaid". § 122.202 -/
  paidByDueDate : Nat := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 121.211(g): the surcharge amounts an investor-owned or cooperative
distribution system collects "shall not be included in the revenue or gross
receipts of the company for the purpose of calculating ... any tax imposed ...
under Chapter 122." -/
def s121_211g (p : Period) (receipts : Nat) : Nat :=
  if p.investorOrCoopDistribution then receipts - p.safetyFeeSurcharge else receipts

/-- § 104.375(b): "A gas utility's receipt of customer rate relief charges is
exempt from ... utility gross receipts taxes and assessments". **A choice:** the
Chapter 122 tax, on gross income from receipts, is such a tax. -/
def s104_375b (p : Period) (receipts : Nat) : Nat := receipts - p.rateReliefCharges

/-- § 122.052 with § 122.001(2): the utility "is entitled to deduct from the
utility's gross receipts" its gas costs, and "gross income ... excludes the
amount of the deduction". The deduction is taken once. **A choice:** costs
above receipts give a gross income of zero (the text does not speak of a
negative amount or a carry-over). -/
def s122_052 (p : Period) : Nat :=
  s104_375b p (s121_211g p p.grossReceipts) - p.deductibleCosts

/-- § 122.051(b): "the rate of one-half of one percent of the gross income".
§ 122.051(a) imposes it "on each gas utility", whatever its income.
**A choice:** the text gives no rounding rule; this rounds down to the cent. -/
def s122_051b (p : Period) : Nat := s122_052 p / 200

/-- The tax for the quarter. -/
abbrev tax (p : Period) : Nat := s122_051b p

/-- The year of "the succeeding quarter" (§ 122.103): the fourth quarter's
succeeds into the next year. -/
def dueYear (year : Nat) (q : Quarter) : Nat := if q = .q4 then year + 1 else year

/-- "The second month of the succeeding quarter" (§ 122.103). -/
def dueMonth (q : Quarter) : Nat := q.next.firstMonth + 1

/-- § 122.103: due "on or before the 20th day of the second month of the
succeeding quarter". The fourth quarter's tax is due in the next year. -/
def s122_103 (year : Nat) (q : Quarter) : Day := date (dueYear year q) (dueMonth q) 20

/-- The last day of the quarter. -/
def quarterEnd (year : Nat) (q : Quarter) : Day :=
  date year q.lastMonth (daysInMonth year q.lastMonth)

/-- Days from the last day of the quarter to the due date: the whole first month
of the succeeding quarter, then 20 days. -/
def daysQuarterEndToDue (year : Nat) (q : Quarter) : Nat :=
  daysInMonth (dueYear year q) q.next.firstMonth + 20

/-- Whole days from the § 122.103 due date as written to day `d`, `0` if on or
before it. For the `Period` fields use `daysAfterDueOn`, which applies the
weekend and holiday rule. -/
def daysAfterDue (year : Nat) (q : Quarter) (d : Day) : Nat := daysBetween (s122_103 year q) d

/-- § 122.103 with Government Code § 311.014(b), applied by § 1.002: a due date
on a "Saturday, Sunday, or legal holiday" is extended to the next day that is
not. -/
def dueDateOn (holiday : Holidays) (year : Nat) (q : Quarter) : Day :=
  (s122_103 year q).rollPast fun d => isWeekend d || holiday d

/-- The last day that is "before the 31st day after" the date required
(§§ 122.201(2), 122.202(2)): the 30th day after `dueDateOn`, carried past a
weekend or holiday. **A choice:** the 30 days run from the extended due date,
and are themselves a period § 311.014(b) extends. -/
def lastDayBefore31stOn (holiday : Holidays) (year : Nat) (q : Quarter) : Day :=
  ((dueDateOn holiday year q).plus 30).rollPast fun d => isWeekend d || holiday d

/-- `daysAfterDue` with § 311.014(b), for the `Period` fields: `0` through
`dueDateOn`, and no more than `30` through `lastDayBefore31stOn`, so a day the
30-day period is extended to reads as still before the 31st day. Interest does
not start until day 61, so the cap does not change it. -/
def daysAfterDueOn (holiday : Holidays) (year : Nat) (q : Quarter) (d : Day) : Nat :=
  let n := daysBetween (dueDateOn holiday year q) d
  if d ≤ lastDayBefore31stOn holiday year q then min n 30 else n

/-- Made on or before the due date. § 122.103 -/
def onTime : Option Nat → Bool
  | some 0 => true
  | _ => false

/-- §§ 122.201(2), 122.202(2): made "before the 31st day after the date" it was
"initially required to be made": day 30 is in time, day 31 is not. -/
def before31st : Option Nat → Bool
  | some d => d < 31
  | none => false

/-- The first day on which any payment was made: the due date if something was
paid by then, otherwise the day of the full payment. -/
def firstPaymentDay (p : Period) : Option Nat :=
  if 0 < p.paidByDueDate then some 0 else p.paymentDay

/-- § 122.102(a): the utility "shall include with the tax payment a report".
The day the report counts as made.
**A choice:** a report filed without any payment is not yet a report "as
required by" § 122.102 (§ 122.201); it counts as made on the later of the day
it was filed and the day a payment first went in. When the tax is zero there is
no payment to include it with, so the report stands alone. The other reading,
that the filing day alone counts, would let a utility that files on time but
pays late escape § 122.203 while one that files a little late falls under it. -/
def s122_102a (p : Period) : Option Nat :=
  if tax p = 0 then p.reportDay else
  match p.reportDay, firstPaymentDay p with
  | some r, some d => some (max r d)
  | _, _ => none

/-- "The amount of the tax due and unpaid" (§ 122.202): nothing if paid on time,
otherwise the tax less what was paid by the due date. **A choice:** "due and
unpaid" is measured at the due date, for both § 122.202 penalties and for
§ 122.205 interest. -/
def unpaid (p : Period) : Nat :=
  if onTime p.paymentDay then 0 else tax p - p.paidByDueDate

/-- Five percent of an amount. **A choice:** rounded down to the cent. -/
def fivePct (x : Nat) : Nat := x * 5 / 100

/-- § 122.201, opening words: "fails to report as required by Sections 122.102
and 122.103": the report (paired with a payment, `s122_102a`) is not made by the
due date. -/
def failsToReport (p : Period) : Bool := !onTime (s122_102a p)

/-- § 122.201(1): "a penalty of five percent of the amount of the tax due with
the report". The base is the whole tax, paid or not. -/
def s122_201_1 (p : Period) : Nat := fivePct (tax p)

/-- § 122.201(2) applies: "if the report is not made before the 31st day after
the date the report is initially required to be made". Its amount, "five percent
of the amount of the tax due with the report", is that of § 122.201(1). -/
def s122_201_2applies (p : Period) : Bool := !before31st (s122_102a p)

/-- § 122.201: the penalties it imposes, as computed before § 122.204. -/
def s122_201 (p : Period) : List Nat :=
  if failsToReport p then
    s122_201_1 p :: (if s122_201_2applies p then [s122_201_1 p] else [])
  else []

/-- § 122.202, opening words: "fails to pay the tax as required by Sections
122.101 and 122.103". A payment of everything due by the due date is no failure. -/
def failsToPay (p : Period) : Bool := 0 < unpaid p

/-- § 122.202(1): "a penalty of five percent of the amount of the tax due and unpaid". -/
def s122_202_1 (p : Period) : Nat := fivePct (unpaid p)

/-- § 122.202(2) applies: "if the tax is not paid before the 31st day after the
date the tax payment is initially required to be made". Its amount, "five percent
of the amount of the tax due and unpaid", is that of § 122.202(1). -/
def s122_202_2applies (p : Period) : Bool := !before31st p.paymentDay

/-- § 122.202: the penalties it imposes, as computed before § 122.204. -/
def s122_202 (p : Period) : List Nat :=
  if failsToPay p then
    s122_202_1 p :: (if s122_202_2applies p then [s122_202_1 p] else [])
  else []

/-- § 122.203: "If a person fails to make the report and to pay the tax for a
reporting period, only the penalty and additional penalty under Section
122.201, as applicable, ... is imposed."
**A choice:** a report not made on time is a failure "to make the report", and
a tax not paid on time a failure "to pay the tax" (the broad reading). The words
point this way: § 122.201 itself calls a late report a failure to report
(201(2) speaks of a report "not made before the 31st day"), and "as applicable"
has work to do only if § 122.203 reaches reports made late; were it limited to
reports never made, the 201(2) penalty would always apply. -/
def s122_203 (p : Period) : List Nat :=
  if failsToReport p && failsToPay p then s122_201 p else s122_201 p ++ s122_202 p

/-- The narrow reading of § 122.203, kept only to show what the broad reading
decides: both limbs are failures only when nothing is ever done, a report never
made and a tax never paid in full. -/
def s122_203narrow (p : Period) : List Nat :=
  if s122_102a p == none && p.paymentDay == none then s122_201 p
  else s122_201 p ++ s122_202 p

/-- § 122.204: "If the amount of a penalty or additional penalty computed as
provided by this subchapter is less than $5, the amount of the penalty or
additional penalty is $5." -/
def s122_204 (x : Nat) : Nat := if x < 5_00 then 5_00 else x

/-- Every penalty imposed, after the $5 minimum. -/
def penalties (p : Period) : List Nat := (s122_203 p).map s122_204

/-- Total penalty for the period. -/
def totalPenalty (p : Period) : Nat := (penalties p).sum

/-- The same under the narrow reading of § 122.203. -/
def totalPenaltyNarrow (p : Period) : Nat := ((s122_203narrow p).map s122_204).sum

/-- § 122.205: interest "beginning on the 60th day after the date the tax
becomes delinquent and continues ... until the date the tax is paid".
**A choice:** the tax becomes delinquent on day 1 (the day after the due date),
so interest starts on day 61; days are counted from that day to the day paid,
excluding the day paid. -/
def interestDays (paidDay : Nat) : Nat := paidDay - 61

/-- § 122.205: "at the rate of 12 percent a year". **A choice:** simple
interest, a 365-day year, rounded down to the cent. Penalties do not draw
interest: the section speaks of "a tax". -/
def s122_205 (unpaidTax : Nat) (paidDay : Nat) : Nat :=
  unpaidTax * 12 * interestDays paidDay / 36500

/-- The interest for a period, on the tax unpaid at the due date, up to the day
it was paid. A tax not yet paid is still drawing interest; this gives 0 for it
rather than a running figure. -/
def interest (p : Period) : Nat :=
  match p.paymentDay with
  | some d => s122_205 (unpaid p) d
  | none => 0

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.UT, "122.001"), (.UT, "122.051"), (.UT, "122.052"), (.UT, "122.101"),
   (.UT, "122.102"), (.UT, "122.103"), (.UT, "122.104"), (.UT, "122.201"),
   (.UT, "122.202"), (.UT, "122.203"), (.UT, "122.204"), (.UT, "122.205"),
   (.UT, "121.001"), (.UT, "121.211"), (.UT, "104.375"), (.UT, "104.362"),
   (.UT, "1.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The tax and the due date -/

/-- The due date falls in the succeeding quarter, after the quarter ends, and
never more than one calendar year on. Stated over the year and month the due
date is built from (`s122_103` is `date (dueYear y q) (dueMonth q) 20`):
reading them back out of a `Day` for every year is beyond `decide`. -/
theorem due_in_succeeding_quarter (y : Nat) (q : Quarter) :
    s122_103 y q = date (dueYear y q) (dueMonth q) 20 ∧
    q.next.firstMonth ≤ dueMonth q ∧ dueMonth q ≤ q.next.lastMonth ∧
    (y < dueYear y q ∨ (dueYear y q = y ∧ q.lastMonth < dueMonth q)) ∧
    dueYear y q ≤ y + 1 := by
  cases q <;> simp [s122_103, dueYear, dueMonth, Quarter.next, Quarter.firstMonth,
    Quarter.lastMonth]

/-- As § 122.103 is written, the tax is always due on February, May, August or
November 20; `dueDateOn` moves a 20th that is a weekend or holiday. -/
theorem due_months (y : Nat) (q : Quarter) :
    dueMonth q ∈ [2, 5, 8, 11] ∧ s122_103 y q = date (dueYear y q) (dueMonth q) 20 := by
  cases q <;> simp [s122_103, dueMonth, Quarter.next, Quarter.firstMonth]

/-- From the end of the quarter to the due date is 50 days (first quarter) or
51 days (the others), in every year: February is never counted, so leap years
do not matter. -/
theorem due_50_or_51_days_after_quarter_end (y : Nat) (q : Quarter) :
    daysQuarterEndToDue y q = if q = .q1 then 50 else 51 := by
  cases q <;> simp [daysQuarterEndToDue, daysInMonth, Quarter.next, Quarter.firstMonth]

/-- The count agrees with the calendar: from 31 March, 30 June, 30 September and
31 December to the due date, in a leap year and the year before one. -/
example : daysBetween (quarterEnd 2024 .q1) (s122_103 2024 .q1) = daysQuarterEndToDue 2024 .q1 ∧
    daysBetween (quarterEnd 2024 .q2) (s122_103 2024 .q2) = daysQuarterEndToDue 2024 .q2 ∧
    daysBetween (quarterEnd 2024 .q3) (s122_103 2024 .q3) = daysQuarterEndToDue 2024 .q3 ∧
    daysBetween (quarterEnd 2023 .q4) (s122_103 2023 .q4) = daysQuarterEndToDue 2023 .q4 ∧
    daysBetween (quarterEnd 2023 .q4) (s122_103 2023 .q4) = 51 := by
  decide

/-- The § 122.052 deduction never raises the tax. -/
theorem deduction_never_raises (p : Period) (c : Nat) :
    tax { p with deductibleCosts := p.deductibleCosts + c } ≤ tax p := by
  simp only [tax, s122_051b, s122_052, s104_375b, s121_211g]
  apply Nat.div_le_div_right
  omega

/-! ### The penalties -/

/-- Helper: the unpaid tax is never more than the tax. -/
theorem unpaid_le_tax (p : Period) : unpaid p ≤ tax p := by
  unfold unpaid; split <;> omega

/-- Helper: § 122.204 either raises a penalty below $5 to $5 or leaves it alone. -/
theorem s204_cases (x : Nat) :
    (x < 5_00 ∧ s122_204 x = 5_00) ∨ (5_00 ≤ x ∧ s122_204 x = x) := by
  unfold s122_204; split <;> omega

/-- **Under the pairing of § 122.102(a), § 122.202 bites only on a part
payment.** If nothing was paid by the due date and the tax is not paid on time,
the report could not have been included with a payment on time either, so
§ 122.203 leaves only the § 122.201 penalties. -/
theorem only_201_unless_part_paid (p : Period) (h0 : p.paidByDueDate = 0)
    (hf : failsToPay p = true) : s122_203 p = s122_201 p := by
  have hpos : 0 < unpaid p := by simpa [failsToPay] using hf
  have hnot : onTime p.paymentDay = false := by
    unfold unpaid at hpos
    cases h : onTime p.paymentDay <;> simp_all
  have htax : tax p ≠ 0 := by have := unpaid_le_tax p; omega
  have hfr : failsToReport p = true := by
    unfold failsToReport s122_102a firstPaymentDay
    simp only [htax, h0, Nat.lt_irrefl, ↓reduceIte]
    cases hr : p.reportDay <;> cases hd : p.paymentDay with
    | none => simp [onTime]
    | some d =>
      rw [hd] at hnot
      cases d <;> simp_all [onTime]
  simp [s122_203, hfr, hf]

/-- § 122.203 only takes penalties away: the total is never more than the
§ 122.201 and § 122.202 penalties together. -/
theorem s203_never_adds (p : Period) :
    totalPenalty p ≤ ((s122_201 p ++ s122_202 p).map s122_204).sum := by
  simp only [totalPenalty, penalties, s122_203]
  split
  · simp
  · exact Nat.le_refl _

/-- At most two penalties are ever imposed for a period. This rests on the broad
reading of § 122.203 (`s122_203`); under the narrow one there can be four
(`cap_rests_on_broad_reading`). -/
theorem at_most_two_penalties (p : Period) : (penalties p).length ≤ 2 := by
  simp only [penalties, s122_203, s122_201, s122_202, List.length_map]
  repeat' split
  all_goals simp_all

/-- **The $5 floor binds below a computable tax.** The 5 percent penalty of
§ 122.201(1) is less than $5, so § 122.204 raises it to $5, exactly when the
tax is below $100, i.e. when gross income is below $20,000. -/
theorem floor_binds_iff (p : Period) :
    s122_201_1 p < 5_00 ↔ s122_052 p < 20_000_00 := by
  simp only [s122_201_1, fivePct, tax, s122_051b]
  omega

/-- From $100 of tax up, the penalties total at most 10 percent of the tax.
This rests on the broad reading of § 122.203 (`s122_203`); see
`cap_rests_on_broad_reading`. -/
theorem total_at_most_ten_percent (p : Period) (h : 100_00 ≤ tax p) :
    totalPenalty p ≤ tax p / 10 := by
  have hu := unpaid_le_tax p
  have h1 := s204_cases (fivePct (tax p))
  have h2 := s204_cases (fivePct (unpaid p))
  simp only [totalPenalty, penalties, s122_203, s122_201, s122_202, s122_201_1,
    s122_202_1, fivePct] at *
  repeat' split
  all_goals simp_all
  all_goals omega

/-- In general (broad reading) the total is at most twice the larger of
5 percent of the tax and $5. -/
theorem total_at_most (p : Period) :
    totalPenalty p ≤ 2 * max (fivePct (tax p)) 5_00 := by
  have hu := unpaid_le_tax p
  have h1 := s204_cases (fivePct (tax p))
  have h2 := s204_cases (fivePct (unpaid p))
  simp only [totalPenalty, penalties, s122_203, s122_201, s122_202, s122_201_1,
    s122_202_1, fivePct] at *
  repeat' split
  all_goals simp_all
  all_goals omega

/-- **The 10 percent cap rests on the broad reading of § 122.203.** $10,000 of
tax, $1 of it paid on the due date, the report filed on day 40 and the rest
never paid. Broad reading: § 122.203 applies, two § 122.201 penalties, $1,000.
Narrow reading: § 122.203 does not apply (a report was made, a part was paid),
and both § 122.202 penalties on $9,999 are added: $1,999.90. -/
theorem cap_rests_on_broad_reading :
    let p : Period := { grossReceipts := 2_000_000_00, reportDay := some 40,
                        paymentDay := none, paidByDueDate := 1_00 }
    totalPenalty p = 1_000_00 ∧ totalPenaltyNarrow p = 1_999_90 := by
  decide

/-- **The penalties can exceed 10 percent below $100 of tax.** $4,000 of gross
income gives $20 of tax; a report never made draws two penalties of $1 each,
raised to $5 each by § 122.204: $10, half the tax. -/
theorem floor_can_exceed_ten_percent :
    let p : Period := { grossReceipts := 4_000_00, reportDay := none, paymentDay := none }
    tax p = 20_00 ∧ totalPenalty p = 10_00 := by
  decide

/-- Under the pairing of § 122.102(a), filing on time does not help a utility
that pays late. Two utilities each owe $10,000 and pay it 60 days late; one
filed its report on the due date, the other 10 days late. Neither report was
made with a payment before day 60, so both fall under § 122.203 and owe the two
§ 122.201 penalties, $1,000. -/
theorem filing_early_without_payment_does_not_help :
    totalPenalty { grossReceipts := 2_000_000_00, reportDay := some 0, paymentDay := some 60 }
      = 1_000_00 ∧
    totalPenalty { grossReceipts := 2_000_000_00, reportDay := some 10, paymentDay := some 60 }
      = 1_000_00 := by
  decide

/-- Paying and reporting on time draws no penalty. -/
theorem on_time_no_penalty (r d c : Nat) :
    totalPenalty { grossReceipts := r, deductibleCosts := c, paidByDueDate := d } = 0 := by
  simp [totalPenalty, penalties, s122_203, s122_201, s122_202, failsToReport, failsToPay,
    unpaid, onTime, s122_102a, firstPaymentDay]

/-- A worked consequence of §§ 122.051(a) and 122.204: the tax is imposed "on
each gas utility", so even a utility with no gross income must report, and a
late report draws 5 percent of nothing, which § 122.204 raises to $5. -/
theorem zero_tax_late_report :
    totalPenalty { grossReceipts := 0, reportDay := some 5 } = 5_00 := by
  decide

/-! ### Interest -/

/-- No interest before day 61 after the due date. -/
theorem no_interest_before_day_61 (u d : Nat) (h : d ≤ 61) : s122_205 u d = 0 := by
  simp [s122_205, interestDays, Nat.sub_eq_zero_of_le h]

/-- Paying later never costs less interest. -/
theorem interest_monotone (u d e : Nat) (h : d ≤ e) : s122_205 u d ≤ s122_205 u e := by
  unfold s122_205 interestDays
  apply Nat.div_le_div_right
  apply Nat.mul_le_mul_left
  omega

/-- Interest starts only after the § 122.202(2) additional penalty has
attached: once interest runs, the tax was not paid before the 31st day. -/
theorem interest_after_additional_penalty (p : Period) (h : 0 < interest p) :
    s122_202_2applies p = true := by
  unfold interest at h
  split at h
  · rename_i d hd
    have : 0 < interestDays d := by
      apply Nat.pos_of_ne_zero
      intro h0
      simp [s122_205, h0] at h
    simp only [interestDays] at this
    simp [s122_202_2applies, before31st, hd]
    omega
  · simp at h

/-! ### Worked cases -/

-- $1,000,000 of receipts less $400,000 of gas costs: $3,000 of tax.
example : tax { grossReceipts := 1_000_000_00, deductibleCosts := 400_000_00 } = 3_000_00 := by
  decide
-- Third-quarter 2025 tax is due November 20, 2025; fourth-quarter, February 20, 2026.
example : s122_103 2025 .q3 = date 2025 11 20 := by decide
example : s122_103 2025 .q4 = date 2026 2 20 := by decide
example : (s122_103 2025 .q4).ymd = (2026, 2, 20) := by decide
-- $1,000,000 of receipts, $50,000 of it the § 121.211(g) surcharge: $4,750 of
-- tax for an investor-owned or cooperative distribution system, $5,000 otherwise.
#guard tax { grossReceipts := 1_000_000_00, safetyFeeSurcharge := 50_000_00,
             investorOrCoopDistribution := true } = 4_750_00
#guard tax { grossReceipts := 1_000_000_00, safetyFeeSurcharge := 50_000_00 } = 5_000_00
-- $2,000,000 of receipts, $200,000 of it customer rate relief charges: $9,000.
#guard tax { grossReceipts := 2_000_000_00, rateReliefCharges := 200_000_00 } = 9_000_00
-- Fourth-quarter 2026 tax: February 20, 2027 is a Saturday, so report and payment on
-- Monday the 22nd are on time.
#guard dueDateOn noHolidays 2026 .q4 = date 2027 2 22
#guard daysAfterDueOn noHolidays 2026 .q4 (date 2027 2 22) = 0
#guard totalPenalty
  { grossReceipts := 600_000_00,
    reportDay := some (daysAfterDueOn noHolidays 2026 .q4 (date 2027 2 22)),
    paymentDay := some (daysAfterDueOn noHolidays 2026 .q4 (date 2027 2 22)) } = 0
-- The 30th day after November 20, 2025 is Saturday, December 20: payment on Monday
-- the 22nd is still before the 31st day, $100; on Tuesday the 23rd it is not.
#guard daysAfterDueOn noHolidays 2025 .q3 (date 2025 12 22) = 30
#guard daysAfterDueOn noHolidays 2025 .q3 (date 2025 12 23) = 33
#guard totalPenalty
  { grossReceipts := 600_000_00, paidByDueDate := 1_000_00,
    paymentDay := some (daysAfterDueOn noHolidays 2025 .q3 (date 2025 12 22)) } = 100_00
-- $10,000 of tax, nothing yet filed or paid. On day 10 (`some 10`) only the first
-- § 122.201 penalty has accrued, $500; `none`, never made, gives both, $1,000.
#guard totalPenalty
  { grossReceipts := 2_000_000_00, reportDay := some 10, paymentDay := some 10 } = 500_00
#guard totalPenalty
  { grossReceipts := 2_000_000_00, reportDay := none, paymentDay := none } = 1_000_00
-- Calendar counts, the day as written: December 20, 2025 is 30 days after the due
-- date and December 21 is 31 (both a weekend: see `daysAfterDueOn` above).
example : daysAfterDue 2025 .q3 (date 2025 12 20) = 30 ∧
    daysAfterDue 2025 .q3 (date 2025 12 21) = 31 ∧
    daysAfterDue 2025 .q3 (date 2025 11 14) = 0 := by decide
-- $3,000 of tax, $1,000 paid with the report on time, the rest 30 days late:
-- 5 percent of $2,000, $100.
example :
    let p : Period := { grossReceipts := 600_000_00, paymentDay := some 30, paidByDueDate := 1_000_00 }
    totalPenalty p = 100_00 := by decide
-- One day more: the additional penalty, $200 in all.
example :
    let p : Period := { grossReceipts := 600_000_00, paymentDay := some 31, paidByDueDate := 1_000_00 }
    totalPenalty p = 200_00 := by decide
-- $3,000 of tax, nothing paid on time, paid with the report on day 30:
-- § 122.203 leaves § 122.201(1) only, 5 percent of $3,000.
example :
    let p : Period := { grossReceipts := 600_000_00, reportDay := some 30, paymentDay := some 30 }
    totalPenalty p = 150_00 := by decide
-- $10,000 of tax, nothing paid on time, paid on day 426: 365 days of interest
-- at 12 percent, $1,200.
example :
    let p : Period := { grossReceipts := 2_000_000_00, reportDay := some 426, paymentDay := some 426 }
    interest p = 1_200_00 := by decide

namespace CaseLaw

/-- `s122_052`, hence `tax` and everything computed from it. -/
def costsAboveReceipts : OpenQuestion where
  sections := [(.UT, "122.052"), (.UT, "122.001")]
  question := "When a gas utility's § 122.052 costs exceed its gross receipts for a quarter, \
    is its gross income zero, or may the excess be carried to another quarter?"
  assumed := "Gross income is zero and nothing carries over (`s122_052`)."

/-- `s122_051b` and `fivePct`, hence every tax and penalty amount. -/
def roundingToCent : OpenQuestion where
  sections := [(.UT, "122.051"), (.UT, "122.201"), (.UT, "122.202")]
  question := "How are fractions of a cent in the § 122.051(b) tax and the five percent \
    penalties of §§ 122.201 and 122.202 rounded?"
  assumed := "Down to the cent, for the tax (`s122_051b`) and the penalties (`fivePct`)."

/-- `s122_102a`, hence `failsToReport`, `only_201_unless_part_paid`,
`filing_early_without_payment_does_not_help`. -/
def reportNeedsPayment : OpenQuestion where
  sections := [(.UT, "122.102"), (.UT, "122.201")]
  question := "Under § 122.102(a) ('shall include with the tax payment a report'), is a report \
    filed on time without any payment a report made 'as required by' § 122.102 for § 122.201?"
  assumed := "No: the report counts as made on the later of its filing day and the first day \
    any payment was made (a part payment by the due date counts as day 0); when the tax is \
    zero the report stands alone (`s122_102a`)."

/-- `s122_203`, hence `at_most_two_penalties`, `total_at_most_ten_percent`, `total_at_most`. -/
def broadReading203 : OpenQuestion where
  sections := [(.UT, "122.203"), (.UT, "122.201")]
  question := "Does § 122.203 ('fails to make the report and to pay the tax') reach a report \
    made late and a tax paid late or in part, or only a report never made and a tax never paid?"
  assumed := "The broad reading: any failure to report on time together with any failure to \
    pay on time (`s122_203`); the narrow reading is kept only for comparison (`s122_203narrow`)."

/-- `unpaid`, hence `s122_202_1` and `interest`. -/
def dueAndUnpaidWhen : OpenQuestion where
  sections := [(.UT, "122.202"), (.UT, "122.205")]
  question := "Is 'the amount of the tax due and unpaid' (§ 122.202) and the amount drawing \
    § 122.205 interest measured at the due date, or as later part payments reduce it?"
  assumed := "Measured at the due date: the tax less what was paid by then (`unpaid`)."

/-- `interestDays`, hence `no_interest_before_day_61` and `interest_after_additional_penalty`. -/
def delinquencyStart : OpenQuestion where
  sections := [(.UT, "122.205")]
  question := "On what day does a tax 'become delinquent' for § 122.205, and so on which day \
    does interest begin 'on the 60th day after' it?"
  assumed := "Delinquent on the day after the due date, so interest runs from day 61 after the \
    due date to the day paid, excluding the day paid (`interestDays`)."

/-- `s122_205`, hence `interest` and the interest worked case. -/
def interestMethod : OpenQuestion where
  sections := [(.UT, "122.205")]
  question := "Is the § 122.205 interest at '12 percent a year' simple or compound, on what \
    day-count basis, and does it run on penalties as well as on the tax?"
  assumed := "Simple interest on a 365-day year, rounded down to the cent, on the tax only, \
    not on penalties (`s122_205`)."

/-- `s104_375b`, hence `tax` and everything computed from it. -/
def rateReliefAndGasUtilityTax : OpenQuestion where
  sections := [(.UT, "104.375"), (.UT, "122.051")]
  question := "Is the Chapter 122 gas utility tax one of the 'utility gross receipts taxes and \
    assessments' from which § 104.375(b) exempts a gas utility's receipt of customer rate \
    relief charges?"
  assumed := "Yes: the charges are left out of gross receipts (`s104_375b`)."

/-- `dueDateOn`, `lastDayBefore31stOn`, `daysAfterDueOn`. -/
def dueOnAWeekend : OpenQuestion where
  sections := [(.UT, "122.103"), (.UT, "122.201"), (.UT, "122.202"), (.GV, "311.014")]
  question := "When the 20th, or the 30th day after the date required, is a weekend or \
    holiday, does Gov't Code § 311.014(b) extend it, and do the §§ 122.201(2) and 122.202(2) \
    days run from the extended due date or from the 20th?"
  assumed := "Both are extended, and the 30 days run from the extended due date \
    (`daysAfterDueOn`). The case law has not been searched for this."

theorem rateReliefAndGasUtilityTax_settled : Settled rateReliefAndGasUtilityTax := sorry
theorem dueOnAWeekend_settled : Settled dueOnAWeekend := sorry
theorem costsAboveReceipts_settled : Settled costsAboveReceipts := sorry
theorem roundingToCent_settled : Settled roundingToCent := sorry
theorem reportNeedsPayment_settled : Settled reportNeedsPayment := sorry
theorem broadReading203_settled : Settled broadReading203 := sorry
theorem dueAndUnpaidWhen_settled : Settled dueAndUnpaidWhen := sorry
theorem delinquencyStart_settled : Settled delinquencyStart := sorry
theorem interestMethod_settled : Settled interestMethod := sorry

end CaseLaw

end TxLaw.Rules.UT.GasUtilityTaxPenalties
