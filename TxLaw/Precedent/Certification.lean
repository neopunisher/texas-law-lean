import TxLaw.Authority

/-!
# When the Supreme Court of Texas asks another state's court

*Minnesota Mining & Manufacturing Co. v. Nishika Ltd.*, 955 S.W.2d 853 (Tex.
1996): the Court certified, on its own motion, questions of Minnesota law with
no controlling precedent that were central to the case. Whether the law is
unsettled is an input. Whether the question is central is computed: it is when
the possible answers do not all lead to the same known result. That test is this
model's; *Nishika* states none.
-/

namespace TxLaw.Precedent.Certification

open TxLaw.Authority

def nishika : Node :=
  { key := "955_SW2d_853", kind := .precedent
    cite := "Minn. Mining & Mfg. Co. v. Nishika Ltd., 955 S.W.2d 853, 857-58 (Tex. 1996) (per curiam)"
    supplies := "The Court may certify to another state's highest court an unsettled question of that state's law central to the disposition of the case."
    source := "data/raw/scotx/precedents/955_SW2d_853.txt"
    words := "We have concluded that no controlling precedent exists on an issue of Minnesota law central to the disposition of the case before us." }

/-- The result of the case under one possible answer: `some b` if that answer
settles it (`b` says for whom), `none` if more would then have to be decided. -/
abbrev ResultUnder := Option Bool

/-- The case turns on the question unless both answers give the same known result. -/
def central (first second : ResultUnder) : Bool := !(first.isSome && first == second)

structure Question where
  /-- No controlling precedent decides it. -/
  unsettled : Bool
  underFirstAnswer : ResultUnder
  underSecondAnswer : ResultUnder
  deriving DecidableEq, Repr

def appropriate (q : Question) : Bool :=
  q.unsettled && central q.underFirstAnswer q.underSecondAnswer

/-- A question whose answers agree on the result is not certified, however
unsettled. -/
theorem same_result_not_central (u b : Bool) :
    appropriate ⟨u, some b, some b⟩ = false := by
  cases u <;> cases b <;> rfl

end TxLaw.Precedent.Certification
