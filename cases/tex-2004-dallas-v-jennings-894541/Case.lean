import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2004-dallas-v-jennings-894541/case.md`, formalized. -/

namespace Cases.C894541

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the sewage flood (1993; month and day assumed)" (date 1993 7 1)

/-- The City unclogged a sewer main; no evidence it knew a flood would follow. -/
def flood : Harm :=
  { taker := .politicalSubdivision, knewActWasCausingHarm := false,
    knewDamageSubstantiallyCertain := false, forPublicUse := true }

#rules flood

#claim "No intentional taking: the flood is not compensable under art. I § 17" :
  compensableHarm flood = false

#rejected "The intentional unclogging that flooded the home is itself a taking" :
  compensableHarm flood = true

end Cases.C894541
