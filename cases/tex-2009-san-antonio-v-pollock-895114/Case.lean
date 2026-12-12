import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2009-san-antonio-v-pollock-895114/case.md`, formalized. -/

namespace Cases.C895114

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the exposure alleged (1994)" (date 1994 1 1)

/-- Landfill gas migrating to a neighbouring home; the City knew gas migrated and
tried to stop it, but did not know this property was being harmed. -/
def migration : Harm :=
  { taker := .politicalSubdivision, knewActWasCausingHarm := false,
    knewDamageSubstantiallyCertain := false, forPublicUse := true }

#rules migration

#claim "No taking: the City did not know it was damaging the property" :
  compensableHarm migration = false

#rejected "The nuisance, though only negligent, is compensable as a taking" :
  compensableHarm migration = true

end Cases.C895114
