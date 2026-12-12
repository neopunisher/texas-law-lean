import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1509985

#date "the offense was committed (stand-in: not stated)" (date 1981 6 1)
def committed : Day := date 1981 6 1

/-- The complainant's house. -/
def home : Premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true }

/-- The burglary as charged: entry without consent with intent to commit theft. -/
def asCharged : BurglaryFacts :=
  { premises := home, bodyInside := true, intentOnEntry := [{ theft := true }] }

/-- The same, had the habitation been open to the public. -/
def openHabitation : BurglaryFacts :=
  { asCharged with premises := { home with openToPublic := true } }

#rules asCharged

#claim "The charge as given states burglary of a habitation" :
  burglaryOn committed asCharged = true

#claim "\"Not then open to the public\" is not an element of burglary of a habitation" :
  burglaryOn committed openHabitation = true

end Cases.C1509985
