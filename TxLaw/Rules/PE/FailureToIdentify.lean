import TxLaw.Rules.Core

/-!
# Penal Code § 38.02: failure to identify

From the official text, current through 2025 (last amended by Acts 2023, 88th
Leg., R.S., ch. 1164 (S.B. 1551), effective September 1, 2023, which added
(b-1), (b-2), (d-1) and (f) and amended (c)). Each definition is one subsection
of the text.

**Modelled.** The three offenses in (a), (b) and (b-1), the address rule in
(b-2), the grades in (c), (d) and (d-1), and the bar in (e). One incident can
make out more than one offense, so `offenses` returns every subsection met.

**Not modelled.** Whether an arrest or detention is lawful, or a belief is for
good cause (each is taken as a finding); who is an "operator of a motor vehicle"
under § 32.34; what Alcoholic Beverage Code § 106.07 reaches; (f), which only
says another law may also be used; the text before September 1, 2023, so ask
only about offenses on or after that day. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.FailureToIdentify

/-! ## 1. Facts -/

/-- What the officer asks for. (a) and (b) name the first three; (b-1)(3) adds
the driver's license number. -/
inductive Item where
  | name | residenceAddress | dateOfBirth | licenseNumber
  deriving DecidableEq, Repr

/-- "his name, residence address, or date of birth". (a), (b) -/
def Item.inAandB : Item → Bool
  | .licenseNumber => false
  | _ => true

/-- How the officer stands to the person. (b)(1)–(3). -/
inductive Standing where
  /-- "lawfully arrested the person". -/
  | lawfulArrest
  /-- "lawfully detained the person". -/
  | lawfulDetention
  /-- "requested the information from a person that the peace officer has good
  cause to believe is a witness to a criminal offense". -/
  | believedWitness
  /-- None of those: a consensual encounter, an unlawful arrest or detention. -/
  | none
  deriving DecidableEq, Repr

/-- The three offenses. -/
inductive Subsection where
  | a | b | b1
  deriving DecidableEq, Repr

structure Facts where
  standing : Standing
  /-- The officer "requested the information". (a), (b)(3), (b-1)(3) -/
  requested : Bool := true
  /-- What the person intentionally refused to give. (a), (b-1)(3) -/
  refused : List Item := []
  /-- What the person intentionally gave falsely or fictitiously. (b) -/
  intentionallyFalse : List Item := []
  /-- "gave a false or fictitious name to the peace officer during the
  commission of the offense". (d-1), which says nothing about intent, so this is
  for a false name not already in `intentionallyFalse`. -/
  gaveFalseName : Bool := false
  /-- "is an operator of a motor vehicle, as defined by Section 32.34". (b-1)(1) -/
  operator : Bool := false
  /-- "lawfully detained by a peace officer for an alleged violation of a law". (b-1)(1) -/
  detainedForViolation : Bool := false
  /-- "fails to provide or display the person's driver's license on the
  officer's request". (b-1)(2) -/
  failedToShowLicense : Bool := false
  /-- The address given is the person's actual residence address, though it
  differs from the one on the license. (b-2) -/
  actualAddressDiffersFromLicense : Bool := false
  /-- "a fugitive from justice at the time of the offense": § 38.01(5), "a
  person for whom a valid arrest warrant has been issued". (d) -/
  fugitive : Bool := false
  /-- The offenses whose conduct "also constitutes an offense under Section
  106.07, Alcoholic Beverage Code". (e) -/
  alsoAlcoholCode10607 : List Subsection := []
  deriving DecidableEq, Repr

/-! ## 2. The offenses -/

/-- (a): "intentionally refuses to give his name, residence address, or date of
birth to a peace officer who has lawfully arrested the person and requested the
information". -/
def a (f : Facts) : Bool :=
  f.standing == .lawfulArrest && f.requested && f.refused.any Item.inAandB

/-- (b): "intentionally gives a false or fictitious name, residence address, or
date of birth to a peace officer who has" (1) arrested, (2) detained, or (3)
"requested the information from" a believed witness. Only (3) asks for a
request. -/
def b (f : Facts) : Bool :=
  f.intentionallyFalse.any Item.inAandB &&
    match f.standing with
    | .lawfulArrest | .lawfulDetention => true
    | .believedWitness => f.requested
    | .none => false

/-- (b-2): "giving a peace officer a residence address that is different from the
address associated with the person's driver's license does not constitute a
refusal" if it is the actual residence address. -/
def refusedUnderB1 (f : Facts) (i : Item) : Bool :=
  f.refused.contains i && !(i == .residenceAddress && f.actualAddressDiffersFromLicense)

/-- (b-1): all of (1), (2) and (3). -/
def b1 (f : Facts) : Bool :=
  f.operator && f.detainedForViolation && f.failedToShowLicense && f.requested &&
    [Item.name, .licenseNumber, .residenceAddress, .dateOfBirth].any (refusedUnderB1 f)

/-! ## 3. Grades -/

/-- (c), (d) and (d-1). (d) raises (a) and (b) for a fugitive and says nothing of
(b-1); (d-1) raises (b-1) on a false name. -/
def grade (s : Subsection) (f : Facts) : Grade :=
  match s with
  | .a => if f.fugitive then .classB else .classC
  | .b => if f.fugitive then .classA else .classB
  | .b1 => if f.gaveFalseName || f.intentionallyFalse.contains .name then .classB else .classC

/-- Is the subsection's offense made out? -/
def met (s : Subsection) (f : Facts) : Bool :=
  match s with
  | .a => a f
  | .b => b f
  | .b1 => b1 f

/-- Every offense under § 38.02 the facts make out, with its grade. (e): not
one whose conduct is also an offense under Alcoholic Beverage Code § 106.07, for
"the actor may be prosecuted only under Section 106.07". -/
def offenses (f : Facts) : List (Subsection × Grade) :=
  ([Subsection.a, .b, .b1].filter fun s => met s f && !f.alsoAlcoholCode10607.contains s).map
    fun s => (s, grade s f)

/-! ## 4. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "38.02"), (.PE, "38.01"), (.PE, "32.34"), (.AL, "106.07"),
   (.PE, "12.21"), (.PE, "12.22"), (.PE, "12.23")]

#guard citesExist cites

/-- **Refusing is an offense under (a) only after arrest.** A person lawfully
detained, but not arrested, who refuses to give a name commits no offense under
(a). -/
theorem detained_refusal_not_under_a (f : Facts) (h : f.standing = .lawfulDetention) :
    a f = false := by simp [a, h]

/-- **Lying to an officer who holds the person needs no request.** (b)(1) and
(b)(2) do not ask whether the officer requested the information. -/
theorem lie_needs_no_request (f : Facts) (hr : Bool)
    (h : f.standing = .lawfulArrest ∨ f.standing = .lawfulDetention) :
    b { f with requested := hr } = b f := by
  rcases h with h | h <;> simp [b, h]

/-- A lie is never graded below a refusal, whatever the fugitive finding. -/
theorem lie_graded_above_refusal (f : Facts) : grade .a f ≤ grade .b f := by
  cases h : f.fugitive <;> simp [grade, h] <;> decide

/-- **A fugitive's (b-1) refusal is not raised.** (d) names only (a) and (b). -/
theorem fugitive_does_not_raise_b1 (f : Facts) (x : Bool) :
    grade .b1 { f with fugitive := x } = grade .b1 f := rfl

/-- **(d-1) raises a (b-1) offense for a false name**, an intentional one too,
which for a detained person is also its own offense under (b)(2). -/
theorem intentional_false_name_two_routes :
    let f : Facts := {
      standing := .lawfulDetention, operator := true,
      detainedForViolation := true, failedToShowLicense := true,
      refused := [.licenseNumber], intentionallyFalse := [.name] }
    offenses f = [(.b, .classB), (.b1, .classB)] ∧ grade .b1 {
      standing := .lawfulDetention, refused := [.licenseNumber] } = .classC := by decide

/-- An arrested person who refuses a name: Class C; Class B if a warrant was out. -/
example : offenses { standing := .lawfulArrest, refused := [.name] } = [(.a, .classC)] := by decide
example : offenses { standing := .lawfulArrest, refused := [.name], fugitive := true }
    = [(.a, .classB)] := by decide

/-- A false date of birth to a detaining officer: Class B; Class A for a fugitive. -/
example : offenses { standing := .lawfulDetention, intentionallyFalse := [.dateOfBirth] }
    = [(.b, .classB)] := by decide
example : offenses {
    standing := .lawfulDetention, intentionallyFalse := [.dateOfBirth],
    fugitive := true } = [(.b, .classA)] := by decide

/-- A false name to a passer-by officer who has no ground to think the person
saw anything is no offense. -/
example : offenses { standing := .none, intentionallyFalse := [.name] } = [] := by decide

/-- A driver who shows no license and gives the true, newer address: no refusal
of the address (b-2). Refusing the license number is one. -/
example : b1 {
    standing := .lawfulDetention, operator := true, detainedForViolation := true,
    failedToShowLicense := true, refused := [.residenceAddress],
    actualAddressDiffersFromLicense := true } = false := by decide
example : offenses {
    standing := .lawfulDetention, operator := true,
    detainedForViolation := true, failedToShowLicense := true, refused := [.licenseNumber] }
    = [(.b1, .classC)] := by decide

/-- (e): a minor's lie about age that § 106.07 reaches goes there only. -/
example : offenses {
    standing := .lawfulDetention, intentionallyFalse := [.dateOfBirth],
    alsoAlcoholCode10607 := [.b] } = [] := by decide
/-- A refusal in the same stop, which § 106.07 does not reach, stays. -/
example : offenses {
    standing := .lawfulDetention, operator := true, detainedForViolation := true,
    failedToShowLicense := true, refused := [.licenseNumber],
    intentionallyFalse := [.dateOfBirth], alsoAlcoholCode10607 := [.b] }
    = [(.b1, .classC)] := by decide

end TxLaw.Rules.PE.FailureToIdentify
