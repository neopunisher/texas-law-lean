import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure art. 17.151: release because of delay

Written from the official text as downloaded (current through the 89th
Legislature, 2025, including the Sept. 1, 2025 amendment (S.B. 1610)).

**Modelled:** Sec. 1, the four periods (90, 30, 15 and 5 days) within which
the state must be ready for trial of a detained defendant, each subdivision
its own test; Sec. 2, the five kinds of defendant to whom the article does
not apply; and one neighbour, art. 17.03(b-1), which takes personal bond away
from some defendants and so leaves Sec. 1 only its second remedy. Offense
grades and their jail terms come from `TxLaw.Rules.Core` (Penal Code ch. 12).

Two of the Sec. 2 exclusions turn on the day of arrest, by the transition
clauses of the acts that added them: Sec. 2(4) reaches only a person arrested
on or after 1 September 2005 (S.B. 599, § 3), and Sec. 2(5) only a person
arrested on or after 1 September 2025 (S.B. 1610, §§ 13, 38, 43). Art.
17.03(b-1) turns on the day the personal bond is executed: it reaches only a
bond executed on or after 1 September 2017 (S.B. 1576, § 41).

**Stated as theorems, not settled quietly:**
* Sec. 1 is in the present tense ("if the state is not ready ... within"):
  whether readiness that comes after the period ends the right is a reading,
  and the two readings differ (`late_readiness_two_readings`). The Court of
  Criminal Appeals has answered it: the State must have been ready within the
  period, and later readiness does not defeat release (Jones v. State, 803
  S.W.2d 712, 717 (Tex. Crim. App. 1991); `CaseLaw.lateReadiness_ruling`).
* Sec. 2(5) and art. 17.03(b-1) look at civil commitment at different times
  (`commitment_tests_differ`).

**Followed from the words, not a gap:** Sec. 1 counts "from the commencement
of his detention", and Sec. 2(1) and 2(3) only say when the article does not
apply ("while", "during"); no words toll the count, so a defendant whose
competence returns after the period is owed release at once
(`release_owed_when_competence_returns`).

**Not modelled:** what "ready for trial" requires and who must show it; a
state that is ready and later is not; when detention on a later-added
accusation "commences" (the day counts are taken as given); the amount to which bail must be
reduced (the article gives none); which court acts (art. 17.03(b)); rearrest
after release (art. 17.09, Sec. 3); the former Sec. 3 of art. 17.151, which
S.B. 599 repealed for arrests from 1 September 2005; denial of bail altogether
under Tex. Const. art. I, §§ 11–11d, about which the article says nothing;
weekends and holidays (Gov't Code § 311.014(b)); a felony punished as a
misdemeanor (Penal Code § 12.44); a misdemeanor punishable by something other than fine
or jail. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.ReleaseBecauseOfDelay

/-! ## 1. Types -/

/-- What Sec. 1 asks about the accusation: a felony, or a misdemeanor together
with the longest jail sentence it is "punishable by" (`Term.none` if it carries
no imprisonment). -/
inductive Accusation where
  | felony
  | misdemeanor (jail : Term)
  deriving DecidableEq, Repr

/-- The accusation Sec. 1 sees for an offense of grade `g`: felony or
misdemeanor by Penal Code §§ 12.03–12.04, jail term by §§ 12.21–12.23. -/
def ofGrade (g : Grade) : Accusation :=
  if g.isFelony then .felony else .misdemeanor (maxConfinement g)

/-- Another accusation on which the defendant is also "being detained pending
trial". Sec. 2(2) -/
structure Other where
  /-- What the other accusation is; fixes its "applicable period". Sec. 2(2) -/
  accusation : Accusation
  /-- Whole days since detention on that accusation commenced. Sec. 2(2) -/
  day : Nat
  deriving DecidableEq, Repr

/-- The facts art. 17.151 asks about, for one criminal action. -/
structure Facts where
  /-- "detained in jail pending trial of an accusation against him". Sec. 1 -/
  detained : Bool := true
  /-- The day the person was arrested. Sec. 2(4) and 2(5) reach only arrests
  from the effective dates of the acts that added them (S.B. 599, § 3; S.B.
  1610, § 38). The default is an arrest to which both apply. -/
  arrestDay : Day := date 2025 9 1
  /-- The day the personal bond is, or would be, executed. Art. 17.03(b-1)
  reaches only a bond executed from 1 September 2017 (S.B. 1576, § 41). The
  default is a day it reaches. -/
  bondDay : Day := date 2025 9 1
  /-- The accusation "for which he is being detained". Sec. 1(1)–(4) -/
  accusation : Accusation
  /-- Whole days "from the commencement of his detention"; the day detention
  began is day 0. The file takes this count as given: it does not decide when
  detention on a later-added accusation "commences". Sec. 1 -/
  day : Nat
  /-- The day, counted the same way, on which the state became "ready for
  trial of the criminal action"; `none` if it has not. Sec. 1 -/
  readyOn : Option Nat := none
  /-- "serving a sentence of imprisonment for another offense", now. Sec. 2(1) -/
  servingOtherSentence : Bool := false
  /-- Other accusations on which the defendant is being detained. Sec. 2(2) -/
  others : List Other := []
  /-- "incompetent to stand trial", now. Sec. 2(3) -/
  incompetent : Bool := false
  /-- "being detained for a violation of the conditions of a previous release". Sec. 2(4) -/
  detainedForViolation : Bool := false
  /-- The condition violated was "related to the safety of a victim of the
  alleged offense or to the safety of the community". Sec. 2(4) -/
  conditionAboutSafety : Bool := false
  /-- The previous release was one "under this article". Sec. 2(4) -/
  releaseWasUnderThisArticle : Bool := false
  /-- "civilly committed as a sexually violent predator under Chapter 841,
  Health and Safety Code", now. Sec. 2(5) -/
  committedNow : Bool := false
  /-- So committed "at the time of the commission of the charged offense".
  Art. 17.03(b-1); Sec. 2(5) does not ask this. -/
  committedAtOffense : Bool := false
  /-- Days of this detention on which Sec. 2(1) or 2(3) applied and no longer
  does. Used only by `s1Tolled`, a gloss the text does not contain. -/
  excludedDays : Nat := 0
  deriving DecidableEq, Repr

/-- The two forms of release Sec. 1 names. -/
inductive Remedy where
  | personalBond | reducedBail
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Is the offense punishable by any imprisonment at all? -/
def someJail : Term → Bool
  | .none => false | .days n => 0 < n | .years n => 0 < n | .life => true

/-- "for more than 180 days". A term of one year or more is over 180 days
however the year is counted. -/
def over180 : Term → Bool
  | .none => false | .days n => 180 < n | .years n => 0 < n | .life => true

/-- Sec. 1(1): "if he is accused of a felony" — 90 days. -/
def s1_1 : Accusation → Bool
  | .felony => true | .misdemeanor _ => false

/-- Sec. 1(2): "a misdemeanor punishable by a sentence of imprisonment in jail
for more than 180 days" — 30 days. -/
def s1_2 : Accusation → Bool
  | .felony => false | .misdemeanor j => over180 j

/-- Sec. 1(3): "a misdemeanor punishable by a sentence of imprisonment for 180
days or less" — 15 days. The words require "a sentence of imprisonment", so an
offense that carries none (Class C, Penal Code § 12.23: "a fine not to exceed
$500") is not within (3); it is left to Sec. 1(4). -/
def s1_3 : Accusation → Bool
  | .felony => false | .misdemeanor j => someJail j && !over180 j

/-- Sec. 1(4): "a misdemeanor punishable by a fine only" — five days.
**A choice:** a misdemeanor that carries no jail is taken to be fine-only,
since Penal Code § 1.07(a)(31) describes a misdemeanor as punishable "by fine,
by confinement in jail, or by both". -/
def s1_4 : Accusation → Bool
  | .felony => false | .misdemeanor j => !someJail j

/-- Every period Sec. 1 gives the accusation, in the order of the subdivisions. -/
def periods (a : Accusation) : List Nat :=
  (if s1_1 a then [90] else []) ++ (if s1_2 a then [30] else [])
    ++ (if s1_3 a then [15] else []) ++ (if s1_4 a then [5] else [])

/-- The period for the accusation, in days. -/
def period (a : Accusation) : Nat :=
  if s1_1 a then 90 else if s1_2 a then 30 else if s1_3 a then 15 else 5

/-- "the state is not ready for trial ... within" `n` days "from the
commencement of his detention". **A choice:** days are counted as Gov't Code
§ 311.014(a) counts them, "the first day is excluded and the last day is
included": readiness on day `n` is in time, and the period has run only when
day `n` is over. The article itself does not say how to count. -/
def notReadyWithin (n day : Nat) (readyOn : Option Nat) : Bool :=
  n < day && (match readyOn with
    | none => true
    | some r => n < r)

/-- Sec. 1: a defendant "detained in jail pending trial" for whose action the
state was not ready within the period. **A choice:** Sec. 1 is in the present
tense ("if the state is not ready for trial ... within"), and it could also be
read as asking whether the state is unready when release is sought, once the
period has passed (`s1Now`). This file asks only whether the state was ready
by the end of the period, so a missed period stays missed, as the Court of
Criminal Appeals reads it (`CaseLaw.lateReadiness_ruling`). Every day "from the
commencement of his detention" is counted, as the words say. -/
def s1 (f : Facts) : Bool :=
  f.detained && notReadyWithin (period f.accusation) f.day f.readyOn

/-- The present-tense reading of Sec. 1, for comparison only: the period has
passed and the state is not ready now (it has not become ready on or before
today). -/
def s1Now (f : Facts) : Bool :=
  f.detained && period f.accusation < f.day && (match f.readyOn with
    | none => true
    | some r => f.day < r)

/-- Sec. 2(1): "serving a sentence of imprisonment for another offense while
the defendant is serving that sentence" -/
def s2_1 (f : Facts) : Bool := f.servingOtherSentence

/-- Has "the applicable period" for another accusation "elapsed"? **A choice:**
"the applicable period" is read as that other accusation's own Sec. 1 period,
counted from detention on it; it could instead mean the period of the
accusation now in question. The answer also depends on `Other.day`, i.e. on
when detention on the other accusation "commences", which this file does not
decide. Sec. 2(2) asks only whether the period has elapsed, not whether the
state was ready on the other accusation. -/
def periodElapsed (o : Other) : Bool := period o.accusation < o.day

/-- Sec. 2(2): "being detained pending trial of another accusation against the
defendant as to which the applicable period has not yet elapsed" -/
def s2_2 (f : Facts) : Bool := f.others.any fun o => !periodElapsed o

/-- Sec. 2(3): "incompetent to stand trial, during the period of the
defendant's incompetence" -/
def s2_3 (f : Facts) : Bool := f.incompetent

/-- Sec. 2(4): "being detained for a violation of the conditions of a previous
release related to the safety of a victim of the alleged offense or to the
safety of the community under this article". **A choice:** the closing words
"under this article" are attached to "previous release", the only thing in the
sentence that art. 17.151 provides for. Added by S.B. 599, which "applies only
to a person who is arrested on or after" 1 September 2005 (§ 3). -/
def s2_4 (f : Facts) : Bool :=
  date 2005 9 1 ≤ f.arrestDay && f.detainedForViolation && f.conditionAboutSafety
    && f.releaseWasUnderThisArticle

/-- Sec. 2(5): "civilly committed as a sexually violent predator under Chapter
841, Health and Safety Code". Added by S.B. 1610, whose changes to Chapter 17
"apply only to a person who is arrested on or after" 1 September 2025 (§ 38);
one arrested earlier "is governed by the law in effect" on the day of arrest,
which had no such exclusion. -/
def s2_5 (f : Facts) : Bool := date 2025 9 1 ≤ f.arrestDay && f.committedNow

/-- Sec. 2: "The provisions of this article do not apply to a defendant who is" -/
def s2 (f : Facts) : Bool := s2_1 f || s2_2 f || s2_3 f || s2_4 f || s2_5 f

/-- The defendant "must be released": Sec. 1 is met and Sec. 2 does not take
the defendant out of the article. -/
def owed (f : Facts) : Bool := s1 f && !s2 f

/-- Not a reading of the printed words but a gloss a court might adopt: days on
which Sec. 2(1) or 2(3) applied are not counted, so the period ends that many
days later. The article has no words for this; Sec. 1 counts "from the
commencement of his detention". Kept only to show what such a gloss would
change. -/
def s1Tolled (f : Facts) : Bool :=
  f.detained && notReadyWithin (period f.accusation + f.excludedDays) f.day f.readyOn

/-- Art. 17.03(b-1): "A magistrate may not release on personal bond a
defendant who, at the time of the commission of the charged offense, is
civilly committed as a sexually violent predator". Unlike (b-2), it has no
"Except as provided by ... 17.151". Added by S.B. 1576, whose § 41 applies
amended art. 17.03 "only to a personal bond that is executed on or after"
1 September 2017; an earlier bond "is governed by the law in effect when the
personal bond was executed", which had no (b-1). -/
def art17_03_b1 (f : Facts) : Bool := date 2017 9 1 ≤ f.bondDay && f.committedAtOffense

/-- Sec. 1: release "either on personal bond or by reducing the amount of bail
required", less what art. 17.03(b-1) forbids. (b-1) binds "a magistrate";
judges of district, county, statutory county, justice and municipal courts
are magistrates by art. 2A.151(4), (10), (11), (13), (14), so (b-1) is taken to
bind whoever orders release here. **A choice:** the two articles are read together, 17.151 being
satisfied by either form of release. -/
def remedies (f : Facts) : List Remedy :=
  if owed f then
    if art17_03_b1 f then [.reducedBail] else [.personalBond, .reducedBail]
  else []

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "17.151"), (.CR, "17.03"), (.CR, "17.09"), (.CR, "2A.151"), (.PE, "1.07"), (.PE, "12.02"),
   (.PE, "12.03"), (.PE, "12.04"), (.PE, "12.21"), (.PE, "12.22"), (.PE, "12.23"),
   (.GV, "311.002"), (.GV, "311.014"), (.HS, "841.081"), (.CN, "1.11d")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- Sec. 1(1)–(4), (3) requiring "a sentence of imprisonment" as worded, give every
accusation exactly one period: no gap and no overlap. -/
theorem exactly_one_period (a : Accusation) : periods a = [period a] := by
  cases a with
  | felony => rfl
  | misdemeanor j =>
    cases j <;> simp [periods, period, s1_1, s1_2, s1_3, s1_4, someJail, over180]
    all_goals (repeat' split) <;> simp_all <;> omega

/-- The period for each Penal Code grade: five days for Class C, 15 for
Class B, 30 for Class A, 90 for every felony. -/
theorem period_of_grade (g : Grade) :
    period (ofGrade g) =
      if g.isFelony then 90 else if g = .classA then 30 else if g = .classB then 15 else 5 := by
  cases g <;> rfl

/-- A more serious grade never has a shorter period. -/
theorem period_monotone (a b : Grade) (h : a ≤ b) :
    period (ofGrade a) ≤ period (ofGrade b) := by
  have h' : a.rank ≤ b.rank := h
  cases a <;> cases b <;> simp [Grade.rank] at h' <;> decide

/-- Where the day bands meet. A misdemeanor whose longest jail term is `n`
days has five days if `n` is 0, 15 if `n` is 1 to 180, and 30 from 181 up:
exactly 180 days (Class B, Penal Code § 12.22) is in the 15-day band. -/
theorem period_by_jail_days (n : Nat) :
    period (.misdemeanor (.days n)) = if n = 0 then 5 else if n ≤ 180 then 15 else 30 := by
  simp [period, s1_1, s1_2, s1_3, someJail, over180]
  repeat' split
  all_goals omega

/-- No one is owed release before the sixth day, and a detained defendant
for whose case the state has never been ready satisfies Sec. 1 from day 91
whatever the accusation. -/
theorem five_and_ninety (f : Facts) :
    (s1 f = true → 5 < f.day) ∧
    (f.detained = true → f.readyOn = none → 90 < f.day → s1 f = true) := by
  have hp : 5 ≤ period f.accusation ∧ period f.accusation ≤ 90 := by
    unfold period
    repeat' split
    all_goals omega
  constructor
  · intro h
    simp [s1, notReadyWithin] at h
    omega
  · intro hd hr hday
    simp [s1, notReadyWithin, hd, hr]
    omega

/-- In this model, where readiness is a single day that is never withdrawn,
readiness on or before the last day of the period means Sec. 1 is not met on
any later day either. -/
theorem timely_readiness_defeats_s1 (f : Facts) (r : Nat) (hr : f.readyOn = some r)
    (h : r ≤ period f.accusation) : s1 f = false := by
  simp [s1, notReadyWithin, hr]
  omega

/-- Under the reading chosen in `s1`, once Sec. 1 is met it stays met as days
pass, and readiness that comes after the period does not undo it. -/
theorem s1_persists (f : Facts) (k : Nat) (h : s1 f = true) :
    s1 { f with day := f.day + k } = true := by
  simp [s1, notReadyWithin] at *
  refine ⟨h.1, ?_, h.2.2⟩
  omega

/-- Sec. 2(2) is temporary: another accusation stops shutting the article out
once 90 days of detention on it have run, whatever that accusation is. -/
theorem s2_2_lapses (o : Other) (h : 90 < o.day) : periodElapsed o = true := by
  have hp : period o.accusation ≤ 90 := by
    unfold period
    repeat' split
    all_goals omega
  simp [periodElapsed]
  omega

/-- The two readings of the present-tense "is not ready" (see `s1`) differ.
A felony defendant detained 200 days, the state ready on day 100: the state
missed the 90 days, so under `s1` release is owed; but the state is ready now,
so under `s1Now` it is not. -/
theorem late_readiness_two_readings :
    ∃ f : Facts, s1 f = true ∧ s1Now f = false :=
  ⟨{ accusation := .felony, day := 200, readyOn := some 100 }, by decide⟩

/-- Rests on a choice the file does not make: **if** detention on another
accusation is counted from the day that accusation is added (rather than from
the start of the defendant's continuous jailing), then for the first five days
of it any accusation, of any grade, takes the defendant out of the article,
whatever the delay on the first action. Every Sec. 1 period is at least five
days. -/
theorem fresh_accusation_suspends (f : Facts) (o : Other) (h : o.day ≤ 5) :
    owed { f with others := o :: f.others } = false := by
  have hp : 5 ≤ period o.accusation := by
    unfold period
    repeat' split
    all_goals omega
  have he : periodElapsed o = false := by
    simp [periodElapsed]
    omega
  simp [owed, s2, s2_2, he]

/-- Followed from the words: Sec. 1 counts "from the commencement of his
detention", and Sec. 2(3) excludes the defendant only "during the period of
the defendant's incompetence". A felony defendant incompetent from day 1 to day
119, competent on day 120, the state never ready, is not owed release on day
119 but is owed it on day 120. A court that tolled the days of incompetence
(`s1Tolled`, not in the text) would count only one day of the period. -/
theorem release_owed_when_competence_returns :
    owed { accusation := .felony, day := 119, incompetent := true } = false ∧
    owed { accusation := .felony, day := 120 } = true ∧
    s1Tolled { accusation := .felony, day := 120, excludedDays := 119 } = false := by
  decide

/-- **Sec. 2(5) and art. 17.03(b-1) test commitment at different times.**
Committed when the offense was committed but not now: the article applies,
and only reduced bail is left. Committed now but not then: the article does
not apply at all (to a person arrested from 1 September 2025), though (b-1)
alone would not have barred personal bond. -/
theorem commitment_tests_differ :
    (∃ f : Facts, owed f = true ∧ remedies f = [.reducedBail]) ∧
    (∃ f : Facts, s1 f = true ∧ art17_03_b1 f = false ∧ owed f = false) :=
  ⟨⟨{ accusation := .felony, day := 91, committedAtOffense := true }, by decide⟩,
   ⟨{ accusation := .felony, day := 91, committedNow := true }, by decide⟩⟩

/-- Art. 17.03(b-1) never leaves Sec. 1 without a remedy: the list of
remedies is empty exactly when release is not owed. -/
theorem remedies_empty_iff (f : Facts) : remedies f = [] ↔ owed f = false := by
  unfold remedies
  split <;> rename_i h
  · simp [h]; split <;> simp
  · simp_all

/-! ### Worked cases -/

-- Felony, state never ready: nothing on day 90, release owed on day 91.
example : owed { accusation := .felony, day := 90 } = false := by decide
example : owed { accusation := .felony, day := 91 } = true := by decide
-- State ready on day 90 is in time; ready on day 91 is not, even looking back from day 200.
example : owed { accusation := .felony, day := 200, readyOn := some 90 } = false := by decide
example : owed { accusation := .felony, day := 200, readyOn := some 91 } = true := by decide
-- Class B (180 days) on day 16; Class A (one year) must wait for day 31.
example : owed { accusation := ofGrade .classB, day := 16 } = true := by decide
example : owed { accusation := ofGrade .classA, day := 16 } = false := by decide
example : owed { accusation := ofGrade .classA, day := 31 } = true := by decide
-- Class C, fine only: day 6.
example : owed { accusation := ofGrade .classC, day := 6 } = true := by decide
-- Each Sec. 2 exclusion defeats the right however long the delay: 400 days, state never ready.
example : owed { accusation := .felony, day := 400, servingOtherSentence := true } = false := by
  decide
example : owed { accusation := .felony, day := 400, incompetent := true } = false := by decide
example : owed { accusation := .felony, day := 400, committedNow := true } = false := by decide
-- S.B. 1610 § 38: arrested 10 August 2025 and held 500 days, Sec. 2(5) does not apply.
example : owed
    { accusation := .felony, day := 500, arrestDay := date 2025 8 10, committedNow := true }
      = true := by decide
example : owed
    { accusation := .felony, day := 400, arrestDay := date 2025 8 31, committedNow := true }
      = true := by decide
-- S.B. 599 § 3: nor does Sec. 2(4) reach a person arrested before 1 September 2005.
example : owed
    { accusation := .felony, day := 400, arrestDay := date 2005 8 31,
      detainedForViolation := true, conditionAboutSafety := true,
      releaseWasUnderThisArticle := true } = true := by decide
example : owed
    { accusation := .felony, day := 400, arrestDay := date 2005 9 1,
      detainedForViolation := true, conditionAboutSafety := true,
      releaseWasUnderThisArticle := true } = false := by decide
example : owed
    { accusation := .felony, day := 400, detainedForViolation := true,
      conditionAboutSafety := true, releaseWasUnderThisArticle := true } = false := by decide
-- S.B. 1576 § 41: (b-1) does not reach a personal bond executed before 1 September 2017.
example : remedies
    { accusation := .felony, day := 400, arrestDay := date 2016 1 1, bondDay := date 2017 8 31,
      committedAtOffense := true } = [.personalBond, .reducedBail] := by decide
example : remedies
    { accusation := .felony, day := 400, arrestDay := date 2016 1 1, bondDay := date 2017 9 1,
      committedAtOffense := true } = [.reducedBail] := by decide
-- Sec. 2(2): also held 10 days on a second felony; excluded until that period too has run.
example : owed
    { accusation := .felony, day := 400, others := [{ accusation := .felony, day := 10 }] }
      = false := by decide
example : owed
    { accusation := .felony, day := 400, others := [{ accusation := .felony, day := 91 }] }
      = true := by decide
-- Sec. 2(4) as read here: a safety condition of a bond not given under this article
-- does not exclude.
example : owed
    { accusation := .felony, day := 400, detainedForViolation := true,
      conditionAboutSafety := true } = true := by decide

namespace CaseLaw

/-- `notReadyWithin`, `s1`, `owed` and the worked cases on days 90/91 depend on this. -/
def howDaysCount : OpenQuestion where
  sections := [(.CR, "17.151"), (.GV, "311.014")]
  question := "Art. 17.151 Sec. 1 does not say how its days are counted. Is the period \
    counted as Gov't Code § 311.014(a) counts (first day excluded, last day included), so \
    that readiness on the last day (e.g. day 90 for a felony) is in time?"
  assumed := "Yes: readiness on day n is in time and the period has run only after day n \
    (`notReadyWithin`)."

/-- `s1`, `owed`, `s1_persists` and `late_readiness_two_readings` depend on this. -/
def lateReadiness : OpenQuestion where
  sections := [(.CR, "17.151")]
  question := "Sec. 1 says the defendant must be released \"if the state is not ready for \
    trial ... within\" the period. If the state was not ready by the end of the period but \
    becomes ready before release is sought, is release still owed?"
  assumed := "Yes: Sec. 1 asks only whether the state was ready by the end of the period, \
    so a missed period stays missed (`s1`), not whether it is unready now (`s1Now`)."

/-- `s1_4`, `period` and `exactly_one_period` depend on this. -/
def noJailIsFineOnly : OpenQuestion where
  sections := [(.CR, "17.151"), (.PE, "1.07")]
  question := "Is a misdemeanor that carries no sentence of imprisonment \"punishable by a \
    fine only\" under Sec. 1(4), so that its period is five days?"
  assumed := "Yes: any misdemeanor with no jail term falls in Sec. 1(4) (`s1_4`), Penal Code \
    § 1.07(a)(31) describing misdemeanors as punishable by fine, jail, or both."

/-- `periodElapsed`, `s2_2` and `fresh_accusation_suspends` depend on this. -/
def applicablePeriod : OpenQuestion where
  sections := [(.CR, "17.151")]
  question := "In Sec. 2(2), is \"the applicable period\" for another accusation that \
    accusation's own Sec. 1 period counted from detention on it, or the period of the \
    accusation on which release is sought?"
  assumed := "The other accusation's own Sec. 1 period, counted from detention on that \
    accusation (`periodElapsed`)."

/-- `s2_4` and the Sec. 2(4) worked cases depend on this. -/
def underThisArticle : OpenQuestion where
  sections := [(.CR, "17.151")]
  question := "In Sec. 2(4), do the closing words \"under this article\" modify \
    \"previous release\", so that only violations of conditions of a release granted under \
    art. 17.151 exclude the defendant?"
  assumed := "Yes: \"under this article\" attaches to \"previous release\" (`s2_4` requires \
    `releaseWasUnderThisArticle`)."

/-- `remedies` and `remedies_empty_iff` depend on this. -/
def personalBondBar : OpenQuestion where
  sections := [(.CR, "17.151"), (.CR, "17.03"), (.CR, "2A.151")]
  question := "Does art. 17.03(b-1) (no personal bond for a defendant civilly committed as a \
    sexually violent predator when the offense was committed) limit release under art. \
    17.151 Sec. 1, which says the defendant \"must be released either on personal bond or by \
    reducing the amount of bail\"?"
  assumed := "Yes: the two are read together, (b-1) binding the judge as a magistrate, so \
    such a defendant is owed only reduced bail (`remedies`)."

/-- `s1`, `owed` and `release_owed_when_competence_returns` depend on this. -/
def noTolling : OpenQuestion where
  sections := [(.CR, "17.151")]
  question := "Do days on which Sec. 2(1) (serving another sentence) or Sec. 2(3) \
    (incompetence) applied still count toward the Sec. 1 period \"from the commencement of \
    his detention\", or is the period tolled during them?"
  assumed := "They count; nothing is tolled (`s1`), the tolled gloss `s1Tolled` being kept \
    only for comparison."

def howDaysCount_statute : StatuteAnswer howDaysCount where
  citation := "Tex. Gov't Code § 311.014(a)"
  code := .GV
  sect := "311.014"
  words := "In computing a period of days, the first day is excluded and the last day is included."
  holding := "Yes. Art. 17.151 states periods of days and gives no counting rule of its own, so Gov't \
    Code § 311.014(a) applies (§ 311.002(2)): readiness on day n is in time. Whether § \
    311.014(b) moves a last day that falls on a weekend or holiday is not decided here."
  changed := false

def lateReadiness_ruling : Ruling lateReadiness where
  citation := "Jones v. State, 803 S.W.2d 712, 717 (Tex. Crim. App. 1991)"
  opinion := 1718219
  court := .highest
  words := "The State may accomplish this either by announcing within the allotted time that \
    it is ready, or by announcing retrospectively that it had been ready within the allotted \
    time ... It is not enough that the State appear in open court after the running of the \
    applicable period and declare itself at that time ready for trial ... this announcement, \
    in isolation, does not exclude the possibility that the State did not become ready until \
    some time anterior to April 10, 1989, but after the lapse of the 90 day period required \
    by Article 17.151, Sec. 1(1), supra."
  holding := "Yes. Sec. 1 asks whether the State was ready within the period: the State must \
    show readiness within the allotted time (announced then, or retrospectively shown to have \
    existed then); a declaration of readiness after the period has run is not enough, and \
    readiness that came only after the period does not count. Holding the State not timely \
    ready, the Court held the defendant entitled to release and remanded. \
    Kernahan v. State, 657 S.W.2d 433, 434 (Tex. Crim. App. 1983) (indictment returned on day \
    94: the State 'was not ready under Article 17.151') is to the same effect."
  changed := false
  currency := "Amended since 1991 by Acts 2005, S.B. 599 (eff. Sept. 1, 2005; Sec. 2 \
    exclusions, Sec. 3 repealed) and Acts 2025, S.B. 1610 (eff. Sept. 1, 2025; Sec. 2). \
    Neither changed the Sec. 1 words Jones read: the current text still says the defendant \
    must be released 'if the state is not ready for trial of the criminal action for which \
    he is being detained within ... 90 days from the commencement of his detention', so the \
    answer still applies."

def noJailIsFineOnly_statute : StatuteAnswer noJailIsFineOnly where
  citation := "Tex. Code Crim. Proc. art. 17.151, § 1(4); Tex. Penal Code § 1.07(a)(31)"
  code := .CR
  sect := "17.151"
  words := "five days from the commencement of his detention if he is accused of a misdemeanor \
    punishable by a fine only."
  holding := "Yes, for a misdemeanor whose punishment is a fine with no confinement. Subdivisions (1) to \
    (3) each require a felony or a misdemeanor punishable by imprisonment, leaving subdivision \
    (4). A misdemeanor designated by law with some punishment other than fine or confinement \
    is not decided."
  changed := false

def applicablePeriod_statute : StatuteAnswer applicablePeriod where
  citation := "Tex. Code Crim. Proc. art. 17.151, §§ 1, 2(2)"
  code := .CR
  sect := "17.151"
  words := "being detained pending trial of another accusation against the defendant as to which the \
    applicable period has not yet elapsed"
  holding := "The other accusation's own period. 'As to which' ties the applicable period to that other \
    accusation, and § 1 fixes each accusation's period by its grade, running from the \
    detention on it."
  changed := false

theorem underThisArticle_settled : Settled underThisArticle := sorry
theorem personalBondBar_settled : Settled personalBondBar := sorry
theorem noTolling_settled : Settled noTolling := sorry

end CaseLaw

end TxLaw.Rules.CR.ReleaseBecauseOfDelay
