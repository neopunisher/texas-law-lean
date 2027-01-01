import TxLaw.Rules.Core

/-!
# Penal Code §§ 6.04 and 9.22: causation and necessity

From the official text, current through 2025 (both last amended 1993).

**Not modelled.** The burden of proof (§ 2.03), other justifications in chapter
9, and when a cause is "clearly" sufficient (a finding). A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.PE.NecessityAndCausation

/-! ## § 6.04: causation -/

structure Causation where
  /-- "the result would not have occurred but for his conduct". -/
  butFor : Bool
  /-- "the concurrent cause was clearly sufficient to produce the result". -/
  concurrentClearlySufficient : Bool := false
  /-- "the conduct of the actor clearly insufficient". -/
  actorClearlyInsufficient : Bool := false
  deriving DecidableEq, Repr

/-- (a). -/
def causes (c : Causation) : Bool :=
  c.butFor && !(c.concurrentClearlySufficient && c.actorClearlyInsufficient)

/-- How what happened differs from what the actor desired, contemplated or risked. -/
inductive Difference where
  | none | differentOffense | differentPersonOrProperty | other
  deriving DecidableEq, Repr

/-- (b): (1) and (2) are no defense. A choice: "the only difference" is one of
them at a time. -/
def transferred (d : Difference) : Bool :=
  d == .differentOffense || d == .differentPersonOrProperty

/-! ## § 9.22: necessity -/

structure Necessity where
  /-- (1): reasonably believes the conduct is immediately necessary to avoid imminent harm. -/
  reasonableBeliefImmediatelyNecessary : Bool
  /-- (2): avoiding the harm "clearly" outweighs the harm the law guards against. -/
  clearlyOutweighs : Bool
  /-- (3): a legislative purpose to exclude the justification "plainly appears". -/
  legislativeExclusion : Bool := false
  deriving DecidableEq, Repr

def necessity (n : Necessity) : Bool :=
  n.reasonableBeliefImmediatelyNecessary && n.clearlyOutweighs && !n.legislativeExclusion

/-! ## Statements and proofs -/

def cites : List (Code × String) := [(.PE, "6.04"), (.PE, "9.22"), (.PE, "9.02"), (.PE, "2.03")]

#guard citesExist cites

/-- **Nothing is caused without but-for.** -/
theorem butFor_necessary (c : Causation) (h : c.butFor = false) : causes c = false := by
  simp [causes, h]

/-- **The "unless" clause can be idle.** If a cause clearly sufficient by itself
would have produced the result without the actor, then but-for already fails,
and (a) means no more than but-for. -/
theorem proviso_idle (c : Causation)
    (h : c.concurrentClearlySufficient = true → c.butFor = false) : causes c = c.butFor := by
  cases hb : c.butFor
  · simp [causes, hb]
  · cases hs : c.concurrentClearlySufficient
    · simp [causes, hb, hs]
    · simp [hs, hb] at h

/-- **Each of necessity's three conditions is needed.** -/
theorem necessity_iff (n : Necessity) : necessity n = true ↔
    n.reasonableBeliefImmediatelyNecessary = true ∧ n.clearlyOutweighs = true ∧
      n.legislativeExclusion = false := by
  simp [necessity, and_assoc]

example : causes { butFor := true, concurrentClearlySufficient := true } = true := by decide
def swamped : Causation :=
  { butFor := true, concurrentClearlySufficient := true, actorClearlyInsufficient := true }

example : causes swamped = false := by decide
example : transferred .differentPersonOrProperty = true := by decide
example : necessity { reasonableBeliefImmediatelyNecessary := true, clearlyOutweighs := false }
    = false := by decide

namespace CaseLaw

/-- `proviso_idle`. -/
def concurrentCauseProviso : OpenQuestion where
  sections := [(.PE, "6.04")]
  question := "§ 6.04(a) requires but-for cause and then excepts a clearly sufficient concurrent \
    cause with clearly insufficient conduct. Does the exception ever excuse conduct that is a \
    but-for cause?"
  assumed := "It is applied as written to a but-for cause (`causes`)."

theorem concurrentCauseProviso_settled : Settled concurrentCauseProviso := sorry

end CaseLaw

end TxLaw.Rules.PE.NecessityAndCausation
