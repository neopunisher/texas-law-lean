import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.RobberyAndBurglary

/-! Williams v. State, 535 S.W.2d 352 (Tex. Crim. App. 1976). See case.md. -/

namespace Cases.C1515808

#date "the offense was committed" (date 1974 5 25)
def committed : Day := date 1974 5 25

/-- A pistol pulled from his pocket and pointed, with a demand for money; no
bodily injury. -/
def holdup : RobberyFacts :=
  { threatened := true, putInFear := true, threatMental := .intentional,
    weapon := { possessed := true, firearm := true, shown := true, wielded := true } }

#rules holdup committed

#claim "The evidence supports aggravated robbery, first degree" :
  robberyGradeOn committed holdup = some .first
#claim "By threat and by use or exhibition of a deadly weapon (29.02(a)(2), 29.03(a)(2))" :
  aggravatedRobberyOn committed holdup = true ∧ s2902a2 holdup = true ∧ s2903a2 holdup = true
#claim "No evidence of robbery by causing bodily injury (29.02(a)(1))" :
  robberyOn committed holdup = true ∧ s2902a1 holdup = false

end Cases.C1515808
