import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `cases/texcrimapp-2011-sorrells-v-state-2538822/case.md`, formalized. -/

namespace Cases.C2538822

#date "the offense was committed" (date 2005 1 30)
def committed : Day := date 2005 1 30

/-- The threat to Rice with a gun, during which his necklace was taken. The
taking shows the intent to obtain it; that the assault had another motive (moving
Reynolds, keeping Rice off) is not asked by the block
(`CaseLaw.violenceForTheTheft`). -/
def riceAssault : RobberyFacts :=
  { timing := .duringTheft, intendedToGetOrKeep := true,
    threatened := true, threatMental := .intentional,
    weapon := { possessed := true, firearm := true, shown := true, wielded := true } }

#rules riceAssault committed

#claim "Aggravated robbery although the assault's motive was not the theft" :
  aggravatedRobberyOn committed riceAssault = true

#rejected "Court of appeals: assault by threat only, not aggravated robbery" :
  aggravatedRobberyOn committed riceAssault = false

end Cases.C2538822
