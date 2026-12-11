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

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by § 31.03(e)–(f-2) as in force from 1 September 2011 (version v2011)" :
  Theft.versionOn committed = some .v2011

-- The same theft on either side of H.B. 1396 (eff. 1 Sept 2015), which raised the
-- third-degree floor of § 31.03(e)(5) from $20,000 to $30,000.
#claim "The same $20,000 theft: third degree on 31 August 2015, state jail felony from 1 September 2015 (H.B. 1396)" :
  Theft.gradeOn (date 2015 8 31) theft = some Grade.third ∧
  Theft.gradeOn (date 2015 9 1) theft = some Grade.stateJail

end Cases.BullockVState
