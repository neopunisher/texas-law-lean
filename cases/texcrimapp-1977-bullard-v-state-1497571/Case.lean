import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-bullard-v-state-1497571/case.md`, formalized. -/

namespace Cases.C1497571

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the appeal from the new penalty hearing was decided" (date 1977 2 16)

/-- The new penalty hearing: assessing punishment on priors alleged for enhancement. -/
def penaltyHearing : Proceeding := .punishmentOfAccused

#rules penaltyHearing

#claim "Art. I § 15 preserves no jury on the assessment of punishment" :
  juryPreserved penaltyHearing = false

#claim "The judge could decide the facts although a jury was asked for" :
  judgeMayDecideFact penaltyHearing true true = true

#rejected "Appellant: § 15 entitled him to a jury at the new penalty hearing" :
  juryPreserved penaltyHearing = true

end Cases.C1497571
