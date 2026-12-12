import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! *Shaw v. State* (1975); see `case.md`. -/

namespace Cases.C1780924

#date "the offense was committed" (date 1974 5 30)

/-- A felony conviction from before the 1974 Penal Code. -/
def oldPrior : Prior := { offenseDay := day 1970 1 1, daysToFinal := 200 }

def shaw : Facts := { grade := .third, priors := [oldPrior] }

#rules shaw

#claim "The old conviction enhances: punished as second degree" :
  punishment shaw = .forGrade .second

#claim "Twelve years needed the enhancement: a third degree felony alone stops at ten" :
  maxConfinement shaw.grade = .years 10

end Cases.C1780924
