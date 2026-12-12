import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-vasquez-v-state-1737809/case.md`, formalized. -/

namespace Cases.C1737809

#date "the offenses were committed (8 and 9 June 1971)" (date 1971 6 8)

/-- Sale of heroin: a felony not named in art. 12.01. -/
def offense : CR.CriminalLimitations.Facts := { kind := .other, grade := .first }

/-- First indictment filed 26 January 1972 and still pending when the second
was presented on 19 February 1975. -/
def sale8 : CR.CriminalLimitations.Dates :=
  { committed := date 1971 6 8,
    pendingDays := day 1975 2 19 - day 1972 1 26,
    presented := date 1975 2 19 }

def sale9 : CR.CriminalLimitations.Dates := { sale8 with committed := date 1971 6 9 }

#rules offense sale8 (CR.CriminalLimitations.periodOf offense)

#claim "Sale of heroin took the three-year felony limitation" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 3

#claim "Sale of 8 June 1971: the second indictment was in time" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) sale8 = true

#claim "Sale of 9 June 1971: the second indictment was in time" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) sale9 = true

#rejected "Plea in bar (overruled): prosecution on the second indictment was barred" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) sale8 = false

end Cases.C1737809
