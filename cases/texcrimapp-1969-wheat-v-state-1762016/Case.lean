import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1969-wheat-v-state-1762016/case.md`, formalized. -/

namespace Cases.C1762016

#date "the Harrison County burglary indictment was presented (5 August 1959)" (date 1959 8 5)

def burglary : CR.CriminalLimitations.Facts :=
  { kind := .burglary, grade := .second }

def alleged : CR.CriminalLimitations.Dates :=
  { committed := date 1959 6 5, presented := date 1959 8 5 }

/-- The same indictment, the burglary put on 5 August 1954. -/
def fiveYearsBack : CR.CriminalLimitations.Dates := { alleged with committed := date 1954 8 5 }

/-- The same indictment, the burglary put on 30 August 1954. -/
def beforeFinal : CR.CriminalLimitations.Dates := { alleged with committed := date 1954 8 30 }

#rules burglary alleged (CR.CriminalLimitations.periodOf burglary)

#claim "Burglary: five-year limitation" :
  CR.CriminalLimitations.periodOf burglary = .fromCommission 5

#claim "The window reaches back to 5 August 1954" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf burglary) fiveYearsBack = true

#claim "Limitation alone does not exclude a burglary before the first conviction was final" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf burglary) beforeFinal = true

#claim "The alleged burglary of 5 June 1959 was in time" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf burglary) alleged = true

end Cases.C1762016
