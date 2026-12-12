import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties

/-! Bocanegra v. State (1977): see case.md. -/

namespace Cases.C2452348

#date "the welfare fraud alleged, on or about 30 April 1974" (date 1974 4 30)
def committed : Day := date 1974 4 30

/-- Former art. 695c, § 34(2): obtaining excess assistance by a "wilfully false
statement ... or by other fraudulent means"; none of the four states of § 6.02(d). -/
def welfareFraud : Definition := { prescribes := none, saysNoneRequired := false, offense := .other }

#rules welfareFraud committed

#claim "§ 34(2) requires intent, knowledge or recklessness" :
  requiredMensOn committed welfareFraud = some .reckless

#claim "Each of intent, knowledge and recklessness suffices" :
  s6_02a (requiredMensOn committed welfareFraud) (some .intentional) = true ∧
  s6_02a (requiredMensOn committed welfareFraud) (some .knowing) = true ∧
  s6_02a (requiredMensOn committed welfareFraud) (some .reckless) = true

#claim "Less than recklessness, or no culpable mental state at all, does not" :
  s6_02a (requiredMensOn committed welfareFraud) (some .criminalNegligence) = false ∧
  s6_02a (requiredMensOn committed welfareFraud) none = false

#rejected "The statute plainly dispenses with any mental element" :
  requiredMensOn committed welfareFraud = none

end Cases.C2452348
