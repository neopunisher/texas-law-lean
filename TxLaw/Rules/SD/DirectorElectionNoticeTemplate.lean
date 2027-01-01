import TxLaw.Rules.Core

/-!
# Special District Local Laws Code §§ 1004.152, 1005.053, 1008.052, 1015.302:
# hospital district election notice lead times

Four hospital-district sections that say, in four slightly different words,
how far ahead an election must be published (official text, through 2025):

* § 1004.152 (Ballinger Memorial Hospital District, dissolution election,
  §§ 1004.151–1004.157): a substantial copy of the election order, "once a
  week for two consecutive weeks"; "the first publication must appear not
  later than the 35th day before the date set for the election".
  § 1004.172 (the second dissolution subchapter) and § 1004.304 (election to
  increase the maximum tax rate) repeat this text word for word.
* § 1005.053 (Baylor County Hospital District, election of directors): notice
  "at least 35 days before the date of an election of directors", "one time".
* § 1008.052 (Chillicothe Hospital District, election of directors): "at least
  30 days before", "one time", in "a newspaper or newspapers that individually
  or collectively have general circulation in the district".
* § 1015.302 (Fairfield Hospital District, dissolution election,
  § 1015.301): as § 1004.152, but "at least 35 days before the date set for
  the election".

Despite the block's name, §§ 1004.152 and 1015.302 govern dissolution
elections; directors' elections in those chapters are noticed under the
Election Code (§ 1004.052(c), § 1015.052).

Construction aids (SD § 1.002 applies the Code Construction Act): "week" means
"seven consecutive days" (GV § 311.005(10)); in computing a period of days
"the first day is excluded and the last day is included" (GV § 311.014(a)).

Days are whole-day numbers; a deadline that would fall before day 0 is unmet.

EL § 1.002(a) makes the Election Code apply to "all general, special, and primary
elections", and EL § 1.006(a) makes an act whose last day is a Saturday, Sunday
or legal state or national holiday timely on the next regular business day.
`timelyEL` and `compliesEL` apply it, reading the day numbers as Core's `Day.n`;
`timely`, `complies` and the section definitions keep the day each section names.

What the text leaves open is stated, not settled quietly:

* "At least 35 days before" and "not later than the 35th day before" agree
  when days are counted under GV § 311.014(a) (`phrasings_agree`), and differ
  by exactly one day if "at least" means 35 clear days (`clear_is_one_more`,
  `s1004_s1015_differ_on_clear_days`). The definitions use § 311.014(a):
  **a choice**, recorded in `CaseLaw`.
* "Two consecutive weeks" can be the two weeks counted from the first
  publication, or any two back-to-back seven-day periods (`week_readings_differ`).
  Every definition takes the reading as a parameter; the main results hold on
  both, and so on the stricter same-weekday reading, which lies inside the first.
* "Published one time" (§§ 1005.053, 1008.052) is read as requiring one
  publication on or before the deadline; an extra later publication is neither
  required nor forbidden (`secondPub` is ignored): **a choice**, recorded in
  `CaseLaw`.

Not modelled: what a "substantial copy" or "general circulation" is (flags);
which days are holidays under EL § 1.006(f) (an input to `timelyEL`); any weekend
rule for the 60 days of § 1004.151(d); the content of the election order
(§ 1004.151(e), § 1015.301(d)); the ballot, results and dissolution itself;
posting rules of EL § 4.003(b).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.SD.DirectorElectionNoticeTemplate

/-! ## 1. Types -/

/-- The four sections, each a wording of the notice rule. -/
inductive Wording where
  | s1004_152 | s1005_053 | s1008_052 | s1015_302
  deriving DecidableEq, Repr

/-- The two readings of "once a week for two consecutive weeks"
(§ 1004.152(a), § 1015.302(a)), each using "seven consecutive days"
(GV § 311.005(10)). A stricter practical reading, the second publication
exactly 7 days after the first (same weekday), is not given a constructor: it
lies inside `anchored`, so results proved for `anchored` (such as
`second_pub_before_election`) cover it. -/
inductive WeekReading where
  /-- The weeks are counted from the first publication. -/
  | anchored
  /-- Any two back-to-back seven-day periods, one publication in each. -/
  | loose
  deriving DecidableEq, Repr

/-- What the four sections ask about one notice. Days are day numbers. -/
structure Notice where
  /-- "the date set for the election" (§§ 1004.152(b), 1015.302(b)); "the date
  of an election of directors" (§§ 1005.053, 1008.052). -/
  electionDay : Nat
  /-- The day the (first) publication appears. -/
  firstPub : Nat
  /-- The day the second weekly publication appears, if any
  (§ 1004.152(a), § 1015.302(a)). -/
  secondPub : Option Nat := none
  /-- The day the election is ordered (§ 1004.151(d)). The text does not say
  the order precedes its own publication; theorems that need it take it as a
  hypothesis. -/
  orderDay : Nat := 0
  /-- What is published is "a substantial copy of the election order"
  (§ 1004.152(a), § 1015.302(a)). -/
  substantialCopyOfOrder : Bool := true
  /-- Published in "a newspaper with general circulation in the district"
  (§§ 1004.152(a), 1005.053, 1015.302(a)); "individually" in § 1008.052. -/
  singleNewspaperGC : Bool := true
  /-- Published in newspapers that "collectively have general circulation in
  the district" (§ 1008.052 only). -/
  newspapersCollectivelyGC : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Counting days (GV § 311.014(a)) -/

/-- "The `n`th day before" day `e`: counting back from `e`, the first day
(`e`) excluded and the last included (GV § 311.014(a)), so day `e - n`.
`none` if that day would fall before day 0. -/
def nthDayBefore (n e : Nat) : Option Nat := if n ≤ e then some (e - n) else none

/-- "Not later than the `n`th day before" `e`. -/
def notLaterThanNthDayBefore (n p e : Nat) : Bool :=
  match nthDayBefore n e with
  | some d => p ≤ d
  | none => false

/-- "Not earlier than the `n`th day before" `e` (EL § 4.003(a)(1)). If that day
falls before day 0, every day is not earlier. -/
def notEarlierThanNthDayBefore (n p e : Nat) : Bool :=
  match nthDayBefore n e with
  | some d => d ≤ p
  | none => true

/-- Days in the period from `p` to `e`, "the first day is excluded and the last
day is included" (GV § 311.014(a)). -/
def daysFrom (p e : Nat) : Nat := e - p

/-- "At least `n` days before" `e`. **A choice:** the days are counted under
GV § 311.014(a), so a publication `n` days before (`e - p = n`) is enough.
See `atLeastDaysBeforeClear` and `CaseLaw.atLeastCounting`. -/
def atLeastDaysBefore (n p e : Nat) : Bool := p < e && n ≤ daysFrom p e

/-- The other reading: "at least `n` days before" as `n` clear days between the
publication and the election, neither day counted. Not adopted. -/
def atLeastDaysBeforeClear (n p e : Nat) : Bool := p < e && n ≤ e - p - 1

/-! ### "Once a week for two consecutive weeks" -/

/-- § 1004.152(a), § 1015.302(a): a second publication in the week after the
first. Anchored: the second falls 7 to 13 days after the first. Loose: some two
back-to-back seven-day periods each hold one publication, which is so exactly
when the second follows by 1 to 13 days (`loose_iff_two_windows`). -/
def weekly (r : WeekReading) (first : Nat) : Option Nat → Bool
  | none => false
  | some s =>
    match r with
    | .anchored => first + 7 ≤ s && s ≤ first + 13
    | .loose => first < s && s ≤ first + 13

/-! ### The four sections -/

/-- § 1004.152(a): "publishing a substantial copy of the election order in a
newspaper with general circulation in the district once a week for two
consecutive weeks". -/
def s1004_152a (r : WeekReading) (n : Notice) : Bool :=
  n.substantialCopyOfOrder && n.singleNewspaperGC && weekly r n.firstPub n.secondPub

/-- § 1004.152(b): "The first publication must appear not later than the 35th
day before the date set for the election." -/
def s1004_152b (n : Notice) : Bool := notLaterThanNthDayBefore 35 n.firstPub n.electionDay

/-- § 1005.053: "At least 35 days before the date of an election of directors,
notice of the election shall be published one time in a newspaper with general
circulation in the district." **A choice:** "one time" is read as requiring
one publication on or before the deadline; a later extra publication is neither
required nor forbidden (`secondPub` is ignored). See `CaseLaw.oneTime`. -/
def s1005_053 (n : Notice) : Bool :=
  atLeastDaysBefore 35 n.firstPub n.electionDay && n.singleNewspaperGC

/-- § 1008.052: "At least 30 days before", "one time in a newspaper or
newspapers that individually or collectively have general circulation in the
district". **A choice:** "one time" is read as for `s1005_053`: one
publication on or before the deadline, a later extra one ignored. -/
def s1008_052 (n : Notice) : Bool :=
  atLeastDaysBefore 30 n.firstPub n.electionDay
    && (n.singleNewspaperGC || n.newspapersCollectivelyGC)

/-- § 1015.302(a): "once a week for two consecutive weeks a substantial copy of
the election order in a newspaper with general circulation in the district". -/
def s1015_302a (r : WeekReading) (n : Notice) : Bool :=
  n.substantialCopyOfOrder && n.singleNewspaperGC && weekly r n.firstPub n.secondPub

/-- § 1015.302(b): "The first publication of the notice must appear at least 35
days before the date set for the election." -/
def s1015_302b (n : Notice) : Bool := atLeastDaysBefore 35 n.firstPub n.electionDay

/-- § 1015.302(b) on the clear-days reading. Not adopted. -/
def s1015_302bClear (n : Notice) : Bool := atLeastDaysBeforeClear 35 n.firstPub n.electionDay

/-- § 1004.151(d): "The election shall be held not later than the 60th day after
the date the election is ordered." -/
def s1004_151d (n : Notice) : Bool := n.electionDay ≤ n.orderDay + 60

/-- The whole of each section, on its own words; `compliesEL` adds EL § 1.006(a). -/
def complies (r : WeekReading) : Wording → Notice → Bool
  | .s1004_152, n => s1004_152a r n && s1004_152b n
  | .s1005_053, n => s1005_053 n
  | .s1008_052, n => s1008_052 n
  | .s1015_302, n => s1015_302a r n && s1015_302b n

/-- The timing part only, for the (first) publication, on the section's own words;
`timelyEL` adds EL § 1.006(a). -/
def timely : Wording → Notice → Bool
  | .s1004_152, n => s1004_152b n
  | .s1005_053, n => atLeastDaysBefore 35 n.firstPub n.electionDay
  | .s1008_052, n => atLeastDaysBefore 30 n.firstPub n.electionDay
  | .s1015_302, n => s1015_302b n

/-- Lead time named by each wording. -/
def Wording.lead : Wording → Nat
  | .s1004_152 => 35 | .s1005_053 => 35 | .s1008_052 => 30 | .s1015_302 => 35

/-- Which wordings require two weekly publications. -/
def Wording.twice : Wording → Bool
  | .s1004_152 | .s1015_302 => true
  | .s1005_053 | .s1008_052 => false

/-- The latest day for the (first) publication, under each wording. -/
def latestFirstPub (w : Wording) (e : Nat) : Option Nat := nthDayBefore w.lead e

/-! ### EL § 1.006(a): a last day on a weekend or holiday -/

/-- EL § 1.006(a): "If the last day for performance of an act is a Saturday,
Sunday, or legal state or national holiday, the act is timely if performed on
the next regular business day". The last day for the (first) publication as so
extended. The day number is read as Core's `Day.n`; `holiday` marks the state
and national holidays of § 1.006(f). **A choice:** applied to all four sections,
including the "at least" wordings, because EL § 1.002(a) reaches every general
and special election. See `CaseLaw.electionWeekend`. -/
def latestFirstPubEL (holiday : Holidays) (w : Wording) (e : Nat) : Option Nat :=
  (latestFirstPub w e).map fun d =>
    ((⟨d⟩ : Day).rollPast fun x => isWeekend x || holiday x).n

/-- The timing part with EL § 1.006(a). -/
def timelyEL (holiday : Holidays) (w : Wording) (n : Notice) : Bool :=
  (latestFirstPubEL holiday w n.electionDay).any fun d => n.firstPub ≤ d

/-- The whole of each section, with EL § 1.006(a) on the (first) publication. -/
def compliesEL (holiday : Holidays) (r : WeekReading) : Wording → Notice → Bool
  | .s1004_152, n => s1004_152a r n && timelyEL holiday .s1004_152 n
  | .s1005_053, n => timelyEL holiday .s1005_053 n && n.singleNewspaperGC
  | .s1008_052, n => timelyEL holiday .s1008_052 n
      && (n.singleNewspaperGC || n.newspapersCollectivelyGC)
  | .s1015_302, n => s1015_302a r n && timelyEL holiday .s1015_302 n

/-- EL § 4.003(a)(1): publish "not earlier than the 30th day or later than the
10th day before election day". -/
def el4003a1 (p e : Nat) : Bool :=
  notEarlierThanNthDayBefore 30 p e && notLaterThanNthDayBefore 10 p e

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.SD, "1004.152"), (.SD, "1004.172"), (.SD, "1004.304"), (.SD, "1004.151"), (.SD, "1004.052"),
   (.SD, "1004.001"), (.SD, "1005.053"), (.SD, "1005.052"), (.SD, "1005.001"),
   (.SD, "1008.052"), (.SD, "1008.051"), (.SD, "1008.001"), (.SD, "1015.302"),
   (.SD, "1015.301"), (.SD, "1015.052"), (.SD, "1015.001"), (.SD, "1.002"),
   (.GV, "311.005"), (.GV, "311.011"), (.GV, "311.014"),
   (.EL, "1.002"), (.EL, "1.006"), (.EL, "4.003")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The two phrasings -/

/-- The three day tests as arithmetic. -/
theorem atLeast_iff (n p e : Nat) :
    atLeastDaysBefore n p e = true ↔ p < e ∧ n ≤ e - p := by
  simp only [atLeastDaysBefore, Bool.and_eq_true, decide_eq_true_eq]
  exact Iff.rfl

theorem notLater_iff (n p e : Nat) :
    notLaterThanNthDayBefore n p e = true ↔ n ≤ e ∧ p ≤ e - n := by
  unfold notLaterThanNthDayBefore nthDayBefore
  by_cases h : n ≤ e <;> simp [h]

theorem notEarlier_iff (n p e : Nat) :
    notEarlierThanNthDayBefore n p e = true ↔ (n ≤ e → e - n ≤ p) := by
  unfold notEarlierThanNthDayBefore nthDayBefore
  by_cases h : n ≤ e <;> simp [h]

/-- **"Not later than the 35th day before" and "at least 35 days before" agree**
when days are counted under GV § 311.014(a), for any positive lead time. -/
theorem phrasings_agree (n p e : Nat) (hn : 1 ≤ n) :
    notLaterThanNthDayBefore n p e = atLeastDaysBefore n p e := by
  apply Bool.eq_iff_iff.mpr
  rw [notLater_iff, atLeast_iff]
  omega

/-- **On the clear-days reading they differ by exactly one day:** `n` clear days
is `n + 1` days counted under GV § 311.014(a). -/
theorem clear_is_one_more (n p e : Nat) :
    atLeastDaysBeforeClear n p e = atLeastDaysBefore (n + 1) p e := by
  unfold atLeastDaysBeforeClear atLeastDaysBefore daysFrom
  by_cases h : p < e
  · have : (n ≤ e - p - 1) ↔ (n + 1 ≤ e - p) := by omega
    simp [h, this]
  · simp [h]

/-- So §§ 1004.152 and 1015.302, the same rule in two wordings, are the same
rule under GV § 311.014(a). -/
theorem s1004_s1015_agree (r : WeekReading) (n : Notice) :
    complies r .s1004_152 n = complies r .s1015_302 n := by
  simp [complies, s1004_152a, s1015_302a, s1004_152b, s1015_302b,
    phrasings_agree 35 n.firstPub n.electionDay (by decide)]

/-- On the clear-days reading they part: a first publication exactly on the
35th day before the election (day 5 for an election on day 40) meets
§ 1004.152(b) and fails § 1015.302(b). -/
theorem s1004_s1015_differ_on_clear_days :
    ∃ n : Notice, s1004_152b n = true ∧ s1015_302bClear n = false :=
  ⟨{ electionDay := 40, firstPub := 5 }, by decide⟩

/-- The deadline computed two ways agrees: each wording is met exactly when the
(first) publication is on or before `latestFirstPub`. -/
theorem timely_iff_latest (w : Wording) (n : Notice) :
    timely w n = true ↔ ∃ d, latestFirstPub w n.electionDay = some d ∧ n.firstPub ≤ d := by
  have key : ∀ k, (notLaterThanNthDayBefore k n.firstPub n.electionDay = true ↔
      ∃ d, nthDayBefore k n.electionDay = some d ∧ n.firstPub ≤ d) := by
    intro k
    unfold notLaterThanNthDayBefore
    cases nthDayBefore k n.electionDay <;> simp
  cases w <;> simp only [timely, latestFirstPub, Wording.lead, s1004_152b, s1015_302b]
  · exact key 35
  · rw [← phrasings_agree 35 _ _ (by decide)]; exact key 35
  · rw [← phrasings_agree 30 _ _ (by decide)]; exact key 30
  · rw [← phrasings_agree 35 _ _ (by decide)]; exact key 35

/-- EL § 1.006(a) only widens the four sections: a publication on time on a
section's own words stays on time. -/
theorem timely_implies_timelyEL (holiday : Holidays) (w : Wording) (n : Notice)
    (h : timely w n = true) : timelyEL holiday w n = true := by
  obtain ⟨d, hd, hp⟩ := (timely_iff_latest w n).mp h
  have hr := LawCore.Day.le_rollPast (fun x => isWeekend x || holiday x) ⟨d⟩ 31
  simp only [Day.le_def] at hr
  simp only [timelyEL, latestFirstPubEL, hd, Option.map_some, Option.any_some,
    decide_eq_true_eq]
  exact Nat.le_trans hp hr

/-! ### 35 days and 30 days -/

/-- Every 35-day wording is met only by a notice that also meets the 30-day
timing of § 1008.052. -/
theorem thirtyfive_implies_thirty (w : Wording) (hw : w ≠ .s1008_052) (n : Notice)
    (h : timely w n = true) : timely .s1008_052 n = true := by
  cases w <;> simp only [timely, s1004_152b, s1015_302b, atLeast_iff, notLater_iff] at * <;>
    first | omega | exact absurd rfl hw

/-- The converse fails: 32 days ahead meets § 1008.052 and no other wording. -/
theorem thirty_not_thirtyfive :
    ∃ n : Notice, timely .s1008_052 n = true ∧ timely .s1004_152 n = false ∧
      timely .s1005_053 n = false ∧ timely .s1015_302 n = false :=
  ⟨{ electionDay := 50, firstPub := 18 }, by decide⟩

/-- The 30-day deadline is exactly five days later than the 35-day ones. -/
theorem latest_thirty_is_five_later (w : Wording) (hw : w.lead = 35) (e d : Nat)
    (h : latestFirstPub w e = some d) : latestFirstPub .s1008_052 e = some (d + 5) := by
  cases w <;> simp only [Wording.lead] at hw <;>
    simp only [latestFirstPub, nthDayBefore, Wording.lead] at * <;>
    (by_cases h35 : 35 ≤ e) <;> (try have h30 : 30 ≤ e := by omega) <;> simp_all <;> omega

/-- § 1008.052's "individually or collectively" is broader than the single
newspaper of § 1005.053: a notice in two papers that only together cover the
district, 40 days ahead, meets § 1008.052 and not § 1005.053. -/
theorem collective_circulation_only_in_1008 :
    ∃ n : Notice, s1008_052 n = true ∧ s1005_053 n = false :=
  ⟨{ electionDay := 50, firstPub := 10, singleNewspaperGC := false,
     newspapersCollectivelyGC := true }, by decide⟩

/-! ### The second weekly publication -/

/-- The anchored reading is the narrower. -/
theorem anchored_implies_loose (f : Nat) (s : Option Nat)
    (h : weekly .anchored f s = true) : weekly .loose f s = true := by
  cases s <;> simp_all [weekly] <;> omega

/-- **"Two consecutive weeks" has two readings.** Publications on days 12 and 13
lie in back-to-back seven-day periods (days 6–12 and 13–19), but the second is
not in the week after the week that begins with the first. -/
theorem week_readings_differ :
    weekly .loose 12 (some 13) = true ∧ weekly .anchored 12 (some 13) = false := by decide

/-- The loose reading is what it claims: two back-to-back seven-day periods,
the first holding the first publication and the next holding the second.
Needs `7 ≤ f` so the first period can start on or after day 0. -/
theorem loose_iff_two_windows (f s : Nat) (hf : 7 ≤ f) :
    weekly .loose f (some s) = true ↔ ∃ k, k ≤ f ∧ f < k + 7 ∧ k + 7 ≤ s ∧ s < k + 14 := by
  simp only [weekly, Bool.and_eq_true, decide_eq_true_eq]
  exact ⟨fun ⟨_, _⟩ => ⟨min f (s - 7), by omega, by omega, by omega, by omega⟩,
    fun ⟨_, _, _, _, _⟩ => ⟨by omega, by omega⟩⟩

/-- **Neither § 1004.152 nor § 1015.302 says the second publication must come
before the election, but on either reading it does:** at least 22 days before,
on the section's own words (`complies`, without EL § 1.006(a)). -/
theorem second_pub_before_election (r : WeekReading) (w : Wording) (hw : w.twice = true)
    (n : Notice) (h : complies r w n = true) :
    ∃ s, n.secondPub = some s ∧ s + 22 ≤ n.electionDay := by
  have ht : timely w n = true := by
    cases w <;> simp_all [complies, timely, Wording.twice]
  obtain ⟨d, hd, hp⟩ := (timely_iff_latest w n).mp ht
  have hlead : w.lead = 35 := by cases w <;> simp_all [Wording.twice, Wording.lead]
  simp only [latestFirstPub, nthDayBefore, hlead] at hd
  split at hd
  · simp only [Option.some.injEq] at hd
    have hwk : weekly r n.firstPub n.secondPub = true := by
      cases w <;> simp_all [complies, s1004_152a, s1015_302a, Wording.twice]
    cases hs : n.secondPub with
    | none => simp [hs, weekly] at hwk
    | some s =>
      refine ⟨s, rfl, ?_⟩
      rw [hs] at hwk
      cases r <;> simp [weekly] at hwk <;> omega
  · simp at hd

/-- 22 days is reached: first publication on the 35th day before an election on
day 75, second 13 days later. -/
example : complies .anchored .s1004_152 { electionDay := 75, firstPub := 40, secondPub := some 53 } = true := by
  decide

/-- One publication does not satisfy the two-week sections, however early. -/
example : complies .loose .s1015_302 { electionDay := 100, firstPub := 0 } = false := by decide

/-! ### Against the Election Code and the ordering deadline -/

/-- **No date meets both § 1005.053 and EL § 4.003(a)(1),** on the two sections'
own words, without EL § 1.006(a): 35 days ahead is earlier than the 30th day
before. This is not a defect: EL § 4.003(d) lets
other law that "prescribes the method of giving notice" supersede § 4.003, and
a hospital district board is not among the authorities § 4.003(c) keeps under
(a)(1) regardless. It shows only that one publication cannot serve both rules.
A cumulative reading would need a second publication, or another § 4.003(a)
method. -/
theorem s1005_excludes_el4003a1 (p e : Nat) :
    ¬ (atLeastDaysBefore 35 p e = true ∧ el4003a1 p e = true) := by
  rw [atLeast_iff, el4003a1, Bool.and_eq_true, notEarlier_iff, notLater_iff]
  omega

/-- § 1008.052 and EL § 4.003(a)(1) overlap on exactly one day: the 30th day
before the election. On the two sections' own words, without EL § 1.006(a),
and under the § 311.014(a) counting choice; on the clear-days
reading there is no common day (`s1008_clear_misses_el4003a1`). -/
theorem s1008_meets_el4003a1_only_on_30th_day (p e : Nat) :
    (atLeastDaysBefore 30 p e = true ∧ el4003a1 p e = true) ↔ p + 30 = e := by
  rw [atLeast_iff, el4003a1, Bool.and_eq_true, notEarlier_iff, notLater_iff]
  omega

/-- On the clear-days reading of § 1008.052 (30 clear days), no single
publication meets both it and EL § 4.003(a)(1). -/
theorem s1008_clear_misses_el4003a1 (p e : Nat) :
    ¬ (atLeastDaysBeforeClear 30 p e = true ∧ el4003a1 p e = true) := by
  rw [clear_is_one_more, atLeast_iff, el4003a1, Bool.and_eq_true, notEarlier_iff, notLater_iff]
  omega

/-- § 1004.151(d) with § 1004.152(b): an election held within 60 days of its
order and noticed 35 days ahead must be set at least 35 days after the order,
and the first publication must come within 25 days of the order. Assumes the
order is not published before it is made (`orderDay ≤ firstPub`), which the
text takes for granted but does not state. -/
theorem s1004_order_window (n : Notice) (ho : n.orderDay ≤ n.firstPub)
    (hd : s1004_151d n = true) (hb : s1004_152b n = true) :
    n.orderDay + 35 ≤ n.electionDay ∧ n.firstPub ≤ n.orderDay + 25 := by
  simp only [s1004_151d, decide_eq_true_eq] at hd
  rw [s1004_152b, notLater_iff] at hb
  omega

/-- Moving the election later never spoils a compliant notice. -/
theorem complies_later_election (r : WeekReading) (w : Wording) (n : Notice) (e : Nat)
    (h : complies r w n = true) (he : n.electionDay ≤ e) :
    complies r w { n with electionDay := e } = true := by
  cases w <;>
    simp only [complies, s1004_152a, s1004_152b, s1005_053, s1008_052, s1015_302a,
      s1015_302b, Bool.and_eq_true, Bool.or_eq_true, atLeast_iff, notLater_iff] at *
  · exact ⟨h.1, by omega⟩
  · exact ⟨by omega, h.2⟩
  · exact ⟨by omega, h.2⟩
  · exact ⟨h.1, by omega⟩

/-! ### Worked cases -/

-- Election on day 60: the 35th day before is day 25; day 26 is late.
example : timely .s1005_053 { electionDay := 60, firstPub := 25 } = true := by decide
example : timely .s1005_053 { electionDay := 60, firstPub := 26 } = false := by decide
example : latestFirstPub .s1008_052 60 = some 30 := by decide

-- The 35th day before an election on Saturday 1 May 2027 is Saturday 27 March:
-- under each 35-day wording, notice on Monday the 29th is late on the section's
-- words and timely under EL § 1.006(a); Tuesday the 30th is late either way.
#guard
  let n : Notice := { electionDay := (date 2027 5 1).n, firstPub := (date 2027 3 29).n }
  [Wording.s1004_152, .s1005_053, .s1015_302].all fun w =>
    !timely w n && timelyEL noHolidays w n
      && !timelyEL noHolidays w { n with firstPub := (date 2027 3 30).n }
#guard compliesEL noHolidays .anchored .s1005_053
  { electionDay := (date 2027 5 1).n, firstPub := (date 2027 3 29).n }
-- A holiday on that Monday moves the last day on to Tuesday.
#guard timelyEL (· == date 2027 3 29) .s1005_053
  { electionDay := (date 2027 5 1).n, firstPub := (date 2027 3 30).n }

/-! ### Questions for case law -/

namespace CaseLaw

/-- `atLeastDaysBefore`, `s1005_053`, `s1008_052`, `s1015_302b`, `timely`,
`latestFirstPubEL`, `timelyEL`, `compliesEL`,
`phrasings_agree`, `s1004_s1015_agree`, `timely_iff_latest`,
`thirtyfive_implies_thirty`, `thirty_not_thirtyfive`, `s1005_excludes_el4003a1`
and `s1008_meets_el4003a1_only_on_30th_day` depend on this. -/
def atLeastCounting : OpenQuestion where
  sections := [(.SD, "1005.053"), (.SD, "1008.052"), (.SD, "1015.302"), (.GV, "311.014")]
  question := "Does 'at least 35 days before the date' of the election (§§ 1005.053, \
    1015.302(b); 30 days in § 1008.052) count days under GV § 311.014(a), so that \
    publication on the 35th day before is enough, or does it require 35 clear days, \
    making the last day the 36th day before?"
  assumed := "Days are counted under GV § 311.014(a): publication on the 35th (or 30th) \
    day before the election is timely (`atLeastDaysBefore`, not `atLeastDaysBeforeClear`)."

def atLeastCounting_statute : StatuteAnswer atLeastCounting where
  citation := "Tex. Gov't Code § 311.014(a)"
  code := .GV
  sect := "311.014"
  words := "In computing a period of days, the first day is excluded and the last day is included."
  holding := "Publication on the 35th (or 30th) day before the election is enough. Chapter 311 applies \
    through Spec. Dist. Code § 1.002. The publication day is excluded and election day \
    included, which gives 35 (30) days. The sections do not ask for clear or full days."
  changed := false

/-- `s1005_053`, `s1008_052`, `complies` and `compliesEL` depend on this. -/
def oneTime : OpenQuestion where
  sections := [(.SD, "1005.053"), (.SD, "1008.052")]
  question := "Does 'published one time' (§§ 1005.053, 1008.052) mean exactly one \
    publication, or at least one timely publication, so that a district may also \
    publish again later (for example within the EL § 4.003(a)(1) window)?"
  assumed := "At least one publication on or before the deadline; a later extra \
    publication is neither required nor forbidden (`s1005_053` and `s1008_052` \
    ignore `secondPub`)."

theorem oneTime_settled : Settled oneTime := sorry

/-- `latestFirstPubEL`, `timelyEL` and `compliesEL` depend on this. -/
def electionWeekend : OpenQuestion where
  sections := [(.SD, "1004.152"), (.SD, "1005.053"), (.SD, "1008.052"), (.SD, "1015.302"),
    (.EL, "1.002"), (.EL, "1.006")]
  question := "When the last day for the (first) publication under § 1004.152(b), § 1005.053, \
    § 1008.052 or § 1015.302(b) is a Saturday, Sunday or legal state or national holiday, does \
    Election Code § 1.006(a) make publication on the next regular business day timely?"
  assumed := "Yes (`timelyEL`, `compliesEL`); `timely` and `complies` are the sections read alone."

def electionWeekend_statute : StatuteAnswer electionWeekend where
  citation := "Tex. Elec. Code § 1.006(a); see § 1.002"
  code := .EL
  sect := "1.006"
  words := "If the last day for performance of an act is a Saturday, Sunday, or legal state or \
    national holiday, the act is timely if performed on the next regular business day, except \
    as otherwise provided by this code."
  holding := "Yes. Publishing the notice is an act with a last day, the 35th or 30th day before the \
    election. § 1.002(a) applies the code to all general and special elections, and § 1.002(b) \
    makes it supersede a conflicting outside statute that does not expressly provide \
    otherwise, which these SD sections do not. Where the legislature wanted a different result \
    for a counted-back deadline it said so (for example § 84.007(c))."
  changed := false

end CaseLaw

end TxLaw.Rules.SD.DirectorElectionNoticeTemplate
