import TxLaw.Rules.Core

/-!
# Insurance Code §§ 542.055–542.058, 542.060: prompt payment of claims

Written from the official text as downloaded (current through the 89th
Legislature, 2025), in three passes: the facts the sections ask about, the
text clause by clause, and what follows from it.

Modelled: the three acts due after notice of a claim (§ 542.055(a), (c)); the
written acceptance or rejection, the arson period and the 45-day extension
(§ 542.056); payment after notice or after the claimant's act (§ 542.057); the
60-day and 90-day delay rules (§ 542.058); and the two interest rates of
§ 542.060, with § 304.003(c), Finance Code, supplying the rate that (c) adds
five percent to. Chapter 311, Government Code, applies through § 30.002: a
period of calendar days excludes its first day (§ 311.014(a)) and, if it ends
on a Saturday, Sunday or legal holiday, runs on to the next day that is none of
those (§ 311.014(b)). Time is in whole days, money in cents, rates in
hundredths of a percent a year. A `Claim` is a finished history: an act never
done is late.

What the text leaves open is stated, not settled quietly:
* "holiday recognized by this state" (§ 542.051(1)) is not tied to any list, so
  the calendar is an input (`holiday_list_matters`);
* § 542.056(c) speaks of the notice "required by Subsection (a) or (b)", and
  (d) does not repeat the notice (`reasons_in_the_extension_turn_on_reading`);
* § 542.060(a) names a rate and no period, and it is triggered by any
  non-compliance, a late acknowledgment included
  (`late_acknowledgment_alone_triggers_060`).
Recorded choices: § 542.057 is one of § 542.058(a)'s "other applicable
statutes" (`otherStatutesReading`; the other reading is shown to differ in
`sixty_day_ceiling_reading_differs`); "adding five percent" adds points.

Not modelled: who is an insurer or a claim (§§ 542.051–542.053, 542A.001–.002);
§ 542.055(b) (later requests, which can move the day "all items" are received);
§ 542.059 (court extensions; 15 more days in a declared catastrophe), so every
deadline here is the one that holds outside § 542.059; payment of "part of a
claim"; attorney's fees (§§ 542.060(b), 542A.007); prejudgment interest;
§ 542.053(b); when interest stops; which month's § 304.003 rate is in force "on
the date of judgment". Not legal advice.
-/

namespace TxLaw.Rules.IN.InsurancePromptPayment

/-! ## 1. Types -/

/-- A yearly rate in hundredths of a percent: `1800` is "18 percent a year". -/
local notation "Bps" => Nat

/-- The two calendars the sections use. Which days they mark is supplied by
the caller. **A choice:** every legal holiday (Government Code § 662.021) is a
"holiday recognized by this state", so a business day is never a day a period
rolls past (`business_canEnd`). -/
structure Calendar where
  /-- § 542.051(1): "a day other than a Saturday, Sunday, or holiday recognized
  by this state". -/
  business : Day → Bool
  /-- Government Code § 311.014(b): a day that is not "a Saturday, Sunday, or
  legal holiday", so a period of days may end on it. -/
  canEnd : Day → Bool
  business_canEnd : ∀ d, business d = true → canEnd d = true

/-- Saturdays and Sundays off, no holidays. -/
def weekdays : Calendar := ⟨isBusinessDay noHolidays, isBusinessDay noHolidays, fun _ h => h⟩

/-- `cal` with day `h` taken off as a business day only, as for an "optional
holiday" (§ 662.003(c)) that is not a legal holiday under § 662.021. -/
def withHoliday (cal : Calendar) (h : Day) : Calendar :=
  ⟨fun d => cal.business d && d != h, cal.canEnd, fun d hd => by
    simp only [Bool.and_eq_true] at hd; exact cal.business_canEnd d hd.1⟩

/-- The history of one claim. A day is `none` if the thing never happened. -/
structure Claim where
  /-- "an eligible surplus lines insurer": §§ 542.055(a), 542.057(c). -/
  surplusLines : Bool := false
  /-- § 542.055(a): "the date an insurer receives notice of a claim". -/
  noticeOfClaim : Day
  /-- § 542.055(a)(1): the day the insurer acknowledged receipt of the claim. -/
  acknowledged : Option Day := none
  /-- § 542.055(a)(2): the day the insurer commenced any investigation. -/
  investigationBegun : Option Day := none
  /-- § 542.055(a)(3): the insurer "reasonably believes, at that time," that
  some items, statements or forms "will be required from the claimant". -/
  itemsBelievedRequired : Bool := true
  /-- § 542.055(a)(3): the day it requested those items, statements and forms. -/
  itemsRequested : Option Day := none
  /-- § 542.055(c): the acknowledgment was "made in writing". -/
  ackInWriting : Bool := true
  /-- § 542.055(c): a record of its "date, manner, and content" was made. -/
  ackRecorded : Bool := false
  /-- §§ 542.056(a)–(b), 542.058(a), (c): the day the insurer received "all
  items, statements, and forms"; one day is used for all three sections. -/
  allItemsReceived : Day
  /-- § 542.056(b): "a reasonable basis to believe that a loss resulted from arson". -/
  arsonBelieved : Bool := false
  /-- § 542.056(d): the day the insurer notified the claimant "of the reasons
  that the insurer needs additional time". -/
  extensionNotice : Option Day := none
  /-- § 542.056(a)–(b): the day of the written notice of acceptance or rejection. -/
  decision : Option Day := none
  /-- § 542.057(a): the notice says "the insurer will pay" the claim. -/
  accepted : Bool := false
  /-- § 542.056(c): a notice of rejection "state[s] the reasons for the rejection". -/
  rejectionStatesReasons : Bool := false
  /-- § 542.057(b): payment "is conditioned on the performance of an act by the claimant". -/
  conditioned : Bool := false
  /-- § 542.057(b): "the date the act is performed". -/
  actPerformed : Option Day := none
  /-- §§ 542.057, 542.058: the day the claim was paid. -/
  paid : Option Day := none
  /-- § 542.058(b): found in arbitration or litigation to be "invalid and
  should not be paid". -/
  foundInvalid : Bool := false
  /-- § 542.058(c): a life insurer that received "notice of an adverse, bona
  fide claim" to the proceeds "before the applicable payment deadline". -/
  lifeAdverseClaim : Bool := false
  /-- § 542.058(c): the day an interpleader was properly filed and the
  benefits tendered into the registry of the court. -/
  interpleaded : Option Day := none
  /-- § 542.060(a), (c): the insurer "is liable for a claim under an insurance policy". -/
  liableForClaim : Bool := true
  deriving DecidableEq, Repr

/-- Two readings of "other applicable statutes" in § 542.058(a). -/
inductive OtherStatutes where
  /-- § 542.057 counts: 60 days is only for a claim it sets no period for. -/
  | thisSubchapterCounts
  /-- Only statutes outside the subchapter count: 60 days is a ceiling. -/
  | outsideOnly
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

`s055_a1` is § 542.055(a)(1), `s060_c` is § 542.060(c), and so on. A test is
`true` when the insurer did what the subdivision requires. -/

/-- How many of the `k` days from `d` on satisfy `p`. -/
def countIn (p : Day → Bool) : Day → Nat → Nat
  | _, 0 => 0
  | d, k + 1 => (if p d then 1 else 0) + countIn p (d.plus 1) k

/-- "not later than the `n`th day after the date" `d`: the day of the event is
not counted (§ 311.014(a)), so the last day is `d.plus n`; under § 311.014(b) day
`a` is still in time if no day from `d.plus n` up to `a` (exclusive) is one a
period can end on. -/
def byDay (cal : Calendar) (d : Day) (n : Nat) (a : Day) : Bool :=
  decide (countIn cal.canEnd (d.plus n) (daysBetween (d.plus n) a) = 0)

/-- "not later than the `n`th business day after the date" `d`: fewer than `n`
business days lie strictly between `d` and `a`. The last day is a business day,
so § 311.014(b) never moves it. -/
def byBusinessDay (cal : Calendar) (d : Day) (n : Nat) (a : Day) : Bool :=
  decide (countIn cal.business (d.plus 1) (daysBetween (d.plus 1) a) < n)

/-- The `n`th business day after `d` as a date, walking forward at most `fuel`
days; `none` if there are too few business days in reach. -/
def nthBiz (cal : Calendar) : Nat → Day → Nat → Option Day
  | 0, _, _ => none
  | fuel + 1, d, n =>
    if cal.business (d.plus 1) then
      (if n ≤ 1 then some (d.plus 1) else nthBiz cal fuel (d.plus 1) (n - 1))
    else nthBiz cal fuel (d.plus 1) n

/-- The first day from `l` on that a period can end on (§ 311.014(b)), walking
at most `fuel` days: `Day.rollPast`, but `none` where that would stop on a day no
period can end on. -/
def nextEnd (cal : Calendar) : Nat → Day → Option Day
  | 0, _ => none
  | fuel + 1, l => if cal.canEnd l then some l else nextEnd cal fuel (l.plus 1)

/-- § 542.055(a): "Not later than the 15th day or, if the insurer is an
eligible surplus lines insurer, the 30th business day after the date an insurer
receives notice of a claim". -/
def s055_a (cal : Calendar) (c : Claim) (a : Day) : Bool :=
  if c.surplusLines then byBusinessDay cal c.noticeOfClaim 30 a else byDay cal c.noticeOfClaim 15 a

/-- § 542.055(a)(1): "acknowledge receipt of the claim". -/
def s055_a1 (cal : Calendar) (c : Claim) : Bool := c.acknowledged.any (s055_a cal c)

/-- § 542.055(a)(2): "commence any investigation of the claim". **A choice:**
some investigation is always owed; "any" is not read as allowing none. -/
def s055_a2 (cal : Calendar) (c : Claim) : Bool := c.investigationBegun.any (s055_a cal c)

/-- § 542.055(a)(3): "request from the claimant all items, statements, and
forms that the insurer reasonably believes, at that time, will be required".
If it believes none are required, there is nothing to request. -/
def s055_a3 (cal : Calendar) (c : Claim) : Bool :=
  !c.itemsBelievedRequired || c.itemsRequested.any (s055_a cal c)

/-- § 542.055(c): if the acknowledgment "is not made in writing, the insurer
shall make a record". -/
def s055_c (c : Claim) : Bool := c.ackInWriting || c.ackRecorded

/-- § 542.055 as a whole. -/
def s055 (cal : Calendar) (c : Claim) : Bool :=
  s055_a1 cal c && s055_a2 cal c && s055_a3 cal c && s055_c c

/-- § 542.056(a): "not later than the 15th business day after the date the
insurer receives all items, statements, and forms". No separate period is
given for a surplus lines insurer. -/
def s056_a (cal : Calendar) (c : Claim) (a : Day) : Bool := byBusinessDay cal c.allItemsReceived 15 a

/-- § 542.056(b): on a reasonable belief of arson, "not later than the 30th
day after" that date. Calendar days, where (a) counts business days. -/
def s056_b (cal : Calendar) (c : Claim) (a : Day) : Bool := byDay cal c.allItemsReceived 30 a

/-- "the period specified by Subsection (a) or (b)": (a) is "Except as provided
by Subsection (b)", so (b) takes its place when arson is believed. -/
def s056_period (cal : Calendar) (c : Claim) (a : Day) : Bool :=
  if c.arsonBelieved then s056_b cal c a else s056_a cal c a

/-- § 542.056(d): the insurer, "within that same period", gave its reasons for
needing more time, and day `a` is "not later than the 45th day after the date
the insurer notifies". Whether it was in truth "unable" to decide is not tested. -/
def s056_d (cal : Calendar) (c : Claim) (a : Day) : Bool :=
  c.extensionNotice.any fun e => s056_period cal c e && byDay cal e 45 a

/-- § 542.056(c): "If the insurer rejects the claim, the notice required by
Subsection (a) or (b) must state the reasons". **A choice:** (d) is read as
moving the day of that notice and nothing else, so reasons are owed in the
extended period too; § 542.054 asks for a liberal construction. -/
def s056_c (c : Claim) : Bool := c.accepted || c.rejectionStatesReasons

/-- § 542.056(c) on its bare words: reasons are owed only in a notice given
within the period of (a) or (b). (d) itself says "accept or reject", not notify. -/
def s056_c_literal (cal : Calendar) (c : Claim) : Bool :=
  s056_c c || !(c.decision.any (s056_period cal c))

/-- § 542.056 as a whole: a written decision within the period of (a) or (b),
or within (d)'s 45 days, with reasons if it is a rejection. -/
def s056 (cal : Calendar) (c : Claim) : Bool :=
  (c.decision.any fun a => s056_period cal c a || s056_d cal c a) && s056_c c

/-- § 542.057(a)–(b): the date the payment period runs from. (a): "the date
notice is made" that the insurer will pay; (b): if payment is conditioned on
an act by the claimant, "the date the act is performed" instead, taken as
written even if the act came before the notice. `none`: no period is running. -/
def s057_start (c : Claim) : Option Day :=
  if c.accepted && c.decision.isSome then (if c.conditioned then c.actPerformed else c.decision)
  else none

/-- § 542.057(a), (c): "the fifth business day", or for an eligible surplus
lines insurer "the 20th business day". -/
def s057_c (c : Claim) : Nat := if c.surplusLines then 20 else 5

/-- § 542.057 as a whole: once a period is running, the claim is paid within it. -/
def s057 (cal : Calendar) (c : Claim) : Bool :=
  match s057_start c with
  | none => true
  | some t => c.paid.any (byBusinessDay cal t (s057_c c))

/-- § 542.058(a), the default: payment is not delayed "for more than 60 days"
after the insurer receives all items, statements and forms. -/
def s058_a60 (cal : Calendar) (c : Claim) : Bool := c.paid.any (byDay cal c.allItemsReceived 60)

/-- § 542.058(a): no delay "exceeding the period specified by other applicable
statutes or, if other statutes do not specify a period, for more than 60 days".
On `thisSubchapterCounts`, § 542.057 specifies the period once the insurer has
said it will pay. Statutes outside the subchapter are not modelled. -/
def s058_a (r : OtherStatutes) (cal : Calendar) (c : Claim) : Bool :=
  match r with
  | .outsideOnly => s058_a60 cal c
  | .thisSubchapterCounts => if c.accepted && c.decision.isSome then s057 cal c else s058_a60 cal c

/-- **A choice:** `thisSubchapterCounts`. § 542.058(a) opens "Except as
otherwise provided" and measures delay by "the period specified by other
applicable statutes"; § 542.057 is a statute other than § 542.058 that
specifies a payment period, and § 542.056(d) otherwise provides for more time.
Government Code § 311.026, applied by § 30.002, lets the special timing
provisions prevail over the general 60 days. § 542.054's liberal construction
pulls the other way, so `outsideOnly` is kept for contrast. -/
def otherStatutesReading : OtherStatutes := .thisSubchapterCounts

/-- § 542.058(b): "Subsection (a) does not apply" where the claim is found
"invalid and should not be paid". -/
def s058_b (c : Claim) : Bool := c.foundInvalid

/-- § 542.058(c): the life insurer "shall pay the claim or properly file an
interpleader action and tender the benefits ... not later than the 90th day". -/
def s058_c (cal : Calendar) (c : Claim) : Bool :=
  c.paid.any (byDay cal c.allItemsReceived 90) || c.interpleaded.any (byDay cal c.allItemsReceived 90)

/-- § 542.058 as a whole. (c) is taken as a provision "otherwise provided" for
(a). (b) lifts only "Subsection (a)", so it is not applied to (c): there
§ 542.060's "liable for a claim" does the same work. -/
def s058 (r : OtherStatutes) (cal : Calendar) (c : Claim) : Bool :=
  if c.lifeAdverseClaim then s058_c cal c else s058_b c || s058_a r cal c

/-- "in compliance with this subchapter", as far as these sections go. -/
def compliant (r : OtherStatutes) (cal : Calendar) (c : Claim) : Bool :=
  s055 cal c && s056 cal c && s057 cal c && s058 r cal c

/-- § 542.060(a), (c), the condition both share: "an insurer that is liable for
a claim under an insurance policy is not in compliance with this subchapter". -/
def s060_applies (r : OtherStatutes) (cal : Calendar) (c : Claim) : Bool :=
  c.liableForClaim && !compliant r cal c

/-- § 542.060(a): "the rate of 18 percent a year". -/
def s060_a_rate : Bps := 1800

/-- Finance Code § 304.003(c): the prime rate, but "five percent a year" if it
is less than five and "15 percent a year" if it is more than 15. -/
def s304003_c (prime : Bps) : Bps := if prime < 500 then 500 else if 1500 < prime then 1500 else prime

/-- § 542.060(c): the rate found "by adding five percent to the interest rate
determined under Section 304.003, Finance Code". **A choice:** five percentage
points a year are added, not five percent of the rate. -/
def s060_c_rate (prime : Bps) : Bps := s304003_c prime + 500

/-- Simple interest on `claim` at `rate` for `days` days. **A choice:** a year
is 365 days and a part of a cent is dropped; the text says only "a year". -/
def interest (claim : Cents) (rate : Bps) (days : Nat) : Cents := claim * rate * days / (10_000 * 365)

/-- § 542.060(a): "interest on the amount of the claim at the rate of 18
percent a year as damages". **A choice:** simple interest, as (c) says of
itself; and the day it starts is an argument because (a) does not give one. -/
def s060_a (claim : Cents) (start upTo : Day) : Cents := interest claim s060_a_rate (daysBetween start upTo)

/-- § 542.060(c): in an action under Chapter 542A, "simple interest ... each
year" at the (c) rate, which "accrues beginning on the date the claim was
required to be paid". **A choice:** that day counts and the day of payment
does not, so the days are `daysBetween requiredToBePaid upTo`. (c) names "the holder of the
policy" only; (a) adds "or the beneficiary making the claim". -/
def s060_c (claim : Cents) (prime : Bps) (requiredToBePaid upTo : Day) : Cents :=
  interest claim (s060_c_rate prime) (daysBetween requiredToBePaid upTo)

/-- The last day for the decision under § 542.056: the end of the period of
(a) or (b), and, if a (d) notice was given "within that same period", the "45th
day after the date the insurer notifies" when that is later, each moved on by
§ 311.014(b) where it applies. A notice given after the period extends nothing
(`latestDecision_is_the_deadline`). -/
def latestDecision (cal : Calendar) (fuel : Nat) (c : Claim) : Option Day :=
  let base := if c.arsonBelieved then nextEnd cal fuel (c.allItemsReceived.plus 30)
    else nthBiz cal fuel c.allItemsReceived 15
  match c.extensionNotice with
  | none => base
  | some e =>
    if s056_period cal c e then
      base.bind fun b => (nextEnd cal fuel (e.plus 45)).map fun x => b.later x
    else base

/-- The last day §§ 542.056–542.057 allow for an unconditioned payment outside
§ 542.059: the 5th (or 20th) business day after the last day for the decision
(`latestDecision`). A decision made earlier starts § 542.057's period earlier. -/
def latestPayment (cal : Calendar) (fuel : Nat) (c : Claim) : Option Day :=
  (latestDecision cal fuel c).bind fun n => nthBiz cal fuel n (s057_c c)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.IN, "542.051"), (.IN, "542.053"), (.IN, "542.054"), (.IN, "542.055"), (.IN, "542.056"),
   (.IN, "542.057"), (.IN, "542.058"), (.IN, "542.059"), (.IN, "542.060"), (.IN, "542A.001"),
   (.IN, "542A.002"), (.IN, "30.002"), (.FI, "304.003"), (.GV, "311.014"), (.GV, "311.026"),
   (.GV, "662.003"), (.GV, "662.021")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Counting days -/

/-- Two days with the same number are the same day. -/
theorem day_ext {x y : Day} (h : x.n = y.n) : x = y := congrArg LawCore.Day.mk h

theorem countIn_le (p : Day → Bool) (d : Day) (k : Nat) : countIn p d k ≤ k := by
  induction k generalizing d with
  | zero => simp [countIn]
  | succ k ih => have := ih (d.plus 1); simp only [countIn]; split <;> omega

theorem countIn_mono (p q : Day → Bool) (h : ∀ d, p d = true → q d = true) (d : Day) (k : Nat) :
    countIn p d k ≤ countIn q d k := by
  induction k generalizing d with
  | zero => simp [countIn]
  | succ k ih =>
    have h₁ := ih (d.plus 1); have h₂ := h d; simp only [countIn]
    by_cases hp : p d = true
    · simp only [hp, h₂ hp, ite_true]; omega
    · simp only [hp, Bool.false_eq_true, ite_false]; split <;> omega

theorem countIn_add (p : Day → Bool) (d : Day) (j k : Nat) :
    countIn p d (j + k) = countIn p d j + countIn p (d.plus j) k := by
  induction j generalizing d with
  | zero => simp [countIn, Day.plus]
  | succ j ih =>
    have h := ih (d.plus 1)
    rw [show j + 1 + k = (j + k) + 1 by omega,
      show d.plus (j + 1) = (d.plus 1).plus j from day_ext (by simp only [Day.plus]; omega)]
    simp only [countIn]; omega

/-- Counting from a later day up to the same act never finds more days. -/
theorem countIn_shrink (p : Day → Bool) (d e a : Day) (h : d ≤ e) :
    countIn p e (daysBetween e a) ≤ countIn p d (daysBetween d a) := by
  simp only [Day.le_def] at h
  by_cases hae : a.n ≤ e.n
  · rw [show daysBetween e a = 0 by simp only [daysBetween]; omega]; simp [countIn]
  · have h₁ := countIn_add p d (daysBetween d e) (daysBetween e a)
    rw [show d.plus (daysBetween d e) = e from
        day_ext (by simp only [Day.plus, daysBetween]; omega),
      show daysBetween d e + daysBetween e a = daysBetween d a by
        simp only [daysBetween]; omega] at h₁
    omega

/-- The `n`th business day after a day is a later day. -/
theorem nthBiz_gt (cal : Calendar) (fuel : Nat) (d : Day) (n : Nat) (x : Day)
    (h : nthBiz cal fuel d n = some x) : d < x := by
  induction fuel generalizing d n with
  | zero => simp [nthBiz] at h
  | succ fuel ih =>
    simp only [nthBiz] at h
    repeat' split at h
    · have : d.plus 1 = x := by simpa using h
      rw [← this]; exact Nat.lt_succ_self _
    all_goals exact Nat.lt_of_succ_lt (ih _ _ h)

/-- **A deadline computed two ways agrees.** Walking forward to the `n`th
business day, and counting the business days that lie before an act, give the
same answer to "was it in time?". -/
theorem nthBiz_is_the_deadline (cal : Calendar) (fuel : Nat) (d : Day) (n : Nat) (x a : Day)
    (hn : 1 ≤ n) (h : nthBiz cal fuel d n = some x) :
    byBusinessDay cal d n a = true ↔ a ≤ x := by
  induction fuel generalizing d n with
  | zero => simp [nthBiz] at h
  | succ fuel ih =>
    have hx := nthBiz_gt cal _ d n x h
    simp only [byBusinessDay, decide_eq_true_eq]
    by_cases ha : a ≤ d.plus 1
    · rw [show daysBetween (d.plus 1) a = 0 from Nat.sub_eq_zero_of_le ha]
      exact ⟨fun _ => Nat.le_trans ha hx, fun _ => hn⟩
    · have hlt : (d.plus 1).n < a.n := Nat.not_le.mp ha
      rw [show daysBetween (d.plus 1) a = daysBetween ((d.plus 1).plus 1) a + 1 by
        simp only [daysBetween, Day.plus] at *; omega]
      simp only [nthBiz] at h
      simp only [countIn]
      split at h
      · next hb =>
        simp only [hb, ite_true]
        split at h
        · have hxe : d.plus 1 = x := by simpa using h
          rw [← hxe]
          exact ⟨fun h => by omega, fun h => absurd h ha⟩
        · have := ih (d.plus 1) (n - 1) (by omega) h
          simp only [byBusinessDay, decide_eq_true_eq] at this
          rw [← this]; omega
      · next hb =>
        have := ih (d.plus 1) n hn h
        simp only [byBusinessDay, decide_eq_true_eq] at this
        rw [← this]; simp only [hb, Bool.false_eq_true, ite_false]; omega

/-- The same for § 311.014(b): the day `nextEnd` finds is the last timely day. -/
theorem nextEnd_is_the_deadline (cal : Calendar) (fuel : Nat) (l x a : Day)
    (h : nextEnd cal fuel l = some x) :
    countIn cal.canEnd l (daysBetween l a) = 0 ↔ a ≤ x := by
  induction fuel generalizing l a with
  | zero => simp [nextEnd] at h
  | succ fuel ih =>
    have step : ¬ a ≤ l → daysBetween l a = daysBetween (l.plus 1) a + 1 := fun ha => by
      have : l.n < a.n := Nat.not_le.mp ha
      simp only [daysBetween, Day.plus]; omega
    simp only [nextEnd] at h
    split at h
    · next hc =>
      have : l = x := by simpa using h
      subst this
      by_cases ha : a ≤ l
      · rw [show daysBetween l a = 0 from Nat.sub_eq_zero_of_le ha]; simp [countIn, ha]
      · rw [step ha]; simp only [countIn, hc, ite_true]
        exact ⟨fun h => by omega, fun h => absurd h ha⟩
    · next hc =>
      have hx := (ih (l.plus 1) (l.plus 1) h).mp (by simp [countIn, daysBetween])
      by_cases ha : a ≤ l
      · rw [show daysBetween l a = 0 from Nat.sub_eq_zero_of_le ha]
        simp only [countIn, true_iff]
        exact Nat.le_trans ha (Nat.le_of_succ_le hx)
      · rw [step ha, ← ih (l.plus 1) a h]
        simp only [countIn, hc, Bool.false_eq_true, ite_false, Nat.zero_add]

/-! ### Deadlines -/

/-- § 542.055(a): on any calendar, an act in time for an ordinary insurer is in
time for a surplus lines insurer. The 30th business day is never earlier than
the 15th day, even after § 311.014(b) moves the 15th day. -/
theorem surplus_lines_acknowledgment_never_earlier (cal : Calendar) (c : Claim) (a : Day)
    (h : s055_a cal { c with surplusLines := false } a = true) :
    s055_a cal { c with surplusLines := true } a = true := by
  simp only [s055_a, byDay, byBusinessDay, decide_eq_true_eq, Bool.false_eq_true, ite_true,
    ite_false] at *
  have h₁ := countIn_le cal.business (c.noticeOfClaim.plus 1) 14
  have h₂ := countIn_le cal.business (c.noticeOfClaim.plus 1)
    (daysBetween (c.noticeOfClaim.plus 1) a)
  by_cases ha : a.n ≤ c.noticeOfClaim.n + 15
  · have : daysBetween (c.noticeOfClaim.plus 1) a ≤ 14 := by
      simp only [daysBetween, Day.plus]; omega
    omega
  · have h₃ := countIn_add cal.business (c.noticeOfClaim.plus 1) 14
      (daysBetween (c.noticeOfClaim.plus 15) a)
    have h₄ := countIn_mono _ _ cal.business_canEnd (c.noticeOfClaim.plus 15)
      (daysBetween (c.noticeOfClaim.plus 15) a)
    rw [show (c.noticeOfClaim.plus 1).plus 14 = c.noticeOfClaim.plus 15 from rfl,
      show 14 + daysBetween (c.noticeOfClaim.plus 15) a = daysBetween (c.noticeOfClaim.plus 1) a by
        simp only [daysBetween, Day.plus]; omega] at h₃
    omega

/-- § 542.057(c): likewise for payment, counted from the same day. The 20th
business day is never earlier than the fifth. -/
theorem surplus_lines_payment_never_earlier (cal : Calendar) (c : Claim) (t p : Day)
    (h : byBusinessDay cal t (s057_c { c with surplusLines := false }) p = true) :
    byBusinessDay cal t (s057_c { c with surplusLines := true }) p = true := by
  simp [s057_c, byBusinessDay] at *
  omega

/-- **The last decision day computed two ways agrees.** A decision is within
the time § 542.056(a), (b) or (d) allows exactly when it is no later than
`latestDecision`. -/
theorem latestDecision_is_the_deadline (cal : Calendar) (fuel : Nat) (c : Claim) (l a : Day)
    (h : latestDecision cal fuel c = some l) :
    (s056_period cal c a || s056_d cal c a) = true ↔ a ≤ l := by
  -- the period of (a) or (b) ends on a day `b`
  have hbase : ∀ b, (if c.arsonBelieved then nextEnd cal fuel (c.allItemsReceived.plus 30)
      else nthBiz cal fuel c.allItemsReceived 15) = some b →
      ∀ y, s056_period cal c y = true ↔ y ≤ b := by
    intro b hb y
    unfold s056_period
    split at hb
    · simp_all only [ite_true, s056_b, byDay, decide_eq_true_eq]
      exact nextEnd_is_the_deadline cal fuel _ b y hb
    · simp_all only [s056_a]
      exact nthBiz_is_the_deadline cal fuel _ 15 b y (by omega) hb
  simp only [latestDecision] at h
  cases he : c.extensionNotice with
  | none =>
    simp only [he] at h
    simpa [s056_d, he] using hbase l h a
  | some e =>
    simp only [he] at h
    split at h
    · next hin =>
      simp only [Option.bind_eq_some_iff, Option.map_eq_some_iff] at h
      obtain ⟨b, hb, x, hx, hl⟩ := h
      have hd : s056_d cal c a = true ↔ a ≤ x := by
        simp only [s056_d, he, Option.any_some, hin, Bool.true_and, byDay, decide_eq_true_eq]
        exact nextEnd_is_the_deadline cal fuel _ x a hx
      rw [Bool.or_eq_true, hbase b hb a, hd, ← hl]
      simp only [Day.le_def, Day.later_n]
      omega
    · next hout =>
      simpa [s056_d, he, hout] using hbase l h a

/-- **The latest payment, as a function of the facts** (outside § 542.059). If
the insurer met § 542.056 and § 542.057, accepted the claim and attached no
condition, payment came no later than `latestPayment`: the 5th (20th) business
day after the 15th business day (30th day, for arson) after all items were
received, or after the 45th day past a (d) notice given within that period, with
§ 311.014(b) moving each calendar-day end off a weekend or legal holiday. -/
theorem paid_by_latestPayment (cal : Calendar) (fuel : Nat) (c : Claim) (p x : Day)
    (h56 : s056 cal c = true) (h57 : s057 cal c = true) (hacc : c.accepted = true)
    (hcond : c.conditioned = false) (hp : c.paid = some p)
    (hx : latestPayment cal fuel c = some x) : p ≤ x := by
  cases hd : c.decision with
  | none => simp [s056, hd] at h56
  | some a =>
    simp only [latestPayment, Option.bind_eq_some_iff] at hx
    obtain ⟨l, hl, hxl⟩ := hx
    have hn : 1 ≤ s057_c c := by unfold s057_c; split <;> omega
    have h₁ : byBusinessDay cal a (s057_c c) p = true := by
      simpa [s057, s057_start, hacc, hcond, hd, hp] using h57
    have hal : a ≤ l := by
      simp only [s056, hd, Option.any_some, Bool.and_eq_true] at h56
      exact (latestDecision_is_the_deadline cal fuel c l a hl).mp h56.1
    exact (nthBiz_is_the_deadline cal fuel l _ x p hn hxl).mp
      (by
        have := countIn_shrink cal.business (a.plus 1) (l.plus 1) p
          (Nat.add_le_add_right hal 1)
        simp only [byBusinessDay, decide_eq_true_eq] at h₁ ⊢
        omega)

/-- **The reading of § 542.058(a) not taken gives a different answer.** All
items in on Monday, 2 March 2026 (holidays left out); reasons for more time given
on 23 March, the 15th business day; acceptance on 7 May, the 45th day after;
payment on 14 May, the fifth business day after that, which is exactly
`latestPayment`. Every step meets §§ 542.055–542.057, and 14 May, the 73rd day, is
"more than 60 days". On the
reading taken (`otherStatutesReading`) the insurer complied; if 60 days were a
ceiling it would be out of compliance for having used § 542.056(d) in full. -/
theorem sixty_day_ceiling_reading_differs :
    ∃ c : Claim, s055 weekdays c = true ∧ s056 weekdays c = true ∧ s057 weekdays c = true ∧
      latestPayment weekdays 120 c = c.paid ∧
      s058 otherStatutesReading weekdays c = true ∧ s058 .outsideOnly weekdays c = false :=
  ⟨{ noticeOfClaim := date 2026 3 2, acknowledged := some (date 2026 3 3),
     investigationBegun := some (date 2026 3 3), itemsRequested := some (date 2026 3 3),
     allItemsReceived := date 2026 3 2, extensionNotice := some (date 2026 3 23),
     decision := some (date 2026 5 7), accepted := true, paid := some (date 2026 5 14) },
   by decide⟩

/-- **"holiday recognized by this state" is not tied to a list.** Items in on
Monday, 22 March 2027, written decision on 13 April. With no holidays the 15th
business day was 12 April and the decision is late; if 26 March is a holiday (Good Friday
is an "optional holiday" in Government Code § 662.003(c) and not a "legal
holiday" under § 662.021), the decision is in time. -/
theorem holiday_list_matters :
    ∃ c : Claim, s056 weekdays c = false ∧ s056 (withHoliday weekdays (date 2027 3 26)) c = true :=
  ⟨{ noticeOfClaim := date 2027 3 22, allItemsReceived := date 2027 3 22,
     decision := some (date 2027 4 13), accepted := true }, by decide⟩

/-- **§ 542.056(c) and a rejection in the extended period.** A rejection on
1 May 2026, the 60th day, after a timely (d) notice, that gives no reasons: in breach if (c) reaches
it (the reading `s056_c` takes), not in breach on the bare words of (c). -/
theorem reasons_in_the_extension_turn_on_reading :
    ∃ c : Claim, s056_d weekdays c (date 2026 5 1) = true ∧ c.decision = some (date 2026 5 1) ∧
      s056_c c = false ∧ s056_c_literal weekdays c = true :=
  ⟨{ noticeOfClaim := date 2026 3 2, allItemsReceived := date 2026 3 2,
     extensionNotice := some (date 2026 3 23), decision := some (date 2026 5 1) }, by decide⟩

/-- **Any non-compliance triggers § 542.060.** An acknowledgment one day late,
then a decision and payment in time on either reading of § 542.058(a): the
insurer is "not in compliance with this subchapter" and (a) makes it liable for
interest "on the amount of the claim", though no payment was ever late. -/
theorem late_acknowledgment_alone_triggers_060 :
    ∃ c : Claim, s055_a1 weekdays c = false ∧ s056 weekdays c = true ∧ s057 weekdays c = true ∧
      s058 .thisSubchapterCounts weekdays c = true ∧ s058 .outsideOnly weekdays c = true ∧
      s060_applies .thisSubchapterCounts weekdays c = true ∧
      s060_applies .outsideOnly weekdays c = true :=
  ⟨{ noticeOfClaim := date 2026 3 2, acknowledged := some (date 2026 3 18),
     investigationBegun := some (date 2026 3 3), itemsRequested := some (date 2026 3 3),
     allItemsReceived := date 2026 3 9, decision := some (date 2026 3 30), accepted := true,
     paid := some (date 2026 4 6) }, by decide⟩

/-! ### Interest -/

/-- § 542.060(c) with § 304.003(c): the Chapter 542A rate is never below 10
percent or above 20 percent a year, whatever the prime rate. -/
theorem c_rate_between_10_and_20 (prime : Nat) :
    1000 ≤ s060_c_rate prime ∧ s060_c_rate prime ≤ 2000 := by
  unfold s060_c_rate s304003_c
  repeat' split
  all_goals omega

/-- The (c) rate is at or below (a)'s 18 percent exactly when the prime rate is
13 percent or less, on the percentage-point reading taken in `s060_c_rate`.
(On the five-percent-of-the-rate reading it would be at most 15.75 percent.) -/
theorem c_rate_le_a_rate_iff (prime : Nat) : s060_c_rate prime ≤ s060_a_rate ↔ prime ≤ 1300 := by
  unfold s060_c_rate s304003_c s060_a_rate
  repeat' split
  all_goals omega

/-- More days late never means less interest. -/
theorem interest_monotone_days (claim rate d₁ d₂ : Nat) (h : d₁ ≤ d₂) :
    interest claim rate d₁ ≤ interest claim rate d₂ :=
  Nat.div_le_div_right (Nat.mul_le_mul_left _ h)

/-- Interest is linear in the days late: two stretches of delay cost what one
stretch of their combined length costs, to within the one cent lost to rounding. -/
theorem interest_splits_within_a_cent (claim rate d₁ d₂ : Nat) :
    interest claim rate d₁ + interest claim rate d₂ ≤ interest claim rate (d₁ + d₂) ∧
    interest claim rate (d₁ + d₂) ≤ interest claim rate d₁ + interest claim rate d₂ + 1 := by
  have key : ∀ u v : Nat, u / (10_000 * 365) + v / (10_000 * 365) ≤ (u + v) / (10_000 * 365) ∧
      (u + v) / (10_000 * 365) ≤ u / (10_000 * 365) + v / (10_000 * 365) + 1 := by
    intro u v
    omega
  unfold interest
  rw [Nat.mul_add]
  exact key _ _

/-! ### Worked cases (from Monday, 2 March 2026, holidays left out) -/

/-- Notice of the claim and all items in on 2 March 2026. -/
def inOn2March : Claim := { noticeOfClaim := date 2026 3 2, allItemsReceived := date 2026 3 2 }

-- § 542.055(a): the 15th day, 17 March, is in time, the 16th is not; a surplus lines
-- insurer has until 13 April.
example : s055_a weekdays inOn2March (date 2026 3 17) = true := by decide
example : s055_a weekdays inOn2March (date 2026 3 18) = false := by decide
example : nthBiz weekdays 60 (date 2026 3 2) 30 = some (date 2026 4 13) := by decide
-- § 311.014(b): notice on 7 March makes the 15th day 22 March, a Sunday, so an act on
-- Monday, 23 March, is in time and one on the 24th is not.
example : s055_a weekdays { inOn2March with noticeOfClaim := date 2026 3 7 } (date 2026 3 23)
    = true := by decide
example : s055_a weekdays { inOn2March with noticeOfClaim := date 2026 3 7 } (date 2026 3 24)
    = false := by decide
-- Latest payment: 30 March. For a surplus lines insurer, with arson and a (d) notice:
-- the decision may come on 18 May (the 16th is a Saturday), so payment by 15 June.
example : latestPayment weekdays 120 inOn2March = some (date 2026 3 30) := by
  decide
example : latestPayment weekdays 120
    { inOn2March with arsonBelieved := true, extensionNotice := some (date 2026 4 1),
                      surplusLines := true } = some (date 2026 6 15) := by decide
-- (d)'s 45 days run from the day of the notice. Given on 3 March, the decision is due by
-- 17 April and payment by 24 April; a decision on 7 May is late.
example :
    let c := { inOn2March with extensionNotice := some (date 2026 3 3) }
    latestDecision weekdays 120 c = some (date 2026 4 17) ∧
      latestPayment weekdays 120 c = some (date 2026 4 24) ∧
      s056 weekdays { c with decision := some (date 2026 5 7), accepted := true } = false := by
  decide
-- A notice on 15 April, after the 15th business day (23 March), extends nothing.
example :
    let c := { inOn2March with extensionNotice := some (date 2026 4 15) }
    latestDecision weekdays 120 c = some (date 2026 3 23) ∧
      latestPayment weekdays 120 c = some (date 2026 3 30) := by
  decide
-- § 542.058(c): the 90th day, 31 May, is a Sunday, so a life insurer may interplead on
-- Monday, 1 June.
example : s058 .outsideOnly weekdays
    { inOn2March with lifeAdverseClaim := true, interpleaded := some (date 2026 6 1) }
    = true := by decide
-- § 542.060(a) names no start day. On a $50,000 claim paid on the 100th day, 10 June, interest
-- from the 15th (a missed acknowledgment) is $2,095.89; from the 60th (§ 542.058(a)) $986.30.
example : s060_a 50_000_00 (date 2026 3 17) (date 2026 6 10) = 2_095_89 ∧
    s060_a 50_000_00 (date 2026 5 1) (date 2026 6 10) = 986_30 := by decide
-- § 542.060: one year late on $100,000 is $18,000 under (a); under (c) it is
-- $12,500 at a 7.5 percent prime rate and $19,000 at a 14 percent prime rate.
example : s060_a 100_000_00 (date 2026 3 2) (date 2027 3 2) = 18_000_00 := by decide
example : s060_c 100_000_00 750 (date 2026 3 2) (date 2027 3 2) = 12_500_00 := by decide
example : s060_c 100_000_00 1400 (date 2026 3 2) (date 2027 3 2) = 19_000_00 := by decide

namespace CaseLaw

/-- `Calendar.business_canEnd`, `weekdays`, `withHoliday` and every business-day deadline. -/
def holidayRecognizedByState : OpenQuestion where
  sections := [(.IN, "542.051"), (.GV, "311.014"), (.GV, "662.021")]
  question := "Which days are a \"holiday recognized by this state\" in § 542.051(1)? In \
    particular, is every legal holiday under Government Code § 662.021 one, so that a business \
    day is always a day a § 311.014(b) period may end on?"
  assumed := "Yes: every § 662.021 legal holiday is a holiday recognized by this state \
    (`Calendar.business_canEnd`); which other days count is left to the caller's calendar."

/-- `s055_a2`, and through it `s055`, `compliant` and `s060_applies`. -/
def anyInvestigation : OpenQuestion where
  sections := [(.IN, "542.055")]
  question := "Does § 542.055(a)(2), \"commence any investigation of the claim\", require some \
    investigation to begin within the period in every case, or may an insurer that needs none \
    begin none?"
  assumed := "Some investigation is always owed within the § 542.055(a) period (`s055_a2`)."

/-- `s056_c`, `s056` (contrast `s056_c_literal`). -/
def reasonsInExtendedRejection : OpenQuestion where
  sections := [(.IN, "542.056"), (.IN, "542.054")]
  question := "When an insurer extends its time under § 542.056(d) and then rejects the claim, \
    must the rejection state the reasons under § 542.056(c), which speaks only of \"the notice \
    required by Subsection (a) or (b)\"?"
  assumed := "Yes: (d) moves the day of the notice and nothing else, so reasons are owed \
    (`s056_c`), not only in a notice given within the (a) or (b) period (`s056_c_literal`)."

/-- `s057_start`, `s057`. -/
def actBeforeNotice : OpenQuestion where
  sections := [(.IN, "542.057")]
  question := "Under § 542.057(b), if the claimant performed the act payment is conditioned on \
    before the insurer gave notice that it will pay, does the payment period still run from \
    \"the date the act is performed\"?"
  assumed := "Yes: the act's date is taken as written, even if earlier than the notice \
    (`s057_start`)."

/-- `otherStatutesReading`, `s058_a`, `s058`, `compliant` (contrast `sixty_day_ceiling_reading_differs`). -/
def otherApplicableStatutes : OpenQuestion where
  sections := [(.IN, "542.058"), (.IN, "542.057"), (.IN, "542.056"), (.GV, "311.026")]
  question := "Is § 542.057 one of the \"other applicable statutes\" whose period displaces the \
    60 days of § 542.058(a), so an accepted claim is late under (a) once the § 542.057 period \
    passes, or are the 60 days an outer limit measured only against statutes outside the \
    subchapter?"
  assumed := "§ 542.057 counts and § 542.056(d) \"otherwise provide[s]\" \
    (`otherStatutesReading = thisSubchapterCounts`), not `outsideOnly`."

/-- `s058`, `s058_b`, `s058_c`. -/
def lifeInterpleaderAndInvalidity : OpenQuestion where
  sections := [(.IN, "542.058")]
  question := "Does § 542.058(c)'s 90-day rule for a life insurer facing adverse claims replace \
    the 60 days of § 542.058(a) as an \"otherwise provided\" rule, and does § 542.058(b)'s \
    finding of invalidity, which lifts only \"Subsection (a)\", leave (c) in force?"
  assumed := "(c) replaces (a) for such claims and (b) is not applied to (c) (`s058`)."

/-- `s060_c_rate`, `s060_c`. -/
def addingFivePercent : OpenQuestion where
  sections := [(.IN, "542.060"), (.FI, "304.003")]
  question := "Does § 542.060(c)'s \"adding five percent to the interest rate determined under \
    Section 304.003\" add five percentage points, or five percent of that rate?"
  assumed := "Five percentage points a year (`s060_c_rate`)."

/-- `interest`, `s060_a`, `s060_c`, and the worked interest examples. -/
def interestComputation : OpenQuestion where
  sections := [(.IN, "542.060")]
  question := "How is § 542.060 interest computed: is the 18 percent \"a year\" of (a) simple \
    interest like (c)'s, is a year 365 days, and how is a fraction of a cent treated?"
  assumed := "Simple interest for both (a) and (c), a 365-day year, fractions of a cent dropped \
    (`interest`, `s060_a`)."

/-- `s060_c`. -/
def accrualDayCount : OpenQuestion where
  sections := [(.IN, "542.060")]
  question := "Under § 542.060(c), interest \"accrues beginning on the date the claim was required \
    to be paid\": does that day count, and does the day of payment?"
  assumed := "The required day counts and the day of payment does not: \
    `daysBetween requiredToBePaid upTo` days (`s060_c`)."

theorem holidayRecognizedByState_settled : Settled holidayRecognizedByState := sorry
theorem anyInvestigation_settled : Settled anyInvestigation := sorry
theorem reasonsInExtendedRejection_settled : Settled reasonsInExtendedRejection := sorry
theorem actBeforeNotice_settled : Settled actBeforeNotice := sorry
theorem otherApplicableStatutes_settled : Settled otherApplicableStatutes := sorry
theorem lifeInterpleaderAndInvalidity_settled : Settled lifeInterpleaderAndInvalidity := sorry

def addingFivePercent_statute : StatuteAnswer addingFivePercent where
  citation := "Tex. Ins. Code § 542.060(c)"
  code := .IN
  sect := "542.060"
  words := "at the rate determined on the date of judgment by adding five percent to the interest rate \
    determined under Section 304.003, Finance Code"
  holding := "Five percent is added to the rate itself, which is an annual percentage, so the result is \
    the § 304.003 rate plus five points. Taking five percent of that rate and adding it would \
    be increasing the rate by five percent, which is not what the words say."
  changed := false

theorem interestComputation_settled : Settled interestComputation := sorry
theorem accrualDayCount_settled : Settled accrualDayCount := sorry

end CaseLaw

end TxLaw.Rules.IN.InsurancePromptPayment
