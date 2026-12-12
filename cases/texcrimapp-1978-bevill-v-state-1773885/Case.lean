import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-bevill-v-state-1773885/case.md`, formalized. -/

namespace Cases.C1773885

open PE.RepeatFelonyOffenders

#date "the burglary was committed (not in the opinion)" (date 1976 1 1)

/-- The two priors; dates not given, entered in sequence. -/
def prior1 : Prior := { offenseDay := day 1965 1 1, daysToFinal := 365 }
def prior2 : Prior := { offenseDay := day 1970 1 1, daysToFinal := 365 }

/-- Burglary of a building if the jury finds only one paragraph true. -/
def oneFound : Facts := { grade := .second, priors := [prior1] }
/-- And if it finds both true. -/
def bothFound : Facts := { grade := .second, priors := [prior1, prior2] }

#rules oneFound
#rules bothFound

#claim "One enhancement found true: first-degree punishment under § 12.42(b)" :
  punishment oneFound = .forGrade .first

#claim "Both found true: punishment is life under § 12.42(d)" :
  punishment bothFound = .life

end Cases.C1773885
