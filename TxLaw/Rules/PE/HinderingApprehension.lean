import TxLaw.Rules.Core

/-!
# Penal Code § 38.05: hindering apprehension or prosecution

From the official text, current through 2025 (last amended by Acts 2007, 80th
Leg., R.S., ch. 593).

**What turns on the words.** The felony grade in (d) asks about the other
person's standing: "under arrest for, charged with, or convicted of a felony",
or the juvenile counterparts. Someone who has committed a felony but is not yet
arrested or charged is none of these, so hiding that person is a Class A
misdemeanor (`uncharged_felon_is_class_A`).

**Modelled.** (a)'s three purposes and three acts, the defense in (b), and the
grades in (c) and (d).

**Not modelled.** Whether conduct "harbors or conceals" (a finding); Code of
Criminal Procedure art. 62.102 except as a felony. A reading aid, not legal
advice.
-/

namespace TxLaw.Rules.PE.HinderingApprehension

/-- What the actor intends to hinder. (a) -/
inductive Intent where
  /-- "the arrest, prosecution, conviction, or punishment of another for an offense". -/
  | offenseProcess
  /-- "the arrest, detention, adjudication, or disposition of a child for
  engaging in delinquent conduct that violates a penal law of the state". -/
  | childDelinquency
  /-- "the arrest of another under the authority of a warrant or capias". -/
  | warrantArrest
  /-- None of these. -/
  | other
  deriving DecidableEq, Repr

/-- The other person's standing, as (d) asks about it. -/
inductive Standing where
  /-- "under arrest for, charged with, or convicted of a felony". -/
  | felonyArrestedChargedOrConvicted
  /-- "in custody or detention for, is alleged in a petition to have engaged in,
  or has been adjudicated as having engaged in delinquent conduct that violates a
  penal law of the grade of felony". -/
  | juvenileFelony
  /-- None of (d)'s standings, including a felon not yet arrested or charged. -/
  | neither
  deriving DecidableEq, Repr

structure Facts where
  intent : Intent
  /-- "harbors or conceals the other". (a)(1) -/
  harbors : Bool := false
  /-- "provides or aids in providing the other with any means of avoiding arrest
  or effecting escape". (a)(2) -/
  providesMeans : Bool := false
  /-- "warns the other of impending discovery or apprehension". (a)(3) -/
  warns : Bool := false
  /-- "the warning was given in connection with an effort to bring another into
  compliance with the law". (b) -/
  warningToBringIntoCompliance : Bool := false
  standing : Standing := .neither
  /-- The actor "knew" the other person had that standing. (d) -/
  knewStanding : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1)–(3) with the intent. -/
def a (f : Facts) : Bool :=
  f.intent != .other && (f.harbors || f.providesMeans || f.warns)

/-- (b): "a defense to prosecution under Subsection (a)(3)". It answers only the
warning, so it does not help an actor who also harbored or provided means. -/
def b (f : Facts) : Bool :=
  f.warns && f.warningToBringIntoCompliance && !f.harbors && !f.providesMeans

/-- (d): the other has a felony standing "and the person charged under this
section knew" it. -/
def d (f : Facts) : Bool := f.standing != .neither && f.knewStanding

inductive Result where
  | noOffense
  /-- (a) is met, and (b)'s defense is raised by the facts. -/
  | defense
  | offense (g : Grade)
  deriving DecidableEq, Repr

/-- § 38.05. -/
def result (f : Facts) : Result :=
  if a f then
    if b f then .defense else .offense (if d f then .third else .classA)
  else .noOffense

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "38.05"), (.PE, "2.03"), (.CR, "62.102"), (.PE, "12.21"), (.PE, "12.34")]

#guard citesExist cites

/-- **A felon not yet arrested or charged gives a misdemeanor**, whatever the
actor knew. -/
theorem uncharged_felon_is_class_A (f : Facts) (hs : f.standing = .neither)
    (ha : a f = true) (hb : b f = false) : result f = .offense .classA := by
  simp [result, ha, hb, d, hs]

/-- **Knowledge is required for the felony.** -/
theorem no_knowledge_no_felony (f : Facts) (hk : f.knewStanding = false) :
    result f ≠ .offense .third := by
  unfold result d
  rw [hk, Bool.and_false]
  split
  · split
    · decide
    · decide
  · decide

/-- The compliance defense does not reach hiding the person. -/
theorem harboring_defeats_the_defense (f : Facts) (h : f.harbors = true) : b f = false := by
  simp [b, h]

example : result { intent := .offenseProcess, harbors := true } = .offense .classA := by decide
example : result {
    intent := .warrantArrest, providesMeans := true,
    standing := .felonyArrestedChargedOrConvicted, knewStanding := true }
    = .offense .third := by decide
example : result {
    intent := .offenseProcess, warns := true,
    warningToBringIntoCompliance := true } = .defense := by decide
example : result { intent := .other, harbors := true } = .noOffense := by decide

end TxLaw.Rules.PE.HinderingApprehension
