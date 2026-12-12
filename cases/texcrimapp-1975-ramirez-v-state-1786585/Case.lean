import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! *Ramirez v. State* (1975); see `case.md`. -/

namespace Cases.C1786585

#date "the offense was committed" (date 1974 6 14)

/-- The 1967 murder without malice, also the element of the firearm offense. -/
def murder : Prior := { offenseDay := day 1967 1 1, daysToFinal := 334 }

def ramirez : Facts := { grade := .third, priors := [murder] }

#rules ramirez

#claim "Punished as a third degree felony" :
  punishment ramirez = .forGrade .third

end Cases.C1786585
