import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `cases/texcrimapp-1983-woods-v-state-1799822/case.md`, formalized. -/

namespace Cases.C1799822

#date "the offense was committed" (date 1977 6 13)
def committed : Day := date 1977 6 13

/-- A gun shoved into the victim's side and announced, never seen by him. -/
def holdup : RobberyFacts :=
  { timing := .duringTheft, threatened := true, threatMental := .intentional,
    weapon := { possessed := true, firearm := true, wielded := true, spokenOf := true } }

#rules holdup committed

#claim "Aggravated robbery by using or exhibiting a deadly weapon the victim did not see" :
  aggravatedRobberyOn committed holdup = true

#claim "Judgment affirmed: first degree felony" :
  robberyGradeOn committed holdup = some .first

end Cases.C1799822
