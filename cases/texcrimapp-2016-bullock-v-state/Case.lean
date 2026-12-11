import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2016-bullock-v-state/case.md`, formalized. -/

namespace Cases.BullockVState

-- "One day in September 2013"; any day that month gives the same text (v2011).
#date "the offense was committed (September 2013; first of the month used)" (date 2013 9 1)
def committed : Day := date 2013 9 1

/-- An eighteen-wheel furniture delivery truck, charged as "worth at least
$20,000 but not more than $100,000"; the least value in that range is used. -/
def theft : Theft.Facts := { value := 20_000_00 }
def shown : Theft.Shown := {}

#rules theft shown committed

#claim "Theft of the truck, a third-degree felony (§ 31.03(e)(5), as in 2013)" :
  Theft.gradeOn committed theft = some .third

#claim "Punished as a third-degree felony before the § 12.42 enhancement" :
  Theft.punishedAsOn committed theft shown = some .third

end Cases.BullockVState
