import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.RobberyAndBurglary

/-! Brown v. State, 535 S.W.2d 641 (Tex. Crim. App. 1976). See case.md. -/

namespace Cases.C1515797

#date "the offense was committed (date not stated; after the 1974 Code took effect)" (date 1974 1 1)
def committed : Day := date 1974 1 1

/-- Theft unnoticed inside; a threat outside as he was about to drive away. -/
def assaultInFlight : RobberyFacts :=
  { timing := .immediateFlight, threatened := true, threatMental := .intentional }

#rules assaultInFlight committed

#claim "An assault in immediate flight after the theft makes robbery" :
  robberyOn committed assaultInFlight = true

end Cases.C1515797
