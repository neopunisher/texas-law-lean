import TxLaw.Rules.Core

/-!
# Special District Local Laws Code §§ 1038.058, 1038.204, 1038.252, 1038.304:
# a hospital district's board vote, bond maturity, tax rate and dissolution vote

Chapter 1038 (the Hardeman County Hospital District) is one of many hospital
district chapters built from the same sentences: "a concurrence of four
directors is sufficient" (about 30 chapters), general obligation bonds that
mature within 40 years (34–44 copies), a tax rate capped by the voters and by
75 cents on each $100 valuation (about 20 per variant), and the results of a
dissolution election (about 20). This file reads them once, in chapter 1038,
from the official text as downloaded (current through 2025):

1. **Types** – a board vote, a tax rate setting, an election tally. Dates are
   Core's `Day`.
2. **The text, clause by clause** – one test per subdivision, named after it.
3. **Statements and proofs** – what follows from the words as written.

The Code Construction Act (Government Code chapter 311) applies to every
provision of this code by § 1.002 of the Special District Local Laws Code. Two
of its rules matter here. § 311.013 measures a public body's authority and its
quorum against "the number of members fixed by statute" — seven, by
§ 1038.051(a) — so the default is four concurring directors, which is exactly
what § 1038.058 makes sufficient (`s058_matches_311_013`). And "years" after a
date are counted by § 311.005(12) ("12 consecutive months") and § 311.014(c)
(the period ends on the same day of the month, or the last day of a shorter
month).

Tax rates are in hundredths of a cent per $100 of valuation, so 75 cents is
`75_00`; money is in cents.

Places where the words leave something open are stated as theorems, not
settled quietly: § 1038.304(b)'s "a majority of the votes ... do not favor
dissolution" can be read two ways, which part company on a tie
(`tie_two_readings_of_b`, `literal_b_leaves_ties_uncovered`); an "anniversary"
of February 29 (§§ 1038.304(b), 1038.207(c)) is not a count of "years", so
§ 311.014(c) reaches it only if it is recast as one
(`leap_day_anniversary_two_readings`); and § 1038.301(a) counts "district
voters voting" where § 1038.304(a) counts "the votes"
(`blank_ballots_split_301_and_304`).

Variants elsewhere are noted, not merged: § 1004.255 lets bonds run 50 years,
and § 1004.058 makes "a majority of the directors voting" *necessary*
(`chapter_1004_rule_differs`).

Not modelled: who is a director or district voter; how elections are ordered,
noticed and canvassed (§§ 1038.301(b)–(e), 1038.302, 1038.303); the petition
of § 1038.301(c); what the bond tax of § 1038.202(a) must raise; refunding
bonds beyond their maturity (§ 1038.207(c)); the winding-up of
§§ 1038.305–1038.308; appraisal and the Tax Code's rate-setting procedure;
weekends and holidays (§ 311.014(b) speaks of periods of days, not years).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.SD.HospitalDistrictLimits

/-! ## 1. Types -/

/-- § 1038.051(a): "The board consists of seven directors". This is the
"number of members fixed by statute" of Government Code § 311.013. -/
def boardSize : Nat := 7

/-- How the directors stood on one matter of district business. -/
structure BoardVote where
  /-- Directors who concur in the action. § 1038.058; § 311.013(a) -/
  concur : Nat := 0
  /-- Directors who vote against it. Not named by § 1038.058; used only to
  compare it with "a majority of the directors voting" (§ 1004.058). -/
  oppose : Nat := 0
  /-- Directors present at the meeting. § 311.013(b) (quorum) -/
  present : Nat := boardSize
  /-- Offices filled when the vote is taken: seven less any vacancy not yet
  filled under § 1038.055. -/
  sitting : Nat := boardSize
  deriving DecidableEq, Repr

/-- What the board sets when it imposes the § 1038.251 tax. Every rate is a
plain `Nat` in hundredths of a cent per $100 of valuation: 75 cents is `75_00`. -/
structure TaxSetting where
  /-- Rate for "the maintenance and operating expenses of the district". § 1038.251(b)(2) -/
  moRate : Nat := 0
  /-- Rate for the interest and sinking fund on general obligation bonds.
  §§ 1038.202(a), 1038.251(b)(1) -/
  debtRate : Nat := 0
  /-- "The limit approved by the voters at the election authorizing the
  imposition of the tax". § 1038.252(a), § 1038.202(b) -/
  voterLimit : Nat
  /-- The board considered "the income of the district from sources other
  than taxation". § 1038.252(c) -/
  consideredOtherIncome : Bool := false
  deriving DecidableEq, Repr

/-- The votes at a dissolution election. § 1038.303's ballot is "for or against
the proposition". -/
structure Tally where
  /-- Votes for dissolution. § 1038.304(a) -/
  favor : Nat := 0
  /-- Votes against dissolution. § 1038.304(b) -/
  against : Nat := 0
  /-- Voters who voted at the election but marked neither. § 1038.301(a) -/
  blank : Nat := 0
  deriving DecidableEq, Repr

/-! ### Counting years (Government Code §§ 311.005(12), 311.014(c))

Dates of issuance, maturity and election are Core's `Day` (`date 2026 6 15`). -/

/-- `n` years after `x`. A year is "12 consecutive months" (§ 311.005(12)), and
a count of months "ends on the same numerical day ... unless there are not that
many days in the concluding month, in which case the period ends on the last
day of that month" (§ 311.014(c)), which is Core's `plusMonths`. So February 29
runs to February 28 in a year that has no 29th. -/
def yearsAfter (x : Day) (n : Nat) : Day := plusMonths x (12 * n)

/-- The other way to place the anniversary of a day the later year lacks:
the day after the last day of the month (February 29 → March 1). Used only to
show where the readings part. -/
def yearsAfterRollForward (x : Day) (n : Nat) : Day :=
  let a := yearsAfter x n
  if a.ymd.2.2 < x.ymd.2.2 then a.plus 1 else a

/-! ## 2. The text, clause by clause -/

/-- § 1038.058: "A concurrence of four directors is sufficient in any matter
relating to district business." -/
def s058 (v : BoardVote) : Bool := 4 ≤ v.concur

/-- More than half of the full board of § 1038.051(a). -/
def majorityOfFullBoard (n : Nat) : Bool := boardSize < 2 * n

/-- Government Code § 311.013(a) (applied by § 1.002): "A grant of authority to
three or more persons as a public body confers the authority on a majority of
the number of members fixed by statute" — counted against seven, not against
the offices filled or the directors present. -/
def a311_013 (v : BoardVote) : Bool := majorityOfFullBoard v.concur

/-- Government Code § 311.013(b): "A quorum of a public body is a majority of
the number of members fixed by statute." -/
def b311_013 (v : BoardVote) : Bool := majorityOfFullBoard v.present

/-- For comparison only, the variant of § 1004.058: "a majority of the
directors voting is necessary". -/
def majorityOfThoseVoting (v : BoardVote) : Bool := v.concur + v.oppose < 2 * v.concur

/-- § 1038.204: general obligation bonds "must mature not later than 40 years
after the date of issuance". "Years" brings in § 311.005(12) and so
§ 311.014(c); see `yearsAfter`. -/
def s204 (issued matures : Day) : Bool := matures ≤ yearsAfter issued 40

/-- § 1038.207(c): a refunding bond "must mature not later than the 40th
anniversary of the date of issuance". **A choice:** an "anniversary" is not a
"year", so § 311.005(12) does not reach it; it is read here as 40 years of 12
months each, computed under § 311.014(c), which makes it agree with § 1038.204.
For an issue dated February 29 the 40th anniversary could equally be read as
March 1 (`leap_day_anniversary_two_readings`). -/
def c207 (issued matures : Day) : Bool := s204 issued matures

/-- The rate "for all purposes": operations and debt service together.
§ 1038.252(b); § 1038.202(b) likewise adds the bond tax to "any other ad
valorem tax the district imposes". -/
def TaxSetting.total (s : TaxSetting) : Nat := s.moRate + s.debtRate

/-- § 1038.252(a): "a rate not to exceed the limit approved by the voters".
**A choice:** "the tax" is read as the whole § 1038.251 tax, operations and
debt together, as § 1038.202(b) says in terms for the bond tax. -/
def a252 (s : TaxSetting) : Bool := s.total ≤ s.voterLimit

/-- § 1038.252(b): "may not exceed 75 cents on each $100 valuation". -/
def b252 (s : TaxSetting) : Bool := s.total ≤ 75_00

/-- § 1038.252(c): "the board shall consider the income of the district from
sources other than taxation". A duty of process; it sets no number. -/
def c252 (s : TaxSetting) : Bool := s.consideredOtherIncome

/-- A rate set in conformity with all of § 1038.252. -/
def lawfulRate (s : TaxSetting) : Bool := a252 s && b252 s && c252 s

/-- Tax in cents on a valuation in cents. $100 is `100_00` cents and the rate
is in hundredths of a cent per $100, so the divisor is `100_00 * 100`.
**A choice:** fractions of a cent are dropped; the chapter does not round. -/
def taxOn (valuation : Cents) (r : Nat) : Cents := valuation * r / 1_000_000

/-- § 1038.304(a): "a majority of the votes in an election under this
subchapter favor dissolution". **A choice:** "the votes" are those cast for
or against the proposition (§ 1038.303); a ballot marked neither way is no vote. -/
def a304 (t : Tally) : Bool := t.favor + t.against < 2 * t.favor

/-- § 1038.304(b): "If a majority of the votes in the election do not favor
dissolution". **A choice:** read as *it is not the case that* a majority favor
dissolution, the converse of (a). § 1038.301(a) ("only on approval of a
majority") supports the first consequence on a tie — the board continues to
administer the district — but it says nothing about the one-year bar. The
literal reading, a majority of the votes are votes not favoring (against)
dissolution, is `b304Against`; the two part only on a tie
(`tie_two_readings_of_b`). -/
def b304 (t : Tally) : Bool := !a304 t

/-- § 1038.304(b), literal reading: a majority of the votes are votes *not
favoring* dissolution, i.e. against it. -/
def b304Against (t : Tally) : Bool := t.favor + t.against < 2 * t.against

/-- § 1038.304(b), last clause: "another election on the question of
dissolution may not be held before the first anniversary of the date of the
most recent election". **A choice:** as with § 1038.207(c), an "anniversary"
is not a "year" and § 311.005(12) does not reach it; it is read as 12 months
computed under § 311.014(c), so February 29 runs to February 28. The other
reading (March 1) is `b304MayHoldAgainRollForward`. -/
def b304MayHoldAgain (last next : Day) : Bool := yearsAfter last 1 ≤ next

/-- The March 1 reading of the first anniversary of February 29. -/
def b304MayHoldAgainRollForward (last next : Day) : Bool :=
  yearsAfterRollForward last 1 ≤ next

/-- § 1038.301(a): "only on approval of a majority of the district voters
voting in an election held for that purpose". **A choice:** voters who
left the proposition blank are counted among the "voters voting"; see
`blank_ballots_split_301_and_304`. -/
def a301 (t : Tally) : Bool := t.favor + t.against + t.blank < 2 * t.favor

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.SD, "1.002"),
   (.SD, "1038.001"), (.SD, "1038.051"), (.SD, "1038.055"), (.SD, "1038.058"),
   (.SD, "1038.201"), (.SD, "1038.202"), (.SD, "1038.203"), (.SD, "1038.204"),
   (.SD, "1038.207"), (.SD, "1038.251"), (.SD, "1038.252"), (.SD, "1038.301"),
   (.SD, "1038.303"), (.SD, "1038.304"), (.SD, "1038.305"), (.SD, "1038.308"),
   (.SD, "1004.058"), (.SD, "1004.255"),
   (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.013"), (.GV, "311.014"),
   (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### § 1038.058 and Government Code § 311.013: four directors -/

/-- Four is exactly the smallest majority of the seven-member board: a number
of directors is a majority of the full board if and only if it is four or more. -/
theorem four_is_the_least_majority (n : Nat) : majorityOfFullBoard n = true ↔ 4 ≤ n := by
  simp only [majorityOfFullBoard, show boardSize = 7 from rfl]
  simp
  omega

/-- **§ 1038.058 matches the default rule.** The four directors § 1038.058
makes sufficient are exactly the majority of the seven fixed by § 1038.051(a)
on which § 311.013(a) confers the board's authority. So four is both sufficient
(§ 1038.058) and, by default, necessary (§ 311.013(a)); a 3–1 vote does not
carry. -/
theorem s058_matches_311_013 (v : BoardVote) : s058 v = a311_013 v := by
  rw [Bool.eq_iff_iff, a311_013, four_is_the_least_majority]
  simp [s058]

/-- Two opposed sides of one vote cannot both reach four: on any matter at most
one outcome has the concurrence § 1038.058 calls sufficient. -/
theorem no_two_opposed_fours (v : BoardVote) (h : v.concur + v.oppose ≤ v.sitting)
    (hs : v.sitting ≤ boardSize) :
    ¬ (s058 v = true ∧ s058 { v with concur := v.oppose, oppose := v.concur } = true) := by
  simp only [show boardSize = 7 from rfl] at hs
  simp [s058]
  omega

/-- **A contrast between chapters, not a gap in chapter 1038.** § 1004.058
measures against "the directors voting"; chapter 1038 (with § 311.013) against
the seven seats. With four present, a 3–1 vote meets the § 1004.058 wording and
there is a quorum, yet it is neither the concurrence of four of § 1038.058 nor
the majority of seven of § 311.013(a). The two chapters' sentences are not
the same rule and are not merged here. -/
theorem chapter_1004_rule_differs :
    ∃ v : BoardVote, majorityOfThoseVoting v = true ∧ b311_013 v = true ∧
      s058 v = false ∧ a311_013 v = false :=
  ⟨{ concur := 3, oppose := 1, present := 4 }, by decide⟩

/-- **With four or more vacancies the board cannot do general business.**
Quorum (§ 311.013(b)) and authority (§ 311.013(a)) are both counted against
the seven fixed by statute, so three or fewer sitting directors have neither,
and § 1038.058's four is out of reach too. Filling vacancies is the exception:
§ 1038.055 grants that power to "the remaining directors", however few — a
special provision given effect alongside § 311.013 (§ 311.026(a)). -/
theorem small_board_cannot_act (v : BoardVote) (hs : v.sitting ≤ 3)
    (hp : v.present ≤ v.sitting) (hc : v.concur ≤ v.present) :
    b311_013 v = false ∧ a311_013 v = false ∧ s058 v = false := by
  simp only [b311_013, a311_013, s058, majorityOfFullBoard, show boardSize = 7 from rfl]
  simp
  omega

/-! ### §§ 1038.204, 1038.207(c): forty years -/

/-- A `Day`'s month is one of the twelve, and its day of the month is at least 1. -/
private theorem ymd_range (x : Day) : 1 ≤ x.ymd.2.1 ∧ x.ymd.2.1 ≤ 12 ∧ 1 ≤ x.ymd.2.2 := by
  simp only [Day.ymd]
  split <;> omega

private theorem daysInMonth_ge (y m : Nat) : 28 ≤ daysInMonth y m := by
  unfold daysInMonth
  split <;> (try split) <;> omega

/-- `n` years after a day is in the same month `n` calendar years on, on the
same day of the month or the month's last. -/
private theorem yearsAfter_eq (x : Day) (y m d n : Nat) (h : x.ymd = (y, m, d)) :
    yearsAfter x n = date (y + n) m (min d (daysInMonth (y + n) m)) := by
  have hm := ymd_range x
  simp only [h] at hm
  have e1 : (y * 12 + (m - 1) + 12 * n) / 12 = y + n := by omega
  have e2 : (y * 12 + (m - 1) + 12 * n) % 12 + 1 = m := by omega
  simp only [yearsAfter, plusMonths, h, e1, e2]

/-- 31 December of one year is before every day of the next. -/
private theorem year_end_lt (y m d : Nat) (hm : 1 ≤ m ∧ m ≤ 12) (hd : 1 ≤ d) :
    date y 12 31 < date (y + 1) m d := by
  simp only [Day.lt_def, date]
  split <;> split <;> omega

/-- For an issue dated on or before the 28th, the deadline is the same month
and day forty years on; § 311.014(c) only matters at the end of a month. -/
theorem deadline_same_day (x : Day) (y m d : Nat) (h : x.ymd = (y, m, d)) (hd : d ≤ 28) :
    yearsAfter x 40 = date (y + 40) m d := by
  have h28 := daysInMonth_ge (y + 40) m
  rw [yearsAfter_eq x y m d 40 h, Nat.min_eq_left (by omega)]

/-- **Settled by rules of construction, for § 1038.204's wording.** Bonds
issued on February 29, 2060 have no "same day" in 2100, which is not a leap
year. "40 years" is 480 months (§ 311.005(12)), and § 311.014(c) ends the
period on the last day of February. -/
theorem leap_day_issue :
    daysInMonth 2060 2 = 29 ∧ daysInMonth 2100 2 = 28 ∧
    s204 (date 2060 2 29) (date 2100 2 28) = true ∧
    s204 (date 2060 2 29) (date 2100 3 1) = false := by
  decide

/-- **An anniversary of February 29 has two readings.** § 1038.207(c) and
§ 1038.304(b) speak of an "anniversary", not of years, so § 311.014(c) applies
only if the anniversary is recast as a count of months. Read that way
(`c207`, `b304MayHoldAgain`), an election held February 29, 2028 may be
followed by another on February 28, 2029, and a refunding bond issued
February 29, 2060 may not mature on March 1, 2100. Read as the day after
February 28, the answers flip. -/
theorem leap_day_anniversary_two_readings :
    b304MayHoldAgain (date 2028 2 29) (date 2029 2 28) = true ∧
    b304MayHoldAgainRollForward (date 2028 2 29) (date 2029 2 28) = false ∧
    c207 (date 2060 2 29) (date 2100 3 1) = false ∧
    date 2100 3 1 ≤ yearsAfterRollForward (date 2060 2 29) 40 := by
  decide

/-- An earlier maturity never breaks the limit. -/
theorem s204_earlier_ok (i m m' : Day) (h : s204 i m = true) (hm : m' ≤ m) :
    s204 i m' = true := by
  simp only [s204, decide_eq_true_eq, Day.le_def] at *
  omega

/-! ### § 1038.252: the tax rate -/

/-- (a) and (b) together: the effective cap is the lesser of the voters'
limit and 75 cents. -/
theorem effective_cap (s : TaxSetting) :
    (a252 s && b252 s) = true ↔ s.total ≤ min s.voterLimit 75_00 := by
  simp only [a252, b252, Bool.and_eq_true, decide_eq_true_eq]
  simp only [TaxSetting.total]
  omega

/-- (b) binds even when the voters approved more: with a voter limit of $1.00,
a rate of 80 cents satisfies (a) and fails (b). Not a conflict — both limits
apply — but an authorization above 75 cents is unusable above 75 cents. -/
theorem voters_cannot_lift_75_cents :
    ∃ s : TaxSetting, a252 s = true ∧ b252 s = false :=
  ⟨{ voterLimit := 1_00_00, moRate := 80_00 }, by decide⟩

/-- At the cap, the tax on each whole $100 of valuation is 75 cents. -/
theorem tax_at_cap (k : Nat) : taxOn (k * 100_00) 75_00 = k * 75 := by
  show k * 100_00 * 75_00 / 1_000_000 = k * 75
  omega

/-- **§ 1038.202(a) and § 1038.252(b) can pull apart.** § 1038.202(a) says the
board "shall impose an ad valorem tax at a rate sufficient" to pay the bonds;
§ 1038.252(b) caps the tax "for all purposes" at 75 cents. If the rate the
bonds require is by itself above 75 cents, no setting that meets § 1038.202(a)
meets § 1038.252(b), whatever is left for operations. These sections do not say
which yields; whether such bonds could be issued at all is not modelled. -/
theorem bond_tax_shares_the_cap (req : Nat) (hreq : 75_00 < req) :
    ∀ s : TaxSetting, req ≤ s.debtRate → b252 s = false := by
  intro s hs
  have : ¬ s.total ≤ 75_00 := by simp only [TaxSetting.total]; omega
  simp [b252, this]

/-! ### § 1038.304: the dissolution vote -/

/-- A tie does not dissolve the district, under § 1038.304(a) or § 1038.301(a). -/
theorem tie_does_not_dissolve (n b : Nat) :
    a304 { favor := n, against := n, blank := b } = false ∧
    a301 { favor := n, against := n, blank := b } = false := by
  simp [a304, a301]; omega

/-- **(b) can be read two ways, and they part on a tie.** On a 100–100 vote no
majority favors dissolution, so under `b304` (b) applies: the board continues
and the one-year bar runs. But no majority of the votes are against
dissolution either, so under the literal `b304Against` (b) does not apply, and
nothing in § 1038.304 bars another election next month. -/
theorem tie_two_readings_of_b :
    b304 { favor := 100, against := 100 } = true ∧
    b304Against { favor := 100, against := 100 } = false := by decide

/-- Away from a tie the two readings of (b) agree. -/
theorem readings_agree_off_tie (t : Tally) (h : t.favor ≠ t.against) :
    b304 t = b304Against t := by
  rw [Bool.eq_iff_iff]
  simp [b304, b304Against, a304]
  omega

/-- **Read literally, § 1038.304 has a hole at a tie.** (a) and the literal
(b) never both apply; and on any tie neither does, so neither the duty to
"continue to administer the district" nor the one-year bar comes from
§ 1038.304 itself. -/
theorem literal_b_leaves_ties_uncovered (t : Tally) (n b : Nat) :
    ¬ (a304 t = true ∧ b304Against t = true) ∧
    a304 { favor := n, against := n, blank := b } = false ∧
    b304Against { favor := n, against := n, blank := b } = false := by
  simp [a304, b304Against]; omega

/-- **"Votes" against "voters voting".** If a voter who casts a ballot but
marks neither choice is one of the "district voters voting", 50 for, 45
against and 10 blank is a majority of the votes — so § 1038.304(a) says the
board "shall find that the district is dissolved" — but not a majority of the
voters voting, which § 1038.301(a) makes the "only" ground for dissolution.
If blank ballots are not counted, the two sections agree
(`no_blanks_same_answer`). -/
theorem blank_ballots_split_301_and_304 :
    ∃ t : Tally, a304 t = true ∧ a301 t = false :=
  ⟨{ favor := 50, against := 45, blank := 10 }, by decide⟩

theorem no_blanks_same_answer (t : Tally) (h : t.blank = 0) : a301 t = a304 t := by
  simp [a301, a304, h]

/-- Another election may not be held in the same calendar year as the last
one: not on or before 31 December of the year `y` in which it was held. -/
theorem not_same_year (last next : Day) (y m d : Nat) (h : last.ymd = (y, m, d))
    (hn : next ≤ date y 12 31) : b304MayHoldAgain last next = false := by
  have hr := ymd_range last
  simp only [h] at hr
  have h28 := daysInMonth_ge (y + 1) m
  have hlt := year_end_lt y m (min d (daysInMonth (y + 1) m)) ⟨hr.1, hr.2.1⟩ (by omega)
  simp only [b304MayHoldAgain, yearsAfter_eq last y m d 1 h, decide_eq_false_iff_not,
    Day.le_def, Day.lt_def] at *
  omega

/-! ### Worked cases -/

-- Four of seven concur, three oppose: sufficient, and a majority of the seven.
example : s058 { concur := 4, oppose := 3 } = true ∧
    a311_013 { concur := 4, oppose := 3 } = true := by decide
-- Bonds issued June 15, 2026 may mature June 15, 2066, not a day later.
example : s204 (date 2026 6 15) (date 2066 6 15) = true := by decide
example : s204 (date 2026 6 15) (date 2066 6 16) = false := by decide
-- Voters approved 60 cents: 55 cents for operations and 5 for bonds is within both limits.
example : lawfulRate
    { voterLimit := 60_00, moRate := 55_00, debtRate := 5_00, consideredOtherIncome := true }
    = true := by decide
-- The same rate set without considering other income (§ 1038.252(c)) is not.
example : lawfulRate
    { voterLimit := 60_00, moRate := 55_00, debtRate := 5_00 } = false := by decide
-- 75 cents on a $250,000 homestead valuation is $1,875.
example : taxOn 250_000_00 75_00 = 1_875_00 := by decide
-- A failed election on May 2, 2026: the next may be held May 2, 2027, not May 1.
example : b304MayHoldAgain (date 2026 5 2) (date 2027 5 2) = true := by decide
example : b304MayHoldAgain (date 2026 5 2) (date 2027 5 1) = false := by decide

namespace CaseLaw

/-- `a252`, `lawfulRate`. -/
def theTaxIsWholeTax : OpenQuestion where
  sections := [(.SD, "1038.252"), (.SD, "1038.251"), (.SD, "1038.202")]
  question := "Does the voter-approved limit of § 1038.252(a) (\"the tax\") cap the whole \
    § 1038.251 tax, operations and debt service together, or only the maintenance and \
    operations tax?"
  assumed := "The whole tax, operations plus debt (`a252` on `TaxSetting.total`), as \
    § 1038.202(b) says for the bond tax."

/-- `a304`, `b304`, `blank_ballots_split_301_and_304`. -/
def blankBallotsAreNotVotes : OpenQuestion where
  sections := [(.SD, "1038.304"), (.SD, "1038.303")]
  question := "In § 1038.304(a) and (b), are \"the votes\" only ballots marked for or against \
    the proposition, or does a ballot left blank on the proposition count as a vote?"
  assumed := "Only votes for or against count; a blank ballot is not a vote (`a304`)."

/-- `a301`, `blank_ballots_split_301_and_304`. -/
def blankBallotsAreVotersVoting : OpenQuestion where
  sections := [(.SD, "1038.301")]
  question := "In § 1038.301(a), are voters who cast a ballot but leave the dissolution \
    proposition blank among \"the district voters voting\"?"
  assumed := "Yes: blank ballots are counted among the voters voting (`a301`)."

/-- `b304`, `tie_two_readings_of_b`; contrast `b304Against`. -/
def tieUnder304b : OpenQuestion where
  sections := [(.SD, "1038.304"), (.SD, "1038.301")]
  question := "Does § 1038.304(b) (\"a majority of the votes ... do not favor dissolution\") \
    apply on a tie, so that the one-year bar on another election runs, or only when a \
    majority vote against dissolution?"
  assumed := "It applies whenever no majority favors dissolution, ties included (`b304` = \
    not `a304`), not only on a majority against (`b304Against`)."

/-- `c207`, `b304MayHoldAgain`, `leap_day_anniversary_two_readings`. -/
def leapDayAnniversary : OpenQuestion where
  sections := [(.SD, "1038.207"), (.SD, "1038.304"), (.GV, "311.014")]
  question := "When the start date is February 29, is the \"anniversary\" of §§ 1038.207(c) \
    and 1038.304(b) in a non-leap year February 28 (as § 311.014(c) computes years) or \
    March 1?"
  assumed := "February 28: an anniversary is 12 months per year computed under \
    § 311.014(c) (`yearsAfter` in `c207` and `b304MayHoldAgain`), not March 1 \
    (`b304MayHoldAgainRollForward`)."

/-- The docstring of `small_board_cannot_act` (vacancy filling is not modelled). -/
def vacancyFillingNeedsNoQuorum : OpenQuestion where
  sections := [(.SD, "1038.055"), (.GV, "311.013"), (.GV, "311.026")]
  question := "May \"the remaining directors\" fill a vacancy under § 1038.055 when fewer \
    than four directors remain, so that there is no quorum of the seven fixed by statute \
    under § 311.013(b)?"
  assumed := "Yes: § 1038.055 is a special provision given effect alongside § 311.013 \
    (§ 311.026(a)), so filling vacancies needs no quorum."

theorem theTaxIsWholeTax_settled : Settled theTaxIsWholeTax := sorry
theorem blankBallotsAreNotVotes_settled : Settled blankBallotsAreNotVotes := sorry
theorem blankBallotsAreVotersVoting_settled : Settled blankBallotsAreVotersVoting := sorry
theorem tieUnder304b_settled : Settled tieUnder304b := sorry
theorem leapDayAnniversary_settled : Settled leapDayAnniversary := sorry
theorem vacancyFillingNeedsNoQuorum_settled : Settled vacancyFillingNeedsNoQuorum := sorry

end CaseLaw

end TxLaw.Rules.SD.HospitalDistrictLimits
