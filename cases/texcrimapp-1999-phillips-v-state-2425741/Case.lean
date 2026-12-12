import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1999-phillips-v-state-2425741/case.md`, formalized. -/

namespace Cases.C2425741

open TxLaw.Rules.PE

#date "the offense was committed" (date 1996 7 4)
def committed : Day := date 1996 7 4

/-- A burglary conviction: offense in the year given, final on 1 January 1985. -/
def burglary (y : Nat) : RepeatFelonyOffenders.Prior :=
  { kind := .other, offenseDay := day y 6 1, daysToFinal := day 1985 1 1 - day y 6 1 }

/-- A felony DWI conviction: offense in the year given, final six months on. -/
def felonyDwi (y : Nat) : RepeatFelonyOffenders.Prior :=
  { kind := .other, offenseDay := day y 6 1, daysToFinal := 180 }

def shown (ps : List RepeatFelonyOffenders.Prior) : RepeatFelonyOffenders.Facts :=
  { grade := .third, priors := ps }

def b83d90 : RepeatFelonyOffenders.Facts := shown [burglary 1983, felonyDwi 1990]
def b83d91 : RepeatFelonyOffenders.Facts := shown [burglary 1983, felonyDwi 1991]
def b84d90 : RepeatFelonyOffenders.Facts := shown [burglary 1984, felonyDwi 1990]
def b84d91 : RepeatFelonyOffenders.Facts := shown [burglary 1984, felonyDwi 1991]
def burglariesOnly : RepeatFelonyOffenders.Facts := shown [burglary 1983, burglary 1984]

/-- The DWI on trial with one of the four prior DWIs held for habitual punishment. -/
def oneHeld : DwiGrading.Case := { priorOther := DwiGrading.availableUnder4909 4 1 }
/-- The same with both the 1990 and 1991 DWIs held. -/
def bothHeld : DwiGrading.Case := { priorOther := DwiGrading.availableUnder4909 4 2 }

#rules b84d90 committed
#rules oneHeld

#claim "Felony DWI without the DWI conviction used for habitual punishment" :
  DwiGrading.gradeIn .v2000 committed oneHeld = .third

#claim "Felony DWI even with both the 1990 and 1991 convictions set aside" :
  DwiGrading.gradeIn .v2000 committed bothHeld = .third

#claim "1983 burglary and 1990 DWI: habitual, life or 25 to 99 years" :
  RepeatFelonyOffenders.punishmentOn committed b83d90 = some (.lifeOrTerm 25)

#claim "1983 burglary and 1991 DWI: habitual" :
  RepeatFelonyOffenders.punishmentOn committed b83d91 = some (.lifeOrTerm 25)

#claim "1984 burglary and 1990 DWI: habitual" :
  RepeatFelonyOffenders.punishmentOn committed b84d90 = some (.lifeOrTerm 25)

#claim "1984 burglary and 1991 DWI: habitual" :
  RepeatFelonyOffenders.punishmentOn committed b84d91 = some (.lifeOrTerm 25)

#rejected "The two burglaries alone would make him a habitual offender" :
  RepeatFelonyOffenders.punishmentOn committed burglariesOnly = some (.lifeOrTerm 25)

end Cases.C2425741
