import TxLaw.Cases.Harness
import TxLaw.Rules.PE.EvadingArrest
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! Calton v. State, 176 S.W.3d 231 (Tex. Crim. App. 2005). See case.md. -/

namespace Cases.C1488740

#date "the offense was committed (date not stated; June 2002 stands in)" (date 2002 6 1)
def committed : Day := date 2002 6 1

/-- What the guilt charge asked: fled, using a vehicle. No prior was submitted. -/
def found : PE.EvadingArrest.Facts := { usedVehicle := true }

/-- The same flight had the prior evading conviction been proved at guilt. -/
def withPrior : PE.EvadingArrest.Facts := { found with priorConviction := true }

/-- The two habitual-offender priors, in sequence (days are stand-ins). -/
def habitual : List PE.RepeatFelonyOffenders.Prior :=
  [{ offenseDay := day 1990 1 1, daysToFinal := 365 },
   { offenseDay := day 1995 1 1, daysToFinal := 365 }]

/-- Punishment facts for the conviction as reformed. -/
def reformed : PE.RepeatFelonyOffenders.Facts := { grade := .stateJail, priors := habitual }

/-- Punishment facts had it been a third degree felony. -/
def asTried : PE.RepeatFelonyOffenders.Facts := { grade := .third, priors := habitual }

#rules found
#rules reformed committed

#claim "With a vehicle and a prior evading conviction the offense is third degree" :
  PE.EvadingArrest.bDash1 .v1 withPrior = .third

#claim "On the guilt findings the conviction is for a state jail felony" :
  PE.EvadingArrest.bDash1 .v1 found = reformed.grade

#claim "The state jail felony with two sequential prior felonies is punished as second degree" :
  PE.RepeatFelonyOffenders.punishmentOn committed reformed = some (.forGrade .second)

#claim "So the most it could carry is 20 years, and 50 years is out of range" :
  maxConfinement .second = .years 20

#claim "As a third degree felony the habitual range (25 to 99 years or life) would have applied" :
  PE.RepeatFelonyOffenders.punishmentOn committed asTried = some (.lifeOrTerm 25)

end Cases.C1488740
