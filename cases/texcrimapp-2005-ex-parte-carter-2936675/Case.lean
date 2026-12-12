import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2936675

/-- A habitation entered without consent with intent to commit theft. -/
def prior : BurglaryFacts :=
  { premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true },
    bodyInside := true, intentOnEntry := [{ theft := true }] }

#date "the prior burglary was committed (1977; day not given)" (date 1977 6 1)
def priorDay : Day := date 1977 6 1

#rules prior priorDay

#claim "The 1977 burglary of a habitation to steal was a first degree felony" :
  burglaryGradeOn priorDay prior = some .first

#date "the holding offenses were committed (2002; day not given)" (date 2002 1 1)
def holding : Day := date 2002 1 1

#claim "In 2002 the same conduct was a second degree felony" :
  burglaryGradeOn holding prior = some .second

end Cases.C2936675
