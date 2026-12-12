import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1968-ellison-v-state-2375276/case.md`, formalized. -/

namespace Cases.C2375276

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the trial had been held (first mandate)" (date 1967 11 17)

def trial : Trial := { capital := true, stateSeeksDeath := true }

/-- A venire member who had scruples about, or did not believe in, the death
penalty, and said no more. -/
def scrupled : Juror := { stances := [.qualmsButWouldFollow] }

#rules trial scrupled

#claim "Scruples alone give the State no challenge for cause" :
  challengeable trial scrupled .state = false

#rejected "Trial court: excusing the scrupled jurors on the State's challenge stands" :
  rulingUpheld trial scrupled .state true = true

end Cases.C2375276
