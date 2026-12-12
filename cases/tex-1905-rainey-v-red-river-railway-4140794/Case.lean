import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1905-rainey-v-red-river-railway-4140794/case.md`, formalized. -/

namespace Cases.C4140794

#date "the case was decided" (date 1905 11 9)

/-- Noise, smoke and jarring from a railway's switch yard and roundhouse beside
Rainey's house: agreed to be unavoidable, found not shared by the community. -/
def yards : Harm :=
  { taker := .entityWithEminentDomain
    knewActWasCausingHarm := true
    forPublicUse := true
    ownerConsented := false
    sharedByCommunity := false }

#rules yards

#claim "Rainey has a right to compensation under art. I § 17" :
  compensableHarm yards = true

end Cases.C4140794
