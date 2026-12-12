import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1992-state-v-hall-1575753/case.md`, formalized. -/

namespace Cases.C1575753

#date "the offense was committed (27 June 1985)" (date 1985 6 27)

/-- Criminally negligent homicide, a Class A misdemeanor in 1985 (former § 19.07). -/
def offense : CR.CriminalLimitations.Facts :=
  { kind := .negligentHomicide, grade := .classA }

/-- Information filed in county court on 23 August 1989. The district court
indictments are not counted: art. 12.05(c) needs a court of competent jurisdiction. -/
def dates : CR.CriminalLimitations.Dates :=
  { committed := date 1985 6 27, presented := date 1989 8 23 }

#rules offense dates (CR.CriminalLimitations.periodOf offense)

#claim "Class A misdemeanor: two years from commission (art. 12.02)" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 2

#claim "Not tolled: the information of 23 August 1989 is barred (dismissal affirmed)" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = false

end Cases.C1575753
