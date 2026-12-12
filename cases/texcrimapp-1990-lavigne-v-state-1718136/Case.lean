import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1990-lavigne-v-state-1718136/case.md`, formalized. -/

namespace Cases.C1718136

open PE.RepeatFelonyOffenders

#date "the offense was committed (not in the opinion; 1988 assumed)" (date 1988 1 1)

def prior1 : Prior := { offenseDay := day 1975 1 1, daysToFinal := 180 }
def prior2 : Prior := { offenseDay := day 1980 1 1, daysToFinal := 180 }

/-- Possession of under 28 grams of cocaine (second degree then) with two prior
felonies. -/
def lavigne : Facts := { grade := .second, priors := [prior1, prior2] }

#rules lavigne

#claim "Life or 25 to 99 years under § 12.42(d)" :
  punishment lavigne = .lifeOrTerm 25

#claim "25 years is the minimum that could be assessed" :
  minimum (punishment lavigne) = .years 25

#rejected "Appellant: only the unenhanced second degree range applies" :
  punishment lavigne = .forGrade .second

end Cases.C1718136
