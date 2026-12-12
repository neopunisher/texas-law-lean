import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2002-puente-v-state-1662539/case.md`, formalized. -/

namespace Cases.C1662539

#date "the offenses were committed" (date 1998 3 1)

/-- Possession of marihuana; the paraphernalia charge is formalized the same way. -/
def offense : CR.CriminalLimitations.Facts := { kind := .other, grade := .classB }

/-- Charged again when severed on 25 May 2000; the district court pendency is
in a court without jurisdiction of the misdemeanor. -/
def dates : CR.CriminalLimitations.Dates :=
  { committed := date 1998 3 1, presented := date 2000 5 25 }

#rules offense dates (CR.CriminalLimitations.periodOf offense)

#claim "The misdemeanors take the two-year limitation" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 2

#claim "Limitations ran on 1 March 2000" :
  (CR.CriminalLimitations.lastDay (CR.CriminalLimitations.periodOf offense) dates).map Day.ymd
    = some (2000, 3, 1)

#claim "By 25 May 2000 the misdemeanors could not be prosecuted" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = false

end Cases.C1662539
