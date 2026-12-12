import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1975-state-v-credit-bureau-of-laredo-2376388/case.md`, formalized. -/

namespace Cases.C2376388

#date "the petition for penalties was filed" (date 1973 3 8)

/-- The State's suit for civil penalties under art. 5069, § 10.08(c). -/
def suit : Proceeding := .civilPenaltySuit

#rules suit true true

#claim "Art. I § 15 preserves a jury in a civil penalty suit" : juryPreserved suit = true

#claim "The judge could not decide the violations over the jury demand" :
  judgeMayDecideFact suit true true = false

#rejected "The trial court could try the penalties without a jury (trial court)" :
  judgeMayDecideFact suit true true = true

end Cases.C2376388
