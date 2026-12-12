import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.RobberyAndBurglary

/-! Montalvo v. State (Tex. Crim. App. 1 November 1978). See case.md. -/

namespace Cases.C1774126

#date "the offense was committed" (date 1975 12 27)
def committed : Day := date 1975 12 27

/-- Montalvo's account: a pointed finger; the pistol never left his pocket and
was not used. -/
def hisAccount : RobberyFacts :=
  { threatened := true, threatMental := .intentional,
    weapon := { possessed := true, firearm := true } }

/-- The complaining witness's account: the pistol was pointed at him. -/
def witnessAccount : RobberyFacts :=
  { threatened := true, putInFear := true, threatMental := .intentional,
    weapon := { possessed := true, firearm := true, shown := true, wielded := true } }

#rules hisAccount committed
#rules witnessAccount committed

#claim "If his testimony is believed the offense is robbery only, not aggravated" :
  robberyGradeOn committed hisAccount = some .second ∧
    aggravatedRobberyOn committed hisAccount = false
#claim "On the witness's testimony it is aggravated robbery" :
  robberyGradeOn committed witnessAccount = some .first
#rejected "Guilt of aggravated robbery stands established despite his testimony" :
  aggravatedRobberyOn committed hisAccount = true

end Cases.C1774126
