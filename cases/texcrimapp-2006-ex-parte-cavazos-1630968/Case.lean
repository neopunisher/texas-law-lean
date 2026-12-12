import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1630968

#date "the offense was committed" (date 1992 9 27)
def committed : Day := date 1992 9 27

def home : Premises :=
  { enclosed := true, intendedForUse := true, adaptedForOvernight := true }

/-- Count one: entry through a window with intent to commit theft; money stolen. -/
def countOne : BurglaryFacts :=
  { premises := home, bodyInside := true, intentOnEntry := [{ theft := true }],
    committed := [{ theft := true }] }

/-- Count two: the same entry, with intent to commit sexual assault. -/
def countTwo : BurglaryFacts :=
  { premises := home, bodyInside := true,
    intentOnEntry := [{ assault := true, felony := true }] }

#rules countOne committed

#claim "Count one (intent to commit theft) is a first degree burglary" :
  burglaryGradeOn committed countOne = some .first

#claim "Count two (intent to commit sexual assault) is of the same degree" :
  burglaryGradeOn committed countTwo = some .first

#claim "One unlawful entry with two complainants supports one conviction" :
  burglaryOn committed countOne = true ∧ burglaryOn committed countTwo = true ∧
    burglaryConvictions 1 2 = 1

#rejected "A conviction for each complainant (the State's unit of prosecution)" :
  burglaryOn committed countOne = true → burglaryConvictions 1 2 = 2

end Cases.C1630968
