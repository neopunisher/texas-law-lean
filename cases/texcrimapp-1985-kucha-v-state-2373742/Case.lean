import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1985-kucha-v-state-2373742/case.md`, formalized. -/

namespace Cases.C2373742

open PE.RepeatFelonyOffenders

#date "the offense was committed (not stated; before the 1981 appeal)" (date 1979 1 1)

/-- One of the 1972 robbery convictions. -/
def robbery1972 : Prior := { kind := .other, offenseDay := day 1972 1 1, daysToFinal := 165 }

/-- Robbery, a second degree felony, with a prior found true. -/
def priorTrue : Facts := { grade := .second, priors := [robbery1972] }

/-- The same with the enhancement allegations found untrue. -/
def priorUntrue : Facts := { grade := .second }

/-- The omission in the punishment charge: no objection; the prior not contested. -/
def chargeReview : CR.JuryChargeAndPunishment.Review :=
  { trial := date 1980 1 1, appealDecided := date 1985 3 6, punishmentPhase := true,
    contested := false }

#rules priorTrue
#rules chargeReview

#claim "A prior found true: punished as a first degree felony (§ 12.42(b))" :
  punishment priorTrue = .forGrade .first

#claim "Found untrue: second degree, not less than 2 nor more than 20 years" :
  punishment priorUntrue = .forGrade .second ∧ minimum (punishment priorUntrue) = .years 2
    ∧ maxConfinement .second = .years 20

#claim "Affirmed: the unobjected omission was not fundamental error" :
  CR.JuryChargeAndPunishment.reversal chargeReview = some false

end Cases.C2373742
