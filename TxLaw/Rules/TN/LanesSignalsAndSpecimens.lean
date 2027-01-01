import TxLaw.Rules.Core

/-!
# Transportation Code §§ 545.060, 545.104 and 724.012: lanes, signals, specimens

From the official text, current through 2025.

**Modelled.** §§ 545.060(a), (b), 545.104(b), and § 724.012(a)–(b), (e).

**Not modelled.** Traffic-control devices under § 545.060(c)–(d), whether a lane
change was safe or an officer's belief reasonable (findings), and the warrant
exceptions of constitutional law. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.LanesSignalsAndSpecimens

/-! ## § 545.060: laned roadways -/

/-- (a)(1) and (a)(2), read as two duties. -/
def laneViolation (leftLane asNearlyAsPracticalStayed movedSafely : Bool) : Bool :=
  !asNearlyAsPracticalStayed || (leftLane && !movedSafely)

inductive CenterUse where
  | passingClear | preparingLeftTurn | designatedForDirection | other
  deriving DecidableEq, Repr

/-- (b): the center lane of a three-lane, two-way road. -/
def centerLanePermitted (u : CenterUse) : Bool := u != .other

/-! ## § 545.104(b): the turn signal -/

/-- "not less than the last 100 feet of movement of the vehicle before the turn". -/
def turnSignalled (continuousFeetBeforeTurn : Nat) : Bool := 100 ≤ continuousFeetBeforeTurn

/-! ## § 724.012: breath and blood specimens -/

/-- Prior convictions or community supervision the officer has reliable information of. -/
structure Priors where
  /-- (b)(3)(A): under Penal Code § 49.045, 49.061, 49.07 or 49.08, or alike. -/
  serious : Nat := 0
  /-- (b)(3)(B): under § 49.04, 49.05, 49.06 or 49.065, or alike. -/
  ordinary : Nat := 0
  deriving DecidableEq, Repr

structure Stop where
  /-- Arrested for a Penal Code ch. 49 offense involving a motor vehicle or watercraft. -/
  ch49VehicleArrest : Bool
  refused : Bool
  /-- The arrestee operated a vehicle in a collision believed to result from the offense. -/
  collision : Bool := false
  /-- "any individual has died, will die, or has suffered serious bodily injury". -/
  anyoneDeadOrSeriouslyHurt : Bool := false
  /-- Someone other than the arrestee was hurt and taken for treatment. -/
  otherHurtAndTransported : Bool := false
  /-- The offense is under § 49.045 or § 49.061. -/
  childPassengerOffense : Bool := false
  priors : Priors := {}
  deriving Repr

inductive Required where
  /-- (a-1): blood. -/
  | blood
  /-- (b): breath or blood, the officer's choice under (c). -/
  | breathOrBlood
  | none
  deriving DecidableEq, Repr

/-- (a-1), then (b), "Subject to Subsection (a-1)". -/
def required (s : Stop) : Required :=
  if !(s.ch49VehicleArrest && s.refused) then .none
  else if s.collision && s.anyoneDeadOrSeriouslyHurt then .blood
  else if (s.collision && s.otherHurtAndTransported) || s.childPassengerOffense ||
      1 ≤ s.priors.serious || 2 ≤ s.priors.ordinary then .breathOrBlood
  else .none

/-- (e): the officer may not require it without a warrant or probable cause of exigency. -/
def mayCompel (s : Stop) (warrant exigencyProbableCause : Bool) : Bool :=
  required s != .none && (warrant || exigencyProbableCause)

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.TN, "545.060"), (.TN, "545.104"), (.TN, "545.106"), (.TN, "724.012"), (.PE, "49.045"),
   (.PE, "49.061"), (.PE, "49.07"), (.PE, "49.08"), (.PE, "1.07")]

#guard citesExist cites

/-- **"Shall require" gives no power to take by itself**: without a warrant or
exigency nothing may be compelled, whatever (a-1) or (b) says. -/
theorem no_warrant_no_exigency (s : Stop) : mayCompel s false false = false := by
  simp [mayCompel]

/-- **No refusal, no required specimen.** -/
theorem refusal_needed (s : Stop) (h : s.refused = false) : required s = .none := by
  simp [required, h]

/-- **One ordinary prior is not enough; two are.** -/
theorem two_ordinary_priors :
    required { ch49VehicleArrest := true, refused := true, priors := { ordinary := 1 } } = .none ∧
    required { ch49VehicleArrest := true, refused := true, priors := { ordinary := 2 } }
      = .breathOrBlood := by decide

/-- A driver alone in a crash, dying of their own injuries: (a-1) literally
reaches it ("any individual"), though (b)(1) speaks of an individual "other
than the person". -/
def soloCrash : Stop :=
  { ch49VehicleArrest := true, refused := true, collision := true, anyoneDeadOrSeriouslyHurt := true }

example : required soloCrash = .blood := by decide
example : laneViolation true true true = false := by decide
example : laneViolation false false true = true := by decide
example : turnSignalled 99 = false ∧ turnSignalled 100 = true := by decide
example : centerLanePermitted .preparingLeftTurn = true := by decide

namespace CaseLaw

/-- `laneViolation`. -/
def oneLaneOffenseOrTwo : OpenQuestion where
  sections := [(.TN, "545.060")]
  question := "Does § 545.060(a) state two duties, so that failing to stay within a lane offends \
    even when every movement was safe, or one offense needing a movement not made safely?"
  assumed := "Two duties (`laneViolation`)."

theorem oneLaneOffenseOrTwo_settled : Settled oneLaneOffenseOrTwo := sorry

/-- `soloCrash`. -/
def ownInjury : OpenQuestion where
  sections := [(.TN, "724.012")]
  question := "§ 724.012(a-1)(4) speaks of 'any individual' who died or was seriously hurt. Does \
    the arrested person's own injury count?"
  assumed := "Yes, as written."

theorem ownInjury_settled : Settled ownInjury := sorry

end CaseLaw

end TxLaw.Rules.TN.LanesSignalsAndSpecimens
