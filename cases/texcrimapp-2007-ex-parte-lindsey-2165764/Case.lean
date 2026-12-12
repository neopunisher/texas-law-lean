import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2165764

#date "the offense was committed" (date 1994 10 26)
def committed : Day := date 1994 10 26

/-- A habitation entered with intent to commit sexual assault. -/
def lindsey : BurglaryFacts :=
  { premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true },
    bodyInside := true, intentOnEntry := [{ assault := true, felony := true }] }

#rules lindsey committed

#claim "First degree burglary on 26 October 1994" :
  burglaryGradeOn committed lindsey = some .first

#claim "Governed by § 30.02 as amended with effect from 1 September 1994" :
  versionOn committed = some .v1994

#disputed "On that day a habitation alone made the burglary first degree (the court's (d)(1))"
  "The court quoted the text in force until 31 August 1994; S.B. 1067 art. 1 joined the habitation and intent grounds for offenses from 1 September 1994" :
  burglaryGradeOn committed { lindsey with intentOnEntry := [{ theft := true }] } = some .first

end Cases.C2165764
