import TxLaw.Rules.Court.CivilTime

/-!
# Procedural Rules for the Removal or Retirement of Judges 3–6, 8, 10: deadlines

How long a complaint may be filed, how long the Commission and the courts that
review it have, and what the judge has to do and by when. Written from
`data/derived/text/JUDGE_DISCIPLINE.jsonl`.

The rules state no method of counting days, so calendar days are counted and
nothing is carried past a weekend or holiday; "business days" are counted as
such, with holidays an input.

**Not modelled.** What is misconduct, the sanctions, the informal and formal
proceedings themselves, confidentiality (Rule 12) and the suspension of Rule 5.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.JudicialConduct

open TxLaw.Rules

/-- A misconduct complaint. -/
structure Complaint where
  occurred : Day
  /-- When the complainant knew or should have known of it, if later. -/
  knew : Option Day := none
  filed : Day
  deriving DecidableEq

/-- 3(d): within seven years after the misconduct occurred, or after the
complainant knew or should have known of it. -/
def rule3d (c : Complaint) : Bool :=
  decide (c.filed ≤ plusYears c.occurred 7) ||
  match c.knew with
  | some k => decide (c.filed ≤ plusYears k 7)
  | none => false

/-- 3(e): additional documentation within 45 days after filing. -/
def rule3e (filed : Day) : Day := filed.plus 45

/-- 3(g): a Commission-initiated complaint, within 45 days of the report. -/
def rule3g (reportReceived : Day) : Day := reportReceived.plus 45

/-- 3(i)(1): one request for reconsideration, within 30 days after notice of
dismissal, with new evidence. -/
def rule3i1 (noticeReceived requested : Day) (earlierRequests : Nat) (newEvidence : Bool) : Bool :=
  decide (requested ≤ noticeReceived.plus 30) && earlierRequests == 0 && newEvidence

/-- 3(i)(2): denied by operation of law if not reopened within 60 days. -/
def rule3i2 (requested : Day) : Day := requested.plus 60

/-- 4(g), (i), (j): the last day for the Commission's report, from the first
meeting at which the complaint was in the staff report: 120 days; 240 with an
extension; and, for multiple complaints, up to 90 after that extension
expires. -/
def reportDue (firstMeeting : Day) (extended multipleExtension : Bool) : Day :=
  if extended then
    if multipleExtension then (firstMeeting.plus 240).plus 90 else firstMeeting.plus 240
  else firstMeeting.plus 120

/-- 5(d): the answer to formal charges, within 15 days after service of the
notice. -/
def rule5d (served : Day) : Day := served.plus 15

/-- 6(b): the request for a Special Court of Review, within 30 days after the
order issues. -/
def rule6b (orderIssued : Day) : Day := orderIssued.plus 30

/-- 6(c), (d): the court is selected within 10 days of the request, and the
charging document filed within 15 days after that. -/
def rule6c (requested : Day) : Day := requested.plus 10
def rule6d (appointed : Day) : Day := appointed.plus 15

/-- 6(f)(2), (3): the hearing, within 30 days after the charging document, with
continuances of at most 60 days in all. -/
def rule6f (chargingFiled : Day) (continuanceDays : Nat) : Day :=
  chargingFiled.plus (30 + min continuanceDays 60)

/-- 6(h): the decision within 60 days after the hearing. -/
def rule6h (hearing : Day) : Day := hearing.plus 60

/-- 8(e), (f), (k), (m): the petition to reject a recommendation for removal,
the response, the Review Tribunal's decision, and rehearing. -/
def rule8e (initialFilings : Day) : Day := initialFilings.plus 30
def rule8f (petitionFiled : Day) : Day := petitionFiled.plus 20
def rule8k (initialFilings : Day) : Day := initialFilings.plus 90
def rule8m (decision : Day) : Day := decision.plus 15

/-- 10(b): a suspended judge's request for a hearing, within 30 days after
receiving the order; the hearing within 30 days of the request, and the
Commission's answer within 60 days of the hearing. -/
def rule10bRequest (orderReceived : Day) : Day := orderReceived.plus 30
def rule10bHearing (requested : Day) : Day := requested.plus 30
def rule10bNotice (hearing : Day) : Day := hearing.plus 60

def courtCites : List (RuleSet × String) :=
  [(.JUDGE_DISCIPLINE, "3"), (.JUDGE_DISCIPLINE, "4"), (.JUDGE_DISCIPLINE, "5"),
   (.JUDGE_DISCIPLINE, "6"), (.JUDGE_DISCIPLINE, "8"), (.JUDGE_DISCIPLINE, "10")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- **A second request for reconsideration is never good.** -/
theorem only_one_reconsideration (n r : Day) (k : Nat) (e : Bool) :
    rule3i1 n r (k + 1) e = false := by
  simp [rule3i1]

/-- **Continuances cannot push the hearing past 90 days** after the charging
document. -/
theorem hearing_within_90 (filed : Day) (n : Nat) : rule6f filed n ≤ filed.plus 90 := by
  show filed.n + (30 + min n 60) ≤ filed.n + 90
  omega

/-- The longest the Commission can take is 330 days from the first meeting. -/
theorem report_within_330 (m : Day) (a b : Bool) : reportDue m a b ≤ m.plus 330 := by
  unfold reportDue
  split
  · split
    · show m.n + 240 + 90 ≤ m.n + 330
      omega
    · show m.n + 240 ≤ m.n + 330
      omega
  · show m.n + 120 ≤ m.n + 330
    omega

/-- Conduct of 2018 learned of in 2025 is still within time in 2026. -/
example : rule3d ⟨date 2018 1 5, none, date 2026 12 4⟩ = false := by decide
example : rule3d ⟨date 2018 1 5, some (date 2025 3 1), date 2026 12 4⟩ = true := by decide

/-! ## Questions the text leaves open -/

namespace CaseLaw

def sevenYearsFromWhich : OpenQuestion where
  sections := []
  question := "R. Removal or Retirement of Judges 3(d): a complaint must be filed within 7 years after the misconduct occurred 'or' the complainant knew or should have known of it. Is the later of the two the measure, or does the period end when either seven years has run?"
  assumed := "The later (`rule3d`): filing within seven years of either event is within the rule's words."

theorem sevenYearsFromWhich_settled : Settled sevenYearsFromWhich := sorry

def judicialDaysOnWeekends : OpenQuestion where
  sections := []
  question := "R. Removal or Retirement of Judges: when a period of days ends on a Saturday, Sunday or legal holiday, does it run to the next business day? These rules state no method of counting."
  assumed := "Calendar days as written."

theorem judicialDaysOnWeekends_settled : Settled judicialDaysOnWeekends := sorry

end CaseLaw

end TxLaw.Rules.Court.JudicialConduct
