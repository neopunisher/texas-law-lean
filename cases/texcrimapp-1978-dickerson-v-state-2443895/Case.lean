import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-dickerson-v-state-2443895/case.md`, formalized. -/

namespace Cases.C2443895

#date "the offense was committed (29 January 1971)" (date 1971 1 29)

def burglary : CR.CriminalLimitations.Facts :=
  { kind := .burglary, grade := .second }

def dates : CR.CriminalLimitations.Dates :=
  { committed := date 1971 1 29, presented := date 1977 6 8 }

/-- With the pendency of the district court indictment of 12 February 1976. -/
def datesWithIndictment : CR.CriminalLimitations.Dates :=
  { dates with
    pendingDays := CR.CriminalLimitations.t_c (date 1976 2 12) (date 1977 4 13) }

#rules burglary dates (CR.CriminalLimitations.periodOf burglary)

#claim "Burglary: five-year limitation" :
  CR.CriminalLimitations.periodOf burglary = .fromCommission 5

#claim "Barred: the justice court complaint does not toll" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf burglary) dates = false

#claim "Barred even with the 1976 indictment's pendency excluded" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf burglary) datesWithIndictment = false

end Cases.C2443895
