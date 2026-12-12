import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C10603706

#date "the Supreme Court decided the appeal" (date 2025 5 30)

/-- The mothers' challenge after they and their children were released. -/
def mothersSuit : Suit :=
  { injuryToPlaintiff := true, traceableToDefendant := true,
    judgmentWouldRemedy := false, disputeStillLive := false }

#rules mothersSuit

#claim "The moot challenge is not justiciable; dismissed for lack of jurisdiction" :
  justiciable mothersSuit = false

#rejected "Court of appeals: the merits may be decided under a public-interest exception" :
  justiciable mothersSuit = true

end Cases.C10603706
