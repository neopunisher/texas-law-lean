import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1970-palasota-v-state-1687675/case.md`, formalized. -/

namespace Cases.C1687675

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the trial began" (date 1969 9 8)

/-- A sworn motion for probation filed before trial; no change consented to. -/
def election : Election :=
  { juryMayRecommendSupervision := true, swornMotionBeforeTrial := true }

#rules election

#claim "The jury assesses punishment" :
  juryAssesses election = true

#rejected "Appellant: the court should have assessed punishment on his request" :
  juryAssesses election = false

#claim "With the State's consent the election could have been changed" :
  juryAssesses { election with changedWithStateConsent := true } = false

end Cases.C1687675
