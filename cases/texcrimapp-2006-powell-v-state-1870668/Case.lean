import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2006-powell-v-state-1870668/case.md`, formalized. -/

namespace Cases.C1870668

open TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules.PE.RobberyAndBurglary

#date "the offense was committed" (date 2002 7 1)
def committed : Day := date 2002 7 1

/-- Appellant's part: the jury's findings that he aided and wanted the burglary. -/
def powellAid : Complicity :=
  { acts := [.aided], wantedOffense := true, present := true, element := .result }

/-- He did not himself enter; the offense was not by his own conduct. -/
def powell : Party := { ownConduct := false, complicity := some powellAid }

/-- The burglary of the complainant's house, as conduct he is responsible for. -/
def house : BurglaryFacts :=
  { premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true },
    bodyInside := true, intentOnEntry := [{ theft := true }], committed := [{ theft := true }] }

#rules powell powellAid
#rules house committed

#claim "Appellant is a party to the burglary though he did not himself enter" :
  s7_01a powell = true

#rejected "Court of appeals: without proof that appellant entered, he is not guilty as a party" :
  s7_01a powell = false

#claim "He may be convicted as a party though the indictment did not allege it (§ 7.01(c))" :
  s7_01c .unstated powell = true

#claim "Burglary of a habitation, second degree" :
  burglaryGradeOn committed house = some .second

end Cases.C1870668
