import TxLaw.Cases.Harness
import TxLaw.Rules.PE.TheftOfServiceAndMisapplication
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2012-bowen-v-state-2946495/case.md`, formalized. -/

namespace Cases.C2946495

open TxLaw.Rules.PE.TheftOfServiceAndMisapplication

#date "the trust was distributed (day not given)" (date 2005 1 1)

/-- The one sixth of the $620,065 trust that was Dana White's. -/
def whitesShare : Misapplication := { value := 103_344_00 }

#rules whitesShare

#claim "Misapplying about $103,344 is a second degree felony" :
  punishedAs whitesShare = .second

#rejected "White's share supports the first degree felony charged" :
  punishedAs whitesShare = .first

end Cases.C2946495
