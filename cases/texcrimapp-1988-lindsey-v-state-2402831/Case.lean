import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1988-lindsey-v-state-2402831/case.md`, formalized. -/

namespace Cases.C2402831

#date "the offense was committed" (date 1981 8 25)

/-- Aggravated rape, former Penal Code § 21.03: a first degree felony not named
in today's art. 12.01. -/
def offense : CR.CriminalLimitations.Facts := { kind := .other, grade := .first }

/-- The last day before the 1983 extension took effect. -/
def beforeExtension : CR.CriminalLimitations.Dates :=
  { committed := date 1981 8 25, presented := date 1983 8 31 }

/-- The third indictment, on its face (no tolling). -/
def thirdIndictment : CR.CriminalLimitations.Dates :=
  { committed := date 1981 8 25, presented := date 1985 5 23 }

#rules offense thirdIndictment (CR.CriminalLimitations.periodOf offense)

#claim "Three-year period when the offense was committed" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 3

#claim "Not barred as of 31 August 1983" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) beforeExtension = true

#claim "Indictment of 23 May 1985 is within the applicable period" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) thirdIndictment = true

end Cases.C2402831
