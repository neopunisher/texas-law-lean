import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4192214

#date "Taylor's ordinance naming the board" (date 1946 6 17)

/-- A nine-member board of equalization under a home rule charter, against
art. 1048 (three commissioners), whose words reach only general law cities. -/
def boardOrdinance : Ordinance := { statuteOnSameSubject := true }

#rules boardOrdinance

#claim "The nine-member board provision is not inconsistent with the general law" :
  ordinanceValid boardOrdinance = true

#rejected "Court of Civil Appeals: the city was bound by art. 1048's limit of three" :
  ordinanceValid boardOrdinance = false

end Cases.C4192214
