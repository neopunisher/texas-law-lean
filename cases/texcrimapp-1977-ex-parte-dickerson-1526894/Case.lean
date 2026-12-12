import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-ex-parte-dickerson-1526894/case.md`, formalized. -/

namespace Cases.C1526894

#date "the offense was committed (29 January 1971)" (date 1971 1 29)

def burglary : CR.CriminalLimitations.Facts :=
  { kind := .burglary, grade := .second }

def dates : CR.CriminalLimitations.Dates :=
  { committed := date 1971 1 29, presented := date 1976 2 12 }

#rules burglary dates (CR.CriminalLimitations.periodOf burglary)

#claim "Burglary: five-year limitation" :
  CR.CriminalLimitations.periodOf burglary = .fromCommission 5

#claim "Barred on the face of the indictment of 12 February 1976" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf burglary) dates = false

end Cases.C1526894
