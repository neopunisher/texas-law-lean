import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1988-thomas-v-state-2429865/case.md`, formalized. -/

namespace Cases.C2429865

#date "the offense was committed" (date 1984 12 15)

/-- Third degree felony theft of a rented automobile. -/
def offense : CR.CriminalLimitations.Facts := { kind := .theft, grade := .third }

def dates : CR.CriminalLimitations.Dates :=
  { committed := date 1984 12 15, presented := date 1985 2 28 }

/-- A date earlier in the five years before the indictment. -/
def earlier : CR.CriminalLimitations.Dates :=
  { committed := date 1980 3 1, presented := date 1985 2 28 }

#rules offense dates (CR.CriminalLimitations.periodOf offense)

#claim "The limitation period for this theft is five years from commission" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 5

#claim "The alleged date, 15 December 1984, is within limitations" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = true

#claim "A date earlier within the five years before the indictment is also within limitations" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) earlier = true

end Cases.C2429865
