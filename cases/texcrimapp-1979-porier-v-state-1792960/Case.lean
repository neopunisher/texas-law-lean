import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `cases/texcrimapp-1979-porier-v-state-1792960/case.md`, formalized. -/

namespace Cases.C1792960

def committed : Day := date 1975 1 1
#date "the offense was committed (assumed; not in the opinion)" committed

/-- Smith County conviction of 7 January 1969. -/
def smith1969 : Prior :=
  { kind := .other, offenseDay := day 1968 6 1,
    daysToFinal := day 1969 1 7 - day 1968 6 1 }

/-- The Arkansas conviction of 13 September 1971, for an offense on `y-m-d`. -/
def arkansas (y m d : Nat) : Prior :=
  { kind := .other, offenseDay := day y m d,
    daysToFinal := day 1971 9 13 - day y m d }

/-- Consistent with everything proved: the Arkansas offense came first. -/
def early : Facts := { grade := .third, priors := [smith1969, arkansas 1968 12 1] }
/-- What the indictment alleged and the State did not prove. -/
def late : Facts := { grade := .third, priors := [smith1969, arkansas 1970 6 1] }

#rules early

#claim "Without the Arkansas offense date (d) is not made out: the conviction order does not show it" :
  S42.d early = false

#claim "(d) would be made out by proof that the Arkansas offense followed the 1969 conviction" :
  S42.d late = true

#rejected "Trial court: life under § 12.42(d) on the two convictions proved" :
  S42.d early = true

end Cases.C1792960
