import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1968-wagoner-v-state-2400653/case.md`, formalized. -/

namespace Cases.C2400653

#date "the prior robbery charge was presented (on or before 8 July 1954)" (date 1954 7 8)

/-- Robbery by assault, the second prior conviction. -/
def robbery : CR.CriminalLimitations.Facts :=
  { kind := .robbery, grade := .second }

/-- Committed the day before the burglary conviction of 7 June 1951, charged as
late as the conviction of 8 July 1954. -/
def beforeFirst : CR.CriminalLimitations.Dates :=
  { committed := date 1951 6 6, presented := date 1954 7 8 }

#rules robbery beforeFirst (CR.CriminalLimitations.periodOf robbery)

#claim "Robbery: five-year limitation" :
  CR.CriminalLimitations.periodOf robbery = .fromCommission 5

#claim "The robbery could have been committed before the first conviction and still charged in time" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf robbery) beforeFirst = true

end Cases.C2400653
