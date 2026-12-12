import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1566125

open TxLaw.Rules.PE.RobberyAndBurglary

#date "the offense was committed" (date 1975 1 31)
def committed : Day := date 1975 1 31

def home : Premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true }

/-- What the written confession admits, and no more. -/
def confessed : BurglaryFacts :=
  { premises := home, bodyInside := true, intentOnEntry := [{ theft := true }] }

#rules confessed

#claim "The confession admits burglary with intent to commit theft, § 30.02(a)(1)" :
  s3002a1 confessed ((versionOn committed).getD .v2024) = true

#claim "The confession does not admit burglary by committing theft, § 30.02(a)(3)" :
  s3002a3 confessed ((versionOn committed).getD .v2024) = false

#claim "Governed by the 1974 text of § 30.02" : versionOn committed = some .v1974

end Cases.C1566125
