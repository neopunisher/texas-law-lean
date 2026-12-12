import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `cases/texcrimapp-2000-state-v-webb-1580811/case.md`, formalized. -/

namespace Cases.C1580811

#date "the offense was committed (assumed)" (date 1997 1 1)
def committed : Day := date 1997 1 1

/-- One count: a § 12.35(a) state jail felony with two pairs of sequential prior
felonies (day numbers only fix the order). -/
def webb : Facts :=
  { grade := .stateJail,
    priors := [{ offenseDay := 0, daysToFinal := 400 },
               { offenseDay := 900, daysToFinal := 300 },
               { offenseDay := 1500, daysToFinal := 300 },
               { offenseDay := 2000, daysToFinal := 300 }] }

#rules webb committed

#claim "Enhanced to the second degree range under § 12.42(a)(2)" :
  punishmentOn committed webb = some (.forGrade .second)

#rejected "State: further enhanced under § 12.42(d) to 25 years to life" :
  punishmentOn committed webb = some (.lifeOrTerm 25)

end Cases.C1580811
