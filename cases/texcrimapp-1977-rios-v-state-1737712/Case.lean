import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-rios-v-state-1737712/case.md`, formalized. -/

namespace Cases.C1737712

open PE.RepeatFelonyOffenders

#date "the heroin was delivered" (date 1974 3 26)

/-- The two prior felonies; dates not given, entered in sequence as found. -/
def prior1 : Prior := { offenseDay := day 1965 1 1, daysToFinal := 365 }
def prior2 : Prior := { offenseDay := day 1970 1 1, daysToFinal := 365 }

def rios : Facts := { grade := .first, priors := [prior1, prior2] }

#rules rios

#claim "Punishment falls under § 12.42(d)" :
  S42.d rios = true

#claim "CCA: under § 12.42(d) the mandatory sentence was life" :
  punishment rios = .life

end Cases.C1737712
