import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.RobberyAndBurglary

/-! Reid v. State (Tex. Crim. App. 11 January 1978). See case.md. -/

namespace Cases.C2439681

#date "the offense was committed" (date 1976 9 7)
def committed : Day := date 1976 9 7

/-- The confession: a threat and fear, with no proof of any injury. -/
def confession : RobberyFacts :=
  { threatened := true, putInFear := true, threatMental := .intentional }

#rules confession committed

#claim "The confession shows robbery under 29.02(a)(2), second degree" :
  robberyGradeOn committed confession = some .second ∧ s2902a2 confession = true
#rejected "Conviction for robbery by causing bodily injury (29.02(a)(1)) on this evidence" :
  robberyOn committed confession = true ∧ s2902a1 confession = true

end Cases.C2439681
