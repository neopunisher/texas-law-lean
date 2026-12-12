import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1990-childress-v-state-1636666/case.md`, formalized. -/

namespace Cases.C1636666

open PE.RepeatFelonyOffenders

#date "the offense was committed (not in the opinion; 1987 assumed)" (date 1987 1 1)

/-- Burglary conviction of 1946. -/
def burglary1946 : Prior := { offenseDay := day 1946 1 1, daysToFinal := 180 }
/-- Burglary conviction of 1948. -/
def burglary1948 : Prior := { offenseDay := day 1948 1 1, daysToFinal := 180 }

/-- Failure to stop and render aid, a third degree felony under § 12.41(1),
with both burglaries. -/
def childress : Facts := { grade := .third, priors := [burglary1946, burglary1948] }

/-- The court's example: only one of the burglaries. -/
def onePrior : Facts := { grade := .third, priors := [burglary1946] }

#rules childress

#claim "Two prior felonies: life or 25 to 99 years under § 12.42(d)" :
  punishment childress = .lifeOrTerm 25

#claim "The sixty-year sentence is not below the minimum" :
  noShorter (.years 60) (minimum (punishment childress)) = true

#claim "One prior felony: enhanced to second degree under § 12.42(a)" :
  punishment onePrior = .forGrade .second

#rejected "Court of appeals: the offense may not be enhanced under § 12.42" :
  punishment childress = .forGrade .third

end Cases.C1636666
