import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C10381419

open TxLaw.Rules.PE.RobberyAndBurglary

#date "the offense was committed" (date 2022 1 10)
def committed : Day := date 2022 1 10

/-- The pocketknife: pulled out, used on the cooler strap, never pointed at
Parks. `capableAsUsed` is the jury's finding, not tested here. -/
def knife : Weapon := { possessed := true, shown := true, wielded := true, capableAsUsed := true }

/-- Glover against Parks, outside the store. -/
def parks : RobberyFacts :=
  { timing := .immediateFlight, threatened := true, putInFear := true,
    threatMental := .intentional, weapon := knife }

#rules parks

#claim "Robbery by threat or fear, § 29.02(a)(2), in immediate flight from the theft" :
  s2902a2 parks = true

#claim "The pocketknife was used or exhibited (McCain)" :
  parks.weapon.usedOrExhibited = true

#claim "Aggravated robbery, first degree (on the jury's deadly-weapon finding)" :
  robberyGradeOn committed parks = some .first

#rejected "Court of appeals: judgment reformed to second degree robbery" :
  robberyGradeOn committed parks = some .second

end Cases.C10381419
