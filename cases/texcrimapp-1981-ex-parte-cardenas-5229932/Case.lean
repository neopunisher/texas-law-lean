import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1981-ex-parte-cardenas-5229932/case.md`, formalized. -/

namespace Cases.C5229932

#date "the prior robbery was alleged to have been committed (19 March 1970)" (date 1970 3 19)

def robbery : CR.CriminalLimitations.Facts :=
  { kind := .robbery, grade := .second }

def beforeFirst : CR.CriminalLimitations.Dates :=
  { committed := date 1966 4 14, presented := date 1971 3 18 }

#rules robbery beforeFirst (CR.CriminalLimitations.periodOf robbery)

#claim "Robbery: five-year limitation" :
  CR.CriminalLimitations.periodOf robbery = .fromCommission 5

#claim "The robbery could have preceded the burglary conviction and been charged in time" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf robbery) beforeFirst = true

end Cases.C5229932
