import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2025-in-re-nls-10604356/case.md`, formalized. -/

namespace Cases.C10604356

open TxLaw.Rules.CP

-- The petition date is not given; the removal was in 2021.
#date "the suit was filed (approximate)" (date 2021 9 1)

def dates : CommonClaims.SuitDates := { filed := date 2021 9 1, ordered := date 2022 9 1 }

/-- Family violence (twice), drug possession (twice), burglary, theft of a
firearm and felon in possession. -/
def father : CommonClaims.ParentFacts :=
  { acts := [.domesticViolence, .domesticViolence, .drugUse, .drugUse,
             .criminalConduct, .criminalConduct, .criminalConduct] }

#rules dates father

#claim "Ground (E): legally sufficient evidence that the father's conduct endangered the child" :
  CommonClaims.groundProved dates father .endangeringConduct = true

#rejected "Court of appeals: no causal link, so (E) was not proved" :
  CommonClaims.groundProved dates father .endangeringConduct = false

end Cases.C10604356
