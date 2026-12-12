import TxLaw.Rules.Core

/-!
# Insurance Code §§ 1101.005, .006, .008, .009, .011, .053: required provisions of a life policy

From the official text as downloaded (current through the 89th Legislature,
2025). Modelled: the grace period (§ 1101.005(a)); incontestability after two
years "during the lifetime of the insured" (§ 1101.006); the amount payable when
age was understated (§ 1101.008); policy loans — exempt policies, when the
company must lend and how much, when failure to repay may not void the policy,
deferral, extra prerequisites (§ 1101.009); settlement within two months of
proof, and private placement contracts (§ 1101.011); the two-year floor on a
contractual limitations period (§ 1101.053); and a check for a policy form.

Months are counted as Government Code § 311.014(c) says (applied by Insurance
Code § 30.002): to "the same numerical day in the concluding month", or its last
day if shorter; a "year" is "12 consecutive months" (§ 311.005(12)). So one
month is 28 to 31 days, by the day it starts. Money is in cents.

Stated, not settled quietly: § 1101.008 speaks only of age "understated"
(`overstated_age_is_not_addressed`). Recorded as a choice (`CaseLaw.monthInDays`):
a provision in days is measured against calendar months from the actual date,
with no allowance under § 1101.002(a) ("substantially the same"); under that
reading a 30-day grace period passes on some due dates and not others
(`thirty_day_grace_depends_on_the_date`), and the day counts that pass on every
date are found by `grace_days_always_iff` and the like. § 1101.011(a) runs from
"the date of receipt of proof of" both the death "and" the claimant's right,
which is the later receipt (`a_clock`; `conjunction_matters`).

Not modelled: which policies the subchapters reach (§§ 1101.001, 1101.051,
1101.052); § 1101.002 ("substantially the same"; single premium policies);
§ 1101.005(a)(2)(A) and (b); the amounts § 1101.009(c)(2)–(3) let the company
deduct; what "cash value", "properly assigned" or "a specified interest rate"
are; lapse and reinstatement; § 311.014(b) (weekends, holidays). Not legal advice.
-/

namespace TxLaw.Rules.IN.LifePolicyRequiredProvisions

/-! ## 1. Types -/

inductive Month where
  | jan | feb | mar | apr | may | jun | jul | aug | sep | oct | nov | dec
  deriving DecidableEq, Repr

def Month.succ : Month → Month
  | .jan => .feb | .feb => .mar | .mar => .apr | .apr => .may | .may => .jun | .jun => .jul
  | .jul => .aug | .aug => .sep | .sep => .oct | .oct => .nov | .nov => .dec | .dec => .jan

def Month.num : Month → Nat
  | .jan => 1 | .feb => 2 | .mar => 3 | .apr => 4 | .may => 5 | .jun => 6
  | .jul => 7 | .aug => 8 | .sep => 9 | .oct => 10 | .nov => 11 | .dec => 12

def Month.ofNum (m : Nat) : Month :=
  [.jan, .feb, .mar, .apr, .may, .jun, .jul, .aug, .sep, .oct, .nov, .dec].getD (m - 1) .dec

/-- A month of a particular year. -/
structure YM where
  year : Nat
  month : Month
  deriving DecidableEq, Repr

def YM.len (s : YM) : Nat := daysInMonth s.year s.month.num

def YM.next : YM → YM
  | ⟨y, .dec⟩ => ⟨y + 1, .jan⟩
  | ⟨y, m⟩ => ⟨y, m.succ⟩

/-- The month `n` months later. -/
def YM.adv (s : YM) : Nat → YM
  | 0 => s
  | n + 1 => s.next.adv n

/-- Days in the `n` months beginning with `s`. -/
def spanDays (s : YM) : Nat → Nat
  | 0 => 0
  | n + 1 => s.len + spanDays s.next n

/-- A calendar date as year, month and day. Theorems that range over dates assume
`valid`. The months of § 311.014(c) are counted on these (`monthsDays`) rather than
with Core's `plusMonths`, because the theorems that bound them (`calendar_bounds`
and those built on it) range over every date, and Core has no lemmas about
`Day.ymd` and `date` to carry them over. -/
structure Date where
  ym : YM
  day : Nat
  deriving DecidableEq, Repr

def Date.valid (d : Date) : Bool := 1 ≤ d.day && d.day ≤ d.ym.len

/-- The year, month and day of a `Day`. -/
def Date.ofDay (x : Day) : Date := ⟨⟨x.ymd.1, Month.ofNum x.ymd.2.1⟩, x.ymd.2.2⟩

example : Date.ofDay (date 2024 2 29) = ⟨⟨2024, .feb⟩, 29⟩ ∧ (Date.ofDay (date 2024 2 29)).valid = true := by
  decide

/-- How a policy states a length of time. -/
inductive Span where
  | days (n : Nat) | months (n : Nat) | years (n : Nat)
  deriving DecidableEq, Repr

/-- Kinds of policy, for § 1101.009(a). `other` is any kind (a) does not list. -/
inductive Kind where
  | other
  /-- (a)(1) -/
  | term
  /-- (a)(2)(A)–(B): a pure endowment contract, original or in exchange. -/
  | pureEndowment
  /-- (a)(3): no cash or nonforfeiture values, and meets § 884.403(b). -/
  | noCashValue884
  deriving DecidableEq, Repr

/-- Grounds of contest. § 1101.006 -/
inductive Ground where
  /-- (a): "except for nonpayment of premiums" -/
  | nonpayment
  /-- (b): "policy conditions relating to naval and military service in a time of war" -/
  | militaryServiceInWar
  /-- Anything else, such as a misstatement in the application. -/
  | other
  deriving DecidableEq, Repr

/-- A contest of a policy. § 1101.006 -/
structure Contest where
  /-- (a): "its date of issue". -/
  issued : Day
  /-- The day the policy is contested. -/
  contested : Day
  /-- (a): "during the lifetime of the insured": the day the insured died; `none`
  while the insured lives. -/
  died : Option Day := none
  /-- (a)–(b): the ground on which the policy is contested. -/
  ground : Ground
  /-- (b): the policy keeps the military service exception, "at the option of the company". -/
  militaryClause : Bool := false
  deriving DecidableEq, Repr

/-- A request for a policy loan. § 1101.009(b) -/
structure Loan where
  /-- (a) -/
  kind : Kind := .other
  /-- (b), (c)(4): "the policy's cash value". -/
  cashValue : Cents
  /-- (b): "any dividend additions to the policy". -/
  dividendAdditions : Cents := 0
  /-- (b)(1) -/
  inForce : Bool := true
  /-- (b)(2): full years for which premiums have been paid. -/
  fullYearsPaid : Nat
  /-- (b)(3) -/
  properlyAssigned : Bool := true
  /-- (b): the amount asked for; "at the policy owner's option, an amount less than that sum". -/
  requested : Cents
  deriving DecidableEq, Repr

/-- The loan provision of a policy form. § 1101.009(b)–(e) -/
structure LoanClause where
  /-- (b): there is a loan provision at all. -/
  provided : Bool := true
  /-- (b)(2): full years of premiums the policy demands before a loan. -/
  yearsBeforeLoan : Nat := 3
  /-- (b): lends up to the cash value plus dividend additions. -/
  lendsFullSum : Bool := true
  /-- (c)(1): "a policy loan is secured only by the policy". -/
  securedOnlyByPolicy : Bool := true
  /-- (c)(2): "the company may deduct from a policy loan the sum of the amount of
  existing debt on the policy and the balance of unpaid premiums for the current
  policy year". -/
  statesDeduction : Bool := true
  /-- (c)(3): "the company may collect in advance interest on the policy loan to the
  end of the current policy year". -/
  statesAdvanceInterest : Bool := true
  /-- (c)(4): not void while the amount owed is below the cash value. -/
  voidOnlyAtCashValue : Bool := true
  /-- (d): the longest deferral the policy reserves. -/
  deferral : Option Span := none
  /-- (e): a prerequisite "not required or authorized by this section". -/
  otherPrerequisite : Bool := false
  deriving DecidableEq, Repr

/-- The provisions of a policy form these sections ask about. -/
structure Policy where
  /-- § 1101.009(a): the kind of policy, for the loan exemptions. -/
  kind : Kind := .other
  /-- § 1101.005(a)(1) -/
  grace : Span := .months 1
  /-- § 1101.006(a): the contestable period stated. -/
  contestable : Span := .years 2
  /-- § 1101.006: reserves a ground of contest outside (a) and (b), such as fraud. -/
  otherContestGround : Bool := false
  /-- § 1101.008 -/
  ageProvision : Bool := true
  /-- § 1101.009 -/
  loan : LoanClause := {}
  /-- § 1101.011(a): the time within which settlement is promised. -/
  settlement : Span := .months 2
  /-- § 1101.053: a contractual limitations period, if any. -/
  limitation : Option Span := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Government Code § 311.014(c): `n` months from `d` end "on the same numerical
day in the concluding month", or "on the last day of that month" if it has fewer
days. The number of days from `d` to that day; § 311.014(a) excludes the first. -/
def monthsDays (d : Date) (n : Nat) : Nat :=
  spanDays d.ym n + min d.day (d.ym.adv n).len - d.day

/-- A stated length in days, counted from `d`. A year is 12 months (§ 311.005(12)). -/
def Span.daysFrom (d : Date) : Span → Nat
  | .days n => n
  | .months n => monthsDays d n
  | .years n => monthsDays d (12 * n)

def atLeast (c : Span) (k : Nat) (d : Date) : Bool := monthsDays d k ≤ c.daysFrom d
def atMost (c : Span) (k : Nat) (d : Date) : Bool := c.daysFrom d ≤ monthsDays d k

/-- § 1101.005(a)(1): "a grace period of at least one month for the payment of
each premium after the first payment", from the due date `due`. **A choice:** a
provision in days is tested against the calendar month from the due date
(§ 311.014(c)), with no allowance under § 1101.002(a); see `CaseLaw.monthInDays`. -/
def a1_grace (grace : Span) (due : Date) : Bool := atLeast grace 1 due

/-- § 1101.005(a)(2)(B): if the insured dies in the grace period, "the overdue
premium will be deducted from any settlement", if the policy so provides. -/
def a2B_settlement (face overdue : Cents) (deducts : Bool) : Cents :=
  if deducts then face - overdue else face

/-- § 1101.006(a): days from the date of issue to the contest that passed "during the
lifetime of the insured" (§ 311.014(a): the first day excluded). -/
def lifetimeDays (c : Contest) : Nat :=
  match c.died with
  | none => daysBetween c.issued c.contested
  | some dd => min (daysBetween c.issued c.contested) (daysBetween c.issued dd)

/-- § 1101.006(a): "in force for two years from its date of issue during the
lifetime of the insured"; two years are 24 months (§ 311.005(12)). Under
§ 311.014(c) the 24 months end on day `monthsDays issued 24`, and under
§ 311.014(a) that last day is included in the period, so the policy has been in
force two years only once that day is past: incontestable from the next day on.
This matches how the file treats the last day of the grace, settlement and
limitations periods (an act on the last day is inside the period). -/
def a_incontestable (c : Contest) : Bool := monthsDays (Date.ofDay c.issued) 24 < lifetimeDays c

/-- § 1101.006(a)–(b), the statutory floor: nonpayment may always be raised;
military service in war if the policy keeps (b); anything else only until (a). -/
def mayContest (c : Contest) : Bool :=
  match c.ground with
  | .nonpayment => true
  | .militaryServiceInWar => c.militaryClause || !a_incontestable c
  | .other => !a_incontestable c

/-- Premium rates: cents of premium per $1,000 of insurance, by age. Rates are
assumed positive: with a rate of 0, `Nat` division gives 0, which means nothing. -/
abbrev Rates := Nat → Nat

/-- What a premium buys at an age, in cents, rounded down (a modelling convention). -/
def purchases (rate : Rates) (premium : Cents) (age : Nat) : Cents :=
  premium * 1_000_00 / rate age

/-- § 1101.008: "if the age of an insured has been understated, the amount
payable ... is the amount that the premium paid would have purchased if the
insured's age had been stated correctly". `none`: the section does not speak. -/
def s008 (rate : Rates) (premium : Cents) (statedAge trueAge : Nat) : Option Cents :=
  if statedAge < trueAge then some (purchases rate premium trueAge) else none

/-- § 1101.009(a)(1)–(3): "not required to comply with this section". -/
def a_exempt (k : Kind) : Bool := k != .other

/-- § 1101.009(b)(1)–(3): in force, premiums paid "for at least three full
years", "properly assigned". -/
def b_conditions (l : Loan) : Bool := l.inForce && 3 ≤ l.fullYearsPaid && l.properlyAssigned

/-- § 1101.009(b): "the sum of the policy's cash value and any dividend additions". -/
def b_sum (l : Loan) : Cents := l.cashValue + l.dividendAdditions

/-- § 1101.009(b): the company must lend what is asked, up to the sum. -/
def b_mustLend (l : Loan) : Bool :=
  !a_exempt l.kind && b_conditions l && l.requested ≤ b_sum l

/-- § 1101.009(c)(4): failure to repay "does not void the policy until the total
amount owed under the loan equals or exceeds the policy's cash value". `true`
while voiding is barred; it does not say the policy is then void. -/
def c4_voidBarred (owed cashValue : Cents) : Bool := owed < cashValue

/-- § 1101.009(d): a deferral "for a period not to exceed six months after the
date the application for the loan is made", the application made on `applied`. -/
def d_deferral (c : Span) (applied : Date) : Bool := atMost c 6 applied

/-- § 1101.011(a)(1)–(2): "the date of receipt of proof of: (1) the death; and
(2) the right of the claimant". One date, for proof of both, joined by "and":
there is no such date until the later proof is received, so the clock starts
at the later receipt. -/
def a_clock (deathProof rightProof : Day) : Day := ⟨max deathProof.n rightProof.n⟩

/-- § 1101.011(a): the last day for settlement, "two months after the date of
receipt of proof", that date being `proof`. -/
def a_lastDay (proof : Day) : Day := proof.plus (monthsDays (Date.ofDay proof) 2)

/-- § 1101.011(a): settlement on `paid` is "not later than two months after the date
of receipt of proof". -/
def a_timely (proof paid : Day) : Bool := paid ≤ a_lastDay proof

/-- § 1101.011(a), for a policy form: the promised time to settle is "not later
than two months after" the date of receipt of proof, that date being `proof`. -/
def a_promiseOK (c : Span) (proof : Date) : Bool := atMost c 2 proof

/-- § 1101.011(b)(2): the due day of the portion "attributable to separate
account assets" only. `electsSubsecB`: the contract is a private placement
contract "issued under Section 1152.110" and it does provide what (b) says it
"may provide"; then that portion is due when the assets "are converted to
cash", "which may be a period longer than the two-month period". Otherwise
(and for every other portion of any contract) (a)'s two months apply. -/
def b_separateAccountDue (electsSubsecB : Bool) (proof converted : Day) : Day :=
  if electsSubsecB then converted else a_lastDay proof

/-- § 1101.053: no provision limiting suit "to a period of less than two years
after the date the cause of action accrues". -/
def s053 (limitation : Option Span) (accrued : Date) : Bool :=
  match limitation with
  | none => true
  | some c => atLeast c 24 accrued

/-! ### A check for a policy form

A form is written before any due date is known, so a provision in days must work
on every date. The thresholds (31, 59, 181, 730, 731 days) are the bounds proved
in `calendar_bounds`; for 31, 59 and 731 days `grace_days_always_iff` and the
like show no smaller (or larger) count would do. -/

/-- At least `k` months on every date, `ceil` being the most days `k` months last. -/
def surelyAtLeast (c : Span) (k ceil : Nat) : Bool :=
  match c with
  | .days n => ceil ≤ n
  | .months n => k ≤ n
  | .years n => k ≤ 12 * n

/-- At most `k` months on every date, `floor` being the fewest days `k` months last. -/
def surelyAtMost (c : Span) (k floor : Nat) : Bool :=
  match c with
  | .days n => n ≤ floor
  | .months n => n ≤ k
  | .years n => 12 * n ≤ k

/-- § 1101.009(b)–(e) for a loan clause. -/
def loanOK (k : Kind) (l : LoanClause) : Bool :=
  a_exempt k ||
    (l.provided && l.yearsBeforeLoan ≤ 3 && l.lendsFullSum
      && l.securedOnlyByPolicy && l.statesDeduction && l.statesAdvanceInterest
      && l.voidOnlyAtCashValue && !l.otherPrerequisite
      && (match l.deferral with | none => true | some c => surelyAtMost c 6 181))

/-- The whole check. § 1101.006(a) is met by a stated period of at most two years
(a shorter one still makes a policy in force two years incontestable) that
excepts nothing outside (a) and (b). -/
def complies (p : Policy) : Bool :=
  surelyAtLeast p.grace 1 31
    && surelyAtMost p.contestable 24 730 && !p.otherContestGround
    && p.ageProvision && loanOK p.kind p.loan
    && surelyAtMost p.settlement 2 59
    && (match p.limitation with | none => true | some c => surelyAtLeast c 24 731)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.IN, "1101.001"), (.IN, "1101.002"), (.IN, "1101.005"), (.IN, "1101.006"),
   (.IN, "1101.008"), (.IN, "1101.009"), (.IN, "1101.011"), (.IN, "1101.051"),
   (.IN, "1101.052"), (.IN, "1101.053"), (.IN, "884.402"), (.IN, "884.403"),
   (.IN, "1152.110"), (.IN, "30.002"), (.GV, "311.005"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The calendar -/

theorem leap_spaced (y : Nat) (h : isLeapYear y = true) : isLeapYear (y + 1) = false := by
  simp [isLeapYear] at *
  omega

theorem spanDays_add (s : YM) (a b : Nat) :
    spanDays s (a + b) = spanDays s a + spanDays (s.adv a) b := by
  induction a generalizing s with
  | zero => simp [spanDays, YM.adv]
  | succ a ih => rw [Nat.add_right_comm, spanDays, spanDays, ih, YM.adv]; omega

theorem adv_add (s : YM) (a b : Nat) : s.adv (a + b) = (s.adv a).adv b := by
  induction a generalizing s with
  | zero => simp [YM.adv]
  | succ a ih => rw [Nat.add_right_comm, YM.adv, YM.adv, ih]

/-- More months never means fewer days, from any date. -/
theorem monthsDays_mono (d : Date) {k n : Nat} (h : k ≤ n) : monthsDays d k ≤ monthsDays d n := by
  obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_le h
  have : min d.day (d.ym.adv k).len ≤ spanDays (d.ym.adv k) j + min d.day ((d.ym.adv k).adv j).len := by
    cases j with
    | zero => simp [spanDays, YM.adv]
    | succ j => simp only [spanDays]; omega
  simp only [monthsDays, spanDays_add, adv_add]
  omega

/-- How long months last from any valid date: one month at most 31 days; two
months 59 to 62; six months at least 181; two years 730 to 731 (two Februaries a
year apart are never both leap). One case per month and leap-year pattern. -/
theorem calendar_bounds (d : Date) (h : d.valid = true) :
    monthsDays d 1 ≤ 31 ∧ 59 ≤ monthsDays d 2 ∧ monthsDays d 2 ≤ 62 ∧
    181 ≤ monthsDays d 6 ∧ 730 ≤ monthsDays d 24 ∧ monthsDays d 24 ≤ 731 := by
  obtain ⟨⟨y, m⟩, x⟩ := d
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at h
  have h0 := leap_spaced y
  have h1 := leap_spaced (y + 1)
  cases hy0 : isLeapYear y <;> cases hy1 : isLeapYear (y + 1) <;> cases hy2 : isLeapYear (y + 2) <;>
    simp only [hy0, hy1, Bool.false_eq_true, forall_const] at h0 h1 <;>
    (try contradiction) <;>
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    cases m <;>
    simp [monthsDays, spanDays, YM.adv, YM.next, YM.len, Month.num, daysInMonth, Month.succ,
      Nat.min_def, hy0, hy1, hy2] at * <;>
    (repeat' split) <;> omega

/-! ### Day counts that work on every date -/

/-- **A grace period in days is at least one month on every due date exactly
when it is 31 days or more.** -/
theorem grace_days_always_iff (n : Nat) :
    (∀ d : Date, d.valid = true → a1_grace (.days n) d = true) ↔ 31 ≤ n := by
  simp only [a1_grace, atLeast, decide_eq_true_eq]
  simp only [Span.daysFrom]
  constructor
  · intro h
    have e : monthsDays ⟨⟨2025, .jan⟩, 15⟩ 1 = 31 := by decide
    exact e ▸ h _ (by decide)
  · intro hn d hd
    have := (calendar_bounds d hd).1
    omega

/-- Under the calendar-month reading recorded as `CaseLaw.monthInDays` (§ 311.014(c)
applied to a minimum length, no allowance under § 1101.002(a)), the same 30-day
grace period passes `a1_grace` on one due date and not another. Due April 15, the
month ends May 15, 30 days on; due January 15, it ends February 15, 31 days on.
Due January 31 it ends February 28, so even 28 days pass. A consequence of that
choice, not a finding about the statute: if "substantially the same" accepts a
30-day grace period, it complies on every date. -/
theorem thirty_day_grace_depends_on_the_date :
    a1_grace (.days 30) ⟨⟨2025, .apr⟩, 15⟩ = true ∧
    a1_grace (.days 30) ⟨⟨2025, .jan⟩, 15⟩ = false ∧
    a1_grace (.days 28) ⟨⟨2025, .jan⟩, 31⟩ = true := by decide

/-- A settlement promise in days is within two months of every date of proof
exactly when it is 59 days or fewer. -/
theorem settlement_days_always_iff (n : Nat) :
    (∀ d : Date, d.valid = true → atMost (.days n) 2 d = true) ↔ n ≤ 59 := by
  simp only [atMost, decide_eq_true_eq]
  simp only [Span.daysFrom]
  constructor
  · intro h
    have e : monthsDays ⟨⟨2025, .jan⟩, 1⟩ 2 = 59 := by decide
    exact e ▸ h _ (by decide)
  · intro hn d hd
    have := (calendar_bounds d hd).2.1
    omega

/-- A limitations period in days meets § 1101.053 whenever the cause of action
accrues exactly when it is 731 days or more: 730 days fall one short of two years
that take in a February 29. -/
theorem limitation_days_always_iff (n : Nat) :
    (∀ d : Date, d.valid = true → s053 (some (.days n)) d = true) ↔ 731 ≤ n := by
  simp only [s053, atLeast, decide_eq_true_eq]
  simp only [Span.daysFrom]
  constructor
  · intro h
    have e : monthsDays ⟨⟨2024, .jan⟩, 1⟩ 24 = 731 := by decide
    exact e ▸ h _ (by decide)
  · intro hn d hd
    have := (calendar_bounds d hd).2.2.2.2.2
    omega

/-- The form check is sound for "at least" requirements: given the most days `k`
months can last, a provision it passes meets the requirement on every date,
whether stated in days, months or years. -/
theorem surelyAtLeast_sound (c : Span) (k ceil : Nat) (hb : ∀ d : Date, d.valid = true →
    monthsDays d k ≤ ceil) (h : surelyAtLeast c k ceil = true) (d : Date) (hd : d.valid = true) :
    atLeast c k d = true := by
  have := hb d hd
  simp only [atLeast, decide_eq_true_eq]
  cases c <;> simp only [surelyAtLeast, decide_eq_true_eq] at h <;> simp only [Span.daysFrom]
  · omega
  · exact monthsDays_mono d h
  · exact monthsDays_mono d h

/-- And for "at most" requirements, given the fewest days `k` months can last. -/
theorem surelyAtMost_sound (c : Span) (k floor : Nat) (hb : ∀ d : Date, d.valid = true →
    floor ≤ monthsDays d k) (h : surelyAtMost c k floor = true) (d : Date) (hd : d.valid = true) :
    atMost c k d = true := by
  have := hb d hd
  simp only [atMost, decide_eq_true_eq]
  cases c <;> simp only [surelyAtMost, decide_eq_true_eq] at h <;> simp only [Span.daysFrom]
  · omega
  · exact monthsDays_mono d h
  · exact monthsDays_mono d h

/-- So a grace provision `complies` passes meets § 1101.005(a)(1) on every due date. -/
theorem complies_grace (p : Policy) (h : complies p = true) (d : Date) (hd : d.valid = true) :
    a1_grace p.grace d = true := by
  simp only [complies, Bool.and_eq_true] at h
  exact surelyAtLeast_sound p.grace 1 31 (fun d hd => (calendar_bounds d hd).1) h.1.1.1.1.1.1 d hd

/-- A settlement promise `complies` passes is within § 1101.011(a)'s two months
of every date of proof. -/
theorem complies_settlement (p : Policy) (h : complies p = true) (d : Date) (hd : d.valid = true) :
    a_promiseOK p.settlement d = true := by
  simp only [complies, Bool.and_eq_true] at h
  exact surelyAtMost_sound p.settlement 2 59 (fun d hd => (calendar_bounds d hd).2.1) h.1.2 d hd

/-- A limitations provision `complies` passes meets § 1101.053 whenever the cause
of action accrues. -/
theorem complies_limitation (p : Policy) (h : complies p = true) (d : Date) (hd : d.valid = true) :
    s053 p.limitation d = true := by
  simp only [complies, Bool.and_eq_true] at h
  have hl := h.2
  cases hp : p.limitation with
  | none => rfl
  | some c =>
    rw [hp] at hl
    exact surelyAtLeast_sound c 24 731 (fun d hd => (calendar_bounds d hd).2.2.2.2.2) hl d hd

/-- A loan deferral `complies` passes, in a policy § 1101.009(a) does not exempt,
is within § 1101.009(d)'s six months of every application date. -/
theorem complies_deferral (p : Policy) (h : complies p = true) (hk : a_exempt p.kind = false)
    (c : Span) (hc : p.loan.deferral = some c) (d : Date) (hd : d.valid = true) :
    d_deferral c d = true := by
  simp only [complies, loanOK, hk, hc, Bool.false_or, Bool.and_eq_true] at h
  exact surelyAtMost_sound c 6 181 (fun d hd => (calendar_bounds d hd).2.2.2.1) h.1.1.2.2 d hd

/-! ### Incontestability -/

/-- **If the insured dies before two years run, § 1101.006(a) never makes the
policy incontestable**, however late the contest: the two years must pass
"during the lifetime of the insured". Death on the last day of the period counts
as within it (the period includes its last day, § 311.014(a)). -/
theorem death_within_two_years_stays_contestable (c : Contest) (dd : Day)
    (hd : c.died = some dd) (hlt : daysBetween c.issued dd ≤ monthsDays (Date.ofDay c.issued) 24) :
    a_incontestable c = false ∧ mayContest { c with ground := .other } = true := by
  have : a_incontestable c = false := by
    simp only [a_incontestable, lifetimeDays, hd, decide_eq_false_iff_not]
    omega
  refine ⟨this, ?_⟩
  show (!a_incontestable c) = true
  rw [this]; rfl

/-! ### Understated age -/

/-- When premiums rise with age, the § 1101.008 amount is never more than what
the premium bought at the stated age. -/
theorem s008_never_raises (rate : Rates) (premium statedAge trueAge : Nat)
    (hpos : 0 < rate statedAge) (hrise : rate statedAge ≤ rate trueAge) (a : Cents)
    (h : s008 rate premium statedAge trueAge = some a) :
    a ≤ purchases rate premium statedAge := by
  unfold s008 at h
  split at h
  · cases h
    exact Nat.div_le_div_left hrise hpos
  · cases h

/-- **§ 1101.008 is silent when age was overstated**, though the premium would
buy more at the true age. Stated 45, truly 40: $1,500 a year buys $100,000 at 45
and $125,000 at 40, and the section gives no adjustment either way. -/
theorem overstated_age_is_not_addressed :
    let rate : Rates := fun age => if age < 45 then 12_00 else 15_00
    purchases rate 1_500_00 40 = 125_000_00 ∧ purchases rate 1_500_00 45 = 100_000_00 ∧
      s008 rate 1_500_00 45 40 = none := by
  decide

/-! ### Policy loans -/

/-- **Failure to repay never voids the policy while the amount owed is below the
cash value**, and the bar holds for any smaller debt and any larger cash value. -/
theorem c4_barred_mono (owed cv owed' cv' : Cents) (h : c4_voidBarred owed cv = true)
    (ho : owed' ≤ owed) (hc : cv ≤ cv') : c4_voidBarred owed' cv' = true := by
  simp only [c4_voidBarred, decide_eq_true_eq] at *
  exact Nat.lt_of_le_of_lt ho (Nat.lt_of_lt_of_le h hc)

/-- (b) lends against cash value plus dividend additions; (c)(4) measures against
cash value alone. So the full loan (b) guarantees owes at least the cash value from
the start, and (c)(4) no longer bars voiding for failure to repay. Not a defect:
(c)(4) says only when the policy may not be voided; when repayment fails is left
to the loan terms. -/
theorem full_loan_reaches_c4 (l : Loan) : c4_voidBarred (b_sum l) l.cashValue = false := by
  simp only [c4_voidBarred, decide_eq_false_iff_not]
  simp only [b_sum]
  exact Nat.not_lt.mpr (Nat.le_add_right _ _)

/-! ### Settlement -/

/-- **The conjunction in § 1101.011(a) matters, whatever the calendar.** Proof of
death on day `d₀`, of the claimant's right 20 days later, payment 70 days after
`d₀`: in time counted from "the date of receipt of proof of" both (`a_clock`, the
later; two months are at least 59 days), but counting from the earlier proof
alone, which the text does not support, would make it late (two months are at
most 62 days). The hypotheses say the two days have real calendar dates, which
every `Day` has. -/
theorem conjunction_matters (d₀ : Day) (h₀ : (Date.ofDay d₀).valid = true)
    (h₂₀ : (Date.ofDay (d₀.plus 20)).valid = true) :
    a_timely (a_clock d₀ (d₀.plus 20)) (d₀.plus 70) = true ∧ a_timely d₀ (d₀.plus 70) = false := by
  have h1 := (calendar_bounds _ h₀).2.2.1
  have h2 := (calendar_bounds _ h₂₀).2.1
  have hc : a_clock d₀ (d₀.plus 20) = d₀.plus 20 := by
    simp only [a_clock, Day.plus, LawCore.Day.mk.injEq]; omega
  rw [hc]
  simp only [a_timely, a_lastDay, decide_eq_false_iff_not, decide_eq_true_eq, Day.le_def]
  simp only [Day.plus] at *
  omega

/-- Outside § 1101.011(b), the due day of the separate account portion is the
§ 1101.011(a) deadline: payment by it is exactly a timely settlement. -/
theorem separate_account_default_is_a (proof converted paid : Day) :
    (paid ≤ b_separateAccountDue false proof converted) ↔ a_timely proof paid = true := by
  simp [b_separateAccountDue, a_timely]

/-! ### Worked cases -/

-- Forms: the statutory wording passes; so do 31 days' grace and a two-year limitation.
example : complies {} && complies { grace := .days 31 } && complies { limitation := some (.years 2) }
    = true := by decide
-- 30 days' grace, settlement in 60 days, a 730-day limitation, a 183-day loan deferral,
-- four years' premiums before a loan, a fraud exception to incontestability: each fails.
example : [complies { grace := .days 30 }, complies { settlement := .days 60 },
    complies { limitation := some (.days 730) }, complies { loan := { deferral := some (.days 183) } },
    complies { loan := { yearsBeforeLoan := 4 } }, complies { otherContestGround := true }]
    = [false, false, false, false, false, false] := by decide
-- Each of § 1101.009(c)(1)–(3) is its own requirement.
example : [complies { loan := { securedOnlyByPolicy := false } },
    complies { loan := { statesDeduction := false } },
    complies { loan := { statesAdvanceInterest := false } }] = [false, false, false] := by decide
-- A term policy needs no loan provision (§ 1101.009(a)(1)); any other policy does.
example : complies { kind := .term, loan := { provided := false } } = true ∧
    complies { loan := { provided := false } } = false := by decide
-- Three full years paid, $20,000 cash value, $1,000 dividend additions: the owner may
-- have $21,000. After two years, nothing.
example : b_mustLend
    { cashValue := 20_000_00, dividendAdditions := 1_000_00, fullYearsPaid := 3,
      requested := 21_000_00 } = true := by decide
example : b_mustLend { cashValue := 20_000_00, fullYearsPaid := 2, requested := 5_000_00 }
    = false := by decide
-- Understated age: $1,200 a year bought $100,000 at a stated 40 ($12 per $1,000);
-- at the true age, 45 ($15 per $1,000), it buys $80,000.
example : s008 (fun age => if age < 45 then 12_00 else 15_00) 1_200_00 40 45
    = some 80_000_00 := by decide
-- Issued January 1, 2024, the insured living: two years end on day 731 (January 1,
-- 2026), the last day of the period, so a contest for misstatement on day 731 is in
-- time and on day 732 is not.
example : mayContest { issued := date 2024 1 1, contested := date 2026 1 1, ground := .other }
    = true := by decide
example : mayContest { issued := date 2024 1 1, contested := date 2026 1 2, ground := .other }
    = false := by decide
-- The insured died on 1 December 2025, inside the two years: a contest in 2027 is still
-- in time. Had the insured lived past 1 January 2026, it would not be.
example :
    mayContest { issued := date 2024 1 1, contested := date 2027 3 1,
                 died := some (date 2025 12 1), ground := .other } = true ∧
    mayContest { issued := date 2024 1 1, contested := date 2027 3 1,
                 died := some (date 2026 1 2), ground := .other } = false := by decide
-- § 1101.011(b): a separate account portion of an electing contract converted on
-- 11 April 2025, 100 days after proof on 1 January, is due then, past (a)'s two
-- months, which end on 1 March.
example : b_separateAccountDue true (date 2025 1 1) (date 2025 4 11) = date 2025 4 11 ∧
    b_separateAccountDue false (date 2025 1 1) (date 2025 4 11) = date 2025 3 1 := by decide
-- § 1101.011(a): both proofs in, the later on 20 January 2025: payment on 20 March is in
-- time, on 21 March late.
example : a_timely (a_clock (date 2025 1 1) (date 2025 1 20)) (date 2025 3 20) = true ∧
    a_timely (a_clock (date 2025 1 1) (date 2025 1 20)) (date 2025 3 21) = false := by decide
-- § 1101.005(a)(2)(B): death in the grace period of a $100,000 policy with a $1,200
-- premium overdue leaves $98,800.
example : a2B_settlement 100_000_00 1_200_00 true = 98_800_00 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `a1_grace`, `d_deferral`, `a_promiseOK`, `s053`, `atLeast`, `atMost` and
`complies` depend on this (`thirty_day_grace_depends_on_the_date`). -/
def monthInDays : OpenQuestion where
  sections := [(.IN, "1101.005"), (.IN, "1101.009"), (.IN, "1101.011"), (.IN, "1101.053"),
    (.IN, "1101.002"), (.GV, "311.014")]
  question := "When a policy states in days a period the Code states in months or years \
    (§§ 1101.005(a)(1), 1101.009(d), 1101.011(a), 1101.053), is it measured against the \
    calendar months from the actual date under § 311.014(c) (if that subsection, which \
    speaks of 'counting the months from a particular day', governs a required minimum or \
    maximum length at all), so that a 30-day grace period complies for a premium due \
    April 15 but not one due January 15; or does § 1101.002(a) ('substantially the same') \
    accept a provision a day or two short on some dates?"
  assumed := "Calendar months from the actual date, with no allowance under § 1101.002(a) \
    (`monthsDays`, `atLeast`, `atMost`); a form passes only if it complies on every date \
    (`complies`)."

theorem monthInDays_settled : Settled monthInDays := sorry

end CaseLaw

end TxLaw.Rules.IN.LifePolicyRequiredProvisions
