import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1990-jones-v-state-2456443/case.md`, formalized. -/

namespace Cases.C2456443

open PE.RepeatFelonyOffenders

#date "the offense was committed (not in the opinion; 1988 assumed)" (date 1988 1 1)

def prior1 : Prior := { offenseDay := day 1975 1 1, daysToFinal := 180 }
def prior2 : Prior := { offenseDay := day 1980 1 1, daysToFinal := 180 }

/-- DWI, third offense, a third degree felony for Chapter 12, with two prior
felonies. -/
def jones : Facts := { grade := .third, priors := [prior1, prior2] }

#rules jones

#claim "Life or 25 to 99 years under § 12.42(d)" :
  punishment jones = .lifeOrTerm 25

#claim "The 25-year sentence is not below the minimum" :
  noShorter (.years 25) (minimum (punishment jones)) = true

#rejected "Appellant: § 12.42 cannot enhance this offense" :
  punishment jones = .forGrade .third

end Cases.C2456443
