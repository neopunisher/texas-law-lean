import TxLaw.Rules.Core

/-!
# Labor Code §§ 61.011, 61.014, 61.019, 61.051, 61.053, 61.054: the Payday Law's
# pay frequency, final pay, criminal nonpayment, wage-claim deadlines, penalty cap

Written from the official text as downloaded (current through 2025), with the
sections these depend on: § 61.001 (definitions: "day" is a calendar day,
"mail"), § 61.012(b) (default paydays), § 61.052(b-1) (dismissal of a late
claim), § 61.055 (an order not appealed in time becomes final), Labor Code
§ 1.002 and Government Code § 311.014 (computation of time).

1. **Types** – the facts the sections ask about. A `Day` is a calendar day, as
   § 61.001(2) defines "day"; money is in cents.
2. **The text, clause by clause** – one definition per subdivision, named
   `s011a`, `s014b`, `s052b1` … after the section (last three or four digits)
   and subdivision.
3. **Statements and proofs** – what follows from the text as written.

Deadlines in days are computed under Gov't Code § 311.014, which Labor Code
§ 1.002 applies "except as otherwise expressly provided": the first day is
excluded and the last included ((a)), and a period ending on a Saturday, Sunday
or legal holiday runs to the next day that is none of these ((b)).
**A choice:** Chapter 61 calls the 180-day deadline "a matter of jurisdiction"
(§ 61.051(c)) and defines "day" as a calendar day (§ 61.001(2)), but neither
expressly displaces § 311.014(b), so the extension is applied to the 180-day
claim deadline, the 21-day hearing-request deadline and the six-day final-pay
deadline. The literal counts are kept beside the first two (`s051cLiteral`,
`s054bLiteral`) and shown to differ (`day_181_can_be_timely`,
`day_22_can_be_timely`). The § 61.014(b) payday deadline is a named day, not a
period of days, and is not extended.

Things the text leaves open, stated rather than settled quietly:

* Whether an employee who quits on a payday is paid that day or on the
  following payday under § 61.014(b) (`leaving_on_payday_two_readings`).
* § 61.019(c) counts a separate offense per pay period only "under Subsection
  (b)"; the unit of prosecution under (a) is not stated (`a_and_b_overlap`).

Not modelled: who is an "employee" or "employer" (§ 61.001(3)–(4)) and the
governmental exclusion (§ 61.003); whether an employee is FLSA-exempt (federal
law; taken as a fact); what counts as a discharge (for example a layoff) as
opposed to leaving "other than by discharge"; which days are legal holidays
(Gov't Code ch. 662; given as a list); the form, verification and means of
filing a claim (§ 61.051(b), (d), (e)); when a hearing request is "made" if
sent by mail; how pay periods relate to paydays (§ 61.011(c) governs
periods, § 61.012(b) only paydays); the factors of § 61.053(d); culpable
mental states under § 61.019 and what counts as a "demand" (taken as a fact
per pay period); commissions and bonuses (§ 61.015).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.LA.PaydayLawDeadlines

/-! ## 1. Types -/

/-- "a Saturday, Sunday, or legal holiday", given the legal holidays as a list.
§ 311.014(b) -/
def closed (hol : List Day) (d : Day) : Bool := isWeekend d || hol.contains d

/-- The latest day in a list. -/
def latest : List Day → Day
  | [] => ⟨0⟩
  | x :: xs => if latest xs ≤ x then x else latest xs

/-- The last day of a period whose nominal last day is `d`, after § 311.014(b).
The search looks 8 days past the latest holiday, which always reaches a day
that is not closed: see `lastDay_not_closed`. -/
def lastDay (hol : List Day) (d : Day) : Day :=
  d.rollPast (closed hol) (daysBetween d (latest hol) + 8)

/-- The earlier of two days, for "the next regularly scheduled payday". -/
local instance : Min Day := ⟨fun x y => if x ≤ y then x else y⟩

/-- How employment ended. § 61.014(a)–(b) -/
inductive Separation where
  /-- "discharged from employment" (a) -/
  | discharged
  /-- "leaves employment other than by discharge" (b) -/
  | leftOtherwise
  deriving DecidableEq, Repr

/-- An employee's pay schedule, for § 61.011. -/
structure PayFacts where
  /-- Exempt from the overtime provisions of the Fair Labor Standards Act. § 61.011(a) -/
  flsaExempt : Bool := false
  /-- The fewest paydays the schedule puts in any calendar month. § 61.011(a)–(b) -/
  fewestPaydaysInAMonth : Nat := 0
  deriving Repr

/-- One pay period, for § 61.019. -/
structure Period where
  /-- Wages "the employee earns" in the period, in cents. § 61.019(c) -/
  earned : Cents := 0
  /-- Wages the employer paid for the period, in cents. § 61.019(c) -/
  paid : Cents := 0
  /-- Payment of the period's wages was demanded ("after demand"). § 61.019(a)(2), (b)(3) -/
  demanded : Bool := false
  deriving Repr

/-- The facts § 61.019 asks about. -/
structure CrimFacts where
  /-- "at the time of hiring an employee, the employer intends to avoid payment
  of wages owed". (a)(1) -/
  intendedAtHiringToAvoid : Bool := false
  /-- "intends to avoid payment of wages owed to an employee". (b)(1) -/
  intendsToAvoid : Bool := false
  /-- "intends to continue to employ the employee". (b)(2) -/
  intendsToContinueEmploying : Bool := false
  /-- The pay periods of the employment. (a)(2), (b)(3), (c) -/
  periods : List Period := []
  deriving Repr

/-- A wage claim, for § 61.051(c) and § 61.052(b-1). -/
structure Claim where
  /-- "the date the wages claimed became due for payment". § 61.051(c) -/
  dueDay : Day
  /-- The day the claim is filed. § 61.051(c) -/
  filedDay : Day
  deriving Repr

/-- A request for a hearing on a preliminary wage determination order. § 61.054 -/
structure HearingRequest where
  /-- "the date the commission examiner mails the notice" of the order. § 61.054(b) -/
  mailedDay : Day
  /-- The day the request is made. § 61.054(b) -/
  requestDay : Day
  /-- "made in writing". § 61.054(b) -/
  inWriting : Bool := true
  deriving Repr

/-! ## 2. The text, clause by clause -/

/-- § 61.011(a): an FLSA-exempt employee is paid "at least once a month".
**A choice:** "a month" is read as each calendar month, and the schedule is
tested by the fewest paydays any calendar month receives; a rolling month or an
average over the year are other readings the words allow. -/
def s011a (f : PayFacts) : Bool := 1 ≤ f.fewestPaydaysInAMonth

/-- § 61.011(b): any other employee is paid "at least twice a month".
**A choice:** as in `s011a`, each calendar month must receive at least two
paydays. -/
def s011b (f : PayFacts) : Bool := 2 ≤ f.fewestPaydaysInAMonth

/-- § 61.011(a)–(b) together: the rule that governs the employee is met. -/
def payFrequencyOk (f : PayFacts) : Bool := if f.flsaExempt then s011a f else s011b f

/-- § 61.011(c): "If wages are paid twice a month, each pay period must consist
as nearly as possible of an equal number of days." **A choice:** the two
periods cover the month and differ by at most one day, which is as near to
equal as whole days allow. -/
def s011c (monthLength first second : Nat) : Bool :=
  first + second == monthLength && first ≤ second + 1 && second ≤ first + 1

/-- § 61.014(a): a discharged employee is paid in full "not later than the
sixth day after the date the employee is discharged". **A choice:** this is a
period of days, so § 311.014(b) extends it past a weekend or holiday, as for
the claim and hearing deadlines. -/
def s014a (hol : List Day) (discharged : Day) : Day := lastDay hol (discharged.plus 6)

/-- § 61.012(b): "If an employer fails to designate paydays, the employer's
paydays are the first and 15th day of each month." `designated` lists the paydays
the employer designated, empty if it designated none. For such an employer the
result is the 1st and 15th of the month of `d` and of the month after, enough to
hold the next payday from `d`.
**A choice:** an employer has failed to designate only if it designated no
paydays at all; a designation that does not meet § 61.011, as § 61.012(a)
requires, still supplies the paydays. -/
def s012b (designated : List Day) (d : Day) : List Day :=
  if designated.isEmpty then
    let (y, m, _) := d.ymd
    let (y', m') := if m == 12 then (y + 1, 1) else (y, m + 1)
    [date y m 1, date y m 15, date y' m' 1, date y' m' 15]
  else designated

/-- § 61.014(b): one who leaves "other than by discharge" is paid "not later than
the next regularly scheduled payday". `paydays` lists the designated paydays; if
it is empty, § 61.012(b) supplies the 1st and 15th (`s012b`). **A choice:**
"next" is the first scheduled payday strictly after the day the employee leaves;
see `s014bSameDay` and `leaving_on_payday_two_readings`. `none` if a designated
schedule lists no later payday. **A choice:** § 311.014(b) is not applied,
because (b) names a payday, not a period of days; a payday that falls on a
Saturday stays the deadline. -/
def s014b (paydays : List Day) (left : Day) : Option Day :=
  ((s012b paydays left).filter (left < ·)).min?

/-- The other reading of § 61.014(b): a payday on the day the employee leaves counts. -/
def s014bSameDay (paydays : List Day) (left : Day) : Option Day :=
  ((s012b paydays left).filter (left ≤ ·)).min?

/-- § 61.014: the last day for final pay. -/
def finalPayDeadline (hol : List Day) (paydays : List Day) (left : Day) : Separation → Option Day
  | .discharged => some (s014a hol left)
  | .leftOtherwise => s014b paydays left

/-- "fails after demand to pay those wages" ((a)(2), (b)(3)), for one period:
payment was demanded and less was paid than earned. -/
def Period.unpaidAfterDemand (p : Period) : Bool := p.demanded && decide (p.paid < p.earned)

/-- (a)(2), (b)(3): some period's wages went unpaid after demand. -/
def failedAfterDemand (f : CrimFacts) : Bool := f.periods.any Period.unpaidAfterDemand

/-- § 61.019(a): intent at hiring to avoid payment, and failure after demand. -/
def s019a (f : CrimFacts) : Bool := f.intendedAtHiringToAvoid && failedAfterDemand f

/-- § 61.019(b): intent to avoid payment, intent to keep employing, failure after demand. -/
def s019b (f : CrimFacts) : Bool :=
  f.intendsToAvoid && f.intendsToContinueEmploying && failedAfterDemand f

/-- § 61.019(c): "a separate offense under Subsection (b) for each pay period
during which the employee earns wages that the employer fails to pay".
**A choice:** a period counts if its wages were demanded and less was paid than
earned (partial nonpayment counts); the two intents of (b)(1)–(2) are taken as
one finding for the whole employment, not period by period. -/
def s019c (f : CrimFacts) : Nat :=
  if s019b f then (f.periods.filter Period.unpaidAfterDemand).length else 0

/-- § 61.019(d): "a felony of the third degree". -/
def s019d : Grade := .third

/-- § 61.051(c), counted literally: filed "not later than the 180th day after
the date the wages claimed became due". -/
def s051cLiteral (k : Claim) : Bool := k.filedDay ≤ k.dueDay.plus 180

/-- § 61.051(c) with § 311.014(b): the 180th day, extended past a weekend or holiday. -/
def s051c (hol : List Day) (k : Claim) : Bool := k.filedDay ≤ lastDay hol (k.dueDay.plus 180)

/-- § 61.052(b-1): a claim filed later than the § 61.051(c) date is dismissed
"for lack of jurisdiction". -/
def s052b1 (hol : List Day) (k : Claim) : Bool := !s051c hol k

/-- § 61.053(c): a penalty "may not exceed the lesser of (1) the amount of the
wages in question or claimed; or (2) $1,000". **A choice:** one figure stands
for "the wages in question or claimed"; the text does not say which governs if
the amount claimed and the amount found due differ. -/
def s053c (wages : Nat) : Nat := min wages 1_000_00

/-- § 61.053(a)–(c): a penalty may be assessed against the employer ((a)) or the
employee ((b)) only on a finding of bad faith, and within the cap of (c). -/
def s053Allowed (badFaithFound : Bool) (penalty wages : Cents) : Bool :=
  badFaithFound && penalty ≤ s053c wages

/-- § 61.054(b), counted literally: "made in writing not later than the 21st day
after the date the commission examiner mails the notice". -/
def s054bLiteral (r : HearingRequest) : Bool :=
  r.inWriting && r.requestDay ≤ r.mailedDay.plus 21

/-- § 61.054(b) with § 311.014(b): the 21st day, extended past a weekend or
holiday. **A choice:** as for § 61.051(c), nothing in chapter 61 "expressly"
displaces § 311.014(b) (Labor Code § 1.002), so it is applied. The choice
matters: under § 61.055 a late request leaves the order final "for all
purposes". See `day_22_can_be_timely`. -/
def s054b (hol : List Day) (r : HearingRequest) : Bool :=
  r.inWriting && r.requestDay ≤ lastDay hol (r.mailedDay.plus 21)

/-- § 61.055: if neither party timely requests a hearing, the preliminary order
"becomes the final order of the commission for all purposes". -/
def s055 (hol : List Day) (requests : List HearingRequest) : Bool :=
  !(requests.any (s054b hol))

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.LA, "61.001"), (.LA, "61.011"), (.LA, "61.012"), (.LA, "61.014"), (.LA, "61.019"),
   (.LA, "61.051"), (.LA, "61.052"), (.LA, "61.053"), (.LA, "61.054"), (.LA, "61.055"),
   (.LA, "1.002"), (.GV, "311.014"), (.PE, "12.34")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Computation of time -/

/-- § 311.014(b) only lengthens a period. -/
theorem lastDay_ge (hol : List Day) (d : Day) : d ≤ lastDay hol d := Day.le_rollPast _ _ _

/-- A period ending on a business day is not extended. -/
theorem lastDay_open (hol : List Day) (d : Day) (h : closed hol d = false) :
    lastDay hol d = d := by
  simp [lastDay, Day.rollPast, h]

theorem le_latest (l : List Day) (x : Day) (h : x ∈ l) : x ≤ latest l := by
  induction l with
  | nil => cases h
  | cons y ys ih =>
    simp only [latest]
    cases h with
    | head => split <;> simp only [Day.le_def] at * <;> omega
    | tail _ h => have := ih h; split <;> simp only [Day.le_def] at * <;> omega

/-- If the search ends on a closed day, every day it passed was closed. -/
theorem rollPast_closed (closed : Day → Bool) (n : Nat) (d : Day)
    (h : closed (d.rollPast closed n) = true) : ∀ k, k ≤ n → closed (d.plus k) = true := by
  induction n generalizing d with
  | zero => intro k hk; rw [Nat.le_zero.mp hk]; exact h
  | succ n ih =>
    intro k hk
    simp only [Day.rollPast] at h
    split at h
    · rename_i hd
      cases k with
      | zero => exact hd
      | succ j =>
        have := ih (d.plus 1) h j (Nat.le_of_succ_le_succ hk)
        rwa [show (d.plus 1).plus j = d.plus (j + 1) from
          congrArg LawCore.Day.mk (by simp only [Day.plus]; omega)] at this
    · rename_i hd; simp_all

/-- **§ 311.014(b) always lands on a business day**: the extended last day is
never a Saturday, Sunday or listed holiday, so the bounded search in `lastDay`
is never cut short. -/
theorem lastDay_not_closed (hol : List Day) (d : Day) : closed hol (lastDay hol d) = false := by
  cases hc : closed hol (lastDay hol d) with
  | false => rfl
  | true =>
    exfalso
    have all := rollPast_closed _ _ d hc
    simp only [daysBetween] at all
    -- a Monday after every holiday, within the search window
    obtain ⟨m, hm1, hm2, hm3⟩ : ∃ m : Nat, d.n ≤ m ∧ (latest hol).n + 1 ≤ m ∧
        (m = d.n ∨ m = (latest hol).n + 1) :=
      ⟨max d.n ((latest hol).n + 1), by omega, by omega, by omega⟩
    obtain ⟨x, hx1, hx2, hmon⟩ : ∃ x : Nat, m ≤ x ∧ x ≤ m + 6 ∧ (x + 2) % 7 = 0 :=
      ⟨m + (7 - (m + 2) % 7) % 7, by omega, by omega, by omega⟩
    have hcl := all (x - d.n) (by omega)
    rw [show d.plus (x - d.n) = ⟨x⟩ from congrArg LawCore.Day.mk (by omega)] at hcl
    simp [closed, isWeekend, Day.weekday, hmon] at hcl
    have := le_latest _ _ hcl
    simp only [Day.le_def] at this
    omega

/-! ### § 61.011: how often -/

/-- The rule for non-exempt employees is the stricter: a schedule that meets
(b) meets (a). -/
theorem s011b_implies_s011a (f : PayFacts) (h : s011b f = true) : s011a f = true := by
  simp [s011a, s011b] at *
  omega

/-- A monthly payroll is lawful for an exempt employee and unlawful for anyone else. -/
theorem monthly_pay_depends_on_exemption :
    payFrequencyOk { flsaExempt := true, fewestPaydaysInAMonth := 1 } = true ∧
    payFrequencyOk { flsaExempt := false, fewestPaydaysInAMonth := 1 } = false := by decide

/-- A biweekly payroll always puts two paydays in every calendar month: whatever
day a month of at least 28 days starts on, some payday `p` (every 14th day, so
`p.n % 14` is always the same `r`) falls in it, and so does the 14th day after it. So biweekly pay meets (b). -/
theorem biweekly_two_paydays_each_month (start : Day) (len r : Nat) (hlen : 28 ≤ len) (hr : r < 14) :
    ∃ p : Day, start ≤ p ∧ p.plus 14 < start.plus len ∧ p.n % 14 = r := by
  refine ⟨start.plus ((r + 14 - start.n % 14) % 14), ?_, ?_, ?_⟩ <;>
    simp only [Day.le_def, Day.lt_def, Day.plus] <;> omega

/-- (c) can always be met: every month splits into two periods differing by at most a day. -/
theorem s011c_satisfiable (n : Nat) : s011c n (n / 2) (n - n / 2) = true := by
  simp [s011c]
  omega

/-- (c) rejects a split further from equal than a day: 10 and 20 days in a
30-day month fail, 15 and 15 pass. -/
example : s011c 30 10 20 = false ∧ s011c 30 15 15 = true ∧ s011c 31 15 16 = true := by decide

/-! ### § 61.014: final pay -/

/-- A discharged employee may wait at least six days, never fewer. -/
theorem discharge_at_least_six (hol : List Day) (d : Day) : d.plus 6 ≤ s014a hol d :=
  lastDay_ge hol _

/-- **Discharge versus quitting.** With paydays on Fridays (6 and 20 March 2026)
and no holidays, an employee who leaves on Monday, 2 March, is owed final pay by
6 March if she quits but by 9 March if discharged (8 March is a Sunday). -/
theorem quitting_can_be_paid_sooner :
    finalPayDeadline [] [date 2026 3 6, date 2026 3 20] (date 2026 3 2) .leftOtherwise
      = some (date 2026 3 6) ∧
    finalPayDeadline [] [date 2026 3 6, date 2026 3 20] (date 2026 3 2) .discharged
      = some (date 2026 3 9) := by decide

/-- The other way: leaving on Monday, 9 March, she is owed pay by 16 March if
discharged (15 March is a Sunday) but not until 20 March if she quits. -/
theorem quitting_can_be_paid_later :
    finalPayDeadline [] [date 2026 3 6, date 2026 3 20] (date 2026 3 9) .leftOtherwise
      = some (date 2026 3 20) ∧
    finalPayDeadline [] [date 2026 3 6, date 2026 3 20] (date 2026 3 9) .discharged
      = some (date 2026 3 16) := by decide

/-- **"The next regularly scheduled payday" has two readings when the employee
leaves on a payday.** Leaving on 6 March, a payday: that day, or 20 March. -/
theorem leaving_on_payday_two_readings :
    s014bSameDay [date 2026 3 6, date 2026 3 20] (date 2026 3 6) = some (date 2026 3 6) ∧
    s014b [date 2026 3 6, date 2026 3 20] (date 2026 3 6) = some (date 2026 3 20) := by decide

/-! ### § 61.012(b): no designated paydays -/

-- Quitting on Monday, 2 March 2026, with no designated paydays: final pay is due 15 March (a Sunday;
-- a named payday is not extended).
#guard finalPayDeadline [] [] (date 2026 3 2) .leftOtherwise = some (date 2026 3 15)
-- Leaving on the 15th: 1 April on the strictly-after reading, that day on the other.
#guard s014b [] (date 2026 3 15) = some (date 2026 4 1)
#guard s014bSameDay [] (date 2026 3 15) = some (date 2026 3 15)
-- After 15 December the next default payday is 1 January.
#guard s014b [] (date 2026 12 20) = some (date 2027 1 1)
-- Designated paydays displace the default.
#guard s012b [date 2026 3 6, date 2026 3 20] (date 2026 3 2) = [date 2026 3 6, date 2026 3 20]

/-! ### § 61.019: criminal nonpayment -/

/-- Neither offense is narrower than the other: (a) needs no intent to keep the
employee, (b) needs no intent formed at hiring. -/
theorem a_and_b_independent :
    (∃ f : CrimFacts, s019a f = true ∧ s019b f = false) ∧
    (∃ f : CrimFacts, s019b f = true ∧ s019a f = false) :=
  ⟨⟨{ intendedAtHiringToAvoid := true, periods := [{ earned := 500_00, demanded := true }] },
    by decide⟩,
   ⟨{ intendsToAvoid := true, intendsToContinueEmploying := true,
      periods := [{ earned := 500_00, demanded := true }] }, by decide⟩⟩

/-- Without a demand there is no offense under (a) or (b), however much is unpaid. -/
theorem no_offense_without_demand (f : CrimFacts) (h : ∀ p ∈ f.periods, p.demanded = false) :
    s019a f = false ∧ s019b f = false ∧ s019c f = 0 := by
  have hf : failedAfterDemand f = false := by
    simp only [failedAfterDemand, List.any_eq_false, Period.unpaidAfterDemand]
    intro p hp
    simp [h p hp]
  simp [s019a, s019b, s019c, hf]

/-- **One nonpayment can meet both (a) and (b), and (c) counts only under (b).**
An employer who meant from hiring to avoid paying, keeps the employee on, and
after demand shorts three pay periods (and shorts a fourth for which no demand
was made) commits three offenses under (b) by (c); how many it commits under (a)
the section does not say. -/
theorem a_and_b_overlap :
    ∃ f : CrimFacts, s019a f = true ∧ s019b f = true ∧ s019c f = 3 :=
  ⟨{ intendedAtHiringToAvoid := true, intendsToAvoid := true,
     intendsToContinueEmploying := true,
     periods := [{ earned := 800_00, paid := 800_00, demanded := true },
                 { earned := 800_00, demanded := true },
                 { earned := 800_00, paid := 500_00, demanded := true },
                 { earned := 800_00, demanded := true },
                 { earned := 800_00 }] }, by decide⟩

/-- Each offense is a third degree felony: two to ten years and a fine up to $10,000
(Penal Code § 12.34, through `TxLaw.Rules.Core`). -/
theorem s019_punishment :
    s019d.isFelony = true ∧ minConfinement s019d = .years 2 ∧
    maxConfinement s019d = .years 10 ∧ maxFine s019d = 10_000 := by decide

/-! ### §§ 61.051–61.052: the 180-day claim deadline -/

/-- A claim filed on the 180th day is always timely. -/
theorem day_180_timely (hol : List Day) (due : Day) :
    s052b1 hol { dueDay := due, filedDay := due.plus 180 } = false := by
  simp [s052b1, s051c, lastDay_ge]

/-- **A claim filed on day 181 is dismissed** for lack of jurisdiction, when the
180th day is not a Saturday, Sunday or legal holiday. -/
theorem day_181_dismissed (hol : List Day) (due : Day) (h : closed hol (due.plus 180) = false) :
    s052b1 hol { dueDay := due, filedDay := due.plus 181 } = true := by
  simp only [s052b1, s051c, lastDay_open hol _ h, Bool.not_eq_true', decide_eq_false_iff_not]
  exact Nat.not_succ_le_self _

/-- But when the 180th day is a Sunday, § 311.014(b) makes a day-181 filing
timely, though it is late on a literal count. (Due Tuesday, 3 March 2026; the 180th
day after is Sunday, 30 August.) -/
theorem day_181_can_be_timely :
    s051cLiteral { dueDay := date 2026 3 3, filedDay := date 2026 8 31 } = false ∧
    s052b1 [] { dueDay := date 2026 3 3, filedDay := date 2026 8 31 } = false := by decide

/-- § 311.014(b) never makes a claim late that the literal count makes timely. -/
theorem literal_timely_is_timely (hol : List Day) (k : Claim) (h : s051cLiteral k = true) :
    s051c hol k = true := by
  simp [s051cLiteral, s051c] at *
  exact Nat.le_trans h (lastDay_ge hol _)

/-- A later filing is never more timely. -/
theorem filing_later_never_helps (hol : List Day) (due a b : Day) (hab : a ≤ b)
    (h : s051c hol { dueDay := due, filedDay := b } = true) :
    s051c hol { dueDay := due, filedDay := a } = true := by
  simp [s051c] at *
  exact Nat.le_trans hab h

/-! ### § 61.053: the penalty cap -/

/-- The cap never exceeds $1,000. -/
theorem cap_le_1000 (w : Cents) : s053c w ≤ 1_000_00 := Nat.min_le_right _ _

/-- The cap never exceeds the wages. -/
theorem cap_le_wages (w : Cents) : s053c w ≤ w := Nat.min_le_left _ _

/-- Any penalty allowed is at most the wages and at most $1,000, against an
employer or an employee alike. -/
theorem allowed_penalty_bounded (bf : Bool) (p w : Nat) (h : s053Allowed bf p w = true) :
    p ≤ w ∧ p ≤ 1_000_00 := by
  simp only [s053Allowed, Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨Nat.le_trans h.2 (cap_le_wages w), Nat.le_trans h.2 (cap_le_1000 w)⟩

/-- At or above $1,000 of wages, the cap is exactly $1,000; below it, the wages. -/
theorem cap_cases (w : Nat) :
    (1_000_00 ≤ w → s053c w = 1_000_00) ∧ (w ≤ 1_000_00 → s053c w = w) := by
  simp only [s053c, Nat.min_def]
  constructor <;> intro h <;> split <;> omega

/-- More wages in question never lowers the cap. -/
theorem cap_monotone (v w : Nat) (h : v ≤ w) : s053c v ≤ s053c w := by
  simp only [s053c, Nat.min_def]
  split <;> split <;> omega

/-! ### §§ 61.054–61.055: the 21-day hearing request -/

/-- A request on the 21st day after mailing is timely whatever the calendar. -/
theorem day_21_timely (hol : List Day) (m : Day) :
    s054b hol { mailedDay := m, requestDay := m.plus 21 } = true := by
  simp [s054b, lastDay_ge]

/-- A request on the 22nd day, when the 21st is a business day, comes too late,
and if it is the only request the preliminary order becomes final. -/
theorem day_22_too_late (hol : List Day) (m : Day) (h : closed hol (m.plus 21) = false) :
    s055 hol [{ mailedDay := m, requestDay := m.plus 22 }] = true := by
  have hn : ¬ m.plus 22 ≤ m.plus 21 := Nat.not_succ_le_self _
  simp [s055, s054b, lastDay_open hol _ h, hn]

/-- A timely request by either party keeps the order from becoming final, even
if the other party's request is late. § 61.054(a), § 61.055 -/
example : s055 [] [{ mailedDay := date 2026 3 2, requestDay := date 2026 4 1 },
                   { mailedDay := date 2026 3 2, requestDay := date 2026 3 12 }]
    = false := by decide

/-- **When the 21st day is a Sunday, a request on the 22nd is timely** under
§ 311.014(b), though late on a literal count; the choice in `s054b` decides
whether the order becomes final under § 61.055. (Mailed Sunday, 1 March 2026; the
21st day is Sunday, 22 March, the 22nd Monday, 23 March.) -/
theorem day_22_can_be_timely :
    s054bLiteral { mailedDay := date 2026 3 1, requestDay := date 2026 3 23 } = false ∧
    s054b [] { mailedDay := date 2026 3 1, requestDay := date 2026 3 23 } = true ∧
    s055 [] [{ mailedDay := date 2026 3 1, requestDay := date 2026 3 23 }] = false := by decide

/-! ### Worked cases -/

-- $350 of wages: the penalty may be at most $350.
example : s053c 350_00 = 350_00 := by simp [s053c]
-- $4,200 of wages: at most $1,000.
example : s053c 4_200_00 = 1_000_00 := by simp [s053c]
-- A $1,200 penalty on $4,200 of wages, bad faith found: over the cap.
example : s053Allowed true 1_200_00 4_200_00 = false := by simp [s053Allowed, s053c]
-- Discharged on Wednesday, 4 March 2026: the sixth day is Tuesday, 10 March; no extension.
example : s014a [] (date 2026 3 4) = date 2026 3 10 := by decide
-- Discharged on Monday, 12 January 2026: the sixth day is Sunday the 18th and Monday the 19th is
-- a holiday (Martin Luther King, Jr., Day), so Tuesday the 20th.
example : s014a [date 2026 1 19] (date 2026 1 12) = date 2026 1 20 := by decide

namespace CaseLaw

/-- `s051c`, `s054b`, `s014a` and `day_181_can_be_timely`, `day_22_can_be_timely` depend on this. -/
def weekendExtensionApplies : OpenQuestion where
  sections := [(.LA, "61.051"), (.LA, "61.054"), (.LA, "61.014"), (.LA, "1.002"), (.GV, "311.014")]
  question := "Does Gov't Code § 311.014(b), applied by Labor Code § 1.002 'except as otherwise \
    expressly provided', extend the 180-day claim deadline of § 61.051(c) (called 'a matter of \
    jurisdiction'), the 21-day hearing-request deadline of § 61.054(b) and the six-day final-pay \
    deadline of § 61.014(a) when the last day is a Saturday, Sunday or legal holiday?"
  assumed := "Yes, for all three (`s051c`, `s054b`, `s014a`); the literal counts are kept as \
    `s051cLiteral` and `s054bLiteral`."

/-- `s014b` and `finalPayDeadline` depend on this. -/
def paydayDeadlineNotExtended : OpenQuestion where
  sections := [(.LA, "61.014"), (.GV, "311.014")]
  question := "When the 'next regularly scheduled payday' of § 61.014(b) falls on a Saturday, \
    Sunday or legal holiday, does § 311.014(b) move the deadline to the next business day?"
  assumed := "No: (b) names a payday, not a period of days, so the payday itself is the \
    deadline (`s014b`)."

/-- `s014b`, `s014bSameDay` and `leaving_on_payday_two_readings` depend on this. -/
def nextPaydayStrictlyAfter : OpenQuestion where
  sections := [(.LA, "61.014")]
  question := "Under § 61.014(b), if an employee leaves other than by discharge on a regularly \
    scheduled payday, is that day or the following payday 'the next regularly scheduled payday'?"
  assumed := "The first scheduled payday strictly after the day the employee leaves (`s014b`); \
    the same-day reading is `s014bSameDay`."

/-- `s012b`, and through it `s014b`, `s014bSameDay` and `finalPayDeadline`, depend on this. -/
def unlawfulDesignation : OpenQuestion where
  sections := [(.LA, "61.012"), (.LA, "61.011")]
  question := "Has an employer whose designated paydays do not meet § 61.011 (for example one \
    payday a month for a non-exempt employee) failed 'to designate paydays', so that § 61.012(b) \
    makes its paydays the 1st and 15th?"
  assumed := "No: the default applies only when no paydays were designated (`s012b`)."

/-- `s011a`, `s011b` and `payFrequencyOk` depend on this. -/
def monthIsCalendarMonth : OpenQuestion where
  sections := [(.LA, "61.011")]
  question := "In § 61.011(a)-(b), is 'at least once a month' / 'at least twice a month' \
    measured per calendar month, per rolling month, or as an average over the year?"
  assumed := "Per calendar month: every calendar month must receive the required number of \
    paydays (`s011a`, `s011b`, via `fewestPaydaysInAMonth`)."

/-- `s011c` depends on this. -/
def nearlyEqualPeriods : OpenQuestion where
  sections := [(.LA, "61.011")]
  question := "Under § 61.011(c), when are two semimonthly pay periods 'as nearly as possible' \
    of an equal number of days?"
  assumed := "When they together cover the month and differ by at most one day (`s011c`)."

/-- `s019c` depends on this. -/
def partialNonpaymentCounts : OpenQuestion where
  sections := [(.LA, "61.019")]
  question := "Under § 61.019(c), does a pay period count as one 'during which the employee \
    earns wages that the employer fails to pay' when the employer paid part but not all of the \
    wages earned, and must the (b)(3) demand be made for that period's wages?"
  assumed := "Yes to both: a period counts when its wages were demanded and less was paid than \
    earned (`Period.unpaidAfterDemand`, `s019c`)."

/-- `s019b` and `s019c` depend on this. -/
def intentsFoundOnce : OpenQuestion where
  sections := [(.LA, "61.019")]
  question := "For the separate offenses of § 61.019(c), must the intents of (b)(1) and (b)(2) \
    be proved for each pay period, or once for the employment?"
  assumed := "Once for the whole employment (`CrimFacts.intendsToAvoid`, \
    `CrimFacts.intendsToContinueEmploying`, `s019c`)."

/-- `s053c` and `s053Allowed` depend on this. -/
def wagesInQuestionOrClaimed : OpenQuestion where
  sections := [(.LA, "61.053")]
  question := "Under § 61.053(c)(1), when the wages claimed and the wages found to be in \
    question differ, which amount caps the administrative penalty?"
  assumed := "The text is treated as naming one figure, supplied as the single input to \
    `s053c`; which of the two amounts it is, is left to the caller."

theorem weekendExtensionApplies_settled : Settled weekendExtensionApplies := sorry
theorem paydayDeadlineNotExtended_settled : Settled paydayDeadlineNotExtended := sorry
theorem nextPaydayStrictlyAfter_settled : Settled nextPaydayStrictlyAfter := sorry
theorem unlawfulDesignation_settled : Settled unlawfulDesignation := sorry
theorem monthIsCalendarMonth_settled : Settled monthIsCalendarMonth := sorry
theorem nearlyEqualPeriods_settled : Settled nearlyEqualPeriods := sorry
theorem partialNonpaymentCounts_settled : Settled partialNonpaymentCounts := sorry
theorem intentsFoundOnce_settled : Settled intentsFoundOnce := sorry
theorem wagesInQuestionOrClaimed_settled : Settled wagesInQuestionOrClaimed := sorry

end CaseLaw

end TxLaw.Rules.LA.PaydayLawDeadlines
