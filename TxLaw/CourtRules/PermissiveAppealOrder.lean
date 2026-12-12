import TxLaw.Authority

/-!
# The trial court's permission to appeal: TRCP 168

The permission must be stated in the order to be appealed, identify the
controlling question of law, and say why an immediate appeal may materially
advance the termination of the litigation. Written from the text in
`data/derived/text/TRCP.jsonl`. The rule applies to cases filed on or after
September 1, 2011 (its comment).
-/

namespace TxLaw.CourtRules.PermissiveAppealOrder

open TxLaw.Authority

def trcp168 : Node :=
  { key := "TRCP-168", kind := .courtRule
    cite := "Tex. R. Civ. P. 168"
    supplies := "Permission to take an interlocutory appeal must be stated in the order appealed, identify the controlling question of law, and say why an appeal may materially advance the litigation."
    source := "data/derived/text/TRCP.jsonl"
    words := "Permission must be stated in the order to be appealed. An order previously issued may be amended to include such permission. The permission must identify the controlling question of law as to which there is a substantial ground for difference of opinion, and must state why an immediate appeal may materially advance the ultimate termination of the litigation." }

/-- What the trial court's written permission contains. -/
structure Permission where
  /-- It is in the order to be appealed (perhaps by amendment), not in a
  separate order. -/
  inOrderAppealed : Bool
  /-- It names the controlling question of law. -/
  identifiesQuestion : Bool
  /-- It states why an immediate appeal may materially advance termination. -/
  statesWhy : Bool
  deriving DecidableEq, Repr

/-- Does the permission meet Rule 168? -/
def complies (p : Permission) : Bool := p.inOrderAppealed && p.identifiesQuestion && p.statesWhy

/-- A permission given only in a separate order does not comply, however full. -/
theorem separate_order_fails (p : Permission) (h : p.inOrderAppealed = false) :
    complies p = false := by
  simp [complies, h]

end TxLaw.CourtRules.PermissiveAppealOrder
