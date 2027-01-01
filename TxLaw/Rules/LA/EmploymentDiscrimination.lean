import TxLaw.Rules.Core

/-!
# Labor Code §§ 21.051 and 21.055: discrimination and retaliation

Also the definition of "employer" in § 21.002(8). From the official text,
current through 2025.

**Not modelled.** Proof (§ 21.125), the age limit of § 21.101, the exceptions
of Subchapter C, procedure and remedies (see `EmploymentDiscriminationRemedies`),
and whether an act was "because of" a trait (a finding). A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.LA.EmploymentDiscrimination

structure Employer where
  industryAffectingCommerce : Bool := false
  /-- Calendar weeks, in the current or preceding year, with 15 or more employees
  on each working day: the larger of the two years' counts. -/
  weeksWith15 : Nat := 0
  agentOfCovered : Bool := false
  electedOfficial : Bool := false
  governmentUnit : Bool := false
  deriving DecidableEq, Repr

/-- § 21.002(8)(A)–(D). -/
def isEmployer (e : Employer) : Bool :=
  (e.industryAffectingCommerce && 20 ≤ e.weeksWith15) || e.agentOfCovered || e.electedOfficial ||
    e.governmentUnit

/-- § 21.051's list. -/
inductive Trait where
  | race | color | disability | religion | sex | nationalOrigin | age
  deriving DecidableEq, Repr

inductive Act where
  | refuseHire | discharge | termsAndConditions
  /-- (2): limiting or classifying so as to deprive, or tend to deprive, opportunity. -/
  | limitOrClassify
  deriving DecidableEq, Repr

/-- § 21.051. `becauseOf` is the trait found to be the reason. -/
def unlawful (e : Employer) (becauseOf : Option Trait) (_ : Act) : Bool :=
  isEmployer e && becauseOf.isSome

/-- § 21.055(1)–(4). -/
inductive Protected where
  | opposes | filesCharge | filesComplaint | participates
  deriving DecidableEq, Repr

inductive Actor where
  | employer (e : Employer) | laborUnion | employmentAgency | other
  deriving DecidableEq, Repr

def retaliation (a : Actor) (activity : Option Protected) (becauseOfIt : Bool) : Bool :=
  (match a with
    | .employer e => isEmployer e
    | .laborUnion | .employmentAgency => true
    | .other => false) && activity.isSome && becauseOfIt

/-! ## Statements and proofs -/

def cites : List (Code × String) := [(.LA, "21.002"), (.LA, "21.051"), (.LA, "21.055")]

#guard citesExist cites

/-- **A government unit is covered with any number of employees.** -/
theorem government_any_size (n : Nat) :
    isEmployer { governmentUnit := true, weeksWith15 := n } = true := by simp [isEmployer]

/-- **Retaliation does not depend on the charge being right**: no fact about the
merit of the complaint is an input. A union needs no head count. -/
example : retaliation .laborUnion (some .filesCharge) true = true := by decide

example : isEmployer { industryAffectingCommerce := true, weeksWith15 := 19 } = false := by decide
example : isEmployer { industryAffectingCommerce := true, weeksWith15 := 20 } = true := by decide
example : unlawful { governmentUnit := true } none .discharge = false := by decide

end TxLaw.Rules.LA.EmploymentDiscrimination
