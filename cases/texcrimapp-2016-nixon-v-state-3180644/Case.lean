import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
import TxLaw.Rules.PE.EvadingArrest

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! *Nixon v. State* (2016); see `case.md`. -/

namespace Cases.C3180644

#date "the offenses were committed (stand-in)" (date 2012 1 1)
def committed : Day := date 2012 1 1

def evadingFacts : PE.EvadingArrest.Facts :=
  { pursuer := .peaceOfficer, priorConviction := false, usedVehicle := true,
    usedWatercraft := false, sbiFromApprehension := false, deathFromApprehension := false,
    tireDeviceAgainstPursuer := false, sbiFromTireDevice := false, smugglingShown := false }

def onePrior : List Prior := [{ offenseDay := day 2005 1 1, daysToFinal := 200 }]

def burglary : Facts := { grade := .second, priors := onePrior }
def evading : Facts :=
  { grade := PE.EvadingArrest.harmonized evadingFacts, priors := onePrior }

#rules evadingFacts
#rules burglary committed

#claim "Evading with a vehicle is a third degree felony" :
  PE.EvadingArrest.harmonized evadingFacts = .third

#claim "Enhanced burglary of a habitation: first degree" :
  punishmentOn committed burglary = some (.forGrade .first)

#claim "Enhanced evading: second degree" :
  punishmentOn committed evading = some (.forGrade .second)

#claim "Burglary: the minimum is five years, so seven is authorized" :
  floorOn committed burglary = some (.years 5)

#claim "Evading: the minimum is two years, so nine is authorized" :
  floorOn committed evading = some (.years 2)

end Cases.C3180644
