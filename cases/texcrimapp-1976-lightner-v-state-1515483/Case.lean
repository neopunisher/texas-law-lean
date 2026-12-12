import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.RobberyAndBurglary

/-! Lightner v. State, 535 S.W.2d 176 (Tex. Crim. App. 1976). See case.md. -/

namespace Cases.C1515483

#date "the offense was committed" (date 1974 9 25)
def committed : Day := date 1974 9 25

/-- Money taken from the register unopposed; then, in flight, an elbow to the
chest of the officer who stopped him. -/
def flight : RobberyFacts :=
  { timing := .immediateFlight, harm := { impairment := true }, harmMental := .knowing }

#rules flight committed

#claim "Robbery by causing bodily injury in immediate flight, second degree" :
  robberyGradeOn committed flight = some .second
#claim "Under 29.02(a)(1), not by threat" :
  robberyOn committed flight = true ∧ s2902a1 flight = true ∧ s2902a2 flight = false

end Cases.C1515483
