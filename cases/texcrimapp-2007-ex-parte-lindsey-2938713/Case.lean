import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2938713

#date "the burglary was committed" (date 1994 10 26)
def committed : Day := date 1994 10 26

/-- A habitation entered with intent to commit sexual assault. -/
def lindsey : BurglaryFacts :=
  { premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true },
    bodyInside := true, intentOnEntry := [{ assault := true, felony := true }] }

/-- The same entry meaning only to steal, to separate the habitation ground from
the intent ground. -/
def theftOnly : BurglaryFacts := { lindsey with intentOnEntry := [{ theft := true }] }

#rules lindsey committed

#claim "First degree burglary on 26 October 1994 (the subsection (2) intent clause)" :
  burglaryGradeOn committed lindsey = some .first

#claim "Governed by § 30.02 as amended with effect from 1 September 1994" :
  versionOn committed = some .v1994

#rejected "On 26 October 1994 a habitation alone made a burglary first degree (the withdrawn opinion)" :
  burglaryGradeOn committed theftOnly = some .first

#claim "Before 1 September 1994 a habitation alone made it first degree" :
  burglaryGradeOn (date 1994 8 31) theftOnly = some .first

end Cases.C2938713
