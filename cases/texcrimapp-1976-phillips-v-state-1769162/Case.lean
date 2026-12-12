import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-phillips-v-state-1769162/case.md`, formalized. -/

namespace Cases.C1769162

open PE.RobberyAndBurglary PE.RepeatFelonyOffenders

def committed : Day := date 1975 1 1
#date "the offense was committed (not in the opinion; 1974 code)" committed

/-- Doors of motel rooms kicked in and entered with intent to steal; no theft
relied on. -/
def burglary : BurglaryFacts :=
  { premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true },
    bodyInside := true, intentOnEntry := [{ theft := true }] }

/-- First degree (claim 2), with one of the two prior felonies. -/
def phillips : Facts := { grade := .first, priors := [{ kind := .other }] }

#rules burglary committed
#rules phillips

#claim "Burglary is complete without any theft" :
  burglaryOn committed burglary = true

#claim "Burglary of a habitation is a first degree felony" :
  burglaryGradeOn committed burglary = some .first

#claim "A prior felony still permits § 12.42(c): life, or 15 to 99 years" :
  punishment phillips = .lifeOrTerm 15

#claim "The 15 years assessed was the minimum term available" :
  minimum (punishment phillips) = .years 15

end Cases.C1769162
