import TxLaw.Rules.Core

/-!
# Penal Code § 38.03: resisting arrest, search, or transportation

From the official text, current through 2025 (last amended by Acts 1993, 73rd
Leg., ch. 900).

**What turns on the words.** (a) protects three things, an arrest, a search and
a transportation. (b) and (d) name only the first two. So, read as written, an
unlawful transportation is not covered by the "no defense" sentence, and a
deadly weapon used to resist a transportation does not make the offense a felony
(`weapon_against_transportation`, `CaseLaw.weaponAgainstTransportation`).

**Modelled.** (a)–(d).

**Not modelled.** Self-defense: § 9.31(b)(2) and (c) say when force may be used
against an arrest or search; whether a weapon is "deadly" (§ 1.07(a)(17), a
finding); other offenses the same force makes out. A reading aid, not legal
advice.
-/

namespace TxLaw.Rules.PE.ResistingArrest

/-- What the officer is trying to effect. (a): "an arrest, search, or
transportation of the actor or another". -/
inductive Effort where
  | arrest | search | transportation
  deriving DecidableEq, Repr

structure Facts where
  effort : Effort
  /-- "intentionally prevents or obstructs" the person from effecting it. (a) -/
  intentionallyObstructs : Bool := true
  /-- The person obstructed is one the actor "knows is a peace officer or a
  person acting in a peace officer's presence and at his direction". (a) -/
  knowsOfficerOrDirected : Bool := true
  /-- "by using force against the peace officer or another". (a) -/
  forceAgainstPerson : Bool := true
  /-- The arrest or search is lawful. No definition below reads it: (b). -/
  lawful : Bool := true
  /-- "the actor uses a deadly weapon to resist the arrest or search". (d) -/
  deadlyWeapon : Bool := false
  deriving DecidableEq, Repr

/-- (a). -/
def a (f : Facts) : Bool :=
  f.intentionallyObstructs && f.knowsOfficerOrDirected && f.forceAgainstPerson

/-- (d), as written: "uses a deadly weapon to resist the arrest or search". -/
def d (f : Facts) : Bool := f.deadlyWeapon && f.effort != .transportation

/-- (c) and (d): Class A, "except as provided in Subsection (d)". `none` when
(a) is not met. -/
def grade (f : Facts) : Option Grade :=
  if a f then some (if d f then .third else .classA) else none

/-- The other reading of (d), reaching a transportation as (a) does. Computed to
show what turns on it. -/
def gradeWithTransportation (f : Facts) : Option Grade :=
  if a f then some (if f.deadlyWeapon then .third else .classA) else none

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "38.03"), (.PE, "9.31"), (.PE, "1.07"), (.PE, "12.21"), (.PE, "12.34")]

#guard citesExist cites

/-- **(b): the arrest's unlawfulness changes nothing.** -/
theorem lawfulness_irrelevant (f : Facts) (x : Bool) :
    grade { f with lawful := x } = grade f := rfl

/-- **Force is an element.** Without force against a person, there is no offense
under this section, however the actor obstructed (pulling away is for the finder
of fact to call force or not). -/
theorem no_force_no_offense (f : Facts) (h : f.forceAgainstPerson = false) :
    grade f = none := by simp [grade, a, h]

/-- **A weapon against a transportation is a misdemeanor, as written.** The same
conduct against an arrest is a third degree felony. -/
theorem weapon_against_transportation :
    grade { effort := .transportation, deadlyWeapon := true } = some .classA ∧
    grade { effort := .arrest, deadlyWeapon := true } = some .third ∧
    gradeWithTransportation { effort := .transportation, deadlyWeapon := true }
      = some .third := by decide

/-- The two readings of (d) differ only on a transportation with a deadly weapon. -/
theorem readings_agree_otherwise (f : Facts)
    (h : f.effort ≠ .transportation ∨ f.deadlyWeapon = false) :
    grade f = gradeWithTransportation f := by
  unfold grade gradeWithTransportation d
  rcases h with h | h <;> simp [h]

example : grade { effort := .arrest } = some .classA := by decide
example : grade { effort := .search, lawful := false } = some .classA := by decide
example : grade { effort := .arrest, knowsOfficerOrDirected := false } = none := by decide

namespace CaseLaw

/-- `weapon_against_transportation`. -/
def weaponAgainstTransportation : OpenQuestion where
  sections := [(.PE, "38.03")]
  question := "§ 38.03(a) reaches resisting an arrest, search or transportation, but (d) makes \
    the offense a third degree felony only when a deadly weapon is used 'to resist the arrest or \
    search'. Is a deadly weapon used to resist a transportation a felony under (d)?"
  assumed := "No: (d) is read as written (`grade`), not extended to a transportation \
    (`gradeWithTransportation`)."

theorem weaponAgainstTransportation_settled : Settled weaponAgainstTransportation := sorry

end CaseLaw

end TxLaw.Rules.PE.ResistingArrest
