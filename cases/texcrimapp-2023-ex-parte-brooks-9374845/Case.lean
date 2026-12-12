import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2023-ex-parte-brooks-9374845/case.md`, formalized. -/

namespace Cases.C9374845

open PE.RepeatFelonyOffenders

/-- The single prior felony conviction alleged. Its nature and dates are not stated. -/
def prior : Prior := { kind := .other }

/-- Engaging in organized criminal activity with a first degree underlying
offense: first degree, 15 years minimum by § 71.02(b)(3), one alleged prior. -/
def eoca : Facts := { grade := .first, ownFloorYears := 15, priors := [prior] }

def committed : Day := date 2019 6 1
#date "the offense was committed (day not in the opinion; assumed)" committed

#rules eoca

#claim "With the one alleged prior the punishment is life or 15 to 99 years" :
  punishmentOn committed eoca = some (.lifeOrTerm 15)

#claim "The minimum confinement for the offense as charged is 15 years" :
  floorOn committed eoca = some (.years 15)

#claim "The single prior adds nothing to the minimum" :
  floorOn committed eoca = floorOn committed { eoca with priors := [] }

#rejected "The parties' belief: life or 25 to 99 years, the habitual range of § 12.42(d)" :
  punishmentOn committed eoca = some (.lifeOrTerm 25)

#rejected "The parties' belief: a 25-year minimum" :
  floorOn committed eoca = some (.years 25)

end Cases.C9374845
