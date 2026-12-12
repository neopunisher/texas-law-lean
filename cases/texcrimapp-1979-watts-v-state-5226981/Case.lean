import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C5226981

open TxLaw.Rules.PE.CulpabilityAndParties

-- Stand-in date: the opinion gives none (see case.md).
#date "the offense was committed (stand-in)" (date 1978 1 1)
def committed : Day := date 1978 1 1

/-- § 30.02(a)(3), which names no culpable mental state. -/
def a3 : Definition := {}

#rules a3 committed

#claim "Holcomb reaffirmed: a culpable mental state is required for § 30.02(a)(3)" :
  s6_02b committed a3 = true ∧ (requiredMensOn committed a3).isSome = true

end Cases.C5226981
