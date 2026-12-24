import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Government Code § 22.004(g): the directive behind Rule 91a

The Legislature told the Supreme Court to adopt a rule dismissing causes of
action with no basis in law or fact "on motion and without evidence", ruled on
within 45 days, and not applying to Family Code actions. This file records what
the statute demands of such a rule; `TxLaw/CourtRules/Rule91a.lean` checks the
rule the Court adopted against it.
-/

namespace TxLaw.Rules.GV.DismissalRuleDirective

open TxLaw.Authority

def node : Node :=
  { key := "GV-22.004", kind := .statute
    cite := "Tex. Gov't Code § 22.004(g)"
    supplies := "The Supreme Court must adopt rules dismissing baseless causes of action on motion, without evidence, ruled on within 45 days, outside the Family Code."
    source := "data/derived/text/GV.jsonl"
    words := "The supreme court shall adopt rules to provide for the dismissal of causes of action that have no basis in law or fact on motion and without evidence." }

/-- The features of a dismissal rule that subsection (g) speaks to. -/
structure DismissalRule where
  /-- Days after filing within which the motion must be granted or denied. -/
  rulingDays : Nat
  /-- Whether the rule reaches actions under the Family Code. -/
  reachesFamilyCode : Bool
  /-- Whether the motion is decided on evidence. -/
  takesEvidence : Bool
  /-- Whether the rule dismisses causes of action with no basis in law. -/
  dismissesNoBasisInLaw : Bool := true
  /-- Whether the rule dismisses causes of action with no basis in fact. -/
  dismissesNoBasisInFact : Bool := true
  /-- Whether the rule provides for dismissal on a motion. -/
  onMotion : Bool := true
  deriving DecidableEq, Repr

/-- Days (g) allows for the ruling. -/
def directiveDays : Nat := 45

/-- (g), first sentence: "dismissal of causes of action that have no basis in
law or fact on motion and without evidence". Both grounds must be provided. -/
def providesDismissal (r : DismissalRule) : Bool :=
  r.dismissesNoBasisInLaw && r.dismissesNoBasisInFact && r.onMotion && !r.takesEvidence

/-- (g): the dismissal the first sentence describes, ruled on "within 45 days of
the filing", and "shall not apply to actions under the Family Code". -/
def complies (r : DismissalRule) : Bool :=
  providesDismissal r && decide (r.rulingDays ≤ directiveDays) && !r.reachesFamilyCode

/-- A rule with everything (g) asks for. -/
def exRule : DismissalRule := { rulingDays := 45, reachesFamilyCode := false, takesEvidence := false }

#guard complies exRule
#guard !complies { exRule with dismissesNoBasisInLaw := false }
#guard !complies { exRule with dismissesNoBasisInFact := false }
#guard !complies { exRule with onMotion := false }

/-- No rule that reaches Family Code actions complies, however fast it is. -/
theorem family_code_never (r : DismissalRule) (h : r.reachesFamilyCode = true) :
    complies r = false := by
  simp [complies, h]

/-- A rule that lets the court take evidence does not comply. -/
theorem evidence_never (r : DismissalRule) (h : r.takesEvidence = true) :
    complies r = false := by
  simp [complies, providesDismissal, h]

/-- A rule that leaves out either ground, or does not act on motion, does not
comply. -/
theorem missing_ground_never (r : DismissalRule)
    (h : r.dismissesNoBasisInLaw = false ∨ r.dismissesNoBasisInFact = false ∨
      r.onMotion = false) : complies r = false := by
  rcases h with h | h | h <;> simp [complies, providesDismissal, h]

/-- A later ruling deadline than 45 days breaks the directive. -/
theorem slow_never (r : DismissalRule) (h : 45 < r.rulingDays) : complies r = false := by
  have : ¬ r.rulingDays ≤ 45 := by omega
  simp [complies, directiveDays, this]

def cites : List (Code × String) := [(.GV, "22.004")]

#guard citesExist cites

end TxLaw.Rules.GV.DismissalRuleDirective
