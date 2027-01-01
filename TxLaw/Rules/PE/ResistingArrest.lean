import TxLaw.Rules.Core

/-!
# Penal Code § 38.03: resisting arrest, search, or transportation

From the official text, current through 2025 (last amended by Acts 1993, 73rd
Leg., ch. 900).

**What turns on the words.** (a) protects three things, an arrest, a search and
a transportation. (b) and (d) name only the first two. (a) has no lawfulness
element, so an unlawful transportation makes no difference here even without
(b). But, read as written, a deadly weapon used to resist only a transportation
does not make the offense a felony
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
  /-- What the actor resisted; one incident can be more than one. (a) -/
  efforts : List Effort
  /-- "intentionally prevents or obstructs" the person from effecting it. (a) -/
  intentionallyObstructs : Bool := true
  /-- The person obstructed is one the actor "knows is a peace officer or a
  person acting in a peace officer's presence and at his direction". (a) -/
  knowsOfficerOrDirected : Bool := true
  /-- "by using force against the peace officer or another". (a) -/
  forceAgainstPerson : Bool := true
  /-- The arrest or search is lawful. No definition below reads it: (b). -/
  lawful : Bool := true
  /-- Which of them "the actor uses a deadly weapon to resist". (d) -/
  weaponAgainst : List Effort := []
  deriving DecidableEq, Repr

/-- (a). -/
def a (f : Facts) : Bool :=
  !f.efforts.isEmpty && f.intentionallyObstructs && f.knowsOfficerOrDirected &&
    f.forceAgainstPerson

/-- (d), as written: "uses a deadly weapon to resist the arrest or search". -/
def d (f : Facts) : Bool := f.weaponAgainst.any (· != .transportation)

/-- (c) and (d): Class A, "except as provided in Subsection (d)". `none` when
(a) is not met. -/
def grade (f : Facts) : Option Grade :=
  if a f then some (if d f then .third else .classA) else none

/-- The other reading of (d), reaching a transportation as (a) does. Computed to
show what turns on it. -/
def gradeWithTransportation (f : Facts) : Option Grade :=
  if a f then some (if f.weaponAgainst.isEmpty then .classA else .third) else none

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
    grade { efforts := [.transportation], weaponAgainst := [.transportation] }
      = some .classA ∧
    grade { efforts := [.arrest], weaponAgainst := [.arrest] } = some .third ∧
    gradeWithTransportation
      { efforts := [.transportation], weaponAgainst := [.transportation] } = some .third := by
  decide

/-- The two readings of (d) differ only when the weapon was used against a
transportation alone. -/
theorem readings_agree_otherwise (f : Facts)
    (h : f.weaponAgainst = [] ∨ f.weaponAgainst.any (· != .transportation) = true) :
    grade f = gradeWithTransportation f := by
  unfold grade gradeWithTransportation d
  rcases h with h | h
  · simp [h]
  · have hne : f.weaponAgainst.isEmpty = false := by
      cases hw : f.weaponAgainst with
      | nil => simp [hw] at h
      | cons _ _ => rfl
    simp only [h, hne, ↓reduceIte, Bool.false_eq_true]

example : grade { efforts := [.arrest] } = some .classA := by decide
example : grade { efforts := [.search], lawful := false } = some .classA := by decide
example : grade { efforts := [.arrest], knowsOfficerOrDirected := false } = none := by decide
/-- A knife against officers who are both searching and loading the actor. -/
example : grade {
    efforts := [.search, .transportation],
    weaponAgainst := [.search, .transportation] } = some .third := by decide

namespace CaseLaw

/-- `weapon_against_transportation`. -/
def weaponAgainstTransportation : OpenQuestion where
  sections := [(.PE, "38.03")]
  question := "§ 38.03(a) reaches resisting an arrest, search or transportation, but (d) makes \
    the offense a third degree felony only when a deadly weapon is used 'to resist the arrest or \
    search'. Is a deadly weapon used to resist a transportation a felony under (d)?"
  assumed := "No: (d) is read as written (`grade`), not extended to a transportation \
    (`gradeWithTransportation`)."

def weaponAgainstTransportation_statute : StatuteAnswer weaponAgainstTransportation where
  citation := "Tex. Penal Code § 38.03(a), (d)"
  code := .PE
  sect := "38.03"
  words := "An offense under this section is a felony of the third degree if the actor uses a deadly \
    weapon to resist the arrest or search."
  holding := "Subsection (a) lists arrest, search and transportation as three things, and (d) raises the \
    grade only for a weapon used to resist 'the arrest or search'. A weapon used to resist \
    only a transportation leaves the offense a Class A misdemeanor under (c)."
  changed := false

end CaseLaw

end TxLaw.Rules.PE.ResistingArrest
