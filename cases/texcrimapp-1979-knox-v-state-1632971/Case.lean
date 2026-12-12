import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1979-knox-v-state-1632971/case.md`. -/

namespace Cases.C1632971

#date "the arrest and search" (date 1976 5 6)
def obtained : Day := date 1976 5 6

/-- The clerk's capias on a complaint stating only belief. -/
def capias : Warrant := { neutralMagistrate := false, statesFacts := false }

def arrest : Evidence := { act := .arrest, warrant := some capias }

def needle : Evidence :=
  { act := .personSearch, incidentToLawfulArrest := justified arrest }

def heroin : Evidence :=
  { act := .vehicleSearch, incidentToLawfulArrest := justified arrest }

#rules obtained heroin

#claim "The arrest on the capias was unlawful" : violation arrest = true

#claim "The heroin from the car was inadmissible" : excludedOn obtained heroin = true

#claim "The needle and syringe were inadmissible" : excludedOn obtained needle = true

end Cases.C1632971
