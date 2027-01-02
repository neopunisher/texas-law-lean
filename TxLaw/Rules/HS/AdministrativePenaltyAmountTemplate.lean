import TxLaw.Rules.Core

/-!
# Health and Safety Code: the "AMOUNT OF PENALTY" template for administrative penalties

Seven sections of the Health and Safety Code repeat one subsection word for word
except for the total cap (subsection (a), or (c) in chapters 243 and 244):

* § 243.015(c) (ambulatory surgical centers), § 244.015(c) (birthing centers),
  § 248.102(a) (special care facilities), § 485.102(a) (abusable volatile
  chemicals), § 501.102(a) (hazardous substances): total cap **$5,000**;
* § 481.302(a) (controlled substances), § 486.022(a) (ephedrine and related
  products): total cap **$20,000**.

The template: "may not exceed $1,000 for each violation", "each day a violation
continues or occurs is a separate violation", and the total "for a violation
continuing or occurring on separate days ... may not exceed" the cap. It is
modelled once with the cap as a parameter.

For contrast, chapter 141 (youth camps) is modelled too: § 141.016(c)–(d) set
"$1,000 a day for each violation" with no total cap, and § 141.019 is its refund
rule. § 141.019(1) orders "accrued interest" remitted, but chapter 141 states
no rate and no period for it, unlike § 248.111(b)–(c) and its copies; that is
recorded here, not filled in. The refund sections of chapters 248, 481, 485, 486 and
501 (§§ 248.111, 481.311, 485.111, 486.031, 501.111) and § 141.019 state a 30-day
deadline in three different phrasings; `deadlines_agree` shows that, counted under
Government Code § 311.014(a), the three phrasings accept the same days. Whether the
weekend and holiday extension of § 311.014(b) moves "before the 31st day" the same
way as "within 30 days" is open (`b_readings_differ`); the file applies one
extension to all three, a choice recorded on `deadline`. In chapters 243 and 244
the refund step is §§ 243.016(g) and 244.016(g), which
`TxLaw.Rules.HS.AdministrativePenaltyResponseTemplate` reads.

Not modelled: the factors of each template section (subsection (b), or (d) in
§§ 243.015 and 244.015) and of § 141.016(b) (they guide discretion and fix no
number); who may be penalized (§§ 243.015(a), 244.015(a), 248.101, 481.301,
485.101, 486.021, 501.101, 141.016(a)); notice, hearing,
stay and collection; legal holidays (supplied by the caller as closed days);
the amount of interest (the rate in §§ 248.111(b) etc. is an outside figure).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.AdministrativePenaltyAmountTemplate

/-! ## 1. Types -/

/-- The Health and Safety Code chapters read here. -/
inductive Chapter where
  /-- Ch. 141, youth camps: § 141.016. -/
  | ch141
  /-- Ch. 243, ambulatory surgical centers: § 243.015. -/
  | ch243
  /-- Ch. 244, birthing centers: § 244.015. -/
  | ch244
  /-- Ch. 248, special care facilities: § 248.102. -/
  | ch248
  /-- Ch. 481, controlled substances: § 481.302. -/
  | ch481
  /-- Ch. 485, abusable volatile chemicals: § 485.102. -/
  | ch485
  /-- Ch. 486, over-the-counter sales of ephedrine and related products: § 486.022. -/
  | ch486
  /-- Ch. 501, hazardous substances: § 501.102. -/
  | ch501
  deriving DecidableEq, Repr

/-- What the refund sections ask about a penalty taken to court. -/
structure Review where
  /-- The penalty as assessed, in cents. -/
  assessed : Cents := 0
  /-- The penalty as the court's final judgment leaves it, in cents; `0` if
  "not upheld" (§ 248.111(a)) or "not assessed" (§ 141.019). -/
  judged : Cents := 0
  /-- What the person paid toward the penalty, in cents; `0` if nothing.
  "If the person paid the penalty" (§ 248.111(a)); "any penalty payment" (§ 141.019(1)). -/
  paid : Cents := 0
  /-- "If the person has posted a bond." § 141.019(2) -/
  bondPosted : Bool := false
  /-- The day the penalty was paid; Monday, 5 January 2026 unless given. § 248.111(c) -/
  paidDay : Day := date 2026 1 5
  /-- The day "the court's judgment becomes final"; Monday, 5 January 2026 unless
  given. § 248.111(a), § 141.019 -/
  finalDay : Day := date 2026 1 5
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

`$1,000` is `1_000_00` cents. -/

/-- Template (a), first clause: "The amount of the penalty may not exceed
$1,000 for each violation." -/
def perViolation : Nat := 1_000_00

/-- Template (a), first sentence, applied day by day: "each day a violation
continues or occurs is a separate violation", so each day's amount is a penalty
for one violation and may not exceed $1,000. `daily` lists the amount assessed
for each day. -/
def a1Daily (daily : List Nat) : Bool := daily.all (· ≤ perViolation)

/-- Template (a), first sentence, as a limit on the total for a violation that
continues or occurs on `days` days: at most $1,000 for each of them. (Shown to
follow from `a1Daily` in `daily_sum_bound`.) -/
def a1 (days : Nat) (total : Nat) : Bool := total ≤ days * perViolation

/-- Template (a), second sentence: "The total amount of the penalty assessed for
a violation continuing or occurring on separate days under this subsection may
not exceed" the cap. -/
def a2 (cap : Nat) (total : Nat) : Bool := total ≤ cap

/-- Template (a), both sentences. -/
def a (cap : Nat) (days : Nat) (total : Nat) : Bool := a1 days total && a2 cap total

/-- The cap in the second sentence of each copy of the template; chapter 141
has none. -/
def cap : Chapter → Option Nat
  | .ch141 => none
  | .ch243 => some 5_000_00   -- § 243.015(c)
  | .ch244 => some 5_000_00   -- § 244.015(c)
  | .ch248 => some 5_000_00   -- § 248.102(a)
  | .ch481 => some 20_000_00  -- § 481.302(a)
  | .ch485 => some 5_000_00   -- § 485.102(a)
  | .ch486 => some 20_000_00  -- § 486.022(a)
  | .ch501 => some 5_000_00   -- § 501.102(a)

/-- § 141.016(c): "The penalty may not exceed $1,000 a day for each violation."
`days` is the number of days the violation runs. -/
def c141 (days : Nat) (total : Nat) : Bool := total ≤ days * 1_000_00

/-- § 141.016(d): "Each day a violation continues may be considered a separate
violation." When the department so considers it, each day is a one-day
violation limited by (c); `daily` lists the amount assessed for each day. -/
def d141 (daily : List Nat) : Bool := daily.all (fun x => c141 1 x)

/-- Within the limits the chapter puts on the amount of the penalty, for one
violation running `days` days. -/
def lawful (ch : Chapter) (days : Nat) (total : Nat) : Bool :=
  match cap ch with
  | none => c141 days total
  | some c => a c days total

/-- The most the text allows for one violation running `days` days: the
template's two limits, the smaller of which binds. -/
def maxTotal (c : Nat) (days : Nat) : Nat := min (days * perViolation) c

/-- The most each chapter allows for one violation running `days` days. -/
def maxFor (ch : Chapter) (days : Nat) : Nat :=
  match cap ch with
  | none => days * 1_000_00
  | some c => maxTotal c days

/-! ### Refunds -/

/-- §§ 248.111(a), 481.311(a), 485.111(a), 486.031(a), 501.111(a): remittance is
ordered "if the person paid the penalty and if the amount of the penalty is
reduced or the penalty is not upheld by the court". -/
def remitOrdered (r : Review) : Bool := 0 < r.paid && r.judged < r.assessed

/-- § 141.019(1): when the judgment "that an administrative penalty ... should
be reduced or not assessed becomes final", the court orders "the appropriate
amount of any penalty payment plus accrued interest be remitted to the person". -/
def r141_1 (r : Review) : Bool := r.judged < r.assessed && 0 < r.paid

/-- § 141.019(2): "the bond be released, if the person has posted a bond." -/
def r141_2 (r : Review) : Bool := r.judged < r.assessed && r.bondPosted

/-- "The appropriate amount" to be remitted. **A choice:** no section defines
it; taken as what was paid less what the judgment leaves owing (never below
zero). -/
def appropriateAmount (r : Review) : Nat := r.paid - r.judged

/-- §§ 248.111(a), 485.111(a), 501.111(a): "within 30 days after the date that
the judgment of the court becomes final". Under Government Code § 311.014(a)
"the first day is excluded and the last day is included", so the days counted
are those from `finalDay` to `day` (`daysBetween`). **A choice:** a remittance on or before the day the
judgment becomes final is treated as timely (it counts no days); the text
speaks only of days "after" that date. The same choice is made in
`before31st` and `notLaterThan30th`. -/
def within30 (finalDay day : Day) : Bool := daysBetween finalDay day ≤ 30

/-- §§ 481.311(a), 486.031(a): "before the 31st day after the date that the
judgment of the court becomes final". -/
def before31st (finalDay day : Day) : Bool := day < finalDay.plus 31

/-- § 141.019(1): "not later than the 30th day after that date". -/
def notLaterThan30th (finalDay day : Day) : Bool := day ≤ finalDay.plus 30

/-- Last day to remit: the 30th day after the judgment becomes final, moved
past closed days under Government Code § 311.014(b): "If the last day of any
period is a Saturday, Sunday, or legal holiday, the period is extended to
include the next day that is not". `closed` says which days are such days.
**A choice:** the search (`Day.rollPast`) gives up after 14 closed days in a
row, ample for weekends and holidays, and the same extension is applied to all
three phrasings above, treating each as a 30-day period whose last day is the
30th day after. "Before the 31st day" can also be read as a period whose last
day is the 31st; under (b) that reading extends differently
(`before31stExtended`, `b_readings_differ`). -/
def deadline (closed : Day → Bool) (finalDay : Day) : Day := (finalDay.plus 30).rollPast closed 14

/-- The other reading of §§ 481.311(a), 486.031(a) under § 311.014(b), NOT the
one this file uses: the period ends on "the 31st day", which is extended if
closed, and remittance must come before the (extended) day. Returns the last
day on which remittance is still in time. -/
def before31stExtended (closed : Day → Bool) (finalDay : Day) : Day :=
  ((finalDay.plus 31).rollPast closed 14).minus 1

/-- §§ 248.111(c) etc.: interest is paid "for the period beginning on the date
the penalty is paid and ending on the date the penalty is remitted". -/
def interestDays (r : Review) (remitDay : Day) : Nat := daysBetween r.paidDay remitDay

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.HS, "243.015"), (.HS, "244.015"), (.HS, "248.102"), (.HS, "481.302"), (.HS, "485.102"), (.HS, "486.022"), (.HS, "501.102"),
   (.HS, "141.019"), (.HS, "141.016"), (.HS, "141.017"), (.HS, "141.018"), (.HS, "141.020"),
   (.HS, "248.101"), (.HS, "248.108"), (.HS, "248.111"), (.HS, "481.301"), (.HS, "481.311"),
   (.HS, "485.101"), (.HS, "485.111"), (.HS, "486.021"), (.HS, "486.031"), (.HS, "501.101"),
   (.HS, "501.111"), (.GV, "311.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The day-by-day reading gives the total limit `a1`: if no day's amount
exceeds $1,000, the total does not exceed $1,000 times the number of days. -/
theorem daily_sum_bound (daily : List Nat) (h : a1Daily daily = true) :
    a1 daily.length daily.sum = true := by
  simp only [a1, decide_eq_true_eq]
  induction daily with
  | nil => simp
  | cons x xs ih =>
    simp only [a1Daily, List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    have ih' := ih (by simpa [a1Daily] using h.2)
    have hx := h.1
    simp only [List.sum_cons, List.length_cons, Nat.succ_mul]
    simp only [perViolation] at *
    omega

/-- Which of the two limits is the smaller. -/
private theorem min_cases (x y : Nat) : (min x y = x ∧ x ≤ y) ∨ (min x y = y ∧ y < x) := by
  rw [Nat.min_def]
  split
  · exact Or.inl ⟨rfl, by assumption⟩
  · exact Or.inr ⟨rfl, by omega⟩

/-- **The total is the smaller of $1,000 a day and the cap.** A total is lawful
under the template exactly when it is at most `maxTotal`; and `maxTotal` is
itself lawful, so it is the greatest lawful amount. -/
theorem a_iff_le_max (c days total : Nat) : a c days total = true ↔ total ≤ maxTotal c days := by
  simp only [a, a1, a2, maxTotal, Bool.and_eq_true, decide_eq_true_eq]
  simp only [perViolation]
  rcases min_cases (days * 1_000_00) c with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> rw [h1] <;> omega

theorem maxTotal_lawful (c days : Nat) : a c days (maxTotal c days) = true :=
  (a_iff_le_max c days _).mpr (Nat.le_refl _)

/-- **The day the cap binds.** For a cap of `k` thousand dollars, the most that
can be assessed reaches the cap on day `k` and not before: day 5 for the
$5,000 chapters, day 20 for the $20,000 chapters. -/
theorem cap_binds_on_day (k days : Nat) :
    maxTotal (k * 1_000_00) days = k * 1_000_00 ↔ k ≤ days := by
  simp only [maxTotal, perViolation]
  rcases min_cases (days * 1_000_00) (k * 1_000_00) with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> rw [h1] <;> omega

/-- Once the cap binds, more days add nothing. -/
theorem days_past_cap_add_nothing (k days : Nat) (h : k ≤ days) :
    maxTotal (k * 1_000_00) (days + 1) = maxTotal (k * 1_000_00) days := by
  rw [(cap_binds_on_day k days).mpr h, (cap_binds_on_day k (days + 1)).mpr (by omega)]

/-- Before the cap binds, each further day adds exactly $1,000. -/
theorem each_day_adds_1000 (k days : Nat) (h : days < k) :
    maxTotal (k * 1_000_00) (days + 1) = maxTotal (k * 1_000_00) days + 1_000_00 := by
  simp only [maxTotal, perViolation]
  rcases min_cases (days * 1_000_00) (k * 1_000_00) with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;>
  rcases min_cases ((days + 1) * 1_000_00) (k * 1_000_00) with ⟨h3, h4⟩ | ⟨h3, h4⟩ <;>
  rw [h1, h3] <;> omega

/-- A longer violation never lowers the most that can be assessed. -/
theorem maxFor_monotone_days (ch : Chapter) (d₁ d₂ : Nat) (h : d₁ ≤ d₂) :
    maxFor ch d₁ ≤ maxFor ch d₂ := by
  have hm : d₁ * 1_000_00 ≤ d₂ * 1_000_00 := Nat.mul_le_mul_right _ h
  have key : ∀ c, min (d₁ * 1_000_00) c ≤ min (d₂ * 1_000_00) c := fun c => by
    rcases min_cases (d₁ * 1_000_00) c with ⟨h1, _⟩ | ⟨h1, _⟩ <;>
    rcases min_cases (d₂ * 1_000_00) c with ⟨h3, _⟩ | ⟨h3, _⟩ <;>
    omega
  rcases hc : cap ch with _ | c
  · simp only [maxFor, hc]; exact hm
  · simp only [maxFor, maxTotal, perViolation, hc]; exact key c

/-- For each number of days, every $20,000 chapter allows at least what every
$5,000 chapter allows. -/
theorem caps_ordered (ch ch' : Chapter) (days : Nat)
    (h : cap ch = some 5_000_00) (h' : cap ch' = some 20_000_00) :
    maxFor ch days ≤ maxFor ch' days := by
  simp only [maxFor, h, h', maxTotal, perViolation]
  rcases min_cases (days * 1_000_00) 5_000_00 with ⟨h1, _⟩ | ⟨h1, _⟩ <;>
  rcases min_cases (days * 1_000_00) 20_000_00 with ⟨h3, _⟩ | ⟨h3, _⟩ <;>
  rw [h1, h3] <;> omega

/-- For each number of days, chapter 141 allows at least what any chapter allows. -/
theorem ch141_allows_most (ch : Chapter) (days : Nat) :
    maxFor ch days ≤ maxFor .ch141 days := by
  cases ch <;> simp only [maxFor, cap, maxTotal, perViolation] <;>
    first | exact Nat.le_refl _ | exact Nat.min_le_left _ _

/-- The seven copies differ only in the cap. A 20-day violation: $5,000 under
chapters 243, 244, 248, 485 and 501; $20,000 under chapters 481 and 486; $20,000 under
chapter 141 too, which has no cap. -/
theorem twenty_days :
    maxFor .ch243 20 = 5_000_00 ∧ maxFor .ch244 20 = 5_000_00 ∧
    maxFor .ch248 20 = 5_000_00 ∧ maxFor .ch485 20 = 5_000_00 ∧ maxFor .ch501 20 = 5_000_00 ∧
    maxFor .ch481 20 = 20_000_00 ∧ maxFor .ch486 20 = 20_000_00 ∧
    maxFor .ch141 20 = 20_000_00 :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Chapter 141 has no total cap: for any amount, a violation that runs long
enough may lawfully be penalized by more. Subsection (c) already reads "$1,000
a day", so the bound grows with each day whether or not the department treats
the days as separate violations under (d) (see `d141_within_c141`). -/
theorem ch141_uncapped (amount : Nat) :
    ∃ days, amount < maxFor .ch141 days ∧ lawful .ch141 days (maxFor .ch141 days) = true := by
  refine ⟨amount / 1_000_00 + 1, ?_, ?_⟩
  · show amount < (amount / 1_000_00 + 1) * 1_000_00
    omega
  · simp [lawful, maxFor, cap, c141]

/-- § 141.016(d) says the department "may" treat each day as a separate
violation. Doing so allows no more than (c) already allows: day amounts each
within (c) for one day add up to a total within (c) for the whole run. -/
theorem d141_within_c141 (daily : List Nat) (h : d141 daily = true) :
    c141 daily.length daily.sum = true := by
  have h' : a1Daily daily = true := by
    simp only [d141, c141, a1Daily, perViolation, Nat.one_mul] at h ⊢; exact h
  have := daily_sum_bound daily h'
  simp only [a1, c141, perViolation] at this ⊢
  exact this

/-- **One violation, one cap, however its days fall.** The cap covers "a
violation continuing or occurring on separate days", so the same violation
repeated on non-consecutive days stays under one cap: whatever the number of
days, the most that can be assessed for it never passes the chapter's cap. -/
theorem one_violation_one_cap (ch : Chapter) (c days : Nat) (h : cap ch = some c) :
    maxFor ch days ≤ c := by
  simp only [maxFor, h, maxTotal]
  exact Nat.min_le_right _ _

-- Two distinct violations (different rules or conduct, a fact the caller
-- supplies) each carry their own cap: ten days of each under ch. 248 allow
-- $5,000 apiece.
example : maxFor .ch248 10 + maxFor .ch248 10 = 10_000_00 := rfl

/-- **Under § 311.014(a) the three deadlines agree.** Counting days only
(first day excluded, last included, no weekend extension), "within 30 days
after" (§ 248.111 and others), "before the 31st day after" (§§ 481.311,
486.031) and "not later than the 30th day after" (§ 141.019) accept the same
days. Whether § 311.014(b) extends them alike is a separate question
(`b_readings_differ`). -/
theorem deadlines_agree (finalDay day : Day) :
    (within30 finalDay day = before31st finalDay day) ∧
    (before31st finalDay day = notLaterThan30th finalDay day) := by
  simp only [within30, before31st, notLaterThan30th]
  constructor <;> apply Bool.eq_iff_iff.mpr <;>
    simp only [decide_eq_true_eq] <;>
    simp only [daysBetween, Day.le_def, Day.lt_def, Day.plus] <;> omega

/-- The § 311.014(b) extension never shortens the period. -/
theorem deadline_at_least_30 (closed : Day → Bool) (finalDay : Day) :
    finalDay.plus 30 ≤ deadline closed finalDay := Day.le_rollPast _ _ _

/-- If the 30th day is open, the deadline is the 30th day. -/
theorem deadline_open (closed : Day → Bool) (finalDay : Day)
    (h : closed (finalDay.plus 30) = false) : deadline closed finalDay = finalDay.plus 30 := by
  simp [deadline, Day.rollPast, h]

/-- Under the choice made in `appropriateAmount`, the court never orders back
more than was paid. -/
theorem appropriate_le_paid (r : Review) : appropriateAmount r ≤ r.paid := Nat.sub_le _ _

/-- **Two readings of "before the 31st day" under § 311.014(b).** Read as a
30-day period (this file's `deadline`) or as a period ending on the 31st day
(`before31stExtended`), the last day to remit differs when a weekend falls
near the end, and in either direction:
* judgment final on Wednesday, 7 January 2026: the 30th day, Friday,
  6 February, is open, so it is the `deadline`; the 31st day is a Saturday,
  extended to Monday, so remitting on Sunday, 8 February, is still "before" it;
* judgment final on Thursday, 8 January 2026: the 30th day is a Saturday, so
  `deadline` runs to Monday, 9 February; the 31st day is a Sunday, extended to
  Monday, so the other reading ends on 8 February.
The text of §§ 481.311 and 486.031 does not settle which period § 311.014(b)
extends; this file chooses the first (see `deadline`). -/
theorem b_readings_differ :
    deadline isWeekend (date 2026 1 7) = date 2026 2 6 ∧
    before31stExtended isWeekend (date 2026 1 7) = date 2026 2 8 ∧
    deadline isWeekend (date 2026 1 8) = date 2026 2 9 ∧
    before31stExtended isWeekend (date 2026 1 8) = date 2026 2 8 := by
  decide

/-- Remitting by the file's deadline bounds the interest period of § 248.111(c)
and its copies: it is no longer than from payment to the deadline (the 30th
day after the judgment is final, extended under § 311.014(b)). -/
theorem interest_period_bounded (closed : Day → Bool) (r : Review) (remitDay : Day)
    (h : remitDay ≤ deadline closed r.finalDay) :
    interestDays r remitDay ≤ daysBetween r.paidDay (deadline closed r.finalDay) := by
  simp only [interestDays, daysBetween, Day.le_def] at *
  omega

/-- So the last day to remit is never more than 44 days after the judgment
becomes final (30 days plus at most 14 days of extension, under the search
bound chosen on `deadline`). -/
theorem deadline_le_44 (closed : Day → Bool) (finalDay : Day) :
    deadline closed finalDay ≤ finalDay.plus 44 := Day.rollPast_le closed (finalDay.plus 30) 14

/-! ### Worked cases -/

-- One day at $1,000 is lawful everywhere; $1,000.01 is not.
example : lawful .ch248 1 1_000_00 = true := by decide
example : lawful .ch248 1 1_000_01 = false := by decide
-- Seven days under ch. 501: $7,000 by the day rate, but the cap holds it at $5,000.
example : lawful .ch501 7 5_000_00 = true ∧ lawful .ch501 7 6_000_00 = false := by
  simp [lawful, cap, a, a1, a2, perViolation]
-- Seven days under ch. 243 or 244: the same $5,000 cap.
#guard lawful .ch243 7 5_000_00 && !lawful .ch243 7 6_000_00
#guard lawful .ch244 7 5_000_00 && !lawful .ch244 7 6_000_00
-- Seven days under ch. 481: $7,000 is lawful, $20,000 needs twenty days.
example : lawful .ch481 7 7_000_00 = true ∧ maxFor .ch481 19 = 19_000_00 := by
  simp [lawful, maxFor, cap, a, a1, a2, maxTotal, perViolation]
-- $3,000 paid, cut to $1,000 on review: $2,000 comes back, with interest.
example : appropriateAmount { assessed := 3_000_00, judged := 1_000_00, paid := 3_000_00 } = 2_000_00 := by
  decide
-- Judgment final on Monday, 5 January 2026: the 30th day, 4 February, is a Wednesday,
-- the deadline, and a payment made on 5 January carries 30 days of interest if remitted then.
example : deadline isWeekend (date 2026 1 5) = date 2026 2 4 ∧
    interestDays {} (deadline isWeekend (date 2026 1 5)) = 30 := by decide
-- A bond posted under ch. 141 is released when the penalty is set aside.
example : r141_2 { assessed := 2_000_00, judged := 0, bondPosted := true } = true := by decide

namespace CaseLaw

/-- `appropriateAmount` and `appropriate_le_paid` depend on this. -/
def appropriateAmountMeaning : OpenQuestion where
  sections := [(.HS, "248.111"), (.HS, "481.311"), (.HS, "485.111"), (.HS, "486.031"),
    (.HS, "501.111"), (.HS, "141.019")]
  question := "What is \"the appropriate amount\" to be remitted under § 248.111(a) and its copies \
    and § 141.019(1), when the penalty is reduced or not upheld? No section defines it."
  assumed := "What the person paid less what the final judgment leaves owing, never below zero \
    (`appropriateAmount`)."

/-- `deadline` and `b_readings_differ` depend on this. -/
def before31stExtension : OpenQuestion where
  sections := [(.HS, "481.311"), (.HS, "486.031"), (.GV, "311.014")]
  question := "Under Gov't Code § 311.014(b), is \"before the 31st day after\" in §§ 481.311(a) and \
    486.031(a) a 30-day period whose 30th day is extended if closed, or a period ending on the 31st \
    day, extended if that day is closed?"
  assumed := "A 30-day period, extended from the 30th day like \"within 30 days\" (`deadline`), \
    not the 31st-day reading (`before31stExtended`)."

/-- `within30`, `before31st` and `notLaterThan30th` depend on this. -/
def remittanceOnFinalDay : OpenQuestion where
  sections := [(.HS, "248.111"), (.HS, "481.311"), (.HS, "141.019")]
  question := "Is a remittance made on or before the day the judgment becomes final timely under \
    § 248.111(a) and its copies and § 141.019(1), which speak only of days \"after\" that date?"
  assumed := "Yes: it counts no days and is timely (`within30`, `before31st`, `notLaterThan30th`)."

theorem appropriateAmountMeaning_settled : Settled appropriateAmountMeaning := sorry

def before31stExtension_statute : StatuteAnswer before31stExtension where
  citation := "Tex. Gov't Code § 311.014(b); Tex. Health & Safety Code §§ 481.311(a), 486.031(a)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "A 30-day period extended from the 30th day. Remittance must be made 'before the 31st day \
    after', so the last day of the period for remitting is the 30th; the 31st day is outside \
    the period and is not its last day. Chapter 311 applies through HSC § 1.002."
  changed := false

def remittanceOnFinalDay_statute : StatuteAnswer remittanceOnFinalDay where
  citation := "Tex. Health & Safety Code §§ 248.111(a), 141.019(1)"
  code := .HS
  sect := "248.111"
  words := "be remitted to the person within 30 days after the date that the judgment of the court \
    becomes final."
  holding := "Yes, it is timely. These provisions and their copies set the latest day for paying the \
    person back ('within 30 days after', 'before the 31st day after', and in § 141.019(1) 'not \
    later than the 30th day after'). None sets an earliest day, so money returned on or before \
    the day of finality is not late."
  changed := false

end CaseLaw

end TxLaw.Rules.HS.AdministrativePenaltyAmountTemplate
