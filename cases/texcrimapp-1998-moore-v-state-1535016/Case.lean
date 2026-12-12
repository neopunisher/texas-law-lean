import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1998-moore-v-state-1535016/case.md`, formalized. -/

namespace Cases.C1535016

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed" (date 1994 1 21)

def murder : Offense :=
  { mental := .knowing, injury := 3, victim := "Samuel Boyd" }

/-- Former § 19.04: murder, "except that he caused the death under the immediate
influence of sudden passion". -/
def voluntaryManslaughter : Offense :=
  { mental := .knowing, injury := 3, victim := "Samuel Boyd",
    elements := ["sudden passion from adequate cause"] }

def capitalMurder : Offense :=
  { mental := .knowing, injury := 3, victim := "Samuel Boyd",
    elements := ["more than one person murdered in one transaction"] }

/-- Testimony that Clark twice tried to run Moore over: self-defense against
Clark, so his killing was not a murder. -/
def clarkInSelfDefense : Account :=
  { denies := ["more than one person murdered in one transaction"] }

#rules murder capitalMurder

#disputed "Voluntary manslaughter is a lesser included offense of murder (art. 37.09(3))"
  "former Penal Code § 19.04 is murder 'except that' the death was caused under sudden passion: a further fact, not the less culpable mental state of art. 37.09(3)" :
  lesserIncluded voluntaryManslaughter murder = true

#claim "Murder is a lesser included offense of capital murder" :
  lesserIncluded murder capitalMurder = true

#claim "Moore was entitled to the murder instruction" :
  defenseEntitled true murder capitalMurder [clarkInSelfDefense] = true

#claim "Refusing it, with no lesser offense submitted, requires reversal" :
  refusedLesserReverses true false = some true

end Cases.C1535016
