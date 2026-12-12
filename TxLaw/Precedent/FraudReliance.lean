import TxLaw.Authority

/-!
# Fraud: actual and justifiable reliance

*Ernst & Young v. Pacific Mutual*, 51 S.W.3d 573, 577 (Tex. 2001): a false
material representation, scienter, intent to induce reliance, actual and
justifiable reliance, and injury.
-/

namespace TxLaw.Precedent.FraudReliance

open TxLaw.Authority

def ernstYoung : Node :=
  { key := "51_SW3d_573", kind := .precedent
    cite := "Ernst & Young, L.L.P. v. Pac. Mut. Life Ins. Co., 51 S.W.3d 573, 577 (Tex. 2001)"
    supplies := "Fraud requires a false material representation, knowledge or recklessness, intent to induce reliance, and actual and justifiable reliance causing injury."
    source := "data/raw/scotx/precedents/51_SW3d_573.txt"
    words := "made a material representation that was false; (2) it knew the representation was false or made it recklessly"
    alsoRelies := ["Trenholm v. Ratcliff, 646 S.W.2d 927 (Tex. 1983)"] }

/-- The plaintiff's relation to one representation (or omitted disclosure). -/
structure Reliance where
  /-- The plaintiff knew of it when it acted. -/
  knewWhenActing : Bool
  /-- It acted because of it. -/
  actedBecauseOfIt : Bool
  justifiable : Bool := true
  deriving DecidableEq, Repr

/-- "Actually and justifiably relied". -/
def relied (r : Reliance) : Bool := r.knewWhenActing && r.actedBecauseOfIt && r.justifiable

/-- No one relies on what he had not heard. -/
theorem unknown_not_relied_on (r : Reliance) (h : r.knewWhenActing = false) : relied r = false := by
  simp [relied, h]

end TxLaw.Precedent.FraudReliance
