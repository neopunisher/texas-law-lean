import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! *Hernandez v. State* (1996); see `case.md`. -/

namespace Cases.C5263998

#date "the offense was committed" (date 1994 10 15)
def committed : Day := date 1994 10 15

def delivery : Prior := { offenseDay := day 1985 1 1, daysToFinal := 200 }
def robbery : Prior := { offenseDay := day 1988 1 1, daysToFinal := 200, aggravated := true }

def hernandez : Facts := { grade := .stateJail, priors := [delivery, robbery] }

#rules hernandez committed

#claim "The robbery makes the state jail felony punishable as third degree (§ 12.35(c)(2))" :
  Dated.s35c committed hernandez = true

#rejected "Court of appeals: the robbery counts again, so § 12.42(d), 25 to 99 years or life" :
  punishmentOn committed hernandez = some (.lifeOrTerm 25)

end Cases.C5263998
