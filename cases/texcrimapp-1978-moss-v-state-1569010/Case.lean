import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1569010

open TxLaw.Rules.PE.RobberyAndBurglary

-- Stand-in date: the opinion gives none (see case.md).
#date "the offense was committed (stand-in)" (date 1976 1 1)
def committed : Day := date 1976 1 1

/-- The vacant house, as the court classified it: not adapted for overnight
accommodation. -/
def vacantHouse : Premises := { enclosed := true, intendedForUse := true }

/-- Entry without consent at night, with the intent the jury inferred. -/
def entry : BurglaryFacts :=
  { premises := vacantHouse, bodyInside := true, intentOnEntry := [{ theft := true }] }

/-- The same entry, were the house a habitation. -/
def ifHabitation : BurglaryFacts :=
  { entry with premises := { vacantHouse with adaptedForOvernight := true } }

#rules entry

#claim "Burglary of a building: second degree felony (§ 30.02(c))" :
  burglaryGradeOn committed entry = some .second

#claim "Burglary of a habitation would be first degree (§ 30.02(d)(1))" :
  burglaryGradeOn committed ifHabitation = some .first

#rejected "Trial court: first degree burglary on this house" :
  burglaryGradeOn committed entry = some .first

end Cases.C1569010
