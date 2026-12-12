import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1991-ex-parte-pena-1522073/case.md`, formalized. -/

namespace Cases.C1522073

#date "the offenses were committed" (date 1987 3 23)
def committed : Day := date 1987 3 23

/-- Entry of a habitation without consent, with intent to commit theft. -/
def burglary : PE.RobberyAndBurglary.BurglaryFacts :=
  { premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true },
    bodyInside := true,
    intentOnEntry := [{ theft := true }] }

/-- The prior burglary of a habitation, committed 22 August 1983. -/
def prior : PE.RepeatFelonyOffenders.Prior :=
  { offenseDay := day 1983 8 22, daysToFinal := 180 }

def burglaryRange : PE.RepeatFelonyOffenders.Facts := { grade := .first, priors := [prior] }

/-- Count two: aggravated robbery, first degree by § 29.03(b). -/
def robberyRange : PE.RepeatFelonyOffenders.Facts := { grade := .first, priors := [prior] }

#rules burglary
#rules burglaryRange

#claim "Burglary of a habitation is a first degree felony" :
  PE.RobberyAndBurglary.burglaryGradeOn committed burglary = some .first

#claim "Burglary with one prior: life or 15 to 99 years" :
  PE.RepeatFelonyOffenders.punishment burglaryRange = .lifeOrTerm 15

#claim "Aggravated robbery with one prior: life or 15 to 99 years" :
  PE.RepeatFelonyOffenders.punishment robberyRange = .lifeOrTerm 15

end Cases.C1522073
