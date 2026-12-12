import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! *Ex parte Brunson* (2004); see `case.md`. -/

namespace Cases.C2936456

#date "the offense was committed (stand-in)" (date 2002 1 1)
def committed : Day := date 2002 1 1

/-- Theft of a vehicle (state jail), prior robbery by threats, no weapon finding. -/
def brunson : Facts :=
  { grade := .stateJail,
    priors := [{ offenseDay := day 1995 1 1, daysToFinal := 200 }] }

#rules brunson committed

#claim "Not enhanced to third degree under § 12.35(c)" :
  Dated.s35c committed brunson = false

#claim "Punished as a state jail felony" :
  punishmentOn committed brunson = some (.forGrade .stateJail)

#rejected "Punished for a third degree felony, whose range reaches the ten years assessed" :
  punishmentOn committed brunson = some (.forGrade .third)

end Cases.C2936456
