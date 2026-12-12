import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.RobberyAndBurglary

/-! Ex parte County (Tex. Crim. App. 21 February 1979). See case.md. -/

namespace Cases.C2444676

#date "the offense was committed" (date 1974 2 22)
def committed : Day := date 1974 2 22

/-- Only what the indictment alleges: a shotgun used and exhibited during a
theft; no injury, threat or fear. -/
def alleged : RobberyFacts :=
  { weapon := { possessed := true, firearm := true, shown := true } }

#rules alleged committed

#claim "The conduct alleged is not robbery" :
  robberyOn committed alleged = false
#claim "A deadly weapon exhibited, without robbery, is not aggravated robbery" :
  aggravatedRobberyOn committed alleged = false ∧ robberyGradeOn committed alleged = none
#rejected "Judgment of aggravated robbery on these allegations" :
  robberyGradeOn committed alleged = some .first

end Cases.C2444676
