import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-howell-v-state-2462268/case.md`, formalized. -/

namespace Cases.C2462268

open PE.RepeatFelonyOffenders

#date "the robbery was committed" (date 1975 2 15)

/-- Passing a worthless check over $50, convicted 14 April 1971. -/
def check : Prior :=
  { offenseDay := day 1971 1 1, daysToFinal := day 1971 4 14 - day 1971 1 1 }

def howell : Facts := { grade := .first, priors := [check] }

#rules howell

#claim "Punishment enhanced under § 12.42(c): life, or 15 to 99 years" :
  punishment howell = .lifeOrTerm 15

#claim "The fifteen years assessed is the minimum of the range" :
  minimum (punishment howell) = .years 15

#rejected "Punishment as an habitual offender under § 12.42(d)" :
  S42.d howell = true

end Cases.C2462268
