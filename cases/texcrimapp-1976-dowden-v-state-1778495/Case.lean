import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-dowden-v-state-1778495/case.md`, formalized. -/

namespace Cases.C1778495

open PE.RobberyAndBurglary

def committed : Day := date 1974 6 28
#date "the offense was committed (about 28 June 1974)" committed

/-- The reckless branch of the charge: fear caused recklessly, a gun exhibited,
no injury, in the course of theft. -/
def reckless : RobberyFacts :=
  { timing := .duringTheft, putInFear := true, threatMental := .reckless,
    weapon := { possessed := true, firearm := true, shown := true, wielded := true } }

def knowingly : RobberyFacts := { reckless with threatMental := .knowing }

#rules reckless committed

#claim "Recklessly placing another in fear is not robbery" :
  robberyOn committed reckless = false

#rejected "The court's charge: recklessly placing in fear with a gun is aggravated robbery" :
  robberyGradeOn committed reckless = some .first

#claim "Knowingly doing so with a gun is aggravated robbery" :
  robberyGradeOn committed knowingly = some .first

end Cases.C1778495
