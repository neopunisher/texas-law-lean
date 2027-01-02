import TxLaw.Rules.Core

/-!
# Agriculture Code §§ 63.072–63.073, 141.072–141.073: tonnage reports, due dates, late penalties

Two parallel schemes run by the Texas Feed and Fertilizer Control Service:
commercial fertilizer (ch. 63, a *registrant* and its *registration*) and
commercial feed (ch. 141, a *licensee* and its *license*). Each says who reports
quarterly and who annually (a $100 line), when the report and fee are due (the
31st day after the last day of November, February, May or August), what the late
penalty is (15 percent of the fee due or $50, whichever is greater) and when the
registration or license is cancelled (penalty and fee unpaid before the 61st day).

What is modelled:
* the quarterly / annual split, on fertilizer's "total amount of inspection fees"
  and feed's "tonnage fees";
* the due date, counted in days after the last day of the period, and as a
  calendar date (`lastDay`, `due_dates`);
* the penalty amount and when it is owed;
* cancellation;
* the weekend and legal-holiday extension of Gov't Code § 311.014(b), which
  AG § 1.002 applies to this code, in the functions whose names end in `On`. The
  other functions count each day as the section writes it.

Where the schemes say different things, and where one text leaves a point open,
it is stated as a theorem with a witness:
* feed's due date is "on or before the 31st day" but its penalty starts unless
  paid "before the 31st day" (`feed_day_31_both_timely_and_penalised`);
* feed's penalty names only quarterly reports (`feed_annual_penalty_open`);
* feed's penalty reaches only "a person paying the inspection fee on the basis of
  tonnage reporting"; fertilizer's reaches anyone who misses § 63.072
  (`flat_rate_only_feed_no_penalty`);
* whether the $100 advance minimum of §§ 63.071(d), 141.071(d) counts toward the
  $100 line (`advance_minimum_reading_matters`).

A report whose fee due is $0 (a report of no tonnage, or one whose fee the
advance minimum already covers) has nothing to pay, so its fee counts as paid
whatever `feeDay` says (`feePaidBy`, `feePaidBefore`).

Not modelled: how the fee itself is computed (§§ 63.071, 141.071) beyond the
amounts it produces; who "the person responsible for paying" is (§ 63.071(e));
forms (§§ 63.072(d), 141.072(d)); records and audits (§ 63.074);
revocation after a hearing (§§ 63.035, 141.025) and the offenses of §§ 63.146,
141.145; notice rules outside these sections (APA, GV § 2001.054; see
`notice_only_for_feed`). "Quarter" is taken to end on the last day of November, February, May
or August, the months § 63.072(c)(1) and § 141.072(c) name.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.AG.InspectionFeeLatePenalties

/-! ## 1. Types -/

/-- How often a person reports: §§ 63.072(a)(1)–(2), 141.072(a)–(b). -/
inductive Period where
  | quarterly | annual
  deriving DecidableEq, Repr

/-- The inspection fees a person owes for a year, in cents. -/
structure Fees where
  /-- Fees computed per ton: § 63.071(b) (fertilizer), § 141.071(b) (feed). -/
  tonnage : Nat := 0
  /-- Flat-rate fees of $50 per small-package product: §§ 63.071(c), 141.071(c). -/
  flat : Nat := 0
  /-- The person pays "under Subsection (b)" and so owes the $100 advance
  minimum of § 63.071(d) / § 141.071(d). Intended invariant, not enforced:
  true whenever `tonnage` is positive (anyone owing tonnage fees pays under (b));
  it may also be true with `tonnage = 0`, for a tonnage payer that sold nothing. -/
  paysByTonnage : Bool := false
  deriving DecidableEq, Repr

/-- One report and its fee. Days are counted from the last day of the period
(day 1 is the day after it); `none` means it never happened. -/
structure Report where
  /-- Quarterly or annual. Feed's penalty, § 141.073(a), names only quarterly reports. -/
  period : Period := .quarterly
  /-- "The inspection fee due based on the tonnage reported", in cents. §§ 63.072(b), 141.072(a)–(b) -/
  feeDue : Nat := 0
  /-- Day the sworn report was filed. §§ 63.072(c), 141.072(c) -/
  reportDay : Option Nat := none
  /-- Day the inspection fee was paid. §§ 63.072(c), 141.072(c), 63.073(b), 141.073(b) -/
  feeDay : Option Nat := none
  /-- Day the penalty was paid. §§ 63.073(b), 141.073(b) -/
  penaltyDay : Option Nat := none
  /-- The licensee was given notice. Only § 141.073(b) asks ("after notice"). -/
  notice : Bool := false
  /-- The person pays "on the basis of tonnage reporting", § 141.073(a); false for
  a feed facility paying only flat-rate fees under § 141.071(c). -/
  tonnageBasis : Bool := true
  deriving DecidableEq, Repr

/-- Happened on or before day `n`. -/
def onOrBefore (n : Nat) : Option Nat → Bool
  | some d => d ≤ n
  | none => false

/-- Happened before day `n`. -/
def before (n : Nat) : Option Nat → Bool
  | some d => d < n
  | none => false

/-- The fee is paid on or before day `n`. A fee due of $0 counts as paid:
§ 63.072(b) and § 141.072(a)–(b) ask only for "payment of the inspection fee due",
and there is then no "delinquent inspection fee" (§§ 63.073(b), 141.073(b)). -/
def feePaidBy (n : Nat) (r : Report) : Bool := r.feeDue == 0 || onOrBefore n r.feeDay

/-- The fee is paid before day `n`; a fee due of $0 counts as paid. -/
def feePaidBefore (n : Nat) (r : Report) : Bool := r.feeDue == 0 || before n r.feeDay

/-! ## 2. The text, clause by clause

### Fertilizer, § 63.072 -/

/-- § 63.072(a)(1): "quarterly if the total amount of inspection fees in a year
is $100 or more". -/
def s63_072_a1 (total : Nat) : Bool := 100_00 ≤ total

/-- § 63.072(a)(2): "annually if the total amount of inspection fees in a year
is less than $100". -/
def s63_072_a2 (total : Nat) : Bool := total < 100_00

/-- "The total amount of inspection fees in a year", read as the fees the year's
distribution produces: tonnage fees plus flat-rate fees. **A choice:** this does
not count the $100 advance minimum of § 63.071(d) as raising the total; see
`totalWithMinimum` and `advance_minimum_reading_matters`. -/
def total (f : Fees) : Nat := f.tonnage + f.flat

/-- Tonnage fees on the other reading: a person paying under §§ 63.071(b),
141.071(b) pays at least the $100 advance minimum of subsection (d). -/
def tonnageWithMinimum (f : Fees) : Nat :=
  if f.paysByTonnage then max f.tonnage 100_00 else f.tonnage

/-- The other reading of § 63.072(a): the advance minimum counts, so a tonnage
payer's total inspection fees are never below $100. -/
def totalWithMinimum (f : Fees) : Nat := tonnageWithMinimum f + f.flat

/-- The fertilizer reporting period under § 63.072(a). -/
def fertPeriod (f : Fees) : Period := if s63_072_a1 (total f) then .quarterly else .annual

/-- § 63.072(c)(1)–(2): report and payment are due "on or before the 31st day
following the last day of" the quarter-end month, or of August for annual
reporters. Both must be in by day 31. -/
def s63_072_c (r : Report) : Bool := onOrBefore 31 r.reportDay && feePaidBy 31 r

/-! ### Fertilizer, § 63.073 -/

/-- "15 percent of the inspection fee due or $50, whichever is greater", in cents.
The words are the same in § 63.073(a) and § 141.073(a). **A choice:** 15 percent
of a fee in cents is rounded down to a whole cent; the statute does not say. -/
def penaltyAmount (fee : Nat) : Nat := max (fee * 15 / 100) 50_00

/-- § 63.073(a): "If a person does not file a report or pay the inspection fee as
required by Section 63.072" — lateness is defined by cross-reference to (c). -/
def s63_073_a_applies (r : Report) : Bool := !s63_072_c r

/-- § 63.073(a): the penalty owed, in cents. -/
def s63_073_a (r : Report) : Nat := if s63_073_a_applies r then penaltyAmount r.feeDue else 0

/-- § 63.073(b): penalty and delinquent fee are "due before the 61st day following
the last day of the quarter ... or of August"; "the service shall cancel the
registration of a registrant who fails to pay" them "within that time period".
A fee paid on time counts as paid within the period. -/
def s63_073_b (r : Report) : Bool :=
  s63_073_a_applies r && !(feePaidBefore 61 r && before 61 r.penaltyDay)

/-! ### Feed, § 141.072 -/

/-- § 141.072(a): quarterly for a facility "generating $100 or more during a
license year in tonnage fees". Only tonnage fees count. **A choice:** as for
fertilizer, the $100 advance minimum of § 141.071(d) is not counted as "tonnage
fees" generated; see `tonnageWithMinimum` and `advance_minimum_reading_matters`. -/
def s141_072_a (f : Fees) : Bool := 100_00 ≤ f.tonnage

/-- § 141.072(b): annual for a facility "producing less than $100 a license year
in tonnage fees". -/
def s141_072_b (f : Fees) : Bool := f.tonnage < 100_00

/-- The feed reporting period under § 141.072(a)–(b). -/
def feedPeriod (f : Fees) : Period := if s141_072_a f then .quarterly else .annual

/-- § 141.072(c): report and payment due "on or before the 31st day following the
last day of" the quarter-end month, or of August for annual reporters. -/
def s141_072_c (r : Report) : Bool := onOrBefore 31 r.reportDay && feePaidBy 31 r

/-! ### Feed, § 141.073 -/

/-- § 141.073(a): "a person paying the inspection fee on the basis of tonnage
reporting" who "does not file a quarterly report or pay the fee before the 31st
day following the last day of a quarter". Note "before", not "on or before".
**A choice:** only quarterly reporters are reached, since the clause names a
"quarterly report"; see `feed_annual_penalty_open`. -/
def s141_073_a_applies (r : Report) : Bool :=
  r.tonnageBasis && r.period == .quarterly &&
    !(before 31 r.reportDay && feePaidBefore 31 r)

/-- The other reading of § 141.073(a): an annual period ends on August 31, which is
also "the last day of a quarter", so the "pay the fee" branch reaches annual
reporters too. The "quarterly report" branch still does not: an annual reporter
never files one, so for it only a late fee counts. -/
def s141_073_a_appliesAlt (r : Report) : Bool :=
  r.tonnageBasis &&
    (if r.period == .quarterly then !(before 31 r.reportDay && feePaidBefore 31 r)
     else !feePaidBefore 31 r)

/-- § 141.073(a): the penalty owed, in cents. -/
def s141_073_a (r : Report) : Nat := if s141_073_a_applies r then penaltyAmount r.feeDue else 0

/-- § 141.073(b): penalty and delinquent fee are due "before the 61st day following
the last day of the quarter"; the service cancels the license of one who fails to
pay "within that time period after notice". **A choice:** notice is read as a
condition of cancellation. -/
def s141_073_b (r : Report) : Bool :=
  s141_073_a_applies r && !(feePaidBefore 61 r && before 61 r.penaltyDay) && r.notice

/-! ### Calendar dates

"The `n`th day following" a date is Core's `Day.plus`. -/

/-- The months §§ 63.072(c)(1) and 141.072(c) name. -/
inductive QuarterEnd where
  | nov | feb | may | aug
  deriving DecidableEq, Repr

/-- "The last day of November, February, May, and August", of `year`. -/
def lastDay (year : Nat) : QuarterEnd → Day
  | .nov => date year 11 30
  | .feb => date year 2 (daysInMonth year 2)
  | .may => date year 5 31
  | .aug => date year 8 31

/-! ### Weekends and holidays (Gov't Code § 311.014(b))

The Code Construction Act applies to this code (AG § 1.002): "If the last day of
any period is a Saturday, Sunday, or legal holiday, the period is extended to
include the next day that is not a Saturday, Sunday, or legal holiday." The
functions above count each day as the section writes it; the `On` functions apply
the extension. They take the legal holidays and `periodEnd`, the last day of the
reporting period (`lastDay`). -/

/-- § 311.014(b): the last day, counted in days after `periodEnd` as `Report`
counts, of a period that as written ends on day `n`. -/
def extended (holiday : Holidays) (periodEnd : Day) (n : Nat) : Nat :=
  daysBetween periodEnd ((periodEnd.plus n).rollPast fun d => isWeekend d || holiday d)

/-- § 63.072(c) with § 311.014(b): report and payment are in by day 31, or by the
next business day when day 31 is a weekend or legal holiday. -/
def s63_072_cOn (holiday : Holidays) (periodEnd : Day) (r : Report) : Bool :=
  let due := extended holiday periodEnd 31
  onOrBefore due r.reportDay && feePaidBy due r

/-- § 63.073(a) with § 311.014(b). -/
def s63_073_a_appliesOn (holiday : Holidays) (periodEnd : Day) (r : Report) : Bool :=
  !s63_072_cOn holiday periodEnd r

/-- § 63.073(a) with § 311.014(b): the penalty owed, in cents. -/
def s63_073_aOn (holiday : Holidays) (periodEnd : Day) (r : Report) : Nat :=
  if s63_073_a_appliesOn holiday periodEnd r then penaltyAmount r.feeDue else 0

/-- § 63.073(b) with § 311.014(b): "before the 61st day" is a period whose last
day is day 60. **A choice:** § 311.014(b) extends a period stated as "before" a
numbered day; see `CaseLaw.beforePeriodsExtend`. -/
def s63_073_bOn (holiday : Holidays) (periodEnd : Day) (r : Report) : Bool :=
  let last := extended holiday periodEnd 60
  s63_073_a_appliesOn holiday periodEnd r &&
    !(feePaidBy last r && onOrBefore last r.penaltyDay)

/-- § 141.072(c) with § 311.014(b). -/
def s141_072_cOn (holiday : Holidays) (periodEnd : Day) (r : Report) : Bool :=
  let due := extended holiday periodEnd 31
  onOrBefore due r.reportDay && feePaidBy due r

/-- § 141.073(a) with § 311.014(b): "before the 31st day" is a period whose last
day is day 30. **A choice:** as in `s63_073_bOn`, that period is extended. -/
def s141_073_a_appliesOn (holiday : Holidays) (periodEnd : Day) (r : Report) : Bool :=
  let last := extended holiday periodEnd 30
  r.tonnageBasis && r.period == .quarterly &&
    !(onOrBefore last r.reportDay && feePaidBy last r)

/-- § 141.073(a) with § 311.014(b): the penalty owed, in cents. -/
def s141_073_aOn (holiday : Holidays) (periodEnd : Day) (r : Report) : Nat :=
  if s141_073_a_appliesOn holiday periodEnd r then penaltyAmount r.feeDue else 0

/-- § 141.073(b) with § 311.014(b). **A choice:** as in `s63_073_bOn`, the period
ending on day 60 is extended. -/
def s141_073_bOn (holiday : Holidays) (periodEnd : Day) (r : Report) : Bool :=
  let last := extended holiday periodEnd 60
  s141_073_a_appliesOn holiday periodEnd r &&
    !(feePaidBy last r && onOrBefore last r.penaltyDay) && r.notice

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.AG, "63.072"), (.AG, "63.073"), (.AG, "141.072"), (.AG, "141.073"),
   (.AG, "63.071"), (.AG, "141.071"), (.AG, "63.001"), (.AG, "141.001"),
   (.AG, "63.033"), (.AG, "141.023"), (.AG, "63.035"), (.AG, "141.025"),
   (.AG, "63.074"), (.AG, "63.146"), (.AG, "141.145"),
   (.AG, "63.003"), (.AG, "141.003"), (.GV, "2001.003"), (.GV, "2001.054"),
   (.ED, "61.003"), (.ED, "88.001"), (.AG, "1.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Who reports quarterly -/

/-- Each scheme's two branches leave no gap and do not overlap. -/
theorem periods_partition (t : Nat) (f : Fees) :
    (s63_072_a1 t != s63_072_a2 t) = true ∧ (s141_072_a f != s141_072_b f) = true := by
  simp only [s63_072_a1, s63_072_a2, s141_072_a, s141_072_b]
  constructor
  · by_cases h : 100_00 ≤ t
    · have : ¬ t < 100_00 := by omega
      simp [h, this]
    · have : t < 100_00 := by omega
      simp [h, this]
  · by_cases h : 100_00 ≤ f.tonnage
    · have : ¬ f.tonnage < 100_00 := by omega
      simp [h, this]
    · have : f.tonnage < 100_00 := by omega
      simp [h, this]

/-- **The two schemes can sort the same fees differently.** Fertilizer's test is
"the total amount of inspection fees"; feed's is "tonnage fees". Three $50
flat-rate products and no tonnage: a fertilizer registrant reports quarterly, a
feed licensee annually. With no tonnage the advance minimum is not owed, so this
holds on either reading of it. -/
theorem schemes_can_split :
    ∃ f : Fees, fertPeriod f = .quarterly ∧ feedPeriod f = .annual ∧
      s63_072_a1 (totalWithMinimum f) = true ∧ s141_072_b
        { f with tonnage := tonnageWithMinimum f } = true :=
  ⟨{ flat := 150_00 }, by decide⟩

/-- Fertilizer counts every fee feed counts: whoever reports quarterly for feed on
given fees would report quarterly for fertilizer on the same fees. -/
theorem feed_quarterly_implies_fert_quarterly (f : Fees) :
    feedPeriod f = .quarterly → fertPeriod f = .quarterly := by
  simp only [feedPeriod, fertPeriod, s141_072_a, s63_072_a1, total]
  intro h
  have h1 : 100_00 ≤ f.tonnage := by
    by_cases hc : 100_00 ≤ f.tonnage
    · exact hc
    · simp [hc] at h
  have h2 : 100_00 ≤ f.tonnage + f.flat := by omega
  simp [h2]

/-- **§§ 63.072(a) and 141.072 read two ways for small tonnage payers.** If the
$100 advance minimum of §§ 63.071(d), 141.071(d) counts toward "the total amount
of inspection fees" (fertilizer) or the "tonnage fees" generated (feed; subsection
(d) credits it toward the "first tonnage inspection fee"), a person with $40 of
tonnage fees reports quarterly; if it does not, annually. Under both chapters. -/
theorem advance_minimum_reading_matters :
    ∃ f : Fees, s63_072_a2 (total f) = true ∧ s63_072_a1 (totalWithMinimum f) = true ∧
      s141_072_b f = true ∧ s141_072_a { f with tonnage := tonnageWithMinimum f } = true :=
  ⟨{ tonnage := 40_00, paysByTonnage := true }, by decide⟩

/-- On the advance-minimum reading, every registrant paying by tonnage reports
quarterly, and (a)(2) is left only for flat-rate payers. -/
theorem with_minimum_tonnage_payers_quarterly (f : Fees) (h : f.paysByTonnage = true) :
    s63_072_a1 (totalWithMinimum f) = true := by
  simp only [s63_072_a1, totalWithMinimum, tonnageWithMinimum, h, ite_true, decide_eq_true_eq]
  have := Nat.le_max_right f.tonnage 100_00
  omega

/-! ### The penalty amount -/

/-- The $50 floor governs exactly when the fee due is at most $333.39 (with
15 percent rounded down to the cent; exactly, at most $333.33⅓). -/
theorem fifty_governs_iff (fee : Nat) : penaltyAmount fee = 50_00 ↔ fee ≤ 333_39 := by
  unfold penaltyAmount
  rw [Nat.max_def]
  split
  · exact ⟨fun _ => by omega, fun _ => rfl⟩
  · exact ⟨fun _ => by omega, fun _ => by omega⟩

/-- The penalty never falls below $50 and grows with the fee. -/
theorem penalty_floor_and_monotone (a b : Nat) (h : a ≤ b) :
    50_00 ≤ penaltyAmount a ∧ penaltyAmount a ≤ penaltyAmount b := by
  have hd : a * 15 / 100 ≤ b * 15 / 100 := Nat.div_le_div_right (Nat.mul_le_mul_right 15 h)
  unfold penaltyAmount
  rw [Nat.max_def, Nat.max_def]
  constructor <;> (repeat' split) <;> omega

/-- A late report of no tonnage still costs $50, under either chapter: the
penalty attaches to not filing "a report", and the $50 is the greater figure. -/
theorem no_tonnage_late_costs_fifty :
    s63_073_a { reportDay := some 40 } = 50_00 ∧
    s141_073_a { reportDay := some 40 } = 50_00 := by decide

/-- A report of no tonnage filed on time draws no penalty under either chapter:
with $0 due there is no fee left unpaid. -/
example : s63_073_a { reportDay := some 10 } = 0 ∧ s141_073_a { reportDay := some 10 } = 0 := by
  decide

/-! ### When the penalty starts -/

/-- Fertilizer: a report and fee in on time never carry a penalty, and one that
is late always does. Lateness in § 63.073(a) is defined by § 63.072's own date. -/
theorem fert_penalty_iff_late (r : Report) : 0 < s63_073_a r ↔ s63_072_c r = false := by
  simp only [s63_073_a, s63_073_a_applies]
  have : 50_00 ≤ penaltyAmount r.feeDue := Nat.le_max_right _ _
  by_cases h : s63_072_c r = true
  · simp [h]
  · simp [h]; omega

/-- **Feed: one day is both on time and penalised.** § 141.072(c) makes a
quarterly report and fee due "on or before the 31st day"; § 141.073(a) imposes a
penalty unless they are in "before the 31st day". Filed and paid on day 31, the
report is timely under one section and late under the other. No rule of
construction found in these sections reconciles them; Gov't Code § 311.014(b)
removes the conflict only when day 30 is a weekend or legal holiday, since both
periods then end on the same business day (`s141_073_a_appliesOn`, on the choice in
`CaseLaw.beforePeriodsExtend`; if a "before" period is not extended, it removes
none). The conflict
assumes that § 141.073(a)'s "last day of a quarter" is the last day of a month § 141.072(c)
names, the natural reading of § 141.072(a)'s "preceding quarter". -/
theorem feed_day_31_both_timely_and_penalised :
    ∃ r : Report, s141_072_c r = true ∧ s141_073_a r = 50_00 :=
  ⟨{ feeDue := 20_00, reportDay := some 31, feeDay := some 31 }, by decide⟩

/-- For quarterly reports by a tonnage payer, feed's penalty is the stricter:
whenever fertilizer's would start, feed's would too, but not the other way round
(day 31). -/
theorem feed_penalty_stricter (r : Report) (hq : r.period = .quarterly)
    (ht : r.tonnageBasis = true) :
    s63_073_a_applies r = true → s141_073_a_applies r = true := by
  simp only [s63_073_a_applies, s141_073_a_applies, s63_072_c, feePaidBy, feePaidBefore, hq, ht]
  cases hr : r.reportDay <;> cases hf : r.feeDay <;> simp [onOrBefore, before] <;> omega

/-- **Feed's penalty reaches only tonnage payers.** A flat-rate-only facility that
files late: § 63.073(a) reaches anyone who misses § 63.072 (which binds "the person
responsible for paying a fertilizer inspection fee"); § 141.073(a) reaches only "a
person paying the inspection fee on the basis of tonnage reporting". -/
theorem flat_rate_only_feed_no_penalty :
    ∃ r : Report, s63_073_a r = 50_00 ∧ s141_073_a r = 0 ∧ s141_073_a_appliesAlt r = false ∧
      s141_073_a { r with tonnageBasis := true } = 50_00 :=
  ⟨{ tonnageBasis := false, reportDay := some 40 }, by decide⟩

/-- **Feed's penalty is silent on annual reporters.** § 63.073 reaches "a report"
and names annual reports in (b); § 141.073 speaks of "a quarterly report" and
"the last day of the quarter". An annual fee paid on day 45 draws a fertilizer
penalty; under feed it draws one or not depending on whether August 31 counts as
"the last day of a quarter" for an annual reporter. -/
theorem feed_annual_penalty_open :
    ∃ r : Report, s63_073_a r = 50_00 ∧ s141_073_a r = 0 ∧ s141_073_a_appliesAlt r = true :=
  ⟨{ period := .annual, feeDue := 10_00, reportDay := some 45, feeDay := some 45 }, by decide⟩

/-- Even on the other reading, an annual reporter that pays on time but files late
draws no feed penalty: the report branch names only "a quarterly report". -/
example : s141_073_a_appliesAlt
    { period := .annual, feeDue := 10_00, reportDay := some 45, feeDay := some 10 } = false := by
  decide

/-! ### Cancellation -/

/-- Fertilizer, counting days as § 63.073(b) writes them (day 60 a business day):
a registrant owing a fee that is still unpaid on day 60 loses the registration,
whatever else it does. -/
theorem fert_fee_unpaid_day_60_cancelled (r : Report) (hfee : 0 < r.feeDue)
    (h : ∀ d, r.feeDay = some d → 60 < d) : s63_073_b r = true := by
  have hne : (r.feeDue == 0) = false := by simp; omega
  simp only [s63_073_b, s63_073_a_applies, s63_072_c, feePaidBy, feePaidBefore, hne,
    Bool.false_or]
  cases hf : r.feeDay with
  | none => simp [onOrBefore, before]
  | some d => have := h d hf; simp [onOrBefore, before]; omega

/-- Paying fee and penalty on day 60 saves the registration; day 61 does not. -/
example : s63_073_b
    { feeDue := 20_00, reportDay := some 50, feeDay := some 60, penaltyDay := some 60 } = false := by
  decide
example : s63_073_b
    { feeDue := 20_00, reportDay := some 50, feeDay := some 61, penaltyDay := some 61 } = true := by
  decide

/-- A late report of no tonnage, with its $50 penalty paid on day 50: nothing is
delinquent, so the registration stands. -/
example : s63_073_b { reportDay := some 40, penaltyDay := some 50 } = false := by decide

/-- **Only feed's section asks for notice.** Fee and penalty unpaid on day 70, no
notice given: § 63.073(b) cancels the fertilizer registration; § 141.073(b)
cancels a license only "after notice". This compares the two sections' own words.
An outside notice rule is not modelled: GV § 2001.054(c) requires notice before a
"license" (which by § 2001.003(2) includes a "registration") is revoked or
withdrawn, but it binds only a "state agency", which by § 2001.003(7)(E) excludes
"an institution of higher education". The service is under the director of the
Texas Agricultural Experiment Station (§§ 63.003, 141.003); ED § 61.003(6), (8)
make "Texas A&M AgriLife Research" an institution of higher education, and
ED § 88.001(2) lists it among the A&M System's agencies. That it is the same body
as the Experiment Station is not stated in the printed text, so whether the APA
rule reaches fertilizer is left open here. -/
theorem notice_only_for_feed :
    ∃ r : Report, s63_073_b r = true ∧ s141_073_b r = false ∧
      s141_073_b { r with notice := true } = true :=
  ⟨{ feeDue := 20_00, reportDay := some 70, feeDay := some 70, penaltyDay := some 70 }, by decide⟩

/-- Cancellation under § 63.073(b) turns on paying, not filing: a registrant that
pays the fee on time and the penalty by day 60 but never files the report owes
the penalty and is not cancelled under (b). (Revocation after notice and hearing
under § 63.035(2)(B) is another matter, not modelled.) -/
theorem fert_unfiled_but_paid_not_cancelled :
    ∃ r : Report, s63_073_a r = 50_00 ∧ s63_073_b r = false :=
  ⟨{ feeDue := 20_00, reportDay := none, feeDay := some 10, penaltyDay := some 20 }, by decide⟩

/-! ### Due dates on the calendar -/

/-- The day before March 1 is the last of February, in every year. -/
theorem feb_end_n (year : Nat) (hy : 1 ≤ year) :
    (lastDay year .feb).n + 1 = Date.marchFirst year := by
  obtain ⟨y, rfl⟩ : ∃ y, year = y + 1 := ⟨year - 1, by omega⟩
  have hs := Date.marchFirst_step y
  have h2 := daysInMonth_feb (y + 1)
  rw [hs]
  simp only [lastDay, Date.date_n, Date.marchFirst]
  simp
  omega

/-- Two days with the same number are the same day. -/
theorem eq_of_n {a b : Day} (h : a.n = b.n) : a = b := congrArg LawCore.Day.mk h

/-- The 31st day after each quarter end, and the table a reader would write:
Dec 31, Mar 31, Jul 1, Oct 1. Leap year or not, the 31st day after February is
March 31. These are the days the sections name; § 311.014(b) moves one that falls
on a weekend or legal holiday (`extended`). -/
theorem due_dates (year : Nat) (hy : 1 ≤ year) :
    (lastDay year .nov).plus 31 = date year 12 31 ∧
    (lastDay year .feb).plus 31 = date year 3 31 ∧
    (lastDay year .may).plus 31 = date year 7 1 ∧
    (lastDay year .aug).plus 31 = date year 10 1 := by
  have hf := feb_end_n year hy
  refine ⟨eq_of_n ?_, eq_of_n ?_, eq_of_n ?_, eq_of_n ?_⟩ <;>
    simp [lastDay, Day.plus, Date.date_n, Date.marchFirst] at hf ⊢ <;> omega

/-- Feed's last penalty-free day as § 141.073(a) names it, the 30th: Dec 30,
Mar 30, Jun 30, Sep 30, before any extension under § 311.014(b). -/
theorem feed_last_penalty_free_day (year : Nat) (hy : 1 ≤ year) :
    (lastDay year .nov).plus 30 = date year 12 30 ∧
    (lastDay year .feb).plus 30 = date year 3 30 ∧
    (lastDay year .may).plus 30 = date year 6 30 ∧
    (lastDay year .aug).plus 30 = date year 9 30 := by
  have hf := feb_end_n year hy
  refine ⟨eq_of_n ?_, eq_of_n ?_, eq_of_n ?_, eq_of_n ?_⟩ <;>
    simp [lastDay, Day.plus, Date.date_n, Date.marchFirst] at hf ⊢ <;> omega

/-- The 60th day, the last one before the 61st: Jan 29 of the next year, Apr 29,
Jul 30, Oct 30. When it is a weekend or legal holiday, § 311.014(b), as read in
`s63_073_bOn` and `s141_073_bOn`, lets a registrant or licensee pay on the next
business day. **A choice:** see `CaseLaw.beforePeriodsExtend`. -/
theorem last_day_before_cancellation (year : Nat) (hy : 1 ≤ year) :
    (lastDay year .nov).plus 60 = date (year + 1) 1 29 ∧
    (lastDay year .feb).plus 60 = date year 4 29 ∧
    (lastDay year .may).plus 60 = date year 7 30 ∧
    (lastDay year .aug).plus 60 = date year 10 30 := by
  have hf := feb_end_n year hy
  refine ⟨eq_of_n ?_, eq_of_n ?_, eq_of_n ?_, eq_of_n ?_⟩ <;>
    simp [lastDay, Day.plus, Date.date_n, Date.marchFirst] at hf ⊢ <;> omega

/-! ### Weekends and holidays -/

/-- The extension never shortens a period. -/
theorem le_extended (holiday : Holidays) (periodEnd : Day) (n : Nat) :
    n ≤ extended holiday periodEnd n := by
  have h := LawCore.Day.le_rollPast (fun d => isWeekend d || holiday d) (periodEnd.plus n) 31
  simp only [extended, daysBetween, LawCore.Day.le_def, LawCore.Day.plus] at h ⊢
  omega

-- Quarter ending February 29, 2024: day 31 is Sunday, March 31. A report and fee in
-- on Monday, April 1 (day 32) are timely under both chapters; day 33 is late.
def mondayAfter : Report := { feeDue := 20_00, reportDay := some 32, feeDay := some 32 }
#guard s63_072_cOn noHolidays (lastDay 2024 .feb) mondayAfter
#guard s63_073_aOn noHolidays (lastDay 2024 .feb) mondayAfter == 0
#guard s141_072_cOn noHolidays (lastDay 2024 .feb) mondayAfter
#guard s141_073_aOn noHolidays (lastDay 2024 .feb) mondayAfter == 0
#guard s63_073_aOn noHolidays (lastDay 2024 .feb)
  { mondayAfter with reportDay := some 33, feeDay := some 33 } == 50_00

-- Quarter ending November 30, 2027: day 60 is Saturday, January 29, 2028. Fee and
-- penalty paid on Monday, January 31 (day 62) save both; February 1 does not.
def paidDay62 : Report :=
  { feeDue := 20_00, reportDay := some 50, feeDay := some 62, penaltyDay := some 62,
    notice := true }
#guard !s63_073_bOn noHolidays (lastDay 2027 .nov) paidDay62
#guard !s141_073_bOn noHolidays (lastDay 2027 .nov) paidDay62
#guard s63_073_bOn noHolidays (lastDay 2027 .nov)
  { paidDay62 with feeDay := some 63, penaltyDay := some 63 }
#guard s141_073_bOn noHolidays (lastDay 2027 .nov)
  { paidDay62 with feeDay := some 63, penaltyDay := some 63 }

-- A supplied holiday on Friday, October 1, 2027 carries day 31 to Monday, day 34.
#guard extended (· == date 2027 10 1) (lastDay 2027 .aug) 31 == 34

-- Feed's day 31: no penalty when day 30 is a Saturday (March 30, 2024), a penalty
-- when day 30 is a business day (Wednesday, December 30, 2026).
#guard s141_073_aOn noHolidays (lastDay 2024 .feb)
  { feeDue := 20_00, reportDay := some 31, feeDay := some 31 } == 0
#guard s141_073_aOn noHolidays (lastDay 2026 .nov)
  { feeDue := 20_00, reportDay := some 31, feeDay := some 31 } == 50_00

/-! ### Worked cases -/

-- A $1,000 quarterly fee paid on day 40: 15 percent, $150, beats $50 under both chapters.
example : s63_073_a { feeDue := 1_000_00, reportDay := some 40, feeDay := some 40 } = 150_00 := by
  simp [s63_073_a, s63_073_a_applies, s63_072_c, feePaidBy, onOrBefore, penaltyAmount]
example : s141_073_a { feeDue := 1_000_00, reportDay := some 40, feeDay := some 40 } = 150_00 := by
  simp [s141_073_a, s141_073_a_applies, feePaidBefore, before, penaltyAmount]
-- $200 of fertilizer tonnage fees: quarterly. $99.99: annual.
example : fertPeriod { tonnage := 200_00 } = .quarterly := by decide
example : fertPeriod { tonnage := 99_99 } = .annual := by decide

namespace CaseLaw

/-- `total`, `s141_072_a`, `fertPeriod`, `feedPeriod`; see `advance_minimum_reading_matters`. -/
def advanceMinimumCounts : OpenQuestion where
  sections := [(.AG, "63.072"), (.AG, "63.071"), (.AG, "141.072"), (.AG, "141.071")]
  question := "Does the $100 advance minimum annual inspection fee of §§ 63.071(d) and 141.071(d) \
    count toward 'the total amount of inspection fees in a year' (§ 63.072(a)) or the 'tonnage \
    fees' a facility generates (§ 141.072(a)-(b)), so that every tonnage payer reports quarterly?"
  assumed := "No: only the fees the year's distribution produces count (`total`, `s141_072_a`), \
    not the minimum (`totalWithMinimum`, `tonnageWithMinimum`)."

/-- `s141_073_a_applies`, `s141_073_a`, `s141_073_b`; see `feed_annual_penalty_open`. -/
def feedPenaltyAnnualReporters : OpenQuestion where
  sections := [(.AG, "141.073"), (.AG, "141.072")]
  question := "Does § 141.073(a), which speaks of 'a quarterly report' and 'the last day of a \
    quarter', impose a penalty on an annual reporter under § 141.072(b) who pays the fee late?"
  assumed := "No: § 141.073(a) reaches only quarterly reporters (`s141_073_a_applies`), not \
    annual reporters paying late (`s141_073_a_appliesAlt`)."

/-- `s141_073_b`; see `notice_only_for_feed`. -/
def feedCancellationNotice : OpenQuestion where
  sections := [(.AG, "141.073")]
  question := "In § 141.073(b), 'fails to pay ... within that time period after notice': is \
    notice a condition of cancellation for failing to pay before the 61st day, or does the \
    time to pay run from notice?"
  assumed := "Notice is a condition of cancellation; the period still ends before the 61st day \
    after the quarter (`s141_073_b`)."

/-- `penaltyAmount` and every penalty figure built on it; see `fifty_governs_iff`. -/
def penaltyRounding : OpenQuestion where
  sections := [(.AG, "63.073"), (.AG, "141.073")]
  question := "When 15 percent of the inspection fee due under §§ 63.073(a), 141.073(a) is not a \
    whole number of cents, how is it rounded?"
  assumed := "Down to a whole cent (`penaltyAmount`)."

/-- `feePaidBy`, `feePaidBefore`, and so `s63_072_c`, `s141_072_c`, the penalties and
cancellation; see `no_tonnage_late_costs_fifty`. -/
def zeroFeeCountsAsPaid : OpenQuestion where
  sections := [(.AG, "63.072"), (.AG, "63.073"), (.AG, "141.072"), (.AG, "141.073")]
  question := "When the inspection fee due for a period is $0 (no tonnage, or a fee the advance \
    minimum covers), is the fee 'paid' as §§ 63.072, 141.072 require, so that only the report's \
    timing can trigger a penalty under §§ 63.073(a), 141.073(a) and nothing is 'delinquent' \
    under (b)?"
  assumed := "Yes: a $0 fee counts as paid whatever the payment day (`feePaidBy`, `feePaidBefore`)."

/-- `s63_073_bOn`, `s141_073_a_appliesOn`, `s141_073_bOn`. -/
def beforePeriodsExtend : OpenQuestion where
  sections := [(.GV, "311.014"), (.AG, "63.073"), (.AG, "141.073")]
  question := "§§ 63.073(b) and 141.073(a)-(b) speak of days 'before the 61st day' or 'before the \
    31st day' following the last day of a quarter. When the 60th or 30th day is a Saturday, \
    Sunday or legal holiday, does Gov't Code § 311.014(b) extend the period to the next business \
    day?"
  assumed := "Yes: the period's last day is the 60th or 30th, and it is extended (`extended`)."

def beforePeriodsExtend_statute : StatuteAnswer beforePeriodsExtend where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. A payment or filing due 'before the 61st day' (or 31st day) following quarter end \
    must be made in a period whose last day is the 60th (or 30th). Agric. Code §§ 63.073(b) \
    and 141.073(b) themselves call it 'that time period'. § 311.014(b) reaches 'any period', \
    and Agric. Code § 1.002 applies chapter 311."
  changed := false

theorem advanceMinimumCounts_settled : Settled advanceMinimumCounts := sorry
theorem feedPenaltyAnnualReporters_settled : Settled feedPenaltyAnnualReporters := sorry
theorem feedCancellationNotice_settled : Settled feedCancellationNotice := sorry
theorem penaltyRounding_settled : Settled penaltyRounding := sorry
theorem zeroFeeCountsAsPaid_settled : Settled zeroFeeCountsAsPaid := sorry

end CaseLaw

end TxLaw.Rules.AG.InspectionFeeLatePenalties
