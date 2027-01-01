import TxLaw.Rules.Court.CivilTime

/-!
# Rules for electronic filing in criminal cases 2.3 and 3.2: timely filing

When a document filed electronically in a criminal case is filed, and when
electronic service is complete. Written from
`data/derived/text/EFILE_CRIM.jsonl`.

The rule is the criminal twin of Tex. R. Civ. P. 21(f)(5); the two are proved to
agree.

**Not modelled.** Who must or may file electronically (1.2, 1.3), signatures and
format (1.4, 2.2), technical failure (2.3(b)), sensitive data (Rule 4). A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.CriminalEFiling

open TxLaw.Rules TxLaw.Rules.Court.CivilTime

/-- 2.3(a): the day a transmitted document is deemed filed; `none` while a
needed motion is not yet granted. -/
def rule2_3a (holiday : Holidays) (t : Transmission) : Option Day :=
  if t.needsLeave then t.leaveGranted else some (roll holiday t.day)

/-- 2.3(a), first sentence: timely if filed by the deadline (before midnight in
the court's time zone, unless a time of day is set). -/
def timely (holiday : Holidays) (deadline : Day) (t : Transmission) : Bool :=
  match rule2_3a holiday t with
  | some d => decide (d ≤ deadline)
  | none => false

/-- 3.2: electronic service is complete on transmission to the serving party's
filing service provider. -/
def rule3_2 (transmitted : Day) : Day := transmitted

def courtCites : List (RuleSet × String) :=
  [(.EFILE_CRIM, "2.3"), (.EFILE_CRIM, "3.2"), (.TRCP, "21")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- **The civil and criminal rules deem a document filed on the same day.** -/
theorem same_as_civil (h : Holidays) (t : Transmission) : rule2_3a h t = rule21f5 h t := rfl

/-- A document is never deemed filed before the day it was sent, when it needs no
leave. -/
theorem not_before_sent (h : Holidays) (day : Day) :
    ∃ d, rule2_3a h ⟨day, false, none⟩ = some d ∧ day ≤ d :=
  ⟨roll h day, rfl, le_roll h day⟩

/-- Sent on Sunday 13 December 2026, filed Monday. -/
example : rule2_3a noHolidays ⟨date 2026 12 13, false, none⟩ = some (date 2026 12 14) := by decide

end TxLaw.Rules.Court.CriminalEFiling
