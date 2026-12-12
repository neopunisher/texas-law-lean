import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1949-highway-department-v-weber-5082281/case.md`, formalized. -/

namespace Cases.C5082281

#date "the fire was set" (date 1945 8 23)

/-- A grass fire set in highway maintenance that spread to a hay crop by negligence. -/
def fire : Harm :=
  { taker := .state
    knewActWasCausingHarm := false
    knewDamageSubstantiallyCertain := false
    forPublicUse := true
    ownerConsented := false }

#rules fire

#claim "The burned hay crop is not compensable under art. I § 17" :
  compensableHarm fire = false

#rejected "Court of Civil Appeals: the destruction is compensable; judgment for Weber" :
  compensableHarm fire = true

end Cases.C5082281
