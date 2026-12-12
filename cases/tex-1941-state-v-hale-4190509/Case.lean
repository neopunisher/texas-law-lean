import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1941-state-v-hale-4190509/case.md`, formalized. -/

namespace Cases.C4190509

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the temporary highway dump was finished" (date 1927 8 31)

/-- The dump across the creek bottom that overflowed the farm. No knowledge of
the harm is stated. -/
def dump : Harm := { taker := .state, forPublicUse := true }

#rules dump

#claim "The overflow damage is compensable under art. I § 17" :
  compensableHarm dump = true

#claim "The State could damage the land without paying or depositing first" :
  mayTakePossession true false false false = true

end Cases.C4190509
