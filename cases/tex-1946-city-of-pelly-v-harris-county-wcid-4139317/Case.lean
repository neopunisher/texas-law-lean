import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1946-city-of-pelly-v-harris-county-wcid-4139317/case.md`, formalized. -/

namespace Cases.C4139317

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the annexation ordinance passed first reading" (date 1945 12 8)

/-- The annexation ordinance under Pelly's charter, set against art. 1182a. -/
def annexation : Ordinance := { statuteOnSameSubject := true }

#rules annexation

#claim "Annexation by ordinance under the charter is not inconsistent with art. 1182a" :
  ordinanceValid annexation = true

#rejected "Injunction: the annexation ordinance is void as inconsistent with art. 1182a" :
  ordinanceValid annexation = false

end Cases.C4139317
