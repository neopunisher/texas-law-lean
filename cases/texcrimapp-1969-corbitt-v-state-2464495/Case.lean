import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1969-corbitt-v-state-2464495/case.md`. -/

namespace Cases.C2464495

#date "the arrest and search" (date 1967 9 13)
def obtained : Day := date 1967 9 13

/-- Arrest after a speeding stop, the officer having seen the violation. -/
def arrest : Evidence := { act := .arrest, sawTrafficViolation := true }

def pillsOnPerson : Evidence := { act := .personSearch, incidentToLawfulArrest := justified arrest }

def pillsInCar : Evidence := { act := .vehicleSearch, incidentToLawfulArrest := justified arrest }

#rules obtained pillsInCar

#claim "The arrest was lawful" : excludedOn obtained arrest = false

#claim "The pills from his person were admissible" :
  excludedOn obtained pillsOnPerson = false

#claim "The pills from the car were admissible" :
  excludedOn obtained pillsInCar = false

#claim "No art. 38.23 jury instruction: nothing disputed by evidence" :
  instruction3823On obtained pillsInCar pillsInCar false = false

end Cases.C2464495
