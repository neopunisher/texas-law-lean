import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1958-amarillo-v-stockton-2382521/case.md`, formalized. -/

namespace Cases.C2382521

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the case was decided (the cave-in is undated)" (date 1958 3 12)

/-- The sewer trench cave-in; no knowledge of the harm is stated. -/
def caveIn : Harm := { taker := .politicalSubdivision, forPublicUse := true }

#rules caveIn

#claim "Loss of lateral support, without more, is not compensable under § 17" :
  compensableHarm caveIn = false

#rejected "Trial court: the City is liable under § 17 without regard to fault" :
  compensableHarm caveIn = true

end Cases.C2382521
