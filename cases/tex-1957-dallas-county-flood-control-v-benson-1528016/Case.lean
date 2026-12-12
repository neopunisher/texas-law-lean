import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1957-dallas-county-flood-control-v-benson-1528016/case.md`, formalized. -/

namespace Cases.C1528016

#date "the case was decided (the spraying is not dated)" (date 1957 10 23)

/-- Weed killer sprayed in a floodway drifted to cotton three miles away. -/
def drift : Harm :=
  { taker := .politicalSubdivision
    knewActWasCausingHarm := false
    knewDamageSubstantiallyCertain := false
    forPublicUse := true
    ownerConsented := false }

#rules drift

#claim "The damaged cotton is not compensable under art. I § 17" :
  compensableHarm drift = false

#rejected "Court of Civil Appeals: the drift presents a taking under § 17" :
  compensableHarm drift = true

end Cases.C1528016
