import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1983-swoape-v-state-1783343/case.md`, formalized. -/

namespace Cases.C1783343

open PE.RepeatFelonyOffenders

#date "the offenses were committed" (date 1978 8 7)

/-- The 1977 conviction for burglary of a building. Days within 1977 are not given. -/
def burglary1977 : Prior := { kind := .other, offenseDay := day 1977 1 1, daysToFinal := 180 }

/-- Count one: aggravated robbery, the prior found true. -/
def countOne : Facts := { grade := .first, priors := [burglary1977] }

/-- Count two once the court set the prior aside for this count. -/
def countTwo : Facts := { grade := .first }

/-- The punishment charge on count two: unobjected, raised first on appeal. -/
def chargeReview : CR.JuryChargeAndPunishment.Review :=
  { trial := date 1979 1 5, appealDecided := date 1983 10 26, punishmentPhase := true }

#rules countOne
#rules chargeReview

#claim "Count one: life, or 15 to 99 years, under § 12.42(c)" :
  punishment countOne = .lifeOrTerm 15

#claim "Count one: the minimum is 15 years" :
  minimum (punishment countOne) = .years 15

#claim "Count two without the prior: a first degree felony, minimum 5 years" :
  punishment countTwo = .forGrade .first ∧ minimum (punishment countTwo) = .years 5

#claim "The unobjected charge error does not require a new trial" :
  CR.JuryChargeAndPunishment.reversal chargeReview = some false

end Cases.C1783343
