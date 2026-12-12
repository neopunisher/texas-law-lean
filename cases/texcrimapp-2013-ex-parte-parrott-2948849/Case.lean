import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `case.md` (CourtListener cluster 2948849), formalized. -/

namespace Cases.C2948849

#date "the offense was committed (assumed; not stated)" (date 2009 6 1)
def committed : Day := date 2009 6 1

/-- The state jail felony alleged in the enhancement paragraph. -/
def stateJailPrior : Prior := { kind := .stateJail }
def aggravatedRobbery1982 : Prior := { kind := .other, aggravated := true }
def theftByReceiving1985 : Prior := { kind := .other }
def arson1995 : Prior := { kind := .other }

def asAlleged : Facts := { grade := .third, priors := [stateJailPrior] }

#rules asAlleged committed

#claim "The alleged state jail felony could not enhance: third degree range" :
  punishmentOn committed asAlleged = some (.forGrade .third)

#claim "Third degree carries at most 10 years, less than the 15 assessed" :
  maxConfinement .third = .years 10

#claim "Each of the three other felonies alone raises the range to second degree" :
  [aggravatedRobbery1982, theftByReceiving1985, arson1995].all
    (fun p => punishmentOn committed { grade := .third, priors := [p] }
      == some (.forGrade .second)) = true

#claim "Second degree carries up to 20 years, which covers the 15 assessed" :
  maxConfinement .second = .years 20

#rejected "The record supports only the third degree range" :
  punishmentOn committed
    { grade := .third, priors := [stateJailPrior, theftByReceiving1985] }
    = some (.forGrade .third)

end Cases.C2948849
