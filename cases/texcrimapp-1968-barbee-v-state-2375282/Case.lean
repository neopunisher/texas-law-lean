import TxLaw.Cases.Harness
import TxLaw.Rules.GV.ComputationOfTime
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1968-barbee-v-state-2375282/case.md`, formalized. -/

namespace Cases.C2375282

open TxLaw.Rules.GV.ComputationOfTime

#date "the last day for the brief" (date 1968 2 4)

/-- The last day the extension order named. -/
def lastDay : Date := ⟨1968, 2, 4⟩

/-- The day the brief was filed. -/
def filedDay : Date := ⟨1968, 2, 5⟩

/-- No legal holiday fell on these days. -/
def noHoliday : Day → Bool := fun _ => false

#rules lastDay

#claim "4 February 1968 was a Sunday" : isSunday lastDay.serial = true

#claim "The period ending on that Sunday runs to Monday, 5 February" :
  b noHoliday lastDay.serial 14 = some filedDay.serial

#claim "The brief filed Monday was in time" :
  (b noHoliday lastDay.serial 14).map (fun d => decide (filedDay.serial ≤ d)) = some true

#rejected "Original submission (Bichon): the last day stayed Sunday, 4 February" :
  b noHoliday lastDay.serial 14 = some lastDay.serial

end Cases.C2375282
