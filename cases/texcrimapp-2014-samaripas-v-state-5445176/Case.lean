import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `case.md` (CourtListener cluster 5445176), formalized. -/

namespace Cases.C5445176

#date "the offense was committed" (date 2007 10 1)
def committed : Day := date 2007 10 1

/-- Day numbers are illustrative: only the order of the priors is used. -/
def firstFelony : Prior := { kind := .other, offenseDay := 0, daysToFinal := 400 }
def enhancedEvading : Prior :=
  { kind := .stateJail, enhanced := true, offenseDay := 900, daysToFinal := 300 }

def organized : Facts := { grade := .second, priors := [firstFelony, enhancedEvading] }

#rules organized committed

#claim "The enhanced state jail prior counts: habitual range under § 12.42(d)" :
  punishmentOn committed organized = some (.lifeOrTerm 25)

#claim "For an offense on 1 September 2011 the prior could not be used" :
  punishmentOn (date 2011 9 1) organized = some (.forGrade .first)

#rejected "The state jail prior is excluded, leaving only § 12.42(b)" :
  punishmentOn committed organized = some (.forGrade .first)

end Cases.C5445176
