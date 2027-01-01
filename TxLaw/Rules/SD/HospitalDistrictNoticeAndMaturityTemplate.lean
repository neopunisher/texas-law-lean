import TxLaw.Rules.Core

/-!
# Special District Local Laws Code §§ 1012.302, 1005.152, 1007.204: hospital
# district election notice, budget-hearing notice, and bond maturity

Three short hospital-district provisions whose wording recurs in other
chapters of the Special District Local Laws Code. This file reads only the
three sections named, from the official text as downloaded (current through
2025):

* § 1012.302 (Childress County Hospital District, notice of an election on
  dissolving the district, §§ 1012.301–1012.304): publish "once a week for two consecutive
  weeks", the first publication "not later than the 35th day before the date
  set for the election".
* § 1005.152: notice of the budget hearing "not later than the 10th day before
  the date of the hearing"; adoption "at the conclusion of the hearing"; the
  budget "is effective only after adoption".
* § 1007.204: bonds "must mature not later than 40 years after the date of
  issuance".

Under SD § 1.002 the Code Construction Act (Government Code ch. 311) applies.
It supplies three things used here: "week" means seven consecutive days
(§ 311.005(10)); "year" means 12 consecutive months (§ 311.005(12)); and
months counted from a day end on the same numbered day, or the month's last
day if it has fewer days (§ 311.014(c)).

The dissolution election of § 1012.301 is a special election, so the Election
Code also bears on § 1012.302. EL § 1.002(a): that code "applies to all
general, special, and primary elections held in this state"; EL § 1.006(a): if
the last day for an act is a Saturday, Sunday or legal holiday, "the act is
timely if performed on the next regular business day". The file applies
§ 1.006(a) to the election-notice deadline (`bEL`, a recorded choice). EL
§ 4.003(a)(1) would set a publication window of 30 to 10 days before the
election, but § 4.003(d) lets other law that "prescribes the method of giving
notice" supersede it, and § 1012.302 does so.

Notice, hearing and election days are Core's `Day`, so a Saturday is a real
Saturday. Bond dates are year, month and day (Core's `Date`): what is proved about
them compares such dates part by part, one of which may not exist (29 February
forty years on).

What the text leaves open is stated, not settled quietly:

* "Two consecutive weeks" can be weeks counted from the first publication, or
  any two back-to-back seven-day periods (`a_two_readings`). Either way the
  second publication lands well before the election
  (`second_pub_before_election`, and, when no holiday is involved,
  `second_pub_before_election_EL`), though § 1012.302 never says so.
* For the budget-hearing notice, which is not an election act, only GV
  § 311.014(b) speaks to a weekend deadline, and a deadline counted back from
  the hearing can be read three ways (`budget_weekend_three_readings`).
* Neither notice rule sets an earliest date (`notices_have_no_outer_limit`).

Not modelled: what a "substantial copy" or "general circulation" is (each a
flag); which days are legal holidays (under EL § 1.006 the caller lists them in
`ElectionNotice.holidays`; the GV § 311.014(b) readings of the budget notice use
weekends only);
who may take part in the budget hearing (§ 1005.152(c)) and what changes the
board may make (§ 1005.152(d), second sentence); the content of the budget
(§ 1005.151); whether § 311.014(b) could extend a bond maturity limit; the
bond election of § 1007.203 and the dissolution election itself (§ 1012.301);
other Election Code duties (e.g. the posting rules of EL § 4.003(b)). This is
a reading aid, not legal advice.
-/

namespace TxLaw.Rules.SD.HospitalDistrictNoticeAndMaturityTemplate

/-! ## 1. Types -/

/-- What § 1012.302 asks about a notice of election. -/
structure ElectionNotice where
  /-- (b): "the date set for the election". -/
  electionDay : Day
  /-- (b): the day the first publication appears. -/
  firstPub : Day
  /-- (a): the day the second weekly publication appears. -/
  secondPub : Day
  /-- (a): what is published is "a substantial copy of the election order". -/
  substantialCopy : Bool := true
  /-- (a): published "in a newspaper with general circulation in the district". -/
  generalCirculation : Bool := true
  /-- The legal state or national holidays (EL § 1.006(a), (f)) on or soon after
  the 35th day before the election. -/
  holidays : List Day := []
  deriving DecidableEq, Repr

/-- What § 1005.152 asks about a budget hearing. -/
structure BudgetHearing where
  /-- (b): the day notice of the hearing is published. -/
  noticeDay : Day
  /-- (b): "the date of the hearing". -/
  hearingDay : Day
  /-- (d): the day the hearing concludes; later than `hearingDay` only if it
  is continued. The text does not constrain it; theorems that need
  `hearingDay ≤ conclusionDay` take it as a hypothesis. -/
  conclusionDay : Day := hearingDay
  /-- (b): published "in a newspaper with general circulation in the district". -/
  generalCirculation : Bool := true
  /-- (d), (e): the day the board adopted a budget; `none` if it has not. -/
  adoptedOn : Option Day := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 1012.302: notice of election -/

/-- § 1012.302(a), "publishing once a week for two consecutive weeks", with
"week" as "seven consecutive days" (GV § 311.005(10)). **A choice:** the weeks
are counted from the first publication, so the second falls in days 7–13 after
it. The text does not anchor the weeks; see `aLoose` and `a_two_readings`. -/
def a (n : ElectionNotice) : Bool :=
  n.firstPub.plus 7 ≤ n.secondPub && n.secondPub ≤ n.firstPub.plus 13
    && n.substantialCopy && n.generalCirculation

/-- § 1012.302(a), the other reading: some two back-to-back seven-day periods
each hold one publication, which is so exactly when the second follows the
first by 1 to 13 days. -/
def aLoose (n : ElectionNotice) : Bool :=
  n.firstPub < n.secondPub && n.secondPub ≤ n.firstPub.plus 13
    && n.substantialCopy && n.generalCirculation

/-- § 1012.302(b) on its own words, before any weekend rule: "The first
publication of the notice must appear not later than the 35th day before the
date set for the election." Written as an addition so it needs no day before
Core's first. -/
def b (n : ElectionNotice) : Bool := n.firstPub.plus 35 ≤ n.electionDay

/-- § 1012.302(b) as a date: the 35th day before the election. Meaningful when
the election is at least 35 days after Core's first day, 1 March of year 0
(`35 ≤ electionDay.n`; see `b_iff_latest`). -/
def latestFirstPub (electionDay : Day) : Day := electionDay.minus 35

/-- A last day on a Saturday or Sunday moves forward to the following Monday
(`nextBusinessDay_eq`). Weekends only: the forward reading of GV § 311.014(b)
in `b1005Fwd` uses it. The election notice uses `nextRegularBusinessDay`, which
also passes over holidays. -/
def nextBusinessDay (d : Day) : Day := d.rollPast isWeekend

/-- EL § 1.006(a), "the next regular business day": the first day from `d` on
that is not a Saturday, Sunday or holiday listed in `hol`. The search looks
7 × (holidays + 1) days ahead, which is enough (the same search as
`DivisionOfDistrictTemplate.deadline`). -/
def nextRegularBusinessDay (hol : List Day) (d : Day) : Day :=
  d.rollPast (fun x => isWeekend x || hol.contains x) (7 * (hol.length + 1))

/-- § 1012.302(b) read with EL § 1.006(a): a first publication is timely on the
next business day when the 35th day before the election is a Saturday, Sunday
or legal holiday.
**A choice:** EL § 1.006(a) is applied, because EL § 1.002(a) makes the
Election Code apply to "all ... special elections" and § 1.006(a) is not
limited to deadlines the Election Code itself sets; EL § 1.002(b) makes the
Election Code prevail over GV § 311.014(b) if the two were read to conflict.
`b` is the reading of § 1012.302 standing alone. -/
def bEL (n : ElectionNotice) : Bool :=
  35 ≤ n.electionDay.n
    && n.firstPub ≤ nextRegularBusinessDay n.holidays (latestFirstPub n.electionDay)

/-- The whole of § 1012.302 on the anchored reading of (a), with EL § 1.006(a). -/
def complies (n : ElectionNotice) : Bool := a n && bEL n

/-! ### § 1005.152: notice of the budget hearing; adoption -/

/-- § 1005.152(b): notice "in a newspaper with general circulation in the
district not later than the 10th day before the date of the hearing".
**A choice:** the plain words, with no weekend rule; whether GV § 311.014(b)
moves the deadline, and which way, is open (`budget_weekend_three_readings`). -/
def b1005 (h : BudgetHearing) : Bool :=
  h.noticeDay.plus 10 ≤ h.hearingDay && h.generalCirculation

/-- § 1005.152(b) if GV § 311.014(b) ("the period is extended to include the
next day that is not a Saturday, Sunday, or legal holiday") moves a weekend
deadline *forward*, to the following Monday. **A choice** among readings: the
hearing is not an election, so EL § 1.006 does not settle it. Shortens the
10-day period. -/
def b1005Fwd (h : BudgetHearing) : Bool :=
  10 ≤ h.hearingDay.n && h.noticeDay ≤ nextBusinessDay (h.hearingDay.minus 10)
    && h.generalCirculation

/-- A weekend last day moved *back* to the preceding Friday. Weekends only. -/
def prevBusinessDay (d : Day) : Day := d.rollBack isWeekend

/-- § 1005.152(b) if GV § 311.014(b) is read for a period counted back from the
hearing: "extended to include the next day" in the direction of counting
lengthens the period, so the last day for notice moves *earlier*. A third
reading, recorded and not adopted. -/
def b1005Back (h : BudgetHearing) : Bool :=
  10 ≤ h.hearingDay.n && h.noticeDay ≤ prevBusinessDay (h.hearingDay.minus 10)
    && h.generalCirculation

/-- § 1005.152(d): "At the conclusion of the hearing, the board shall adopt a
budget". -/
def d1005 (h : BudgetHearing) : Bool := h.adoptedOn == some h.conclusionDay

/-- § 1005.152(e): "The budget is effective only after adoption by the board."
A necessary condition only: this says when the budget *may* be in effect.
**A choice:** in whole days, a budget may be in effect on the day it is adopted. -/
def e1005 (h : BudgetHearing) (day : Day) : Bool := h.adoptedOn.any (· ≤ day)

/-! ### § 1007.204: maturity of bonds -/

/-- The latest maturity: "40 years after the date of issuance". **A choice:**
40 years as 480 months (GV § 311.005(12), "12 consecutive months"), counted
under § 311.014(c) (Core's `Date.plusMonths`). `naiveAnniversary` is the other way; `two_ways_agree`
shows they agree on every real maturity date. -/
def latestMaturity (issue : Date) : Date := issue.plusMonths (40 * 12)

/-- The same calendar date 40 years on. For Feb. 29 this may not be a real date. -/
def naiveAnniversary (issue : Date) : Date := { issue with year := issue.year + 40 }

/-- § 1007.204: "District bonds must mature not later than 40 years after the
date of issuance." -/
def s1007_204 (issue maturity : Date) : Bool := Date.le maturity (latestMaturity issue)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.SD, "1012.302"), (.SD, "1012.301"), (.SD, "1012.303"), (.SD, "1005.152"),
   (.SD, "1005.151"), (.SD, "1007.204"), (.SD, "1007.201"), (.SD, "1007.203"),
   (.SD, "1.002"), (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.014"),
   (.EL, "1.002"), (.EL, "1.006"), (.EL, "4.003")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Election notice -/

/-- The deadline computed two ways agrees: "35 days' room" and "not later than
the 35th day before" are the same test once the election is at least 35 days
after Core's first day. -/
theorem b_iff_latest (n : ElectionNotice) (h : 35 ≤ n.electionDay.n) :
    b n = true ↔ n.firstPub ≤ latestFirstPub n.electionDay := by
  simp only [b, latestFirstPub, decide_eq_true_eq, Day.le_def, Day.plus, Day.minus]
  omega

/-- The anchored reading is the narrower one. -/
theorem a_implies_aLoose (n : ElectionNotice) (h : a n = true) : aLoose n = true := by
  simp only [a, aLoose, Bool.and_eq_true, decide_eq_true_eq, Day.le_def, Day.lt_def,
    Day.plus] at *
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  exact ⟨⟨⟨by omega, h2⟩, h3⟩, h4⟩

/-- **"Two consecutive weeks" has two readings.** Publications on Saturday
17 January 2026 and the next day lie in back-to-back seven-day periods
(11–17 and 18–24 January), but not in the first and second weeks counted from
the first publication. -/
theorem a_two_readings :
    ∃ n : ElectionNotice, aLoose n = true ∧ a n = false :=
  ⟨{ electionDay := date 2026 3 6, firstPub := date 2026 1 17, secondPub := date 2026 1 18 },
    by decide⟩

/-- **§ 1012.302 never says the second publication must precede the election,
but it must.** On either reading of (a), a first publication meeting (b) on
its own words forces the second to appear at least 22 days before election
day. -/
theorem second_pub_before_election (n : ElectionNotice)
    (ha : aLoose n = true) (hb : b n = true) : n.secondPub.plus 22 ≤ n.electionDay := by
  simp only [aLoose, b, Bool.and_eq_true, decide_eq_true_eq, Day.le_def, Day.lt_def,
    Day.plus] at *
  omega

/-- The 22 days are the most that can be said on the plain words: a notice can
put the second publication exactly 22 days before the election (27 February
for an election on 21 March 2026). -/
example :
    let n : ElectionNotice :=
      { electionDay := date 2026 3 21, firstPub := date 2026 2 14, secondPub := date 2026 2 27 }
    (a n && b n) = true ∧ n.secondPub.plus 22 = n.electionDay := by decide

/-- The weekend rule in one line: Saturday moves two days, Sunday one, and no
other day moves. -/
theorem nextBusinessDay_eq (d : Day) :
    nextBusinessDay d = if isSaturday d then d.plus 2 else if isSunday d then d.plus 1 else d :=
  rollPast_isWeekend d 28

/-- The weekend rule moves a deadline by at most two days. -/
theorem nextBusinessDay_bounds (d : Day) :
    d ≤ nextBusinessDay d ∧ nextBusinessDay d ≤ d.plus 2 := by
  rw [nextBusinessDay_eq]
  repeat' split
  all_goals simp only [Day.le_def, Day.plus] <;> omega

/-- A later last day never gives an earlier extended last day. -/
theorem nextBusinessDay_mono (d e : Day) (h : d ≤ e) : nextBusinessDay d ≤ nextBusinessDay e := by
  rw [nextBusinessDay_eq, nextBusinessDay_eq]
  simp only [isSaturday, isSunday, Day.weekday, beq_iff_eq, Day.le_def] at *
  repeat' split
  all_goals first | (simp only [Day.plus]; omega) | omega

/-- EL § 1.006(a) only widens § 1012.302(b): a notice on time by the plain words
stays on time. -/
theorem b_implies_bEL (n : ElectionNotice) (h : b n = true) : bEL n = true := by
  have : latestFirstPub n.electionDay ≤
      nextRegularBusinessDay n.holidays (latestFirstPub n.electionDay) :=
    Day.le_rollPast _ _ _
  simp only [b, bEL, latestFirstPub, Bool.and_eq_true, decide_eq_true_eq, Day.le_def,
    Day.plus, Day.minus] at *
  omega

/-- With no holidays the two searches agree. -/
theorem nextRegularBusinessDay_nil (d : Day) :
    nextRegularBusinessDay [] d = nextBusinessDay d := by
  have h : (fun x : Day => isWeekend x || ([] : List Day).contains x) = isWeekend := by
    funext x; simp
  rw [nextRegularBusinessDay, h, nextBusinessDay]
  exact (rollPast_isWeekend d 4).trans (rollPast_isWeekend d 28).symm

/-- With EL § 1.006(a) and no holiday, the second publication still comes at
least 20 days before the election. A holiday next to the weekend lengthens the
extension and lowers the bound: see the 19-day case below. -/
theorem second_pub_before_election_EL (n : ElectionNotice)
    (ha : aLoose n = true) (hb : bEL n = true) (hh : n.holidays = []) :
    n.secondPub.plus 20 ≤ n.electionDay := by
  have := (nextBusinessDay_bounds (latestFirstPub n.electionDay)).2
  rw [← nextRegularBusinessDay_nil, ← hh] at this
  simp only [aLoose, bEL, latestFirstPub, Bool.and_eq_true, decide_eq_true_eq, Day.le_def,
    Day.lt_def, Day.plus, Day.minus] at *
  omega

/-- The 20 days are reached: election on Saturday 2 May 2026, the 35th day
before is Saturday 28 March; first publication Monday the 30th, second on
12 April. -/
example :
    let n : ElectionNotice :=
      { electionDay := date 2026 5 2, firstPub := date 2026 3 30, secondPub := date 2026 4 12 }
    complies n = true ∧ n.secondPub.plus 20 = n.electionDay := by decide

/-- A holiday takes the gap below 20. For an election on Saturday 21 March 2026
the 35th day before is Saturday 14 February, and Monday the 16th is Washington's
Birthday, a national holiday (EL § 1.006(f)(1)(A)). A first publication on
Tuesday the 17th is timely, and the second may follow on 2 March, 19 days
before the election. -/
example :
    let n : ElectionNotice :=
      { electionDay := date 2026 3 21, firstPub := date 2026 2 17, secondPub := date 2026 3 2,
        holidays := [date 2026 2 16] }
    complies n = true ∧ n.secondPub.plus 19 = n.electionDay ∧
      bEL { n with holidays := [] } = false := by decide

/-- **The Election Code changes the answer § 1012.302 gives alone.** For the
2 May election, a first publication on Monday 30 March is late on the words of
§ 1012.302(b) and timely under EL § 1.006(a). Not a defect: EL § 1.002(a)
brings § 1.006 in; a reader of § 1012.302 alone would miss it. -/
theorem el_1006_rescues_weekend_deadline :
    ∃ n : ElectionNotice, b n = false ∧ bEL n = true ∧ a n = true :=
  ⟨{ electionDay := date 2026 5 2, firstPub := date 2026 3 30, secondPub := date 2026 4 6 },
    by decide⟩

/-- A longer search never stops earlier. -/
theorem rollPast_fuel_mono (closed : Day → Bool) : ∀ (k : Nat) (d : Day),
    d.rollPast closed k ≤ d.rollPast closed (k + 1) := by
  intro k
  induction k with
  | zero => intro d; exact Day.le_rollPast _ _ _
  | succ k ih =>
    intro d
    cases h : closed d
    · simp [Day.rollPast, h, Day.le_def]
    · simpa only [Day.rollPast, h, ite_true] using ih (d.plus 1)

/-- Starting later never stops earlier. -/
theorem rollPast_start_mono (closed : Day → Bool) : ∀ (k : Nat) (d e : Day), d ≤ e →
    d.rollPast closed k ≤ e.rollPast closed k := by
  intro k
  induction k with
  | zero => intro d e h; exact h
  | succ k ih =>
    intro d e h
    rcases Nat.eq_or_lt_of_le h with heq | hlt
    · rw [show d = e from congrArg LawCore.Day.mk heq]; exact Nat.le_refl _
    cases hc : closed d
    · have he := Day.le_rollPast closed e (k + 1)
      simp only [Day.rollPast, hc, Bool.false_eq_true, ite_false, Day.le_def] at *
      omega
    · have h1 := ih (d.plus 1) e (by simp only [Day.le_def, Day.plus]; omega)
      have h2 := rollPast_fuel_mono closed k e
      rw [show d.rollPast closed (k + 1) = (d.plus 1).rollPast closed k by
        simp [Day.rollPast, hc]]
      exact Nat.le_trans h1 h2

/-- Moving the election later never spoils a compliant notice. -/
theorem complies_later_election (n : ElectionNotice) (e : Day)
    (h : complies n = true) (he : n.electionDay ≤ e) :
    complies { n with electionDay := e } = true := by
  have : nextRegularBusinessDay n.holidays (latestFirstPub n.electionDay) ≤
      nextRegularBusinessDay n.holidays (latestFirstPub e) :=
    rollPast_start_mono _ _ _ _
      (by simp only [latestFirstPub, Day.le_def, Day.minus] at *; omega)
  simp only [complies, a, bEL, Bool.and_eq_true, decide_eq_true_eq, Day.le_def] at *
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5, h6⟩ := h
  exact ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, by omega, by omega⟩

/-- Publishing both notices `k` days earlier never spoils a compliant notice. -/
theorem complies_earlier_pubs (n : ElectionNotice) (k : Nat)
    (h : complies n = true) (hk : k ≤ n.firstPub.n) :
    complies { n with firstPub := n.firstPub.minus k, secondPub := n.secondPub.minus k }
      = true := by
  simp only [complies, a, bEL, Bool.and_eq_true, decide_eq_true_eq, Day.le_def, Day.plus,
    Day.minus] at *
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5, h6⟩ := h
  exact ⟨⟨⟨⟨by omega, by omega⟩, h3⟩, h4⟩, h5, by omega⟩

/-! ### Budget hearing -/

/-- Read together, (b), (d) and (e) mean a budget adopted as (d) directs is
not in effect until at least 10 days after its hearing was noticed. Assumes
the hearing concludes no earlier than it begins, which the text does not
state. -/
theorem effective_after_notice (h : BudgetHearing) (day : Day)
    (hb : b1005 h = true) (hd : d1005 h = true) (he : e1005 h day = true)
    (hc : h.hearingDay ≤ h.conclusionDay) : h.noticeDay.plus 10 ≤ day := by
  simp only [d1005, beq_iff_eq] at hd
  simp only [b1005, e1005, hd, Option.any_some, Bool.and_eq_true, decide_eq_true_eq,
    Day.le_def, Day.plus] at *
  omega

/-- A budget not adopted is not in effect on any day, and adoption on a day
other than the hearing's last is not what (d) directs. -/
example : e1005 { noticeDay := date 2026 1 25, hearingDay := date 2026 2 4 } (date 2030 1 1)
      = false ∧
    d1005 { noticeDay := date 2026 1 25, hearingDay := date 2026 2 4,
            adoptedOn := some (date 2026 2 4) } = true ∧
    d1005 { noticeDay := date 2026 1 25, hearingDay := date 2026 2 4,
            adoptedOn := some (date 2026 2 5) } = false := by decide

/-- **Whether GV § 311.014(b) moves the budget-notice deadline, and which way,
is open.** A hearing on Tuesday 24 February 2026 puts the 10th day before on
Saturday the 14th. Notice on Monday the 16th is late on the plain words and
timely if the deadline moves forward; notice on Saturday the 14th is timely on
the plain words and late if the deadline moves back to Friday. § 311.014(b) says
"the period is extended", which for a period counted back from the hearing
can mean either direction; the hearing is not an election, so EL § 1.006 does
not answer it. A question of construction, not a defect in the text. -/
theorem budget_weekend_three_readings :
    let late : BudgetHearing := { noticeDay := date 2026 2 16, hearingDay := date 2026 2 24 }
    let onSat : BudgetHearing := { noticeDay := date 2026 2 14, hearingDay := date 2026 2 24 }
    b1005 late = false ∧ b1005Fwd late = true ∧
    b1005 onSat = true ∧ b1005Back onSat = false := by decide

/-- The three readings are nested: moving back is the strictest, moving forward
the most lenient. -/
theorem budget_readings_nested (h : BudgetHearing) :
    (b1005Back h = true → b1005 h = true) ∧ (b1005 h = true → b1005Fwd h = true) := by
  have hn := (nextBusinessDay_bounds (h.hearingDay.minus 10)).1
  have hp : prevBusinessDay (h.hearingDay.minus 10) ≤ h.hearingDay.minus 10 := by
    rw [prevBusinessDay, show (31 : Nat) = 28 + 3 from rfl, rollBack_isWeekend]; repeat' split
    all_goals simp only [Day.le_def, Day.minus] <;> omega
  simp only [b1005, b1005Fwd, b1005Back, Bool.and_eq_true, decide_eq_true_eq, Day.le_def,
    Day.plus, Day.minus] at *
  constructor
  · intro ⟨⟨h1, h2⟩, h3⟩; exact ⟨by omega, h3⟩
  · intro ⟨h1, h3⟩; exact ⟨⟨by omega, by omega⟩, h3⟩

/-- **Neither notice rule sets an earliest date.** A budget-hearing notice a
year ahead satisfies § 1005.152(b), and an election notice whose first
publication is a year ahead satisfies § 1012.302. For the election, EL
§ 4.003(a)(1) would require publication "not earlier than the 30th day" before
election day, but § 4.003(d) provides that other law prescribing "the method
of giving notice of an election ... supersedes this section"; § 1012.302
prescribes the method, and a hospital district board is not among the
authorities (governor, county, city, school district) that § 4.003(c) keeps
under § 4.003(a)(1) regardless. -/
theorem notices_have_no_outer_limit :
    b1005 { noticeDay := date 2026 1 5, hearingDay := date 2027 1 5 } = true ∧
    complies { electionDay := date 2027 1 5, firstPub := date 2026 1 5,
               secondPub := date 2026 1 12 } = true := by decide

/-- The 10th day before the hearing is the last day for notice; the 9th is too late. -/
example : b1005 { noticeDay := date 2026 1 25, hearingDay := date 2026 2 4 } = true ∧
    b1005 { noticeDay := date 2026 1 26, hearingDay := date 2026 2 4 } = false := by decide

/-! ### Bond maturity -/

/-- For a real issuance month, the latest maturity is 40 years on, in the
same month. -/
theorem latestMaturity_year_month (i : Date) (h1 : 1 ≤ i.month) (h2 : i.month ≤ 12) :
    (latestMaturity i).year = i.year + 40 ∧ (latestMaturity i).month = i.month := by
  rw [latestMaturity, ← Date.plusYears_eq_plusMonths 40 ⟨h1, h2⟩]
  exact ⟨rfl, rfl⟩

/-- The latest maturity computed two ways agrees: for every real maturity
date, being on or before the § 311.014(c) date is the same as being on or
before the naive anniversary — even when that anniversary (Feb. 29 in a
non-leap year) does not exist. -/
theorem two_ways_agree (i m : Date) (h1 : 1 ≤ i.month) (h2 : i.month ≤ 12)
    (hm : m.valid = true) :
    s1007_204 i m = Date.le m (naiveAnniversary i) := by
  obtain ⟨hy, hmo⟩ := latestMaturity_year_month i h1 h2
  have hd : (latestMaturity i).day = min i.day (daysInMonth (i.year + 40) i.month) := by
    rw [latestMaturity, ← Date.plusYears_eq_plusMonths 40 ⟨h1, h2⟩]; rfl
  have hn : naiveAnniversary i = ⟨i.year + 40, i.month, i.day⟩ := rfl
  rw [hn]
  simp only [s1007_204, Date.le, hy, hmo, hd]
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hm
  obtain ⟨⟨⟨_, _⟩, _⟩, hday⟩ := hm
  apply Bool.eq_iff_iff.mpr
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
  by_cases hY : m.year = i.year + 40
  · by_cases hM : m.month = i.month
    · rw [hY, hM] at hday
      have : m.day ≤ min i.day (daysInMonth (i.year + 40) i.month) ↔ m.day ≤ i.day := by
        constructor <;> intro <;> omega
      simp [this]
    · simp [hM]
  · simp [hY]

/-- A later issuance date never gives an earlier latest maturity. -/
theorem latestMaturity_monotone (i j : Date) (hi1 : 1 ≤ i.month) (hi2 : i.month ≤ 12)
    (hj1 : 1 ≤ j.month) (hj2 : j.month ≤ 12) (h : Date.le i j = true) :
    Date.le (latestMaturity i) (latestMaturity j) = true :=
  Date.plusMonths_mono ⟨hi1, hi2⟩ ⟨hj1, hj2⟩ (Nat.le_refl _) h

-- Issued June 15, 2025: may mature as late as June 15, 2065, and no later.
example : latestMaturity ⟨2025, 6, 15⟩ = ⟨2065, 6, 15⟩ := by decide
example : s1007_204 ⟨2025, 6, 15⟩ ⟨2065, 6, 15⟩ = true ∧
    s1007_204 ⟨2025, 6, 15⟩ ⟨2065, 6, 16⟩ = false := by decide
-- Issued Feb. 29, 2060: 2100 is not a leap year, so the last day is Feb. 28, 2100.
example : latestMaturity ⟨2060, 2, 29⟩ = ⟨2100, 2, 28⟩ := by decide
-- Issued Feb. 29, 2000: 2040 is a leap year, so Feb. 29, 2040.
example : latestMaturity ⟨2000, 2, 29⟩ = ⟨2040, 2, 29⟩ := by decide
-- The same two answers from Core's `plusMonths` over `Day`.
example : plusMonths (date 2060 2 29) (40 * 12) = date 2100 2 28 ∧
    plusMonths (date 2000 2 29) (40 * 12) = date 2040 2 29 := by decide

/-! ### Questions for case law

Written down, not decided; see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `a_two_readings`. -/
def whichWeeks : OpenQuestion where
  sections := [(.SD, "1012.302"), (.GV, "311.005")]
  question := "Does \"once a week for two consecutive weeks\" require the second publication \
    7 to 13 days after the first, or only in the next seven-day period of some division into weeks?"
  assumed := "Weeks counted from the first publication (`a`)."

/-- `budget_weekend_three_readings`. -/
def weekendDeadline : OpenQuestion where
  sections := [(.SD, "1005.152"), (.SD, "1.002"), (.GV, "311.014")]
  question := "When the 10th day before a budget hearing falls on a Saturday, Sunday or \
    legal holiday, does Government Code § 311.014(b) move the notice deadline, and if so \
    forward to the next business day or back to the preceding one?"
  assumed := "It does not move (`b1005`); `b1005Fwd` and `b1005Back` are the other readings."

/-- `el_1006_rescues_weekend_deadline`. -/
def electionWeekend : OpenQuestion where
  sections := [(.SD, "1012.302"), (.EL, "1.002"), (.EL, "1.006")]
  question := "Does Election Code § 1.006(a) make a first publication under § 1012.302(b) \
    timely on the next regular business day when the 35th day before the election is a \
    Saturday, Sunday or legal holiday?"
  assumed := "Yes (`bEL`, used by `complies`); `b` is § 1012.302 read alone."

/-- `latestMaturity`. -/
def fortyYears : OpenQuestion where
  sections := [(.SD, "1007.204"), (.GV, "311.005"), (.GV, "311.014")]
  question := "Is \"40 years after the date of issuance\" computed as 480 months under \
    Government Code §§ 311.005(12) and 311.014(c)?"
  assumed := "Yes (`latestMaturity`); it agrees with the calendar anniversary on every real date (`two_ways_agree`)."

/-- `e1005`, `effective_after_notice`. -/
def effectiveOnAdoptionDay : OpenQuestion where
  sections := [(.SD, "1005.152")]
  question := "Under § 1005.152(e), \"effective only after adoption by the board\", may the \
    budget be in effect on the day it is adopted, or only from the following day?"
  assumed := "On the day of adoption (`e1005` allows a day of adoption `≤ day`)."

theorem whichWeeks_settled : Settled whichWeeks := sorry
theorem weekendDeadline_settled : Settled weekendDeadline := sorry

def electionWeekend_statute : StatuteAnswer electionWeekend where
  citation := "Tex. Elec. Code § 1.006(a); see § 1.002"
  code := .EL
  sect := "1.006"
  words := "If the last day for performance of an act is a Saturday, Sunday, or legal state or \
    national holiday, the act is timely if performed on the next regular business day, except \
    as otherwise provided by this code."
  holding := "Yes. § 1012.302(b) sets a last day ('not later than the 35th day before') for the first \
    publication. The Election Code applies to all special elections (§ 1.002(a)) and \
    supersedes a conflicting outside statute that does not expressly provide otherwise (§ \
    1.002(b))."
  changed := false

def fortyYears_statute : StatuteAnswer fortyYears where
  citation := "Tex. Gov't Code §§ 311.005(12), 311.014(c)"
  code := .GV
  sect := "311.014"
  words := "If a number of months is to be computed by counting the months from a particular day, the \
    period ends on the same numerical day in the concluding month"
  holding := "Yes. § 311.005(12) makes a year 12 consecutive months, so 40 years is 480 months counted \
    from the issue date, ending on the same numerical day or the last day of a shorter month. \
    Chapter 311 applies through Spec. Dist. Code § 1.002."
  changed := false

theorem effectiveOnAdoptionDay_settled : Settled effectiveOnAdoptionDay := sorry

end CaseLaw

end TxLaw.Rules.SD.HospitalDistrictNoticeAndMaturityTemplate
