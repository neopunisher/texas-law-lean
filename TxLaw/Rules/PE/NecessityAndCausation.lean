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

def concurrentCauseProviso_ruling : Ruling concurrentCauseProviso where
  citation := "Robbins v. State, 717 S.W.2d 348, 351 (Tex. Crim. App. 1986) (op. on reh'g)"
  opinion := 2461089
  court := .highest
  words := "However, § 6.04(a) further defines and limits the “but for” causality for concurrent \
    causes by the last phrase, “unless the concurrent cause was clearly sufficient to produce \
    the result and the conduct of the actor clearly insufficient.” If the additional cause, \
    other than the defendant s conduct, is clearly sufficient, by itself, to produce the \
    result and the defendant’s conduct, by itself, is clearly insufficient, then the defendant \
    cannot be convicted."
  holding := "The exception is applied as written, as a limit on but-for causation where causes concur: \
    the actor's conduct alone, or it and the other cause together, may satisfy 'but for', but \
    if the other cause was clearly sufficient by itself and the conduct clearly insufficient, \
    he cannot be convicted. A charge allowing conviction if intoxication merely 'contributed' \
    to the death, without that limit, was error. No concurrent cause had in fact been raised; \
    the court reviewed the charge because its wording put the issue to the jury, and remanded \
    for a harm analysis."
  changed := false
  currency := "PE 6.04 was last amended in 1993; the words of (a) are those Robbins construed."

end CaseLaw

end TxLaw.Rules.PE.NecessityAndCausation
