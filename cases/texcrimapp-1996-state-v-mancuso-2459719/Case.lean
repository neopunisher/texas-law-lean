import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! *State v. Mancuso* (1996); see `case.md`. -/

namespace Cases.C2459719

#date "the offenses were committed (stand-in)" (date 1994 10 1)
def committed : Day := date 1994 10 1

/-- A state jail felony with two sequential, unaggravated previous felonies. -/
def defendant : Facts :=
  { grade := .stateJail,
    priors := [{ offenseDay := day 1985 1 1, daysToFinal := 200 },
               { offenseDay := day 1988 1 1, daysToFinal := 200 }] }

#rules defendant committed

#claim "Punished as a state jail felony (§ 12.35(a))" :
  punishmentOn committed defendant = some (.forGrade .stateJail)

#claim "Neither § 12.35(c) ground applies" :
  Dated.s35c committed defendant = false

#rejected "State: § 12.42(d) applies, 25 to 99 years or life" :
  punishmentOn committed defendant = some (.lifeOrTerm 25)

end Cases.C2459719
