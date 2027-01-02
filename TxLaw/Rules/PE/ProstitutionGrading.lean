import TxLaw.Rules.Core

/-!
# Penal Code §§ 43.02 and 43.021: grading prostitution and solicitation of prostitution

From the official text, current through 2025 (§ 43.021 carries a 2025 amendment).

**Modelled.** § 43.02(c): the prior-conviction ladder for prostitution (Class B;
Class A with one or two priors; state jail felony with three or more).
§ 43.02(d): the trafficking / compelled-prostitution defense, as a yes-or-no
fact. § 43.02(e) and § 43.021(c): what counts as "previously convicted"
(deferred adjudication on a plea counts) and the rule that a conviction is used
here or under Subchapter D, Chapter 12, not both. § 43.021(b): state jail
felony; third degree with a prior; second degree if the other person is under
18, represented as under 18, or believed to be (each an age, tested against
18). § 43.021(b-1): one step up for
a school, school function or UIL event zone. "School" and "premises" come from
§ 43.01(1-f), (2-a).

**Stated as theorems, not settled quietly.** (b)(1) and (b)(2) of § 43.021 both
apply to one set of facts (`b_gives_two_grades`); the file takes the higher.

**Not modelled.** Whether an offense was committed (§§ 43.02(a), 43.021(a)); the
meaning of § 20A.02 and § 43.05 behind the (d) defense; what Subchapter D,
Chapter 12 does with a conviction the State uses under it (§§ 12.42, 12.425,
12.43); § 12.35(c); the order in
time of the prior convictions, which this file takes as given (every prior in
the list precedes the offense on trial). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.ProstitutionGrading

/-! ## 1. Types -/

/-- The section a prior conviction was under. -/
inductive PriorOffense where
  /-- § 43.02(a), prostitution: a conviction "under Subsection (a)". The text
  draws no line by date, so none is drawn here. -/ | prostitution
  /-- § 43.021(a), solicitation of prostitution. -/ | solicitation
  /-- § 43.02(b) "as that law existed before September 1, 2021". § 43.021(b)(1), (c) -/
  | formerB
  /-- Anything else. -/ | other
  deriving DecidableEq, Repr

/-- How a prior case ended. § 43.02(e), § 43.021(c). -/
inductive Disposition where
  /-- "adjudged guilty of the offense" -/ | adjudgedGuilty
  /-- "entered a plea of guilty or nolo contendere in return for a grant of deferred adjudication" -/
  | deferredOnPlea
  /-- Acquittal, dismissal, a pending case: not a conviction under (e) or (c). -/ | notConvicted
  deriving DecidableEq, Repr

/-- One earlier case. Invariant the file assumes but does not check: it was
decided before the offense on trial ("previously"). -/
structure Prior where
  /-- The section the case was under. -/
  offense : PriorOffense
  /-- § 43.02(e), § 43.021(c): how it ended. -/
  disposition : Disposition := .adjudgedGuilty
  /-- § 43.02(e), § 43.021(c): "regardless of whether the sentence ... was ever imposed". -/
  sentenceImposed : Bool := true
  /-- § 43.02(e), § 43.021(c): "or whether the sentence was probated and the
  defendant was subsequently discharged from community supervision". -/
  discharged : Bool := false
  /-- § 43.02(e), § 43.021(c): the State uses this conviction for enhancement
  under Subchapter D, Chapter 12, so it may not also be used here. -/
  usedUnderCh12D : Bool := false
  deriving DecidableEq, Repr

/-- What § 43.021 asks about the offense on trial. -/
structure Solicitation where
  /-- Earlier cases. (b)(1), (c) -/
  priors : List Prior := []
  /-- (b)(2)(A): the age in completed years, "at the time of the offense", of
  "the person with respect to whom the actor offers or agrees to engage in sexual
  conduct"; `none` if it is not shown. -/
  otherAge : Option Nat := none
  /-- (b)(2)(B): the age that person was "represented to the actor as being";
  `none` if no age was represented. -/
  representedAge : Option Nat := none
  /-- (b)(2)(C): the age that person was "believed by the actor to be"; `none`
  if no belief about the age is shown. A belief only that the person was a
  minor, with no number, is a belief in some age under 18. -/
  believedAge : Option Nat := none
  /-- (b-1)(1): distance in feet shown on the trial from the premises of a
  school (0 = on the premises); `none` if none was shown. -/
  feetFromSchool : Option Nat := none
  /-- (b-1)(2)(A): the same, from premises where an official school function was taking place. -/
  feetFromSchoolFunction : Option Nat := none
  /-- (b-1)(2)(B): the same, from premises where a UIL-sponsored or sanctioned event was taking place. -/
  feetFromUILEvent : Option Nat := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 43.02(e), § 43.021(c), second sentence: "previously convicted ... if the
defendant was adjudged guilty of the offense or entered a plea of guilty or
nolo contendere in return for a grant of deferred adjudication, regardless of"
sentence or discharge. -/
def previouslyConvicted (p : Prior) : Bool :=
  match p.disposition with
  | .adjudgedGuilty | .deferredOnPlea => true
  | .notConvicted => false

/-- § 43.02(c): "an offense under Subsection (a)". -/
def underA02 : PriorOffense → Bool
  | .prostitution => true
  | _ => false

/-- § 43.021(b)(1): "an offense under Subsection (a) or under Section 43.02(b),
as that law existed before September 1, 2021". -/
def underA021 : PriorOffense → Bool
  | .solicitation | .formerB => true
  | _ => false

/-- § 43.02(e), first sentence: "may be used for purposes of enhancement under
this section or ... Subchapter D, Chapter 12, but not under both". The bar
works within one prosecution: a prior the State uses there under Chapter 12 is
not counted here (`usedUnderCh12D`). § 12.46 speaks to "the subsequent use" of
a conviction in a later prosecution, so the two do not meet. -/
def counts02 (p : Prior) : Bool :=
  previouslyConvicted p && underA02 p.offense && !p.usedUnderCh12D

/-- § 43.021(c): the same rule for solicitation. -/
def counts021 (p : Prior) : Bool :=
  previouslyConvicted p && underA021 p.offense && !p.usedUnderCh12D

/-- Number of priors that count under § 43.02(c). -/
def priors02 (ps : List Prior) : Nat := ps.countP counts02

/-- § 43.02(c)(1): "previously been convicted one or two times". -/
def c1 (n : Nat) : Bool := 1 ≤ n && n ≤ 2

/-- § 43.02(c)(2): "previously been convicted three or more times". -/
def c2 (n : Nat) : Bool := 3 ≤ n

/-- § 43.02(c): "a Class B misdemeanor, except that" (c)(1) and (c)(2). -/
def grade02N (n : Nat) : Grade :=
  if c2 n then .stateJail else if c1 n then .classA else .classB

/-- § 43.02(c) applied to the record. -/
def grade02 (ps : List Prior) : Grade := grade02N (priors02 ps)

/-- § 43.02(d): a defense if "the actor engaged in the conduct ... because the
actor was the victim of conduct that constitutes an offense under Section 20A.02
or 43.05". `none` means no conviction: the defense bars it. -/
def d (victimOf20A02or43_05 : Bool) (ps : List Prior) : Option Grade :=
  if victimOf20A02or43_05 then none else some (grade02 ps)

/-- § 43.021(b)(1): "previously been convicted of an offense under Subsection
(a) or under Section 43.02(b), as that law existed before September 1, 2021". -/
def b1 (s : Solicitation) : Bool := 1 ≤ s.priors.countP counts021

/-- § 43.021(b)(2)(A): "younger than 18 years of age, regardless of whether the actor knows". -/
def b2A (s : Solicitation) : Bool := s.otherAge.any (· < 18)

/-- § 43.021(b)(2)(B): "represented to the actor as being younger than 18". -/
def b2B (s : Solicitation) : Bool := s.representedAge.any (· < 18)

/-- § 43.021(b)(2)(C): "believed by the actor to be younger than 18". -/
def b2C (s : Solicitation) : Bool := s.believedAge.any (· < 18)

/-- § 43.021(b)(2): any of (A)–(C). -/
def b2 (s : Solicitation) : Bool := b2A s || b2B s || b2C s

/-- § 43.021(b): "a state jail felony, except that" (b)(1) third degree, (b)(2)
second degree. **A choice:** when both apply (`b_gives_two_grades`) this takes
the higher, the reading under which (b)(2) still has effect for a repeat actor. -/
def grade021 (s : Solicitation) : Grade :=
  if b2 s then .second else if b1 s then .third else .stateJail

/-- "on the premises of or within 1,000 feet of the premises". "Within" is read
as inclusive (`≤ 1_000`); distances are in whole feet. -/
def within1000 : Option Nat → Bool
  | some n => n ≤ 1_000
  | none => false

/-- § 43.021(b-1)(1): "on the premises of or within 1,000 feet of the premises of a school". -/
def bb1_1 (s : Solicitation) : Bool := within1000 s.feetFromSchool

/-- § 43.021(b-1)(2)(A): near premises where "an official school function was taking place". -/
def bb1_2A (s : Solicitation) : Bool := within1000 s.feetFromSchoolFunction

/-- § 43.021(b-1)(2)(B): near premises where "an event sponsored or sanctioned by
the University Interscholastic League was taking place". -/
def bb1_2B (s : Solicitation) : Bool := within1000 s.feetFromUILEvent

/-- § 43.021(b-1): any location it lists. -/
def bb1 (s : Solicitation) : Bool := bb1_1 s || bb1_2A s || bb1_2B s

/-- § 43.021(b-1): the punishment "is increased to the punishment prescribed for
the next highest category of offense". -/
def punished021 (s : Solicitation) : Grade :=
  if bb1 s then Grade.next (grade021 s) else grade021 s

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "43.02"), (.PE, "43.021"), (.PE, "43.01"), (.PE, "43.05"), (.PE, "20A.02"),
   (.PE, "12.41"), (.PE, "12.42"), (.PE, "12.425"), (.PE, "12.43"), (.PE, "12.46"),
   (.HS, "481.134")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### § 43.02: the ladder -/

/-- The bands of § 43.02(c) partition the prior count: none, one or two, three
or more, each with its own grade. -/
theorem ladder02_partition (n : Nat) :
    (n = 0 ∧ grade02N n = .classB) ∨ ((n = 1 ∨ n = 2) ∧ grade02N n = .classA)
      ∨ (3 ≤ n ∧ grade02N n = .stateJail) := by
  unfold grade02N c1 c2
  by_cases h3 : 3 ≤ n
  · simp [h3]
  · by_cases h1 : 1 ≤ n
    · have : n ≤ 2 := by omega
      simp [h3, h1, this]
      omega
    · simp [h3, h1]
      omega

/-- (c)(1) and (c)(2) never both apply. -/
theorem c1_c2_disjoint (n : Nat) : (c1 n && c2 n) = false := by
  simp only [c1, c2, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  by_cases h : 3 ≤ n
  · left; simp; omega
  · right; exact h

/-- More counted priors never mean a lower grade. -/
theorem grade02N_monotone (m n : Nat) (h : m ≤ n) : grade02N m ≤ grade02N n := by
  show (grade02N m).rank ≤ (grade02N n).rank
  unfold grade02N c1 c2
  repeat' split
  all_goals simp_all [Grade.rank]
  all_goals omega

/-- Adding a prior to the record never lowers the § 43.02 grade. -/
theorem grade02_monotone_in_priors (p : Prior) (ps : List Prior) :
    grade02 ps ≤ grade02 (p :: ps) := by
  apply grade02N_monotone
  simp only [priors02, List.countP_cons]
  omega

/-- Prostitution is never graded above a state jail felony. -/
theorem grade02_at_most_stateJail (ps : List Prior) : grade02 ps ≤ .stateJail := by
  show (grade02N _).rank ≤ 3
  unfold grade02N
  repeat' split
  all_goals simp [Grade.rank]

/-- § 43.02(e): a deferred adjudication on a plea counts exactly as a
judgment of guilt does, under both sections. -/
theorem deferred_counts_as_prior (p : Prior) :
    counts02 { p with disposition := .deferredOnPlea }
      = counts02 { p with disposition := .adjudgedGuilty } ∧
    counts021 { p with disposition := .deferredOnPlea }
      = counts021 { p with disposition := .adjudgedGuilty } := by
  simp [counts02, counts021, previouslyConvicted]

/-- Two deferred adjudications, sentence never imposed and supervision
discharged: Class A under (c)(1). -/
example : grade02
    [{ offense := .prostitution, disposition := .deferredOnPlea, sentenceImposed := false,
       discharged := true },
     { offense := .prostitution, disposition := .deferredOnPlea, sentenceImposed := false,
       discharged := true }] = .classA := by decide

/-- Three priors, one held back for Chapter 12: two count here, so Class A,
not a state jail felony. "Not under both". -/
example : grade02
    [{ offense := .prostitution }, { offense := .prostitution },
     { offense := .prostitution, usedUnderCh12D := true }] = .classA := by decide

/-- § 43.02(e), § 43.021(c): a prior counts "regardless of whether the sentence
... was ever imposed or whether the sentence was probated and the defendant was
subsequently discharged". -/
theorem sentence_and_discharge_irrelevant (p : Prior) (i dis : Bool) :
    counts02 { p with sentenceImposed := i, discharged := dis } = counts02 p ∧
    counts021 { p with sentenceImposed := i, discharged := dis } = counts021 p := by
  simp [counts02, counts021, previouslyConvicted]

/-- § 43.02(d): with the defense made out there is no conviction to grade. -/
example : d true [{ offense := .prostitution }] = none := by decide

/-! ### § 43.021 -/

/-- **(b)(1) and (b)(2) both apply to one set of facts.** A repeat actor who
solicits a 16-year-old is third degree under (b)(1) and second degree under
(b)(2); (b) does not say which governs. `grade021` takes the higher. -/
theorem b_gives_two_grades :
    ∃ s : Solicitation, b1 s = true ∧ b2 s = true ∧ grade021 s = .second :=
  ⟨{ priors := [{ offense := .solicitation }], otherAge := some 16 }, by decide⟩

/-- The (b) grades run from state jail to second degree. -/
theorem grade021_range (s : Solicitation) :
    Grade.stateJail ≤ grade021 s ∧ grade021 s ≤ .second := by
  unfold grade021
  repeat' split
  all_goals decide

/-- (b-1) raises the grade exactly one step, and never past first degree. -/
theorem bump_is_one_step (s : Solicitation) (h : bb1 s = true) :
    (punished021 s).rank = (grade021 s).rank + 1 ∧ punished021 s ≤ .first := by
  have hr := grade021_range s
  simp only [punished021, h, ite_true]
  revert hr
  generalize grade021 s = g
  intro hr
  obtain ⟨h1, h2⟩ := hr
  have h1' : 3 ≤ g.rank := h1
  have h2' : g.rank ≤ 5 := h2
  constructor
  · cases g <;> simp_all [Grade.next, Grade.rank]
  · cases g <;> simp_all [Grade.next, Grade.rank] <;> decide

/-- Solicitation of a minor in a school zone stays a second-degree offense but
is punished as a first-degree felony, with life as the top of the range. -/
theorem school_zone_reaches_first :
    ∃ s : Solicitation, grade021 s = .second ∧ punished021 s = .first
      ∧ maxConfinement (punished021 s) = .life :=
  ⟨{ believedAge := some 16, feetFromSchool := some 900 }, by decide⟩

/-- Adding a prior never lowers the § 43.021 grade, with or without (b-1). -/
theorem punished021_monotone_in_priors (s : Solicitation) (p : Prior) :
    punished021 s ≤ punished021 { s with priors := p :: s.priors } := by
  show (punished021 _).rank ≤ (punished021 _).rank
  have hb : b1 s = true → b1 { s with priors := p :: s.priors } = true := by
    simp only [b1, List.countP_cons, decide_eq_true_eq]
    omega
  have h2 : b2 { s with priors := p :: s.priors } = b2 s := rfl
  have hz : bb1 { s with priors := p :: s.priors } = bb1 s := rfl
  simp only [punished021, grade021, hz, h2]
  revert hb
  cases b1 s <;> cases b1 { s with priors := p :: s.priors } <;> cases b2 s <;> cases bb1 s <;>
    simp [Grade.next, Grade.rank]

/-- The ladders do not cross: a prior for prostitution does not raise a
solicitation, and a prior for solicitation does not raise a prostitution. -/
theorem priors_do_not_cross :
    grade021 { priors := [{ offense := .prostitution }] } = .stateJail ∧
    grade02 [{ offense := .solicitation }, { offense := .formerB }] = .classB := by
  decide

/-- A prior under the former § 43.02(b), on deferred adjudication, makes a
solicitation third degree under (b)(1) and (c). -/
example : grade021 { priors := [{ offense := .formerB, disposition := .deferredOnPlea }] }
    = .third := by decide

/-- The same prior held back for Chapter 12 does not count here. -/
example : grade021 { priors := [{ offense := .formerB, usedUnderCh12D := true }] }
    = .stateJail := by decide

/-- (b)(2)(A) applies "regardless of whether the actor knows the age": a person of
17 whom the actor believed to be 21 makes it second degree. 18 is the line. -/
example : grade021 { otherAge := some 17, believedAge := some 21 } = .second ∧
    grade021 { otherAge := some 18, believedAge := some 21 } = .stateJail := by decide

/-- (b)(2)(B) and (C) look to the age represented or believed, not the true one:
an officer of 30 posing as 17 or taken to be 17 makes it second degree; posing
as 18, or taken to be 18, does not. -/
example : grade021 { otherAge := some 30, representedAge := some 17 } = .second ∧
    grade021 { otherAge := some 30, representedAge := some 18 } = .stateJail ∧
    grade021 { otherAge := some 30, believedAge := some 17 } = .second ∧
    grade021 { otherAge := some 30, believedAge := some 18 } = .stateJail := by decide

/-- 1,000 feet is inside (b-1); 1,001 is not. -/
example : punished021 { feetFromUILEvent := some 1_000 } = .third ∧
    punished021 { feetFromUILEvent := some 1_001 } = .stateJail := by decide

namespace CaseLaw

/-- § 43.021(b)(1) and (b)(2) both apply (`b_gives_two_grades`); `grade021` and
`punished021` depend on the answer. -/
def whichGrade021Governs : OpenQuestion where
  sections := [(.PE, "43.021")]
  question := "When an actor with a prior conviction under § 43.021(a) solicits a person \
    described in § 43.021(b)(2) (under 18, represented or believed to be), does (b)(1) \
    (third degree) or (b)(2) (second degree) govern?"
  assumed := "The higher grade, second degree under (b)(2) (`grade021`)."

/-- `within1000`, and through it `bb1` and `punished021`. -/
def within1000Inclusive : OpenQuestion where
  sections := [(.PE, "43.021")]
  question := "Does \"within 1,000 feet\" in § 43.021(b-1)(1) and (2) include a location \
    exactly 1,000 feet from the premises?"
  assumed := "Yes: inclusive, distance ≤ 1,000 whole feet (`within1000`)."

/-- `underA02`, and through it `counts02`, `priors02` and `grade02`. -/
def formerA02Counts : OpenQuestion where
  sections := [(.PE, "43.02")]
  question := "Does a conviction under § 43.02(a) as it read before September 1, 2021 count \
    as a prior \"offense under Subsection (a)\" for § 43.02(c), given that § 43.021(b)(1) \
    names an earlier version of § 43.02 by date and § 43.02(c) does not?"
  assumed := "Yes: any conviction under § 43.02(a), with no line by date \
    (`PriorOffense.prostitution`, `underA02`)."

theorem whichGrade021Governs_settled : Settled whichGrade021Governs := sorry

def within1000Inclusive_statute : StatuteAnswer within1000Inclusive where
  citation := "Tex. Penal Code § 43.021(b-1)"
  code := .PE
  sect := "43.021"
  words := "on the premises of or within 1,000 feet of the premises of a school"
  holding := "In common usage (Gov't Code § 311.011(a), applied by Penal Code § 1.05(b)) 'within 1,000 \
    feet' means not more than 1,000 feet, so a location exactly 1,000 feet away is included. \
    (b-1)(2) also says 'within 1,000 feet'."
  changed := false

theorem formerA02Counts_settled : Settled formerA02Counts := sorry

end CaseLaw

end TxLaw.Rules.PE.ProstitutionGrading
