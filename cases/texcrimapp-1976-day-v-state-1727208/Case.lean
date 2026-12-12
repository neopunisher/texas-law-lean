import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1727208

open TxLaw.Rules.PE.RobberyAndBurglary

#date "the offense was committed" (date 1974 3 13)
def committed : Day := date 1974 3 13

/-- The restaurant, closed for the night. -/
def restaurant : Premises := { enclosed := true, intendedForUse := true }

/-- The State's evidence: broke in to steal. -/
def stateVersion : BurglaryFacts :=
  { premises := restaurant, bodyInside := true, intentOnEntry := [{ theft := true }] }

/-- Day's testimony: went in to telephone the police. -/
def dayVersion : BurglaryFacts := { premises := restaurant, bodyInside := true }

#rules stateVersion
#rules dayVersion

#claim "On Day's account, not burglary with intent to commit theft (trespass at most)" :
  s3002a1 dayVersion ((versionOn committed).getD .v2024) = false

#claim "On the State's evidence, burglary with intent to commit theft" :
  s3002a1 stateVersion ((versionOn committed).getD .v2024) = true

#claim "Governed by the 1974 text of § 30.02" : versionOn committed = some .v1974

end Cases.C1727208
