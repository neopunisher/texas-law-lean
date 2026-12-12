import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `cases/texcrimapp-2011-sorrells-v-state-2538822/case.md`, formalized. -/

namespace Cases.C2538822

#date "the offense was committed" (date 2005 1 30)
def committed : Day := date 2005 1 30

/-- The threat to Rice with a gun, during which his necklace was taken. The
assault's motive was to move Reynolds and keep Rice off, not the necklace. -/
def riceAssault : RobberyFacts :=
  { timing := .duringTheft, intendedToGetOrKeep := false,
    threatened := true, threatMental := .intentional,
    weapon := { possessed := true, firearm := true, shown := true, wielded := true } }

#rules riceAssault committed

#claim "Aggravated robbery although the assault's motive was not the theft" :
  aggravatedRobberyOn committed riceAssault = true

#rejected "Court of appeals: assault by threat only, not aggravated robbery" :
  aggravatedRobberyOn committed riceAssault = false

-- The motive field is the only thing that keeps the block from the court's result.
example : robberyGradeOn committed { riceAssault with intendedToGetOrKeep := true }
    = some .first := by decide

end Cases.C2538822
