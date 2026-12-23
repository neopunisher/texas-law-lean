import TxLaw.Rules.Core

/-!
# Penal Code § 37.08: false report to a peace officer, investigator or jailer

From the official text, current through 2025 (last amended by Acts 2019, 86th
Leg., R.S., ch. 513).

**What turns on the words.** (a)(1) asks that the officer be "conducting the
investigation" but not that the actor know it; (a)(2) asks both of an agency
employee; (a)(3) asks neither of a corrections officer or jailer
(`jailer_need_not_investigate`).

**Modelled.** (a)(1)–(3) and (c).

**Not modelled.** Whether a statement is material (a finding); who is a peace
officer, or an agency under Code of Criminal Procedure art. 59.01; § 38.02(b)
(a false name) and § 37.02 (perjury). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.FalseReport

/-- To whom the statement was made. One person can be several of these, as a
deputy who works the jail is. -/
structure Listener where
  /-- "a peace officer or federal special investigator". (a)(1) -/
  officerOrInvestigator : Bool := false
  /-- "any employee of a law enforcement agency". (a)(2) -/
  agencyEmployee : Bool := false
  /-- "authorized by the agency to conduct the investigation". (a)(2) -/
  authorized : Bool := false
  /-- "conducting the investigation". (a)(1)–(2) -/
  conducting : Bool := false
  /-- The actor knows the employee is conducting it. (a)(2) -/
  actorKnowsConducting : Bool := false
  /-- "a corrections officer or jailer". (a)(3) -/
  correctionsOfficerOrJailer : Bool := false
  deriving DecidableEq, Repr

structure Facts where
  /-- "with intent to deceive". -/
  intentToDeceive : Bool := true
  /-- "knowingly makes a false statement". -/
  knowinglyFalse : Bool := true
  /-- "material to a criminal investigation". -/
  materialToCriminalInvestigation : Bool := true
  listener : Listener
  deriving DecidableEq, Repr

/-- (a)(1)–(3). -/
def listenerCounts (l : Listener) : Bool :=
  (l.officerOrInvestigator && l.conducting) ||
    (l.agencyEmployee && l.authorized && l.conducting && l.actorKnowsConducting) ||
    l.correctionsOfficerOrJailer

/-- (a). -/
def offense (f : Facts) : Bool :=
  f.intentToDeceive && f.knowinglyFalse && f.materialToCriminalInvestigation &&
    listenerCounts f.listener

/-- (c): a Class B misdemeanor. -/
def grade : Grade := .classB

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "37.08"), (.PE, "37.01"), (.PE, "37.02"), (.PE, "38.02"), (.CR, "59.01"), (.PE, "12.22")]

#guard citesExist cites

/-- **A jailer need not be investigating anything.** The statement must still be
material to a criminal investigation. -/
theorem jailer_need_not_investigate (f : Facts)
    (h : f.listener.correctionsOfficerOrJailer = true) (hi : f.intentToDeceive = true)
    (hk : f.knowinglyFalse = true) (hm : f.materialToCriminalInvestigation = true) :
    offense f = true := by
  simp [offense, listenerCounts, h, hi, hk, hm]

/-- An honest mistake is no offense. -/
theorem needs_knowing_falsity (f : Facts) (h : f.knowinglyFalse = false) :
    offense f = false := by
  simp [offense, h]

example : offense { listener := { officerOrInvestigator := true, conducting := true } }
    = true := by decide
/-- A lie to an officer who is not on the case is outside (a)(1). -/
example : offense { listener := { officerOrInvestigator := true } } = false := by decide
/-- Unless that officer is also working as a jailer. -/
example : offense {
    listener := {
    officerOrInvestigator := true, correctionsOfficerOrJailer := true } } = true := by decide
/-- A lie to a police analyst the actor does not know is investigating. -/
example : offense {
    listener := {
    agencyEmployee := true, authorized := true, conducting := true } } = false := by decide
example : offense { listener := {} } = false := by decide

end TxLaw.Rules.PE.FalseReport
