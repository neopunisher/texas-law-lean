import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1969-anderson-v-state-2464566/case.md`, formalized. -/

namespace Cases.C2464566

#date "the offense (date alleged) was committed" (date 1968 2 29)

/-- Forgery of a charge slip. -/
def offense : CR.CriminalLimitations.Facts := { kind := .forgery, grade := .third }

/-- Indictment presented 15 April 1968. -/
def dates : CR.CriminalLimitations.Dates :=
  { committed := date 1968 2 29, presented := date 1968 4 15 }

#rules offense dates (CR.CriminalLimitations.periodOf offense)

#claim "Forgery carries a ten-year limitation period" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 10

#claim "The date alleged is not barred when the indictment is presented" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = true

end Cases.C2464566
