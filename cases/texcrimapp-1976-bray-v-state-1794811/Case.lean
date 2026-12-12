import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-bray-v-state-1794811/case.md`, formalized. -/

namespace Cases.C1794811

open PE.RobberyAndBurglary PE.RepeatFelonyOffenders

def committed : Day := date 1974 8 2
#date "the offense was committed (about 2 August 1974)" committed

/-- Entry of a habitation without consent, with intent to commit rape. -/
def burglary : BurglaryFacts :=
  { premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true },
    bodyInside := true, intentOnEntry := [{ felony := true }] }

/-- The one valid previous felony (Falls County, 25 June 1956). -/
def falls : Prior := { kind := .other }

/-- First degree (claim 1), with the one valid prior. -/
def bray : Facts := { grade := .first, priors := [falls] }

#rules burglary committed
#rules bray

#claim "Burglary of a habitation is a first degree felony" :
  burglaryGradeOn committed burglary = some .first

#claim "With one valid prior: life, or a term of 15 to 99 years" :
  punishment bray = .lifeOrTerm 15

#rejected "Judgment (reversed): mandatory life as a habitual offender" :
  punishment bray = .life

end Cases.C1794811
