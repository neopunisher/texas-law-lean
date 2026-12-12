import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-sidney-v-state-2439960/case.md`, formalized. -/

namespace Cases.C2439960

open PE.RobberyAndBurglary

#date "the robbery was committed" (date 1975 1 2)
def committed : Day := date 1975 1 2

/-- The beating and the taking of the wallet; no weapon. -/
def sidney : RobberyFacts :=
  { harm := { physicalPain := true, protractedLossOrImpairment := true },
    harmMental := .intentional,
    threatened := true, putInFear := true, threatMental := .intentional }

#rules sidney committed

#claim "The evidence shows a robbery" :
  robberyOn committed sidney = true

#claim "Aggravated by serious bodily injury, with no deadly weapon" :
  (s2903a1 sidney = true ∧ s2903a2 sidney = false)

#claim "Aggravated robbery, first degree" :
  robberyGradeOn committed sidney = some .first

#rejected "Without the pistol proved, only second degree robbery" :
  robberyGradeOn committed sidney = some .second

end Cases.C2439960
