import TxLaw.Authority

/-!
# Texas Rule of Appellate Procedure 56.2: moot cases in the Supreme Court

"If a case is moot, the Supreme Court may, after notice to the parties, grant
the petition and, without hearing argument, dismiss the case or the appealable
portion of it without addressing the merits of the appeal."
-/

namespace TxLaw.CourtRules.MootCases

open TxLaw.Authority

def trap56_2 : Node :=
  { key := "TRAP-56.2", kind := .courtRule
    cite := "Tex. R. App. P. 56.2"
    supplies := "The Supreme Court may, after notice, grant a petition and dismiss a moot case without argument or reaching the merits."
    source := "data/derived/text/TRAP.jsonl"
    words := "If a case is moot, the Supreme Court may, after notice to the parties, grant the petition and, without hearing argument, dismiss the case" }

/-- The posture of a petition in a case said to be moot. -/
structure Posture where
  moot : Bool
  noticeToParties : Bool
  deriving DecidableEq, Repr

/-- The Court may dismiss without argument or merits. -/
def mayDismissWithoutMerits (p : Posture) : Bool := p.moot && p.noticeToParties

/-- **A live case is not dismissed under this rule.** -/
theorem live_case_no_dismissal (p : Posture) (h : p.moot = false) :
    mayDismissWithoutMerits p = false := by
  simp [mayDismissWithoutMerits, h]

end TxLaw.CourtRules.MootCases
