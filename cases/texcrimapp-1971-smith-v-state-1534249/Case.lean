import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1971-smith-v-state-1534249/case.md`, formalized. -/

namespace Cases.C1534249

#date "the offense was committed" (date 1969 6 27)

/-- Theft of more than $5 and less than $50: a misdemeanor. -/
def offense : CR.CriminalLimitations.Facts := { kind := .theft, grade := .classB }

def dates : CR.CriminalLimitations.Dates :=
  { committed := date 1969 6 27, presented := date 1969 7 2 }

#rules offense dates (CR.CriminalLimitations.periodOf offense)

#claim "The information was filed within the statute of limitations" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = true

end Cases.C1534249
