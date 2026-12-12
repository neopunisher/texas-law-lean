import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-2010-walters-v-cleveland-regional-3008314/case.md`, formalized. -/

namespace Cases.C3008314

#date "suit was filed" (date 2005 8 1)

/-- The sponge claim against the two-year period. -/
def walters : Filing :=
  { source := .commonLaw, deadline := date 1997 12 1, filed := date 2005 8 1,
    discoverable := date 2005 6 15 }

#rules walters

#claim "A fact issue: limitations cannot be decided as a matter of law" :
  limitationsBars walters = none

#rejected "The claim is barred by the two-year statute (court of appeals)" :
  limitationsBars walters = some true

end Cases.C3008314
