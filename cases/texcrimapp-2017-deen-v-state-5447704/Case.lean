import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! *Deen v. State* (2017); see `case.md`. -/

namespace Cases.C5447704

#date "the offense was committed" (date 2010 12 15)
def committed : Day := date 2010 12 15

def aggravatedRobbery : Prior :=
  { offenseDay := day 2006 1 1, daysToFinal := 500, aggravated := true }

def deen : Facts := { grade := .stateJail, priors := [aggravatedRobbery] }

#rules deen committed

#claim "The prior may be used: § 12.35(c)(2) applies" :
  Dated.s35c committed deen = true

#claim "Punished in the third degree range" :
  punishmentOn committed deen = some (.forGrade .third)

#rejected "Court of appeals: the prior is unavailable, so a state jail range" :
  punishmentOn committed deen = some (.forGrade .stateJail)

end Cases.C5447704
