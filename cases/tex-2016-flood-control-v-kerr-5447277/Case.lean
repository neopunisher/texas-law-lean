import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2016-flood-control-v-kerr-5447277/case.md`, formalized. -/

namespace Cases.C5447277

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the first of the floods (1998; month and day assumed)" (date 1998 9 1)

/-- The County approved upstream development knowing of a general flood risk in
the watershed, not of damage to these homes. -/
def flooding : Harm :=
  { taker := .politicalSubdivision, knewActWasCausingHarm := false,
    knewDamageSubstantiallyCertain := false, forPublicUse := true }

#rules flooding

#claim "No taking: a general risk of flooding somewhere is not the required intent" :
  compensableHarm flooding = false

#rejected "The homeowners' flooding can be compensated as a taking" :
  compensableHarm flooding = true

end Cases.C5447277
