import TxLaw.Authority

/-!
# A contract made without a step a statute requires

*River Creek Development Corp. v. Preston Hollow Capital, LLC*, 739 S.W.3d 825
(Tex. 2026): skipping a mandatory submission to the Attorney General did not
make the transaction void, since the statute neither said so nor conditioned
authorization on it. The one consequence implied was the "logically necessary"
one (loss of the incontestability that approval would have given).
-/

namespace TxLaw.Precedent.ContractVoidness

open TxLaw.Authority

def riverCreek : Node :=
  { key := "739_SW3d_825", kind := .precedent
    cite := "River Creek Dev. Corp. v. Preston Hollow Capital, LLC, 739 S.W.3d 825, 829-31 (Tex. 2026)"
    supplies := "Failing a mandatory statutory step does not void a contract unless the statute says so, conditions authorization on the step, or voidness is logically necessary."
    source := "data/raw/scotx/precedents/739_SW3d_825.txt"
    words := "failure to do so does not render the entire transaction void"
    alsoRelies := ["Image API, LLC v. Young, 691 S.W.3d 831 (Tex. 2024)",
      "Liberty Mut. Ins. Co. v. Adcock, 412 S.W.3d 492 (Tex. 2013)"] }

/-- What the statute says about a step that was skipped. -/
structure Statute where
  /-- It says a contract made in violation is void. -/
  saysVoid : Bool := false
  /-- It makes authority to contract depend on the step. -/
  conditionsAuthorization : Bool := false
  /-- Voidness follows by logical necessity from what it does say. -/
  voidnessNecessary : Bool := false
  deriving DecidableEq, Repr

def voids (s : Statute) : Bool := s.saysVoid || s.conditionsAuthorization || s.voidnessNecessary

/-- **A mandatory duty by itself voids nothing.** -/
theorem silent_statute_does_not_void : voids {} = false := rfl

end TxLaw.Precedent.ContractVoidness
