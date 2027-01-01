import TxLaw.Rules.Core

/-!
# Penal Code §§ 49.04 and 49.09: how intoxication offenses are graded

From the official text, current through 2025 (both sections carry 2025 amendments).

**Modelled.** § 49.04(b)–(e): the grade of driving while intoxicated and the
minimum term stated with it. § 49.09(a)–(b): prior convictions; (b-1), (b-2),
(b-4): the victim-based grades of intoxication assault and manslaughter; (g):
a conviction is used here or under Subchapter D, Chapter 12, not both. The
punishment sentences of §§ 49.045–49.08, which § 49.09 grades by number.

**Stated as theorems, not settled quietly.** Two grades for one set of facts
(`c_and_d_give_two_grades`, `school_zone_and_one_prior`,
`officer_in_vegetative_state`); a higher grade with no stated minimum
(`higher_grade_lower_minimum`, `minimum_carryover_is_open`); two subsections
both labelled (b-2) (`b2_versions_differ`); readings that change the grade
(`described_by_b1_is_open`, `b1_one_time_matters`). The child-passenger
offenses meet their own clause and § 49.09(b); construction settles that
(`child_passenger_with_two_priors`).

**References that lead out of the current text.** § 49.09(c) counts offenses
under law "as that law existed before" a date; four such laws are not in the
corpus (`historicalCites`), and today's § 19.05(a) has no subdivision (2).

**Earlier texts.** § 4 grades an offense under the text in force on the day
it was committed, from 1 January 2000 (`gradeOn`), with former § 49.09(e), the
ten-year limit on prior convictions repealed in 2005.

**Not modelled.** Whether an offense was committed; which prior offenses
qualify under § 49.09(c), beyond counting them; convictions before September
1, 1994, on which § 49.09(d) is silent; (b-3); the ignition interlock order of
(h); what Subchapter D, Chapter 12 does with a conviction held back for it;
§§ 12.35(c) and 12.44. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.DwiGrading

/-! ## 1. Types -/

/-- The offenses § 49.09(d) lists, which are the offenses § 49.09 grades. -/
inductive Offense where
  /-- § 49.04, driving while intoxicated -/ | dwi
  /-- § 49.045, driving while intoxicated with child passenger -/ | dwiChild
  /-- § 49.05, flying while intoxicated -/ | flying
  /-- § 49.06, boating while intoxicated -/ | boating
  /-- § 49.061, boating while intoxicated with child passenger -/ | boatingChild
  /-- § 49.065, assembling or operating an amusement ride while intoxicated -/ | amusement
  /-- § 49.07, intoxication assault -/ | assault
  /-- § 49.08, intoxication manslaughter -/ | manslaughter
  deriving DecidableEq, Repr

/-- One prior intoxication conviction, with the dates former § 49.09(e) (in
force until 1 September 2005) measured from. Read only by the dated rules of
§ 4, for offenses committed before that day; the current text has no
remoteness rule and reads the counts `priorManslaughter` and `priorOther`. -/
structure Prior where
  /-- The day the prior offense was committed. Former (e)(1), (e)(2) (2000 text) -/
  committed : Day
  /-- "the date on which the judgment was entered for the previous conviction".
  Former (e)(2)(A) (2001 text) -/
  judgment : Day
  /-- The latest of the dates of former (e)(2)(A)–(D) (2001 text): judgment,
  discharge from community supervision, completion of parole, completion of
  any term of confinement. Defaults to the judgment. -/
  released : Day := judgment
  /-- A conviction under § 49.08 or a substantially similar law of another
  state: the kind (b)(1) counts from 2001. -/
  s4908 : Bool := false
  /-- Former (f) (2001 text): "under (1) Section 49.08 involving the operation
  of a motor vehicle; or (2) Section 19.05(a)(2), as that law existed before
  September 1, 1994, involving the operation of a motor vehicle", usable
  "regardless of when the conviction occurred". -/
  alwaysUsable : Bool := false
  /-- Offered for enhancement (alleged). A conviction not offered still counts
  as an intervening conviction under former (e). -/
  alleged : Bool := true
  deriving DecidableEq, Repr

/-- What §§ 49.04 and 49.09 ask to be "shown on the trial of the offense". -/
structure Case where
  /-- The section the offense on trial is under. -/
  offense : Offense := .dwi
  /-- "an open container of alcohol in the person's immediate possession". §§ 49.04(c), 49.065(c) -/
  openContainer : Bool := false
  /-- The alcohol concentration an analysis of blood, breath or urine showed "at
  the time the analysis was performed", in thousandths of the § 49.01(1) unit,
  rounded down: 0.15 is `150`. 0 if there was no analysis. § 49.04(d) -/
  analysisResult : Nat := 0
  /-- Operating "in a school crossing zone" (Transportation Code § 541.302(13)). § 49.04(e) -/
  inSchoolCrossingZone : Bool := false
  /-- "during the time the reduced speed limit applies to the zone". § 49.04(e) -/
  reducedLimitApplies : Bool := false
  /-- Prior convictions "of an offense under Section 49.08" or a substantially
  similar offense of another state, final under § 49.09(d). § 49.09(b)(1) -/
  priorManslaughter : Nat := 0
  /-- Prior convictions of "any other offense relating to the operating of a
  motor vehicle while intoxicated", an aircraft, a watercraft or an amusement
  ride (§ 49.09(c)), final under (d), or a deferred adjudication for § 49.04 or
  49.06, which (g) counts. § 49.09(a), (b)(2) -/
  priorOther : Nat := 0
  /-- The victim was "a firefighter or emergency medical services personnel",
  as (b-3) defines them. § 49.09(b-1)(1) -/
  victimFirefighterOrEms : Bool := false
  /-- The victim was "a peace officer or judge". (b-3) defines neither; "peace
  officer" is defined for the whole code by § 1.07(a)(36), "judge" nowhere in
  § 1.07. § 49.09(b-1)(2) -/
  victimPeaceOfficerOrJudge : Bool := false
  /-- That person was "in the actual discharge of an official duty". § 49.09(b-1) -/
  victimOnDuty : Bool := false
  /-- "a traumatic brain injury that results in a persistent vegetative state". § 49.09(b-4) -/
  vegetativeState : Bool := false
  /-- Deaths caused "during the same criminal transaction". The first (b-2), subdivision (2) -/
  deaths : Nat := 0
  /-- "at the time of the commission of the instant offense was in violation of
  Chapter 51" (illegal entry into this state). The second (b-2), subdivision (2) -/
  inViolationOfCh51 : Bool := false
  /-- Of a `victimPeaceOfficerOrJudge`, the victim was a judge. Before 1
  September 2017, (b-1) named peace officers but not judges. Dated rules only. -/
  victimIsJudge : Bool := false
  /-- Of `priorOther`, how many are deferred adjudications for § 49.04 or 49.06
  rather than convictions. (g) counts them from 1 September 2019 (H.B. 3582);
  before then they were not convictions. Dated rules only. -/
  priorDeferred : Nat := 0
  /-- Every prior intoxication conviction, with its dates, for former
  § 49.09(e). Empty if the dates are not given: then the counts are used as
  they stand. Dated rules only. -/
  record : List Prior := []
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

Hours for the minimum terms: 72 hours, six days = 144, 30 days = 720.
A definition named `s4904c` is § 49.04(c); `s4909b_1_2` is § 49.09(b-1)(2).
The optional arguments `exactly` and `desc` carry the readings not chosen. -/

/-- § 49.09(a) reaches "an offense under Section 49.04, 49.05, 49.06, or 49.065". -/
def inA : Offense → Bool
  | .dwi | .flying | .boating | .amusement => true
  | _ => false

/-- § 49.09(b) reaches those and the child-passenger offenses, §§ 49.045 and 49.061. -/
def inB : Offense → Bool
  | .dwi | .dwiChild | .flying | .boating | .boatingChild | .amusement => true
  | _ => false

/-- All prior intoxication convictions. A § 49.08 offense is also an offense
"relating to" one of the four kinds of operating, by § 49.09(c)(1)(B)–(4)(B).
**A choice:** the other-state offenses "substantially similar" to § 49.08 are
counted here too, for (a) and the second (b-2)(2); (c)(1)(F) reaches only laws
"that prohibit the operation of a motor vehicle while intoxicated", and an
other-state manslaughter statute need not be one. -/
abbrev priors (x : Case) : Nat := x.priorManslaughter + x.priorOther

/-- § 49.09(b)(1): "previously been convicted ... one time of an offense under
Section 49.08" or a substantially similar offense of another state. **A
choice:** "one time" is read as at least once. Unlike in (a), the reading
matters here: read as exactly once, two prior § 49.08 convictions meet neither
(b)(1), nor (b)(2) ("any other offense"), nor (a) (one prior), so a second
intoxication manslaughter would lower the grade (`b1_one_time_matters`).
`exactly := true` gives that reading. -/
def s4909b1 (x : Case) (exactly : Bool := false) : Bool :=
  inB x.offense && (if exactly then x.priorManslaughter == 1 else 1 ≤ x.priorManslaughter)

/-- § 49.09(b)(2): "two times of any other offense relating to the operating
of a motor vehicle while intoxicated", an aircraft, a watercraft or an
amusement ride. **A choice:** "two times" is read as two or more; read as
exactly two, a third conviction would undo the felony. -/
def s4909b2 (x : Case) : Bool := inB x.offense && 2 ≤ x.priorOther

/-- § 49.09(b): "is a felony of the third degree". -/
def s4909b (x : Case) (exactly : Bool := false) : Bool := s4909b1 x exactly || s4909b2 x

/-- § 49.09(a): "Except as provided by Subsection (b) ... a Class A
misdemeanor, with a minimum term of confinement of 30 days, if ... the person
has previously been convicted one time". "One time" is read as exactly one;
`one_time_readings_agree` shows the other reading changes nothing. -/
def s4909a (x : Case) (exactly : Bool := false) : Bool :=
  inA x.offense && priors x == 1 && !s4909b x exactly

/-- § 49.09(a) with "one time" read as at least once. -/
def s4909aAtLeastOnce (x : Case) : Bool := inA x.offense && 1 ≤ priors x && !s4909b x

/-- § 49.04(c): open container, "a Class B misdemeanor, with a minimum term of
confinement of six days". -/
def s4904c (x : Case) : Bool := x.offense == .dwi && x.openContainer

/-- § 49.04(d): an analysis "showed an alcohol concentration level of 0.15 or
more at the time the analysis was performed, the offense is a Class A
misdemeanor". No minimum term is stated. -/
def s4904d (x : Case) : Bool := x.offense == .dwi && 150 ≤ x.analysisResult

/-- § 49.04(e): "in a school crossing zone during the time the reduced speed
limit applies to the zone, the offense is a state jail felony". -/
def s4904e (x : Case) : Bool :=
  x.offense == .dwi && x.inSchoolCrossingZone && x.reducedLimitApplies

/-- § 49.04(b): "Except as provided by Subsections (c), (d), and (e) and Section
49.09 ... a Class B misdemeanor, with a minimum term of confinement of 72 hours". -/
def s4904b (x : Case) (exactly : Bool := false) : Bool :=
  x.offense == .dwi && !(s4904c x || s4904d x || s4904e x || s4909a x exactly || s4909b x exactly)

/-- § 49.045(b): "An offense under this section is a state jail felony." The
sentence has no "except as provided by Section 49.09". -/
def s49045b (x : Case) : Bool := x.offense == .dwiChild

/-- § 49.05(b), and in the same words § 49.06(b) for boating: "Except as
provided by Section 49.09 ... a Class B misdemeanor", 72 hours. -/
def s4905b (x : Case) (exactly : Bool := false) : Bool :=
  x.offense == .flying && !(s4909a x exactly || s4909b x exactly)

/-- § 49.06(b); see `s4905b`. -/
def s4906b (x : Case) (exactly : Bool := false) : Bool :=
  x.offense == .boating && !(s4909a x exactly || s4909b x exactly)

/-- § 49.061(b): the same words as § 49.045(b); no exception clause here either. -/
def s49061b (x : Case) : Bool := x.offense == .boatingChild

/-- § 49.065(c): open container, Class B "with a minimum term of confinement of six days". -/
def s49065c (x : Case) : Bool := x.offense == .amusement && x.openContainer

/-- § 49.065(b): "Except as provided by Subsection (c) and Section 49.09", Class B, 72 hours. -/
def s49065b (x : Case) (exactly : Bool := false) : Bool :=
  x.offense == .amusement && !(s49065c x || s4909a x exactly || s4909b x exactly)

/-- § 49.09(b-1)(1): intoxication assault is "a felony of the second degree" if
the person "caused serious bodily injury to a firefighter or emergency medical
services personnel while in the actual discharge of an official duty". **A
choice:** "while in the actual discharge" is read as describing the victim, as
(b-1)(2) states expressly ("while the officer or judge was"). -/
def s4909b_1_1 (x : Case) : Bool :=
  x.offense == .assault && x.victimFirefighterOrEms && x.victimOnDuty

/-- § 49.09(b-1)(2): "a felony of the first degree" for "a peace officer or
judge while the officer or judge was in the actual discharge of an official duty". -/
def s4909b_1_2 (x : Case) : Bool :=
  x.offense == .assault && x.victimPeaceOfficerOrJudge && x.victimOnDuty

/-- § 49.09(b-4): intoxication assault is "a felony of the second degree" for
"a traumatic brain injury that results in a persistent vegetative state". -/
def s4909b_4 (x : Case) : Bool := x.offense == .assault && x.vegetativeState

/-- § 49.07(c): "Except as provided by Section 49.09 ... a felony of the third degree". -/
def s4907c (x : Case) : Bool :=
  x.offense == .assault && !(s4909b_1_1 x || s4909b_1_2 x || s4909b_4 x)

/-- "a person described by Subsection (b-1)", used by both (b-2)s. **A
choice:** the description is read to include "in the actual discharge of an
official duty". See `described_by_b1_is_open`. -/
def describedByB1 (x : Case) : Bool :=
  (x.victimFirefighterOrEms || x.victimPeaceOfficerOrJudge) && x.victimOnDuty

/-- The other reading: the kind of person alone, on duty or not. -/
def describedByB1StatusOnly (x : Case) : Bool :=
  x.victimFirefighterOrEms || x.victimPeaceOfficerOrJudge

/-- § 49.09(b-2) as first printed: intoxication manslaughter is "a felony of
the first degree" if the person caused the death of "(1) a person described by
Subsection (b-1); or (2) more than one person during the same criminal
transaction". -/
def s4909b_2_first (x : Case) (desc : Case → Bool := describedByB1) : Bool :=
  x.offense == .manslaughter && (desc x || 1 < x.deaths)

/-- § 49.09(b-2) as printed a second time: first degree if the person "(1)
caused the death of a person described by Subsection (b-1); or (2) has
previously been convicted of an offense relating to the operating of a motor
vehicle while intoxicated", an aircraft, a watercraft or an amusement ride,
"and at the time of the commission of the instant offense was in violation of Chapter 51". -/
def s4909b_2_second (x : Case) (desc : Case → Bool := describedByB1) : Bool :=
  x.offense == .manslaughter && (desc x || (1 ≤ priors x && x.inViolationOfCh51))

/-- Both subsections labelled (b-2) are in the section. **A choice:** each
states a sufficient condition and neither denies the other, so both are given
effect, as Government Code § 311.025(b) directs for amendments of one session
that can be harmonized (the notes to § 49.09 list two 2025 Acts). -/
def s4909b_2 (x : Case) (desc : Case → Bool := describedByB1) : Bool :=
  s4909b_2_first x desc || s4909b_2_second x desc

/-- § 49.08(b): "Except as provided by Section 49.09 ... a felony of the second degree". -/
def s4908b (x : Case) : Bool := x.offense == .manslaughter && !s4909b_2 x

/-- The grade of intoxication manslaughter, given whether a (b-2) is met. -/
def manslaughterGrade (b2 : Bool) : Grade := if b2 then .first else .second

/-- §§ 49.04–49.09 read literally: the offense "is" grade `g` if a clause
giving `g` is met. An "except as provided by" clause is honoured where the text
has one; nothing else says the grades exclude each other. -/
def applies (x : Case) (g : Grade) (exactly : Bool := false) : Bool :=
  match g with
  | .classC => false
  | .classB => s4904b x exactly || s4904c x || s4905b x exactly || s4906b x exactly ||
      s49065b x exactly || s49065c x
  | .classA => s4904d x || s4909a x exactly
  | .stateJail => s4904e x || s49045b x || s49061b x
  | .third => s4909b x exactly || s4907c x
  | .second => s4909b_1_1 x || s4909b_4 x || s4908b x
  | .first => s4909b_1_2 x || s4909b_2 x
  | .capital => false

/-- The grade. **A choice:** where the text gives more than one grade, this
takes the highest, the reading under which a prior conviction never lowers a
grade. No clause says so; the rules for conflicting provisions in Government
Code §§ 311.025–311.026 would have to be argued pair by pair. For the
child-passenger offenses they agree with it: see `child_passenger_with_two_priors`. -/
def grade (x : Case) (exactly : Bool := false) : Grade :=
  if applies x .first exactly then .first
  else if applies x .second exactly then .second
  else if applies x .third exactly then .third
  else if applies x .stateJail exactly then .stateJail
  else if applies x .classA exactly then .classA
  else .classB

/-- The minimum term, in hours, that chapter 49 states alongside grade `g`;
0 where it states none. § 49.09(a) and § 49.04(d) can both make the offense
Class A; (d) states no minimum and (a)'s 30 days then stands. Felony minimums
are not in chapter 49: see `Rules.minConfinement`. -/
def statedMinHours (x : Case) : Grade → Nat
  | .classB =>
    if s4904c x || s49065c x then 144
    else if s4904b x || s4905b x || s4906b x || s49065b x then 72 else 0
  | .classA => if s4909a x then 720 else 0
  | _ => 0

/-- The stated minimum that goes with the grade. **A choice:** a minimum
attached to a grade that does not govern is dropped; see `minimum_carryover_is_open`. -/
def minHours (x : Case) : Nat := statedMinHours x (grade x)

/-- The other reading: the longest misdemeanor minimum any met clause states. -/
def carriedMinHours (x : Case) : Nat :=
  max (statedMinHours x .classB) (statedMinHours x .classA)

/-- The grade from prior convictions alone: the ladder of § 49.04(b), § 49.09(a), (b). -/
def priorBand (manslaughter other : Nat) : Grade :=
  if 1 ≤ manslaughter || 2 ≤ other then .third
  else if other = 1 then .classA
  else .classB

/-- § 49.09(g): "A conviction may be used for purposes of enhancement under this
section or enhancement under Subchapter D, Chapter 12, but not under both". Of
`total` prior convictions, those held for Subchapter D are not counted here.
Whether a held-back conviction can do anything there is not modelled: on the
trial of a felony, §§ 12.42 and 12.425 use only prior felony convictions, while
§ 12.43 uses prior misdemeanors on the trial of a misdemeanor. -/
def availableUnder4909 (total heldForSubchapterD : Nat) : Nat := total - heldForSubchapterD

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "1.07"), (.PE, "49.01"), (.PE, "49.04"), (.PE, "49.045"), (.PE, "49.05"),
   (.PE, "49.06"), (.PE, "49.061"), (.PE, "49.065"), (.PE, "49.07"), (.PE, "49.08"),
   (.PE, "49.09"), (.PE, "12.21"), (.PE, "12.22"), (.PE, "12.32"), (.PE, "12.33"),
   (.PE, "12.34"), (.PE, "12.35"), (.PE, "12.42"), (.PE, "12.425"), (.PE, "12.43"),
   (.PE, "12.46"), (.PE, "19.05"), (.PE, "51.02"), (.PE, "51.03"), (.TN, "541.302"),
   (.TN, "521.344"), (.TN, "521.247"), (.HS, "773.003"), (.CR, "42A.102"),
   (.CR, "42A.059"), (.GV, "311.025"), (.GV, "311.026"), (.GV, "508.145"), (.GV, "508.147")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- What § 49.09(c)(3)(C), (1)(C), (1)(D) and (2)(C) point to, each "as that law
existed before" a date. -/
def historicalCites : List (Code × String) :=
  [(.PW, "31.097"), (.CV, "6701l-1"), (.CV, "6701l-2"), (.CV, "46f-3")]

-- Executable check: none of them is in the corpus, so the current text cannot say what they were.
#guard historicalCites.all fun c => !citesExist [c]

/-- `grade` is the highest grade the text gives. -/
theorem grade_is_highest (x : Case) (g : Grade) (h : applies x g = true) : g ≤ grade x := by
  show g.rank ≤ (grade x).rank
  unfold grade
  repeat' split
  all_goals cases g <;> simp_all [Grade.rank, applies]

-- Every clause test unfolds under `simp` from here on.
attribute [local simp] s4904b s4904c s4904d s4904e s49045b s4905b s4906b s49061b s49065b
  s49065c s4907c s4908b s4909a s4909b s4909b1 s4909b2 s4909b_1_1 s4909b_1_2 s4909b_4
  s4909b_2 s4909b_2_first s4909b_2_second describedByB1 priors inA inB

/-- Some grade always applies: no offense is left ungraded. -/
theorem some_grade_applies (x : Case) : applies x (grade x) = true := by
  unfold grade
  repeat' split
  all_goals first | assumption | skip
  rcases x with ⟨o, oc, r, z, rl, pm, po, vf, vp, vd, vs, d, c51⟩
  cases o <;> simp_all [applies]
  all_goals
    cases vf <;> cases vp <;> cases vd <;> cases c51 <;> cases oc <;> cases z <;> cases rl <;>
      first | omega | (simp at * <;> omega)

/-- With no open container, an analysis below 0.15 (or none) and no school
crossing zone, exactly one grade applies to a DWI, and it is the ladder of
prior convictions: Class B, Class A at one, third degree at two or at one
intoxication manslaughter. The ladder leaves no gap and does not overlap. An
analysis below 0.15 does not trigger § 49.04(d); whether the person was
intoxicated is not modelled. -/
theorem priors_alone_give_one_grade (r m n : Nat) (hr : r < 150) (g : Grade) :
    applies { analysisResult := r, priorManslaughter := m, priorOther := n } g = true
      ↔ g = priorBand m n := by
  cases g <;> simp [applies, priorBand] <;> (repeat' split) <;> simp_all <;> omega

/-- § 49.04(b) is what is left: where it applies, no other clause does, so
the ordinary DWI is never given a second grade. -/
theorem b_is_what_is_left (x : Case) (h : s4904b x = true) (g : Grade) :
    applies x g = true ↔ g = .classB := by
  rcases x with ⟨o, oc, r, z, rl, pm, po, vf, vp, vd, vs, d, c51⟩
  cases o <;> cases g <;> simp_all [applies]
  all_goals first | omega | (cases z <;> cases rl <;> simp_all)

/-- "Convicted one time" in § 49.09(a), read as exactly or at least once: since
(a) yields to (b), and (b) takes every case of two or more, the readings never
differ. This rests on the at-least-once reading of (b)(1); under the other,
`{ priorManslaughter := 2 }` escapes (b) and the two readings of (a) part. -/
theorem one_time_readings_agree (x : Case) : s4909a x = s4909aAtLeastOnce x := by
  rcases x with ⟨o, oc, r, z, rl, pm, po, vf, vp, vd, vs, d, c51⟩
  cases o <;> simp [s4909aAtLeastOnce]
  all_goals
    by_cases h1 : 1 ≤ pm <;> by_cases h2 : 2 ≤ po <;> simp [h1, h2]
    rw [Bool.eq_iff_iff, beq_iff_eq, decide_eq_true_eq]
    omega

/-- **"One time" in § 49.09(b)(1) decides the grade.** A DWI after two
intoxication manslaughter convictions and nothing else: third degree if "one
time" is at least once, Class B if it is exactly once; and on that reading the
two readings of (a) differ too. -/
theorem b1_one_time_matters :
    grade { priorManslaughter := 2 } = .third ∧
    grade { priorManslaughter := 2 } (exactly := true) = .classB ∧
    s4909a { priorManslaughter := 2 } (exactly := true) = false := by
  decide

/-- **§ 49.04(c) and (d) give two grades.** An open container and an analysis
of 0.15: Class B with six days under (c), Class A under (d). Neither subsection
yields to the other. -/
theorem c_and_d_give_two_grades :
    ∃ x : Case, applies x .classB = true ∧ applies x .classA = true :=
  ⟨{ openContainer := true, analysisResult := 150 }, by decide⟩

/-- **§ 49.04(e) and § 49.09(a) give two grades.** A DWI in an active school
crossing zone by a person with one prior conviction is a state jail felony
under § 49.04(e) and a Class A misdemeanor under § 49.09(a). § 49.09(a) yields
only to § 49.09(b), and § 49.04(e) yields to nothing. -/
theorem school_zone_and_one_prior :
    ∃ x : Case, applies x .stateJail = true ∧ applies x .classA = true :=
  ⟨{ inSchoolCrossingZone := true, reducedLimitApplies := true, priorOther := 1 }, by decide⟩

/-- A child-passenger DWI with two priors meets both § 49.045(b) ("is a state
jail felony") and § 49.09(b) (third degree) on their literal words. Construed,
(b) controls: it names §§ 49.045 and 49.061 expressly, each was added to it by
a later or the same Act (§ 49.045 by H.B. 3582 (2019), sixteen years after
S.B. 45 (2003) created it; § 49.061 by H.B. 1163 (2023), which created it), and
the listing would do nothing otherwise; Government Code § 311.026(b) points
the same way. Third degree is therefore a recorded choice, and `grade` agrees. -/
theorem child_passenger_with_two_priors :
    applies { offense := .dwiChild, priorOther := 2 } .stateJail = true ∧
    applies { offense := .dwiChild, priorOther := 2 } .third = true ∧
    grade { offense := .dwiChild, priorOther := 2 } = .third ∧
    grade { offense := .boatingChild, priorManslaughter := 1 } = .third := by
  decide

/-- **§ 49.09(b-1)(2) and (b-4) give two grades.** An on-duty peace officer
left in a persistent vegetative state: first degree under (b-1)(2), second
degree under (b-4). -/
theorem officer_in_vegetative_state :
    ∃ x : Case, applies x .first = true ∧ applies x .second = true :=
  ⟨{ offense := .assault, victimPeaceOfficerOrJudge := true, victimOnDuty := true,
     vegetativeState := true }, by decide⟩

/-- **A higher grade with a lower stated minimum.** An ordinary DWI is Class B
with 72 hours; the same DWI with an analysis of 0.15 is Class A, and neither
§ 49.04(d) nor § 12.21 states a minimum term. -/
theorem higher_grade_lower_minimum :
    ∃ x y : Case, (grade x).rank < (grade y).rank ∧ minHours y < minHours x ∧
      minConfinement (grade y) = .none :=
  ⟨{}, { analysisResult := 150 }, by decide⟩

/-- **The text does not say whether a minimum survives a change of grade.**
Open container and 0.15: if the six days of (c) belong to the Class B grade
that (d) displaces, no minimum is stated; if they carry over, 144 hours. -/
theorem minimum_carryover_is_open :
    ∃ x : Case, grade x = .classA ∧ minHours x = 0 ∧ carriedMinHours x = 144 :=
  ⟨{ openContainer := true, analysisResult := 150 }, by decide⟩

/-- For intoxication manslaughter the grade is first degree exactly when one
of the two (b-2)s is met, and second degree otherwise. -/
theorem manslaughter_grade (x : Case) (h : x.offense = .manslaughter) :
    grade x = manslaughterGrade (s4909b_2 x) := by
  rcases x with ⟨o, oc, r, z, rl, pm, po, vf, vp, vd, vs, d, c51⟩
  subst h
  simp [grade, manslaughterGrade, applies, -s4909b_2]
  split <;> simp_all [-s4909b_2]

/-- **Two different subsections are labelled (b-2).** Two deaths in one
transaction: first degree by the first, second degree by the second. A prior
conviction with a Chapter 51 violation: the reverse. Government Code
§§ 508.145(e-1), 508.147(a-1) and Code of Criminal Procedure art. 42A.059(2)
each point to "Section 49.09(b-2)(2)" without saying which one. -/
theorem b2_versions_differ :
    (∃ x : Case, x.offense = .manslaughter ∧
      manslaughterGrade (s4909b_2_first x) = .first ∧
      manslaughterGrade (s4909b_2_second x) = .second) ∧
    (∃ y : Case, y.offense = .manslaughter ∧
      manslaughterGrade (s4909b_2_first y) = .second ∧
      manslaughterGrade (s4909b_2_second y) = .first) :=
  ⟨⟨{ offense := .manslaughter, deaths := 2 }, by decide⟩,
   ⟨{ offense := .manslaughter, deaths := 1, priorOther := 1, inViolationOfCh51 := true },
    by decide⟩⟩

/-- **"A person described by Subsection (b-1)" is open.** (b-1) describes a
peace officer "while ... in the actual discharge of an official duty". The
death of an off-duty officer is second degree if the duty condition is part of
the description (the file's `grade`), and first degree under (b-2)(1) if only
the kind of person is (by `manslaughter_grade`, the grade is
`manslaughterGrade` of the (b-2) test). -/
theorem described_by_b1_is_open :
    let x : Case := { offense := .manslaughter, deaths := 1, victimPeaceOfficerOrJudge := true }
    grade x = .second ∧ manslaughterGrade (s4909b_2 x describedByB1StatusOnly) = .first := by
  decide

/-- More prior convictions of either kind never lower the grade. -/
theorem more_priors_never_lower (x : Case) (m n : Nat) :
    grade x ≤ grade { x with priorManslaughter := x.priorManslaughter + m,
                             priorOther := x.priorOther + n } := by
  rcases x with ⟨o, oc, r, z, rl, pm, po, vf, vp, vd, vs, d, c51⟩
  show (grade _).rank ≤ (grade _).rank
  cases o <;> simp [grade, applies] <;> (repeat' split) <;> simp_all [Grade.rank]
  all_goals first | omega | skip
  all_goals
    cases vf <;> cases vp <;> cases vd <;> cases c51 <;> first | omega | (simp at * <;> omega)

/-! ### Worked cases -/

-- A first DWI: Class B, 72 hours. With an open container, six days. 0.149 is not 0.15.
example : grade {} = .classB ∧ minHours {} = 72 ∧ minHours { openContainer := true } = 144 ∧
    grade { analysisResult := 149 } = .classB ∧ grade { analysisResult := 150 } = .classA := by
  decide
-- A second DWI: Class A, 30 days.
example : grade { priorOther := 1 } = .classA ∧ minHours { priorOther := 1 } = 720 := by decide
-- A third DWI, or a DWI after one intoxication manslaughter: third degree, two years at least.
example : grade { priorOther := 2 } = .third ∧ grade { priorManslaughter := 1 } = .third ∧
    minConfinement .third = .years 2 := by decide
-- A school crossing zone while the reduced limit applies: state jail, 180 days at least.
-- The same zone outside those hours: an ordinary DWI.
example : grade { inSchoolCrossingZone := true, reducedLimitApplies := true } = .stateJail ∧
    minConfinement .stateJail = .days 180 ∧ grade { inSchoolCrossingZone := true } = .classB := by
  decide
-- § 49.09(g): two priors, one held back for Subchapter D: only Class A here.
example : grade { priorOther := availableUnder4909 2 1 } = .classA := by decide
-- Intoxication assault on an on-duty firefighter: second degree.
example : grade { offense := .assault, victimFirefighterOrEms := true, victimOnDuty := true }
    = .second := by decide

/-! ## 4. Earlier texts

The law changes. Every act below that changed what this file reads applies
"only to an offense committed on or after" its effective date; an earlier
offense "is governed by the law in effect on the date the offense was
committed, and the former law is continued in effect for that purpose", and
"an offense was committed before the effective date of this Act if any element
of the offense occurred before that date" (H.B. 2908 (2017) § 6; the same rule,
in nearly the same words, in H.B. 1059 (1999) § 16(c), H.B. 2250 (2001) § 3
("the enhancement of punishment at the trial of an offense committed before
the effective date ... is covered by the law in effect when the offense was
committed"), S.B. 45 (2003) § 4, H.B. 51 (2005) § 4, H.B. 1212 (2007) § 5,
H.B. 1199 (2011) § 4, H.B. 3582 (2019) § 8(c), S.B. 745, H.B. 2017 and
S.B. 826 (2025)). H.B. 1163 (2023) has no savings clause; it creates the
offense of § 49.061, which cannot have been committed earlier. So an offense
is graded under the version in force on the day it was committed (`versionOn`).

Read from the enrolled bills (`data/raw/session-laws`), each of which marks
the text it adds and strikes:

| Version | In force from | Act | What changed in what is modelled |
|---|---|---|---|
| `v2000` | 2000-01-01 | H.B. 1059 (76R, ch. 1364) §§ 9, 12, 13 | § 49.065 (amusement rides) added, and to § 49.09(a), (b), (d), (e). The text: (a) one prior, Class A, 30 days; (b) two priors of any kind, third degree; (e) a conviction for an offense committed more than 10 years before is not used unless another was committed within 10 years before; (f) is today's (g) |
| `v2001` | 2001-09-01 | H.B. 2250 (77R, ch. 648) §§ 1, 2 | (a) yields to (b); (b)(1) one § 49.08 prior; (b)(2) two "other" priors; (e) now runs 10 years from the latest of judgment, discharge, parole, confinement, and asks for a conviction within 10 years of that date; new (f): § 49.08 and old § 19.05(a)(2) priors always count. H.B. 5 (ch. 969) § 3, same day: interlock subsection (g), not modelled |
| `v2003` | 2003-09-01 | S.B. 45 (78R, ch. 787) §§ 1, 2 | § 49.045 (DWI with child passenger, state jail felony) created and counted as a prior by (c)(1); not yet in (a) or (b). H.B. 3506 (ch. 1275) § 2(117) reletters H.B. 5's (g) as (h): no change to what is modelled |
| `v2005` | 2005-09-01 | H.B. 51 (79R, ch. 996) §§ 1, 3 | (e) and (f) repealed: every prior counts; (d) adds § 49.045 |
| `v2007` | 2007-09-01 | H.B. 1212 (80R) §§ 2–4 | (b-1): intoxication assault on an on-duty peace officer, firefighter or EMS personnel is second degree; (b-2): manslaughter of such a person is first degree; §§ 49.07(c), 49.08(b) yield to § 49.09 |
| `v2011` | 2011-09-01 | H.B. 1199 (82R) §§ 2, 3 | § 49.04(d) (0.15 or more, Class A); (b-4) (persistent vegetative state, second degree) |
| — | 2015-09-01, 2017-01-01, 2017-09-01 | H.B. 2246 (84R) § 2; H.B. 2299 (84R) § 2.84; S.B. 1488 (85R) § 23.010 | (h) only (interlock): no change to what is modelled |
| `v2017` | 2017-09-01 | H.B. 2908 (85R) § 5 | (b-1) split: (1) firefighter or EMS, second degree; (2) peace officer or judge, first degree |
| `v2019` | 2019-09-01 | H.B. 3582 (86R) § 7 | (b) adds § 49.045; (g) counts a deferred adjudication for § 49.04 or 49.06 as a conviction |
| `v2023` | 2023-09-01 | H.B. 1163 (88R) §§ 1–3 | § 49.061 (BWI with child passenger, state jail felony) created and added to (b), (c)(3), (d) |
| `v2025` | 2025-09-01 | S.B. 745 (89R) § 1; H.B. 2017 (89R) § 2; S.B. 826 (89R) § 1 | the two (b-2)(2)s; § 49.04(e) (school crossing zone, state jail) |

`v2000` is the text H.B. 2250 struck (and H.B. 1059 wrote); H.B. 1059 also
shows the text before it, which differs only in lacking amusement rides, but
the 1995 acts before that are not read, so no version is modelled before
1 January 2000: `versionOn` gives `none`. § 49.04(b)–(c) did not change
between 1995 and H.B. 1199 (2011), which shows them as struck. The 2000
text of (e) is also the one *Weaver v. State*, 87 S.W.3d 557, 561 (2002)
quotes; the 2001 text the one *Ex parte Sparks*, 206 S.W.3d 680 (2006) quotes.
Neither quotation differs from the bills. §§ 49.05, 49.06 have not been
amended since 1994, § 49.065 since 2000, § 49.045 since 2003, § 49.061 since
2023, and §§ 49.07, 49.08 since H.B. 1212. The current text is `v2025`, and
`appliesIn_current` proves it is what §§ 2–3 of this file read.

Former (e) needs the dates of each prior conviction (`Case.record`). If they
are not given, the counts are used as they stand, as if (e) barred none.
-/

/-- The versions of §§ 49.04–49.09 modelled, oldest first. -/
inductive Version where
  | v2000 | v2001 | v2003 | v2005 | v2007 | v2011 | v2017 | v2019 | v2023 | v2025
  deriving DecidableEq, Repr

def Version.rank : Version → Nat
  | .v2000 => 0 | .v2001 => 1 | .v2003 => 2 | .v2005 => 3 | .v2007 => 4
  | .v2011 => 5 | .v2017 => 6 | .v2019 => 7 | .v2023 => 8 | .v2025 => 9

/-- The day each version took effect. -/
def Version.since : Version → Day
  | .v2000 => date 2000 1 1 | .v2001 => date 2001 9 1 | .v2003 => date 2003 9 1
  | .v2005 => date 2005 9 1 | .v2007 => date 2007 9 1 | .v2011 => date 2011 9 1
  | .v2017 => date 2017 9 1 | .v2019 => date 2019 9 1 | .v2023 => date 2023 9 1
  | .v2025 => date 2025 9 1

def Version.all : List Version := [.v2000, .v2001, .v2003, .v2005, .v2007, .v2011, .v2017, .v2019, .v2023, .v2025]

/-- The version in force on day `d`: the latest that took effect on or before it. -/
def versionOn (d : Day) : Option Version := inForceOn Version.since Version.all d

/-- **Boundaries.** Each version is the one in force on the day it took effect, and
not on the day before; before the first, no version is modelled. Checked against
real cases in `cases/` that claim their version. The *Diamond v. State* (2020)
opinion gives no offense date; its case assumes the earliest possible one,
1 September 2011, the day `v2011` took effect. -/
theorem versionOn_boundaries :
    ([.v2000, .v2001, .v2003, .v2005, .v2007, .v2011, .v2017, .v2019, .v2023, .v2025] : List Version).all (fun v =>
        versionOn v.since == some v && versionOn ⟨v.since.n - 1⟩ != some v) = true ∧
      versionOn ⟨Version.v2000.since.n - 1⟩ = none := by
  decide

/-- Is version `v` at least as late as `w`? -/
def Version.atLeast (v w : Version) : Bool := w.rank ≤ v.rank

/-- Does the offense exist in version `v`? § 49.045 from S.B. 45 (2003),
§ 49.061 from H.B. 1163 (2023); § 49.065 from H.B. 1059 (2000), the first
version modelled. -/
def Offense.inForce (v : Version) : Offense → Bool
  | .dwiChild => v.atLeast .v2003
  | .boatingChild => v.atLeast .v2023
  | _ => true

/-! ### Former § 49.09(e): remote convictions -/

/-- Former (e)(1): "the conviction was a final conviction under Subsection
(d)". (d) speaks only of convictions "that occur[] on or after September 1,
1994". Read as any final conviction, as *Getts v. State* (2005) held of a 1984
conviction (`CaseLaw.remoteFinalUnderD_ruling`), and as *Weaver* and *Sparks*
applied (e) to convictions of 1984, 1990 and 1979. `literalD := true` reads it
as only convictions on or after 1 September 1994, which (e) then never bars
before 2004 (`literal_d_matters`). -/
def finalUnderD (p : Prior) (literalD : Bool := false) : Bool :=
  !literalD || decide (date 1994 9 1 ≤ p.judgment)

/-- Former (e) as H.B. 1059 (1999) left it: not used if "(1) the conviction
was a final conviction under Subsection (d) and was for an offense committed
more than 10 years before the offense for which the person is being tried was
committed; and (2) the person has not been convicted of an offense under
Section 49.04, 49.05, 49.06, 49.065, 49.07, or 49.08 or any offense related to
operating a motor vehicle while intoxicated committed within 10 years before
the date on which the offense for which the person is being tried was
committed". `record` is every prior intoxication conviction. -/
def barred2000 (instant : Day) (record : List Prior) (p : Prior) (literalD : Bool := false) : Bool :=
  finalUnderD p literalD && decide (plusYears p.committed 10 < instant) &&
    !record.any fun q => decide (q.committed < instant) && decide (instant ≤ plusYears q.committed 10)

/-- Former (e) as H.B. 2250 (2001) wrote it: "Except as provided by
Subsection (f)", not used if "(1) the conviction was a final conviction under
Subsection (d); (2) the offense for which the person is being tried was
committed more than 10 years after the latest of" the dates of (A)–(D)
(`Prior.released`); "and (3) the person has not been convicted of an offense
... within 10 years of the latest date under Subdivision (2)". **A choice:**
"within 10 years of" that date is read as a conviction, other than this one
(another entry of `record`, even one with the same dates and flags, so only one
entry equal to `p` is set aside: `record.erase p`),
entered from the prior's judgment up to ten years after the latest date (the
"intervening" conviction of *Weaver* and *Sparks*); see `CaseLaw.withinTenYearsOf`. -/
def barred2001 (instant : Day) (record : List Prior) (p : Prior) (literalD : Bool := false) : Bool :=
  !p.alwaysUsable && finalUnderD p literalD && decide (plusYears p.released 10 < instant) &&
    !(record.erase p).any fun q => decide (p.judgment ≤ q.judgment) &&
      decide (q.judgment ≤ plusYears p.released 10)

/-- Is prior `p` barred by (e) in version `v`? Never from H.B. 51 (2005). -/
def barredIn (v : Version) (instant : Day) (record : List Prior) (p : Prior)
    (literalD : Bool := false) : Bool :=
  if v.atLeast .v2005 then false
  else if v.atLeast .v2001 then barred2001 instant record p literalD
  else barred2000 instant record p literalD

/-- The alleged priors (e) lets the State use, § 49.08 kind (`true`) or other. -/
def usable (v : Version) (instant : Day) (x : Case) (manslaughter : Bool)
    (literalD : Bool := false) : Nat :=
  (x.record.filter fun p =>
    p.alleged && p.s4908 == manslaughter && !barredIn v instant x.record p literalD).length

/-- The prior convictions version `v` counts: (§ 49.08 kind, other). From
H.B. 3582 (2019) the counts as given, deferred adjudications included; before
it, without the deferred adjudications; before H.B. 51 (2005), if dates are
given, the alleged priors (e) does not bar. -/
def countsIn (v : Version) (instant : Day) (x : Case) (literalD : Bool := false) : Nat × Nat :=
  if v.atLeast .v2019 then (x.priorManslaughter, x.priorOther)
  else if v.atLeast .v2005 || x.record.isEmpty then (x.priorManslaughter, x.priorOther - x.priorDeferred)
  else (usable v instant x true literalD, usable v instant x false literalD)

/-! ### The clauses, by version -/

/-- (b) lists §§ 49.04, 49.05, 49.06, 49.065 from `v2000`; § 49.045 from
H.B. 3582 (2019); § 49.061 from H.B. 1163 (2023). (a) has the same four
throughout (`inA`). -/
def inBIn (v : Version) : Offense → Bool
  | .dwiChild => v.atLeast .v2019
  | .boatingChild => v.atLeast .v2023
  | o => inB o

/-- (b)(1), one § 49.08 prior: from H.B. 2250 (2001). -/
def s4909b1In (v : Version) (d : Day) (x : Case) (literalD : Bool := false) : Bool :=
  v.atLeast .v2001 && inBIn v x.offense && 1 ≤ (countsIn v d x literalD).1

/-- (b)(2): from 2001, "two times of any other offense"; before, "two times of
an offense relating to" the four kinds of operating, which § 49.08 offenses are. -/
def s4909b2In (v : Version) (d : Day) (x : Case) (literalD : Bool := false) : Bool :=
  inBIn v x.offense &&
    (if v.atLeast .v2001 then 2 ≤ (countsIn v d x literalD).2
     else 2 ≤ (countsIn v d x literalD).1 + (countsIn v d x literalD).2)

def s4909bIn (v : Version) (d : Day) (x : Case) (literalD : Bool := false) : Bool :=
  s4909b1In v d x literalD || s4909b2In v d x literalD

/-- (a): "one time", read as exactly once as in `s4909a`. Before 2001 (a) did
not yield to (b); with one prior (b) cannot be met in `v2000`, so the yield
changes nothing there. -/
def s4909aIn (v : Version) (d : Day) (x : Case) (literalD : Bool := false) : Bool :=
  inA x.offense && (countsIn v d x literalD).1 + (countsIn v d x literalD).2 == 1 &&
    !s4909bIn v d x literalD

/-- § 49.04(d): from H.B. 1199 (2011). -/
def s4904dIn (v : Version) (x : Case) : Bool := v.atLeast .v2011 && s4904d x

/-- § 49.04(e): from S.B. 826 (2025). -/
def s4904eIn (v : Version) (x : Case) : Bool := v.atLeast .v2025 && s4904e x

/-- § 49.04(b): "Except as provided by" (c), from 2011 (d), from 2025 (e),
"and Section 49.09". -/
def s4904bIn (v : Version) (d : Day) (x : Case) (literalD : Bool := false) : Bool :=
  x.offense == .dwi && !(s4904c x || s4904dIn v x || s4904eIn v x ||
    s4909aIn v d x literalD || s4909bIn v d x literalD)

def s49045bIn (v : Version) (x : Case) : Bool := v.atLeast .v2003 && s49045b x
def s49061bIn (v : Version) (x : Case) : Bool := v.atLeast .v2023 && s49061b x

def s4905bIn (v : Version) (d : Day) (x : Case) (literalD : Bool := false) : Bool :=
  x.offense == .flying && !(s4909aIn v d x literalD || s4909bIn v d x literalD)
def s4906bIn (v : Version) (d : Day) (x : Case) (literalD : Bool := false) : Bool :=
  x.offense == .boating && !(s4909aIn v d x literalD || s4909bIn v d x literalD)
def s49065bIn (v : Version) (d : Day) (x : Case) (literalD : Bool := false) : Bool :=
  x.offense == .amusement && !(s49065c x || s4909aIn v d x literalD || s4909bIn v d x literalD)

/-- "A person described by Subsection (b-1)": from 2017 as `describedByB1`;
from 2007 to 2017 (b-1) named "a peace officer, a firefighter, or emergency
medical services personnel while in the actual discharge of an official duty",
and no judge. -/
def describedByB1In (v : Version) (x : Case) : Bool :=
  if v.atLeast .v2017 then describedByB1 x
  else (x.victimFirefighterOrEms || (x.victimPeaceOfficerOrJudge && !x.victimIsJudge)) && x.victimOnDuty

/-- (b-1) as H.B. 1212 (2007) wrote it, second degree for all three kinds of
victim; (b-1)(1) from H.B. 2908 (2017). -/
def s4909b_1_1In (v : Version) (x : Case) : Bool :=
  v.atLeast .v2007 &&
    (if v.atLeast .v2017 then s4909b_1_1 x else x.offense == .assault && describedByB1In v x)

/-- (b-1)(2), first degree for an officer or judge: from H.B. 2908 (2017). -/
def s4909b_1_2In (v : Version) (x : Case) : Bool := v.atLeast .v2017 && s4909b_1_2 x

/-- (b-4): from H.B. 1199 (2011). -/
def s4909b_4In (v : Version) (x : Case) : Bool := v.atLeast .v2011 && s4909b_4 x

/-- § 49.07(c). Before H.B. 1212 (2007) it had no "Except as provided by
Section 49.09", but then nothing in § 49.09 graded intoxication assault. -/
def s4907cIn (v : Version) (x : Case) : Bool :=
  x.offense == .assault && !(s4909b_1_1In v x || s4909b_1_2In v x || s4909b_4In v x)

/-- (b-2): from H.B. 1212 (2007) the death of "a person described by
Subsection (b-1)"; from 2025 the two texts of `s4909b_2`. -/
def s4909b_2In (v : Version) (x : Case) : Bool :=
  if v.atLeast .v2025 then s4909b_2 x
  else x.offense == .manslaughter && v.atLeast .v2007 && describedByB1In v x

def s4908bIn (v : Version) (x : Case) : Bool := x.offense == .manslaughter && !s4909b_2In v x

/-- §§ 49.04–49.09 in version `v`, for an offense committed on `d`, read as
`applies` reads the current text. -/
def appliesIn (v : Version) (d : Day) (x : Case) (literalD : Bool := false) : Grade → Bool
  | .classC => false
  | .classB => s4904bIn v d x literalD || s4904c x || s4905bIn v d x literalD ||
      s4906bIn v d x literalD || s49065bIn v d x literalD || s49065c x
  | .classA => s4904dIn v x || s4909aIn v d x literalD
  | .stateJail => s4904eIn v x || s49045bIn v x || s49061bIn v x
  | .third => s4909bIn v d x literalD || s4907cIn v x
  | .second => s4909b_1_1In v x || s4909b_4In v x || s4908bIn v x
  | .first => s4909b_1_2In v x || s4909b_2In v x
  | .capital => false

/-- The grade in version `v`, taking the highest, as `grade` does. -/
def gradeIn (v : Version) (d : Day) (x : Case) (literalD : Bool := false) : Grade :=
  if appliesIn v d x literalD .first then .first
  else if appliesIn v d x literalD .second then .second
  else if appliesIn v d x literalD .third then .third
  else if appliesIn v d x literalD .stateJail then .stateJail
  else if appliesIn v d x literalD .classA then .classA
  else .classB

/-- The grade as the text stood on the day the offense was committed. `none`
before 1 January 2000 (not modelled) and for an offense that did not yet exist
(§ 49.045 before 1 September 2003, § 49.061 before 1 September 2023). -/
def gradeOn (committed : Day) (x : Case) (literalD : Bool := false) : Option Grade :=
  (versionOn committed).bind fun v =>
    if x.offense.inForce v then some (gradeIn v committed x literalD) else none

/-- Whether a clause is met, as the text stood on the day of the offense. -/
def clauseOn (committed : Day) (clause : Version → Bool) : Option Bool :=
  (versionOn committed).map clause

/-- § 49.04(d) on the day of the offense. -/
def s4904dOn (committed : Day) (x : Case) : Option Bool := clauseOn committed (s4904dIn · x)
/-- § 49.09(a) on the day of the offense. -/
def s4909aOn (committed : Day) (x : Case) : Option Bool := clauseOn committed (s4909aIn · committed x)
/-- § 49.09(b)(2) on the day of the offense. -/
def s4909b2On (committed : Day) (x : Case) : Option Bool := clauseOn committed (s4909b2In · committed x)

/-- The latest version is the text §§ 2–3 read, for every offense date and
every set of facts: the fields only the dated rules read (`record`,
`priorDeferred`, `victimIsJudge`) change nothing there. -/
theorem appliesIn_current (d : Day) (x : Case) (g : Grade) :
    appliesIn .v2025 d x false g = applies x g := by
  rcases x with ⟨o⟩
  cases o <;> cases g <;> rfl

theorem gradeIn_current (d : Day) (x : Case) : gradeIn .v2025 d x = grade x := by
  simp [gradeIn, grade, appliesIn_current]

/-! ### What each act changed -/

/-- **H.B. 51 (2005) repealed the remoteness rule.** A DWI with a 1979 and a
1997 DWI conviction, the first with nothing in the ten years after it: a
Class A misdemeanor on 31 August 2005, a third-degree felony the next day. -/
theorem hb51_repeals_remoteness :
    let x : Case := { priorOther := 2, record :=
      [{ committed := date 1979 6 1, judgment := date 1979 8 17 },
       { committed := date 1997 1 1, judgment := date 1997 6 24 }] }
    gradeOn (date 2005 8 31) x = some .classA ∧ gradeOn (date 2005 9 1) x = some .third := by
  decide

/-- **H.B. 2250 (2001) measures from the end of the sentence.** A prior DWI
committed in March 1990, judgment in September 1990, two years' community
supervision: on 31 August 2001 the offense was more than ten years old and the
prior is not used (Class B); from 1 September 2001 the ten years run from the
discharge in 1992 and it is (Class A). -/
theorem hb2250_measures_from_release :
    let x : Case := { priorOther := 1, record :=
      [{ committed := date 1990 3 1, judgment := date 1990 9 1, released := date 1992 9 1 }] }
    gradeOn (date 2001 8 31) x = some .classB ∧ gradeOn (date 2001 9 1) x = some .classA := by
  decide

/-- **H.B. 2250 (2001) added (b)(1).** One prior intoxication manslaughter: a
Class A misdemeanor (one prior, (a)) the day before, third degree from it. -/
theorem hb2250_adds_b1 :
    gradeOn (date 2001 8 31) { priorManslaughter := 1 } = some .classA ∧
    gradeOn (date 2001 9 1) { priorManslaughter := 1 } = some .third := by decide

/-- **H.B. 1212 (2007).** Intoxication assault on an on-duty firefighter:
third degree, then second. -/
theorem hb1212_adds_b1 :
    let x : Case := { offense := .assault, victimFirefighterOrEms := true, victimOnDuty := true }
    gradeOn (date 2007 8 31) x = some .third ∧ gradeOn (date 2007 9 1) x = some .second := by
  decide

/-- **H.B. 1199 (2011).** An analysis of 0.15: Class B, then Class A. -/
theorem hb1199_adds_04d :
    gradeOn (date 2011 8 31) { analysisResult := 150 } = some .classB ∧
    gradeOn (date 2011 9 1) { analysisResult := 150 } = some .classA := by decide

/-- **H.B. 2908 (2017).** Intoxication assault on an on-duty peace officer:
second degree, then first. On an on-duty judge: third (no (b-1) named judges),
then first. -/
theorem hb2908_officers_and_judges :
    let o : Case := { offense := .assault, victimPeaceOfficerOrJudge := true, victimOnDuty := true }
    let j : Case := { o with victimIsJudge := true }
    gradeOn (date 2017 8 31) o = some .second ∧ gradeOn (date 2017 9 1) o = some .first ∧
    gradeOn (date 2017 8 31) j = some .third ∧ gradeOn (date 2017 9 1) j = some .first := by
  decide

/-- **H.B. 3582 (2019).** DWI with a child passenger and two priors: a state
jail felony, then third degree. Two priors of which one is a deferred
adjudication: Class A (one conviction), then third degree. -/
theorem hb3582_child_passenger_and_deferred :
    gradeOn (date 2019 8 31) { offense := .dwiChild, priorOther := 2 } = some .stateJail ∧
    gradeOn (date 2019 9 1) { offense := .dwiChild, priorOther := 2 } = some .third ∧
    gradeOn (date 2019 8 31) { priorOther := 2, priorDeferred := 1 } = some .classA ∧
    gradeOn (date 2019 9 1) { priorOther := 2, priorDeferred := 1 } = some .third := by decide

/-- **H.B. 1163 (2023)** created § 49.061; **S.B. 45 (2003)** § 49.045. -/
example : gradeOn (date 2023 8 31) { offense := .boatingChild } = none ∧
    gradeOn (date 2023 9 1) { offense := .boatingChild } = some .stateJail ∧
    gradeOn (date 2003 8 31) { offense := .dwiChild } = none ∧
    gradeOn (date 2003 9 1) { offense := .dwiChild } = some .stateJail := by decide

/-- **S.B. 826 and S.B. 745 (2025).** A DWI in an active school crossing zone:
Class B, then a state jail felony. Two deaths in one intoxication manslaughter:
second degree, then first. -/
theorem acts_of_2025 :
    let z : Case := { inSchoolCrossingZone := true, reducedLimitApplies := true }
    let m : Case := { offense := .manslaughter, deaths := 2 }
    gradeOn (date 2025 8 31) z = some .classB ∧ gradeOn (date 2025 9 1) z = some .stateJail ∧
    gradeOn (date 2025 8 31) m = some .second ∧ gradeOn (date 2025 9 1) m = some .first := by
  decide

/-- **Former (e)(1)'s "final conviction under Subsection (d)" decides the
grade.** The 1979 and 1997 convictions of `hb51_repeals_remoteness` in May
2003: Class A if (e) reaches every final conviction, third degree if it reaches
only those (d) speaks of, on or after 1 September 1994. -/
theorem literal_d_matters :
    let x : Case := { priorOther := 2, record :=
      [{ committed := date 1979 6 1, judgment := date 1979 8 17 },
       { committed := date 1997 1 1, judgment := date 1997 6 24 }] }
    gradeOn (date 2003 5 3) x = some .classA ∧
    gradeOn (date 2003 5 3) x (literalD := true) = some .third := by
  decide

/-- An intervening conviction saves a remote one: in 2000, priors committed
in 1983 and 1990 count if another was committed within the ten years before. -/
example :
    let p1 : Prior := { committed := date 1983 11 23, judgment := date 1984 1 17 }
    let p2 : Prior := { committed := date 1990 5 2, judgment := date 1990 8 10 }
    let p3 : Prior := { committed := date 1996 6 1, judgment := date 1997 2 17, alleged := false }
    gradeOn (date 2000 6 24) { priorOther := 2, record := [p1, p2] } = some .classB ∧
    gradeOn (date 2000 6 24) { priorOther := 2, record := [p1, p2, p3] } = some .third := by
  decide

/-- Two convictions with the same dates and flags (two victims of one crash,
entered the same day) are still two: each is the other's intervening conviction,
and neither is barred. One such conviction alone is. -/
example :
    let p : Prior := { committed := date 1990 1 1, judgment := date 1990 6 1 }
    gradeOn (date 2004 1 1) { priorOther := 2, record := [p, p] } = some .third ∧
    gradeOn (date 2004 1 1) { priorOther := 1, record := [p] } = some .classB := by decide

/-- Before 1 January 2000 no version is modelled. -/
example : gradeOn (date 1999 12 31) {} = none := by decide

/-- The cited sections whose amendments since 1 January 2000 the dated rules
(`gradeOn`, `s4904dOn`, `s4909aOn`, `s4909b2On`) account for, so that a case
checked with them is not stale because one of these changed:

* §§ 49.04 and 49.09: every act in the table of § 4 was read; those that
  touch only the interlock subsection ((g), later (h)) change nothing modelled.
* §§ 49.045, 49.061, 49.065: created in 2003, 2023, 2000 and not amended since.
* §§ 49.05, 49.06: not amended since 1994.
* §§ 49.07, 49.08: amended only by H.B. 1212 (2007), a `Version`.

The definitions and punishment ranges also cited (§§ 1.07, 49.01, ch. 12, the
Transportation, Health and Safety, Government Code and Code of Criminal
Procedure sections) are not accounted for: the dated rules give grades. -/
def versioned : List (Code × String) :=
  [(.PE, "49.04"), (.PE, "49.045"), (.PE, "49.05"), (.PE, "49.06"), (.PE, "49.061"),
   (.PE, "49.065"), (.PE, "49.07"), (.PE, "49.08"), (.PE, "49.09")]

namespace CaseLaw

/-- `grade` and `grade_is_highest`; the witnesses `c_and_d_give_two_grades`,
`school_zone_and_one_prior`, `officer_in_vegetative_state`. -/
def whichGradeGoverns : OpenQuestion where
  sections := [(.PE, "49.04"), (.PE, "49.045"), (.PE, "49.061"), (.PE, "49.09")]
  question := "When the clauses give more than one grade for the same facts (for example \
    § 49.04(c) and (d), § 49.04(e) and § 49.09(a), or § 49.09(b-1)(2) and (b-4)), which grade governs?"
  assumed := "The highest grade any met clause gives (`grade`)."

/-- `s4909b1`, `grade`; the witness `b1_one_time_matters`. -/
def b1OneTime : OpenQuestion where
  sections := [(.PE, "49.09")]
  question := "Does § 49.09(b)(1) 'previously been convicted ... one time of an offense under \
    Section 49.08' reach a person with two or more such prior convictions?"
  assumed := "Yes: 'one time' means at least once (`s4909b1` with `exactly := false`)."

/-- `s4909b2`, `grade`, `priorBand`. -/
def b2TwoTimes : OpenQuestion where
  sections := [(.PE, "49.09")]
  question := "Does § 49.09(b)(2) 'two times of any other offense' reach a person with three \
    or more such prior convictions?"
  assumed := "Yes: 'two times' means two or more (`s4909b2`)."

/-- `priors`, and through it `s4909a` and `s4909b_2_second`. -/
def otherStateManslaughterCounts : OpenQuestion where
  sections := [(.PE, "49.09")]
  question := "Does a prior conviction under another state's law substantially similar to \
    § 49.08 count as an offense 'relating to the operating of a motor vehicle while intoxicated' \
    for § 49.09(a) and the second (b-2)(2), given that (c)(1)(F) reaches only laws that prohibit \
    operating while intoxicated?"
  assumed := "Yes: it is counted with the other priors (`priors`)."

/-- `s4909b_1_1`. -/
def b1OneOnDutyIsVictim : OpenQuestion where
  sections := [(.PE, "49.09")]
  question := "In § 49.09(b-1)(1), does 'while in the actual discharge of an official duty' \
    describe the firefighter or EMS victim (as (b-1)(2) says expressly for officers and judges)?"
  assumed := "Yes: the victim must be on duty (`s4909b_1_1`)."

/-- `describedByB1`, `s4909b_2`; the witness `described_by_b1_is_open`. -/
def describedByB1IncludesDuty : OpenQuestion where
  sections := [(.PE, "49.09")]
  question := "Does 'a person described by Subsection (b-1)' in § 49.09(b-2)(1) include the \
    condition that the person was in the actual discharge of an official duty, or only the kind \
    of person?"
  assumed := "It includes the on-duty condition (`describedByB1`, not `describedByB1StatusOnly`)."

/-- `s4909b_2`, `s4908b`; the witness `b2_versions_differ`. -/
def twoB2s : OpenQuestion where
  sections := [(.PE, "49.09"), (.GV, "311.025")]
  question := "§ 49.09 prints two different subsections labelled (b-2). Are both in force, each \
    a sufficient condition for first-degree intoxication manslaughter?"
  assumed := "Both are given effect as alternatives, harmonized under GV § 311.025(b) (`s4909b_2`)."

/-- `minHours`; the witness `minimum_carryover_is_open`. -/
def minimumCarryover : OpenQuestion where
  sections := [(.PE, "49.04")]
  question := "When § 49.04(d) makes a DWI with an open container a Class A misdemeanor, does the \
    six-day minimum of § 49.04(c) still apply?"
  assumed := "No: only the minimum stated with the governing grade applies (`minHours`, not \
    `carriedMinHours`)."

theorem whichGradeGoverns_settled : Settled whichGradeGoverns := sorry

def b1OneTime_statute : StatuteAnswer b1OneTime where
  citation := "Tex. Penal Code § 49.09(b)(1)"
  code := .PE
  sect := "49.09"
  words := "one time of an offense under Section 49.08 or an offense under the laws of another state"
  holding := "A person convicted twice has been convicted one time. The words state a minimum, not an \
    exact count, so further § 49.08 priors do not defeat the third-degree grade."
  changed := false

def b2TwoTimes_statute : StatuteAnswer b2TwoTimes where
  citation := "Tex. Penal Code § 49.09(b)(2)"
  code := .PE
  sect := "49.09"
  words := "two times of any other offense relating to the operating of a motor vehicle while \
    intoxicated"
  holding := "A person with three or more such priors has been convicted two times. Nothing says \
    'exactly', so additional priors do not remove the enhancement."
  changed := false

theorem otherStateManslaughterCounts_settled : Settled otherStateManslaughterCounts := sorry
theorem b1OneOnDutyIsVictim_settled : Settled b1OneOnDutyIsVictim := sorry
theorem describedByB1IncludesDuty_settled : Settled describedByB1IncludesDuty := sorry

def twoB2s_statute : StatuteAnswer twoB2s where
  citation := "Tex. Gov't Code § 311.025(b); Tex. Penal Code §§ 1.05(b), 49.09(b-2)"
  code := .GV
  sect := "311.025"
  words := "if amendments to the same statute are enacted at the same session of the legislature, one \
    amendment without reference to another, the amendments shall be harmonized, if possible, \
    so that effect may be given to each."
  holding := "§ 1.05(b) applies §§ 311.021 through 311.032 to the Penal Code. Each 2025 (b-2) states \
    sufficient conditions for first-degree intoxication manslaughter and neither says 'only', \
    so both can be given effect as alternatives."
  changed := false

theorem minimumCarryover_settled : Settled minimumCarryover := sorry

/-- `finalUnderD`, `gradeOn`; the witness `literal_d_matters`. -/
def remoteFinalUnderD : OpenQuestion where
  sections := [(.PE, "49.09")]
  question := "Did former § 49.09(e)(1) (before 1 September 2005), 'the conviction was a final \
    conviction under Subsection (d)', reach convictions entered before 1 September 1994, of which \
    (d) does not speak?"
  assumed := "Yes: any final conviction, as Weaver v. State (2002) and Ex parte Sparks (2006) \
    applied it (`finalUnderD` with `literalD := false`)."

/-- `barred2001`. -/
def withinTenYearsOf : OpenQuestion where
  sections := [(.PE, "49.09")]
  question := "Under former § 49.09(e)(3) (2001–2005), is a conviction 'within 10 years of the \
    latest date under Subdivision (2)' one entered in the ten years after that date, or also one \
    entered before it (for example while the person was still on community supervision)?"
  assumed := "Another conviction entered from the prior's judgment up to ten years after the latest \
    date (`barred2001`)."

/-- *Getts* held a 1984 conviction barred by former (e) as H.B. 2250 (2001)
wrote it, finding (e)(1) met because it was a final conviction, over the
dissent's (and the State's) point that (d) speaks only of convictions on or
after 1 September 1994. -/
def remoteFinalUnderD_ruling : Ruling remoteFinalUnderD where
  citation := "Getts v. State, 155 S.W.3d 153, 156-57 (Tex. Crim. App. 2005)"
  opinion := 2334456
  court := .highest
  words := "Under the statute, all three conditions must be met for the conviction to be unavailable for enhancement. Otherwise, the conviction is available for enhancement. In this case, all three conditions are met: (1) The 1984 conviction is a final conviction. ... Because all three conditions are met, the 1984 conviction is unavailable for enhancement."
  holding := "Yes. Former § 49.09(e)(1)'s 'final conviction under Subsection (d)' is met by any final conviction, including one entered before 1 September 1994: the Court of Criminal Appeals held a 1984 DWI conviction barred by (e), finding condition (1) met because it was a final conviction; that finding was necessary to the judgment and rejects, without discussing it, the literal reading pressed by the State and the dissent that (e) never reaches convictions (d) does not speak of. The phrase was the same in the 2000 and 2001 texts of (e)."
  changed := false
  currency := "The question concerns only former § 49.09(e), as modelled from 1 January 2000 to 31 August 2005. H.B. 51 (2005) repealed (e) prospectively; later amendments to § 49.09 (2007, 2011, 2015, 2017, 2019, 2023, 2025) do not touch it. Subsection (d), to which (e)(1) referred, still speaks only of convictions on or after 1 September 1994, as it did when Getts was decided. The ruling governs `gradeOn` for offenses committed before 1 September 2005."
theorem withinTenYearsOf_settled : Settled withinTenYearsOf := sorry

end CaseLaw

end TxLaw.Rules.PE.DwiGrading
