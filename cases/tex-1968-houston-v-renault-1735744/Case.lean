import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1968-houston-v-renault-1735744/case.md`, formalized. -/

namespace Cases.C1735744

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the storage lot flooded" (date 1960 6 25)

/-- Water impounded by the city's road and culvert; the city was not shown to
know it would happen. -/
def flood : Harm := { taker := .politicalSubdivision, forPublicUse := true }

#rules flood

#claim "The vehicles were not damaged for public use under art. I § 17" :
  compensableHarm flood = false

#rejected "Court of Civil Appeals: the city owes compensation for the damage" :
  compensableHarm flood = true

end Cases.C1735744
