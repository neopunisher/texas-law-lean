import TxLaw.Authority

/-!
# Answering for someone else's conduct

*Painter v. Amerimex Drilling*, 561 S.W.3d 125 (Tex. 2018): there is generally
no duty to control another; vicarious liability is an exception the plaintiff
must prove, resting on employment within course and scope and the right to
control. *In re Ford Motor* (2026) adds direction, authorization and
ratification, and holds that advertising a dealer's services or giving repair
advice when asked shows none of them.
-/

namespace TxLaw.Precedent.VicariousLiability

open TxLaw.Authority

def painter : Node :=
  { key := "561_SW3d_125", kind := .precedent
    cite := "Painter v. Amerimex Drilling I, Ltd., 561 S.W.3d 125, 131, 138 (Tex. 2018)"
    supplies := "Vicarious liability is an exception to the rule that no one must control another's conduct, and turns on employment and control."
    source := "data/raw/scotx/precedents/561_SW3d_125.txt"
    words := "Respondeat superior thus constitutes an exception to the general rule that a person has no duty to control another’s conduct."
    alsoRelies := ["Goodyear Tire & Rubber Co. v. Mayes, 236 S.W.3d 754 (Tex. 2007)"] }

/-- A connection between the defendant and the person who acted. -/
inductive Tie where
  /-- The actor was the defendant's employee, acting in the course and scope. -/
  | employeeInScope
  /-- The defendant had or exercised control over the actor's conduct at issue. -/
  | controlsConduct
  | directed
  | authorized
  | ratified
  /-- The defendant advertised the actor's services. -/
  | advertises
  /-- It gave technical advice when the actor asked. -/
  | advisesOnRequest
  /-- It did not act against the actor. -/
  | failsToAct
  /-- It recommended some third person. -/
  | recommendsSomeone
  deriving DecidableEq, Repr

def showsVicarious : Tie → Bool
  | .employeeInScope | .controlsConduct | .directed | .authorized | .ratified => true
  | .advertises | .advisesOnRequest | .failsToAct | .recommendsSomeone => false

/-- Whether the ties alleged would make the defendant answer for the actor. -/
def vicarious (ties : List Tie) : Bool := ties.any showsVicarious

/-- No quantity of advertising, advice, inaction and referrals adds up to control. -/
theorem promotion_never_adds_up (ties : List Tie)
    (h : ∀ t ∈ ties, t = .advertises ∨ t = .advisesOnRequest ∨ t = .failsToAct ∨
      t = .recommendsSomeone) : vicarious ties = false := by
  simp only [vicarious, List.any_eq_false]
  intro t ht
  rcases h t ht with h | h | h | h <;> subst h <;> decide

end TxLaw.Precedent.VicariousLiability
