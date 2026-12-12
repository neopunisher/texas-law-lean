import TxLaw.Authority

/-!
# Delaware Supreme Court Rule 41: certifying a question of Delaware law

The rule's text is not in this project; `words` are those the 4 December 2026
opinion in No. 25-0557 quotes from it, and nothing beyond that quotation and the
opinion's description of Rule 41(b)(iii) is modelled. Whether the Delaware
court accepts is its own decision.
-/

namespace TxLaw.CourtRules.DelawareCertification

open TxLaw.Authority

def rule41 : Node :=
  { key := "DEL-SCT-R-41", kind := .courtRule
    cite := "Del. Sup. Ct. R. 41(a)(ii), (b)(iii)"
    supplies := "Another state's highest appellate court may certify, before deciding, a question of Delaware law arising before it when there is an important and urgent reason for an immediate determination."
    source := "data/raw/scotx/2026-12-04/txt/250557.txt"
    words := "if there is an important and urgent reason for an immediate determination of such question or questions by this Court." }

structure Request where
  /-- The requester is "the highest appellate court of another state". -/
  highestCourtOfAnotherState : Bool
  /-- A question of Delaware law arises in a matter before it. -/
  delawareQuestionPending : Bool
  /-- It certifies "before issuing its decision". -/
  beforeDecision : Bool
  /-- R. 41(b)(iii): construction of a Delaware statute "which has not been, but
  should be, settled", which the opinion calls an example of an "important and
  urgent reason". The model still asks for urgency separately, as the Court
  argues it separately. -/
  unsettledStatute : Bool := false
  /-- Another important reason. -/
  otherImportantReason : Bool := false
  /-- An immediate determination is urgently needed. -/
  urgent : Bool := false
  deriving DecidableEq, Repr

def authorized (r : Request) : Bool :=
  r.highestCourtOfAnotherState && r.delawareQuestionPending && r.beforeDecision &&
    (r.unsettledStatute || r.otherImportantReason) && r.urgent

/-- In this model an unsettled statute alone is not enough without urgency. -/
theorem urgency_needed (r : Request) (h : r.urgent = false) : authorized r = false := by
  simp [authorized, h]

end TxLaw.CourtRules.DelawareCertification
