import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1996-felts-v-harris-county-2469579/case.md`, formalized. -/

namespace Cases.C2469579

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the Feltses sold the home" (date 1990 9 1)

/-- Parkway traffic noise, projected by the county and shared by the neighbours. -/
def noise : Harm :=
  { taker := .politicalSubdivision, knewDamageSubstantiallyCertain := true, forPublicUse := true,
    sharedByCommunity := true }

#rules noise

#claim "The traffic noise is community damage, not compensable under art. I § 17" :
  compensableHarm noise = false

#rejected "Trial court: the owners are due compensation for the noise" :
  compensableHarm noise = true

end Cases.C2469579
