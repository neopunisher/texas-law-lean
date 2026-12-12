import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `cases/texcrimapp-1980-ex-parte-santellana-1732418/case.md`, formalized. -/

namespace Cases.C1732418

#date "the offense was committed" (date 1974 1 9)
def committed : Day := date 1974 1 9

/-- The indictment's allegations: theft, intent to obtain control, a threat and
fear, a pistol used and exhibited; no mental state for the threat. -/
def asAlleged : RobberyFacts :=
  { intendedToDeprive := true, intendedToGetOrKeep := true, threatened := true,
    putInFear := true, threatMental := .none,
    weapon := { possessed := true, firearm := true, shown := true, wielded := true } }

#rules asAlleged committed

#claim "Without intentionally or knowingly, the allegations are not robbery of either grade" :
  robberyGradeOn committed asAlleged = none

#claim "With the threat alleged as intentional or knowing they would be aggravated robbery" :
  robberyGradeOn committed { asAlleged with threatMental := .knowing } = some .first

#rejected "The allegations already amount to aggravated robbery (State; dissent)" :
  robberyGradeOn committed asAlleged = some .first

end Cases.C1732418
