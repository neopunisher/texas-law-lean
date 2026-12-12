import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1978-austin-v-teague-2409045/case.md`, formalized. -/

namespace Cases.C2409045

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the city denied the third permit application" (date 1975 6 26)

/-- The denial of the waterway development permit: all use of the land lost. -/
def permitDenial : Regulation :=
  { physicalOccupation := false, deniesAllViableUse := true, substantiallyAdvances := true }

#rules permitDenial

#claim "The city is liable in damages: the denial was a taking under art. I § 17" :
  regulatoryTaking permitDenial = some true

end Cases.C2409045
