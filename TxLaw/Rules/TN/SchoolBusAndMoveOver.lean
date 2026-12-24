import TxLaw.Rules.Core

/-!
# Transportation Code §§ 545.066 and 545.157: passing a stopped school bus, and "move over"

Written from the official text as downloaded (current through the 89th
Legislature, 2025). Modelled:
* § 545.066(a), (b), (f): when an operator must stop for a school bus and may
  proceed; (c): the punishment; (d): license suspension;
* § 545.157(a): the vehicles the section covers; (b): vacate the lane or slow
  down, and the speed of (b)(2); (c): the punishment; (d-1): license suspension;
* the five-year lookback shared by both (c)(1)s, under the Code Construction Act,
  which Transportation Code § 1.002 applies: a "year" is 12 consecutive months
  (Gov't Code § 311.005(12)), counted under § 311.014(c), which says where the
  period "ends"; § 311.014(b)'s weekend-and-holiday extension is modelled as an
  alternative (`within5b`) and not applied by default (see `CaseLaw`);
* "bodily injury" and "serious bodily injury" as Penal Code § 1.07(a)(8), (46)
  define them. § 1.07(a) speaks "In this code"; the definitions reach these
  Transportation Code offenses through Penal Code § 1.03(b) (Titles 1–3 "apply
  to offenses defined by other laws");
* § 542.404(a)–(b): both sections are offenses under Subtitle C and not among its
  exceptions, so their fines double in a construction or maintenance work zone
  (§ 472.022(e)(2)) when workers are present, the maximum fine of a Class A
  misdemeanor or state jail felony included (`gradeMaxFine`).

The two sections share their fine bands and their ladder (fine, repeat fine,
Class A, state jail felony) but not their triggers, and the differences are
stated with witnesses: serious bodily injury against bodily injury
(`injury_thresholds_differ`), "previously convicted under Subdivision (2)"
against "second or subsequent offense punishable under Subdivision (2)"
(`felony_triggers_differ`), and the suspension triggers
(`suspension_triggers_differ`).

What the text leaves open is stated rather than settled quietly: both (c)s can
give two punishments for one offense (`school_bus_gives_two_punishments`,
`move_over_gives_two_punishments`); § 545.157(c)(3) has two readings
(`c3_readings_differ`); § 311.014(b) can move the end of the lookback
(`weekend_extends_lookback`); § 542.404(a) speaks of "any written notice to appear
issued", which may or may not require that one was issued (`a404`). Each choice made
is recorded in `CaseLaw` at the end.

Not modelled: § 547.701 (the bus's signal equipment) beyond whether the signal
is operating; the equipment standards of §§ 547.105, 547.305, 547.702; the
definitions borrowed from other codes in § 545.157(a)(4)–(7) and (e); causation
("causes" in § 545.066(c)(2), "results in" in § 545.157(c)(2)), taken as one
fact; § 545.066(e) and § 545.157(d-2) (community service); § 545.157(d)
(prosecution under both sections); Penal Code § 12.35(c); when a prior
conviction became final; which days are legal holidays (a case supplies them);
the order of two offenses committed on the same day. This is a reading aid,
not legal advice.
-/

namespace TxLaw.Rules.TN.SchoolBusAndMoveOver

/-! ## 1. Types -/

/-- Harm to another. Penal Code § 1.07(a)(8), (46), applied to these offenses by
§ 1.03(b): serious bodily injury "means bodily injury that" is serious, so
`serious` is also bodily injury. -/
inductive Injury where
  | none | bodily | serious
  deriving DecidableEq, Repr

/-- An earlier offense under the same section. -/
structure Prior where
  /-- The day the offense was committed. (c)(1) of each section, § 545.066(d),
  § 545.157(c)(3) -/
  committed : Day
  /-- Injury to another caused by, or resulting from, that offense, which decides
  whether it was punishable under (c)(2) of its section (`Prior.under2_066`,
  `Prior.under2_157`). § 545.066(c)(3), § 545.157(c)(3) -/
  injury : Injury := .none
  /-- The day the person was convicted of it, if convicted. § 545.066(c)(3) "has been
  previously convicted"; § 545.157(d-1) "shown on the trial ... has previously been
  convicted". Not tied to `committed`: the text asks when the conviction came, not
  when the earlier offense was committed. -/
  convicted : Option Day := none
  deriving DecidableEq, Repr

/-- Where and when the offense was committed, as § 542.404(a) asks, with the
"construction or maintenance work zone" that § 542.404(b) takes from
§ 472.022(e)(2). The default is no work zone. -/
structure WorkZone where
  /-- § 472.022(e)(2)(A): a portion of a highway or street "where highway
  construction or maintenance is being undertaken, other than mobile operations" -/
  underWork : Bool := false
  /-- § 472.022(e)(2)(B)(i): marked by signs "indicating that it is a construction
  or maintenance work zone" -/
  signsZone : Bool := false
  /-- § 472.022(e)(2)(B)(ii): signs "indicating where the zone begins and ends" -/
  signsBounds : Bool := false
  /-- § 472.022(e)(2)(B)(iii): signs "stating: 'Fines double when workers present.'" -/
  signsDouble : Bool := false
  /-- § 542.404(a): "when workers are present" -/
  workersPresent : Bool := false
  /-- § 542.404(a): "any written notice to appear issued for the offense states on
  its face that workers were present". `none`: no notice was issued; `some b`: one
  was, and `b` says whether it states that. -/
  notice : Option Bool := none
  deriving DecidableEq, Repr

/-- The offense being punished, under either section. -/
structure Case where
  /-- The day it was committed. (c)(1) -/
  committed : Day
  /-- The day of its trial, against which "previously convicted" is measured
  (`CaseLaw.previouslyConvictedWhen`). The default is the day of the offense; set it
  when a conviction came between the offense and the trial. -/
  trial : Day := committed
  /-- Earlier offenses under the same section. (c)(1), (c)(3) -/
  priors : List Prior := []
  /-- Injury to another caused by, or resulting from, the offense. (c)(2) -/
  injury : Injury := .none
  /-- The work-zone facts of § 542.404(a). -/
  workZone : WorkZone := {}
  deriving DecidableEq, Repr

/-- § 545.066(c)(2): the earlier offense was punishable under it, "if the person
causes serious bodily injury to another". -/
def Prior.under2_066 (p : Prior) : Bool := p.injury == .serious

/-- § 545.157(c)(2): the earlier offense was punishable under it, "if the offense
results in bodily injury to another". -/
def Prior.under2_157 (p : Prior) : Bool := p.injury != .none

/-- Convicted of the earlier offense before the trial of the present one. -/
def Prior.convictedBefore (p : Prior) (trial : Day) : Bool := p.convicted.any (· < trial)

/-- What a subdivision of (c) sets: a fine range in cents, or a Penal Code grade. -/
inductive Punishment where
  | fine (lo hi : Cents)
  | grade (g : Grade)
  deriving DecidableEq, Repr

/-- Order of seriousness of the four punishments the two (c)s use. Once § 542.404
doubles them, both fine bands start at $1,000 or more and so rank 1: in a work zone
the rank does not tell the first-offense fine from the repeat fine. -/
def Punishment.rank : Punishment → Nat
  | .fine lo _ => if lo < 1_000_00 then 0 else 1
  | .grade g => g.rank

/-- How two separate roadways are kept apart, for § 545.066(f). -/
inductive Separation where
  | none
  /-- (f)(2): "separated only by a left turn lane" -/
  | leftTurnLane
  /-- (f)(1): "an intervening space on which operation of vehicles is not permitted" -/
  | noVehicleSpace
  /-- (f)(1): "a physical barrier" -/
  | barrier
  /-- (f)(1): "a clearly indicated dividing section constructed to impede vehicular traffic" -/
  | dividingSection
  deriving DecidableEq, Repr

/-- An operator approaching a stopped school bus. § 545.066(a)–(b) -/
structure BusStop where
  /-- (a): the bus is "stopped on the highway to receive or discharge a student" -/
  stoppedForStudent : Bool := true
  /-- (a)(1): "operating a visual signal as required by Section 547.701" -/
  signalOn : Bool := true
  /-- (b), (f) -/
  separation : Separation := .none
  /-- (b)(1): the bus "is on a different roadway" -/
  differentRoadway : Bool := false
  /-- (b)(2): "a controlled-access highway" -/
  controlledAccess : Bool := false
  /-- (b)(2)(A): stopped "in a loading zone that is a part of or adjacent to the highway" -/
  loadingZone : Bool := false
  /-- (b)(2)(B): stopped "where pedestrians are not permitted to cross the roadway" -/
  noPedestrianCrossing : Bool := false
  /-- (a)(2)(A): "the school bus resumes motion" -/
  busMoving : Bool := false
  /-- (a)(2)(B): "signaled by the bus driver to proceed" -/
  driverWaved : Bool := false
  deriving DecidableEq, Repr

/-- The kinds of vehicle in § 545.157(a)(1)–(8). Each kind includes the use or
purpose its subdivision names (for example (a)(7), "for the purpose of removing
an animal or animal carcass from a roadway"). -/
inductive Kind where
  | emergency | towTruck | highwayWork | utility | solidWaste | tollEntity
  | animalControl | parkingEnforcement
  deriving DecidableEq, Repr

/-- The vehicle the operator approaches. § 545.157(a) -/
structure Vehicle where
  kind : Kind
  /-- (a)(1), (2), (5): "stationary" -/
  stationary : Bool := true
  /-- "using visual signals" (or, for (a)(2), "equipment") meeting the standard
  the subdivision names. Not asked by (a)(5). -/
  signals : Bool := true
  /-- (a)(3): "separated from the roadway by a traffic control channelizing device" -/
  channelized : Bool := false
  /-- (a)(5): operated in connection with removing waste or recyclables "from a
  location adjacent to the highway" -/
  collecting : Bool := true
  deriving DecidableEq, Repr

/-- An operator approaching a covered vehicle. § 545.157(b) -/
structure Approach where
  /-- (b): "unless otherwise directed by a police officer" -/
  officerDirected : Bool := false
  /-- (b)(1): lanes "traveling in the direction of the vehicle" -/
  lanes : Nat := 1
  /-- (b)(1): the operator vacated the lane closest to the vehicle -/
  vacated : Bool := false
  /-- (b)(2): posted speed limit, miles per hour -/
  limit : Nat
  /-- (b)(2): the operator's speed, miles per hour -/
  speed : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### The five-year lookback, (c)(1) of each section -/

/-- "Five years": by § 311.005(12) a year "means 12 consecutive months", so 60
months, counted by Gov't Code § 311.014(c): "the period ends on the same numerical
day in the concluding month", or on the last day of that month if it is shorter. -/
def fiveYearsAfter (x : Day) : Day := plusMonths x 60

/-- (c)(1): "committed within five years of the date on which the most recent
preceding offense was committed". The last day is inside the period: under
§ 311.014(c) the period "ends on" it. **A choice:** § 311.014(b)'s extension past
a weekend or holiday is not applied here (see `within5b`): its words reach "any
period", but it is shaped for a last day on which something is to be done, and
the lookback is not such a period. Recorded in `CaseLaw.holidayExtension`. -/
def within5 (earlier later : Day) : Bool :=
  later ≤ fiveYearsAfter earlier

/-- Gov't Code § 311.014(b): "If the last day of any period is a Saturday, Sunday,
or legal holiday, the period is extended to include the next day that is not".
`hol` says which days are legal holidays; looks up to 31 days ahead. -/
def extendEnd (hol : Holidays) (x : Day) : Day := x.rollPast fun d => isWeekend d || hol d

/-- The lookback with § 311.014(b) applied, looking up to 31 days past its end. -/
def within5b (hol : Holidays) (earlier later : Day) : Bool :=
  later ≤ extendEnd hol (fiveYearsAfter earlier)

/-- A prior offense "preceding" this one: committed on an earlier date.
**A choice** of model, not of reading: dates are kept to the day, so of two
offenses on the same day neither precedes the other, though the words would
count the earlier one. Listed under Not modelled; no question for the courts. -/
def preceding (k : Case) (p : Prior) : Bool := p.committed < k.committed

/-- (c)(1): "the most recent preceding offense". -/
def mostRecent (cur : Day) : List Prior → Option Prior
  | [] => none
  | p :: ps =>
    let r := mostRecent cur ps
    if p.committed < cur then
      match r with
      | none => some p
      | some q => if p.committed ≤ q.committed then some q else some p
    else r

/-- (c)(1) of both sections: "a second or subsequent offense ... committed within
five years of the date on which the most recent preceding offense was committed".
The text speaks of offenses, not convictions, for the earlier one. § 545.066(c)(1)
says "under this section"; § 545.157(c)(1) does not. **A choice:** for § 545.157
too, the preceding offense is one under that section, since (c) opens "An offense
under this section is" and its exceptions describe that offense. Recorded in
`CaseLaw.priorsSameSection`. -/
def c1 (k : Case) : Bool :=
  match mostRecent k.committed k.priors with
  | none => false
  | some q => within5 q.committed k.committed

/-! ### § 545.066: passing a school bus -/

/-- § 545.066(f)(1): separate roadways "only if" separated by a no-vehicle space,
a barrier, or a dividing section; (f)(2): "not ... only by a left turn lane". -/
def f066 (s : Separation) : Bool :=
  match s with
  | .noVehicleSpace | .barrier | .dividingSection => true
  | .none | .leftTurnLane => false

/-- § 545.066(a)(1): "shall stop before reaching the school bus when the bus is
operating a visual signal". -/
def a066_1 (b : BusStop) : Bool := b.stoppedForStudent && b.signalOn

/-- § 545.066(b): on a highway "having separate roadways", no stop is required
(1) "for a school bus that is on a different roadway", or (2) on a
controlled-access highway, for a bus stopped in a loading zone where pedestrians
may not cross. -/
def b066 (b : BusStop) : Bool :=
  f066 b.separation &&
    (b.differentRoadway || (b.controlledAccess && b.loadingZone && b.noPedestrianCrossing))

/-- § 545.066(a)(1) with the exceptions of (b). -/
def mustStop (b : BusStop) : Bool := a066_1 b && !b066 b

/-- § 545.066(a)(2): "may not proceed until" (A) the bus resumes motion, (B) the
driver signals, or (C) "the visual signal is no longer actuated". -/
def a066_2 (b : BusStop) : Bool := b.busMoving || b.driverWaved || !b.signalOn

/-- § 545.066(c), opening words: "a fine of not less than $500 or more than $1,250". -/
def baseFine : Punishment := .fine 500_00 1_250_00

/-- (c)(1) of each section: "not less than $1,000 or more than $2,000". -/
def repeatFine : Punishment := .fine 1_000_00 2_000_00

/-! ### § 542.404: the doubled fine in a work zone -/

/-- § 472.022(e)(2): a "construction or maintenance work zone" is (A) under work
and (B) marked by all three signs. -/
def zone472 (z : WorkZone) : Bool := z.underWork && z.signsZone && z.signsBounds && z.signsDouble

/-- § 542.404(a): committed in such a zone "when workers are present and any written
notice to appear issued for the offense states on its face that workers were
present". **A choice:** "any written notice ... issued" conditions only a notice
that exists, so where none was issued (`notice = none`) the fine still doubles.
Recorded in `CaseLaw.noNoticeIssued`. No exception applies: the section leaves out
Chapters 548 and 552 and §§ 545.412 and 545.413 only, and (c) concerns speed
limits. -/
def a404 (z : WorkZone) : Bool := zone472 z && z.workersPresent && z.notice != some false

/-- § 542.404(a)(1)–(2): "the minimum fine ... is twice" and "the maximum fine ... is
twice" what it would be outside the zone. A fine band doubles at both ends; a grade
stays the same grade, and its maximum fine doubles (`gradeMaxFine`). -/
def in404 (z : WorkZone) (p : Punishment) : Punishment :=
  match p with
  | .fine lo hi => if a404 z then .fine (2 * lo) (2 * hi) else p
  | .grade _ => p

/-- The most an offense of grade `g` under either section may be fined, in dollars:
the Penal Code maximum (`maxFine`, §§ 12.21, 12.35(b)), doubled where § 542.404
applies, since (a)(2) reaches "the maximum fine applicable to the offense" whatever
its grade. A Class A misdemeanor and a state jail felony have no minimum fine for
(a)(1) to double. -/
def gradeMaxFine (z : WorkZone) (g : Grade) : Nat := if a404 z then 2 * maxFine g else maxFine g

/-- § 545.066(c)(2): "a Class A misdemeanor if the person causes serious bodily
injury to another". -/
def c066_2 (k : Case) : Bool := k.injury == .serious

/-- § 545.066(c)(3): "a state jail felony if the person has been previously
convicted under Subdivision (2)". Nothing about the present offense is asked.
**A choice:** "previously" is measured at the trial of the present offense
(`Prior.convicted`), as § 545.157(d-1) says expressly, not at the date the present
offense was committed. Recorded in `CaseLaw.previouslyConvictedWhen`. "Under
Subdivision (2)": the earlier offense caused serious bodily injury (`Prior.under2_066`). -/
def c066_3 (k : Case) : Bool := k.priors.any fun p => p.convictedBefore k.trial && p.under2_066

/-- The punishment under § 545.066(c), with the fine doubled where § 542.404(a)
applies. **A choice:** where more than one of (c)(1)–(3) applies, the most serious
governs. -/
def punish066 (k : Case) : Punishment :=
  in404 k.workZone <|
    if c066_3 k then .grade .stateJail
    else if c066_2 k then .grade .classA
    else if c1 k then repeatFine
    else baseFine

/-- § 545.066(d): suspension, "not longer than six months", may be ordered for "a
person convicted of a second or subsequent offense under this section". As
written, the earlier offense need not have ended in a conviction. -/
def d066 (k : Case) : Bool := k.priors.any (preceding k)

/-! ### § 545.157: passing certain vehicles -/

/-- § 545.157(a)(1)–(8): the vehicles the section "applies only to". Only (1),
(2) and (5) say "stationary"; (5) asks for no visual signals. -/
def a157 (v : Vehicle) : Bool :=
  match v.kind with
  | .emergency | .towTruck => v.stationary && v.signals
  | .highwayWork => !v.channelized && v.signals
  | .solidWaste => v.stationary && v.collecting
  | .utility | .tollEntity | .animalControl | .parkingEnforcement => v.signals

/-- § 545.157(b)(1): "vacate the lane closest to the vehicle when driving on a
highway with two or more lanes traveling in the direction of the vehicle". -/
def b1 (a : Approach) : Bool := 2 ≤ a.lanes && a.vacated

/-- § 545.157(b)(2): the highest speed allowed. (A) "20 miles per hour less than
the posted speed limit when the posted speed limit is 25 miles per hour or
more"; (B) "five miles per hour when the posted speed limit is less than 25". -/
def b2 (limit : Nat) : Nat := if 25 ≤ limit then limit - 20 else 5

/-- § 545.157(b): the operator "shall: (1) vacate ...; or (2) slow": either duty
complies. "Unless otherwise directed by a police officer": where an officer
directs otherwise, (b)'s two duties give way to the direction; this file assumes
the direction was obeyed and models no duty in its place. -/
def complies (a : Approach) : Bool := a.officerDirected || b1 a || a.speed ≤ b2 a.limit

/-- § 545.157(c)(2): "a Class A misdemeanor if the offense results in bodily
injury to another". Serious bodily injury is bodily injury. -/
def c157_2 (k : Case) : Bool := k.injury != .none

/-- § 545.157(c)(3): "a state jail felony for a second or subsequent offense
punishable under Subdivision (2)". **A choice:** the present offense is punishable
under (2) and some offense under the section precedes it, of any kind. Why: in
(c)(1) the same words "a second or subsequent offense" are followed by a modifier
("committed within five years of ... the most recent preceding offense") that can
only describe the present offense, so read in parallel "punishable under
Subdivision (2)" describes the present offense too. The other parse,
"a second or subsequent [offense punishable under (2)]", is `c157_3both`.
Recorded in `CaseLaw.secondOffenseUnder2`. -/
def c157_3 (k : Case) : Bool := c157_2 k && k.priors.any (preceding k)

/-- The other reading of (c)(3): an earlier offense must also have been
punishable under (2). -/
def c157_3both (k : Case) : Bool :=
  c157_2 k && k.priors.any fun p => preceding k p && p.under2_157

/-- The punishment under § 545.157(c), with § 542.404 and the same choice as
`punish066`. -/
def punish157 (k : Case) : Punishment :=
  in404 k.workZone <|
    if c157_3 k then .grade .stateJail
    else if c157_2 k then .grade .classA
    else if c1 k then repeatFine
    else baseFine

/-- § 545.157(d-1): suspension, "not to exceed six months", if "it is shown on the
trial of the offense that the person has previously been convicted of an offense
under this section". Timing is that of the conviction (`Prior.convictedBefore`), as for
`c066_3`. -/
def d1_157 (k : Case) : Bool := k.priors.any fun p => p.convictedBefore k.trial

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TN, "545.066"), (.TN, "545.157"), (.TN, "547.701"), (.TN, "541.302"),
   (.TN, "541.401"), (.TN, "541.001"), (.TN, "1.002"), (.TN, "542.301"), (.TN, "542.401"),
   (.GV, "311.005"), (.GV, "311.014"), (.PE, "1.07"), (.PE, "1.03"), (.PE, "12.21"),
   (.PE, "12.35"), (.TN, "542.404"), (.TN, "472.022")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The lookback -/

/-- Five years computed two ways agree: 60 months under § 311.014(c) is the same
month and day five calendar years on, cut back to the month's last day. -/
theorem fiveYearsAfter_eq (x : Day) :
    fiveYearsAfter x = ((Date.ofDay x).plusYears 5).toDay := by
  have m := (Date.valid_iff _).mp (Date.ofDay_spec x).1
  rw [fiveYearsAfter, plusMonths_eq, Date.plusYears_eq_plusMonths 5 ⟨m.1, m.2.1⟩]

/-- From a leap day the period ends on February 28. An offense on that day is
within five years; one on March 1 is not. -/
theorem leap_day_lookback :
    fiveYearsAfter (date 2024 2 29) = date 2029 2 28 ∧
    within5 (date 2024 2 29) (date 2029 2 28) = true ∧
    within5 (date 2024 2 29) (date 2029 3 1) = false := by
  decide

/-- § 311.014(b) only ever lengthens the lookback: whatever holidays are listed,
an offense within five years under `within5` is within them under `within5b`. -/
theorem within5_imp_within5b (hol : Holidays) (a b : Day) (h : within5 a b = true) :
    within5b hol a b = true :=
  decide_eq_true (Nat.le_trans (of_decide_eq_true h) (Day.le_rollPast _ _ _))

/-- **§ 311.014(b) can move the end of the lookback.** A prior offense on Sunday
2 June 2024: sixty months later is Saturday 2 June 2029. An offense on Monday
4 June 2029 is outside the period under § 311.014(c) alone (`within5`), and inside
it if (b) extends the period past the weekend (`within5b`); Tuesday is outside
either way, unless Monday is a legal holiday. -/
theorem weekend_extends_lookback :
    isWeekend (date 2029 6 2) = true ∧ isWeekend (date 2029 6 4) = false ∧
    within5 (date 2024 6 2) (date 2029 6 4) = false ∧
    within5b noHolidays (date 2024 6 2) (date 2029 6 4) = true ∧
    within5b noHolidays (date 2024 6 2) (date 2029 6 5) = false ∧
    within5b (· == date 2029 6 4) (date 2024 6 2) (date 2029 6 5) = true := by
  decide

/-- A later offense never has an earlier lookback end. -/
theorem fiveYearsAfter_mono (a b : Day) (h : a ≤ b) : fiveYearsAfter a ≤ fiveYearsAfter b :=
  plusMonths_mono (Nat.le_refl _) h

theorem mostRecent_none (cur : Day) (ps : List Prior) (h : mostRecent cur ps = none) :
    ∀ p ∈ ps, ¬ p.committed < cur := by
  induction ps with
  | nil => simp
  | cons p ps ih =>
    simp only [mostRecent] at h
    split at h
    · split at h
      · simp at h
      · split at h <;> simp at h
    · rename_i hp
      intro r hr
      rcases List.mem_cons.mp hr with rfl | hr
      · exact hp
      · exact ih h r hr

theorem mostRecent_spec (cur : Day) (ps : List Prior) (q : Prior)
    (h : mostRecent cur ps = some q) :
    q ∈ ps ∧ q.committed < cur ∧ ∀ p ∈ ps, p.committed < cur → p.committed ≤ q.committed := by
  induction ps generalizing q with
  | nil => simp [mostRecent] at h
  | cons p ps ih =>
    simp only [mostRecent] at h
    split at h
    · rename_i hp
      cases hr : mostRecent cur ps with
      | none =>
        rw [hr] at h
        cases h
        refine ⟨by simp, hp, ?_⟩
        intro r hr' hlt
        rcases List.mem_cons.mp hr' with rfl | hr'
        · exact Nat.le_refl _
        · exact absurd hlt (mostRecent_none cur ps hr r hr')
      | some q' =>
        rw [hr] at h
        obtain ⟨m', lt', all'⟩ := ih q' hr
        dsimp only at h
        split at h <;> cases h
        · rename_i hle
          refine ⟨List.mem_cons_of_mem _ m', lt', ?_⟩
          intro r hr' hlt
          rcases List.mem_cons.mp hr' with rfl | hr'
          · exact hle
          · exact all' r hr' hlt
        · rename_i hle
          refine ⟨by simp, hp, ?_⟩
          intro r hr' hlt
          rcases List.mem_cons.mp hr' with rfl | hr'
          · exact Nat.le_refl _
          · exact Nat.le_trans (all' r hr' hlt) (Nat.le_of_not_le hle)
    · obtain ⟨m', lt', all'⟩ := ih q h
      rename_i hp
      refine ⟨List.mem_cons_of_mem _ m', lt', ?_⟩
      intro r hr' hlt
      rcases List.mem_cons.mp hr' with rfl | hr'
      · exact absurd hlt hp
      · exact all' r hr' hlt

/-- **Only the most recent preceding offense matters, and that is no
restriction.** (c)(1) looks only at the most recent earlier offense; it holds
exactly when some earlier offense lies within five years. -/
theorem c1_iff_some_within (k : Case) :
    c1 k = true ↔ ∃ p ∈ k.priors, preceding k p = true ∧ within5 p.committed k.committed = true := by
  unfold c1
  constructor
  · intro h
    split at h
    · simp at h
    · rename_i q hq
      obtain ⟨mq, lq, _⟩ := mostRecent_spec _ _ _ hq
      exact ⟨q, mq, decide_eq_true lq, h⟩
  · rintro ⟨p, mp, hp, hw⟩
    split
    · rename_i hq
      exact absurd (of_decide_eq_true hp) (mostRecent_none _ _ hq p mp)
    · rename_i q hq
      obtain ⟨mq, _, all⟩ := mostRecent_spec _ _ _ hq
      have hpq := all p mp (of_decide_eq_true hp)
      exact decide_eq_true (Nat.le_trans (of_decide_eq_true hw) (fiveYearsAfter_mono _ _ hpq))

/-! ### Punishment: what the two sections share and where they part -/

/-- A fine of `x` cents is within the range a punishment sets (fines only). -/
def inBand : Punishment → Cents → Bool
  | .fine lo hi, x => lo ≤ x && x ≤ hi
  | .grade _, _ => false

/-- The repeat band of (c)(1) does not sit wholly above the first-offense band:
the fines both permit are exactly $1,000 to $1,250. -/
theorem fine_bands_overlap (x : Nat) :
    (inBand baseFine x && inBand repeatFine x) = true ↔ 1_000_00 ≤ x ∧ x ≤ 1_250_00 := by
  simp only [inBand, baseFine, repeatFine, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨⟨_, h₁⟩, h₂, _⟩
    exact ⟨h₂, h₁⟩
  · rintro ⟨h₁, h₂⟩
    exact ⟨⟨Nat.le_trans (by decide) h₁, h₂⟩, h₁, Nat.le_trans h₂ (by decide)⟩

/-- Outside a work zone both fine bands stop below the Class A maximum of $4,000 (Penal Code
§ 12.21(1); `maxFine` is in dollars, the bands in cents). -/
theorem fine_bands_below_class_A : 2_000_00 < maxFine .classA * 100 := by decide

/-- **§ 545.066(c) gives two punishments for one offense.** A second
school-bus offense within five years that causes serious bodily injury meets
(c)(1) (fine of $1,000–$2,000) and (c)(2) (Class A). The text does not say which
governs; `punish066` takes the more serious. -/
theorem school_bus_gives_two_punishments :
    ∃ k : Case, c1 k = true ∧ c066_2 k = true ∧ punish066 k = .grade .classA :=
  ⟨{ committed := date 2025 6 1, priors := [{ committed := date 2023 6 1 }], injury := .serious },
   by decide⟩

/-- **§ 545.157(c) gives three punishments for one offense.** Under the reading of
(c)(3) chosen (`c157_3`), a repeat within five years that results in bodily
injury meets (c)(1), (c)(2) and (c)(3) at once; `punish157` takes (c)(3). -/
theorem move_over_gives_two_punishments :
    ∃ k : Case, c1 k = true ∧ c157_2 k = true ∧ c157_3 k = true ∧
      punish157 k = .grade .stateJail :=
  ⟨{ committed := date 2025 6 1, priors := [{ committed := date 2023 6 1 }], injury := .bodily },
   by decide⟩

/-- Under the chosen reading, § 545.157(c)(1) and (c)(2) never meet without
(c)(3): a repeat that results in bodily injury is always the state jail felony. -/
theorem c157_1_and_2_give_3 (k : Case) (h1 : c1 k = true) (h2 : c157_2 k = true) :
    c157_3 k = true := by
  unfold c1 at h1
  split at h1
  · simp at h1
  · rename_i q hq
    obtain ⟨mq, lq, _⟩ := mostRecent_spec _ _ _ hq
    simp only [c157_3, h2, Bool.true_and, List.any_eq_true]
    exact ⟨q, mq, decide_eq_true lq⟩

/-- **The injury thresholds differ.** A first offense causing bodily injury that
is not serious is a Class A misdemeanor under § 545.157(c)(2), but under
§ 545.066 it carries only the $500–$1,250 fine. -/
theorem injury_thresholds_differ :
    ∃ k : Case, punish157 k = .grade .classA ∧ punish066 k = baseFine :=
  ⟨{ committed := date 2025 6 1, injury := .bodily }, by decide⟩

/-- Serious bodily injury makes both sections Class A at least. -/
theorem serious_injury_is_class_A_in_both (k : Case) (h : k.injury = .serious) :
    2 ≤ (punish066 k).rank ∧ 2 ≤ (punish157 k).rank := by
  simp only [punish066, punish157, c157_3, c066_2, c157_2, h]
  constructor <;> (repeat' split) <;> simp_all [in404, Punishment.rank, Grade.rank]

/-- **The felony triggers differ.** Someone convicted ten years ago under
(c)(2) of each section now commits a new offense that hurts no one. Under
§ 545.066(c)(3) ("previously convicted under Subdivision (2)") it is a state
jail felony; under § 545.157(c)(3) it is not "punishable under Subdivision
(2)", and, outside the five years, carries the first-offense fine. -/
theorem felony_triggers_differ :
    ∃ k : Case, punish066 k = .grade .stateJail ∧ punish157 k = baseFine :=
  ⟨{ committed := date 2025 6 1,
     priors := [{ committed := date 2015 6 1, injury := .serious, convicted := some (date 2016 1 4) }] },
   by decide⟩

/-- **§ 545.157(c)(3) can be read two ways.** An earlier offense that hurt no
one, then one that causes bodily injury: if only the present offense must be
"punishable under Subdivision (2)" (`c157_3`, the reading chosen), it is a state
jail felony; if the earlier one must be too (`c157_3both`), it is Class A. -/
theorem c3_readings_differ :
    ∃ k : Case, c157_3 k = true ∧ c157_3both k = false ∧ punish157 k = .grade .stateJail :=
  ⟨{ committed := date 2025 6 1, priors := [{ committed := date 2015 6 1 }], injury := .bodily },
   by decide⟩

/-- The other reading of § 545.157(c)(3) is the narrower one: whenever it
applies, the chosen one does too. -/
theorem c157_3both_narrower (k : Case) (h : c157_3both k = true) : c157_3 k = true := by
  simp only [c157_3, c157_3both, Bool.and_eq_true, List.any_eq_true] at *
  obtain ⟨h2, p, mp, hp, _⟩ := h
  exact ⟨h2, p, mp, hp⟩

/-- More injury never lowers the punishment under § 545.066, other facts fixed. -/
theorem punish066_injury_mono (k : Case) (i : Injury) :
    (punish066 { k with injury := .none }).rank ≤ (punish066 { k with injury := i }).rank := by
  have h1 : ∀ j : Injury, c1 { k with injury := j } = c1 k := fun _ => rfl
  have h3 : ∀ j : Injury, c066_3 { k with injury := j } = c066_3 k := fun _ => rfl
  simp only [punish066, c066_2, h1, h3, in404]
  generalize a404 k.workZone = w
  generalize c1 k = a
  generalize c066_3 k = b
  cases i <;> cases a <;> cases b <;> cases w <;> decide

/-- More injury never lowers the punishment under § 545.157, other facts fixed. -/
theorem punish157_injury_mono (k : Case) (i : Injury) :
    (punish157 { k with injury := .none }).rank ≤ (punish157 { k with injury := i }).rank := by
  have h1 : ∀ j : Injury, c1 { k with injury := j } = c1 k := fun _ => rfl
  have h3 : ∀ j : Injury, c157_3 { k with injury := j } =
      ((j != .none) && k.priors.any (preceding k)) := fun _ => rfl
  simp only [punish157, c157_2, h1, h3, in404]
  generalize a404 k.workZone = w
  generalize c1 k = a
  generalize k.priors.any (preceding k) = b
  cases i <;> cases a <;> cases b <;> cases w <;> decide

/-- **The suspension triggers differ.** § 545.066(d) asks whether the person is
"convicted of a second or subsequent offense"; § 545.157(d-1) whether the person
"has previously been convicted". An earlier offense that did not end in a
conviction meets the first and not the second. -/
theorem suspension_triggers_differ :
    ∃ k : Case, d066 k = true ∧ d1_157 k = false :=
  ⟨{ committed := date 2025 6 1, priors := [{ committed := date 2024 6 1 }] }, by decide⟩

/-! ### The move-over duty -/

/-- (b)(2)(A) and (B) meet without a jump: at a posted 25 the allowed speed is
25 − 20 = 5, the same as (B) gives just below. The two clauses are one rule:
twenty under the limit, but never required below 5. -/
theorem b2_eq_max (limit : Nat) : b2 limit = max (limit - 20) 5 := by
  simp only [b2]
  split <;> omega

theorem b2_no_jump_at_25 : b2 24 = 5 ∧ b2 25 = 5 := by decide

/-- A higher posted limit never lowers the allowed speed. -/
theorem b2_mono (l l' : Nat) (h : l ≤ l') : b2 l ≤ b2 l' := by
  simp only [b2]
  split <;> split <;> omega

/-- Where the posted limit is above 5, (b)(2) always requires slowing below it. -/
theorem b2_below_limit (limit : Nat) (h : 5 < limit) : b2 limit < limit := by
  simp only [b2]
  split <;> omega

/-- On a one-lane approach (b)(1) cannot be met, so only slowing complies. -/
theorem one_lane_must_slow (a : Approach) (h : a.lanes ≤ 1) (ho : a.officerDirected = false) :
    complies a = decide (a.speed ≤ b2 a.limit) := by
  have : ¬ 2 ≤ a.lanes := by omega
  simp [complies, b1, ho, this]

/-- Only (a)(1), (a)(2) and (a)(5) say "stationary": a moving utility service
vehicle with proper signals is covered, a moving ambulance with lights is not. -/
theorem stationary_only_sometimes :
    a157 { kind := .utility, stationary := false } = true ∧
    a157 { kind := .emergency, stationary := false } = false := by decide

/-- (a)(5) asks for no visual signals: a stationary garbage truck collecting at
the curb is covered without them. -/
theorem waste_vehicle_needs_no_signals :
    a157 { kind := .solidWaste, signals := false } = true := by decide

/-! ### The school-bus stop -/

/-- On a highway without separate roadways, or one split only by a left turn
lane (§ 545.066(f)(2)), (b) never excuses the stop: every operator meeting a
signalling bus must stop, from either direction. -/
theorem no_excuse_without_separate_roadways (b : BusStop)
    (h : b.separation = .none ∨ b.separation = .leftTurnLane) :
    mustStop b = a066_1 b := by
  rcases h with h | h <;> simp [mustStop, b066, f066, h]

/-- (b)(2) does not need the bus to be on another roadway: on a divided
controlled-access highway, a bus in a loading zone where pedestrians may not
cross excuses the stop even on the operator's own roadway. -/
theorem b2_excuses_same_roadway :
    mustStop
      { separation := .barrier, controlledAccess := true, loadingZone := true, noPedestrianCrossing := true }
      = false := by decide

/-! ### Worked cases -/

-- Posted 70: no faster than 50. Posted 20: no faster than 5.
example : b2 70 = 50 ∧ b2 20 = 5 := by decide
-- Four lanes, posted 70: staying in the near lane at 50 complies, as does moving over at 70.
example : complies { lanes := 2, limit := 70, speed := 50 } = true ∧
    complies { lanes := 2, vacated := true, limit := 70, speed := 70 } = true ∧
    complies { lanes := 2, limit := 70, speed := 55 } = false := by decide
-- Second school-bus offense four years after the first, no injury: $1,000–$2,000.
example : punish066 { committed := date 2025 6 1, priors := [{ committed := date 2021 6 2 }] } = repeatFine := by
  decide
-- The same, six years after: the first-offense fine again.
example : punish066 { committed := date 2025 6 1, priors := [{ committed := date 2019 5 31 }] } = baseFine := by
  decide
-- Two earlier offenses, both more than five years back: the first-offense fine.
-- By `c1_iff_some_within`, all that matters is whether some earlier offense is within five years.
example : punish157
    { committed := date 2025 6 1, priors := [{ committed := date 2016 1 1 }, { committed := date 2019 1 1 }] }
    = baseFine := by decide
-- The conviction, not the earlier offense's date, triggers § 545.066(c)(3): an
-- offense committed later but tried first counts if it was a (c)(2) conviction.
example : punish066
    { committed := date 2025 6 1, trial := date 2025 11 3,
      priors := [{ committed := date 2025 7 1, injury := .serious, convicted := some (date 2025 9 2) }] }
    = .grade .stateJail := by decide
-- Convicted only after the trial of the present offense, it does not count.
example : punish066
    { committed := date 2025 6 1, trial := date 2025 8 4,
      priors := [{ committed := date 2025 7 1, injury := .serious, convicted := some (date 2025 9 2) }] }
    = baseFine := by decide
-- "Convicted under Subdivision (2)" of § 545.066 asks for serious bodily injury: an
-- earlier conviction for an offense that caused only bodily injury does not make the
-- new offense a felony.
example :
    let k (i : Injury) : Case :=
      { committed := date 2025 6 1,
        priors := [{ committed := date 2015 6 1, injury := i, convicted := some (date 2016 1 4) }] }
    punish066 (k .serious) = .grade .stateJail ∧ punish066 (k .bodily) = baseFine := by decide

/-- A signed work zone with workers present and a notice saying so, for the
examples below. -/
def fullZone : WorkZone :=
  { underWork := true
    signsZone := true
    signsBounds := true
    signsDouble := true
    workersPresent := true
    notice := some true }

-- § 545.157(a)(3) in a signed work zone, workers present and the notice saying so:
-- the first-offense fine is $1,000–$2,500 and the repeat fine $2,000–$4,000
-- (§ 542.404(a)). The same for a school bus passed there.
example :
    let first : Case := { committed := date 2025 10 1, workZone := fullZone }
    let again : Case := { first with priors := [{ committed := date 2024 10 1 }] }
    punish157 first = .fine 1_000_00 2_500_00 ∧ punish157 again = .fine 2_000_00 4_000_00 ∧
    punish066 first = .fine 1_000_00 2_500_00 ∧ punish066 again = .fine 2_000_00 4_000_00 := by
  decide
-- No doubling if the notice does not state that workers were present, if workers were
-- absent, or if the zone lacks the "Fines double" sign. With no notice at all it
-- doubles (the choice in `a404`).
example :
    let k (w : WorkZone) : Case := { committed := date 2025 10 1, workZone := w }
    punish157 (k { fullZone with notice := some false }) = baseFine ∧
    punish157 (k { fullZone with workersPresent := false }) = baseFine ∧
    punish157 (k { fullZone with signsDouble := false }) = baseFine ∧
    punish157 (k { fullZone with notice := none }) = .fine 1_000_00 2_500_00 := by
  decide
-- Bodily injury there: still Class A, with a fine of up to $8,000 rather than $4,000.
example :
    punish157 { committed := date 2025 10 1, injury := .bodily, workZone := fullZone }
      = .grade .classA ∧
    gradeMaxFine fullZone .classA = 8_000 ∧ gradeMaxFine {} .classA = 4_000 := by
  decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `punish066`, `punish157`; see `school_bus_gives_two_punishments`. -/
def whichSubdivisionGoverns : OpenQuestion where
  sections := [(.TN, "545.066"), (.TN, "545.157")]
  question := "When more than one of (c)(1)-(3) of § 545.066 or § 545.157 fits one offense \
    (for example a repeat within five years that also causes injury), which punishment applies?"
  assumed := "The most serious: (c)(3), then (c)(2), then (c)(1) (`punish066`, `punish157`)."

/-- `c157_3`, `punish157`; see `c3_readings_differ`. -/
def secondOffenseUnder2 : OpenQuestion where
  sections := [(.TN, "545.157")]
  question := "Under § 545.157(c)(3), is 'a second or subsequent offense punishable under \
    Subdivision (2)' any repeat offense that itself results in bodily injury, or must an \
    earlier offense also have been punishable under (c)(2)? The parallel wording of (c)(1), \
    whose modifier describes only the present offense, favours the first."
  assumed := "Any earlier offense under the section, with the present one punishable under \
    (c)(2) (`c157_3`), not an earlier (c)(2) offense too (`c157_3both`)."

/-- `within5`, and through it `c1`, `punish066`, `punish157`; see
`weekend_extends_lookback`. -/
def holidayExtension : OpenQuestion where
  sections := [(.TN, "545.066"), (.TN, "545.157"), (.GV, "311.014")]
  question := "Does Gov't Code § 311.014(b) ('If the last day of any period is a Saturday, \
    Sunday, or legal holiday, the period is extended') lengthen the five-year lookback of \
    § 545.066(c)(1) and § 545.157(c)(1) when its last day falls on such a day?"
  assumed := "No: the period ends on the day § 311.014(c) gives, with no extension \
    (`within5`, not `within5b`)."

/-- `c066_3`, `d1_157`, through `Prior.convicted`. -/
def previouslyConvictedWhen : OpenQuestion where
  sections := [(.TN, "545.066"), (.TN, "545.157")]
  question := "Under § 545.066(c)(3) ('has been previously convicted under Subdivision (2)') \
    and § 545.157(d-1) ('shown on the trial ... has previously been convicted'), must the \
    earlier conviction come before the present offense was committed, or only before its trial?"
  assumed := "Before the trial of the present offense (`Prior.convicted`, `c066_3`, `d1_157`)."

/-- `c1` as applied to § 545.157. -/
def priorsSameSection : OpenQuestion where
  sections := [(.TN, "545.157")]
  question := "In § 545.157(c)(1), which unlike § 545.066(c)(1) does not say 'under this \
    section', must the 'most recent preceding offense' be an offense under § 545.157?"
  assumed := "Yes: only offenses under § 545.157 are counted (`Case.priors`, `c1`)."

/-- `a404`, and through it `punish066`, `punish157`, `gradeMaxFine`. -/
def noNoticeIssued : OpenQuestion where
  sections := [(.TN, "542.404"), (.TN, "545.066"), (.TN, "545.157")]
  question := "Under § 542.404(a) ('and any written notice to appear issued for the offense \
    states on its face that workers were present'), does the fine double when no written \
    notice to appear was issued for the offense, or only when a notice was issued and says so?"
  assumed := "It doubles with no notice: the words condition any notice that is issued and \
    do not require one (`a404`)."

theorem whichSubdivisionGoverns_settled : Settled whichSubdivisionGoverns := sorry
theorem secondOffenseUnder2_settled : Settled secondOffenseUnder2 := sorry
theorem holidayExtension_settled : Settled holidayExtension := sorry
theorem previouslyConvictedWhen_settled : Settled previouslyConvictedWhen := sorry
theorem priorsSameSection_settled : Settled priorsSameSection := sorry
theorem noNoticeIssued_settled : Settled noNoticeIssued := sorry

end CaseLaw

end TxLaw.Rules.TN.SchoolBusAndMoveOver
