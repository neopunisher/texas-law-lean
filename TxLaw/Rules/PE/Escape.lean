import TxLaw.Rules.Core

/-!
# Penal Code § 38.06: escape

From the official text, current through 2025 (last amended by Acts 2015, 84th
Leg., R.S., ch. 734), with the definitions of "custody" and "escape" in § 38.01.

**What turns on the words.** (a)(1) reaches a person "under arrest for, lawfully
detained for, charged with, or convicted of an offense", but the felony grade in
(c)(1) lists only "under arrest for, charged with, or convicted of a felony". A
person only detained for a felony, and not held in a facility, escapes as a
Class A misdemeanor if in "custody" at all, which § 38.01(1) makes "under arrest"
or restraint under a court order or by a federal facility
(`detained_for_felony_is_class_A`).

**Modelled.** § 38.01(2)'s two ways of escaping and its exclusion of supervision
conditions; (a)–(e); § 38.08 (unlawful custody is no defense). Where several subsections are met the highest grade is given
(a choice; see `CaseLaw.highestGradeGoverns`).

**Not modelled.** Whether the restraint is "custody" under § 38.01(1) and whether
a place is a secure or law enforcement facility (findings); Family Code §§ 51.02
and 52.01; § 38.07 (permitting or facilitating escape). A reading
aid, not legal advice.
-/

namespace TxLaw.Rules.PE.Escape

/-- How the person left. § 38.01(2). -/
inductive Departure where
  /-- "unauthorized departure from custody". -/
  | unauthorized
  /-- "failure to return to custody following temporary leave for a specific
  purpose or limited period or leave that is part of an intermittent sentence". -/
  | failureToReturn
  /-- "a violation of conditions of community supervision or parole other than
  conditions that impose a period of confinement in a secure correctional
  facility": not an escape. -/
  | supervisionViolation
  /-- Left with leave, or did not leave. -/
  | authorized
  deriving DecidableEq, Repr

def Departure.isEscape : Departure → Bool
  | .unauthorized | .failureToReturn => true
  | .supervisionViolation | .authorized => false

/-- The level of the offense a person is held for. -/
inductive Level where
  | misdemeanor | felony
  deriving DecidableEq, Repr

inductive Injury where
  | none | bodily | serious
  deriving DecidableEq, Repr

structure Facts where
  /-- In "custody", § 38.01(1). (a) -/
  inCustody : Bool := true
  /-- No definition below reads it: § 38.08, "It is no defense to prosecution
  under Section 38.06 or 38.07 that the custody was unlawful." -/
  custodyLawful : Bool := true
  departure : Departure := .unauthorized
  /-- The most serious offense the person is "under arrest for, ... charged with,
  or convicted of"; `none` if no such offense. (a)(1), (c)(1) -/
  arrestedChargedConvicted : Option Level := none
  /-- "lawfully detained for ... an offense". (a)(1) only; (c)(1) omits it. -/
  detainedFor : Option Level := none
  /-- "in custody pursuant to a lawful order of a court". (a)(2) -/
  courtOrder : Bool := false
  /-- "detained in a secure detention facility", Family Code § 51.02. (a)(3) -/
  secureDetention : Bool := false
  /-- "in the custody of a juvenile probation officer for violating an order
  imposed by the juvenile court under Section 52.01". (a)(4) -/
  juvenileProbation : Bool := false
  /-- "confined or lawfully detained in a secure correctional facility or law
  enforcement facility". (c)(2) -/
  inSecureOrLawEnforcementFacility : Bool := false
  /-- "committed to or lawfully detained in a secure correctional facility, as
  defined by Section 51.02, Family Code, other than a halfway house, operated by
  or under contract with the Texas Juvenile Justice Department". (c)(3) -/
  tjjdSecureFacility : Bool := false
  /-- What the actor caused "to effect his escape". (d), (e)(1) -/
  injury : Injury := .none
  /-- "uses or threatens to use a deadly weapon" to effect the escape. (e)(2) -/
  deadlyWeapon : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1)–(4): the standing that makes leaving an offense. -/
def covered (f : Facts) : Bool :=
  f.arrestedChargedConvicted.isSome || f.detainedFor.isSome || f.courtOrder ||
    f.secureDetention || f.juvenileProbation

/-- (a). -/
def a (f : Facts) : Bool := f.inCustody && f.departure.isEscape && covered f

/-- (c)(1)–(3). -/
def c (f : Facts) : Bool :=
  f.arrestedChargedConvicted == some .felony || f.inSecureOrLawEnforcementFacility ||
    f.tjjdSecureFacility

/-- (d): "to effect his escape causes bodily injury". **A choice:** serious
bodily injury is bodily injury, so (d) is met by it too; (e)(1) then raises it. -/
def d (f : Facts) : Bool := f.injury != .none

/-- (e)(1)–(2). -/
def e (f : Facts) : Bool := f.injury == .serious || f.deadlyWeapon

/-- (b)–(e). `none` when (a) is not met. **A choice:** the highest subsection met
governs. -/
def grade (f : Facts) : Option Grade :=
  if a f then
    some (if e f then .first else if d f then .second else if c f then .third else .classA)
  else none

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "38.06"), (.PE, "38.01"), (.PE, "38.08"), (.FA, "51.02"), (.FA, "52.01"),
   (.PE, "12.21"), (.PE, "12.32"), (.PE, "12.33"), (.PE, "12.34")]

#guard citesExist cites

/-- **Detention for a felony is not (c)(1).** A person lawfully detained for a
felony and in custody, but not arrested, charged or convicted, and not in a
facility, escapes as a Class A misdemeanor; an arrested one, as a third degree felony. -/
theorem detained_for_felony_is_class_A :
    grade { detainedFor := some .felony } = some .classA ∧
    grade { arrestedChargedConvicted := some .felony } = some .third := by decide

/-- § 38.08: unlawful custody changes nothing. -/
theorem lawfulness_of_custody_irrelevant (f : Facts) (x : Bool) :
    grade { f with custodyLawful := x } = grade f := rfl

/-- **Breaking a parole condition is not escape**, whatever the person is
convicted of, unless the condition confines in a secure facility (then the
departure is `unauthorized`). -/
theorem supervision_violation_is_not_escape (f : Facts)
    (h : f.departure = .supervisionViolation) : grade f = none := by
  simp [grade, a, h, Departure.isEscape]

/-- A deadly weapon makes any escape a first degree felony, whatever the person
was held for. -/
theorem weapon_is_first_degree (f : Facts) (ha : a f = true) (hw : f.deadlyWeapon = true) :
    grade f = some .first := by
  simp [grade, ha, e, hw]

/-- Every escape has a grade from Class A to first degree, never below (b)'s. -/
theorem grade_at_least_class_A (f : Facts) (g : Grade) (h : grade f = some g) :
    Grade.classA ≤ g := by
  unfold grade at h
  split at h
  · injection h with h
    subst h
    split
    · decide
    · split
      · decide
      · split <;> decide
  · exact absurd h (by simp)

example : grade { arrestedChargedConvicted := some .misdemeanor } = some .classA := by decide
example : grade { arrestedChargedConvicted := some .misdemeanor, injury := .bodily }
    = some .second := by decide
example : grade { arrestedChargedConvicted := some .misdemeanor, injury := .serious }
    = some .first := by decide
example : grade { detainedFor := some .misdemeanor, inSecureOrLawEnforcementFacility := true }
    = some .third := by decide
example : grade { departure := .authorized, arrestedChargedConvicted := some .felony }
    = none := by decide
example : grade { inCustody := false, arrestedChargedConvicted := some .felony } = none := by decide

namespace CaseLaw

/-- `grade` takes the highest of (c), (d) and (e). -/
def highestGradeGoverns : OpenQuestion where
  sections := [(.PE, "38.06")]
  question := "§ 38.06(b) is 'except as provided in Subsections (c), (d), and (e)'. When facts meet \
    more than one of them, such as a felony arrestee who causes bodily injury, which grade is the \
    offense?"
  assumed := "The highest one met (`grade`); the text does not say."

theorem highestGradeGoverns_settled : Settled highestGradeGoverns := sorry

end CaseLaw

end TxLaw.Rules.PE.Escape
