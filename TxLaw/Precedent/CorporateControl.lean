import TxLaw.Authority

/-!
# Corporate interference with medical judgment, as a jury is told of it

*Bush v. Columbia Medical Center of Arlington Subsidiary, L.P.*, 714 S.W.3d 536
(Tex. 2025): hospital policies may guide or suggest treatment without mandating
it. The prohibition itself (Occ. Code) is not modelled, nor what a mandate does:
only whether an instruction makes mere guidance a violation.
-/

namespace TxLaw.Precedent.CorporateControl

open TxLaw.Authority

def bush : Node :=
  { key := "714_SW3d_536", kind := .precedent
    cite := "Bush v. Columbia Med. Ctr. of Arlington Subsidiary, L.P., 714 S.W.3d 536, 547 (Tex. 2025)"
    supplies := "Hospital policies may guide or suggest treatment paths without mandating them or running afoul of the prohibition on the corporate practice of medicine."
    source := "data/raw/scotx/precedents/714_SW3d_536__10603711.txt"
    words := "Hospital policies may guide or suggest treatment paths without mandating them or running afoul of the prohibition on the corporate practice of medicine."
    alsoRelies := ["Marsillo v. Dunnick, 683 S.W.3d 387 (Tex. 2024)"] }

/-- A company policy bearing on treatment. -/
structure Policy where
  /-- It directs or influences a physician's decision in some way. -/
  influences : Bool
  /-- It requires the course of treatment. -/
  mandates : Bool
  deriving DecidableEq, Repr

/-- An instruction, as the test it gives a jury for a violation. -/
abbrev Instruction := Policy → Bool

/-- "controlling or directing physicians' medical decisions in any way". -/
def inAnyWay : Instruction := fun p => p.influences || p.mandates

/-- Deficient when it makes guidance without a mandate a violation. -/
def deficient (i : Instruction) : Bool := i { influences := true, mandates := false }

theorem any_influence_is_deficient : deficient inAnyWay = true := rfl

theorem mandate_only_not_deficient : deficient (·.mandates) = false := rfl

end TxLaw.Precedent.CorporateControl
