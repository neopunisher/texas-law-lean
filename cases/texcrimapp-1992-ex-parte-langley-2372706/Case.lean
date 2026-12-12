import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1992-ex-parte-langley-2372706/case.md`, formalized. -/

namespace Cases.C2372706

open PE.RepeatFelonyOffenders

#date "the offense was committed" (date 1984 10 15)

/-- The other prior felony (not described). -/
def other : Prior := { offenseDay := day 1975 1 1, daysToFinal := 180 }

/-- The Wichita County theft from a person, as alleged: committed by 1979, then
final on revocation in September 1981. -/
def theft : Prior :=
  { offenseDay := day 1979 1 1, daysToFinal := day 1981 9 24 - day 1979 1 1 }

/-- As tried. -/
def asTried : Facts := { grade := .first, priors := [other, theft] }

/-- Without the conviction that shock probation made non-final. -/
def properly : Facts := { grade := .first, priors := [other] }

#rules properly

#claim "As tried, with both priors: life or 25 to 99 years" :
  punishment asTried = .lifeOrTerm 25

#claim "Without the non-final conviction: life or 15 to 99 years" :
  punishment properly = .lifeOrTerm 15

#claim "The 25 years assessed was the minimum on the record as tried" :
  minimum (punishment asTried) = .years 25

end Cases.C2372706
