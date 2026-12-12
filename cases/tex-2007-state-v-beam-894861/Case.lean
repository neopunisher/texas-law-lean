import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
import TxLaw.Rules.CR.ExpunctionWaitingPeriods
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2007-state-v-beam-894861/case.md`, formalized. -/

namespace Cases.C894861

#date "the offense was committed (assumed by the court: 20 June 2005)" (date 2005 6 20)

/-- The misdemeanor of arrest; its subject is not stated. -/
def offense : CR.CriminalLimitations.Facts :=
  { kind := .other, grade := .classB }

/-- As if an information were presented on the day of the expunction petition. -/
def atPetition : CR.CriminalLimitations.Dates :=
  { committed := date 2005 6 20, presented := date 2006 2 16 }

def onStatedExpiry : CR.CriminalLimitations.Dates :=
  { committed := date 2005 6 20, presented := date 2007 6 20 }

/-- The arrest of 20 June 2005 as it stood on 16 February 2006, with an
information presented and dismissed. -/
def arrest : CR.ExpunctionWaitingPeriods.Arrest :=
  { grade := .classB,
    daysSinceArrest := day 2006 2 16 - day 2005 6 20,
    instrumentPresented := true,
    limitationsExpired :=
      !CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) atPetition }

def dismissal : CR.ExpunctionWaitingPeriods.Dismissal :=
  { dismissedOrQuashed := true }

#rules offense atPetition (CR.CriminalLimitations.periodOf offense)
#rules arrest dismissal

#claim "Misdemeanor: two-year limitations period (art. 12.02)" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 2

#claim "Limitations had not expired when the petition was filed (16 February 2006)" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) atPetition = true

#claim "The period still ran on 20 June 2007" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) onStatedExpiry = true

#claim "Not entitled to expunction on 16 February 2006" :
  CR.ExpunctionWaitingPeriods.entitled arrest dismissal = false

#claim "Not entitled even if no information had been presented" :
  CR.ExpunctionWaitingPeriods.entitled { arrest with instrumentPresented := false } {} = false

#rejected "Court of appeals (reversed): entitled to expunction on the petition of 16 February 2006" :
  CR.ExpunctionWaitingPeriods.entitled arrest dismissal = true

end Cases.C894861
