import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2011-harris-v-state-2944223/case.md`, formalized. -/

namespace Cases.C2944223

-- The opinion gives no offense date; see case.md.
#date "the offense was committed (assumed)" (date 2008 1 1)
def committed : Day := date 2008 1 1

/-- The exposure as to the six-year-old. -/
def sixYearOld : Facts :=
  { victimAge := 6, actorExposed := true, knewChildPresent := true,
    intentToArouse := true, monthsActorOlder := 240 }

/-- The exposure as to each nine-year-old. -/
def nineYearOld : Facts := { sixYearOld with victimAge := 9 }

#rules sixYearOld committed

#claim "Indecency by exposure as to the six-year-old, third degree" :
  offense2111On committed sixYearOld = some true ∧ grade2111On committed sixYearOld = some .third

#claim "Indecency by exposure as to a nine-year-old, third degree" :
  offense2111On committed nineYearOld = some true ∧ grade2111On committed nineYearOld = some .third

#claim "One act of exposure before three children is one offense" :
  exposureOffenses 1 3 = 1

#rejected "Court of appeals: a separate offense for each of the three children" :
  exposureOffenses 1 3 = 3

end Cases.C2944223
