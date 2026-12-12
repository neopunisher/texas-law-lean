import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1990-phifer-v-state-1639411/case.md`, formalized. -/

namespace Cases.C1639411

open PE.RepeatFelonyOffenders

#date "the offense was committed" (date 1986 11 2)

/-- Burglary; final before the arson was committed. -/
def burglary : Prior := { offenseDay := day 1975 1 1, daysToFinal := 180 }
/-- Arson. -/
def arson : Prior := { offenseDay := day 1980 1 1, daysToFinal := 180 }

/-- Felony DWI (third degree under § 12.41(1)) with the two non-DWI felonies. -/
def phifer : Facts := { grade := .third, priors := [burglary, arson] }

#rules phifer

#claim "The sequence § 12.42(d) requires is shown" :
  sequenced phifer.priors = true

#claim "Life or 25 to 99 years under § 12.42(d)" :
  punishment phifer = .lifeOrTerm 25

#claim "The 45-year sentence is not below the minimum" :
  noShorter (.years 45) (minimum (punishment phifer)) = true

#rejected "Court of appeals: the felony DWI may not be enhanced" :
  punishment phifer = .forGrade .third

end Cases.C1639411
