import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1994-ex-parte-matthews-2433152/case.md`, formalized. -/

namespace Cases.C2433152

#date "the offense was committed" (date 1981 6 12)

def offense : CR.CriminalLimitations.Facts := { kind := .aggPerjury, grade := .third }

/-- Presented 28 January 1993; no tolling counted. -/
def dates : CR.CriminalLimitations.Dates :=
  { committed := date 1981 6 12, presented := date 1993 1 28 }

#rules offense dates (CR.CriminalLimitations.periodOf offense)

#claim "The indictment is beyond limitations unless tolled" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = false

#disputed "Aggravated perjury carries three years (footnote 1)"
  "Art. 12.03(d) gives the primary crime's period; perjury is a Class A misdemeanor, two years under art. 12.02(a) (Schunior, 2016)" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 3

end Cases.C2433152
