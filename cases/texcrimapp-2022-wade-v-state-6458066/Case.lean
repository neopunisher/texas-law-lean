import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2022-wade-v-state-6458066/case.md`, formalized. -/

namespace Cases.C6458066

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed" (date 2016 7 17)

def aggravatedAssault : Offense := { mental := .reckless, injury := 2, victim := "Sughrue" }

def assault : Offense := { mental := .reckless, injury := 1, victim := "Sughrue" }

/-- Wade's testimony: the ear was disfigured, but the injury was not serious. -/
def notSerious : Account := { injuryShown := some 1 }

#rules assault aggravatedAssault

#claim "Assault is a lesser included offense of this aggravated assault (art. 37.09(2))" :
  s3709_2 assault aggravatedAssault = true

#claim "Wade was entitled to the instruction on assault" :
  defenseEntitled true assault aggravatedAssault [notSerious] = true

end Cases.C6458066
