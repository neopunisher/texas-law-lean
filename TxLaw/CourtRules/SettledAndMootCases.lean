import TxLaw.Authority

/-!
# Settled cases in the Supreme Court: TRAP 56.3

The rule says what the Court **may** do: it does not make the parties'
agreement bind it. Written from the text in `data/derived/text/TRAP.jsonl`.
Rule 56.2 (moot cases) is in `CourtRules/MootCases`.
-/

namespace TxLaw.CourtRules.SettledAndMootCases

open TxLaw.Authority

def trap56_3 : Node :=
  { key := "TRAP-56.3", kind := .courtRule
    cite := "Tex. R. App. P. 56.3"
    supplies := "In a settled case the Supreme Court may, on the parties' motion and without considering the merits, render a judgment to carry out the agreement; its order does not vacate the court of appeals' opinion unless it says so."
    source := "data/derived/text/TRAP.jsonl"
    words := "In any event, the Supreme Court's order does not vacate the court of appeals' opinion unless the order specifically provides otherwise." }

/-- The order the Court enters on a settlement. -/
structure SettlementOrder where
  setsAsideJudgment : Bool
  /-- The order specifically says the opinion is vacated. -/
  saysOpinionVacated : Bool
  deriving DecidableEq, Repr

/-- 56.3: is the court of appeals' opinion vacated? Setting aside its judgment
does not do it. -/
def opinionVacated (o : SettlementOrder) : Bool := o.saysOpinionVacated

/-- Setting the judgment aside, without more, leaves the opinion. -/
theorem judgment_is_not_opinion :
    opinionVacated { setsAsideJudgment := true, saysOpinionVacated := false } = false := rfl

end TxLaw.CourtRules.SettledAndMootCases
