import TxLaw.Rules.Core

/-!
# Transportation Code §§ 550.022, 550.023: a collision damaging only vehicles

From the official text, current through 2025 (last amended by Acts 2023, 88th
Leg., R.S., ch. 709).

**What turns on the words.** (c) punishes a driver who "does not stop or does
not comply with the requirements of Subsection (a)", graded by the damage.
(c-1) punishes not moving off a freeway under (b), always Class C. A driver who
stops and stays on the main lanes commits the Class C offense only; one who
drives off commits both (`fleeing_is_both`, `stop_then_leave_is_both`).

**Modelled.** § 550.022(a)–(d) and the information and aid duties of § 550.023.

**Not modelled.** A collision with injury or death (§ 550.021) or with an
unattended vehicle (§ 550.024); whether an area is metropolitan; reporting
duties. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.PropertyDamageCollision

/-- § 550.023(1): "the operator's name and address, the registration number of
the vehicle the operator was driving, and the name of the operator's motor
vehicle liability insurer". -/
structure Information where
  name : Bool := true
  address : Bool := true
  registrationNumber : Bool := true
  insurer : Bool := true
  deriving DecidableEq, Repr

def Information.complete (i : Information) : Bool :=
  i.name && i.address && i.registrationNumber && i.insurer

structure Facts where
  /-- "damage to all vehicles", in cents. (c) -/
  damage : Cents
  /-- On "a main lane, ramp, shoulder, median, or adjacent area of a freeway in a
  metropolitan area". (b) -/
  metroFreeway : Bool := false
  /-- Not every vehicle meets "does not require towing". (d)(1) -/
  someVehicleNeedsTowing : Bool := false
  /-- Some vehicle cannot be operated "under its own power and in its usual
  manner, without additional damage or hazard". (d)(2) -/
  someVehicleCannotBeDrivenSafely : Bool := false
  /-- Stopped "immediately ... at the scene of the collision or as close as
  possible". (a)(1) -/
  stopped : Bool
  /-- Was at the scene, stopped there or returned "immediately". (a)(2) -/
  atScene : Bool
  /-- Stayed there until § 550.023 was complied with. (a)(3) -/
  remained : Bool
  /-- Moved "as soon as possible" to a place (b) names, to finish § 550.023. -/
  moved : Bool := false
  information : Information := {}
  /-- A licence was "requested and available". § 550.023(2) -/
  licenseRequestedAndAvailable : Bool := false
  licenseShown : Bool := false
  deriving DecidableEq, Repr

/-- § 550.023(1)–(2), for a collision in which no one is hurt: (3), aid to the
injured, then has no one to reach. -/
def s023 (f : Facts) : Bool :=
  f.information.complete && (!f.licenseRequestedAndAvailable || f.licenseShown)

/-- (d): every vehicle "can be normally and safely driven". -/
def allDriveable (f : Facts) : Bool :=
  !f.someVehicleNeedsTowing && !f.someVehicleCannotBeDrivenSafely

/-- (b) applies: a metropolitan freeway and "each vehicle involved can be
normally and safely driven". -/
def bApplies (f : Facts) : Bool := f.metroFreeway && allDriveable f

/-- (a)(1)–(3). -/
def compliesA (f : Facts) : Bool := f.stopped && f.atScene && f.remained && s023 f

/-- (b): moved, and completed § 550.023 there. -/
def compliesB (f : Facts) : Bool := f.moved && s023 f

/-- Does (b) take the place of (a)? (a) begins "Except as provided by Subsection
(b)". **A choice:** it does where (b) applies and the driver either moved, or
stayed at the scene and so merely failed to move. A driver who stops and then
leaves altogether has done neither, and (a) still binds. See
`CaseLaw.movedWithoutInformation`. -/
def bDisplacesA (f : Facts) : Bool := bApplies f && (f.moved || (f.atScene && f.remained))

/-- (c): "does not stop or does not comply with the requirements of Subsection
(a)". **A choice:** "does not stop" reaches a case under (b) too. -/
def offenseC (f : Facts) : Bool := !f.stopped || (!bDisplacesA f && !compliesA f)

/-- (c-1): "does not comply with the requirements of Subsection (b)". -/
def offenseC1 (f : Facts) : Bool := bApplies f && !compliesB f

/-- (c)(1)–(2): "less than $200" is Class C, "$200 or more" Class B. -/
def gradeC (damage : Cents) : Grade := if damage < 200_00 then .classC else .classB

/-- The offenses the facts make out, each with its grade. -/
def offenses (f : Facts) : List (String × Grade) :=
  (if offenseC f then [("550.022(c)", gradeC f.damage)] else []) ++
    (if offenseC1 f then [("550.022(c-1)", .classC)] else [])

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TN, "550.022"), (.TN, "550.023"), (.TN, "550.021"), (.TN, "550.024"),
   (.PE, "12.22"), (.PE, "12.23")]

#guard citesExist cites

/-- **Leaving a metropolitan freeway fender-bender is both offenses.** -/
theorem fleeing_is_both :
    offenses {
      damage := 500_00, metroFreeway := true, stopped := false, atScene := false,
      remained := false } = [("550.022(c)", .classB), ("550.022(c-1)", .classC)] := by decide

/-- **Stopping and staying in the lanes is the (c-1) offense only**, whatever
the damage. -/
theorem blocking_the_lanes (f : Facts) (hb : bApplies f = true) (hs : f.stopped = true)
    (hat : f.atScene = true) (hr : f.remained = true) (hm : f.moved = false) :
    offenses f = [("550.022(c-1)", .classC)] := by
  simp [offenses, offenseC, offenseC1, bDisplacesA, compliesB, hb, hs, hat, hr, hm]

/-- **Stopping and then driving home is both offenses.** -/
theorem stop_then_leave_is_both :
    offenses { damage := 10_000_00, metroFreeway := true, stopped := true, atScene := false,
               remained := false }
      = [("550.022(c)", .classB), ("550.022(c-1)", .classC)] := by decide

/-- (b) never applies when a vehicle needs towing. -/
theorem tow_keeps_drivers_at_scene (f : Facts) (h : f.someVehicleNeedsTowing = true) :
    bApplies f = false := by
  simp [bApplies, allDriveable, h]

example : offenses { damage := 150_00, stopped := false, atScene := false, remained := false }
    = [("550.022(c)", .classC)] := by decide
example : offenses {
    damage := 200_00, stopped := true, atScene := true, remained := true,
    information := { insurer := false } } = [("550.022(c)", .classB)] := by decide
example : offenses { damage := 5_000_00, stopped := true, atScene := true, remained := true }
    = [] := by decide
example : offenses {
    damage := 5_000_00, metroFreeway := true, stopped := true,
    atScene := true, remained := false, moved := true } = [] := by decide

namespace CaseLaw

/-- `bDisplacesA` when the driver moved but did not give the information. -/
def movedWithoutInformation : OpenQuestion where
  sections := [(.TN, "550.022"), (.TN, "550.023")]
  question := "A driver on a metropolitan freeway moves as § 550.022(b) requires and then \
    refuses to give the information § 550.023 requires. Is that only the Class C offense of \
    (c-1), or also an offense under (c) for not complying with (a)?"
  assumed := "Only (c-1): (b) takes the place of (a) once the driver has moved (`bDisplacesA`). \
    Another reading is that (b) changes only where the driver must stop."

theorem movedWithoutInformation_settled : Settled movedWithoutInformation := sorry

/-- `offenseC` for a driver under (b) who does not stop. -/
def noStopOnFreeway : OpenQuestion where
  sections := [(.TN, "550.022")]
  question := "§ 550.022(a) applies 'Except as provided by Subsection (b)'. Does a driver on a \
    metropolitan freeway who never stops commit the (c) offense, or only (c-1)?"
  assumed := "(c) too: 'does not stop' reaches a case under (b) (`offenseC`)."

theorem noStopOnFreeway_settled : Settled noStopOnFreeway := sorry

end CaseLaw

end TxLaw.Rules.TN.PropertyDamageCollision
