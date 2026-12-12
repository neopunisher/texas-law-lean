import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1773754

open TxLaw.Rules.PE.CulpabilityAndParties

#date "the offense was committed" (date 1976 4 28)
def committed : Day := date 1976 4 28

/-- § 30.02(a)(3): "enters a building or habitation and commits or attempts to
commit a felony or theft". It names no culpable mental state. -/
def a3 : Definition := {}

#rules a3 committed

#claim "A culpable mental state is required for § 30.02(a)(3) burglary" :
  s6_02b committed a3 = true ∧ (requiredMensOn committed a3).isSome = true

end Cases.C1773754
