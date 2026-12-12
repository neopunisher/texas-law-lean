import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1984-nelson-v-krusen-2437131/case.md`, formalized. -/

namespace Cases.C2437131

#date "the disease was diagnosed" (date 1980 2 20)

/-- The parents' wrongful birth claim. The filing day is not stated. -/
def parents : Filing :=
  { source := .commonLaw, deadline := date 1978 11 24, filed := date 1980 2 20,
    discoverable := date 1980 2 20 }

#rules parents

#claim "Limitations does not bar the parents' claim as a matter of law" :
  limitationsBars parents ≠ some true

#rejected "The parents' claim is barred by limitations (court of appeals)" :
  limitationsBars parents = some true

end Cases.C2437131
