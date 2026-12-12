import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2387421

#date "the offense was committed" (date 1995 2 4)
def committed : Day := date 1995 2 4

/-- The State's account: he took the items and hit the investigator when detained. -/
def stateAccount : RobberyFacts :=
  { timing := .immediateFlight, harm := { physicalPain := true }, harmMental := .intentional }

/-- His testimony that he did not steal, with the State's evidence of the blows. -/
def blowsNoTheft : RobberyFacts :=
  { stateAccount with intendedToDeprive := false, intendedToGetOrKeep := false }

/-- The State's evidence of the taking, with his testimony that he assaulted no one. -/
def theftNoAssault : RobberyFacts := { timing := .immediateFlight }

#rules stateAccount

#claim "On the State's account the facts are robbery" :
  robberyOn committed stateAccount = true

#claim "Assault without theft is not robbery" :
  robberyOn committed blowsNoTheft = false

#claim "Theft without assault is not robbery" :
  robberyOn committed theftNoAssault = false

end Cases.C2387421
