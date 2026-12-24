import TxLaw.Rules.Core

/-!
# Finance Code §§ 304.002, 304.003, 304.005: postjudgment interest

Written from the official text as downloaded (current through the 89th
Legislature, 2025), in three passes: the facts the sections ask about, the
text clause by clause, and what follows from it.

Modelled: the rate on a contract judgment, "the lesser of" the contract rate
and 18 percent (§ 304.002); the rate on every other money judgment, the prime
rate held between 5 and 15 percent (§ 304.003(c)), and what that rate is paid
on (§ 304.003(a)); the days on which interest accrues, from rendition to
satisfaction less a trial claimant's briefing extensions (§ 304.005); and
simple interest on those days.

Rates are in hundredths of a percent a year (`850` is 8.50 percent), money in
cents, time in whole days on any one running count.

Things the text leaves open are recorded, not settled quietly. § 304.003(c)(1)
carries no condition of its own, so read alone it overlaps (c)(2) and (c)(3)
(`c1_read_alone_gives_two_rates`); it is read here as the limb for what (2) and
(3) do not cover, which is the ordinary specific-over-general reading and a
choice, not a defect. The accrual period counts both the day of rendition and
the day of satisfaction, as § 304.005(a) names them; that too is a choice, since
Gov't Code § 311.014(a) could be read to take the first day out (see `s005_a`
and `first_day_readings_part_by_a_day`). One point that looks open is settled by
other printed text, through Finance Code § 1.002, which applies the Code
Construction Act (Gov't Code ch. 311) to every provision of the Finance Code:
court costs awarded in a contract judgment earn interest too (§ 301.002(a)(12)
and Gov't Code § 311.005(13); see `principal`). Two points are noted without a theorem:
§ 304.005(b) asks only whether the party given the extension "was a claimant
at trial", not whether the judgment is payable to that party; and §§ 304.002
and 304.003 speak of a court "of this state" where § 304.005 says "in this
state".

Not modelled: § 304.006 (interest "compounds annually"), so the amounts here
are right only until the first compounding; § 304.003(b) beyond taking the
prime rate of the computation date as a given fact (which month a judgment
falls in, and a 15th on which no rate is published); a contract that provides
for interest without specifying a rate; a variable contract rate over time
(the test of § 304.002 is applied to one rate at a time); §§ 304.001, 304.004,
304.007 (stating, publishing and noticing the rate); Gov't Code § 311.014(b)
(a last day that falls on a weekend or holiday), since days here are not tied
to a calendar; §§ 304.301–304.302, which
take delinquent-tax judgments and child-support interest out of the chapter (a
`Judgment` here is one the chapter reaches); prejudgment interest itself
(subchapters B and C). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FI.JudgmentInterest

/-! ## 1. Types -/

/-- A yearly rate in hundredths of a percent: `500` is "five percent a year".
Notation for `Nat`, so that `omega` and `decide` see plain numbers. -/
local notation "Bps" => Nat

/-- Which of the two rate sections reaches the judgment. § 304.003(a) takes
every money judgment "to which Section 304.002 does not apply", so there is no
third kind. -/
inductive Basis where
  /-- § 304.002: a judgment "on a contract that provides for interest or time
  price differential", with "the rate specified in the contract". The text
  allows "a variable rate"; this file takes one rate for the whole accrual
  period (see `owed`). -/
  | contract (specified : Bps)
  /-- § 304.003(a), (b), (c)(1): any other money judgment, with "the prime rate
  as published by the Board of Governors of the Federal Reserve System on the
  date of computation". **A choice:** the sections read never define "the date
  of computation". It is taken to be (b)'s determination "on the 15th day" of
  the month before the month of rendition, because (b) is the only place the
  section says when the rate for a judgment is worked out. The caller supplies
  the figure. -/
  | other (prime : Bps)
  deriving DecidableEq, Repr

/-- § 304.005(b): one granted "motion for extension of time to file a brief". -/
structure Extension where
  /-- Granted "for a party who was a claimant at trial". The text does not ask
  whether that party is the one the judgment is payable to. -/
  forClaimantAtTrial : Bool
  /-- The day the brief was due before the extension. -/
  due : Day
  /-- The day the brief is due after it. -/
  extendedTo : Day
  deriving DecidableEq, Repr

/-- The facts about one money judgment. -/
structure Judgment where
  /-- §§ 304.002, 304.003(a) -/
  basis : Basis
  /-- The money awarded apart from costs and prejudgment interest, in cents. -/
  award : Cents
  /-- § 304.003(a): "court costs awarded in the judgment". -/
  courtCosts : Cents := 0
  /-- § 304.003(a): "prejudgment interest, if any". -/
  prejudgmentInterest : Cents := 0
  /-- § 304.005(a): "the date the judgment is rendered". -/
  rendered : Day
  /-- § 304.005(a): "the date the judgment is satisfied". -/
  satisfied : Day
  /-- § 304.005(b): "If a case is appealed". -/
  appealed : Bool := false
  /-- § 304.005(b): extensions of time to file a brief granted in the case. -/
  extensions : List Extension := []
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

`s002_*` is a subdivision of § 304.002, `s003_*` of § 304.003, `s005_*` of
§ 304.005. -/

/-- § 304.002(1): "the rate specified in the contract, which may be a variable rate". -/
def s002_1 (specified : Bps) : Bps := specified

/-- § 304.002(2): "18 percent a year". -/
def s002_2 : Bps := 1800

/-- § 304.002: "a rate equal to the lesser of" (1) and (2). -/
def s002 (specified : Bps) : Bps := min (s002_1 specified) s002_2

/-- § 304.003(a): the judgment, "including court costs awarded in the judgment
and prejudgment interest, if any, earns postjudgment interest". -/
def s003_a (j : Judgment) : Cents := j.award + j.courtCosts + j.prejudgmentInterest

/-- § 304.003(c)(2): "the prime rate ... is less than five percent". -/
def s003_c2 (prime : Bps) : Bool := prime < 500

/-- § 304.003(c)(3): "the prime rate ... is more than 15 percent". -/
def s003_c3 (prime : Bps) : Bool := 1500 < prime

/-- § 304.003(c)(1): "the prime rate". **A choice:** the words of (1) carry no
condition; it is read as the limb for a prime rate that neither (2) nor (3)
describes, since otherwise (2) and (3) would do nothing. See
`c1_read_alone_gives_two_rates`. -/
def s003_c1 (prime : Bps) : Bool := 500 ≤ prime && prime ≤ 1500

/-- § 304.003(c): "The postjudgment interest rate is" the prime rate, "five
percent a year" under (2), or "15 percent a year" under (3). -/
def s003_c (prime : Bps) : Bps :=
  if s003_c2 prime then 500 else if s003_c3 prime then 1500 else prime

/-- Does § 304.003(c), with (1) read as in `s003_c1`, give rate `r`? -/
def s003_c_gives (prime r : Bps) : Bool :=
  (s003_c1 prime && r == prime) || (s003_c2 prime && r == 500) || (s003_c3 prime && r == 1500)

/-- The same with (c)(1) taken alone, as written, with no condition. -/
def s003_c_literal (prime r : Bps) : Bool :=
  r == prime || (s003_c2 prime && r == 500) || (s003_c3 prime && r == 1500)

/-- The postjudgment rate of a judgment: § 304.002 for a contract judgment,
§ 304.003 for any other. -/
def rate (j : Judgment) : Bps :=
  match j.basis with
  | .contract specified => s002 specified
  | .other prime => s003_c prime

/-- What earns the interest: the award, court costs awarded in the judgment,
and prejudgment interest. § 304.003(a) says so for judgments under that section.
For a contract judgment § 304.002 says only that "a money judgment ... earns"
interest, and the same sum is used, because that is the reading the
definitions support. § 301.002(a)(12) defines "money judgment" as "a judgment
for money", which covers costs the judgment awards. § 304.003(a)'s naming of
costs is no ground for leaving them out of a § 304.002 judgment: Finance Code
§ 1.002 applies Gov't Code ch. 311, and § 311.005(13) says "including" does
"not create a presumption that components not expressed are excluded". -/
def principal (j : Judgment) : Cents := s003_a j

/-- Day `d` lies in the period that starts after day `a` and runs through day `b`. -/
def inPeriod (a b d : Day) : Bool := a < d && d ≤ b

/-- § 304.005(a): interest "accrues during the period beginning on the date the
judgment is rendered and ending on the date the judgment is satisfied". Both
named days are in the period, so a judgment paid the day it is rendered earns
one day's interest.

**A choice:** Gov't Code § 311.014(a) ("In computing a period of days, the first
day is excluded and the last day is included"), which Finance Code § 1.002
applies, could be read to take the day of rendition out. It is not read so
here: § 304.005(a) itself names that day as the one the period begins on, and
§ 304.104 ends prejudgment interest "on the day preceding the date judgment is
rendered", so where prejudgment interest runs under § 304.104 a day of
rendition left out here would earn neither. See `accrualDaysFirstExcluded` and
`CaseLaw.dayOfRendition`. -/
def s005_a (j : Judgment) (d : Day) : Bool := j.rendered ≤ d && d ≤ j.satisfied

/-- § 304.005(b): "If a case is appealed and a motion for extension of time to
file a brief is granted for a party who was a claimant at trial, interest does
not accrue for the period of extension." True on a day inside such a period.
**A choice:** the text does not mark the ends of "the period of extension". It
is taken as the days after the old due date through the new one, which is
what Gov't Code § 311.014(a) gives if the period is counted from the old due
date; unlike (a), (b) names no first day. A day under two extensions is one day on which interest does not accrue,
so it is taken out once. -/
def s005_b (j : Judgment) (d : Day) : Bool :=
  j.appealed && j.extensions.any fun e => e.forClaimantAtTrial && inPeriod e.due e.extendedTo d

/-- Does interest accrue on day `d`? (a), "Except as provided by Subsection (b)". -/
def accrues (j : Judgment) (d : Day) : Bool := s005_a j d && !s005_b j d

/-- How many of the `n` days after day `first` satisfy `p`. -/
def countDays (p : Day → Bool) (first : Day) : Nat → Nat
  | 0 => 0
  | n + 1 => countDays p first n + (if p (first.plus (n + 1)) then 1 else 0)

/-- The number of days on which interest accrues: the day of rendition, then
the days after it through satisfaction. Each day is counted once, so two
extensions over the same days take those days out once. -/
def accrualDays (j : Judgment) : Nat :=
  (if accrues j j.rendered then 1 else 0)
    + countDays (fun d => !s005_b j d) j.rendered (daysBetween j.rendered j.satisfied)

/-- Simple interest on `principal` at `rate` for `days` days. **A choice:** a
year is 365 days and fractions of a cent are dropped; the sections read fix
neither. Simple interest is right only up to the first annual compounding
under § 304.006, which is not modelled. -/
def interest (principal : Cents) (rate : Bps) (days : Nat) : Cents :=
  principal * rate * days / (10_000 * 365)

/-- Postjudgment interest on a judgment, on the choices named above. It applies
one rate to every day of accrual, so for a contract judgment it assumes the
contract rate stays fixed over the period. On a variable-rate contract whose
rate changes during accrual, § 304.002 applies the lesser-of test to each rate
in turn, and this figure is not what the section gives. -/
def owed (j : Judgment) : Cents := interest (principal j) (rate j) (accrualDays j)

/-- The other reading of § 304.005(a): Gov't Code § 311.014(a) takes the day of
rendition out of the period, so only the days after it count. Not the reading
adopted; it exists to show what the choice in `s005_a` is worth. -/
def accrualDaysFirstExcluded (j : Judgment) : Nat :=
  countDays (fun d => !s005_b j d) j.rendered (daysBetween j.rendered j.satisfied)

/-- Interest on that count. -/
def owedFirstExcluded (j : Judgment) : Cents :=
  interest (principal j) (rate j) (accrualDaysFirstExcluded j)

/-! ## 3. Statements and proofs -/

/-- Every section read for this file. -/
def cites : List (Code × String) :=
  [(.FI, "304.002"), (.FI, "304.003"), (.FI, "304.005"), (.FI, "304.001"), (.FI, "304.004"),
   (.FI, "304.006"), (.FI, "304.007"), (.FI, "304.104"), (.FI, "304.301"), (.FI, "304.302"), (.FI, "301.002"),
   (.FI, "302.002"), (.FA, "157.265"), (.FI, "1.002"), (.GV, "311.002"), (.GV, "311.003"),
   (.GV, "311.005"), (.GV, "311.014")]

#guard citesExist cites

/-! ### The rate under § 304.003(c) -/

/-- The three ways (c) can come out, for the proofs below. -/
private theorem s003_c_cases (prime : Bps) :
    (prime < 500 ∧ s003_c prime = 500) ∨ (1500 < prime ∧ s003_c prime = 1500)
      ∨ (500 ≤ prime ∧ prime ≤ 1500 ∧ s003_c prime = prime) := by
  unfold s003_c s003_c2 s003_c3
  by_cases h₁ : prime < 500 <;> by_cases h₂ : 1500 < prime <;> simp [h₁, h₂] <;> omega

/-- The rate on a non-contract judgment is never below 5 percent or above 15. -/
theorem s003_c_in_band (prime : Bps) : 500 ≤ s003_c prime ∧ s003_c prime ≤ 1500 := by
  have := s003_c_cases prime
  omega

/-- (c) is the prime rate clamped to the band from 5 to 15 percent. -/
theorem s003_c_is_clamp (prime : Bps) : s003_c prime = min (max prime 500) 1500 := by
  have := s003_c_cases prime
  omega

/-- (c)(2) and (c)(3) never both apply. This needs no reading of (c)(1). -/
theorem c2_c3_never_meet (prime : Bps) : (s003_c2 prime && s003_c3 prime) = false := by
  simp [s003_c2, s003_c3]
  omega

/-- With (c)(1) read as the limb for what (2) and (3) leave, (c) gives one rate
and only one, the rate `s003_c` computes. That some limb applies is true by
construction of that reading; the content is that (2) and (3) do not meet
(`c2_c3_never_meet`) and that each limb names a single figure. -/
theorem c_gives_one_rate (prime r : Bps) : s003_c_gives prime r = true ↔ r = s003_c prime := by
  have := s003_c_cases prime
  simp [s003_c_gives, s003_c1, s003_c2, s003_c3]
  omega

/-- **Why (c)(1) needs a reading.** Its words are just "the prime rate"; the
conditions sit only in (2) and (3). Taken alone, a prime rate of 3 percent is
the rate under (1) and 5 percent is the rate under (2). Reading the specific
limbs as controlling removes the overlap, so this is a point of drafting to
record, not two answers in the law. -/
theorem c1_read_alone_gives_two_rates :
    ∃ prime : Bps, s003_c_literal prime 300 = true ∧ s003_c_literal prime 500 = true :=
  ⟨300, by decide⟩

/-- The two readings of (c)(1) part only where (2) or (3) speaks: for a prime
rate from 5 to 15 percent both give the prime rate and nothing else. -/
theorem readings_agree_inside_the_band (prime r : Bps) (h₁ : 500 ≤ prime) (h₂ : prime ≤ 1500) :
    s003_c_literal prime r = s003_c_gives prime r := by
  simp [s003_c_literal, s003_c_gives, s003_c1, s003_c2, s003_c3, h₁, h₂]

/-- A higher prime rate never means a lower postjudgment rate. -/
theorem s003_c_monotone (p q : Bps) (h : p ≤ q) : s003_c p ≤ s003_c q := by
  have := s003_c_cases p
  have := s003_c_cases q
  omega

/-! ### The rate under § 304.002 -/

/-- A contract judgment never earns more than 18 percent, nor more than the
contract says; and the contract rate governs exactly when it is 18 or less. -/
theorem s002_le (specified : Bps) : s002 specified ≤ 1800 ∧ s002 specified ≤ specified
    ∧ (s002 specified = specified ↔ specified ≤ 1800) := by
  simp only [s002, s002_1, s002_2]
  omega

/-- § 304.002 has a ceiling and no floor, so a contract judgment can sit outside
the 5-to-15 band of § 304.003: a 2 percent contract earns less than any
non-contract judgment, a 17 percent contract more. -/
theorem contract_rate_escapes_the_band (prime : Bps) :
    s002 200 < s003_c prime ∧ s003_c prime < s002 1700 := by
  have h := s003_c_in_band prime
  have h₁ : s002 200 = 200 := by decide
  have h₂ : s002 1700 = 1700 := by decide
  omega

/-- Whatever the judgment, the rate is at most 18 percent a year. -/
theorem rate_at_most_18 (j : Judgment) : rate j ≤ 1800 := by
  unfold rate
  split
  · exact (s002_le _).1
  · have := s003_c_in_band ‹Bps›
    omega

/-! ### Accrual under § 304.005 -/

/-- No more days pass a test than there are days. -/
theorem countDays_le (p : Day → Bool) (first : Day) (n : Nat) : countDays p first n ≤ n := by
  induction n with
  | zero => simp [countDays]
  | succ n ih => simp only [countDays]; split <;> omega

/-- Looking over more days never finds fewer. -/
theorem countDays_mono_days (p : Day → Bool) (first : Day) (n m : Nat) (h : n ≤ m) :
    countDays p first n ≤ countDays p first m := by
  induction m with
  | zero => simp_all
  | succ m ih =>
    cases Nat.lt_or_ge n (m + 1) with
    | inl hlt => have := ih (by omega); simp only [countDays]; omega
    | inr hge => have : n = m + 1 := by omega
                 subst this; exact Nat.le_refl _

/-- A test that passes more days counts no fewer. -/
theorem countDays_mono_test (p q : Day → Bool) (first : Day) (n : Nat) (h : ∀ d, p d = true → q d = true) :
    countDays p first n ≤ countDays q first n := by
  induction n with
  | zero => simp [countDays]
  | succ n ih =>
    simp only [countDays]
    have := h (first.plus (n + 1))
    repeat' split
    all_goals simp_all
    all_goals omega

/-- A test every day passes counts them all. -/
theorem countDays_all (p : Day → Bool) (first : Day) (n : Nat) (h : ∀ d, p d = true) :
    countDays p first n = n := by
  induction n with
  | zero => simp [countDays]
  | succ n ih => simp [countDays, h, ih]

/-- Days outside one period, counted directly: of the `n` days after `first`,
those later than `a` less those later than `b` fall inside it. -/
theorem countDays_one_gap (a b first : Day) (n : Nat) (h₁ : first ≤ a) (h₂ : a ≤ b) :
    countDays (fun d => !inPeriod a b d) first n
      + (daysBetween a (first.plus n) - daysBetween b (first.plus n)) = n := by
  simp only [Day.le_def] at h₁ h₂
  simp only [daysBetween, Day.plus]
  induction n with
  | zero => simp [countDays]; omega
  | succ n ih =>
    have hs : countDays (fun d => !inPeriod a b d) first (n + 1)
        = countDays (fun d => !inPeriod a b d) first n
          + (if a.n < first.n + n + 1 ∧ first.n + n + 1 ≤ b.n then 0 else 1) := by
      simp only [countDays, inPeriod, Day.lt_def, Day.le_def, Day.plus, ← Nat.add_assoc]
      by_cases h₃ : a.n < first.n + n + 1 <;> by_cases h₄ : first.n + n + 1 ≤ b.n <;>
        simp [h₃, h₄]
    rw [hs]
    generalize countDays (fun d => !inPeriod a b d) first n = c at ih ⊢
    split <;> omega

/-- Interest never accrues on more days than run from rendition through
satisfaction, both counted. -/
theorem accrualDays_le (j : Judgment) : accrualDays j ≤ daysBetween j.rendered j.satisfied + 1 := by
  have := countDays_le (fun d => !s005_b j d) j.rendered (daysBetween j.rendered j.satisfied)
  unfold accrualDays
  split <;> omega

/-- `accrualDays` takes the day of rendition, walks the days after it through
satisfaction and drops those (b) takes out. That is the same as counting the
days on which (a) and (b) together say interest accrues. -/
theorem accrualDays_counts_accruing_days (j : Judgment) :
    accrualDays j = (if accrues j j.rendered then 1 else 0)
      + countDays (accrues j) j.rendered (daysBetween j.rendered j.satisfied) := by
  have key : ∀ m, m ≤ daysBetween j.rendered j.satisfied →
      countDays (fun d => !s005_b j d) j.rendered m = countDays (accrues j) j.rendered m := by
    intro m
    induction m with
    | zero => intro _; rfl
    | succ m ih =>
      intro hm
      have ha : s005_a j (j.rendered.plus (m + 1)) = true := by
        simp [s005_a, Day.le_def, Day.plus, daysBetween] at hm ⊢; omega
      simp [countDays, accrues, ha, ih (by omega)]
  unfold accrualDays
  rw [key _ (Nat.le_refl _)]

/-- (b) takes nothing away unless the case is appealed and some extension went
to a party who was a claimant at trial: an extension for any other party leaves
every day from rendition through satisfaction earning interest. -/
theorem no_claimant_extension_all_days (j : Judgment) (hs : j.rendered ≤ j.satisfied)
    (h : j.appealed = false ∨ ∀ e ∈ j.extensions, e.forClaimantAtTrial = false) :
    accrualDays j = daysBetween j.rendered j.satisfied + 1 := by
  have hb : ∀ d, s005_b j d = false := by
    intro d
    cases h with
    | inl h => simp [s005_b, h]
    | inr h =>
      simp only [s005_b, Bool.and_eq_false_iff, List.any_eq_false]
      right
      intro e he
      simp [h e he]
  have ha : accrues j j.rendered = true := by
    simp only [Day.le_def] at hs
    simp [accrues, s005_a, hb, Day.le_def, hs]
  unfold accrualDays
  rw [countDays_all _ _ _ (fun d => by simp [hb]), ha]
  simp [Nat.add_comm]

/-- One claimant extension lying between rendition and satisfaction takes out
exactly its own length: counting day by day agrees with subtracting. -/
theorem one_extension_inside (j : Judgment) (e : Extension) (ha : j.appealed = true)
    (hx : j.extensions = [e]) (hc : e.forClaimantAtTrial = true) (h₁ : j.rendered ≤ e.due)
    (h₂ : e.due ≤ e.extendedTo) (h₃ : e.extendedTo ≤ j.satisfied) :
    accrualDays j = daysBetween j.rendered j.satisfied + 1 - daysBetween e.due e.extendedTo := by
  have hr : accrues j j.rendered = true := by
    simp only [Day.le_def] at h₁ h₂ h₃
    simp [accrues, s005_a, s005_b, inPeriod, ha, hx, hc, Day.le_def, Day.lt_def]
    omega
  have key := countDays_one_gap e.due e.extendedTo j.rendered (daysBetween j.rendered j.satisfied) h₁ h₂
  have hp : (fun d => !s005_b j d) = (fun d => !inPeriod e.due e.extendedTo d) := by
    funext d
    simp [s005_b, ha, hx, hc]
  unfold accrualDays
  rw [hr, hp]
  simp only [Day.le_def, daysBetween, Day.plus, ite_true] at *
  omega

/-- Paying later never means fewer days of interest, other facts held fixed. -/
theorem later_satisfaction_never_fewer_days (j : Judgment) (later : Day) (h : j.satisfied ≤ later) :
    accrualDays j ≤ accrualDays { j with satisfied := later } := by
  unfold accrualDays
  apply Nat.add_le_add
  · have : accrues j j.rendered = true → accrues { j with satisfied := later } j.rendered = true := by
      simp only [accrues, s005_a, s005_b, Bool.and_eq_true, decide_eq_true_eq]
      exact fun ⟨⟨h₁, h₂⟩, h₃⟩ => ⟨⟨h₁, Nat.le_trans h₂ h⟩, h₃⟩
    split
    · simp [this ‹_›]
    · exact Nat.zero_le _
  · exact countDays_mono_days _ _ _ _ (Nat.sub_le_sub_right h _)

/-- One more extension, for whomever, never adds a day of interest. -/
theorem extension_never_adds_days (j : Judgment) (e : Extension) :
    accrualDays { j with extensions := e :: j.extensions } ≤ accrualDays j := by
  have key : ∀ d, (!s005_b { j with extensions := e :: j.extensions } d) = true
      → (!s005_b j d) = true := by
    intro d
    simp only [s005_b, List.any_cons]
    cases j.appealed <;> cases (j.extensions.any _) <;> simp
  unfold accrualDays
  apply Nat.add_le_add
  · have : accrues { j with extensions := e :: j.extensions } j.rendered = true
        → accrues j j.rendered = true := by
      simp only [accrues, Bool.and_eq_true]
      exact fun ⟨h₁, h₂⟩ => ⟨h₁, key _ h₂⟩
    split
    · simp [this ‹_›]
    · exact Nat.zero_le _
  · exact countDays_mono_test _ _ _ _ key

/-! ### The amount -/

/-- More principal, a higher rate, or more days never means less interest. -/
theorem interest_monotone (p p' : Cents) (r r' : Bps) (n n' : Nat) (hp : p ≤ p') (hr : r ≤ r')
    (hn : n ≤ n') : interest p r n ≤ interest p' r' n' :=
  Nat.div_le_div_right (Nat.mul_le_mul (Nat.mul_le_mul hp hr) hn)

/-- A full year of accrual is the rate times the principal. -/
theorem one_year (p : Cents) (r : Bps) : interest p r 365 = p * r / 10_000 :=
  Nat.mul_div_mul_right _ _ (by decide)

/-- A full year on a non-contract judgment costs at least 5 percent of the sum
of § 304.003(a) and at most 15 percent, whatever the prime rate was. -/
theorem non_contract_year_bounds (p : Cents) (prime : Bps) :
    p * 500 / 10_000 ≤ interest p (s003_c prime) 365
      ∧ interest p (s003_c prime) 365 ≤ p * 1500 / 10_000 := by
  have h := s003_c_in_band prime
  rw [one_year]
  exact ⟨Nat.div_le_div_right (Nat.mul_le_mul_left p h.1),
    Nat.div_le_div_right (Nat.mul_le_mul_left p h.2)⟩

/-- In money: a further briefing extension never raises what is owed, and
satisfying the judgment later never lowers it. -/
theorem owed_monotone (j : Judgment) (e : Extension) (later : Day) (h : j.satisfied ≤ later) :
    owed { j with extensions := e :: j.extensions } ≤ owed j
      ∧ owed j ≤ owed { j with satisfied := later } :=
  ⟨interest_monotone _ _ _ _ _ _ (Nat.le_refl _) (Nat.le_refl _) (extension_never_adds_days j e),
   interest_monotone _ _ _ _ _ _ (Nat.le_refl _) (Nat.le_refl _)
    (later_satisfaction_never_fewer_days j later h)⟩

/-- **What the choice in `s005_a` is worth.** On $1,000,000 satisfied on the
30th day after rendition with prime at 8.5 percent, counting the day of
rendition gives 31 days; reading Gov't Code § 311.014(a) to take it out gives
30, and $232.87 less. -/
theorem first_day_readings_part_by_a_day :
    let j : Judgment := { basis := .other 850, award := 1_000_000_00, rendered := date 2026 1 1, satisfied := date 2026 1 31 }
    accrualDays j = 31 ∧ accrualDaysFirstExcluded j = 30
      ∧ owed j = 7_219_17 ∧ owed j = owedFirstExcluded j + 232_87 := by decide

/-! ### Worked cases -/

-- Prime at 3.25 percent: (c)(2), five percent. At 8.5: (c)(1). At 21.5: (c)(3), fifteen.
example : s003_c 325 = 500 ∧ s003_c 850 = 850 ∧ s003_c 2150 = 1500 := by decide
-- Prime at exactly 5 or exactly 15 percent is (c)(1), and the rate is the same either way.
example : s003_c1 500 = true ∧ s003_c 500 = 500 ∧ s003_c1 1500 = true ∧ s003_c 1500 = 1500 := by
  decide
-- A note at 24 percent earns 18 after judgment; a note at 6 percent earns 6.
example : s002 2400 = 1800 ∧ s002 600 = 600 := by decide
-- $50,000 in damages, $1,200 costs, $3,800 prejudgment interest, prime 8.5 percent,
-- paid on the 90th day after rendition: 91 days on $55,000.
example : owed { basis := .other 850, award := 50_000_00, courtCosts := 1_200_00,
                 prejudgmentInterest := 3_800_00, rendered := date 2026 1 10, satisfied := date 2026 4 10 }
    = 1_165_54 := by decide
-- The same, appealed, with a 30-day extension for the plaintiff's brief: 61 days.
example : owed { basis := .other 850, award := 50_000_00, courtCosts := 1_200_00,
                 prejudgmentInterest := 3_800_00, rendered := date 2026 1 10, satisfied := date 2026 4 10,
                 appealed := true, extensions := [⟨true, date 2026 2 9, date 2026 3 11⟩] }
    = 781_30 := by decide
-- A 30-day extension for a party who was not a claimant changes nothing.
example : accrualDays { basis := .other 850, award := 0, rendered := date 2026 1 10, satisfied := date 2026 4 10,
                        appealed := true, extensions := [⟨false, date 2026 2 9, date 2026 3 11⟩] } = 91 := by decide
-- Two claimants' extensions over the same thirty days: interest stops for thirty
-- days, not sixty, since (b) names the days on which nothing accrues.
example : accrualDays { basis := .other 850, award := 0, rendered := date 2026 1 1, satisfied := date 2026 4 1,
                        appealed := true,
                        extensions := [⟨true, date 2026 2 10, date 2026 3 12⟩, ⟨true, date 2026 2 10, date 2026 3 12⟩] } = 61 := by
  decide
-- Paid on the day of rendition: the period is that one day.
example : accrualDays { basis := .contract 1000, award := 9_000_00, rendered := date 2026 2 9, satisfied := date 2026 2 9 }
      = 1 ∧
    owed { basis := .contract 1000, award := 9_000_00, rendered := date 2026 2 9, satisfied := date 2026 2 9 }
      = 2_46 := by decide
-- The day of rendition itself is a day of the period, and the day before it is not.
#guard s005_a { basis := .other 850, award := 0, rendered := date 2026 2 9, satisfied := date 2026 3 9 } (date 2026 2 9)
#guard !s005_a { basis := .other 850, award := 0, rendered := date 2026 2 9, satisfied := date 2026 3 9 } (date 2026 2 8)
-- A satisfaction dated before rendition leaves no period.
#guard accrualDays { basis := .other 850, award := 0, rendered := date 2026 2 9, satisfied := date 2026 2 8 } == 0

namespace CaseLaw

/-- `Basis.other` and `rate`: which prime figure the caller supplies. -/
def dateOfComputation : OpenQuestion where
  sections := [(.FI, "304.003")]
  question := "Section 304.003(c)(1) uses the prime rate 'on the date of computation' without \
    defining that date. Is it the commissioner's determination on the 15th day of the month \
    before the month of rendition under § 304.003(b), or some other date?"
  assumed := "The 15th-day determination under § 304.003(b); the caller supplies that prime \
    figure (`Basis.other`, `rate`)."

/-- `s003_c1`, `s003_c`, `s003_c_gives`; see `c1_read_alone_gives_two_rates`. -/
def c1OnlyInsideBand : OpenQuestion where
  sections := [(.FI, "304.003")]
  question := "Section 304.003(c)(1) states no condition of its own, so read alone it also \
    covers a prime rate below 5 or above 15 percent, where (c)(2) or (c)(3) gives another rate. \
    Does (c)(1) apply only to a prime rate that neither (c)(2) nor (c)(3) describes?"
  assumed := "Yes, the specific limbs control: (c)(1) covers a prime rate from 5 to 15 percent \
    (`s003_c1`), so the rate is the prime rate held between 5 and 15 percent (`s003_c`)."

/-- `s005_a`, `accrualDays`, `owed`; compare `accrualDaysFirstExcluded`,
`first_day_readings_part_by_a_day`. -/
def dayOfRendition : OpenQuestion where
  sections := [(.FI, "304.005"), (.FI, "304.104"), (.GV, "311.014")]
  question := "Section 304.005(a) has postjudgment interest accrue during the period 'beginning on \
    the date the judgment is rendered'. Does interest accrue for the day of rendition itself, or \
    does Government Code § 311.014(a) exclude it as the first day of a period of days?"
  assumed := "It accrues: both the day of rendition and the day of satisfaction count (`s005_a`, \
    `accrualDays`), so the period starts where § 304.104 prejudgment interest ends."

/-- `s005_b`, `accrualDays`, `owed`. -/
def periodOfExtension : OpenQuestion where
  sections := [(.FI, "304.005")]
  question := "Section 304.005(b) says interest does not accrue 'for the period of extension' \
    but does not mark its ends, nor say how overlapping extensions combine. Which days does it \
    remove?"
  assumed := "The days after the brief's old due date through the new due date; a day covered \
    by more than one claimant extension is removed once (`s005_b`, `accrualDays`)."

/-- `interest`, `owed`, and every worked amount. -/
def dailyRateAndRounding : OpenQuestion where
  sections := [(.FI, "304.002"), (.FI, "304.003")]
  question := "Sections 304.002 and 304.003 state yearly rates but not how to compute interest \
    for part of a year or how to round. What day-count year and rounding apply?"
  assumed := "Simple interest on a 365-day year, with fractions of a cent dropped (`interest`)."

theorem dateOfComputation_settled : Settled dateOfComputation := sorry
theorem c1OnlyInsideBand_settled : Settled c1OnlyInsideBand := sorry
theorem dayOfRendition_settled : Settled dayOfRendition := sorry
theorem periodOfExtension_settled : Settled periodOfExtension := sorry
theorem dailyRateAndRounding_settled : Settled dailyRateAndRounding := sorry

end CaseLaw

end TxLaw.Rules.FI.JudgmentInterest
