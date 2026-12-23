import TxLaw.Rules.Core

/-!
# Penal Code § 22.07: terroristic threat

From the official text, current through 2025 (last amended by Acts 2017, 85th
Leg., R.S., ch. 440).

**What turns on the words.** The grade follows the intent, not what was
threatened. (c)(1) and (c)(2) raise only an offense under (a)(2): the same threat
to a judge made to interrupt the use of a courtroom is graded under (d)
(`judge_raises_only_a2`).

**Modelled.** (a)–(e) and (g). One threat can carry several of the intents, so
`offenses` returns each.

**Not modelled.** Whether what was threatened is an offense involving violence,
or a relation is family or household (§ 22.07(f), Family Code ch. 71) (findings);
free-speech limits on threats; whether one threat made with two intents can be
two convictions (`offenses` lists each intent the threat could be charged under).
A reading aid, not legal advice.

**Increases not computed here.** § 12.47 (bias) and § 12.49 (a controlled
substance) can raise these grades. For an offense on or after February 6,
2024, apply `TxLaw.Rules.PE.PunishmentIncreases.punishment` to the grade.
-/

namespace TxLaw.Rules.PE.TerroristicThreat

/-- "with intent to". (a)(1)–(6) -/
inductive Intent where
  /-- "cause a reaction of any type ... by an official or volunteer agency
  organized to deal with emergencies". (1) -/
  | emergencyReaction
  /-- "place any person in fear of imminent serious bodily injury". (2) -/
  | fearOfImminentInjury
  /-- "prevent or interrupt the occupation or use of a building, room", place or
  conveyance. (3) -/
  | interruptUse
  /-- "cause impairment or interruption of public communications", transport,
  water, gas, power or other service. (4) -/
  | impairPublicService
  /-- "place the public or a substantial group of the public in fear of serious
  bodily injury". (5) -/
  | publicFearOfSeriousInjury
  /-- "influence the conduct or activities of a branch or agency of" government. (6) -/
  | influenceGovernment
  deriving DecidableEq, Repr

structure Facts where
  /-- "threatens to commit any offense involving violence to any person or
  property". (a) -/
  threatensViolentOffense : Bool := true
  intents : List Intent
  /-- "against a member of the person's family or household or otherwise
  constitutes family violence". (c)(1) -/
  familyOrFamilyViolence : Bool := false
  /-- "committed against a public servant". (c)(2) -/
  publicServant : Bool := false
  /-- "against a person the actor knows is a peace officer or judge". (c-1) -/
  knownPeaceOfficerOrJudge : Bool := false
  /-- "the amount of economic loss suffered by the owner" from the prevention or
  interruption. (d), (g) -/
  pecuniaryLoss : Cents := 0
  deriving DecidableEq, Repr

/-- (b)–(e): the grade for one intent. -/
def grade (f : Facts) : Intent → Grade
  | .emergencyReaction => .classB
  | .fearOfImminentInjury =>
    if f.knownPeaceOfficerOrJudge then .stateJail
    else if f.familyOrFamilyViolence || f.publicServant then .classA
    else .classB
  | .interruptUse => if 1_500_00 ≤ f.pecuniaryLoss then .stateJail else .classA
  | .impairPublicService | .publicFearOfSeriousInjury | .influenceGovernment => .third

/-- (a): each intent the threat carries, with the grade it would be charged at. -/
def offenses (f : Facts) : List (Intent × Grade) :=
  if f.threatensViolentOffense then f.intents.map fun i => (i, grade f i) else []

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "22.07"), (.FA, "71.003"), (.FA, "71.004"), (.FA, "71.005"),
   (.PE, "12.21"), (.PE, "12.22"), (.PE, "12.34"), (.PE, "12.35")]

#guard citesExist cites

/-- **A judge as target raises only the (a)(2) offense.** -/
theorem judge_raises_only_a2 (f : Facts) (i : Intent) (h : i ≠ .fearOfImminentInjury)
    (x : Bool) : grade { f with knownPeaceOfficerOrJudge := x } i = grade f i := by
  cases i <;> first | rfl | exact absurd rfl h

/-- More loss never lowers the grade. -/
theorem loss_never_lowers (f : Facts) (more : Cents) (h : f.pecuniaryLoss ≤ more) :
    grade f .interruptUse ≤ grade { f with pecuniaryLoss := more } .interruptUse := by
  unfold grade
  dsimp only
  split
  · next hf =>
    rw [ite_eq_left (Nat.le_trans hf h)]
    exact Nat.le_refl _
  · split <;> decide

example : offenses { intents := [.fearOfImminentInjury] }
    = [(.fearOfImminentInjury, .classB)] := by decide
example : offenses { intents := [.fearOfImminentInjury], familyOrFamilyViolence := true }
    = [(.fearOfImminentInjury, .classA)] := by decide
example : offenses {
    intents := [.fearOfImminentInjury], publicServant := true,
    knownPeaceOfficerOrJudge := true } = [(.fearOfImminentInjury, .stateJail)] := by decide
/-- A bomb threat that empties a store and costs it $1,500. -/
example : offenses { intents := [.emergencyReaction, .interruptUse], pecuniaryLoss := 1_500_00 }
    = [(.emergencyReaction, .classB), (.interruptUse, .stateJail)] := by decide
example : offenses { intents := [.publicFearOfSeriousInjury], threatensViolentOffense := false } = [] := by decide

end TxLaw.Rules.PE.TerroristicThreat
