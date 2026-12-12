import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-gutierrez-v-state-2426556/case.md`, formalized. -/

namespace Cases.C2426556

open PE.RepeatFelonyOffenders

#date "the escape was committed" (date 1975 7 12)

/-- The robbery by assault behind the 1966 conviction. -/
def robbery : CR.CriminalLimitations.Facts := { kind := .robbery, grade := .second }

/-- A witness date the record does not exclude: the robbery committed 1 July 1961,
presented no later than the conviction of 27 June 1966. -/
def possible : CR.CriminalLimitations.Dates :=
  { committed := date 1961 7 1, presented := date 1966 6 27 }

/-- Burglary, final on conviction 25 March 1963 (its offense date does not matter). -/
def burglaryPrior : Prior :=
  { offenseDay := day 1962 10 1, daysToFinal := day 1963 3 25 - day 1962 10 1 }
/-- The robbery, on the witness offense date. -/
def robberyPrior : Prior :=
  { offenseDay := day 1961 7 1, daysToFinal := day 1966 6 27 - day 1961 7 1 }

def gutierrez : Facts := { grade := .second, priors := [burglaryPrior, robberyPrior] }

#rules robbery possible
#rules gutierrez

#claim "The limitation period for robbery is five years from commission" :
  CR.CriminalLimitations.periodOf robbery = .fromCommission 5

#claim "A robbery committed before the 1963 conviction could still be charged in 1966" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf robbery) possible = true

#claim "On a record allowing that date, the two priors are not in the sequence § 12.42(d) requires" :
  S42.d gutierrez = false

end Cases.C2426556
