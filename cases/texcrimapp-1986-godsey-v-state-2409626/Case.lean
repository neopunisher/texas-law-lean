import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1986-godsey-v-state-2409626/case.md`, formalized. -/

namespace Cases.C2409626

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed" (date 1979 5 12)

def attemptedCapitalMurder : Offense :=
  { mental := .intentional, injury := 3, victim := "Officer Gaston",
    elements := ["uses a deadly weapon", "the victim is a peace officer lawfully on duty",
      "knows the victim is a peace officer"],
    attempt := true,
    averred := ["uses a deadly weapon"] }

def aggravatedAssault : Offense :=
  { mental := .reckless, injury := 0, victim := "Officer Gaston",
    elements := ["uses a deadly weapon"] }

/-- "he left his gun in his bedroom ... never pointed his gun at the police". -/
def appellant : Account := { denies := ["uses a deadly weapon"] }

#rules aggravatedAssault attemptedCapitalMurder

#claim "Aggravated assault is a lesser included offense of attempted capital murder" :
  lesserIncluded aggravatedAssault attemptedCapitalMurder = true

#claim "Nothing showed him guilty only of aggravated assault" :
  secondStep aggravatedAssault attemptedCapitalMurder [appellant] = false

#rejected "Court of appeals: the instruction on aggravated assault was required" :
  defenseEntitled true aggravatedAssault attemptedCapitalMurder [appellant] = true

end Cases.C2409626
