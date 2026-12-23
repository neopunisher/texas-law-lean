import TxLaw.Rules.Core

/-!
# Transportation Code § 521.222: the learner license

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text subsection by subsection,
what follows.

A 15- to 17-year-old who has passed the classroom phase of driver education and
the required examinations may get a learner license. The holder may drive only
with the license in possession and with a qualified adult beside them: a holder
of a license for that type of vehicle, 21 or older, with at least a year's
experience. A person in the seat beside the learner commits an offense by sleeping, being intoxicated or
being otherwise unable to watch, unless a second qualified person who is not in
violation also sits by the driver.

Modelled: eligibility ((a)); the driving entitlement ((d)); the passenger's
offense ((g)), its fine (§ 521.461) and the defense ((h)).

Not modelled: the requirements of §§ 521.204(a)(3) and 521.161 (findings); the
registration and photograph rule of (f); the holder's other restrictions, such
as the wireless device ban of § 545.424(a). The night and passenger limits of
§ 545.424(a-1) do not apply to a driver accompanied as (d)(2) requires
(§ 545.424(c)). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.LearnerLicense

open TxLaw.Rules

/-! ## 1. Types -/

/-- What (a) asks about an applicant. -/
structure Applicant where
  /-- Age in completed years. (a)(1) -/
  age : Nat
  /-- "completed and passed the classroom phase of an approved driver education
  course". (a)(2) -/
  classroomPassed : Bool
  /-- "meets the requirements imposed under Section 521.204(a)(3)". (a)(3) -/
  meets521204a3 : Bool
  /-- "passed each examination required under Section 521.161 other than the driving
  test". (a)(4) -/
  examsPassed : Bool
  deriving DecidableEq, Repr

/-- The person "occupying the seat by the operator". (d)(2) -/
structure Passenger where
  /-- "holds a license that qualifies the operator to operate that type of vehicle". (d)(2)(A) -/
  qualifyingLicense : Bool
  /-- Age in completed years. (d)(2)(B) -/
  age : Nat
  /-- Completed years of driving experience. (d)(2)(C) -/
  yearsExperience : Nat
  /-- (g)(1) "sleeps" -/
  asleep : Bool := false
  /-- (g)(2) "is intoxicated, as defined by Section 49.01, Penal Code" -/
  intoxicated : Bool := false
  /-- (g)(3) "engaged in an activity that prevents the person from observing and
  responding to the actions of the operator" -/
  preoccupied : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, subsection by subsection -/

/-- (a): "may issue a learner license ... to a person who" meets all four. -/
def eligible (a : Applicant) : Bool :=
  15 ≤ a.age && a.age < 18 && a.classroomPassed && a.meets521204a3 && a.examsPassed

/-- (d)(2)(A)–(C): a passenger who can supervise. -/
def qualified (p : Passenger) : Bool :=
  p.qualifyingLicense && 21 ≤ p.age && 1 ≤ p.yearsExperience

/-- (d): the holder may drive while the license is in possession and a qualified
person occupies the seat by the operator. -/
def mayDrive (inPossession : Bool) (beside : List Passenger) : Bool :=
  inPossession && beside.any qualified

/-- (g): the passenger is in violation. -/
def violating (p : Passenger) : Bool := p.asleep || p.intoxicated || p.preoccupied

/-- (h): "another person in addition to the defendant" occupied the seat, met
(d)(2)(A)–(C) and was not in violation. `others` excludes the defendant. -/
def defense (others : List Passenger) : Bool :=
  others.any fun q => qualified q && !violating q

/-- (g), (h): the offense stands, for a passenger beside a learner who is
operating the vehicle. -/
def offense (holderOperating : Bool) (defendant : Passenger) (others : List Passenger) : Bool :=
  holderOperating && violating defendant && !defense others

/-- § 521.461(b): (g) names no penalty of its own, so a fine "not to exceed
$200". -/
def maxFineCents : Cents := 200_00

/-! ## 3. Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TN, "521.222"), (.TN, "521.204"), (.TN, "521.161"), (.TN, "521.461"), (.TN, "545.424")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## 4. Statements and proofs -/

def teen : Applicant :=
  { age := 15, classroomPassed := true, meets521204a3 := true, examsPassed := true }

/-- 15 to 17 is the window. -/
example : eligible teen = true ∧ eligible { teen with age := 17 } = true ∧
    eligible { teen with age := 14 } = false ∧ eligible { teen with age := 18 } = false := by decide

def parent : Passenger := { qualifyingLicense := true, age := 40, yearsExperience := 20 }

example : mayDrive true [parent] = true ∧ mayDrive false [parent] = false ∧
    mayDrive true [] = false := by decide

/-- A 20-year-old cannot supervise. -/
example : qualified { parent with age := 20 } = false ∧
    qualified { parent with age := 21, yearsExperience := 1 } = true ∧
    qualified { parent with yearsExperience := 0 } = false := by decide

/-- A sleeping parent commits the offense, unless a second qualified, alert adult sits there. -/
example : offense true { parent with asleep := true } [] = true ∧
    offense true { parent with asleep := true } [parent] = false ∧
    offense true { parent with asleep := true } [{ parent with intoxicated := true }] = true ∧
    offense false { parent with asleep := true } [] = false := by decide

/-- An alert passenger commits no offense, whoever else is there. -/
theorem alert_no_offense (op : Bool) (p : Passenger) (others : List Passenger)
    (h : violating p = false) : offense op p others = false := by
  simp [offense, h]

/-- No one is eligible at 18 or older. -/
theorem adults_not_eligible (a : Applicant) (h : 18 ≤ a.age) : eligible a = false := by
  have : decide (a.age < 18) = false := by simp; omega
  simp [eligible, this]

/-! ## 5. What the text leaves open -/

namespace CaseLaw

/-- `offense` asks nothing about the passenger's own qualifications. -/
def whoCommitsG : OpenQuestion where
  sections := [(.TN, "521.222")]
  question := "Subsection (g) reaches 'a person who occupies the seat in a vehicle by a \
    holder of a learner license'. Does it reach a passenger who does not meet (d)(2) at all, \
    such as a 16-year-old beside the driver who falls asleep?"
  assumed := "Yes: (g) speaks of 'a person who occupies the seat', not of a qualified \
    person, so `offense` does not test `qualified` for the defendant."

theorem whoCommitsG_settled : Settled whoCommitsG := sorry

end CaseLaw

end TxLaw.Rules.TN.LearnerLicense
