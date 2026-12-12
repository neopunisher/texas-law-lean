import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1787442

open TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules.PE.CulpabilityAndParties

#date "the offense was committed" (date 1977 7 4)
def committed : Day := date 1977 7 4

def home : Premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true }

/-- What Ray and Grady did: broke in and took the television. -/
def principals : BurglaryFacts :=
  { premises := home, bodyInside := true, intentOnEntry := [{ theft := true }],
    committed := [{ theft := true }] }

/-- Alexander's own conduct: he never went in. -/
def ownConductOnly : BurglaryFacts := { premises := home, intentOnEntry := [{ theft := true }] }

/-- He drove them to the house and away, meaning to help (as the judge found). -/
def driver : Complicity := { acts := [.aided], wantedOffense := true }

/-- Merely there. -/
def bystander : Complicity := { present := true }

#rules principals
#rules driver

#claim "Burglary of a habitation by Ray and Grady, first degree" :
  burglaryGradeOn committed principals = some .first

#claim "Alexander did not enter: no burglary by his own conduct" :
  burglaryOn committed ownConductOnly = false

#claim "He was a party under § 7.02(a)(2)" :
  s7_02a2 driver = true ∧ s7_01a { complicity := some driver } = true

#claim "Mere presence is not enough to make a party" :
  s7_02a bystander = false

end Cases.C1787442
