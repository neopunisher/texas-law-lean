import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1931-city-of-amarillo-v-ware-4168340/case.md`, formalized. -/

namespace Cases.C4168340

#date "the storm sewer was put into service" (date 1928 4 1)

/-- A city storm sewer that throws diverted water onto Ware's land, over his protest. -/
def sewer : Harm :=
  { taker := .politicalSubdivision
    knewActWasCausingHarm := true
    forPublicUse := true
    ownerConsented := false
    sharedByCommunity := false }

#rules sewer

#claim "Ware may recover under art. I § 17 without showing negligence" :
  compensableHarm sewer = true

end Cases.C4168340
