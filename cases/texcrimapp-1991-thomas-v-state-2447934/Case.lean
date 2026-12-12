import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1991-thomas-v-state-2447934/case.md`, formalized. -/

namespace Cases.C2447934

open PE.RobberyAndBurglary

#date "the offense was committed (not in the opinion; 1989 assumed)" (date 1989 1 1)

/-- The shank, if designed to inflict death; no proof of how it was used. -/
def shank : Weapon := { possessed := true, designedToKill := true }

/-- An object with neither quality proved. -/
def plainObject : Weapon := { possessed := true }

#rules shank

#claim "Designed to kill: deadly without proof of use" :
  shank.deadly = true

#claim "Neither designed to kill nor capable in its use: not deadly" :
  plainObject.deadly = false

#rejected "Court of appeals: not deadly without proof of actual or intended use" :
  shank.deadly = false

end Cases.C2447934
