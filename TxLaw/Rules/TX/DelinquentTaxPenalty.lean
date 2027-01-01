import TxLaw.Rules.Core

/-!
# Tax Code §§ 31.02 and 33.01: when a property tax is delinquent, and what it then costs

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text clause by clause, what follows.

Modelled: the delinquency date of § 31.02(a) and (a-1); the military deferral
of § 31.02(b), (c), (f); the penalty of § 33.01(a), (b), (d), (e); the interest
of § 33.01(c); and § 33.01(f). Every date is Core's `Day`, and one calendar
serves both clocks: penalty and interest count calendar months (every
delinquency date in the sections read is the first day of a month, and § 33.01
counts "month or portion of a month"), while the deferral deadline of
§ 31.02(b) counts days.

One thing the text leaves open is stated as a theorem, not settled quietly:
which July 1 the second sentence of § 33.01(a) means (`which_july1`). Choices
made to compute an answer are marked "**A choice:**" where they are made.

§ 1.06 (a last day on a weekend, holiday or day the collector's office is closed)
is applied by `totalDueOn` only, to the last day to pay, to § 31.02(b)'s 60th day
and to § 33.01(e)(2)'s notice; the other functions take each day as written.

Not modelled: how §§ 31.03 and 31.04 fix a different delinquency date (the
month is taken as given); the expiry of § 31.02(a-1) on December 31, 2026; § 31.02(d)–(e)
(notice and abatement of suit; (d) says failure to give notice "does not affect
eligibility", so notice is no condition here); § 31.02(g) (who counts as on
active duty) and the date of the transfer out of state; the sentences of
§ 33.01(a) and (c) on accrual "regardless of whether a judgment ... has been
rendered", and § 33.55 to the same effect (no judgment is modelled, so nothing
stops accrual here); waiver under § 33.011; the collection penalties of
§§ 33.07–33.11; other instalment and deferral schemes in chs. 31 and 33.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.DelinquentTaxPenalty

/-! ## 1. Types -/

/-- A calendar month as one number, months since January of year 0: `ym 2026 2`
is February 2026. -/
def ym (year month : Nat) : Nat := 12 * year + (month - 1)

/-- July of the calendar year month `m` falls in: § 33.01(a)'s "July 1 of the
year in which it becomes delinquent". -/
def julyOf (m : Nat) : Nat := 12 * (m / 12) + 6

/-- The calendar month a day falls in, as `ym`. -/
def calMonth (d : Day) : Nat := ym d.ymd.1 d.ymd.2.1

/-- The first day of calendar month `m` (as `ym`). -/
def firstOf (m : Nat) : Day := date (m / 12) (m % 12 + 1) 1

/-- Why "the chief appraiser subsequently cancels the exemption". § 33.01(d)(1)–(3) -/
inductive Cancellation where
  /-- (d)(1): a § 11.13 exemption, "because the residence was not the principal
  residence of the property owner". -/
  | notPrincipalResidence
  /-- (d)(2): a § 11.13(c) or (d) exemption "for a person who is 65 years of age
  or older", "because the property owner was younger than 65 years of age". -/
  | under65
  /-- (d)(3): a § 11.13(q) exemption, "because the property owner was younger
  than 55 years of age when the property owner's spouse died". -/
  | under55AtSpouseDeath
  deriving DecidableEq, Repr

/-- What § 33.01(d)–(e) ask about a cancelled residence homestead exemption. -/
structure Homestead where
  /-- (d): "the tax is delinquent because the property owner received an exemption". -/
  delinquentBecauseOfExemption : Bool := false
  /-- (d)(1)–(3): the grounds on which the exemption was cancelled. -/
  cancelled : List Cancellation := []
  /-- (d)(1): "additional residence homesteads" exempted for the owner that tax year. -/
  additionalHomesteads : Nat := 0
  /-- (e)(1): granted by the district or board, "not at the request or application" of the owner. -/
  grantedWithoutRequest : Bool := false
  /-- (e)(2): the day "the property owner gives to the chief appraiser ... written
  notice of circumstances that would disqualify the owner for the exemption";
  `none` if no such notice was given. -/
  disqualifyingNotice : Option Day := none
  deriving DecidableEq, Repr

/-- The two kinds of "eligible person". § 31.02(c) -/
inductive Eligible where
  /-- "a person on active military duty in this state who was transferred out of this state" -/
  | activeDutyTransferredOut
  /-- "a person in the reserve forces who was placed on active military duty and
  transferred out of this state" -/
  | reservistActivatedTransferredOut
  deriving DecidableEq, Repr

/-- How the person holds the interest in the property. § 31.02(f) -/
inductive Interest where
  /-- "owned an interest on the date the person was transferred out of this state" -/
  | ownedOnTransferDate
  /-- "acquired the interest by gift, devise, or inheritance after that date" -/
  | laterByGiftDeviseOrInheritance
  /-- Acquired after that date in another way, such as a purchase: outside (f). -/
  | laterOtherwise
  deriving DecidableEq, Repr

/-- A return to the state. § 31.02(b)(2) -/
structure Return where
  /-- The day "the person returns to the state". -/
  on : Day
  /-- How many days the person then stays: (b)(2) counts a return "for more than 10 days". -/
  days : Nat
  deriving DecidableEq, Repr

/-- What § 31.02(b), (c), (f) ask about a person in military service. Each
event is the date it occurred in the current period of service, `none` if it
has not occurred. -/
structure Service where
  /-- § 31.02(c): which kind of "eligible person", if either. -/
  eligible : Option Eligible := none
  /-- § 31.02(f) -/
  interest : Interest := .laterOtherwise
  /-- § 31.02(b)(1): the date "the person is discharged from active military service". -/
  discharged : Option Day := none
  /-- § 31.02(b)(2): "the person returns to the state for more than 10 days". -/
  returned : Option Return := none
  /-- § 31.02(b)(3): the date "the person returns to non-active duty status in the reserves". -/
  nonActive : Option Day := none
  deriving DecidableEq, Repr

/-- The facts about one tax and its payment. -/
structure Facts where
  /-- "the amount of the tax", in cents. § 33.01(a), (d). For § 33.01(b), the unpaid half. -/
  tax : Cents
  /-- "the year in which imposed". § 31.02(a) -/
  taxYear : Nat
  /-- § 31.02(a-1): a "supplemental tax bill ... mailed under Section 31.01(d-3)".
  § 31.01(d-2) confines (d-3) to "the 2025 tax year"; the flag counts only then. -/
  supplementalBill : Bool := false
  /-- The month on whose first day the tax becomes delinquent when § 31.03 (the
  second half of a split payment: July) or § 31.04 (a bill mailed late) sets a
  date other than § 31.02's; `none` otherwise. Those sections are not computed here. -/
  otherDelinquencyMonth : Option Nat := none
  /-- The date the tax is paid. Both clocks read this one date. -/
  paid : Day
  /-- § 33.01(d)–(e) -/
  homestead : Homestead := {}
  /-- § 31.02(b), § 33.01(f): `none` if no one claims the military deferral. -/
  service : Option Service := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

`s3102_*` is a subdivision of § 31.02 and `s3301_*` one of § 33.01. Penalty
and interest are in percent of the tax. -/

/-- § 31.02(a): "delinquent if not paid before February 1 of the year following
the year in which imposed". The month whose first day is the delinquency date. -/
def s3102_a (f : Facts) : Nat := ym (f.taxYear + 1) 2

/-- § 31.02(a-1): a supplemental bill is "delinquent if not paid before March
1 of the year following the year in which imposed". -/
def s3102_a1 (f : Facts) : Nat := ym (f.taxYear + 1) 3

/-- The month on whose first day the tax becomes delinquent. (a) and (a-1) both
open "Except as provided by ... Sections 31.03 and 31.04", so those come first;
(a-1) reaches only 2025 bills (see `Facts.supplementalBill`). -/
def delinquencyMonth (f : Facts) : Nat :=
  match f.otherDelinquencyMonth with
  | some m => m
  | none => if f.supplementalBill && f.taxYear == 2025 then s3102_a1 f else s3102_a f

/-- "delinquent if not paid before" the first of that month: paid in it or later. -/
def delinquent (f : Facts) : Bool := delinquencyMonth f ≤ calMonth f.paid

/-- The earlier of two days that may not have come yet. -/
def earlier : Option Day → Option Day → Option Day
  | some x, some y => some (if x ≤ y then x else y)
  | some x, none => some x
  | none, y => y

/-- § 31.02(b)(2): the day of a return "to the state for more than 10 days";
a shorter visit starts nothing. -/
def s3102_b2 (sv : Service) : Option Day :=
  sv.returned.bind fun r => if 10 < r.days then some r.on else none

/-- § 31.02(b): the last day to pay "without penalty or interest", "the 60th day after the
date on which the earliest of the following occurs": (1) discharge, (2) return to the state,
(3) return to non-active status. `none` while none of the three has happened. The day of
the event is not counted and the 60th is (Gov't Code § 311.014(a)). -/
def s3102_b (sv : Service) : Option Day :=
  (earlier sv.discharged (earlier (s3102_b2 sv) sv.nonActive)).map (·.plus 60)

/-- § 31.02(c): "Eligible person". -/
def s3102_c (sv : Service) : Bool := sv.eligible.isSome

/-- § 31.02(f): only property in which the person "owned an interest on the date the person
was transferred out of this state" or acquired one later "by gift, devise, or inheritance". -/
def s3102_f (sv : Service) : Bool := sv.interest != .laterOtherwise

/-- § 33.01(f) reaches "a delinquent tax for which a person defers payment under
Section 31.02(b)", and (b) lets the person pay "delinquent property taxes" late
only "no later than the 60th day". A tax that first becomes delinquent after
that day was never deferred under (b). **A choice:** (b) says nothing more about
when the tax must have become delinquent, so any tax delinquent on or before
that 60th day is taken as deferred, including one that became delinquent after
the discharge or return that started the 60 days. -/
def s3301_f_deferred (f : Facts) (sv : Service) : Bool :=
  match s3102_b sv with
  | none => true
  | some last => firstOf (delinquencyMonth f) ≤ last

/-- § 33.01(f): paid "on or before the date the deferral period prescribed by
[§ 31.02(b)] expires". With no (b)(1)–(3) event yet, the period is still running. -/
def paidWithinDeferral (f : Facts) (sv : Service) : Bool :=
  match s3102_b sv with
  | none => true
  | some last => f.paid ≤ last

/-- § 33.01(a), first sentence: "six percent of the amount of the tax for the first calendar
month it is delinquent plus one percent for each additional month or portion of a month the
tax remains unpaid prior to July 1 of the year in which it becomes delinquent". `dq` is the
delinquency month and `paid` the month of payment, with `dq ≤ paid`. -/
def s3301_a_monthly (dq paid : Nat) : Nat := 6 + (min paid (julyOf dq - 1) - dq)

/-- The first July 1 on which a tax delinquent from the first of `dq` can be
delinquent: this year's if the delinquency date is July 1 or earlier, else next year's. -/
def firstJuly1 (dq : Nat) : Nat := if dq ≤ julyOf dq then julyOf dq else julyOf dq + 12

/-- § 33.01(a), second sentence: "However, a tax delinquent on July 1 incurs a
total penalty of twelve percent ... without regard to the number of months the
tax has been delinquent." **A choice:** "July 1" is read as written, any July
1; the first sentence says "of the year in which it becomes delinquent" and
this one does not. See `which_july1`. A payment made on July 1 itself counts
as made while delinquent on July 1. -/
def s3301_a (dq paid : Nat) : Nat :=
  if firstJuly1 dq ≤ paid then 12 else s3301_a_monthly dq paid

/-- The other reading: only July 1 "of the year in which it becomes delinquent". -/
def s3301_a_sameYear (dq paid : Nat) : Nat :=
  if dq ≤ julyOf dq ∧ julyOf dq ≤ paid then 12 else s3301_a_monthly dq paid

/-- `pct` percent of an amount. **A choice:** fractions of a cent are dropped.
The sections read do not say how to round; see `rounding_can_move_a_cent`. -/
def pctOf (pct : Nat) (amount : Cents) : Cents := amount * pct / 100

/-- § 33.01(b): a split-payment second half not paid before July 1 "incurs a
penalty of twelve percent of the amount of unpaid tax". -/
def s3301_b (unpaid : Cents) : Cents := pctOf 12 unpaid

/-- § 33.01(c): "interest at a rate of one percent for each month or portion of
a month the tax remains unpaid", counted from the delinquency month. The text
sets no upper limit. -/
def s3301_c (dq paid : Nat) : Nat := paid - dq + 1

/-- § 33.01(d)(1): cancelled as not the principal residence, "and the property
owner received an exemption for two or more additional residence homesteads". -/
def s3301_d1 (h : Homestead) : Bool :=
  h.cancelled.contains .notPrincipalResidence && 2 ≤ h.additionalHomesteads

/-- § 33.01(d)(2): cancelled "because the property owner was younger than 65". -/
def s3301_d2 (h : Homestead) : Bool := h.cancelled.contains .under65

/-- § 33.01(d)(3): cancelled because the owner was "younger than 55 years of
age when the property owner's spouse died". -/
def s3301_d3 (h : Homestead) : Bool := h.cancelled.contains .under55AtSpouseDeath

/-- § 33.01(d): "In lieu of the penalty imposed under Subsection (a), ... a
penalty of 50 percent of the amount of the tax without regard to the number of
months", if delinquent because of an exemption described in (1)–(3). -/
def s3301_d (h : Homestead) : Bool :=
  h.delinquentBecauseOfExemption && (s3301_d1 h || s3301_d2 h || s3301_d3 h)

/-- § 33.01(e)(1): granted "not at the request or application of the property owner". -/
def s3301_e1 (h : Homestead) : Bool := h.grantedWithoutRequest

/-- § 33.01(e)(2): written notice "at any time before the date the tax becomes
delinquent", the first day of month `dq`. -/
def s3301_e2 (h : Homestead) (dq : Nat) : Bool := h.disqualifyingNotice.any (· < firstOf dq)

/-- § 33.01(e): "A penalty imposed under Subsection (d) does not apply if" (1) or (2). -/
def s3301_e (h : Homestead) (dq : Nat) : Bool := s3301_e1 h || s3301_e2 h dq

/-- § 33.01(f)(1): "interest at a rate of six percent for each year or portion
of a year the tax remains unpaid". -/
def s3301_f1 (years : Nat) : Nat := 6 * years

/-- § 33.01(f)(2): "does not incur a penalty". -/
def s3301_f2 : Nat := 0

/-- Years or portions of a year from the delinquency month to the month of
payment: "the tax remains unpaid" from its delinquency date, and § 31.02(b)
spares only a payment made "no later than the 60th day". Gov't Code
§ 311.005(12): a year "means 12 consecutive months". -/
def yearsUnpaid (dq paid : Nat) : Nat := (paid - dq) / 12 + 1

/-- The service facts, if § 31.02(b) reaches this person and property: (c) and (f). -/
def covered (f : Facts) : Option Service :=
  match f.service with
  | some sv => if s3102_c sv && s3102_f sv then some sv else none
  | none => none

/-- Which provision sets the charges: paid in time; § 31.02(b), paid within
the deferral period; § 33.01(f), deferred and paid after it; § 33.01(d) with
(e) not met; or § 33.01(a) and (c). -/
inductive Regime where
  | notDelinquent | withinDeferral | afterDeferral | homestead | ordinary
  deriving DecidableEq, Repr

/-- A tax outside § 31.02(b): (d) if it applies, else (a). (a) imposes its penalty
on every "delinquent tax"; (d) displaces it only by imposing its own penalty
"In lieu of" it. When (e) says that penalty "does not apply", nothing stands in
lieu of (a), so (a) applies on its own terms. -/
def unDeferred (f : Facts) : Regime :=
  if s3301_d f.homestead && !s3301_e f.homestead (delinquencyMonth f) then .homestead
  else .ordinary

/-- § 33.01(f) applies "Notwithstanding the other provisions of this section",
so a tax deferred under § 31.02(b) is tested first; any other tax goes to
`unDeferred`. -/
def regime (f : Facts) : Regime :=
  if !delinquent f then .notDelinquent
  else match covered f with
    | some sv =>
      if s3301_f_deferred f sv then
        (if paidWithinDeferral f sv then .withinDeferral else .afterDeferral)
      else unDeferred f
    | none => unDeferred f

/-- The penalty, in percent of the tax. -/
def penaltyPct (f : Facts) : Nat :=
  match regime f with
  | .notDelinquent | .withinDeferral => 0
  | .afterDeferral => s3301_f2
  | .homestead => 50
  | .ordinary => s3301_a (delinquencyMonth f) (calMonth f.paid)

/-- The interest, in percent of the tax. (d) replaces only "the penalty imposed
under Subsection (a)", so (c) still runs on a (d) tax. -/
def interestPct (f : Facts) : Nat :=
  match regime f with
  | .notDelinquent | .withinDeferral => 0
  | .afterDeferral => s3301_f1 (yearsUnpaid (delinquencyMonth f) (calMonth f.paid))
  | .homestead | .ordinary => s3301_c (delinquencyMonth f) (calMonth f.paid)

/-- Tax, penalty and interest together. **A choice:** interest is simple
interest on the tax alone. (c) gives a rate for "A delinquent tax" and names no
other base; (a) says "of the amount of the tax". -/
def totalDue (f : Facts) : Cents :=
  f.tax + pctOf (penaltyPct f) f.tax + pctOf (interestPct f) f.tax

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "31.02"), (.TX, "33.01"), (.TX, "31.01"), (.TX, "31.03"), (.TX, "31.04"),
   (.TX, "11.13"), (.TX, "1.06"), (.TX, "33.55"),
   (.GV, "311.005"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The usual schedule, for any year. A tax delinquent on February 1 carries
6, 7, 8, 9, 10 percent if paid in February through June, and 12 from July 1. -/
theorem february_schedule (dq n : Nat) (h : dq % 12 = 1) :
    s3301_a dq (dq + n) = if n < 5 then 6 + n else 12 := by
  unfold s3301_a firstJuly1 s3301_a_monthly julyOf
  repeat' split
  all_goals omega

/-- **Eleven percent is skipped**, except in one case: a tax that became
delinquent on January 1 and is paid in June. § 31.02 never gives a January
date; only a postponement under § 31.04 could. On every other date the penalty
steps from at most 10 straight to 12. -/
theorem eleven_only_from_january (dq paid : Nat) :
    s3301_a dq paid = 11 ↔ dq % 12 = 0 ∧ paid = dq + 5 := by
  unfold s3301_a firstJuly1 s3301_a_monthly julyOf
  repeat' split
  all_goals omega

/-- The penalty under (a) never passes 12 percent, however long the tax is unpaid. -/
theorem penalty_capped (dq paid : Nat) : s3301_a dq paid ≤ 12 := by
  unfold s3301_a firstJuly1 s3301_a_monthly julyOf
  repeat' split
  all_goals omega

/-- Paying later never lowers the penalty. -/
theorem penalty_monotone (dq p₁ p₂ : Nat) (h : p₁ ≤ p₂) : s3301_a dq p₁ ≤ s3301_a dq p₂ := by
  unfold s3301_a firstJuly1 s3301_a_monthly julyOf
  repeat' split
  all_goals omega

/-- The two readings of "delinquent on July 1" agree whenever the tax becomes
delinquent on or before July 1 of its year, which covers § 31.02(a), (a-1)
and the split payment of § 31.03. -/
theorem july1_readings_agree (dq paid : Nat) (h : dq ≤ julyOf dq) :
    s3301_a dq paid = s3301_a_sameYear dq paid := by
  unfold s3301_a s3301_a_sameYear firstJuly1
  repeat' split
  all_goals first | rfl | omega

/-- **The text does not say which July 1.** A bill mailed late enough that
§ 31.04(a) postpones delinquency to August 1, 2026, still unpaid in July 2027:
12 percent if "a tax delinquent on July 1" means any July 1, 6 percent if it
means July 1 "of the year in which it becomes delinquent". -/
theorem which_july1 :
    ∃ dq paid, dq ≤ paid ∧ s3301_a dq paid = 12 ∧ s3301_a_sameYear dq paid = 6 :=
  ⟨ym 2026 8, ym 2027 7, by decide⟩

/-- A tax that first becomes delinquent after July 1 earns no monthly increases, on either
reading: the first sentence counts only months "prior to July 1 of the year in which it
becomes delinquent". So in June 2027 a tax delinquent since August 2026 carries 6 percent
while one delinquent since February 2027 carries 10. -/
theorem older_delinquency_smaller_penalty :
    s3301_a (ym 2026 8) (ym 2027 6) = 6 ∧ s3301_a_sameYear (ym 2026 8) (ym 2027 6) = 6 ∧
    s3301_a (ym 2027 2) (ym 2027 6) = 10 := by decide

/-- On the amount of the penalty (b) and (a) agree: a second half delinquent
from July 1 is "a tax delinquent on July 1", which (a) already puts at 12 percent. -/
theorem b_agrees_with_a (dq paid : Nat) (unpaid : Cents) (hJuly : dq % 12 = 6) (h : dq ≤ paid) :
    pctOf (s3301_a dq paid) unpaid = s3301_b unpaid := by
  have h12 : s3301_a dq paid = 12 := by
    unfold s3301_a firstJuly1 s3301_a_monthly julyOf
    repeat' split
    all_goals omega
  rw [h12, s3301_b]

/-- Penalty and interest together, for a tax delinquent on February 1 and paid
`n` months later, computed clause by clause and in closed form: 7, 9, 11, 13,
15 percent through June, then 18 in July and one more each month. -/
theorem february_total (dq n : Nat) (h : dq % 12 = 1) :
    s3301_a dq (dq + n) + s3301_c dq (dq + n) = if n < 5 then 7 + 2 * n else 13 + n := by
  rw [february_schedule dq n h]
  unfold s3301_c
  split <;> omega

/-- From the twelfth month on, interest is at least the penalty: the penalty
has stopped at 12 and (c) sets no limit. -/
theorem interest_overtakes_penalty (dq paid : Nat) (h : dq + 11 ≤ paid) :
    s3301_a dq paid ≤ s3301_c dq paid := by
  have := penalty_capped dq paid
  unfold s3301_c
  omega

/-- How fractions of a cent are handled matters. On $1,234.75 paid in
February, 6 percent and 1 percent rounded down separately come to $86.42; 7
percent rounded down once is $86.43. -/
theorem rounding_can_move_a_cent :
    pctOf 6 1_234_75 + pctOf 1 1_234_75 = 86_42 ∧ pctOf 7 1_234_75 = 86_43 := by decide

/-- As long as none of (b)(1)–(3) has happened, a tax § 31.02(b) reaches carries
no penalty and no interest, however long it stays unpaid: the 60 days have not
begun, so the deferral period of § 33.01(f) has not expired. -/
theorem no_event_no_charge (f : Facts) (sv : Service) (hc : covered f = some sv)
    (h1 : sv.discharged = none) (h2 : s3102_b2 sv = none) (h3 : sv.nonActive = none) :
    penaltyPct f = 0 ∧ interestPct f = 0 := by
  have hb : s3102_b sv = none := by simp [s3102_b, earlier, h1, h2, h3]
  unfold penaltyPct interestPct regime s3301_f_deferred paidWithinDeferral
  simp only [hc, hb]
  cases delinquent f <;> simp

/-- The earlier of two days is one that has come, no later than either. -/
theorem earlier_le (a b : Option Day) (d : Day) (h : a = some d ∨ b = some d) :
    ∃ e, earlier a b = some e ∧ e ≤ d := by
  cases a <;> cases b <;> simp only [earlier, Option.some.injEq, reduceCtorEq, or_false,
    false_or, or_self] at h ⊢
  · exact ⟨d, by rw [h], Nat.le_refl _⟩
  · exact ⟨d, by rw [h], Nat.le_refl _⟩
  · rename_i x y
    by_cases hxy : x ≤ y
    · refine ⟨x, by simp [hxy], ?_⟩
      rcases h with rfl | rfl
      · exact Nat.le_refl _
      · exact hxy
    · refine ⟨y, by simp [hxy], ?_⟩
      rcases h with rfl | rfl
      · exact Nat.le_of_lt (Nat.lt_of_not_le hxy)
      · exact Nat.le_refl _

/-- "The earliest" governs: once any one of the three has happened on day `d`,
the deadline is fixed no later than day `d + 60`, whatever happens afterwards. -/
theorem earliest_event_governs (sv : Service) (d : Day)
    (h : sv.discharged = some d ∨ s3102_b2 sv = some d ∨ sv.nonActive = some d) :
    ∃ last, s3102_b sv = some last ∧ last ≤ d.plus 60 := by
  have key : ∃ e, earlier sv.discharged (earlier (s3102_b2 sv) sv.nonActive) = some e ∧ e ≤ d := by
    rcases h with h | h
    · exact earlier_le _ _ d (Or.inl h)
    · obtain ⟨e, he, hed⟩ := earlier_le _ _ d h
      obtain ⟨e', he', hee⟩ := earlier_le sv.discharged _ e (Or.inr he)
      exact ⟨e', he', Nat.le_trans hee hed⟩
  obtain ⟨e, he, hed⟩ := key
  refine ⟨e.plus 60, by simp [s3102_b, he], ?_⟩
  simp only [Day.le_def, Day.plus] at *
  omega

/-- A tax that first becomes delinquent after the 60th day was never deferred
under § 31.02(b): it is charged exactly as if no one had claimed the deferral. -/
theorem late_delinquency_not_deferred (f : Facts) (sv : Service) (last : Day)
    (hc : covered f = some sv) (hb : s3102_b sv = some last)
    (hlate : last < firstOf (delinquencyMonth f)) :
    regime f = regime { f with service := none } := by
  have hnot : s3301_f_deferred f sv = false := by
    simp only [s3301_f_deferred, hb, decide_eq_false_iff_not, Day.le_def, Day.lt_def] at *
    omega
  have hc' : covered { f with service := none } = none := rfl
  simp only [regime, hc, hc', hnot]
  rfl

/-- Missing the deferral deadline never costs more than the ordinary rule
would have: 6 percent a year from the delinquency date is at most the (a)
penalty plus (c) interest for the same months. -/
theorem missed_deferral_still_cheaper (dq paid : Nat) :
    s3301_f2 + s3301_f1 (yearsUnpaid dq paid) ≤ s3301_a dq paid + s3301_c dq paid := by
  have : 6 ≤ s3301_a dq paid := by
    unfold s3301_a s3301_a_monthly
    split <;> omega
  unfold s3301_f1 s3301_f2 yearsUnpaid s3301_c
  omega

/-! ### Worked cases -/

-- Both clocks agree on a first of the month, and on the last day of the month before.
example : firstOf (ym 2026 2) = date 2026 2 1 ∧ calMonth (date 2026 2 1) = ym 2026 2 ∧
    calMonth (date 2026 1 31) + 1 = ym 2026 2 := by decide
-- Discharged January 5, 2023: the 60th day is March 6, 2023 (March 5 in leap 2024).
example : s3102_b { discharged := some (date 2023 1 5) } = some (date 2023 3 6) ∧
    s3102_b { discharged := some (date 2024 1 5) } = some (date 2024 3 5) := by decide
-- (b)(2): a return "for more than 10 days". Ten days starts nothing; eleven starts the 60.
example : s3102_b { returned := some { on := date 2023 1 5, days := 10 } } = none ∧
    s3102_b { returned := some { on := date 2023 1 5, days := 11 } } = some (date 2023 3 6) := by
  decide
-- A 2025 tax of $2,000 paid January 15, 2026 is not delinquent; nothing is added.
example : totalDue { tax := 2_000_00, taxYear := 2025, paid := (date 2026 1 15) } = 2_000_00 := by
  decide
-- Paid in April 2026: 8 percent penalty, 3 percent interest.
example : totalDue { tax := 2_000_00, taxYear := 2025, paid := (date 2026 4 10) } = 2_220_00 := by
  decide
-- February through August 2026, penalty only.
example : (List.range 7).map (fun n => s3301_a (ym 2026 2) (ym 2026 2 + n))
    = [6, 7, 8, 9, 10, 12, 12] := by decide
-- A 2025 supplemental bill under (a-1) paid in February 2026 is in time; in March it is
-- 6 percent. The same flag on a 2024 bill changes nothing: delinquent in February 2025.
def supplemental (taxYear : Nat) (paid : Day) : Facts :=
  { tax := 300_00, taxYear := taxYear, supplementalBill := true, paid := paid }
example : penaltyPct (supplemental 2025 (date 2026 2 20)) = 0 ∧
    penaltyPct (supplemental 2025 (date 2026 3 2)) = 6 ∧
    penaltyPct (supplemental 2024 (date 2025 2 20)) = 6 := by decide
-- A bill postponed by § 31.04 to June 1: 6 percent in June, 12 a month later.
example : s3301_a (ym 2026 6) (ym 2026 6) = 6 ∧ s3301_a (ym 2026 6) (ym 2026 7) = 12 := by decide
-- (d)(1) needs "two or more additional" homesteads. Paid in March with one extra: the
-- ordinary 7 percent. With two: 50 percent, and 2 percent interest under (c) either way.
example : (List.range 3).map (fun n => penaltyPct
    { tax := 1_000_00, taxYear := 2025, paid := (date 2026 3 10),
      homestead := { delinquentBecauseOfExemption := true,
                     cancelled := [.notPrincipalResidence], additionalHomesteads := n } })
    = [7, 7, 50] := by decide
-- (d)(2) with notice under (e)(2): the 50 percent "does not apply", and (a) does on its own
-- terms: 7 percent in March. Notice must come "before the date the tax becomes
-- delinquent", 1 February 2026: on 31 January it counts, on 1 February it is too late as
-- § 33.01 reads alone. (31 January 2026 is a Saturday, so with § 1.06, `e2On`, notice on
-- Monday 2 February still counts.)
-- Without notice: 50.
def over65 (notice : Option Day) : Facts :=
  { tax := 1_000_00, taxYear := 2025, paid := date 2026 3 10,
    homestead := { delinquentBecauseOfExemption := true, cancelled := [.under65],
                   disqualifyingNotice := notice } }
example : penaltyPct (over65 (some (date 2026 1 31))) = 7 ∧
    penaltyPct (over65 (some (date 2026 2 1))) = 50 ∧ penaltyPct (over65 none) = 50 := by decide

/-- A reservist sent out of state, with a 2019 tax (delinquent February 1, 2020),
discharged January 5, 2023 (so the 60th day is March 6, 2023). `owned`: § 31.02(f). -/
def reservist (paid : Day) (owned : Bool := true) (taxYear : Nat := 2019) : Facts :=
  { tax := 1_000_00, taxYear := taxYear, paid := paid,
    service := some { eligible := some .reservistActivatedTransferredOut,
                      interest := if owned then .ownedOnTransferDate else .laterOtherwise,
                      discharged := some (date 2023 1 5) } }

-- Paying February 19, 2023, 45 days after discharge: the tax and nothing more.
example : totalDue (reservist (date 2023 2 19)) = 1_000_00 := by decide
-- Paying March 10, 2023, after the deferral period: § 33.01(f), no penalty, and 6 percent for
-- each year or part of a year since February 1, 2020 (four), so 24 percent.
example : regime (reservist (date 2023 3 10)) = .afterDeferral ∧
    totalDue (reservist (date 2023 3 10)) = 1_240_00 := by decide
-- The same dates for property bought after the transfer: § 31.02(f) leaves it out, and
-- it is 12 percent penalty and 37 percent interest.
example : totalDue (reservist (date 2023 2 19) false) = 1_490_00 := by decide
-- A 2022 tax, delinquent February 1, 2023, after the discharge but before the 60th day:
-- deferred, so paying March 1, 2023 costs nothing.
example : totalDue (reservist (date 2023 3 1) (taxYear := 2022)) = 1_000_00 := by decide
-- A 2030 tax, delinquent February 1, 2031, years after the deferral period ended: never
-- deferred, so (a) and (c) apply as to anyone. Paid March 2033: 12 + 26 percent.
example : regime (reservist (date 2033 3 15) (taxYear := 2030)) = .ordinary ∧
    totalDue (reservist (date 2033 3 15) (taxYear := 2030)) = 1_380_00 := by decide

/-! ## Weekends, holidays and office closures (§ 1.06) -/

/-- § 1.06: the last day a payment is timely. The day before the delinquency date,
or the next business day when that is a weekend, a legal holiday or, for a tax
payment, a day the collector's office is closed. `closed` marks the holidays and
closures. -/
def lastTimelyDay (closed : Holidays) (f : Facts) : Day :=
  ((firstOf (delinquencyMonth f)).minus 1).rollPast fun d => isWeekend d || closed d

/-- § 33.01(e)(2) with § 1.06: written notice given by the next business day after a
weekend or holiday that was the last day before delinquency. **A choice:** giving
that notice is an "act" § 1.06 reaches; see `CaseLaw.noticeBeforeDelinquencyRolls`.
The collector's closures are for payments only (§ 1.06(1)(B)). -/
def e2On (holiday : Holidays) (h : Homestead) (dq : Nat) : Bool :=
  h.disqualifyingNotice.any
    (· ≤ ((firstOf dq).minus 1).rollPast fun d => isWeekend d || holiday d)

/-- `totalDue` with § 1.06. `holiday` marks legal holidays and `closed` the other days
the collector's office is closed. A payment timely against the delinquency date, or
against § 31.02(b)'s 60th day for a deferred tax, owes the tax alone. A timely (e)(2)
notice takes the (d) penalty away. -/
def totalDueOn (holiday closed : Holidays) (f : Facts) : Cents :=
  let pay : Day → Day := fun d => d.rollPast fun x => isWeekend x || holiday x || closed x
  let deferredInTime : Bool :=
    match covered f with
    | some sv => s3301_f_deferred f sv && (s3102_b sv).any (fun last => f.paid ≤ pay last)
    | none => false
  if f.paid ≤ lastTimelyDay (fun x => holiday x || closed x) f || deferredInTime then f.tax
  else if e2On holiday f.homestead (delinquencyMonth f) then
    totalDue { f with homestead := { f.homestead with
                 disqualifyingNotice := some ((firstOf (delinquencyMonth f)).minus 1) } }
  else totalDue f

/-- January 31, 2027 is a Sunday: a 2026 tax paid on February 1 owes nothing more. -/
example : totalDueOn noHolidays noHolidays
    { tax := 1_000_00, taxYear := 2026, paid := date 2027 2 1 } = 1_000_00 := by decide
example : totalDueOn noHolidays noHolidays
      { tax := 1_000_00, taxYear := 2026, paid := date 2027 2 2 }
    = totalDue { tax := 1_000_00, taxYear := 2026, paid := date 2027 2 2 } := by decide

namespace CaseLaw

/-- `s3301_a`, `penaltyPct`, `totalDue`; the two readings differ (`which_july1`). -/
def whichJuly1 : OpenQuestion where
  sections := [(.TX, "33.01")]
  question := "In the second sentence of § 33.01(a), does \"a tax delinquent on July 1\" mean \
    delinquent on any July 1, or only on July 1 of the year in which it becomes delinquent \
    (the words of the first sentence), for a tax whose delinquency date falls after July 1?"
  assumed := "Any July 1 (`s3301_a`), not only that year's (`s3301_a_sameYear`)."

/-- `pctOf`, `s3301_b`, `totalDue` (`rounding_can_move_a_cent`). -/
def centRounding : OpenQuestion where
  sections := [(.TX, "33.01")]
  question := "When the § 33.01(a) penalty or § 33.01(c) interest comes to a fraction of a \
    cent, how is it rounded, and is it rounded separately for penalty and interest?"
  assumed := "Fractions of a cent are dropped, separately for the penalty and the interest (`pctOf`)."

/-- `totalDue`, `interestPct`. -/
def interestBase : OpenQuestion where
  sections := [(.TX, "33.01")]
  question := "Is § 33.01(c) interest (and § 33.01(f)(1) interest) simple interest on the \
    amount of the tax alone, or does it run on accrued penalty or interest as well?"
  assumed := "Simple interest on the tax alone (`totalDue`)."

/-- `s3301_f_deferred`, `regime`; worked case for a 2022 tax in the reservist examples. -/
def deferredAfterEvent : OpenQuestion where
  sections := [(.TX, "31.02"), (.TX, "33.01")]
  question := "Does § 31.02(b) (and so § 33.01(f)) reach a tax that first becomes delinquent \
    after the discharge or return under § 31.02(b)(1)-(3) that starts the 60 days, but on or \
    before the 60th day?"
  assumed := "Yes: any tax delinquent on or before the 60th day is deferred (`s3301_f_deferred`); \
    one first delinquent after the 60th day is not."

theorem whichJuly1_settled : Settled whichJuly1 := sorry
theorem centRounding_settled : Settled centRounding := sorry

def interestBase_statute : StatuteAnswer interestBase where
  citation := "Tex. Tax Code § 33.01(c), (f)(1)"
  code := .TX
  sect := "33.01"
  words := "A delinquent tax accrues interest at a rate of one percent for each month or portion of a \
    month the tax remains unpaid."
  holding := "Simple interest on the tax alone. What accrues interest is 'a delinquent tax', at a stated \
    rate for each period it remains unpaid, and neither § 33.01(c) nor (f)(1) adds penalty or \
    earlier interest to that base or compounds it."
  changed := false

theorem deferredAfterEvent_settled : Settled deferredAfterEvent := sorry

/-- `e2On`. -/
def noticeBeforeDelinquencyRolls : OpenQuestion where
  sections := [(.TX, "1.06"), (.TX, "33.01")]
  question := "§ 33.01(e)(2) requires written notice before the date the tax becomes \
    delinquent. When the day before that date is a weekend or holiday, does § 1.06 allow the \
    notice on the next business day?"
  assumed := "Yes (`e2On`)."

def noticeBeforeDelinquencyRolls_statute : StatuteAnswer noticeBeforeDelinquencyRolls where
  citation := "Tex. Tax Code §§ 1.06, 33.01(e)(2)"
  code := .TX
  sect := "1.06"
  words := "An act is timely if: (1) the last day for the performance of the act is: (A) a Saturday, \
    Sunday, or legal state or national holiday; ... and (2) the act is performed on the next \
    regular business day."
  holding := "Yes. Giving the § 33.01(e)(2) written notice is an act whose last day is the day before \
    the delinquency date. When that day is a Saturday, Sunday or legal holiday, the notice is \
    timely on the next regular business day."
  changed := false

end CaseLaw

end TxLaw.Rules.TX.DelinquentTaxPenalty
