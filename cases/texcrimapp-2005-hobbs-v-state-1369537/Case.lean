import TxLaw.Cases.Harness
import TxLaw.Rules.PE.EvadingArrest
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases

/-! Hobbs v. State, 175 S.W.3d 777 (Tex. Crim. App. 2005). See case.md. -/

namespace Cases.C1369537

#date "the offense was committed (date not stated; 2002 stands in)" (date 2002 6 1)
def committed : Day := date 2002 6 1

/-- One flight: begun by vehicle from an officer attempting a stop, continued on
foot after the vehicle was abandoned. No prior evading conviction is mentioned. -/
def conduct : PE.EvadingArrest.Conduct := {}
def flight : PE.EvadingArrest.Facts := { usedVehicle := true }

/-- The offense Hobbs meant to keep committing when he entered the woodshed: the
same flight, graded by the evading block. -/
def intended : PE.RobberyAndBurglary.Aim := { felony := (PE.EvadingArrest.bDash1 .v1 flight).isFelony }

/-- Entry into a woodshed attached to a home, without consent. -/
def entry : PE.RobberyAndBurglary.BurglaryFacts :=
  { premises := { enclosed := true, intendedForUse := true, appurtenantToDwelling := true },
    bodyInside := true, intentOnEntry := [intended] }

#rules flight conduct
#rules entry

#claim "Evading arrest with a vehicle used during the flight is a state jail felony (the court's footnote 1, first printed (b))" :
  PE.EvadingArrest.grade conduct .v1 flight = some .stateJail

#claim "Under the second printed (b) the same flight is still a felony" :
  (PE.EvadingArrest.bDash1 .v2 flight).isFelony = true

#claim "Entering the attached woodshed with intent to continue that offense is burglary" :
  PE.RobberyAndBurglary.burglaryOn committed entry = true

end Cases.C1369537
