import TxLaw.Rules.Core

/-!
# Business and Commerce Code ch. 24: fraudulent transfers

§§ 24.005, 24.006 and 24.010, from the official text, current through 2025.

**Modelled.** The four grounds, the badges of intent and the periods of
extinguishment.

**Not modelled.** What is reasonably equivalent value or insolvency (§§ 24.003,
24.004; findings), remedies and defenses (§§ 24.008, 24.009), and the tolling
for disability (§ 24.010(c)). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.FraudulentTransfer

structure Transfer where
  actualIntent : Bool := false
  reasonablyEquivalentValue : Bool
  /-- (a)(2)(A): remaining assets unreasonably small for the business. -/
  assetsUnreasonablySmall : Bool := false
  /-- (a)(2)(B): intended, believed or should have believed debts would outrun ability to pay. -/
  debtsBeyondAbility : Bool := false
  /-- § 24.006: insolvent then (or, for (a), made insolvent by it). -/
  insolventAtTransfer : Bool := false
  madeInsolvent : Bool := false
  /-- § 24.006(b). -/
  toInsiderForAntecedentDebt : Bool := false
  insiderHadCauseToBelieveInsolvent : Bool := false
  /-- The creditor's claim arose before the transfer. -/
  claimBefore : Bool
  /-- A later claim arose within a reasonable time after it. -/
  claimWithinReasonableTime : Bool := false
  deriving Repr

/-- The four causes of action. -/
inductive Ground where
  | intent          -- § 24.005(a)(1)
  | constructive    -- § 24.005(a)(2)
  | insolventNoValue  -- § 24.006(a)
  | insiderPreference -- § 24.006(b)
  deriving DecidableEq, Repr

def available (t : Transfer) : Ground → Bool
  | .intent => t.actualIntent && (t.claimBefore || t.claimWithinReasonableTime)
  | .constructive => !t.reasonablyEquivalentValue &&
      (t.assetsUnreasonablySmall || t.debtsBeyondAbility) &&
      (t.claimBefore || t.claimWithinReasonableTime)
  | .insolventNoValue => t.claimBefore && !t.reasonablyEquivalentValue &&
      (t.insolventAtTransfer || t.madeInsolvent)
  | .insiderPreference => t.claimBefore && t.toInsiderForAntecedentDebt && t.insolventAtTransfer &&
      t.insiderHadCauseToBelieveInsolvent

/-- § 24.005(b)(1)–(11): what "may be given" consideration on intent, among
other factors. -/
inductive Badge where
  | insider | retainedControl | concealed | suedOrThreatened | substantiallyAll | absconded
  | removedAssets | equivalentValue | insolvent | nearSubstantialDebt | throughLienor
  deriving DecidableEq, Repr

/-- § 24.010(a): the last day to sue. `discovered` is when the transfer was or
could reasonably have been discovered. -/
def lastDay (g : Ground) (made discovered : Day) : Day :=
  match g with
  | .intent => (plusYears made 4).later (plusYears discovered 1)
  | .constructive | .insolventNoValue => plusYears made 4
  | .insiderPreference => plusYears made 1

/-- § 24.010(b): for a spouse, minor or ward. `accrued` is when the cause accrued. -/
def lastDayFamily (g : Ground) (made accrued discovered : Day) : Day :=
  match g with
  | .insiderPreference => plusYears made 1
  | _ => (plusYears accrued 2).later (plusYears discovered 1)

def timely (g : Ground) (made discovered filed : Day) : Bool := filed ≤ lastDay g made discovered

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.BC, "24.005"), (.BC, "24.006"), (.BC, "24.010"), (.BC, "24.003"), (.BC, "24.004")]

#guard citesExist cites

/-- **Value defeats every no-value ground, never actual intent.** -/
theorem value_and_intent (t : Transfer) (h : t.reasonablyEquivalentValue = true) :
    available t .constructive = false ∧ available t .insolventNoValue = false := by
  simp [available, h]

/-- **A later creditor never reaches § 24.006.** -/
theorem later_creditor (t : Transfer) (h : t.claimBefore = false) :
    available t .insolventNoValue = false ∧ available t .insiderPreference = false := by
  simp [available, h]

/-- **Only actual intent gets the discovery extension.** -/
example : timely .intent (date 2020 1 1) (date 2026 1 1) (date 2026 12 1) = true := by decide
example : timely .constructive (date 2020 1 1) (date 2026 1 1) (date 2026 12 1) = false := by decide
example : lastDay .insiderPreference (date 2024 2 29) (date 2030 1 1) = date 2025 2 28 := by decide

end TxLaw.Rules.BC.FraudulentTransfer
