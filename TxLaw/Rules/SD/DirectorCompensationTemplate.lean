import TxLaw.Rules.Core

/-!
# Special District Local Laws Code §§ 3793.0207, 3862.058, 4013.0202:
# per-meeting director fees with an annual cap

The same section, "COMPENSATION; EXPENSES", stands in many municipal management
district chapters with only the numbers changed. This file reads three of them
from the official text as downloaded (current through 2025):

* § 3793.0207 (TRR 243 Municipal Management District): "not to exceed $150 for
  each board meeting", and "each year may not exceed $7,200";
* § 3862.058 (Central Laredo Municipal Management District): $50 a meeting and
  $2,000 "in one year";
* § 4013.0202 (Pura Vida Municipal Management District No. 1): $150 and $7,200,
  plus (c): "Sections 375.069 and 375.070, Local Government Code, do not apply
  to the board."

Each chapter makes Local Government Code chapter 375 apply "except as otherwise
provided by this chapter" (§§ 3793.0106, 3862.007, 4013.0107), so LG § 375.069
(a board position is not a civil office of emolument) and § 375.070 (a director
"is not entitled to compensation" but is reimbursed "necessary expenses") are
read too.

Modelled: the two limits of subsection (a) as tests on one director's payments,
the largest lawful amount `min (rate × meetings, cap)`, the meeting count at
which the cap binds (48 for $150/$7,200, 40 for $50/$2,000), and the
reimbursement rule of (b) beside LG § 375.070.

A year is 12 consecutive months: GV § 311.005(12) ("'Year' means 12 consecutive
months"), applied to this code by SD § 1.002. So a year is not a fixed 365 days:
calendar year 2024, for one, has 366 (`leap_year_counts`).

Stated rather than settled: the text does not say which 12 months "each year" /
"in one year" means, and the answer changes with the reading
(`which_year_matters`). LG § 375.096(a)(5) lets the board "establish a fiscal
year for the district" and § 3793.0405 speaks of "the district's next fiscal
year", but none of the compensation sections ties its cap to that year.

Recorded as a choice: in chapters 3793 and 3862, where § 375.070 is not
excluded, it grants reimbursement of "necessary expenses" beside (b)'s
"necessary and reasonable expenses". Neither says "only", so both can take
effect together; GV § 311.026(a) asks that a general and a special provision be
"construed, if possible, so that effect is given to both", and § 4013.0202(c)
had to exclude § 375.070 expressly. `reimbursed` therefore takes the cumulative
reading; the (b)-only reading (`reimbursedBOnly`) would need (b) to displace
§ 375.070, which no text read here says. Where the two readings part is shown
by `readings_part_outside_4013`; it is not a defect in the law.

Not modelled: what counts as a "board meeting" (committee meetings, several
meetings on one day) and whether the director must attend it to be paid for it;
who decides to pay and how; LG § 375.069 and the Texas Constitution art. XVI,
§ 40, beyond noting which board it reaches; the amount of any expense. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.SD.DirectorCompensationTemplate

open TxLaw.Rules

/-! ## 1. Types -/

/-- The three districts read here, by chapter. -/
inductive District where
  /-- Chapter 3793: TRR 243 Municipal Management District (§ 3793.0101(5)). -/
  | ch3793
  /-- Chapter 3862: Central Laredo Municipal Management District (§ 3862.001(4)). -/
  | ch3862
  /-- Chapter 4013: Pura Vida Municipal Management District No. 1 (§ 4013.0101(4)). -/
  | ch4013
  deriving DecidableEq, Repr

/-- The two numbers subsection (a) fills in, in cents (`150_00` is $150). Typed
`Nat` rather than `Cents` so that `omega` sees one kind of product. -/
structure Template where
  /-- (a), first sentence: "not to exceed $___ for each board meeting". -/
  perMeeting : Nat
  /-- (a), second sentence: the total for a director in a year "may not exceed $___". -/
  annualCap : Nat
  deriving DecidableEq, Repr

/-- One payment to one director, for one board meeting. -/
structure Payment where
  /-- Day of the meeting. Used only for "each year". -/
  day : Day
  /-- Amount paid for that meeting, in cents. (a), first sentence. -/
  amount : Nat
  deriving DecidableEq, Repr

/-- An expense a director seeks to have reimbursed. -/
structure Expense where
  /-- "necessary" — (b), and LG § 375.070. -/
  necessary : Bool := false
  /-- "reasonable" — (b) only. -/
  reasonable : Bool := false
  /-- "incurred in carrying out the duties and responsibilities of the board" — (b). -/
  boardDuties : Bool := false
  /-- "incurred in carrying out the duties and responsibilities of a director" —
  LG § 375.070. -/
  directorDuties : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (a) of each section, with its numbers: § 3793.0207(a) "$150 ... $7,200";
§ 3862.058(a) "$50 ... $2,000"; § 4013.0202(a) "$150 ... $7,200". -/
def template : District → Template
  | .ch3793 => ⟨150_00, 7_200_00⟩
  | .ch3862 => ⟨50_00, 2_000_00⟩
  | .ch4013 => ⟨150_00, 7_200_00⟩

/-- (a), first sentence: the district "may compensate each director in an amount
not to exceed $[rate] for each board meeting". `amounts` lists what one director
is paid, one entry per board meeting. Paying nothing is allowed: "may". -/
def a1 (t : Template) (amounts : List Nat) : Bool :=
  amounts.all (· ≤ t.perMeeting)

/-- (a), second sentence: "The total amount of compensation ... may not exceed
$[cap]", applied to the payments of one year. -/
def a2 (t : Template) (amounts : List Nat) : Bool :=
  amounts.sum ≤ t.annualCap

/-- Subsection (a) as a whole, for one director's payments in one year. -/
def a (t : Template) (amounts : List Nat) : Bool := a1 t amounts && a2 t amounts

/-- The most a director can lawfully be paid for `n` board meetings in one year. -/
def maxPay (t : Template) (n : Nat) : Nat := min (t.perMeeting * n) t.annualCap

/-- The number of meetings at which the per-meeting limit, paid in full, reaches the cap. -/
def capBindsAt (t : Template) : Nat := t.annualCap / t.perMeeting

/-! ### "Each year" (§ 3793.0207(a)) and "in one year" (§§ 3862.058(a), 4013.0202(a))

GV § 311.005(12) (by SD § 1.002): "'Year' means 12 consecutive months." None of
the three sections, nor anything else in its chapter that this file read, says
which 12 months: calendar, fiscal, year of service, or any period. Two families
of readings are written out. -/

/-- The 12 consecutive months beginning on `start` hold `d`. **A choice:** they
run up to, not including, the same date a year on (`plusMonths`, so from
29 February up to 28 February). GV § 311.014(c), for months counted "from a
particular day", ends the period "on the same numerical day in the concluding
month", or on that month's last day if it has no such day; how that applies when
the first day is itself counted, the text does not say. -/
def inYearFrom (start d : Day) : Bool := start ≤ d && d < plusMonths start 12

/-- Which year, counted in 12-month years that begin on `anchor`'s month and day
(a calendar year, a fiscal year and so on are anchors): the calendar year in
which the year holding `day` began. **A choice:** with an anchor of 29 February,
a year without that date begins on 1 March. -/
def yearIndex (anchor day : Day) : Nat :=
  let (_, am, ad) := anchor.ymd
  let (y, m, d) := day.ymd
  if m < am || (m == am && d < ad) then y - 1 else y

/-- The cap read against fixed years that begin on `anchor`'s month and day: for
every payment, the payments in its year total no more than the cap. -/
def a2Anchored (t : Template) (anchor : Day) (s : List Payment) : Bool :=
  s.all fun p =>
    ((s.filter fun q => yearIndex anchor q.day == yearIndex anchor p.day).map (·.amount)).sum
      ≤ t.annualCap

/-- The cap read against every period of 12 consecutive months: from the day of
each payment, the next 12 months' payments total no more than the cap. (A period
that holds no payment on its first day totals no more than one that starts at its
first payment.) -/
def a2Rolling (t : Template) (s : List Payment) : Bool :=
  s.all fun p =>
    ((s.filter fun q => inYearFrom p.day q.day).map (·.amount)).sum ≤ t.annualCap

/-! ### Subsection (b), subsection (c), and LG § 375.070 -/

/-- (b), all three sections: "A director is entitled to reimbursement for necessary
and reasonable expenses incurred in carrying out the duties and responsibilities of
the board." -/
def b (e : Expense) : Bool := e.necessary && e.reasonable && e.boardDuties

/-- LG § 375.070, second clause: a director "is entitled to be reimbursed for
necessary expenses incurred in carrying out the duties and responsibilities of a
director". -/
def lg375_070 (e : Expense) : Bool := e.necessary && e.directorDuties

/-- § 4013.0202(c): "Sections 375.069 and 375.070, Local Government Code, do not
apply to the board." No such subsection is in § 3793.0207 or § 3862.058, and
nothing else in chapters 3793 or 3862 names either section. -/
def c : District → Bool
  | .ch4013 => true
  | _ => false

/-- Reimbursement, with LG § 375.070 applying alongside (b) wherever (c) does not
exclude it: either rule entitles the director.

**A choice:** the cumulative reading. Chapter 375 applies "except as otherwise
provided by this chapter" (§§ 3793.0106, 3862.007, 4013.0107), and (b) and
§ 375.070 each grant an entitlement; neither denies reimbursement of anything,
so both can be given effect, as GV § 311.026(a) asks ("so that effect is given
to both"). Specific-over-general (GV § 311.026(b)) is for a conflict that is
"irreconcilable", and § 3793.0108 reaches only a chapter 375 provision "in
conflict or inconsistent" with the chapter; a broader entitlement beside a
narrower one is not plainly either. § 4013.0202(c), which had to exclude
§ 375.070 by name, points the same way. -/
def reimbursed (d : District) (e : Expense) : Bool :=
  b e || (!c d && lg375_070 e)

/-- The other reading: reimbursement under (b) alone, in every chapter. It needs
(b) to be read as displacing § 375.070, which the text read here does not state.
Kept only to show where the readings part. -/
def reimbursedBOnly (_d : District) (e : Expense) : Bool := b e

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.SD, "3793.0207"), (.SD, "3862.058"), (.SD, "4013.0202"),
   (.SD, "3793.0101"), (.SD, "3793.0106"), (.SD, "3793.0107"), (.SD, "3793.0108"),
   (.SD, "3793.0201"),
   (.SD, "3862.001"), (.SD, "3862.007"), (.SD, "3862.008"), (.SD, "3862.051"),
   (.SD, "3862.061"),
   (.SD, "4013.0101"), (.SD, "4013.0107"), (.SD, "4013.0108"), (.SD, "4013.0201"),
   (.SD, "3793.0405"),
   (.LG, "375.069"), (.LG, "375.070"), (.LG, "375.096"), (.GV, "311.026"),
   (.SD, "1.002"), (.GV, "311.005"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The two limits together -/

private theorem sum_le_of_all_le (r : Nat) (l : List Nat) (h : l.all (· ≤ r) = true) :
    l.sum ≤ r * l.length := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih h.2
    simp only [List.sum_cons, List.length_cons, Nat.mul_succ]
    omega

/-- Whatever a lawful schedule pays, it is no more than `maxPay`: the per-meeting
limit times the number of meetings, or the cap, whichever is less. -/
theorem lawful_total_le_maxPay (t : Template) (amounts : List Nat)
    (h : a t amounts = true) : amounts.sum ≤ maxPay t amounts.length := by
  simp only [a, a1, a2, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨h1, h2⟩ := h
  have := sum_le_of_all_le t.perMeeting amounts h1
  simp only [maxPay, Nat.min_def]
  split <;> omega

private theorem sum_replicate (n x : Nat) : (List.replicate n x).sum = n * x := by
  induction n with
  | zero => simp
  | succ k ih => simp [List.replicate_succ, List.sum_cons, ih, Nat.succ_mul]; omega

private theorem all_replicate (n x r : Nat) (h : x ≤ r) :
    (List.replicate n x).all (· ≤ r) = true := by
  induction n with
  | zero => rfl
  | succ k ih => simp [List.replicate_succ, h]

/-- `maxPay` is reached, not just an upper bound, whenever the cap is a whole
number `k` of full meeting fees: pay the full fee for the first `min n k`
meetings and nothing for the rest. -/
theorem maxPay_attained (t : Template) (k n : Nat) (hk : t.annualCap = t.perMeeting * k) :
    ∃ amounts : List Nat, amounts.length = n ∧ a t amounts = true ∧
      amounts.sum = maxPay t n := by
  refine ⟨List.replicate (min n k) t.perMeeting ++ List.replicate (n - min n k) 0, ?_, ?_, ?_⟩
  · simp only [List.length_append, List.length_replicate]; omega
  · simp only [a, a1, a2, List.all_append, all_replicate _ _ _ (Nat.le_refl _),
      all_replicate _ _ _ (Nat.zero_le _), Bool.and_self, Bool.true_and,
      List.sum_append, sum_replicate, Nat.mul_zero, Nat.add_zero, hk, decide_eq_true_eq]
    rw [Nat.mul_comm]
    exact Nat.mul_le_mul_left _ (Nat.min_le_right _ _)
  · simp only [List.sum_append, sum_replicate, Nat.mul_zero, Nat.add_zero, maxPay, hk]
    rw [Nat.mul_comm, Nat.mul_min_mul_left]

/-- Every one of the three caps is a whole number of meeting fees, so `maxPay_attained`
applies to each: 48 × $150 = $7,200 and 40 × $50 = $2,000. -/
theorem caps_are_whole_meetings (d : District) :
    (template d).annualCap = (template d).perMeeting * capBindsAt (template d) := by
  cases d <;> decide

/-- More meetings never lower the most a director can be paid. -/
theorem maxPay_monotone (t : Template) (n m : Nat) (h : n ≤ m) : maxPay t n ≤ maxPay t m := by
  have := Nat.mul_le_mul_left t.perMeeting h
  simp only [maxPay, Nat.min_def]
  repeat' split
  all_goals omega

/-! ### Where the cap binds: 48 meetings and 40 meetings -/

/-- $150 a meeting and $7,200 a year (§§ 3793.0207(a), 4013.0202(a)): the cap is
reached at the 48th paid meeting and not before; after it, more meetings add nothing. -/
theorem cap_binds_at_48 (d : District) (hd : d ≠ .ch3862) (n : Nat) :
    (maxPay (template d) n = (template d).annualCap ↔ 48 ≤ n) ∧
    (n ≤ 48 → maxPay (template d) n = 150_00 * n) := by
  cases d
  · simp only [template, maxPay, Nat.min_def]; split <;> omega
  · exact absurd rfl hd
  · simp only [template, maxPay, Nat.min_def]; split <;> omega

/-- $50 a meeting and $2,000 a year (§ 3862.058(a)): the cap is reached at the
40th paid meeting and not before. -/
theorem cap_binds_at_40 (n : Nat) :
    (maxPay (template .ch3862) n = 2_000_00 ↔ 40 ≤ n) ∧
    (n ≤ 40 → maxPay (template .ch3862) n = 50_00 * n) := by
  simp only [template, maxPay, Nat.min_def]; split <;> omega

/-- The (a) parameters compared: chapters 3793 and 4013 have the same numbers;
chapter 3862's director reaches a lower cap after fewer meetings. Only the
numbers of (a) are compared here. The sections also differ elsewhere: § 4013.0202
has (c), which the other two lack, and § 3793.0207(a) says "a director may
receive each year" where the others say "for each director in one year" (see
`which_year_matters`). -/
theorem templates_compared :
    template .ch3793 = template .ch4013 ∧
    capBindsAt (template .ch3793) = 48 ∧ capBindsAt (template .ch3862) = 40 ∧
    (template .ch3862).perMeeting < (template .ch3793).perMeeting ∧
    (template .ch3862).annualCap < (template .ch3793).annualCap := by decide

/-- "May compensate" permits, it does not require: paying nothing for any number of
meetings meets (a). This is why LG § 375.070's "not entitled to compensation",
where it still applies (chapters 3793 and 3862), does not contradict (a). -/
theorem paying_nothing_is_lawful (d : District) (n : Nat) :
    a (template d) (List.replicate n 0) = true := by
  simp only [a, a1, a2, all_replicate _ _ _ (Nat.zero_le _), sum_replicate, Nat.mul_zero,
    Bool.true_and, decide_eq_true_eq, Nat.zero_le]

/-- The per-meeting limit is a limit of its own, not only a way of counting toward
the cap: ten meetings at $200 come to $2,000, well under $7,200, and are still
unlawful under § 3793.0207(a). -/
theorem per_meeting_limit_bites_under_the_cap :
    a2 (template .ch3793) (List.replicate 10 200_00) = true ∧
    a (template .ch3793) (List.replicate 10 200_00) = false := by decide

/-! ### Which year? -/

/-- Payments of $150 every third day: 48 from 20 July 2025 to 8 December 2025 (200
to 341 days after 1 January 2025), and 48 from 1 January 2026 to 22 May 2026. -/
def twoHalves : List Payment :=
  (List.range 48).map (fun i => ⟨(date 2025 1 1).plus (200 + 3 * i), 150_00⟩) ++
  (List.range 48).map (fun i => ⟨(date 2025 1 1).plus (365 + 3 * i), 150_00⟩)

/-- **The sections do not say which year the cap is counted over, and the answer
depends on it.** (LG § 375.096(a)(5), applied by §§ 3793.0106, 3862.007 and
4013.0107, lets the board "establish a fiscal year for the district", the obvious
anchor; but the compensation sections do not adopt it.) The schedule `twoHalves`
pays $7,200 in each of the calendar years 2025 and 2026, so it meets
§ 3793.0207(a) read that way. Counted in years beginning on 28 October (say, a
fiscal year), 62 of the meetings fall in one year: $9,300. And the 12 months from
20 July 2025 hold all 96: $14,400. -/
theorem which_year_matters :
    a2Anchored (template .ch3793) (date 2025 1 1) twoHalves = true ∧
    a2Anchored (template .ch3793) (date 2025 10 28) twoHalves = false ∧
    a2Rolling (template .ch3793) twoHalves = false := by decide

/-- $150 for each of 48 meetings from 1 January to 17 February 2024, and for one
more on 31 December 2024, the 366th day of that year. -/
def leapSchedule : List Payment :=
  (List.range 48).map (fun i => ⟨(date 2024 1 1).plus i, 150_00⟩) ++
  [⟨date 2024 12 31, 150_00⟩]

/-- **12 consecutive months, not 365 days.** The 12 months from 1 January 2024
end on 31 December, so all 49 payments, $7,350, fall in one year: over the
$7,200 cap on both the calendar-year and the any-12-months readings. -/
theorem leap_year_counts :
    a2Anchored (template .ch3793) (date 2024 1 1) leapSchedule = false ∧
    a2Rolling (template .ch3793) leapSchedule = false := by decide

/-- The schedule never pays more than $150 for a meeting, so the per-meeting limit
is not what separates the readings. -/
theorem twoHalves_per_meeting_ok : a1 (template .ch3793) (twoHalves.map (·.amount)) = true := by
  decide

/-! ### Reimbursement, and what (c) changes -/

/-- An expense that is necessary, for the duties of the board and of a director,
but not reasonable. Reasonableness is the only thing (b) asks that it lacks. -/
def unreasonableExpense : Expense :=
  { necessary := true, reasonable := false, boardDuties := true, directorDuties := true }

/-- On expenses where "duties ... of the board" and "duties ... of a director" go
together, (b) is strictly narrower than LG § 375.070: whatever (b) reimburses,
§ 375.070 does too, and `unreasonableExpense` is reimbursed by § 375.070 alone. -/
theorem b_narrower_than_lg375_070 :
    (∀ e : Expense, e.boardDuties = e.directorDuties → b e = true → lg375_070 e = true) ∧
    (unreasonableExpense.boardDuties = unreasonableExpense.directorDuties ∧
      lg375_070 unreasonableExpense = true ∧ b unreasonableExpense = false) := by
  refine ⟨fun e h hb => ?_, by decide⟩
  cases e with
  | mk n r bd dd =>
    simp only at h
    subst h
    revert hb
    cases n <;> cases r <;> cases bd <;> decide

/-- **A recorded choice, not a conflict.** The cumulative reading (`reimbursed`)
and the (b)-only reading (`reimbursedBOnly`) agree on every expense in chapter
4013, where (c) excludes § 375.070. In chapters 3793 and 3862 they part on
`unreasonableExpense`: § 375.070 grants it and (b) is silent on it (it does not
deny it). Which answer governs depends on whether (b) displaces § 375.070; this
file takes the cumulative reading (see `reimbursed`). -/
theorem readings_part_outside_4013 :
    (∀ e, reimbursed .ch4013 e = reimbursedBOnly .ch4013 e) ∧
    reimbursed .ch3793 unreasonableExpense = true ∧
    reimbursedBOnly .ch3793 unreasonableExpense = false ∧
    reimbursed .ch3862 unreasonableExpense = true ∧
    reimbursedBOnly .ch3862 unreasonableExpense = false := by
  refine ⟨fun e => ?_, by decide⟩
  simp [reimbursed, reimbursedBOnly, c]

/-- Chapters 3793 and 4013 compared: the same (a) and the same (b); (c) is in 4013
only. Under the cumulative reading that (c) changes the answer for
`unreasonableExpense`; under the (b)-only reading the two chapters agree on every
expense, so (c) would change nothing about reimbursement. -/
theorem ch3793_and_ch4013_compared :
    template .ch3793 = template .ch4013 ∧ c .ch3793 = false ∧ c .ch4013 = true ∧
    reimbursed .ch3793 unreasonableExpense ≠ reimbursed .ch4013 unreasonableExpense ∧
    (∀ e, reimbursedBOnly .ch3793 e = reimbursedBOnly .ch4013 e) :=
  ⟨rfl, rfl, rfl, by decide, fun _ => rfl⟩

/-! ### Worked cases -/

-- Thirty meetings at $150 under § 3793.0207: $4,500, lawful.
example : a (template .ch3793) (List.replicate 30 150_00) = true := by decide
-- Forty-five meetings at $50 under § 3862.058 come to $2,250: over the $2,000 cap.
example : a (template .ch3862) (List.replicate 45 50_00) = false := by decide
-- The most for those 45 meetings is $2,000.
example : maxPay (template .ch3862) 45 = 2_000_00 := by decide
-- Fifty meetings under § 4013.0202: the most is $7,200, the same as for 48.
example : maxPay (template .ch4013) 50 = maxPay (template .ch4013) 48 := by decide
-- 47 meetings: $7,050, short of the cap.
example : maxPay (template .ch4013) 47 = 7_050_00 := by decide

namespace CaseLaw

/-- `reimbursed`, `readings_part_outside_4013` and `ch3793_and_ch4013_compared` depend on this. -/
def reimbursementCumulative : OpenQuestion where
  sections := [(.SD, "3793.0207"), (.SD, "3862.058"), (.LG, "375.070"), (.GV, "311.026")]
  question := "In chapters 3793 and 3862, where no subsection like § 4013.0202(c) excludes \
    LG § 375.070, does § 3793.0207(b) / § 3862.058(b) (reimbursement for 'necessary and \
    reasonable expenses' of the board's duties) displace LG § 375.070 (reimbursement for \
    'necessary expenses' of a director's duties), or do both entitlements apply together?"
  assumed := "Both apply together (`reimbursed`): an expense is reimbursed if either (b) or, \
    where (c) does not exclude it, LG § 375.070 grants it; the (b)-only reading is \
    `reimbursedBOnly`."

/-- `inYearFrom`, and through it `a2Rolling`. -/
def twelveMonthsFromADay : OpenQuestion where
  sections := [(.GV, "311.005"), (.GV, "311.014"), (.SD, "3793.0207")]
  question := "How are the '12 consecutive months' of GV § 311.005(12) counted from a \
    given day, in particular from 29 February?"
  assumed := "Up to, not including, the same date a year on, or the last day of that month \
    if it has no such date (`plusMonths`)."

theorem reimbursementCumulative_settled : Settled reimbursementCumulative := sorry
theorem twelveMonthsFromADay_settled : Settled twelveMonthsFromADay := sorry

end CaseLaw

end TxLaw.Rules.SD.DirectorCompensationTemplate
