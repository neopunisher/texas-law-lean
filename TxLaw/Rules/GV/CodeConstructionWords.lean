import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Government Code § 311.016: what "may", "shall" and "must" do in a code

The Code Construction Act's constructions of the permissive and mandatory
words. They apply "unless the context in which the word or phrase appears
necessarily requires a different construction or unless a different
construction is expressly provided by statute".
-/

namespace TxLaw.Rules.GV.CodeConstructionWords

open TxLaw.Rules TxLaw.Authority

def s311_016 : Node :=
  { key := "GV-311.016", kind := .statute, cite := "Tex. Gov't Code § 311.016"
    supplies := "\"May\" grants discretion, permission or a power; \"shall\" imposes a duty; \"must\" states a condition precedent."
    source := "data/derived/text/GV.jsonl"
    words := "creates discretionary authority or grants permission or a power." }

/-- The words § 311.016(1)-(7) construes. -/
inductive Word where
  | may | shall | must | isEntitledTo | mayNot | isNotEntitledTo | isNotRequiredTo
  deriving DecidableEq, Repr

inductive Effect where
  | permission
  | duty
  | conditionPrecedent
  | right
  | prohibition
  | negatesRight
  | negatesDuty
  deriving DecidableEq, Repr

/-- § 311.016(1)-(7). -/
def defaultEffect : Word → Effect
  | .may => .permission
  | .shall => .duty
  | .must => .conditionPrecedent
  | .isEntitledTo => .right
  | .mayNot => .prohibition
  | .isNotEntitledTo => .negatesRight
  | .isNotRequiredTo => .negatesDuty

/-- A word as a statute uses it. -/
structure Use where
  word : Word
  /-- What the context necessarily requires, or a statute expressly provides,
  if it differs. -/
  otherwise : Option Effect := none
  deriving DecidableEq, Repr

/-- § 311.016, lead-in and (1)-(7). -/
def effect (u : Use) : Effect := u.otherwise.getD (defaultEffect u.word)

def cites : List (Code × String) := [(.GV, "311.016")]

#guard citesExist cites

/-- A bare "may" imposes no duty and states no condition. -/
theorem may_is_permission : effect { word := .may } = .permission := rfl

theorem may_not_mandatory :
    effect { word := .may } ≠ .duty ∧ effect { word := .may } ≠ .conditionPrecedent := by decide

end TxLaw.Rules.GV.CodeConstructionWords
