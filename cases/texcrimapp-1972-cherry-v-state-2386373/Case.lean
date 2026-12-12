import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1972-cherry-v-state-2386373/case.md`, formalized. -/

namespace Cases.C2386373

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the offense was committed" (date 1969 1 10)

def trial : Trial := { capital := true, stateSeeksDeath := true }

/-- Venire members Musick and Sanders. -/
def noMinimum : Juror := { stances := [.wouldNotConsiderMinimum] }

#rules trial noMinimum

#claim "A juror who cannot consider the minimum punishment: State may challenge" :
  challengeable trial noMinimum .state = true

#claim "Excusing Musick and Sanders on the State's challenge is upheld" :
  rulingUpheld trial noMinimum .state true = true

end Cases.C2386373
