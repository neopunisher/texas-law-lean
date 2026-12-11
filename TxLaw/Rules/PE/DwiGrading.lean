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
(b) controls: it names §§ 49.045 and 49.061 expressly, the notes show each was
put there by the Act that created the section (2003 ch. 787; 2023 ch. 813),
and the listing would do nothing otherwise; Government Code § 311.026(b) points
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

end TxLaw.Rules.PE.DwiGrading
