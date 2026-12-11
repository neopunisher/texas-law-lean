import TxLaw.Rules.Core

/-!
# Finance Code §§ 342.154–342.155, 348.506–348.507: license fee and lapse

Written from the official text as downloaded (current through 2025). The same
two sections recur in chapters 342 (consumer loans), 348 (motor vehicle
installment sales), 351, 353 and 393; this file reads the copies in 342 and 348.

* §§ 342.154 and 348.506: the license holder "shall pay" the fee "not later
  than" a day before "the date the license expires". Chapter 342 says
  "30 days before"; chapter 348 says "the 30th day before".
* §§ 342.155 and 348.507 (word for word the same): if the fee "is not paid
  before the 16th day after the date on which the written notice of delinquency
  of payment has been given", "the license expires on that day".

Days are whole days on one running count (`Day`). Through § 1.002 the Code
Construction Act applies, so a period of days excludes the first day and
includes the last (Gov't Code § 311.014(a)); under that rule the two wordings
of the deadline give the same day (`wordings_agree`), and the "clear days"
reading is displaced (`clear_days_reading_is_one_day_earlier`).

Gov't Code § 311.014(b) ("any period" whose last day is a Saturday, Sunday or
legal holiday is extended) bears on both periods here:
* the 16 days of § 342.155, counted forward from notice: applied by
  `lapseDayWith (nextOpenFwd c 30)`; `lapseDay` leaves it out (a **choice**,
  right only when the 16th day is an open day; `weekend_rule_can_save_a_license`);
* the fee deadline, counted back from expiry: there (b) can be read three ways,
  and if it reaches the 342 "period" but not 348's named day, the two chapters
  part (`weekend_rule_gives_three_deadlines`, `weekend_rule_can_part_the_chapters`).

A notice counts only once the fee is delinquent: the words "notice of
delinquency of payment" require it (`noticeEffective`). A license is valid only
for its term (§§ 342.106, 348.5055), so § 342.155 can end it early but not
extend it (`endsOn`, a recorded choice).

Not modelled: the amount of the fee (set by finance commission rule under
§ 14.107, prorated under § 14.112(c)); the length of the term (rule under
§ 14.112, §§ 342.106, 348.5055); renewal for a new term; who gives the notice,
how, and whether it is "given" when sent or when received; refusal to renew
(§§ 342.1555, 348.5065); what follows a lapse; the holiday calendar. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.FI.LicenseFeeLapseTemplate

/-! ## 1. Types -/

/-- A day on one running count of calendar days. Notation for `Nat`. -/
local notation "Day" => Nat

/-- Which chapter's copy of the fee section. -/
inductive Chapter where
  | ch342 | ch348
  deriving DecidableEq, Repr

/-- Days on which the period-end rule of Gov't Code § 311.014(b) bites:
"a Saturday, Sunday, or legal holiday". -/
abbrev Closed := Day → Bool

/-- What §§ 342.154–342.155 and 348.506–348.507 ask about one license. -/
structure Facts where
  /-- "the date the license expires": the end of the term set by rule under
  § 14.112 (§§ 342.106, 348.5055). §§ 342.154, 348.506 -/
  expires : Day
  /-- The day the fee was paid, if it was. §§ 342.154, 342.155 -/
  paidOn : Option Day := none
  /-- The day "the written notice of delinquency of payment has been given to
  the license holder", if it has been. §§ 342.155, 348.507 -/
  noticeOn : Option Day := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Gov't Code § 311.014(a), counted back from `x`: "the first day is excluded
and the last day is included". The days counted between a day `p` and a later
day `x` are those `d` with `p ≤ d < x`: `x` itself is the excluded first day. -/
def countBack (p : Day) : Day → Nat
  | 0 => 0
  | x + 1 => countBack p x + (if p ≤ x then 1 else 0)

/-- The reading § 311.014(a) displaces: "clear days", neither end counted
(days `d` with `p < d < x`). -/
def clearDaysBack (p x : Day) : Nat := countBack (p + 1) x

/-- § 342.154: "Not later than 30 days before the date the license expires".
Paying on `p` is on time when, counting back from expiry under § 311.014(a),
at least 30 days are left. -/
def s342_154 (p x : Day) : Bool := 30 ≤ countBack p x

/-- § 342.154 on the clear-days reading. -/
def s342_154_clear (p x : Day) : Bool := 30 ≤ clearDaysBack p x

/-- § 348.506: "the 30th day before the date the license expires". The 1st day
before `x` is `x - 1`; the 30th is `x - 30`. Meaningful only when `30 ≤ x`,
which every theorem below that uses it assumes. -/
def thirtiethDayBefore (x : Day) : Day := x - 30

/-- § 348.506: "Not later than the 30th day before the date the license expires". -/
def s348_506 (p x : Day) : Bool := p ≤ thirtiethDayBefore x

/-- Is a payment on `p` on time under the chapter's own wording? -/
def onTime : Chapter → Day → Day → Bool
  | .ch342 => s342_154
  | .ch348 => s348_506

/-- The deadline with a rule `b` for a closed last day. § 342.154's "30 days"
is a period of days, whose last day counted back is `x - 30`; `b` moves it.
§ 348.506 names "the 30th day before", read here as a day, not a period, so
`b` is not applied to it. (`onTimeWith_id`: with no rule this is `onTime`.) -/
def onTimeWith (b : Day → Day) : Chapter → Day → Day → Bool
  | .ch342, p, x => p ≤ b (x - 30)
  | .ch348, p, x => s348_506 p x

/-- §§ 342.155, 348.507: "the 16th day after the date on which the written
notice ... has been given". The 1st day after `n` is `n + 1`. -/
def sixteenthDayAfter (n : Day) : Day := n + 16

/-- "not paid before" day `d`: no payment, or a payment on `d` or later. -/
def notPaidBefore (f : Facts) (d : Day) : Bool :=
  match f.paidOn with
  | none => true
  | some p => d ≤ p

/-- The fee is delinquent on day `n`: the deadline has passed and the fee has
not been paid on or before `n`. The § 348.506 day stands in for both chapters
because the two wordings agree (`wordings_agree`), which assumes
`30 ≤ expires`; below that, `expires - 30` truncates to day 0. -/
def delinquentOn (f : Facts) (n : Day) : Bool :=
  thirtiethDayBefore f.expires < n && notPaidBefore f (n + 1)

/-- §§ 342.155, 348.507: only "the written notice of delinquency of payment"
starts the 16 days, so a notice counts only if the fee is delinquent when it
is given; before the deadline nothing is delinquent. That much is the text.
**A choice:** "delinquency" is not defined; it is read as "unpaid after the
§ 342.154/§ 348.506 deadline", so it starts the day after that deadline. A
payment on the notice day itself is treated as ending the delinquency; that
detail cannot change the lapse, since any payment before the 16th day saves. -/
def noticeEffective (f : Facts) (n : Day) : Bool := delinquentOn f n

/-- When the period of § 342.155 ends. `id` reads the 16th day as it falls;
Gov't Code § 311.014(b) moves a closed last day forward (`nextOpenFwd`). -/
abbrev Ending := Day → Day

/-- §§ 342.155, 348.507, the consequence: if the fee "is not paid before the
16th day after" an effective notice, "the license expires on that day". The day
is `ending (n + 16)`. **A choice:** the period § 311.014(b) extends is taken to
be the 16 days ending on the 16th day. -/
def lapseDayWith (ending : Ending) (f : Facts) : Option Day :=
  match f.noticeOn with
  | none => none
  | some n =>
    if noticeEffective f n && notPaidBefore f (ending (sixteenthDayAfter n))
    then some (ending (sixteenthDayAfter n)) else none

/-- **A choice:** the lapse day with no weekend rule. § 311.014(b) does reach
the 16-day period (through § 1.002), but `Facts` carries no calendar, so this
default is right only when the 16th day is not a Saturday, Sunday or legal
holiday; with a calendar `c`, use `lapseDayWith (nextOpenFwd c 30)`. -/
def lapseDay (f : Facts) : Option Day := lapseDayWith id f

/-- A reading the words "of delinquency of payment" rule out: any written
notice, even one given before the fee is due, starts the 16 days. Kept only to
show what those words do (`notice_before_delinquency_would_end_license_early`). -/
def lapseDayIgnoringDelinquency (f : Facts) : Option Day :=
  match f.noticeOn with
  | none => none
  | some n => if notPaidBefore f (n + 16) then some (n + 16) else none

/-- **A choice:** the day the license, as issued for its current term, stops
being valid. §§ 342.106 and 348.5055 make it "valid for the period prescribed"
by rule, and § 342.154 calls the term's end "the date the license expires";
§ 342.155 can only end it sooner. So it ends on the earlier of the two days.
Renewal for a new term is not modelled. -/
def endsOn (ending : Ending) (f : Facts) : Day :=
  match lapseDayWith ending f with
  | some d => min d f.expires
  | none => f.expires

/-- Gov't Code § 311.014(b), forward: "extended to include the next day that is
not a Saturday, Sunday, or legal holiday". **A choice:** the search gives up
after `k` days; no run of closed days approaches the 30 used below. -/
def nextOpenFwd (c : Closed) : Nat → Day → Day
  | 0, d => d
  | k + 1, d => if c d then nextOpenFwd c k (d + 1) else d

/-- § 311.014(b) read in the direction of counting, for a period counted back
from expiry: the period grows to include the next earlier open day. -/
def nextOpenBack (c : Closed) : Nat → Day → Day
  | 0, d => d
  | k + 1, d => if c d then nextOpenBack c k (d - 1) else d

/-- A calendar for worked cases: day 0 is a Monday; no holidays. -/
def weekend : Closed := fun d => d % 7 == 5 || d % 7 == 6

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FI, "342.154"), (.FI, "342.155"), (.FI, "348.506"), (.FI, "348.507"),
   (.FI, "14.107"), (.FI, "14.112"), (.FI, "342.106"), (.FI, "348.5055"),
   (.FI, "342.1555"), (.FI, "348.5065"), (.FI, "1.002"), (.GV, "311.014"),
   (.GV, "311.002"), (.FI, "351.154"), (.FI, "351.155"), (.FI, "353.506"),
   (.FI, "353.507"), (.FI, "393.612"), (.FI, "393.613")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- Counting back under § 311.014(a) gives the plain difference of days. -/
theorem countBack_eq (p x : Day) : countBack p x = x - p := by
  induction x with
  | zero => simp [countBack]
  | succ x ih =>
    simp only [countBack, ih]
    split <;> omega

/-- **"30 days before" and "the 30th day before" give the same deadline**,
once § 311.014(a) is applied through § 1.002: the copies in chapters 342 and
348 agree for every payment day. -/
theorem wordings_agree (p x : Day) (hx : 30 ≤ x) :
    onTime .ch342 p x = onTime .ch348 p x := by
  simp only [onTime, s342_154, s348_506, thirtiethDayBefore, countBack_eq]
  by_cases h : p ≤ x - 30
  · simp [h]; omega
  · simp [h]; omega

/-- The last day to pay is the 30th day before expiry, and the day after it is
late. -/
theorem last_day_to_pay (x : Day) (hx : 30 ≤ x) :
    onTime .ch342 (x - 30) x = true ∧ onTime .ch342 (x - 29) x = false := by
  simp only [onTime, s342_154, countBack_eq]
  constructor <;> simp <;> omega

/-- Without § 311.014(a), "30 days before" read as 30 clear days would make the
last day to pay one day earlier. § 1.002 applies the Construction Act, so this
is a reading the printed text rules out, not a second answer. -/
theorem clear_days_reading_is_one_day_earlier (x : Day) (hx : 30 ≤ x) :
    onTime .ch342 (x - 30) x = true ∧ s342_154_clear (x - 30) x = false ∧
    s342_154_clear (x - 31) x = (31 ≤ x) := by
  simp only [onTime, s342_154, s342_154_clear, clearDaysBack, countBack_eq]
  refine ⟨?_, ?_, ?_⟩ <;> simp <;> omega

/-- With no weekend rule, `onTimeWith` is `onTime` in both chapters. -/
theorem onTimeWith_id (ch : Chapter) (p x : Day) (hx : 30 ≤ x) :
    onTimeWith id ch p x = onTime ch p x := by
  cases ch
  · simp only [onTimeWith, onTime, s342_154, countBack_eq, id]
    by_cases h : p ≤ x - 30
    · simp [h]; omega
    · simp [h]; omega
  · rfl

/-- A payment on time can never be followed by a lapse: an effective notice
needs the fee to be unpaid after the deadline. (Rests on `noticeEffective`.) -/
theorem paid_on_time_never_lapses (ending : Ending) (f : Facts) (p : Day)
    (hp : f.paidOn = some p) (ht : s348_506 p f.expires = true) :
    lapseDayWith ending f = none := by
  unfold lapseDayWith
  split
  · rfl
  · rename_i n _
    have hne : noticeEffective f n = false := by
      revert ht
      simp [s348_506, noticeEffective, delinquentOn, notPaidBefore, hp, thirtiethDayBefore]
      intro h1 h2
      have := of_decide_eq_true h1
      have := of_decide_eq_true h2
      omega
    simp [hne]

/-- What a lapse needs: a notice, given after the deadline, and the lapse falls
on the (possibly extended) 16th day after it. -/
theorem lapse_some (ending : Ending) (f : Facts) (d : Day)
    (hd : lapseDayWith ending f = some d) :
    ∃ n, f.noticeOn = some n ∧ thirtiethDayBefore f.expires < n ∧
      d = ending (sixteenthDayAfter n) := by
  unfold lapseDayWith at hd
  split at hd
  · simp at hd
  · rename_i n hn
    by_cases hc : (noticeEffective f n && notPaidBefore f (ending (sixteenthDayAfter n))) = true
    · simp only [hc, ite_true, Option.some.injEq] at hd
      simp only [noticeEffective, delinquentOn, Bool.and_eq_true, decide_eq_true_eq] at hc
      exact ⟨n, hn, hc.1.1, hd.symm⟩
    · simp [hc] at hd

/-- **A lapse is never earlier than notice + 16**, on any reading of the end
of the period that does not move it back. -/
theorem lapse_not_before_notice_plus_16 (ending : Ending) (hend : ∀ d, d ≤ ending d)
    (f : Facts) (n d : Day) (hn : f.noticeOn = some n) (hd : lapseDayWith ending f = some d) :
    n + 16 ≤ d := by
  obtain ⟨m, hm, _, hdm⟩ := lapse_some ending f d hd
  rw [hn, Option.some.injEq] at hm
  have := hend (sixteenthDayAfter m)
  simp only [sixteenthDayAfter] at this hdm
  omega

/-- Nor earlier than the 17th day after the fee deadline, since the notice
cannot come before the fee is delinquent. (Rests on `noticeEffective`.) -/
theorem lapse_after_deadline (ending : Ending) (hend : ∀ d, d ≤ ending d)
    (f : Facts) (d : Day) (hd : lapseDayWith ending f = some d) :
    thirtiethDayBefore f.expires + 17 ≤ d := by
  obtain ⟨n, _, hlt, hdn⟩ := lapse_some ending f d hd
  have := hend (sixteenthDayAfter n)
  simp only [sixteenthDayAfter] at this hdn
  omega

/-- **§ 342.155 can cut a term short only after an early notice.** If the
license ends before its term does, a notice was given after the fee deadline
and more than 16 days before expiry: on the plain day count, between the 29th
and the 17th day before expiry. (Rests on `endsOn` and `noticeEffective`.) -/
theorem lapse_cuts_term_only_after_early_notice (ending : Ending)
    (hend : ∀ d, d ≤ ending d) (f : Facts) (h : endsOn ending f < f.expires) :
    ∃ n, f.noticeOn = some n ∧ thirtiethDayBefore f.expires < n ∧ n + 16 < f.expires := by
  unfold endsOn at h
  split at h
  · rename_i d hd
    obtain ⟨n, hn, hlt, hdn⟩ := lapse_some ending f d hd
    have := hend (sixteenthDayAfter n)
    simp only [sixteenthDayAfter] at this hdn
    refine ⟨n, hn, hlt, ?_⟩
    have : min d f.expires = d ∨ min d f.expires = f.expires := by omega
    omega
  · omega

/-- Paying on the 15th day after notice saves the license; paying on the 16th
does not, when the 16th day is an open day: "before the 16th day" excludes that
day, where the fee deadline's "not later than" includes its day. -/
theorem sixteenth_day_is_too_late (c : Closed) (x n : Day) (hn : x - 30 < n)
    (hc : c (n + 16) = false) :
    lapseDayWith (nextOpenFwd c 30)
      { expires := x, noticeOn := some n, paidOn := some (n + 15) } = none ∧
    lapseDayWith (nextOpenFwd c 30)
      { expires := x, noticeOn := some n, paidOn := some (n + 16) } = some (n + 16) := by
  have h : nextOpenFwd c 30 (n + 16) = n + 16 := by simp [nextOpenFwd, hc]
  simp [lapseDayWith, sixteenthDayAfter, h, noticeEffective, delinquentOn, notPaidBefore,
    thirtiethDayBefore, hn]

/-- With § 311.014(b), the 16th day falling on a Saturday moves to Monday, and
a payment on the Saturday or Sunday then saves the license; `lapseDay`, which
leaves (b) out, would end it. -/
theorem weekend_rule_can_save_a_license :
    lapseDay { expires := 100, noticeOn := some 73, paidOn := some 89 } = some 89 ∧
    lapseDayWith (nextOpenFwd weekend 30)
      { expires := 100, noticeOn := some 73, paidOn := some 89 } = none := by
  decide

/-- Missing the § 342.154 deadline does not by itself end the license: a fee
paid late, but before the 16th day after notice, keeps it. -/
theorem late_payment_can_still_save :
    ∃ f : Facts, ∃ p, f.paidOn = some p ∧ onTime .ch342 p f.expires = false ∧
      f.noticeOn.isSome ∧ lapseDay f = none :=
  ⟨{ expires := 100, noticeOn := some 72, paidOn := some 80 }, 80,
    rfl, by decide, rfl, by decide⟩

/-- **What "of delinquency of payment" does.** Without those words a notice
given before the fee is due would end the license on its 16th day: here day 36,
though the fee is not due until day 70. With them, no lapse. -/
theorem notice_before_delinquency_would_end_license_early :
    ∃ f : Facts, ∃ d, lapseDayIgnoringDelinquency f = some d ∧
      d < thirtiethDayBefore f.expires ∧ lapseDay f = none :=
  ⟨{ expires := 100, noticeOn := some 20 }, 36, rfl, by decide, by decide⟩

/-- If the deadline falls on an open day, § 311.014(b) changes nothing on any
reading. -/
theorem open_deadline_is_unmoved (c : Closed) (x : Day) (h : c (x - 30) = false) :
    nextOpenBack c 30 (x - 30) = x - 30 ∧ nextOpenFwd c 30 (x - 30) = x - 30 := by
  simp [nextOpenBack, nextOpenFwd, h]

/-- **§ 311.014(b) can give three deadlines under § 342.154.** It extends a
period whose last day is closed "to include the next day" that is open, words
written for a period counted forward; the fee period is counted back from
expiry. Expiry on day 105 puts the last day at day 75, a Saturday. Not applying
(b) leaves day 75 the last day to pay; extending the period further back makes
it Friday, day 74; moving to the next open calendar day makes it Monday,
day 77 (a reading that treats (b) as moving a due date, though day 77 already
lies inside the period, so it is not "extended to include" it). -/
theorem weekend_rule_gives_three_deadlines :
    weekend 75 = true ∧
    onTimeWith id .ch342 75 105 = true ∧ onTimeWith id .ch342 76 105 = false ∧
    onTimeWith (nextOpenBack weekend 30) .ch342 74 105 = true ∧
    onTimeWith (nextOpenBack weekend 30) .ch342 75 105 = false ∧
    onTimeWith (nextOpenFwd weekend 30) .ch342 77 105 = true ∧
    onTimeWith (nextOpenFwd weekend 30) .ch342 78 105 = false := by
  decide

/-- **If (b) reaches the 342 "period" but not 348's named day, the chapters
part**, whichever way (b) moves the day. If (b) is applied to both alike, they
agree again (`onTimeWith` with `id`, `wordings_agree`). -/
theorem weekend_rule_can_part_the_chapters :
    onTimeWith (nextOpenBack weekend 30) .ch342 75 105 = false ∧
    onTimeWith (nextOpenBack weekend 30) .ch348 75 105 = true ∧
    onTimeWith (nextOpenFwd weekend 30) .ch342 77 105 = true ∧
    onTimeWith (nextOpenFwd weekend 30) .ch348 77 105 = false := by
  decide

/-- Forward extension never moves a day earlier. -/
theorem nextOpenFwd_ge (c : Closed) (k : Nat) (d : Day) : d ≤ nextOpenFwd c k d := by
  induction k generalizing d with
  | zero => simp [nextOpenFwd]
  | succ k ih =>
    simp only [nextOpenFwd]
    split
    · have := ih (d + 1); omega
    · exact Nat.le_refl _

/-- So the floor of notice + 16 holds with § 311.014(b) applied to the 16th day
as well. -/
theorem lapse_not_before_notice_plus_16_weekend (c : Closed) (f : Facts) (n d : Day)
    (hn : f.noticeOn = some n) (hd : lapseDayWith (nextOpenFwd c 30) f = some d) :
    n + 16 ≤ d :=
  lapse_not_before_notice_plus_16 _ (nextOpenFwd_ge c 30) f n d hn hd

/-! ### Worked cases -/

-- License expires on day 365: the fee is due by day 335 under either wording.
example : onTime .ch342 335 365 = true ∧ onTime .ch348 335 365 = true := by
  simp [onTime, s342_154, s348_506, thirtiethDayBefore, countBack_eq]
example : onTime .ch342 336 365 = false ∧ onTime .ch348 336 365 = false := by
  simp [onTime, s342_154, s348_506, thirtiethDayBefore, countBack_eq]
-- Unpaid; notice on day 340; if day 356 is an open day, the license expires then,
-- nine days before its term would have ended.
example (c : Closed) (h : c 356 = false) :
    lapseDayWith (nextOpenFwd c 30) { expires := 365, noticeOn := some 340 } = some 356 ∧
    endsOn (nextOpenFwd c 30) { expires := 365, noticeOn := some 340 } = 356 := by
  have h' : nextOpenFwd c 30 356 = 356 := by simp [nextOpenFwd, h]
  simp [endsOn, lapseDayWith, sixteenthDayAfter, h', noticeEffective, delinquentOn,
    notPaidBefore, thirtiethDayBefore]
-- Paid on day 350, after notice on day 340: saved, whatever the calendar.
example (c : Closed) :
    lapseDayWith (nextOpenFwd c 30)
      { expires := 365, noticeOn := some 340, paidOn := some 350 } = none := by
  have := nextOpenFwd_ge c 30 356
  have h2 : (nextOpenFwd c 30 356 ≤ 350) = False := by simp; omega
  simp [lapseDayWith, sixteenthDayAfter, notPaidBefore, h2]
-- Notice ten days before the term ends: the 16th day comes after it, and the
-- license ends with its term (`endsOn`).
example : endsOn id { expires := 100, noticeOn := some 90 } = 100 := by decide
-- No notice, no lapse under § 342.155, however late the fee.
example : lapseDay { expires := 365 } = none := rfl

/-! ### Questions for case law

Written down as `OpenQuestion`s (see `TxLaw.Rules.Core`); nothing above depends on them. -/

namespace CaseLaw

/-- `weekend_rule_gives_three_deadlines`, `weekend_rule_can_part_the_chapters`. -/
def weekendDeadline : OpenQuestion where
  sections := [(.FI, "342.154"), (.FI, "348.506"), (.GV, "311.014")]
  question := "When the 30th day before expiry is a Saturday, Sunday or legal holiday, \
    does Gov't Code § 311.014(b) move the fee deadline, in which direction, and \
    alike under the 342 and 348 wordings?"
  assumed := "No extension under either chapter: `onTime` and `delinquentOn` take the 30th \
    day before expiry as it falls; `onTimeWith` shows the alternatives."

/-- `lapseDayWith`, `weekend_rule_can_save_a_license`, `sixteenth_day_is_too_late`. -/
def sixteenthDayWeekend : OpenQuestion where
  sections := [(.FI, "342.155"), (.FI, "348.507"), (.GV, "311.014")]
  question := "When the 16th day after the notice of delinquency is a Saturday, Sunday or \
    legal holiday, does Gov't Code § 311.014(b) move 'the 16th day' of § 342.155 to the next \
    open day, so that a payment on the closed days is 'before the 16th day' and the license \
    expires, if at all, on the next open day?"
  assumed := "Yes: the period (b) extends is the 16 days ending on the 16th day, and \
    `lapseDayWith (nextOpenFwd c 30)` moves both the payment cutoff and the lapse day; \
    `lapseDay` omits (b) only because `Facts` carries no calendar."

/-- `noticeEffective`, `delinquentOn`, `paid_on_time_never_lapses`, `lapse_after_deadline`. -/
def meaningOfDelinquency : OpenQuestion where
  sections := [(.FI, "342.155"), (.FI, "348.507"), (.FI, "342.154"), (.FI, "348.506")]
  question := "What is the 'delinquency of payment' of § 342.155: does a written notice \
    start the 16 days only if given after the § 342.154 / § 348.506 deadline has passed with \
    the fee unpaid, and is a notice given before that deadline of no effect?"
  assumed := "Delinquency means unpaid after the 30th day before expiry, beginning the next \
    day; a notice given earlier, or after payment, does not start the 16 days (`noticeEffective`)."

/-- `endsOn`, `lapse_cuts_term_only_after_early_notice`. -/
def lapseAfterTermEnd : OpenQuestion where
  sections := [(.FI, "342.155"), (.FI, "342.106"), (.FI, "348.5055")]
  question := "When the 16th day after the notice falls after the end of the license term, \
    does the license still end with its term (§ 342.106 / § 348.5055), § 342.155 being able \
    only to shorten it, or does § 342.155 keep it alive until that 16th day?"
  assumed := "It ends on the earlier of the term end and the § 342.155 day (`endsOn`)."

theorem weekendDeadline_settled : Settled weekendDeadline := sorry
theorem sixteenthDayWeekend_settled : Settled sixteenthDayWeekend := sorry
theorem meaningOfDelinquency_settled : Settled meaningOfDelinquency := sorry
theorem lapseAfterTermEnd_settled : Settled lapseAfterTermEnd := sorry

end CaseLaw

end TxLaw.Rules.FI.LicenseFeeLapseTemplate
