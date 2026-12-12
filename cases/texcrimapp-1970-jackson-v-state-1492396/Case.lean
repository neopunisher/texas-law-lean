import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1970-jackson-v-state-1492396/case.md`, formalized. -/

namespace Cases.C1492396

#date "the second prior burglary was charged (on or before 5 April 1963)" (date 1963 4 5)

def burglary : CR.CriminalLimitations.Facts :=
  { kind := .burglary, grade := .second }

/-- Committed before the conviction of 23 September 1960, charged as late as the
conviction of 5 April 1963. -/
def beforeFirst : CR.CriminalLimitations.Dates :=
  { committed := date 1960 9 1, presented := date 1963 4 5 }

#rules burglary beforeFirst (CR.CriminalLimitations.periodOf burglary)

#claim "Burglary: five-year limitation" :
  CR.CriminalLimitations.periodOf burglary = .fromCommission 5

#claim "The second burglary could have preceded the first conviction and been charged in time" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf burglary) beforeFirst = true

end Cases.C1492396
