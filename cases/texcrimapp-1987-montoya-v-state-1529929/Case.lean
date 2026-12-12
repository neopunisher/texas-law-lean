import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1987-montoya-v-state-1529929/case.md`, formalized. -/

namespace Cases.C1529929

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed" (date 1983 1 16)

def capitalMurder : Offense :=
  { mental := .knowing, injury := 3, victim := "Officer Pasco",
    elements := ["the victim is a peace officer lawfully on duty",
      "knows the victim is a peace officer"] }

def murder : Offense := { mental := .knowing, injury := 3, victim := "Officer Pasco" }

def involuntaryManslaughter : Offense :=
  { mental := .reckless, injury := 3, victim := "Officer Pasco" }

#rules involuntaryManslaughter capitalMurder

#claim "Involuntary manslaughter is a lesser included offense of capital murder" :
  lesserIncluded involuntaryManslaughter capitalMurder = true

#claim "Involuntary manslaughter is a lesser included offense of murder" :
  lesserIncluded involuntaryManslaughter murder = true

end Cases.C1529929
