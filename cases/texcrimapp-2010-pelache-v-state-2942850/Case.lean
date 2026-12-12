import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! *Pelache v. State* (2010); see `case.md`. -/

namespace Cases.C2942850

#date "the offense was committed (stand-in)" (date 2007 1 1)
def committed : Day := date 2007 1 1
def committedLate : Day := date 2007 10 1

/-- The aggravated robbery alleged in the indictment (cause 00-CR-523-D). -/
def robbery1 : Prior := { offenseDay := day 1999 1 1, daysToFinal := 700, aggravated := true }
/-- The second aggravated robbery (00-CR-522-D). -/
def robbery2 : Prior := { offenseDay := day 1999 6 1, daysToFinal := 550, aggravated := true }
def possession : Prior := { kind := .stateJail, offenseDay := day 1995 6 1, daysToFinal := 1900 }

def oneAlleged : Facts := { grade := .stateJail, priors := [robbery1] }
def allNoticed : Facts := { grade := .stateJail, priors := [robbery1, robbery2, possession] }

#rules allNoticed committed

#claim "With the added priors: punished as a second degree felony" :
  punishmentOn committed allNoticed = some (.forGrade .second)

#claim "The same for an offense after 1 September 2007" :
  punishmentOn committedLate allNoticed = some (.forGrade .second)

#rejected "Court of appeals: without the added allegations, so third degree" :
  punishmentOn committed allNoticed = some (.forGrade .third)

#claim "Footnote 8: with one aggravated robbery alleged, a third degree range" :
  punishmentOn committed oneAlleged = some (.forGrade .third)

end Cases.C2942850
