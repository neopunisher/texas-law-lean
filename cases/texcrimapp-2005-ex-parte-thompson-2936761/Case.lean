import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2936761

/-- A habitation entered without consent with intent to commit theft. -/
def prior : BurglaryFacts :=
  { premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true },
    bodyInside := true, intentOnEntry := [{ theft := true }] }

#date "the prior burglary was committed" (date 1987 11 7)
def priorDay : Day := date 1987 11 7

#rules prior priorDay

#claim "The 1987 burglary of a habitation to steal was a first degree felony" :
  burglaryGradeOn priorDay prior = some .first

#date "the holding offense was committed" (date 2002 10 10)
def holding : Day := date 2002 10 10

#claim "On 10 October 2002 the same conduct was a second degree felony" :
  burglaryGradeOn holding prior = some .second

#rejected "The conduct is a first degree felony under § 30.02 as of the holding offense" :
  burglaryGradeOn holding prior = some .first

end Cases.C2936761
