import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1940-brazos-river-district-v-costello-5081889/case.md`, formalized. -/

namespace Cases.C5081889

#date "the district sought possession" (date 1940 9 25)

/-- The district, not the State itself. -/
def forUseOfState : Bool := false
/-- The owners resisted. -/
def consent : Bool := false
/-- No compensation had been paid. -/
def paid : Bool := false

def condemnor : Taker := .politicalSubdivision

#rules condemnor forUseOfState consent paid

#claim "With the cash deposited, the district may take possession" :
  mayTakePossession forUseOfState consent paid true = true

#claim "Ready and willing to pay, but nothing yet deposited: not yet" :
  mayTakePossession forUseOfState consent paid false = false

#rejected "Court of Civil Appeals: no possession on a deposit in a cross action" :
  mayTakePossession forUseOfState consent paid true = false

end Cases.C5081889
