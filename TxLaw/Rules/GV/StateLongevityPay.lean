import TxLaw.Rules.Core

/-!
# Government Code §§ 659.042–659.044, 659.046: longevity pay for state employees

Who is entitled to longevity pay, how much it is each month, and how the
lifetime service credit it is measured by accrues. Written from the official
text as downloaded (current through the 89th Legislature, 2025), in three passes:

1. **Types** – the employee, the retirement history, one calendar month of service.
2. **The text, clause by clause** – each subdivision under a name `sNNN…`
   (`s043a1` is § 659.043(a)(1)).
3. **Statements and proofs** – what follows from the text as written.

Lifetime service credit is counted in whole calendar months: § 659.046(b) speaks
of calendar months, and § 659.043(a)(3) tests credit "not later than the last
day of the preceding month". Money is in cents (`20_00` is $20).

What is modelled: the exclusions of § 659.042; entitlement under § 659.043(a)
and the school alternative of (b); the amount under § 659.044(a)–(c) (the $20
steps), (e) (Texas Juvenile Justice Department, $4/$7 a year) and (f)
(pre-June 2005 retirees); accrual under § 659.046(a)–(e), month by month, and
the month in which an increase is first paid; § 659.046(f) on the accrued totals
(`credit`), not month by month, so the month-by-month statements (`paidInMonth`)
are before (f).

What the text leaves open is stated, not settled quietly:
* § 659.044(a) has no ceiling, but the increase years listed in (b) and (c)
  stop at the 42nd. Reading those lists as exhaustive gives $420 at 44 years;
  (a) with (b) read as non-exhaustive gives $440 (`a_and_b_part_at_44`).
  `amount` follows (b)–(c), **a choice**.
* § 659.044(e)(2)(B) says "the difference between" (i) and (ii) but not what
  happens when (ii) is the larger; `s044e2B` truncates at zero, **a choice**
  (`e2B_negative_difference`).

Choices the text or a rule of construction settles, recorded where made:
§ 659.043(b) adds a route around (a)(2) only ("Notwithstanding Subsection
(a)(2)", "otherwise eligible"); § 659.046(e) is an exception that takes the
whole period out of credit even beside a state job (`junior_college_month_earns_nothing`);
§ 659.044(e)(2)(B)(ii) is the per-year amount times the years, like (i).

Not modelled: judges and justices under § 659.0445 (cited by § 659.042(2) and
§ 659.044(a)); who is a "state employee" or "full-time" (§ 659.041, inputs);
§ 659.045 (change of status after the first workday); partial-month credit and
the comptroller's rules (§ 659.047); what the maximum hazardous duty pay is
(§ 659.303 leaves it to the department and the General Appropriations Act; an
input). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.StateLongevityPay

/-! ## 1. Types -/

/-- Retirement history, for § 659.042(7) and § 659.044(f). -/
inductive Retirement where
  /-- Never retired from state employment. -/
  | none
  /-- Retired before June 1, 2005. § 659.044(f). `returnedBeforeSept2005`: returned
  to state employment before September 1, 2005; `priorAmount`: the monthly
  longevity pay (cents) the employee was entitled to immediately before
  September 1, 2005. -/
  | beforeJune2005 (returnedBeforeSept2005 : Bool) (priorAmount : Cents)
  /-- Retired on or after June 1, 2005. `annuity`: receives an annuity based
  wholly or partly on state service credited to the employee. § 659.042(7). -/
  | onOrAfterJune2005 (annuity : Bool)
  deriving DecidableEq, Repr

/-- The facts §§ 659.042–659.044 ask about one employee in one month. -/
structure Employee where
  /-- § 659.042(1) -/
  legislator : Bool := false
  /-- § 659.042(2): holds a statewide office normally filled by vote of the people. -/
  statewideElected : Bool := false
  /-- § 659.042(3): an independent contractor or its employee. -/
  contractor : Bool := false
  /-- § 659.042(4) -/
  temporary : Bool := false
  /-- § 659.042(5): officer or employee of a public junior college. -/
  juniorCollege : Bool := false
  /-- § 659.042(6): academic employee of a state institution of higher education. -/
  academic : Bool := false
  /-- § 659.042(7), § 659.044(f) -/
  retirement : Retirement := .none
  /-- § 659.043(a)(1): full-time state employee on the first workday of the month. -/
  fullTimeFirstWorkday : Bool := true
  /-- § 659.043(a)(2): on leave without pay on the first workday of the month. -/
  lwopFirstWorkday : Bool := false
  /-- § 659.043(b): employee of the Texas School for the Blind and Visually
  Impaired or the Texas School for the Deaf. -/
  blindOrDeafSchool : Bool := false
  /-- § 659.043(b): in full-time paid status on the first workday for which the
  school has work scheduled for the employee. -/
  paidFirstScheduledWorkday : Bool := false
  /-- Months of lifetime service credit accrued under § 659.046(a)–(e) by the last
  day of the preceding month (§ 659.043(a)(3)), before (f) takes anything out. -/
  servedMonths : Nat := 0
  /-- Of `servedMonths`, months served in a hazardous duty position.
  § 659.046(f), § 659.044(e). Expected to be at most `servedMonths`. -/
  hazardMonths : Nat := 0
  /-- § 659.046(f)(1): entitled to hazardous duty pay under § 659.302. -/
  hdp302 : Bool := false
  /-- § 659.044(e), § 659.046(f)(2): employee of the Texas Juvenile Justice Department. -/
  tjjd : Bool := false
  /-- Hazardous duty pay the department pays the employee (cents a month): the
  per-year amount times the years served in a hazardous duty position. Used by
  § 659.044(e) (whether it applies, and (e)(2)(B)(ii)) and § 659.046(f)(2). -/
  hdpReceived : Cents := 0
  /-- The maximum hazardous duty pay the department may pay the employee under
  § 659.303 (cents a month). Not fixed by statute: an input. -/
  hdpMax : Cents := 0
  deriving DecidableEq, Repr

/-- Capacities in which a person can serve during a month. § 659.046(a), (e). -/
inductive Capacity where
  | stateEmployee | legislator | statewideElected | academic | juniorCollege | other
  deriving DecidableEq, Repr

/-- When in the month service began. § 659.046(d). -/
inductive Start where
  /-- Already serving when the month began. -/
  | before
  /-- Began on the first workday of the month. -/
  | firstWorkday
  /-- Began after the first workday. -/
  | later
  deriving DecidableEq, Repr

/-- One calendar month of service. § 659.046. -/
structure MonthService where
  /-- Positions held during the month; several at once is § 659.046(c). -/
  positions : List Capacity := []
  /-- § 659.046(d) -/
  start : Start := .before
  /-- § 659.046(b): on leave without pay for the entire calendar month. -/
  lwopEntireMonth : Bool := false
  deriving Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 659.046: accrual of lifetime service credit -/

/-- § 659.046(a)(1)–(4): state employee (full-time, part-time or temporary),
legislator, statewide elected officer, academic employee. A junior college
position is left out here; (e) deals with it. -/
def Capacity.s046a : Capacity → Bool
  | .stateEmployee | .legislator | .statewideElected | .academic => true
  | .juniorCollege | .other => false

/-- § 659.046(a): "accrues lifetime service credit for the period in which the
employee" serves in a listed capacity. -/
def s046a (m : MonthService) : Bool := m.positions.any Capacity.s046a

/-- § 659.046(b): "on leave without pay for an entire calendar month does not
accrue"; less than an entire month does not stop credit. -/
def s046b (m : MonthService) : Bool := !m.lwopEntireMonth

/-- § 659.046(d): beginning "on the first workday of a month" is "considered to
have begun working on the first day of the month". **A choice:** a month begun
later is credited as no whole month; the text does not say how a partial month
counts (left to rules under § 659.047). -/
def s046d (m : MonthService) : Bool :=
  match m.start with
  | .before | .firstWorkday => true
  | .later => false

/-- § 659.046(e): no credit "for a period in which the employee serves as an
officer or employee of a public junior college". It speaks of the period, not
the position. **A choice, settled by construction:** where a state position is
held in the same period, (a)(1) grants credit and (e) denies it; (e) is the
specific exception to (a) and controls. (c) does not come in, since the junior
college post does not "accrue lifetime service credit". See
`junior_college_month_earns_nothing`. -/
def s046e (m : MonthService) : Bool := !m.positions.contains .juniorCollege

/-- § 659.046(c): two or more positions at once accrue "credit for only one of
the positions". So a month earns one month of credit or none. -/
def s046c (m : MonthService) : Nat :=
  if s046a m && s046b m && s046d m && s046e m then 1 else 0

/-- Lifetime service credit, in months, over a list of calendar months, under
§ 659.046(a)–(e). (f) is not applied: `MonthService` does not say whether a month
was served in a hazardous duty position (`credit` applies it to totals). -/
def creditThrough : List MonthService → Nat
  | [] => 0
  | m :: ms => s046c m + creditThrough ms

/-- § 659.046(f): the hazardous duty period is not counted if the employee is
(1) entitled to hazardous duty pay under § 659.302, or (2) "receiving the
maximum amount" the department may pay under § 659.303. (1) is not tested for a
TJJD employee: § 659.302(b), "This section does not apply to an employee of the
Texas Juvenile Justice Department". **A choice:** (2) needs a positive maximum;
an employee the department may pay nothing is not "receiving" hazardous duty pay. -/
def s046f (e : Employee) : Bool :=
  (e.hdp302 && !e.tjjd) || (e.tjjd && 0 < e.hdpMax && e.hdpMax ≤ e.hdpReceived)

/-- Lifetime service credit (months) after § 659.046(f). -/
def credit (e : Employee) : Nat :=
  if s046f e then e.servedMonths - e.hazardMonths else e.servedMonths

/-! ### § 659.042: exclusions -/

/-- § 659.042(7): retired "on or after June 1, 2005", receiving an annuity based
on credited state service. -/
def s042_7 (e : Employee) : Bool :=
  match e.retirement with
  | .onOrAfterJune2005 annuity => annuity
  | _ => false

/-- § 659.042(1)–(7): "not entitled to longevity pay". The exception in (2) for
§ 659.0445 is not modelled. -/
def s042 (e : Employee) : Bool :=
  e.legislator || e.statewideElected || e.contractor || e.temporary
    || e.juniorCollege || e.academic || s042_7 e

/-! ### § 659.043: entitlement -/

/-- § 659.043(a)(1): "a full-time state employee on the first workday of the month" -/
def s043a1 (e : Employee) : Bool := e.fullTimeFirstWorkday

/-- § 659.043(a)(2): "not on leave without pay on the first workday of the month" -/
def s043a2 (e : Employee) : Bool := !e.lwopFirstWorkday

/-- § 659.043(a)(3): "at least two years of lifetime service credit not later
than the last day of the preceding month" -/
def s043a3 (e : Employee) : Bool := 24 ≤ credit e

/-- § 659.043(b): "Notwithstanding Subsection (a)(2)", a school employee "in a
full-time paid status on the first workday for which the school has work
scheduled". -/
def s043b (e : Employee) : Bool := e.blindOrDeafSchool && e.paidFirstScheduledWorkday

/-- § 659.043. (b) applies "Notwithstanding Subsection (a)(2)" to an employee
"who is otherwise eligible", so (a)(1) and (a)(3) are still required and (b)
stands in for (a)(2) only. **A choice:** (b) is read as a second route past
(a)(2), not a replacement of it, so a school employee who meets (a)(2) itself
is entitled whether or not (b)'s scheduled-workday test is met. -/
def s043 (e : Employee) : Bool := s043a1 e && (s043a2 e || s043b e) && s043a3 e

/-! ### § 659.044: amount -/

/-- § 659.044(a): "$20 for every two years of lifetime service credit", read
alone: no ceiling. -/
def s044a (months : Nat) : Cents := 20_00 * (months / 24)

/-- § 659.044(b), (c): the years at which "the amount increases". -/
def bYears : List Nat :=
  [4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 38, 40, 42]

/-- § 659.044(b) on whole years of credit: the $20 that two years bring (the
entitlement floor of § 659.043(a)(3)), plus $20 for each increase of (b) accrued. -/
def s044bYears (years : Nat) : Cents :=
  if 2 ≤ years then 20_00 + 20_00 * (bYears.filter (· ≤ years)).length else 0

/-- § 659.044(b) on months of credit. -/
def s044b (months : Nat) : Cents := s044bYears (months / 12)

/-- § 659.044(e) applies to a TJJD employee "receiving less than the maximum
amount of hazardous duty pay that the department may pay". -/
def s044eApplies (e : Employee) : Bool := e.tjjd && e.hdpReceived < e.hdpMax

/-- Whole years of hazardous duty service. **A choice:** whole years; (e) says
"each year". -/
def hazardYears (e : Employee) : Nat := e.hazardMonths / 12

/-- § 659.044(e)(1): "$4 for each year of lifetime service credit, which may not
include any period served in a hazardous duty position". **A choice:** whole
years, as for `hazardYears`. -/
def s044e1 (e : Employee) : Cents := 4_00 * ((e.servedMonths - e.hazardMonths) / 12)

/-- § 659.044(e)(2)(A): "$4 for each year served in a hazardous duty position" -/
def s044e2A (e : Employee) : Cents := 4_00 * hazardYears e

/-- § 659.044(e)(2)(B): "the difference between (i) $7 for each year … and (ii)
the amount paid by the department for each year". (ii) ends in the same words
as (i) and as (A), so it is aggregated the same way: the per-year amount times
the years, which is the monthly hazardous duty pay `hdpReceived`. **A choice:**
the text does not say what the difference is when (ii) exceeds (i); here it is
truncated at zero (Nat subtraction). See `e2B_negative_difference`. -/
def s044e2B (e : Employee) : Cents := 7_00 * hazardYears e - e.hdpReceived

/-- § 659.044(e): "(1) … and (2) the lesser of (A) … or (B) …" -/
def s044e (e : Employee) : Cents := s044e1 e + min (s044e2A e) (s044e2B e)

/-- § 659.044(f), last sentence: retired before June 1, 2005 and returned on or
after September 1, 2005: "not entitled". -/
def s044fBars (e : Employee) : Bool :=
  match e.retirement with
  | .beforeJune2005 returnedBefore _ => !returnedBefore
  | _ => false

/-- § 659.044(f): retired before June 1, 2005 and returned before September 1,
2005: the amount "equals the amount … immediately before September 1, 2005". -/
def s044fAmount (e : Employee) : Option Cents :=
  match e.retirement with
  | .beforeJune2005 true prior => some prior
  | _ => none

/-- Entitled this month: not excluded (§ 659.042), § 659.043 met, not barred by
§ 659.044(f). **A choice:** a (f) retiree must still meet § 659.043 each month;
(f) says "is entitled" without saying whether § 659.043 still applies. -/
def entitled (e : Employee) : Bool := !s042 e && s043 e && !s044fBars e

/-- The monthly longevity pay. § 659.044(d) is met by construction: one amount
per employee, whatever the positions or hours. **A choice:** (a) is computed
through the increases of (b)–(c), so it stops at the 42nd year; see
`a_and_b_part_at_44`. -/
def amount (e : Employee) : Cents :=
  if !entitled e then 0
  else match s044fAmount e with
    | some prior => prior
    | none => if s044eApplies e then s044e e else s044b (credit e)

/-- The amount under (a)–(c) paid in month `n` of a service history, counting the
months `0, …, n-1` before it: § 659.043(a)(3)'s "not later than the last day of
the preceding month". § 659.046(f) is not applied (see `creditThrough`). -/
def paidInMonth (ms : List MonthService) (n : Nat) : Cents := s044b (creditThrough (ms.take n))

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.GV, "659.041"), (.GV, "659.042"), (.GV, "659.043"), (.GV, "659.044"),
   (.GV, "659.0445"), (.GV, "659.045"), (.GV, "659.046"), (.GV, "659.047"),
   (.GV, "659.302"), (.GV, "659.303")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The $20 steps -/

/-- **Two computations agree.** Below 44 years of credit, "$20 for every two
years" (a) and the list of increases in (b), started at the two years
§ 659.043(a)(3) requires, give the same amount, month for month. -/
theorem a_and_b_agree (months : Nat) (h : months < 44 * 12) : s044a months = s044b months := by
  have hy : months / 12 < 44 := by omega
  have hb : ∀ y, y < 44 → s044bYears y = 20_00 * (y / 2) := by decide
  have h2 : months / 24 = months / 12 / 2 := by omega
  rw [s044b, hb _ hy, s044a, h2]

/-- **(a) and (b) part at 44 years.** Reading the increase years of (b) and (c)
as exhaustive gives $420; (a) with (b) read as non-exhaustive gives $440. (b)
states no dollar amount, and (c) gives no month in which a 44th-year increase
would take effect. The text does not say which governs; `amount` follows (b)–(c). -/
theorem a_and_b_part_at_44 : s044a (44 * 12) = 440_00 ∧ s044b (44 * 12) = 420_00 := by decide

/-- Under (b) the monthly amount never exceeds $420. -/
theorem b_at_most_420 (months : Nat) : s044b months ≤ 420_00 := by
  have hl : (bYears.filter (· ≤ months / 12)).length ≤ 20 :=
    Nat.le_trans (List.length_filter_le _ _) (by decide)
  unfold s044b s044bYears
  unfold Cents at *
  split <;> omega

/-- $420 is reached at 42 years and stays there. -/
theorem b_is_420_from_42_years (months : Nat) (h : 42 * 12 ≤ months) : s044b months = 420_00 := by
  have hall : ∀ y ∈ bYears, y ≤ 42 := by decide
  have hf : bYears.filter (· ≤ months / 12) = bYears := by
    apply List.filter_eq_self.mpr
    intro y hy
    have := hall y hy
    simp only [decide_eq_true_eq]
    omega
  unfold s044b s044bYears
  rw [hf]
  split
  · rfl
  · omega

/-- (a) is monotone: more credit never means less pay. -/
theorem a_monotone (m n : Nat) (h : m ≤ n) : s044a m ≤ s044a n := by
  unfold s044a
  have : m / 24 ≤ n / 24 := Nat.div_le_div_right h
  unfold Cents at *
  omega

/-- (b) is monotone too. -/
theorem b_monotone (m n : Nat) (h : m ≤ n) : s044b m ≤ s044b n := by
  by_cases hn : n < 44 * 12
  · rw [← a_and_b_agree m (by omega), ← a_and_b_agree n hn]
    exact a_monotone m n h
  · rw [b_is_420_from_42_years n (by omega)]
    exact b_at_most_420 m

/-- Each year listed in (b) adds exactly $20. -/
theorem b_step : ∀ y ∈ bYears, s044bYears y = s044bYears (y - 1) + 20_00 := by decide

/-! ### Accrual and the effective month -/

/-- One more calendar month adds no credit or one month of it, never more
(§ 659.046(c): however many positions, credit "for only one"). A helper for
the effective-month theorems below. -/
theorem credit_take_succ (ms : List MonthService) (a : Nat) :
    creditThrough (ms.take a) ≤ creditThrough (ms.take (a + 1)) ∧
    creditThrough (ms.take (a + 1)) ≤ creditThrough (ms.take a) + 1 := by
  induction ms generalizing a with
  | nil => simp [creditThrough]
  | cons m ms ih =>
    cases a with
    | zero =>
      simp only [List.take, creditThrough]
      have : s046c m ≤ 1 := by unfold s046c; split <;> omega
      omega
    | succ a =>
      simp only [List.take, creditThrough]
      have := ih a
      omega

/-- **The increase is paid from the month after it accrues.** If a year listed
in § 659.044(b) is reached during month `a`, the month-`a` pay does not include
it and the month `a + 1` pay is $20 higher. The look-back of § 659.043(a)(3)
puts the increase where § 659.044(c) says: "the month following the month in
which" the year is accrued. -/
theorem increase_effective_next_month (ms : List MonthService) (a y : Nat) (hy : y ∈ bYears)
    (before : creditThrough (ms.take a) < 12 * y)
    (after : 12 * y ≤ creditThrough (ms.take (a + 1))) :
    paidInMonth ms (a + 1) = paidInMonth ms a + 20_00 := by
  have hstep := b_step y hy
  have hpos : 1 ≤ y := by simp [bYears] at hy; omega
  have ⟨_, h2⟩ := credit_take_succ ms a
  unfold paidInMonth s044b
  have e1 : creditThrough (ms.take (a + 1)) / 12 = y := by omega
  have e2 : creditThrough (ms.take a) / 12 = y - 1 := by omega
  rw [e1, e2, hstep]

/-- The first payment works the same way: two years accrued during month `a`
means nothing is paid in month `a` and $20 in month `a + 1`. -/
theorem first_payment_next_month (ms : List MonthService) (a : Nat)
    (before : creditThrough (ms.take a) < 24)
    (after : 24 ≤ creditThrough (ms.take (a + 1))) :
    paidInMonth ms a = 0 ∧ paidInMonth ms (a + 1) = 20_00 := by
  have ⟨_, h2⟩ := credit_take_succ ms a
  unfold paidInMonth s044b
  have e1 : creditThrough (ms.take (a + 1)) / 12 = 2 := by omega
  have e2 : creditThrough (ms.take a) / 12 < 2 := by omega
  rw [e1]
  constructor
  · simp [s044bYears, show ¬ 2 ≤ creditThrough (ms.take a) / 12 by omega]
  · decide

/-- Before § 659.046(f), pay under § 659.044(a)–(c) never goes down from one
month to the next, whatever the months hold: (a)–(e) only add credit. (f) can
take credit away (`pay_can_fall_under_f`). -/
theorem paid_never_falls (ms : List MonthService) (a : Nat) :
    paidInMonth ms a ≤ paidInMonth ms (a + 1) :=
  b_monotone _ _ (credit_take_succ ms a).1

/-- **§ 659.046(f) can lower pay.** 120 months of service, 72 of them in an
earlier hazardous duty position, pays $100. A month later the employee holds a
job entitled to § 659.302 pay: the hazardous months leave credit, 49 months
remain, and longevity pay is $40. -/
theorem pay_can_fall_under_f :
    amount { servedMonths := 120, hazardMonths := 72 } = 100_00 ∧
    amount { servedMonths := 121, hazardMonths := 72, hdp302 := true } = 40_00 := by decide

/-! ### Entitlement and amount -/

/-- § 659.043(a)(3) and § 659.044(a) fit: anyone entitled under the general rule
gets at least $20. -/
theorem entitled_gets_at_least_20 (e : Employee) (h : entitled e = true)
    (hf : s044fAmount e = none) (he : s044eApplies e = false) : 20_00 ≤ amount e := by
  have h3 : 24 ≤ credit e := by
    simp [entitled, s043, s043a3] at h
    omega
  have : 20_00 ≤ s044b (credit e) := by
    have := b_monotone 24 (credit e) h3
    exact Nat.le_trans (by decide) this
  simp [amount, h, hf, he, this]

/-- § 659.044(e) can pay less than (a) for the same service. A TJJD employee
with 8 years outside and 2 years in hazardous duty, paid $1 a year of hazardous
duty (below the maximum), gets $32 + the lesser of $8 and $12 = $40 a month
under (e); the same 10 years under (a) would be $100. -/
theorem e_can_be_less_than_a :
    let e : Employee := { servedMonths := 120, hazardMonths := 24, tjjd := true,
                          hdpReceived := 2_00, hdpMax := 14_00 }
    amount e = 40_00 ∧ s044a e.servedMonths = 100_00 := by decide

/-- For a TJJD employee the department may pay hazardous duty pay, exactly one
of § 659.044(e) and § 659.046(f)(2) applies: below the maximum, (e) prices the
hazardous years; at the maximum, (f)(2) takes them out of credit. -/
theorem tjjd_e_or_f2 (e : Employee) (ht : e.tjjd = true) (hm : 0 < e.hdpMax) :
    s044eApplies e = true ↔ s046f e = false := by
  simp [s044eApplies, s046f, ht, hm]

/-- Where (e)(2)(B) is the lesser: with the department paying at least $3 a
year of hazardous duty, the hazardous part is $7 a year less what it pays.
At exactly $3 a year (A) = (B), so this and `e2_lesser_A` overlap there. -/
theorem e2_lesser (e : Employee) (h : 3_00 * hazardYears e ≤ e.hdpReceived) :
    min (s044e2A e) (s044e2B e) = s044e2B e := by
  unfold s044e2A s044e2B
  unfold Cents at *
  omega

/-- And with the department paying $3 a year or less, (A) is the lesser: $4 a year. -/
theorem e2_lesser_A (e : Employee) (h : e.hdpReceived ≤ 3_00 * hazardYears e) :
    min (s044e2A e) (s044e2B e) = s044e2A e := by
  unfold s044e2A s044e2B
  unfold Cents at *
  omega

/-! ### Where the text is silent, and choices settled by construction -/

/-- **§ 659.044(e)(2)(B) when (ii) exceeds (i).** Two years of hazardous duty,
the department paying $8 a year ($16 a month) against a maximum of $20, so (e)
applies. (i) is $14 and (ii) $16: the signed difference is negative. Truncated
at zero, as `s044e2B` does, the hazardous part is $0; read as an absolute
difference it is the lesser of $8 and $2, $2. The text does not say which. -/
theorem e2B_negative_difference :
    let e : Employee := { servedMonths := 24, hazardMonths := 24, tjjd := true,
                          hdpReceived := 16_00, hdpMax := 20_00 }
    s044eApplies e = true ∧
    ((7_00 * hazardYears e : Nat) : Int) - (e.hdpReceived : Int) < 0 ∧
    min (s044e2A e) (s044e2B e) = 0 ∧
    min (s044e2A e) (e.hdpReceived - 7_00 * hazardYears e) = 2_00 := by
  decide

/-- **§ 659.046(e) overrides (a)(1) for the whole period.** A month with a state
job alone earns a month of credit; the same month with a junior college post
beside it earns none. (e) speaks of "a period in which the employee serves" at
a junior college; read as the specific exception to (a), it controls. A choice
resolved by construction, not an open reading. -/
theorem junior_college_month_earns_nothing :
    s046c { positions := [.stateEmployee] } = 1 ∧
    s046c { positions := [.stateEmployee, .juniorCollege] } = 0 := by decide

/-- **§ 659.043(b) waives (a)(2) only.** A school employee on leave without pay
on the first workday but in full-time paid status on the first scheduled
workday is entitled if full-time on the first workday of the month, and not
entitled otherwise: (b) does not reach (a)(1) ("otherwise eligible"). -/
theorem school_route_keeps_a1 :
    let e : Employee := { lwopFirstWorkday := true, blindOrDeafSchool := true,
                          paidFirstScheduledWorkday := true, servedMonths := 60 }
    s043 e = true ∧ s043 { e with fullTimeFirstWorkday := false } = false := by decide

/-! ### Worked cases -/

-- Ten years of credit: $100 a month.
example : amount { servedMonths := 120 } = 100_00 := by decide
-- 41 years 11 months: $400; at 42 years, $420.
example : amount { servedMonths := 41 * 12 + 11 } = 400_00 := by decide
example : amount { servedMonths := 42 * 12 } = 420_00 := by decide
-- On leave without pay on the first workday: nothing that month (§ 659.043(a)(2)) ...
example : amount { servedMonths := 120, lwopFirstWorkday := true } = 0 := by decide
-- ... unless a school employee in full-time paid status on the first scheduled workday.
example : amount { servedMonths := 120, lwopFirstWorkday := true, blindOrDeafSchool := true,
                   paidFirstScheduledWorkday := true } = 100_00 := by decide
-- Retired in 2006 on an annuity: excluded (§ 659.042(7)).
example : amount { servedMonths := 300, retirement := .onOrAfterJune2005 true } = 0 := by decide
-- Retired in 2004, back in July 2005 at $80: $80, whatever the credit (§ 659.044(f)).
example : amount { servedMonths := 300, retirement := .beforeJune2005 true 80_00 } = 80_00 := by
  decide
-- Retired in 2004, back in 2010: nothing (§ 659.044(f)).
example : amount { servedMonths := 300, retirement := .beforeJune2005 false 80_00 } = 0 := by
  decide
-- A non-TJJD employee entitled to § 659.302 hazardous duty pay: 6 of 10 years
-- hazardous leaves 4 years of credit, $40 (§ 659.046(f)(1)).
example : amount { servedMonths := 120, hazardMonths := 72, hdp302 := true } = 40_00 := by
  decide
-- § 659.302 does not apply at TJJD (§ 659.302(b)): a `hdp302` flag there removes nothing.
example : credit { servedMonths := 120, hazardMonths := 72, hdp302 := true,
                   tjjd := true } = 120 := by decide
-- Two state positions at once: one month (§ 659.046(c)); a whole month of LWOP: none (b).
example : s046c { positions := [.stateEmployee, .academic] } = 1 := by decide
example : s046c { positions := [.stateEmployee], lwopEntireMonth := true } = 0 := by decide
-- Twenty-four full months: nothing paid in month 24's predecessor, $20 in month 24.
example : paidInMonth (List.replicate 24 { positions := [.stateEmployee] }) 23 = 0 ∧
    paidInMonth (List.replicate 24 { positions := [.stateEmployee] }) 24 = 20_00 := by decide

namespace CaseLaw

/-- `amount`, `s044b`, `bYears`; see `a_and_b_part_at_44`. -/
def amountStopsAt42Years : OpenQuestion where
  sections := [(.GV, "659.044")]
  question := "Does monthly longevity pay keep rising by $20 every two years after 42 years of \
    lifetime service credit under § 659.044(a), or does it stop at the last increase year \
    listed in (b) and (c), the 42nd?"
  assumed := "It stops at the 42nd year, $420 a month: (b)-(c) are read as the exhaustive \
    list of increases (`s044b`, `amount`)."

/-- `s044e2B`, `s044e`, `amount`; see `e2B_negative_difference`. -/
def e2BNegativeDifference : OpenQuestion where
  sections := [(.GV, "659.044")]
  question := "Under § 659.044(e)(2)(B), when the amount paid by the department under (ii) \
    exceeds $7 for each hazardous year under (i), is the 'difference' zero, or the absolute \
    difference?"
  assumed := "Zero: the negative difference is truncated (`s044e2B`, Nat subtraction)."

/-- `s044e2B`, `Employee.hdpReceived`. -/
def e2BiiIsMonthlyPay : OpenQuestion where
  sections := [(.GV, "659.044"), (.GV, "659.303")]
  question := "In § 659.044(e)(2)(B)(ii), is 'the amount paid by the department for each year \
    served in a hazardous duty position' the per-year rate times the years, i.e. the monthly \
    hazardous duty pay the employee receives, or the per-year rate alone?"
  assumed := "The per-year amount times the years, aggregated like (i) and (e)(2)(A), which \
    equals the monthly hazardous duty pay `hdpReceived` (`s044e2B`)."

/-- `hazardYears`, `s044e1`, `s044e2A`, `s044e2B`. -/
def eCountsWholeYears : OpenQuestion where
  sections := [(.GV, "659.044")]
  question := "Under § 659.044(e)(1) and (e)(2), are the '$4 for each year' and '$7 for each \
    year' counted in completed whole years only, or is a partial year prorated?"
  assumed := "Completed whole years only (`hazardYears`, `s044e1`)."

/-- `s043`, `s043b`. -/
def schoolRouteIsAdditional : OpenQuestion where
  sections := [(.GV, "659.043")]
  question := "Is § 659.043(b) an added route past (a)(2) for Texas School for the Blind and \
    Visually Impaired and Texas School for the Deaf employees, so that one who meets (a)(2) \
    itself is entitled even without full-time paid status on the first scheduled workday, or \
    does (b)'s test replace (a)(2) for them?"
  assumed := "An added route: (a)(2) or (b) suffices, and (a)(1) and (a)(3) still apply \
    (`s043`)."

/-- `s046f`, `credit`. -/
def f2NeedsPositiveMaximum : OpenQuestion where
  sections := [(.GV, "659.046"), (.GV, "659.303")]
  question := "Under § 659.046(f)(2), is a Texas Juvenile Justice Department employee whom the \
    department may pay no hazardous duty pay under § 659.303 'receiving the maximum amount', \
    so that the hazardous duty period is excluded from credit?"
  assumed := "No: (f)(2) requires a positive maximum that is being received (`s046f`)."

/-- `s046d`, `s046c`, `creditThrough`. -/
def lateStartMonth : OpenQuestion where
  sections := [(.GV, "659.046"), (.GV, "659.047")]
  question := "Under § 659.046(a) and (d), does an employee who begins work after the first \
    workday of a month accrue any lifetime service credit for that month (whole or partial)?"
  assumed := "No: credit is counted in whole calendar months and a month begun after the \
    first workday earns none (`s046d`, `s046c`)."

/-- `entitled`, `amount`. -/
def fRetireeMustMeet043 : OpenQuestion where
  sections := [(.GV, "659.043"), (.GV, "659.044")]
  question := "Must a § 659.044(f) employee (retired before June 1, 2005, returned before \
    September 1, 2005) still meet § 659.043(a) each month to receive the frozen amount?"
  assumed := "Yes: (f) fixes the amount but § 659.043 still governs entitlement (`entitled`)."

theorem amountStopsAt42Years_settled : Settled amountStopsAt42Years := sorry
theorem e2BNegativeDifference_settled : Settled e2BNegativeDifference := sorry
theorem e2BiiIsMonthlyPay_settled : Settled e2BiiIsMonthlyPay := sorry
theorem eCountsWholeYears_settled : Settled eCountsWholeYears := sorry
theorem schoolRouteIsAdditional_settled : Settled schoolRouteIsAdditional := sorry
theorem f2NeedsPositiveMaximum_settled : Settled f2NeedsPositiveMaximum := sorry
theorem lateStartMonth_settled : Settled lateStartMonth := sorry
theorem fRetireeMustMeet043_settled : Settled fRetireeMustMeet043 := sorry

end CaseLaw

end TxLaw.Rules.GV.StateLongevityPay
