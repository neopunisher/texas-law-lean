import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `cases/texcrimapp-1978-shivers-v-state-1568936/case.md`, formalized. -/

namespace Cases.C1568936

def committed : Day := date 1977 1 1
#date "the offense was committed (assumed; not in the opinion)" committed

/-- No. 9614, the 1965 burglary conviction. -/
def burglary1965 : Prior :=
  { kind := .other, offenseDay := day 1965 1 1, daysToFinal := 180 }
/-- No. 9985, the burglary indicted in 1969. -/
def burglary1969 : Prior :=
  { kind := .other, offenseDay := day 1969 1 1, daysToFinal := 365 }

def shivers : Facts := { grade := .second, priors := [burglary1965, burglary1969] }

#rules shivers

#claim "Two prior felonies in sequence: § 12.42(d) applies" :
  S42.d shivers = true

#claim "Affirmed: punishment fixed at life by § 12.42(d)" :
  punishment shivers = .life

end Cases.C1568936
