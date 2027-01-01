import TxLaw.Rules.Core

/-!
# Business and Commerce Code § 27.01: fraud in real estate and stock transactions

From the official text, current through 2025.

**Not modelled.** Common-law fraud, materiality and reliance themselves
(findings), and the amount of damages. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.RealEstateAndStockFraud

structure Statement where
  /-- The transaction involves real estate or corporate stock. -/
  realEstateOrStock : Bool
  /-- A representation of a past or existing fact, or a promise to do an act. -/
  isPromise : Bool
  false_ : Bool
  material : Bool
  /-- A promise made intending not to fulfill it. -/
  noIntentToPerform : Bool := false
  toInduceContract : Bool
  reliedOn : Bool
  deriving DecidableEq, Repr

/-- (a). -/
def fraud (s : Statement) : Bool :=
  s.realEstateOrStock && s.false_ && s.material && s.toInduceContract && s.reliedOn &&
    (!s.isPromise || s.noIntentToPerform)

structure Recovery where
  actual : Bool
  exemplary : Bool
  feesAndCosts : Bool
  deriving DecidableEq, Repr

/-- (b), (c), (e): against the one who made the statement. -/
def againstMaker (s : Statement) (actualAwareness : Bool) : Recovery :=
  ⟨fraud s, fraud s && actualAwareness, fraud s⟩

/-- (d), (e): against one who knew, kept quiet and benefited. -/
def againstSilentBeneficiary (s : Statement) (actualAwareness disclosed benefited : Bool) :
    Recovery :=
  let liable := fraud s && actualAwareness && !disclosed && benefited
  ⟨false, liable, liable⟩

/-! ## Statements and proofs -/

def cites : List (Code × String) := [(.BC, "27.01")]

#guard citesExist cites

/-- **Exemplary damages need awareness.** -/
theorem no_awareness_no_exemplary (s : Statement) : (againstMaker s false).exemplary = false := by
  simp [againstMaker]

/-- **(d) names exemplary damages and not actual ones** for the silent beneficiary. -/
theorem silent_no_actual (s : Statement) (a d b : Bool) :
    (againstSilentBeneficiary s a d b).actual = false := rfl

def innocentMisstatement : Statement :=
  { realEstateOrStock := true, isPromise := false, false_ := true, material := true, toInduceContract := true, reliedOn := true }

/-- **An innocent misstatement is still fraud here.** -/
example : againstMaker innocentMisstatement false = ⟨true, false, true⟩ := by decide
example : fraud { innocentMisstatement with isPromise := true } = false := by decide
example : fraud { innocentMisstatement with realEstateOrStock := false } = false := by decide

namespace CaseLaw

/-- `silent_no_actual`. -/
def silentBeneficiaryActual : OpenQuestion where
  sections := [(.BC, "27.01")]
  question := "§ 27.01(d) says the silent beneficiary 'commits the fraud' and is liable for \
    exemplary damages. Is that person liable for actual damages too?"
  assumed := "Not on the words of (d) (`againstSilentBeneficiary`)."

theorem silentBeneficiaryActual_settled : Settled silentBeneficiaryActual := sorry

end CaseLaw

end TxLaw.Rules.BC.RealEstateAndStockFraud
