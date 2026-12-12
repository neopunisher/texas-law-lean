import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2015-ex-parte-heilman-2950683/case.md`, formalized. -/

namespace Cases.C2950683

#date "the offense was committed (13 October 2008)" (date 2008 10 13)

/-- Class A misdemeanor tampering with a governmental record (§ 37.10). -/
def offense : CR.CriminalLimitations.Facts :=
  { kind := .other, grade := .classA }

def dates : CR.CriminalLimitations.Dates :=
  { committed := date 2008 10 13, presented := date 2010 12 22 }

/-- The same offense, an information presented on 1 October 2010. -/
def onOct1 : CR.CriminalLimitations.Dates := { dates with presented := date 2010 10 1 }

/-- The same offense, an information presented on 31 October 2010. -/
def onOct31 : CR.CriminalLimitations.Dates := { dates with presented := date 2010 10 31 }

#rules offense dates (CR.CriminalLimitations.periodOf offense)

#claim "Class A misdemeanor: two-year limitation (art. 12.02(a))" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 2

#claim "Expiry fell in October 2010: an information was still in time on 1 October" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) onOct1 = true

#claim "Expiry fell in October 2010: an information was late on 31 October" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) onOct31 = false

#claim "The misdemeanor information of 22 December 2010 was time-barred" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = false

end Cases.C2950683
