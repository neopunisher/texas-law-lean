import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1997-federal-sign-v-texas-southern-2382125/case.md`, formalized. -/

namespace Cases.C2382125

#date "suit was filed" (date 1990 1 1)

/-- A contract claim against a state university. -/
def source : ClaimSource := .againstSovereign

#rules source false false

#claim "Sovereign immunity from a contract claim does not violate open courts" :
  abrogationViolates source false false = some false

end Cases.C2382125
