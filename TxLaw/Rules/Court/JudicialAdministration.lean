import TxLaw.Rules.Court.CivilTime

/-!
# Tex. R. Jud. Admin. 6 and 12: time standards and requests for judicial records

The dates a court "should, so far as reasonably possible" meet, and the
deadlines a records custodian must meet. Written from
`data/derived/text/TRJA.jsonl`.

Rule 6.1 and 6.2 are standards, not limits: missing one has no consequence
stated in the rule, and especially complex cases are excepted (6.1(d)). Calendar
days are counted.

**Not modelled.** What is a judicial record and what is exempt (12.2, 12.3,
12.5), costs (12.7), the special committee's procedure (12.9(f)–(i)), sanctions
(12.10), reporting (6.3 onwards), and the other rules of judicial administration.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.JudicialAdministration

open TxLaw.Rules

/-- The cases of Rule 6.1(a)–(b). -/
inductive Kind where
  | civilJury
  | civilNonjury
  | familyContested
  | familyUncontested
  deriving DecidableEq, Repr

/-- 6.1(a), (b): months from appearance. -/
def months : Kind → Nat
  | .civilJury => 18
  | .civilNonjury => 12
  | .familyContested => 6
  | .familyUncontested => 3

def isFamily : Kind → Bool
  | .familyContested | .familyUncontested => true
  | _ => false

/-- 6.1(a), (b): the target day. For a family case with a waiting period under
the Family Code, the later of that and the same months after the period
expires. -/
def rule6_1 (k : Kind) (appearance : Day) (waitingPeriodEnds : Option Day := none) : Day :=
  let fromAppearance := plusMonths appearance (months k)
  match waitingPeriodEnds with
  | some w => if isFamily k then fromAppearance.later (plusMonths w (months k)) else fromAppearance
  | none => fromAppearance

/-- 6.1(c)(2): a juvenile adjudicatory or transfer hearing: 10 days after
admission for a detained juvenile, otherwise 30 days after the petition. -/
def rule6_1c2 (detained : Bool) (admittedOrFiled : Day) : Day :=
  admittedOrFiled.plus (if detained then 10 else 30)

/-- 6.1(c)(3): the disposition hearing, 15 days after the adjudication. -/
def rule6_1c3 (adjudication : Day) : Day := adjudication.plus 15

/-- 6.2: parental termination, child protection and certification appeals: 180
days, in the court of appeals from the notice of appeal and in the Supreme Court
from the petition for review. -/
def rule6_2 (filed : Day) : Day := filed.plus 180

/-- 12.6(b): the custodian must act, "not more than 14 days" after actual
receipt. A referred request starts when the custodian receives it (12.6(f)). -/
def rule12_6b (custodianReceived : Day) : Day := custodianReceived.plus 14

/-- 12.8(b): a denial within 14 days of receipt, or before a deadline extended
under 12.6(b)(2). -/
def rule12_8b (received : Day) (extendedDeadline : Option Day := none) : Day :=
  extendedDeadline.getD (received.plus 14)

/-- 12.9(c): the petition for review of a denial, within 30 days after notice. -/
def rule12_9c (noticeOfDenial : Day) : Day := noticeOfDenial.plus 30

/-- 12.9(e): the custodian's response, within 14 days of the Director's
notice. -/
def rule12_9e (notice : Day) : Day := notice.plus 14

/-- 12.9(j)(1): the committee's decision, within 60 days of the Director's
receipt of the petition. -/
def rule12_9j (received : Day) : Day := received.plus 60

def courtCites : List (RuleSet × String) := [(.TRJA, "6"), (.TRJA, "12")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- A waiting period never moves a family case's target earlier. -/
theorem waiting_period_not_earlier (k : Kind) (a w : Day) :
    rule6_1 k a ≤ rule6_1 k a (some w) := by
  unfold rule6_1
  simp only []
  split
  · exact Day.le_later _ _
  · exact Nat.le_refl _

/-- A waiting period is irrelevant to a civil case. -/
theorem waiting_period_civil (a w : Day) : rule6_1 .civilJury a (some w) = rule6_1 .civilJury a :=
  rfl

example : rule6_1 .civilJury (date 2026 12 4) = date 2028 6 4 := by decide
example : rule6_1 .familyUncontested (date 2026 12 4) (some (date 2027 2 2))
    = date 2027 5 2 := by decide

end TxLaw.Rules.Court.JudicialAdministration
