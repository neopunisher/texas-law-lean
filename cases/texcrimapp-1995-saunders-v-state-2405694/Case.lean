import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1995-saunders-v-state-2405694/case.md`, formalized. -/

namespace Cases.C2405694

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed" (date 1987 10 17)

def murder : Offense :=
  { mental := .intentional, injury := 3, victim := "Darrell McFadden",
    elements := ["act clearly dangerous to human life"] }

def involuntaryManslaughter : Offense :=
  { mental := .reckless, injury := 3, victim := "Darrell McFadden" }

def negligentHomicide : Offense :=
  { mental := .criminalNegligence, injury := 3, victim := "Darrell McFadden" }

#rules negligentHomicide involuntaryManslaughter

#claim "Negligent homicide differs from involuntary manslaughter only in mental state (art. 37.09(3))" :
  s3709_3 negligentHomicide involuntaryManslaughter = true

#claim "Negligent homicide is a lesser included offense of murder" :
  lesserIncluded negligentHomicide murder = true

#rejected "Rejecting the lesser that was submitted always makes refusing the other harmless" :
  refusedLesserReverses true true = some false

#rejected "Refusing a raised lesser is automatically reversible though another was submitted" :
  refusedLesserReverses true true = some true

end Cases.C2405694
