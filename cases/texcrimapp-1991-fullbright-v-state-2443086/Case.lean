import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1991-fullbright-v-state-2443086/case.md`, formalized. -/

namespace Cases.C2443086

open PE.RepeatFelonyOffenders

#date "the offense was committed (1988)" (date 1988 1 1)

/-- Burglary of a habitation, final when probation was revoked on 13 October 1975. -/
def burglary : Prior :=
  { offenseDay := day 1975 7 1, daysToFinal := day 1975 10 13 - day 1975 7 1 }

/-- The 1985 aggravated assault, whose judgment the court held void. -/
def assault : Prior := { offenseDay := day 1985 1 1, daysToFinal := 500 }

/-- The record that may be used: the burglary only. -/
def valid : Facts := { grade := .first, priors := [burglary] }

/-- The record the jury was given. -/
def asFound : Facts := { grade := .first, priors := [burglary, assault] }

#rules valid

#claim "Without the void conviction: life or 15 to 99 years (§ 12.42(c))" :
  punishment valid = .lifeOrTerm 15

#claim "With it: life or 25 to 99 years (§ 12.42(d))" :
  punishment asFound = .lifeOrTerm 25

#claim "The assault came after the burglary conviction was final" :
  sequenced asFound.priors = true

end Cases.C2443086
