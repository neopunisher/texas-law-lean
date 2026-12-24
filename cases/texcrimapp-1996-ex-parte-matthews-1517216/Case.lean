import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1996-ex-parte-matthews-1517216/case.md`, formalized. -/

namespace Cases.C1517216

#date "the offense was committed" (date 1981 6 12)

/-- Aggravated perjury, a third degree felony. -/
def offense : CR.CriminalLimitations.Facts := { kind := .aggPerjury, grade := .third }

/-- No tolling; presented just after the date the court names. -/
def lateNoTolling : CR.CriminalLimitations.Dates :=
  { committed := date 1981 6 12, presented := date 1983 6 15 }

/-- The indictment of 8 January 1991, with her absence from Texas for the whole
time between, all of it before any complaint, arrest or charge. -/
def indicted : CR.CriminalLimitations.Dates :=
  { committed := date 1981 6 12,
    absentDays := day 1991 1 8 - day 1981 6 12 - 1,
    absentUnaccused := day 1991 1 8 - day 1981 6 12 - 1,
    presented := date 1991 1 8 }

#rules offense indicted (CR.CriminalLimitations.periodOf offense)

#claim "Aggravated perjury takes the two-year period of perjury" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 2

#claim "Without tolling, an indictment after 14 June 1983 is barred" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) lateNoTolling = false

#claim "The 1991 indictment was barred although she had been out of Texas" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) indicted = false

end Cases.C1517216
