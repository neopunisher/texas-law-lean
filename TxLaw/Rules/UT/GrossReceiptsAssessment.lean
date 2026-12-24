import TxLaw.Rules.Core

/-!
# Utilities Code §§ 16.001–16.003: the PUC gross receipts assessment

Written from the official text as downloaded (current through 2025). Sections
read: §§ 16.001, 16.002, 16.003, 16.004; and, for who is a "public utility" in
§ 16.002(b), § 11.003 (definitions), § 11.004 (the meaning of "public utility"
in Subtitle A, which contains chapter 16), § 31.002(6) (electric utility, which
excludes electric cooperatives and retail electric providers) and § 51.002(8)
(public utility in telecommunications: a dominant carrier); and, for a due date
on a weekend or holiday, § 1.002 and Gov't Code § 311.014(b).

Modelled:
* who is assessed (§ 16.001(a)) and the amount, one-sixth of one percent of
  gross receipts from rates charged to the ultimate consumer in Texas, that is
  receipts / 600 (§ 16.001(b));
* who may collect the fee as a separate bill item (§ 16.001(c));
* the due date, August 15, and the quarterly option, August 15, November 15,
  February 15 and May 15 (§ 16.002), as days counted from August 15;
* the extension of a due date past a weekend or legal holiday (Gov't Code
  § 311.014(b)), applied by `dueOn` and `daysLateOn`; `s002a` and `s002bDue`
  keep the day § 16.002 names, and which days are holidays is a fact;
* the late fee of 10 percent of the amount due (§ 16.003(a)) and interest at
  12 percent a year on assessment plus penalty once the assessment is
  delinquent for more than 30 days (§ 16.003(b)).

Money is in cents (`100_00` is $100). Time is in whole days: lateness is the
number of days after the last timely day (`daysLateOn`), so 0 means paid on or
before it.

Six things the text leaves open are chosen, marked "**A choice:**", and listed
as questions for case law at the end: rounding to whole cents
(`rounding_can_differ`); whether a retail electric provider, electric
cooperative or assessed interexchange carrier that is not a public utility may
pay quarterly (`covered_but_not_quarterly`); how large each quarterly payment
is; whether interest runs from the due date or only from day 31
(`interest_readings_differ`); how the annual rate is applied
(`interest_method_can_differ`); and whether § 311.014(b) extends the dates
§ 16.002 names (`dueOn`).

Not modelled: which twelve months of receipts an assessment covers (the text
does not say); what counts as gross receipts "from rates"; collection by the
comptroller (§ 16.004, cited only); partial payments; Subchapters B and C of
chapter 16.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.UT.GrossReceiptsAssessment

/-! ## 1. Types -/

/-- The three kinds of payer § 16.001(a) names, and everything else. -/
inductive Kind where
  /-- "Public utility" as § 11.004 defines it for Subtitle A: an electric
  utility (§ 31.002(6)) or a telecommunications public utility (§ 51.002(8)). -/
  | publicUtility
  /-- § 31.002(17); excluded from "electric utility" by § 31.002(6)(H). -/
  | retailElectricProvider
  /-- § 11.003(9); excluded from "electric utility" by § 31.002(6)(G). -/
  | electricCooperative
  /-- None of the three. -/
  | other
  deriving DecidableEq, Repr

/-- What § 16.001 asks about the payer. -/
structure Entity where
  /-- § 16.001(a): which of the named kinds, if any. -/
  kind : Kind
  /-- § 16.001(a) "including each interexchange telecommunications carrier";
  § 16.001(c). Independent of `kind`: a carrier may or may not also be a
  public utility. -/
  interexchangeCarrier : Bool := false
  /-- § 16.001(a) "within the jurisdiction of the commission". -/
  withinJurisdiction : Bool := true
  /-- § 16.001(a) "that serves the ultimate consumer". -/
  servesUltimateConsumer : Bool := true
  /-- § 16.001(c) "does not provide local exchange telephone service". -/
  providesLocalExchange : Bool := false
  /-- § 16.001(b): "gross receipts from rates charged to the ultimate consumer
  in this state", in cents. -/
  receipts : Nat := 0
  deriving DecidableEq, Repr

/-- The four quarterly due dates of § 16.002(b), in the order the text gives them. -/
inductive Installment where
  | aug | nov | feb | may
  deriving DecidableEq, Repr

/-- § 16.002: pay once on August 15, or quarterly. -/
inductive Plan where
  | annual | quarterly
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 16.001(a): "an assessment is imposed on each public utility, retail
electric provider, and electric cooperative within the jurisdiction of the
commission that serves the ultimate consumer, including each interexchange
telecommunications carrier". -/
def s001a (e : Entity) : Bool :=
  (e.kind != .other || e.interexchangeCarrier) && e.withinJurisdiction && e.servesUltimateConsumer

/-- § 16.001(b): "one-sixth of one percent of ... gross receipts": 1/6 × 1/100
= 1/600. **A choice:** the text gives an exact fraction; to land on whole
cents this rounds down. See `s001bUp` and `rounding_can_differ`. -/
def s001b (receipts : Nat) : Nat := receipts / 600

/-- The other rounding of § 16.001(b): up to the next whole cent. -/
def s001bUp (receipts : Nat) : Nat := (receipts + 599) / 600

/-- The assessment on an entity: (b)'s amount if (a) imposes one, else nothing. -/
def assessment (e : Entity) : Nat := if s001a e then s001b e.receipts else 0

/-- § 16.001(c): "An interexchange telecommunications carrier that does not
provide local exchange telephone service may collect the fee ... as an
additional item separately stated on the customer bill". The fee must be one
"imposed under this section", so (a) must reach the carrier. -/
def s001c (e : Entity) : Bool :=
  e.interexchangeCarrier && !e.providesLocalExchange && s001a e

/-! ### Dates

`year` is the year of the August 15 due date; the February and May payments fall
in the next one. The late-payment definitions below take a number of days late,
`daysLateOn` the due date and the day of payment. -/

/-- The calendar month of each quarterly date in § 16.002(b). -/
def Installment.month : Installment → Nat
  | .aug => 8 | .nov => 11 | .feb => 2 | .may => 5

/-- § 16.002(a): "The assessment is due August 15." -/
def s002a (year : Nat) : Day := date year 8 15

/-- § 16.002(b): quarterly payments "due August 15, November 15, February 15,
and May 15". -/
def s002bDue (year : Nat) (q : Installment) : Day :=
  date (if q.month < 8 then year + 1 else year) q.month 15

/-- § 16.002(b): "A public utility may instead make quarterly payments".
**A choice:** read literally. § 16.001 names "public utility, retail electric
provider, and electric cooperative" when it means all three, § 11.004 gives
"public utility" a meaning in Subtitle A, and § 31.002(6)(G)–(H) leave
cooperatives and retail electric providers out of it; so only a public utility
may pay quarterly. The same literal reading also shuts out an assessed
interexchange carrier that is not a certificated local exchange company:
§ 16.001(a) assesses it ("including each interexchange telecommunications
carrier"), but § 51.002(2)(B) says such a carrier is not a "dominant carrier"
for interexchange services, and § 51.002(8) makes only a dominant carrier a
telecommunications "public utility". Against the literal reading there is
only the heading of § 16.001 ("Assessment on Public Utilities"), which uses
the phrase for all payers. See `covered_but_not_quarterly` and the examples
after it. -/
def s002b (e : Entity) : Bool := e.kind == .publicUtility

/-- Gov't Code § 311.014(b), applied by Util. Code § 1.002: "If the last day of
any period is a Saturday, Sunday, or legal holiday, the period is extended to
include the next day that is not a Saturday, Sunday, or legal holiday." The last
day a payment due on `due` is timely. **A choice:** a date § 16.002 names is
treated as the last day of a period to pay; see `CaseLaw.dueDateOnAWeekend`. -/
def dueOn (holiday : Holidays) (due : Day) : Day :=
  due.rollPast fun d => isWeekend d || holiday d

/-- The days late of a payment made on `paid` against the date `due` that
§ 16.002 names: counted from `dueOn`. -/
def daysLateOn (holiday : Holidays) (due paid : Day) : Nat := daysBetween (dueOn holiday due) paid

/-- May `e` pay under plan `p`? Annual is always allowed; quarterly under (b). -/
def planAllowed (e : Entity) : Plan → Bool
  | .annual => true
  | .quarterly => s002b e

/-- The amount of each quarterly payment. **A choice:** § 16.002(b) does not
say. This takes one fourth of the assessment, rounded down, for the first three
and puts the remainder in the last, so the four add up to the assessment. -/
def installment (a : Nat) : Installment → Nat
  | .aug | .nov | .feb => a / 4
  | .may => a - 3 * (a / 4)

/-! ### Late payment -/

/-- § 16.003(a): "An additional fee equal to 10 percent of the amount due shall
be assessed for any late payment". A payment is late if made any day after its
due date. **A choice:** rounded down to a whole cent; and for a quarterly payer
"the amount due" is the late installment, so each late installment carries its
own fee. -/
def s003a (amountDue daysLate : Nat) : Nat :=
  if 0 < daysLate then amountDue / 10 else 0

/-- Simple interest at 12 percent a year on `base` for `days` days. **A
choice:** § 16.003(b) says "an annual rate of 12 percent" and no more; this
reads it as simple interest on a 365-day year, rounded down to a cent. See
`interestOn360`, `interestCompoundYearly` and `interest_method_can_differ`. -/
def interestOn (base days : Nat) : Nat := base * 12 * days / 36500

/-- Another reading of "an annual rate of 12 percent": simple interest on a
360-day year. -/
def interestOn360 (base days : Nat) : Nat := base * 12 * days / 36000

/-- Another reading: 12 percent compounded once a year, for whole years. -/
def interestCompoundYearly (base : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 =>
    let prior := interestCompoundYearly base n
    prior + (base + prior) * 12 / 100

/-- § 16.003(b): "An assessment delinquent for more than 30 days accrues
interest at an annual rate of 12 percent on the amount of the assessment and
penalty due." **A choice:** interest accrues only while the assessment is
delinquent for more than 30 days, that is from day 31, for `daysLate - 30`
days. The text does not say from when; see `s003bFromDue`. **A choice:** Gov't
Code § 311.014(b) is applied to the due date (`dueOn`) but not again to the 30
days: a 30th day that is a weekend or holiday is not carried forward; see
`CaseLaw.interestStart`. -/
def s003b (amountDue daysLate : Nat) : Nat :=
  if 30 < daysLate then interestOn (amountDue + s003a amountDue daysLate) (daysLate - 30) else 0

/-- The other reading of § 16.003(b): once more than 30 days delinquent, the
assessment carries interest for the whole time since the due date. -/
def s003bFromDue (amountDue daysLate : Nat) : Nat :=
  if 30 < daysLate then interestOn (amountDue + s003a amountDue daysLate) daysLate else 0

/-- What one payment comes to: the amount due, the fee, and interest. -/
def owed (amountDue daysLate : Nat) : Nat :=
  amountDue + s003a amountDue daysLate + s003b amountDue daysLate

/-- Total paid under a plan, given how many days late each payment is. Under
the annual plan only the August payment counts. -/
def owedOnPlan (a : Nat) (late : Installment → Nat) : Plan → Nat
  | .annual => owed a (late .aug)
  | .quarterly =>
      owed (installment a .aug) (late .aug) + owed (installment a .nov) (late .nov)
        + owed (installment a .feb) (late .feb) + owed (installment a .may) (late .may)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.UT, "16.001"), (.UT, "16.002"), (.UT, "16.003"), (.UT, "16.004"),
   (.UT, "11.003"), (.UT, "11.004"), (.UT, "31.002"), (.UT, "51.002"),
   (.UT, "1.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The assessment -/

/-- More receipts never mean a smaller assessment. -/
theorem assessment_monotone (r s : Nat) (h : r ≤ s) : s001b r ≤ s001b s :=
  Nat.div_le_div_right h

/-- The rounded-down assessment is within a cent of one-sixth of one percent:
600 times it is at most the receipts, and 600 times one cent more exceeds them. -/
theorem assessment_is_one_six_hundredth (r : Nat) :
    600 * s001b r ≤ r ∧ r < 600 * (s001b r + 1) := by
  simp only [s001b]; omega

/-- Rounding up and rounding down agree exactly when the receipts are a
multiple of $6, and otherwise differ by one cent. -/
theorem rounding_gap (r : Nat) :
    s001bUp r = s001b r + (if r % 600 = 0 then 0 else 1) := by
  simp only [s001bUp, s001b]; split <;> omega

/-- **The text does not say how to round.** $1 of receipts gives one-sixth of a
cent: 0 rounded down, 1 cent rounded up. -/
theorem rounding_can_differ : ∃ r, s001b r ≠ s001bUp r := ⟨1_00, by decide⟩

/-- A seller not named in § 16.001(a), and not an interexchange carrier, owes
nothing whatever its receipts. -/
theorem other_pays_nothing (e : Entity) (h1 : e.kind = .other) (h2 : e.interexchangeCarrier = false) :
    assessment e = 0 := by
  simp [assessment, s001a, h1, h2]

/-- Only an assessed carrier may pass the fee through under (c), and never one
that provides local exchange service. -/
theorem pass_through_only_for_assessed_ixc (e : Entity) (h : s001c e = true) :
    s001a e = true ∧ e.interexchangeCarrier = true ∧ e.providesLocalExchange = false := by
  simp only [s001c, Bool.and_eq_true, Bool.not_eq_true'] at h
  exact ⟨h.2, h.1.1, h.1.2⟩

/-! ### Who may pay quarterly -/

/-- **The quarterly option is narrower than the assessment.** An electric
cooperative is assessed under § 16.001(a), but § 16.002(b), read literally,
lets only a "public utility" pay quarterly, and § 31.002(6)(G) keeps
cooperatives out of that term. -/
theorem covered_but_not_quarterly :
    ∃ e : Entity, s001a e = true ∧ planAllowed e .quarterly = false :=
  ⟨{ kind := .electricCooperative }, by decide⟩

/-- Everyone the quarterly option reaches is assessed (when within the
commission's jurisdiction and serving the ultimate consumer). -/
theorem quarterly_within_assessed (e : Entity) (h : planAllowed e .quarterly = true)
    (hj : e.withinJurisdiction = true) (hu : e.servesUltimateConsumer = true) :
    s001a e = true := by
  simp only [planAllowed, s002b, beq_iff_eq] at h
  simp [s001a, h, hj, hu]

/-! ### Dates -/

/-- The numbers of the four quarterly dates, from March 1 of `year`. -/
theorem due_n (year : Nat) :
    (s002bDue year .aug).n = Date.marchFirst year + 167 ∧
    (s002bDue year .nov).n = Date.marchFirst year + 259 ∧
    (s002bDue year .feb).n = Date.marchFirst year + 351 ∧
    (s002bDue year .may).n = Date.marchFirst (year + 1) + 75 := by
  simp [s002bDue, Installment.month, Date.date_n, Date.marchFirst]

/-- The quarterly dates, as day counts from August 15: 0, 92, 184 and 273 (274
when the February between has 29 days). -/
theorem quarterly_days (year : Nat) :
    daysBetween (s002a year) (s002bDue year .aug) = 0 ∧
    daysBetween (s002a year) (s002bDue year .nov) = 92 ∧
    daysBetween (s002a year) (s002bDue year .feb) = 184 ∧
    daysBetween (s002a year) (s002bDue year .may) =
      (if isLeapYear (year + 1) then 274 else 273) := by
  obtain ⟨ha, hn, hf, hm⟩ := due_n year
  have hs := Date.marchFirst_step year
  have h2 : daysInMonth (year + 1) 2 = if isLeapYear (year + 1) then 29 else 28 := rfl
  have h0 : s002a year = s002bDue year .aug := rfl
  simp only [daysBetween, h0]
  split at h2 <;> simp_all <;> omega

/-- The first quarterly payment is due the same day as the annual one: the
option spreads the last three quarters, not the first. -/
theorem first_installment_on_annual_date (year : Nat) : s002bDue year .aug = s002a year := rfl

/-- The quarterly dates come in the order the text lists them, and all fall
before the next August 15. -/
theorem quarterly_in_order (year : Nat) :
    s002bDue year .aug < s002bDue year .nov ∧ s002bDue year .nov < s002bDue year .feb ∧
    s002bDue year .feb < s002bDue year .may ∧ s002bDue year .may < s002a (year + 1) := by
  obtain ⟨ha, hn, hf, hm⟩ := due_n year
  have ha' := (due_n (year + 1)).1
  have hs := Date.marchFirst_step year
  rw [← first_installment_on_annual_date]
  simp only [Day.lt_def]
  omega

/-- "Quarterly" is not equal spacing: 92, 92, then 89 or 90 days. -/
theorem quarters_unequal (year : Nat) :
    daysBetween (s002bDue year .aug) (s002bDue year .nov) = 92 ∧
    daysBetween (s002bDue year .nov) (s002bDue year .feb) = 92 ∧
    daysBetween (s002bDue year .feb) (s002bDue year .may) =
      (if isLeapYear (year + 1) then 90 else 89) := by
  obtain ⟨ha, hn, hf, hm⟩ := due_n year
  have hs := Date.marchFirst_step year
  have h2 : daysInMonth (year + 1) 2 = if isLeapYear (year + 1) then 29 else 28 := rfl
  simp only [daysBetween]
  split at h2 <;> simp_all <;> omega

/-- The extension of § 311.014(b) never makes a payment later than counting from
the day § 16.002 names would. -/
theorem daysLateOn_le (holiday : Holidays) (due paid : Day) :
    daysLateOn holiday due paid ≤ daysBetween due paid := by
  have h : due.n ≤ (dueOn holiday due).n := LawCore.Day.le_rollPast _ _ _
  unfold daysLateOn daysBetween
  omega

/-! ### Quarterly amounts -/

/-- A check on the encoding, not a finding about the text: under the split
chosen in `installment`, the four quarterly payments add up to the annual
assessment exactly. (That § 16.002(b) is silent on installment size is a
recorded choice, `CaseLaw.quarterlyAmounts`, not something this proves.) -/
theorem installments_sum (a : Nat) :
    installment a .aug + installment a .nov + installment a .feb + installment a .may = a := by
  simp only [installment]; omega

/-- The last payment carries the remainder: at most 3 cents more than the others. -/
theorem last_installment_carries_remainder (a : Nat) :
    installment a .aug ≤ installment a .may ∧ installment a .may ≤ installment a .aug + 3 := by
  simp only [installment]; omega

/-- Paying everything on time costs exactly the assessment, under either plan. -/
theorem on_time_costs_assessment (a : Nat) (p : Plan) :
    owedOnPlan a (fun _ => 0) p = a := by
  cases p <;> simp [owedOnPlan, owed, s003a, s003b, installment] <;> omega

/-! ### Late fee and interest -/

/-- No fee and no interest for a payment made on or before its due date. -/
theorem on_time_owes_nothing_more (a : Nat) : owed a 0 = a := by
  simp [owed, s003a, s003b]

/-- One day late costs the full 10 percent: the fee does not grow with time. -/
theorem fee_flat_once_late (a d : Nat) (h : 0 < d) : s003a a d = a / 10 := by
  simp [s003a, h]

/-- No interest through day 30, under either reading. -/
theorem no_interest_through_day_30 (a d : Nat) (h : d ≤ 30) :
    s003b a d = 0 ∧ s003bFromDue a d = 0 := by
  have : ¬ 30 < d := by omega
  simp [s003b, s003bFromDue, this]

/-- Interest starts on day 31: on an amount of $100 or more, one day of
interest is already at least a cent. -/
theorem interest_starts_day_31 (a : Nat) (h : 100_00 ≤ a) : 0 < s003b a 31 := by
  simp only [s003b, s003a, interestOn]
  simp only [show (30 : Nat) < 31 from by omega, show (0 : Nat) < 31 from by omega, ite_true]
  apply Nat.div_pos _ (by decide)
  omega

/-- Interest on assessment plus penalty is never less than interest on the
assessment alone for the same days. (A lower bound only: it would hold with
equality if the penalty were left out; `penalty_bears_interest` is the strict
statement.) -/
theorem interest_at_least_on_assessment (a d : Nat) (h : 30 < d) :
    interestOn a (d - 30) ≤ s003b a d := by
  simp only [s003b, h, ite_true, interestOn]
  exact Nat.div_le_div_right
    (Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ (Nat.le_add_right _ _)))

/-- **Interest is charged on the penalty too.** On an assessment of $100 or
more, from day 34 on, interest on "the amount of the assessment and penalty"
is strictly more than interest on the assessment alone: the penalty adds at
least $10 of base for at least 4 days, which is more than a cent. -/
theorem penalty_bears_interest (a d : Nat) (ha : 100_00 ≤ a) (hd : 34 ≤ d) :
    interestOn a (d - 30) < s003b a d := by
  have h30 : 30 < d := by omega
  have h0 : 0 < d := by omega
  simp only [s003b, s003a, interestOn, h30, h0, ite_true]
  rw [Nat.add_mul, Nat.add_mul]
  have hy : 1000 * 12 * 4 ≤ a / 10 * 12 * (d - 30) :=
    Nat.mul_le_mul (Nat.mul_le_mul_right _ (by omega)) (by omega)
  generalize a * 12 * (d - 30) = x at *
  generalize a / 10 * 12 * (d - 30) = y at *
  omega

/-- And by how much: $10,000 a year past day 30 bears $1,320 of
interest on assessment plus fee, not $1,200 on the assessment alone. -/
theorem penalty_interest_example :
    s003b 10_000_00 395 = 1_320_00 ∧ interestOn 10_000_00 365 = 1_200_00 := by
  constructor <;> rfl

/-- Interest never falls as the payment gets later. -/
theorem interest_monotone (a d d' : Nat) (h : d ≤ d') : s003b a d ≤ s003b a d' := by
  unfold s003b
  by_cases h1 : 30 < d
  · have h2 : 30 < d' := by omega
    simp only [h1, h2, ite_true, s003a, interestOn,
      show 0 < d from by omega, show 0 < d' from by omega]
    exact Nat.div_le_div_right (Nat.mul_le_mul_left _ (by omega))
  · simp [h1]

/-- **The text does not say from when interest runs.** Forty days late on
$10,000: interest from day 31 is 10 days' worth ($36.16); interest from the due
date is 40 days' worth ($144.65). -/
theorem interest_readings_differ :
    s003b 10_000_00 40 = 36_16 ∧ s003bFromDue 10_000_00 40 = 144_65 := by
  constructor <;> rfl

/-- **The text does not say how the annual rate is applied.** On $10,000:
a year (365 days) of simple interest is $1,200 on a 365-day year but $1,216.66
on a 360-day year; two years is $2,400 simple but $2,544 compounded yearly. -/
theorem interest_method_can_differ :
    interestOn 10_000_00 365 = 1_200_00 ∧ interestOn360 10_000_00 365 = 1_216_66 ∧
    interestOn 10_000_00 730 = 2_400_00 ∧ interestCompoundYearly 10_000_00 2 = 2_544_00 := by
  refine ⟨rfl, rfl, rfl, rfl⟩

/-- The from-due-date reading never gives less. -/
theorem from_due_never_less (a d : Nat) : s003b a d ≤ s003bFromDue a d := by
  unfold s003b s003bFromDue
  split
  · exact Nat.div_le_div_right (Nat.mul_le_mul_left _ (Nat.sub_le _ _))
  · exact Nat.le_refl _

/-- Splitting into quarterly payments never raises the total late fee: if all
four are late, their fees add up to no more than the fee on the whole. -/
theorem quarterly_fee_le_annual (a d : Nat) (h : 0 < d) :
    s003a (installment a .aug) d + s003a (installment a .nov) d + s003a (installment a .feb) d
      + s003a (installment a .may) d ≤ s003a a d := by
  simp only [s003a, h, ite_true, installment]
  omega

/-! ### Worked cases -/

-- $12,000,000 of receipts: a $20,000 assessment.
example : assessment { kind := .publicUtility, receipts := 12_000_000_00 } = 20_000_00 := by rfl
-- Paid 30 days late: the 10% fee, no interest yet.
example : owed 20_000_00 30 = 22_000_00 := by rfl
-- Paid 395 days late: fee $2,000, plus a year's interest on $22,000.
example : owed 20_000_00 395 = 24_640_00 := by rfl
-- A quarterly payer of $20,000 pays $5,000 on each date.
example : installment 20_000_00 .feb = 5_000_00 ∧ installment 20_000_00 .may = 5_000_00 := by
  constructor <;> rfl
-- August 15, 2026 is a Saturday: payment on Monday the 17th is on time.
example : daysLateOn noHolidays (s002a 2026) (date 2026 8 17) = 0 ∧
    owed 20_000_00 (daysLateOn noHolidays (s002a 2026) (date 2026 8 17)) = 20_000_00 ∧
    daysLateOn noHolidays (s002a 2026) (date 2026 8 18) = 1 := by decide
-- February 15, 2026 is a Sunday and the 16th is Presidents' Day, so the installment
-- is timely on Tuesday the 17th. Paid March 20, 33 days after the day named, it is 31
-- days late; paid March 19 it is 30 days late and bears the fee but no interest.
example : daysBetween (s002bDue 2025 .feb) (date 2026 3 20) = 33 ∧
    daysLateOn (· == date 2026 2 16) (s002bDue 2025 .feb) (date 2026 3 20) = 31 ∧
    daysLateOn (· == date 2026 2 16) (s002bDue 2025 .feb) (date 2026 3 19) = 30 ∧
    owed 5_000_00 (daysLateOn (· == date 2026 2 16) (s002bDue 2025 .feb) (date 2026 3 19))
      = 5_500_00 := by decide
-- The 30th day after May 15, 2026 is Sunday June 14. It is not carried forward, so
-- payment on Monday the 15th is 31 days late and bears one day of interest.
example : daysLateOn noHolidays (s002bDue 2025 .may) (date 2026 6 15) = 31 ∧
    owed 5_000_00 (daysLateOn noHolidays (s002bDue 2025 .may) (date 2026 6 15))
      = 5_501_80 := by decide
-- An electric cooperative must pay annually under the literal reading.
example : planAllowed { kind := .electricCooperative } .quarterly = false := by decide
-- A long-distance carrier with no local exchange service may bill the fee separately.
example : s001c { kind := .other, interexchangeCarrier := true } = true := by decide
-- The same carrier is assessed but, not being a dominant carrier (§ 51.002(2)(B), (8)),
-- may not pay quarterly under the literal reading of § 16.002(b).
example : s001a { kind := .other, interexchangeCarrier := true } = true ∧
    planAllowed { kind := .other, interexchangeCarrier := true } .quarterly = false := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `s001b`, `s003a`, `interestOn`, and every worked amount (`rounding_can_differ`). -/
def rounding : OpenQuestion where
  sections := [(.UT, "16.001"), (.UT, "16.003")]
  question := "§ 16.001(b) sets the assessment at one-sixth of one percent of gross receipts, \
    and § 16.003 sets a fee of 10 percent and interest at 12 percent a year. How are fractions \
    of a cent rounded?"
  assumed := "Each is rounded down to a whole cent (`s001b`, `s003a`, `interestOn`)."

/-- `s002b`, `planAllowed`, `covered_but_not_quarterly`. -/
def whoMayPayQuarterly : OpenQuestion where
  sections := [(.UT, "16.002"), (.UT, "16.001"), (.UT, "11.004"), (.UT, "31.002"),
    (.UT, "51.002")]
  question := "§ 16.002(b) lets 'a public utility' pay quarterly. May a retail electric provider \
    or electric cooperative, both assessed under § 16.001(a) but excluded from 'electric \
    utility' by § 31.002(6)(G)-(H), also pay quarterly? May an interexchange carrier that is \
    not a certificated local exchange company, assessed under § 16.001(a) but not a \
    'dominant carrier' (§ 51.002(2)(B)) and so not a 'public utility' (§ 51.002(8))?"
  assumed := "No for all three: only a public utility as § 11.004 defines it (`s002b`); \
    an entity with kind := .other and interexchangeCarrier := true is assessed but \
    `planAllowed` refuses it the quarterly plan."

/-- `installment`, `installments_sum`, `owedOnPlan`, `quarterly_fee_le_annual`. -/
def quarterlyAmounts : OpenQuestion where
  sections := [(.UT, "16.002"), (.UT, "16.003")]
  question := "§ 16.002(b) allows 'quarterly payments' but does not say how much each must be, \
    nor whether § 16.003 reckons the fee and interest on each late installment separately."
  assumed := "One fourth each, rounded down, with the remainder in the May payment \
    (`installment`); the fee and interest run on each late installment (`owedOnPlan`)."

/-- `s003b`, `interest_readings_differ`. -/
def interestStart : OpenQuestion where
  sections := [(.UT, "16.003"), (.UT, "1.002"), (.GV, "311.014")]
  question := "Under § 16.003(b), once an assessment is delinquent for more than 30 days, does \
    interest run from the due date or only from the 31st day? If the 30th day is a Saturday, \
    Sunday or legal holiday, does Gov't Code § 311.014(b) carry it to the next business day?"
  assumed := "Only from the 31st day, for daysLate - 30 days (`s003b`), not from the due date \
    (`s003bFromDue`); the 30th day is not carried forward."

/-- `interestOn`, `s003b`, `interest_method_can_differ`. -/
def interestMethod : OpenQuestion where
  sections := [(.UT, "16.003")]
  question := "§ 16.003(b) gives 'an annual rate of 12 percent'. Is that simple interest, and on \
    what day count?"
  assumed := "Simple interest on a 365-day year (`interestOn`)."

/-- `dueOn`, `daysLateOn`. -/
def dueDateOnAWeekend : OpenQuestion where
  sections := [(.UT, "16.002"), (.UT, "1.002"), (.GV, "311.014")]
  question := "§ 16.002 says the assessment is due on a named date. If that date is a Saturday, \
    Sunday or legal holiday, does Gov't Code § 311.014(b) make payment on the next business day \
    timely, with no fee under § 16.003?"
  assumed := "Yes: lateness is counted from the next business day (`dueOn`, `daysLateOn`)."

theorem dueDateOnAWeekend_settled : Settled dueDateOnAWeekend := sorry
theorem rounding_settled : Settled rounding := sorry
theorem whoMayPayQuarterly_settled : Settled whoMayPayQuarterly := sorry
theorem quarterlyAmounts_settled : Settled quarterlyAmounts := sorry
theorem interestStart_settled : Settled interestStart := sorry
theorem interestMethod_settled : Settled interestMethod := sorry

end CaseLaw

end TxLaw.Rules.UT.GrossReceiptsAssessment
